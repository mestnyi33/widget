DeclareModule Font
   EnableExplicit
   ; Проверка и безопасное получение хендла ОС
   Declare.i IsValid(FontID.i)
   Declare.i GetSystemDefault()
   Declare.i GetGadgetFontSafe(Gadget.i)
   
   ; Чтение свойств системного шрифта по отдельности
   Declare.s GetName(FontID.i)
   Declare.i GetSize(FontID.i)
   Declare.i GetStyle(FontID.i)
   
   ; Измерение размеров текста в пикселях
   Declare.i GetWidth(FontID.i, Text$)
   Declare.i GetHeight(FontID.i, Text$ = "Hg")
   
   Declare.i GetFont(FontID.i)
   Declare.i ChangeFont( font, name.s, size.a, style.q )
   
   ; Создание и обновление #Font в PureBasic
   Declare.i ChangeName(FontNumber.i, SourceFontID.i, NewName$)
   Declare.i ChangeSize(FontNumber.i, SourceFontID.i, NewSize.i)
   Declare.i ChangeStyle(FontNumber.i, SourceFontID.i, NewStyle.i)
   Declare.i Clone(FontNumber.i, SourceFontID.i, SizeDelta.i = 0, AddFlags.i = 0, RemoveFlags.i = 0)
EndDeclareModule

Module Font
   CompilerIf #PB_Compiler_OS = #PB_OS_Windows
      Import ""
         PB_Object_EnumerateStart(PB_Objects.i)
         PB_Object_EnumerateNext(PB_Objects.i, *ID.Integer)
         PB_Object_EnumerateAbort(PB_Objects.i)
         PB_Font_Objects.i
      EndImport
   CompilerElse
      ImportC ""
         PB_Object_EnumerateStart(PB_Objects.i)
         PB_Object_EnumerateNext(PB_Objects.i, *ID.Integer)
         PB_Object_EnumerateAbort(PB_Objects.i)
         PB_Font_Objects.i
      EndImport
   CompilerEndIf
   
   CompilerIf #PB_Compiler_OS = #PB_OS_Linux
      ImportC ""
         pango_font_description_get_family.i(*desc)
         pango_font_description_get_size.i(*desc)
         pango_font_description_get_weight.i(*desc)
         pango_font_description_get_style.i(*desc)
         pango_font_description_from_string.i(str.p-utf8)
         gtk_settings_get_default.i()
         g_object_get.i(*object, property_name.p-utf8, *value, null.i = 0)
         g_free(*mem)
      EndImport
      ImportC ""
         gtk_widget_get_visible(*widget.GtkWidget)
         gtk_widget_get_sensitive (*widget.GtkWidget)
         g_object_get_property(*widget.GtkWidget, prop.p-utf8, *gval)
         g_object_set_property(obj.i, prop.p-utf8, v.i)
         ; gtk_font_chooser_get_font_family_(*fontchooser.GtkFontChooser)
      EndImport
      #G_TYPE_INT = 24
      #G_TYPE_STRING = 64
      
      #PANGO_SCALE = 1024
      #PANGO_WEIGHT_BOLD = 700
      #PANGO_STYLE_ITALIC = 2
   CompilerEndIf
   
   Global CachedLinuxDefaultFont.i = 0
   Global MeasureImage.i = 0
   
   Procedure.i GetFont(FontID.i)
      Protected FontNumber.i, Result.i = -1
      
      If FontID = 0 : ProcedureReturn -1 : EndIf
      
      ; Запускаем перебор внутренней таблицы объектов шрифтов PB
      PB_Object_EnumerateStart(PB_Font_Objects)
      
      While PB_Object_EnumerateNext(PB_Font_Objects, @FontNumber)
         If FontID(FontNumber) = FontID
            Result = FontNumber
            PB_Object_EnumerateAbort(PB_Font_Objects) ; Обязательно прерываем перебор!
            Break
         EndIf
      Wend
      
      ProcedureReturn Result
   EndProcedure
   
   Procedure.i GetSystemDefault()
      CompilerSelect #PB_Compiler_OS
         CompilerCase #PB_OS_Windows
            ProcedureReturn GetStockObject_(#DEFAULT_GUI_FONT)
            
         CompilerCase #PB_OS_MacOS
            Protected Size.CGFloat = 0.0
            ProcedureReturn CocoaMessage(0, 0, "NSFont systemFontOfSize:@", @Size)
            
         CompilerCase #PB_OS_Linux
            If CachedLinuxDefaultFont = 0
               Protected *Settings = gtk_settings_get_default()
               Protected *FontNameStr, FontName$
               
               If *Settings
                  g_object_get(*Settings, "gtk-font-name", @*FontNameStr, 0)
                  If *FontNameStr
                     FontName$ = PeekS(*FontNameStr, -1, #PB_UTF8)
                     g_free(*FontNameStr)
                     CachedLinuxDefaultFont = pango_font_description_from_string(FontName$)
                  EndIf
               EndIf
               
               If CachedLinuxDefaultFont = 0
                  CachedLinuxDefaultFont = pango_font_description_from_string("Sans 10")
               EndIf
            EndIf
            ProcedureReturn CachedLinuxDefaultFont
      CompilerEndSelect
   EndProcedure
   
   Procedure.i GetGadgetFontSafe(Gadget.i)
      Protected FontID.i = 0
      
      If IsGadget(Gadget)
         FontID = GetGadgetFont(Gadget)
      EndIf
      
      If FontID = 0
         FontID = GetGadgetFont(#PB_Default)
      EndIf
      
      If FontID = 0
         FontID = GetSystemDefault()
      EndIf
      
      ProcedureReturn FontID
   EndProcedure
   
   Procedure.i IsValid(FontID.i)
      If FontID = 0 : ProcedureReturn #False : EndIf
      
      CompilerSelect #PB_Compiler_OS
         CompilerCase #PB_OS_Windows
            ProcedureReturn Bool(GetObjectType_(FontID) = #OBJ_FONT)
            
         CompilerCase #PB_OS_MacOS
            Protected NSFontClass.i = objc_getClass_("NSFont")
            If NSFontClass
               ProcedureReturn CocoaMessage(0, FontID, "isKindOfClass:", NSFontClass)
            EndIf
            ProcedureReturn #False
            
         CompilerCase #PB_OS_Linux
            If FontID > 0 And pango_font_description_get_family(FontID) <> 0
               ProcedureReturn #True
            EndIf
            ProcedureReturn #False
      CompilerEndSelect
   EndProcedure
   
   Procedure.s GetName(FontID.i)
      If FontID = 0 : FontID = GetSystemDefault() : EndIf
      If FontID = 0 : ProcedureReturn "" : EndIf
      
      CompilerSelect #PB_Compiler_OS
         CompilerCase #PB_OS_Windows
            Protected lf.LOGFONT
            If GetObject_(FontID, SizeOf(LOGFONT), @lf)
               ProcedureReturn PeekS(@lf\lfFaceName[0])
            EndIf
            
         CompilerCase #PB_OS_Linux
            Protected *Family = pango_font_description_get_family(FontID)
            If *Family
               ProcedureReturn PeekS(*Family, -1, #PB_UTF8)
            EndIf
            
         CompilerCase #PB_OS_MacOS
            Protected *NSString = CocoaMessage(0, FontID, "familyName")
            If *NSString
               Protected *UTF8 = CocoaMessage(0, *NSString, "UTF8String")
               If *UTF8
                  ProcedureReturn PeekS(*UTF8, -1, #PB_UTF8)
               EndIf
            EndIf
      CompilerEndSelect
      
      ProcedureReturn ""
   EndProcedure
   
   Procedure.i GetSize(FontID.i)
      If FontID = 0 : FontID = GetSystemDefault() : EndIf
      If FontID = 0 : ProcedureReturn 0 : EndIf
      
      CompilerSelect #PB_Compiler_OS
         CompilerCase #PB_OS_Windows
            Protected lf.LOGFONT, hDC.i, LogPixelsY.i, SizePt.i = 0
            If GetObject_(FontID, SizeOf(LOGFONT), @lf)
               hDC = GetDC_(0)
               If hDC
                  LogPixelsY = GetDeviceCaps_(hDC, #LOGPIXELSY)
                  ReleaseDC_(0, hDC)
                  If LogPixelsY > 0
                     SizePt = MulDiv_(Abs(lf\lfHeight), 72, LogPixelsY)
                  EndIf
               EndIf
               ; If SizePt <= 0 : SizePt = Abs(lf\lfHeight) : EndIf
               ProcedureReturn SizePt
            EndIf
            
         CompilerCase #PB_OS_Linux
            ProcedureReturn pango_font_description_get_size(FontID) / #PANGO_SCALE
            ;       CompilerCase #PB_OS_Linux
            ;             Protected   gVal.GValue
            ;             Protected.s StdFnt
            ;             g_value_init_(@gval, #G_TYPE_STRING)
            ;             g_object_get_property( gtk_settings_get_default_(), "gtk-font-name", @gval)
            ;             StdFnt= PeekS(g_value_get_string_(@gval), -1, #PB_UTF8)
            ;             g_value_unset_(@gval)
            ;             ProcedureReturn Val(StringField((StdFnt), 2, " "))
            
         CompilerCase #PB_OS_MacOS
            Protected FontSize.CGFloat
            CocoaMessage(@FontSize, FontID, "pointSize")
            ProcedureReturn Round(FontSize, #PB_Round_Nearest)
      CompilerEndSelect
      
      ProcedureReturn 0
   EndProcedure
   
   Procedure.i GetStyle(FontID.i)
      Protected Flags.i = 0
      If FontID = 0 : FontID = GetSystemDefault() : EndIf
      If FontID = 0 : ProcedureReturn 0 : EndIf
      
      CompilerSelect #PB_Compiler_OS
         CompilerCase #PB_OS_Windows
            Protected lf.LOGFONT
            If GetObject_(FontID, SizeOf(LOGFONT), @lf)
               If lf\lfWeight >= #FW_BOLD : Flags | #PB_Font_Bold : EndIf
               If lf\lfItalic              : Flags | #PB_Font_Italic : EndIf
               If lf\lfUnderline      : Flags | #PB_Font_Underline : EndIf
               If lf\lfStrikeOut       : Flags | #PB_Font_StrikeOut : EndIf
            EndIf
            
         CompilerCase #PB_OS_Linux
            If pango_font_description_get_weight(FontID) >= #PANGO_WEIGHT_BOLD
               Flags | #PB_Font_Bold
            EndIf
            If pango_font_description_get_style(FontID) = #PANGO_STYLE_ITALIC
               Flags | #PB_Font_Italic
            EndIf
            
         CompilerCase #PB_OS_MacOS
            Protected *FontManager = CocoaMessage(0, 0, "NSFontManager sharedFontManager")
            Protected Traits.i = CocoaMessage(0, *FontManager, "traitsOfFont:", FontID)
            If Traits & 2 : Flags | #PB_Font_Bold : EndIf
            If Traits & 1 : Flags | #PB_Font_Italic : EndIf
      CompilerEndSelect
      
      ProcedureReturn Flags
   EndProcedure
   
   Procedure.i GetWidth(FontID.i, Text$)
      Protected Width.i = 0
      If Text$ = "" : ProcedureReturn 0 : EndIf
      If FontID = 0 : FontID = GetSystemDefault() : EndIf
      
      If MeasureImage = 0
         MeasureImage = CreateImage(#PB_Any, 1, 1)
      EndIf
      
      If MeasureImage And StartDrawing(ImageOutput(MeasureImage))
         If FontID : DrawingFont(FontID) : EndIf
         Width = TextWidth(Text$)
         StopDrawing()
      EndIf
      
      ProcedureReturn Width
   EndProcedure
   
   Procedure.i GetHeight(FontID.i, Text$ = "Hg")
      Protected Height.i = 0
      If FontID = 0 : FontID = GetSystemDefault() : EndIf
      
      If MeasureImage = 0
         MeasureImage = CreateImage(#PB_Any, 1, 1)
      EndIf
      
      If MeasureImage And StartDrawing(ImageOutput(MeasureImage))
         If FontID : DrawingFont(FontID) : EndIf
         Height = TextHeight(Text$)
         StopDrawing()
      EndIf
      
      ProcedureReturn Height
   EndProcedure
   
   ; Приватный единый конструктор для обновления или создания #Font
   Procedure.i ChangeNumber(FontNumber.i, NewName$, NewSize.i, NewStyle.i)
      If IsFont(FontNumber) : FreeFont(FontNumber) : EndIf
      Protected font.i = LoadFont(FontNumber, NewName$, NewSize, NewStyle)
      If IsFont(FontNumber)
         ProcedureReturn FontNumber
      Else
         ProcedureReturn font
      EndIf
   EndProcedure
   
   Procedure.i ChangeName(FontNumber.i, SourceFontID.i, NewName$)
      Protected NewSize.i = GetSize(SourceFontID)
      Protected NewStyle.i = GetStyle(SourceFontID)
      If NewSize < 1 : NewSize = 10 : EndIf
      
      ProcedureReturn ChangeNumber(FontNumber, NewName$, NewSize, NewStyle)
   EndProcedure
   
   Procedure.i ChangeSize(FontNumber.i, SourceFontID.i, NewSize.i)
      Protected NewName$ = GetName(SourceFontID)
      Protected NewStyle.i = GetStyle(SourceFontID)
      If NewName$ = "" : NewName$ = "Arial" : EndIf
      If NewSize < 1 : NewSize = 1 : EndIf
      
      ProcedureReturn ChangeNumber(FontNumber, NewName$, NewSize, NewStyle)
   EndProcedure
   
   Procedure.i ChangeStyle(FontNumber.i, SourceFontID.i, NewStyle.i)
      Protected NewName$ = GetName(SourceFontID)
      Protected NewSize.i = GetSize(SourceFontID)
      If NewName$ = "" : NewName$ = "Arial" : EndIf
      If NewSize < 1 : NewSize = 10 : EndIf
      
      ProcedureReturn ChangeNumber(FontNumber, NewName$, NewSize, NewStyle)
   EndProcedure
   
   Procedure.i ChangeFont( font, name.s, size.a, style.q )
      
   EndProcedure
   
   Procedure.i Clone(FontNumber.i, SourceFontID.i, SizeDelta.i = 0, AddFlags.i = 0, RemoveFlags.i = 0)
      If SourceFontID = 0 Or SourceFontID = #PB_Default
         SourceFontID = GetGadgetFontSafe(#PB_Default)
      EndIf
      
      Protected Name$ = GetName(SourceFontID)
      Protected NewSize.i = GetSize(SourceFontID) + SizeDelta
      Protected NewFlags.i = (GetStyle(SourceFontID) | AddFlags) & (~RemoveFlags)
      
      If Name$ = "" : Name$ = "Arial" : EndIf
      If NewSize < 1 : NewSize = 1 : EndIf
      
      ProcedureReturn ChangeNumber(FontNumber, Name$, NewSize, NewFlags)
   EndProcedure
EndModule

;-
CompilerIf #PB_Compiler_IsMainFile
   CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
      Procedure _GetGadgetFont(Gadget)
         If Gadget =- 1
            Protected fs.CGFloat 
            CocoaMessage(@fs,0,"NSFont systemFontSize") : fs - 1 ; ??? - 1 
            ProcedureReturn CocoaMessage(0, 0, "NSFont systemFontOfSize:@", @fs) 
         Else
            ProcedureReturn GetGadgetFont(Gadget)
         EndIf
      EndProcedure
      
      Macro GetGadgetFont(Gadget)
         _GetGadgetFont(Gadget)
      EndMacro
   CompilerEndIf
   
   Define m.s = #LF$, Text.s = "Standard"+ m.s +"Button Button"+ m.s +"(horizontal)"
   
   fontsize = 18-Bool(#PB_Compiler_OS=#PB_OS_Windows)*4-Bool(#PB_Compiler_OS=#PB_OS_Linux)*5
   
   ; bad
   ;LoadFont(0, "MS Shell Dlg", fontsize) ; xp - default
   ;LoadFont(0, "Menta", fontsize)
   ;LoadFont(0, "Cantarell", fontsize) ; linux - default
   ;LoadFont(0, "Bernard MT Condensed", fontsize)
   ;LoadFont(0, "FreeSerif", fontsize)
   
   ; good
   ;LoadFont(0, "Arial", fontsize)
   ;LoadFont(0, "Arial Unicode MS", fontsize)
   ;LoadFont(0, "Helvetica", fontsize)
   ;LoadFont(0, "Helvetica Neue", fontsize)
   ;LoadFont(0, "Charter", fontsize)
   ;LoadFont(0, "Tahoma", fontsize)
   LoadFont(0, "Courier", fontsize) ; in windows bed
   
   FontID = FontID(0)
   ; FontID = GetGadgetFont(#PB_Default)
   
   CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
      Define fontsize2.CGFloat = 0.0; boldSystemFontOfSize ; fontWithSize
                                    ;FontManager = CocoaMessage(0, 0, "NSFontManager sharedFontManager")
      CocoaMessage(@FontSize2,0,"NSFont systemFontSize")
      ;FontID = CocoaMessage(0, 0, "NSFont systemFontOfSize:@", @"") ; 13
      ;FontID = CocoaMessage(0, 0, "NSFont controlContentFontOfSize:@", @"") ; 12
      Debug "systemFontSize "+fontsize2
   CompilerEndIf
   
   Debug ""+fontsize +" "+ Font::GetSize(FontID)+" - "+Font::GetName(FontID)
   
   Procedure draw_text(X, Y, Text.s, align=0, rotate=0)
      Static Width,Height
      Protected i, count = CountString(Text, #LF$)
      X=DesktopScaledX(X)
      Y=DesktopScaledY(Y)
      Protected w = DesktopScaledX(240)
      
      For i = 0 To count 
         String.s = StringField(Text, i+1, #LF$) 
         text_width = TextWidth(String)
         text_height = TextHeight(String)
         
         If align = 2
            text_x = X + (w-text_width)
         ElseIf align = 1
            text_x = X + (w-text_width)/2
         Else
            text_x = X
         EndIf
         
         text_y = Y+(text_height+1) * i 
         
         DrawingMode(#PB_2DDrawing_Transparent)
         DrawRotatedText(text_x, text_y-1, String, rotate,  $ff000000)
         
         DrawingMode(#PB_2DDrawing_Outlined)
         Box(text_x, text_y, text_width, text_height, $ffff0000)
         Box(X, Y, Width, Height, $ffff0000)
      Next
   EndProcedure
   
   ;
   Define w=DesktopScaledX(450)
   Define h=DesktopScaledY(300)
   If OpenWindow(0, 0, 0, 450, 300, "2DDrawing Example", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
      If CreateImage(0, w, h) And StartDrawing(ImageOutput(0))
         DrawingFont(FontID)
         
         DrawingMode(#PB_2DDrawing_Transparent)
         Box(0, 0, w, h, RGB(230, 230, 230))
         
         draw_text(30,30,Text,0,0)
         draw_text(100,30,Text, 1,0)
         draw_text(170,30,Text, 2,0)
         
         StopDrawing() 
         ImageGadget(0, 0, 0, 200, 200, ImageID(0))
      EndIf
      
      Repeat
         Event = WaitWindowEvent()
      Until Event = #PB_Event_CloseWindow
   EndIf
CompilerEndIf


CompilerIf #PB_Compiler_IsMainFile
   ;XIncludeFile "Font.pbi"
   
   If OpenWindow(0, 0, 0, 360, 180, "Тест модуля Font", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
      TextGadget(0, 20, 20, 320, 25, "Исходный системный текст")
      TextGadget(1, 20, 55, 320, 35, "Увеличенный жирный заголовок")
      TextGadget(2, 20, 100, 320, 25, "Только курсив от системного")
      
      ; 1. Получаем безопасный хендл шрифта первого гаджета
      Define hSysFont.i = Font::GetGadgetFontSafe(0)
      
      ; 2. Читаем свойства по отдельности
      Debug "Шрифт ОС: " + Font::GetName(hSysFont)
      Debug "Размер ОС: " + Str(Font::GetSize(hSysFont)) + " pt"
      Debug "Ширина ОС: " + Str(Font::GetWidth(hSysFont, "Увеличенный жирный заголовок")) + " pt"
      Debug "Высота ОС: " + Str(Font::GetHeight(hSysFont)) + " pt"
      Debug "Валидный хендл? " + Str(Font::IsValid(hSysFont))
      
      ; 3. Создаем производные шрифты PureBasic
      Define TitleFont.i  = Font::Clone(#PB_Any, hSysFont, 4, #PB_Font_Bold)
      Define ItalicFont.i = Font::ChangeStyle(#PB_Any, hSysFont, #PB_Font_Italic)
      
      If TitleFont  : SetGadgetFont(1, FontID(TitleFont))  : EndIf
      If ItalicFont : SetGadgetFont(2, FontID(ItalicFont)) : EndIf
      
      Repeat : Until WaitWindowEvent() = #PB_Event_CloseWindow
      
      ; Освобождаем созданные шрифты PB при закрытии окна
      If IsFont(TitleFont)  : FreeFont(TitleFont)  : EndIf
      If IsFont(ItalicFont) : FreeFont(ItalicFont) : EndIf
   EndIf
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 339
; FirstLine = 54
; Folding = j0u844-44bt8---
; EnableXP
; DPIAware