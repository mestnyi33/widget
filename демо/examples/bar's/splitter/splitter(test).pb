#ide_path = "../../../../"
;
EnableExplicit
;
;- ENUMs
#_DD_CreateNew = 1<<1
#_DD_reParent = 1<<2
#_DD_Group = 1<<3
#_DD_CreateCopy = 1<<4
;
; properties items
Enumeration Properties
   #_pi_group_COMMON 
   #_pi_ID 
   #_pi_CLASS
   #_pi_TEXT
   #_pi_IMAGE
   ;
   #_pi_ALIGN
   #_pi_X
   #_pi_Y
   #_pi_WIDTH
   #_pi_HEIGHT
   ;
   #_pi_group_VIEW 
   #_pi_FLAG
   #_pi_CURSOR
   #_pi_HIDE
   #_pi_DISABLE
   ;
   #_pi_FONT
   #_pi_FONTSIZE
   #_pi_FONTSTYLE
   ;
   #_pi_COLOR
   #_pi_COLORTYPE
   #_pi_COLORSTATE
   #_pi_COLORALPHA
   #_pi_COLORBLUE
   #_pi_COLORGREEN
   #_pi_COLORRED
EndEnumeration

; events items
Enumeration Properties
   #_ei_leftdown
   #_ei_leftup
   #_ei_left1Click
   #_ei_left2Click
   #_ei_left3Click
   #_ei_rightdown
   #_ei_rightup
   #_ei_right1Click 
   #_ei_right2Click 
   #_ei_right3Click 
   #_ei_middledown
   #_ei_middleup 
   #_ei_enter
   #_ei_leave 
   #_ei_move   
   #_ei_wheel
   #_ei_change
   #_ei_status
   #_ei_scroll
   #_ei_focus
   #_ei_lostfocus
   #_ei_resize 
   #_ei_free
   #_ei_drop
   #_ei_dragStart     
   #_ei_keydown 
   #_ei_keyup 
   #_ei_keyinput
   #_ei_close 
   #_ei_minimize  
   #_ei_maximize 
   #_ei_restore
EndEnumeration

; bar items
Enumeration 
   #_tb_group_select = 1
   
   #_tb_group_left = 3
   #_tb_group_right
   #_tb_group_top
   #_tb_group_bottom
   #_tb_group_width
   #_tb_group_height
   
   #_tb_align_left
   #_tb_align_right
   #_tb_align_top
   #_tb_align_bottom
   #_tb_align_center
   
   #_tb_widget_paste
   #_tb_widget_delete
   #_tb_widget_copy
   #_tb_widget_cut
   
   #_tb_file_run
   #_tb_file_new
   #_tb_file_open
   #_tb_file_save
   #_tb_file_SAVEAS
   #_tb_QUIT
   
   #_tb_LNG
   #_tb_lng_ENG
   #_tb_lng_RUS
   #_tb_lng_FRENCH
   #_tb_lng_GERMAN
EndEnumeration

;- GLOBALs
Global ide_window, 
       ide_g_canvas, 
       ide_g_inspector_VIEW

Global ide_SPLITTER =- 1

Global ide_root,
       ide_main_SPLITTER,
       ide_designer_SPLITTER, 
       ide_TOOLBAR_container, 
       ide_TOOLBAR, 
       ide_menu_LENGUAGE,
       ide_MENU

Global ide_debug_SPLITTER,
       ide_debug_VIEW

Global ide_design_PANEL, 
       ide_design_MDI,
       ide_design_CODE, 
       ide_design_HIASM 

Global ide_help_SPLITTER, 
       ide_help_VIEW

Global ide_inspector_SPLITTER,
       ide_inspector_PANEL, ide_inspector_PANELBUTTON, 
       ide_inspector_VIEW, 
       ide_inspector_PROPERTIES, 
       ide_inspector_EVENTS


Global ide_element_PANEL,
       ide_all_ELEMENTS

Global group_select
Global group_drag

Global ColorState
Global ColorType 

Global enum_object = 0
Global enum_image = 0
Global enum_font = 0
Global pb_object$ = "";"Gadget"


Global font_properties = LoadFont( #PB_Any, "", 12 )
Global NewMap EventsString.s( )
Global NewMap GetObject.s( )
;

; Structure _s_LINE
;    type$
;    pos.i
;    len.i
;    String.s
;    
;    ; id$
;    func$
;    arg$
; EndStructure
; Structure _s_PARSER
;    List *line._s_LINE( )
; EndStructure
; Global *parser._s_PARSER = AllocateStructure( _s_PARSER )
;*parser\Line( ) = AllocateStructure( _s_LINE )

;
;- DECLAREs
Declare   Properties_SetItemText( *splitter, item, Text.s )
Declare.s Properties_GetItemText( *splitter, item )
Declare   Properties_Updates( *object, type$ )
;
Declare   new_widget_events( )
Declare   new_widget_create( *parent, type$, X.l,Y.l, Width.l=#PB_Ignore, Height.l=#PB_Ignore, text$="", Param1=0, Param2=0, Param3=0, Flag.q = 0 )
Declare   new_widget_add( *parent, type$, X.l,Y.l, Width.l=#PB_Ignore, Height.l=#PB_Ignore, Flag = 0 )
Declare   ide_inspector_VIEW_ADD_ITEMS( *new )
;
Declare.s Generate_Code( *parent )
;
Declare$  FindArguments( string$, len, *start.Integer = 0, *stop.Integer = 0 ) 
Declare   MakeCallFunction( str$, arg$, findtext$ )
Declare   GetArgIndex( text$, len, caret, mode.a = 0 )
Declare$  GetWord( text$, len, caret )
;
Declare$  FindFunctions( string$, len, *start.Integer = 0, *stop.Integer = 0 ) 
Declare   NumericString( string$ )
Declare   MakeLine( *mdi, string$, findtext$ )
Declare   MakeID( class$, *rootParent )
;
;
Declare   AddFont( key$, name$, size, style )
Declare.s GetFontName( font.i )
Declare.a GetFontSize( font.i )
Declare.q GetFontStyle( font.i )
; Declare   SetFontName( font.i, name.s )
; Declare   SetFontSize( font.i, size.a )
; Declare   SetFontStyle( font.i, style.q )
Declare   ChangeFont( font, name.s, size.a, style.q )
Declare   ChangeFontSize( *this, size )
Declare   ChangeFontStyle( *this, style.q )
;
Declare   AddImages( Image )
Declare   AddImage( key$, file$, flags = 0 )
Declare   ChangeImage( img )
Declare$  GetImageKey( img )
Declare$  GetImageFile( img )
;
;- INCLUDEs
XIncludeFile #ide_path + "widgets.pbi"
;XIncludeFile #ide_path + "temp.pbi"
; XIncludeFile "C:\Users\user\Downloads\Compressed\widget-edb230c0138ebd33deacbac9440577a00b5affa7\widget-edb230c0138ebd33deacbac9440577a00b5affa7\widgets.pbi"
; Procedure.i GetFontColor( *this.structures::_s_WIDGET )
;    ProcedureReturn GetColor( *this, constants::#__FrontColor )
; EndProcedure
; Procedure   SetFontColor( *this.structures::_s_WIDGET, color.i )
;    ProcedureReturn SetColor( *this, constants::#__FrontColor, color )
; EndProcedure


XIncludeFile #ide_path + "include/helper/anchorbox.pbi"
XIncludeFile #ide_path + "IDE/include/helper/imageeditor.pbi"
CompilerIf #PB_Compiler_IsMainFile
   XIncludeFile #ide_path + "IDE/code.pbi"
CompilerEndIf

;
;- USES
UseWidgets( )
UsePNGImageDecoder( )
; test_docursor = 1
; test_changecursor = 1
; test_setcursor = 1
; test_delete = 1

;test_focus_draw = 3
;test_draw_area = 1
; test_canvas_focus_draw = 1
; test_focus_set = 1
; test_changecursor = 1
;test_iclip = 1
;test_clip = 1


Global PreviewRunning, PreviewProgramName$

Procedure RunPreview(SourceCode$)
   If SourceCode$ = "" : ProcedureReturn : EndIf
   Protected TempFileName$, hTempFile
   Protected CompilerPath$, CompilPreview, CompilPreviewOutput$
   Protected PreviewProgramName$, Flags$, PreviewRunning
   
   ; АВТОМАТИЧЕСКОЕ ОПРЕДЕЛЕНИЕ ПУТИ ПОД ВСЕ ОС
   CompilerIf #PB_Compiler_OS = #PB_OS_Windows
      CompilerPath$ = #PB_Compiler_Home + "Compilers\pbcompiler.exe"
   CompilerElseIf #PB_Compiler_OS = #PB_OS_MacOS
      ; На macOS #PB_Compiler_Home обычно указывает внутрь пакета Contents/Resources/
      CompilerPath$ = #PB_Compiler_Home + "compilers/pbcompiler"
   CompilerElseIf #PB_Compiler_OS = #PB_OS_Linux
      ; На Linux папка compilers лежит в корне установленного PureBasic
      CompilerPath$ = #PB_Compiler_Home + "compilers/pbcompiler"
   CompilerEndIf
   
   ; Проверка наличия компилятора
   If FileSize(CompilerPath$) <= 0
      MessageRequester("Preview Error", "pbcompiler was not found.", #PB_MessageRequester_Error | #PB_MessageRequester_Ok)
      ProcedureReturn
   EndIf
   
   ; Запись временного файла в безопасную системную директорию (работает на Windows, Mac и Linux)
   TempFileName$ = GetTemporaryDirectory() + "preview_temp.pb"
   PreviewProgramName$ = GetTemporaryDirectory() + "preview_app"
   
   hTempFile = CreateFile(#PB_Any, TempFileName$, #PB_UTF8)
   If hTempFile
      ; --- АВТОМАТИЧЕСКОЕ ДОПОЛНЕНИЕ КОДА ПРЕВЬЮ + САМООЧИСТКА ---
      SourceCode$ = "  CompilerIf #PB_Compiler_OS = #PB_OS_MacOS" + #CRLF$ +
                    "    CocoaMessage(0, CocoaMessage(0, 0, " + Chr(34) + "NSApplication sharedApplication" + Chr(34) + "), " + Chr(34) + "activateIgnoringOtherApps:" + Chr(34) + ", #True)" + #CRLF$ +
                    "  CompilerEndIf" + #CRLF$ +
                    "" + SourceCode$ + #CRLF$ +
                    "" + #CRLF$ ;+
                                ;                     "; --- БЛОК АВТОМАТИЧЕСКОЙ САМООЧИСТКИ ПОСЛЕ ЦИКЛА ---" + #CRLF$ +
                                ;       "CompilerIf #PB_Compiler_OS = #PB_OS_Windows" + #CRLF$ +
                                ;                                                       "  ; Трюк для Windows: удаление через командную строку после закрытия .exe" + #CRLF$ +
                                ;       "  RunProgram(" + Chr(34) + "cmd.exe" + Chr(34) + ", " + Chr(34) + "/c ping 127.0.0.1 -n 2 > nul & del " + #DQUOTE$ + PreviewProgramName$ + #DQUOTE$ + Chr(34) + ", " + Chr(34) + Chr(34) + ", #PB_Program_Hide)" + #CRLF$ +
                                ;                         "CompilerElse" + #CRLF$ +
                                ;                         "  ; На Mac и Linux файл можно удалить напрямую" + #CRLF$ +
                                ;       "  DeleteFile(" + Chr(34) + PreviewProgramName$ + Chr(34) + ")" + #CRLF$ +
                                ;                         "CompilerEndIf"
      
      WriteStringFormat(hTempFile, #PB_UTF8)
      WriteStringN(hTempFile, SourceCode$)
      CloseFile(hTempFile)
      
      ; Формирование флагов сборки под конкретную ОС
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
         PreviewProgramName$ + ".exe"
         Flags$ = #DQUOTE$ + TempFileName$ + #DQUOTE$ + " /EXE " + #DQUOTE$ + PreviewProgramName$ + #DQUOTE$ + " /XP /DPIAWARE"
      CompilerElse
         ; Для macOS и Linux используется одинаковый синтаксис -o
         Flags$ = #DQUOTE$ + TempFileName$ + #DQUOTE$ + " -o " + #DQUOTE$ + PreviewProgramName$ + #DQUOTE$
      CompilerEndIf
      
      CompilPreview = RunProgram(CompilerPath$, Flags$, "", #PB_Program_Hide | #PB_Program_Open | #PB_Program_Read | #PB_Program_Error)
      
      If CompilPreview
         ; Безопасное чтение логов без зависания процесса (кроссплатформенно)
         While ProgramRunning(CompilPreview)
            If AvailableProgramOutput(CompilPreview)
               CompilPreviewOutput$ + ReadProgramString(CompilPreview) + #CRLF$
            Else
               Delay(10)
            EndIf
         Wend
         ; Дочитываем поток ошибок (критично для C-бэкенда в PureBasic 6.xx)
         CompilPreviewOutput$ + ReadProgramError(CompilPreview)
         
         If ProgramExitCode(CompilPreview) <> 0
            CloseProgram(CompilPreview)
            DeleteFile(TempFileName$)
            MessageRequester("Preview Error", "Fail to compile:" + #CRLF$ + CompilPreviewOutput$, #PB_MessageRequester_Error | #PB_MessageRequester_Ok)
         Else
            CloseProgram(CompilPreview)
            DeleteFile(TempFileName$)
            
            ; Запуск готового превью
            If FileSize(PreviewProgramName$) > 0
               PreviewRunning = RunProgram(PreviewProgramName$, "", "", #PB_Program_Open)
               
               ; Обратите внимание: на Unix-системах (Mac/Linux) скомпилированный файл 
               ; останется во временной папке, пока запущено превью.
            Else
               MessageRequester("Preview Error", "Compiled file not found.", #PB_MessageRequester_Error | #PB_MessageRequester_Ok)
            EndIf
         EndIf
      Else
         MessageRequester("Preview Error", "Failed to start compiler.", #PB_MessageRequester_Error | #PB_MessageRequester_Ok)
      EndIf
   EndIf
EndProcedure

;
;- PUBLICs
Procedure.s BoolToStr( val )
   If (val) > 0
      ProcedureReturn "True"
   Else ; If (val) = 0
      ProcedureReturn "False"
   EndIf
EndProcedure

Procedure   StrToBool( STR.s )
   If STR = "True"
      ProcedureReturn 1
   ElseIf STR = "False"
      ProcedureReturn 0
   EndIf
EndProcedure

;-
Procedure   is_parent_item( *this._s_WIDGET, item )
   Protected result
   PushItem(*this)
   If SelectItem( *this, item)
      result = *this\__rows( )\childrens 
   EndIf
   PopItem(*this)
   ProcedureReturn result
EndProcedure

;-
Procedure ReplaceText( *this._s_WIDGET, find$, replace$, NbOccurrences.b = 0 )
   Protected code$ = GetText( *this )
   
   If NbOccurrences
      code$ = ReplaceString( code$, find$, replace$, #PB_String_CaseSensitive, FindString( code$, find$ ), NbOccurrences )
   Else
      code$ = ReplaceString( code$, find$, replace$, #PB_String_CaseSensitive )
   EndIf
   
   If code$
      SetText( *this, code$ )
   EndIf
   
   ; Debug *this\class
EndProcedure

Procedure   ReplaceArg( *object._s_WIDGET, argument, replace$ )
   Protected find$, count, caret
   
   Select argument
      Case 0
         SetClass( *object, replace$ )
         ;
         Properties_Updates( *object, "Class" )
         
      Case 1                              ; id
         Debug "  ------ id"
         
      Case 2,3,4,5 
         Select argument
            Case 2 : Resize( *object, Val( replace$ ), #PB_Ignore, #PB_Ignore, #PB_Ignore)
            Case 3 : Resize( *object, #PB_Ignore, Val( replace$ ), #PB_Ignore, #PB_Ignore)
            Case 4 : Resize( *object, #PB_Ignore, #PB_Ignore, Val( replace$ ), #PB_Ignore)
            Case 5 : Resize( *object, #PB_Ignore, #PB_Ignore, #PB_Ignore, Val( replace$ ))
         EndSelect
         
      Case 6 
         replace$ = StringField( replace$, 1, ")" )
         replace$ = Trim( replace$ )
         replace$ = Trim( replace$, Chr('"') )
         ;
         SetText( *object, replace$ ) 
         ;
         Properties_Updates( *object, "Text" )
         
   EndSelect
   
EndProcedure

;-
Procedure   SetFlag_( *this._s_WIDGET, flags.q )
   If *this\type = #__type_ComboBox
      ;       If *this\ComboBar( )
      ;          Flag( *this\ComboBar( ), flags, 1 )
      ;       EndIf
   EndIf
   
   Flag( *this, flags, 1 )
EndProcedure

;-
Declare   Properties_Events( )
Declare   PropertiesButton_Events( )
Declare   Properties_Status( *splitter._s_WIDGET, *this._s_WIDGET, item )

;-
Procedure$  PropertiesButton_GetText( *this._s_WIDGET )
   
EndProcedure

Procedure   PropertiesButton_SetText( *this._s_WIDGET, Text$)
  
EndProcedure

Procedure   PropertiesButton_AddItem( *this._s_WIDGET, item, Text.s )
   
EndProcedure

Procedure   PropertiesButton_Change( *this._s_WIDGET, item )
   
EndProcedure

Procedure   PropertiesButton_Free( *this._s_WIDGET )
  
EndProcedure

Procedure   PropertiesButton_Hide( *this._s_WIDGET )
   
EndProcedure

Procedure   PropertiesButton_Resize( *this._s_WIDGET )
   
EndProcedure
Declare Properties_Change( *splitter._s_WIDGET )
Procedure   PropertiesButton_Create( *parent._s_WIDGET, item )
   
EndProcedure

Procedure   PropertiesButton_ChangeItemState( *this._s_WIDGET, Item.l, State.b )
  
EndProcedure

Procedure   PropertiesButton_Events( )
    ProcedureReturn #PB_Ignore
EndProcedure

;-
Procedure   Properties_Change( *splitter._s_WIDGET )
   
EndProcedure

Procedure   Properties_Status( *splitter._s_WIDGET, *this._s_WIDGET, item )
   
EndProcedure

Procedure   Properties_Display( *splitter._s_WIDGET, *this._s_WIDGET, item )
   
EndProcedure

Procedure   Properties_HideItem( *splitter._s_WIDGET, item, state )
 
EndProcedure

Procedure.s Properties_GetItemText( *splitter._s_WIDGET, item )
   
EndProcedure

Procedure   Properties_SetItemText( *splitter._s_WIDGET, item, Text.s )
   
EndProcedure

Procedure   Properties_AddItem( *splitter._s_WIDGET, item, Text.s, Type=0, mode=0 )
  
EndProcedure

Procedure   Properties_Create( X,Y,Width,Height, Flag=0 )
   Protected position = 90
   Protected tflag.q = #__FLAG_NoLines|#__FLAG_Transparent|#__FLAG_BorderLess;|#__FLAG_gridlines
   Protected *g1._s_WIDGET = Tree(0,0,0,0, tflag)
   Protected *g2._s_WIDGET = Tree(0,0,0,0, tflag|#__FLAG_NoButtons)
   ;    *g1\padding\x = 10
   ;    *g2\padding\x = 10
   Protected._s_WIDGET *g = *g1
   ;    ;*g\padding\x = DPIScaled(20)
   ;     ;*g\fs[1] = DPIScaled(20)
   ;     ;Resize(*g, #PB_Ignore, #PB_Ignore, 100, #PB_Ignore )
   ;     SetColor(*g, #PB_Gadget_BackColor,  $D4C8C8C8)
   ;     
   ;     *g = *g2
   ;    ;*g\padding\x = DPIScaled(20)
   ;     ;*g\fs[1] = DPIScaled(20)
   ;     ;Resize(*g, #PB_Ignore, #PB_Ignore, 100, #PB_Ignore )
   ;     SetColor(*g, #PB_Gadget_BackColor,  $D4C8C8C8)
   
   Protected *splitter._s_WIDGET = Splitter(X,Y,Width,Height, *g1,*g2, Flag|#__FLAG_Transparent|#PB_Splitter_Vertical|#PB_Splitter_Separator )
   SetAttribute(*splitter, #PB_Splitter_FirstMinimumSize, position )
   SetAttribute(*splitter, #PB_Splitter_SecondMinimumSize, position )
   Protected font = LoadFont( #PB_Any, "Helvetica", 9, #PB_Font_Bold | #PB_Font_Italic )
   If font
      ;SetFont(*splitter, font)
      SetFont(*g1, font)
      SetFont(*g2, font)
   EndIf
   ;
   *splitter\bar\btn\size = DPIScaled(1)
   *splitter\bar\btn\size + Bool( *splitter\bar\btn\size % 2 )
   *Splitter\bar\btn\round = 0;  DPIScaled(1)
                              ;*splitter\bar\btn\color\back = $D4C8C8C8
   SetState(*splitter, DPIScaled(position) ) ; похоже ошибка DPI
   
   ;
   SetClass(*g1\scroll\v, "first_v")
   SetClass(*g1\scroll\h, "first_h")
   SetClass(*g2\scroll\v, "second_v")
   SetClass(*g2\scroll\h, "second_h")
   
   ;
   Hide( *g1\scroll\v, 1 )
   Hide( *g1\scroll\h, 1 )
   Hide( *g2\scroll\h, 1 )
   
   ; CloseList( )
   
   SetColor( *splitter, #PB_Gadget_BackColor, -1, #PB_All )
   SetColor( *g1, #PB_Gadget_LineColor, $D4C8C8C8)
   SetColor( *g2, #PB_Gadget_LineColor, $D4C8C8C8)
   
   ;
   Bind(*g1, @Properties_Events( ))
   Bind(*g2, @Properties_Events( ))
   
   ; draw и resize отдельно надо включать пока поэтому вот так
   Bind(*g2, @Properties_Events( ), #__EVENT_Resize)
   ;  Bind(*g2, @Properties_Events( ), #__EVENT_Draw)
   
   ProcedureReturn *splitter
EndProcedure

Procedure   Properties_Events( )
   Static *test
   Protected._s_ROW *row
   Protected._s_WIDGET *g = EventWidget( )
   Protected __event = WidgetEvent( )
   Protected __item = WidgetEventItem( )
   Protected __data = WidgetEventData( )
   
   Protected *g1._s_WIDGET = GetAttribute( *g\parent, #PB_Splitter_FirstGadget)
   Protected *g2._s_WIDGET = GetAttribute( *g\parent, #PB_Splitter_SecondGadget)
   
   Select WidgetEvent( )
      Case #__EVENT_FOCUS
         If Not IsContainer(*g)
            If Not EnteredButton( )
               *row = WidgetEventData( )
               If *row
                  If SetState( *g, *row\index ):DoEvents( *g, #__EVENT_StatusChange, *row\rindex, *row )
                     If *row\data
                        *test = Properties_Display( *g\parent, *g, *row\index )
                     EndIf
                  EndIf
               EndIf
            EndIf
         EndIf
         
         SetActive( *test)
         
      Case #__EVENT_Change
         If Not MousePress( ) 
            *row = WidgetEventData( )
            If *row
               If Not *row\data
                  If *row\focus
                     Properties_Status( GetParent(*g), *g, WidgetEventItem( ))
                  EndIf
               EndIf
               ;
               If *g\RowFocused( )
                  If *g\RowFocused( )\ColorState( ) = #__s_3
                     *g\RowFocused( )\ColorState( ) = #__s_2
                  EndIf
               EndIf
            EndIf
         EndIf
         
      Case #__EVENT_Up
         If Not EnteredButton( )
            If MouseDrag( ) 
               *row = EnteredRow(*g)
               If *row 
                  If *row\data
                     *test = Properties_Display( *g\parent, *g, *row\index )
                     SetActive( *test )
                  EndIf
               EndIf
            EndIf
         EndIf
         
      Case #__EVENT_StatusChange
         If *g1 = *g
            If EnteredButton( ) ; Expanded/Collapsed
               If SetItemState( *g2, WidgetEventItem( ), WidgetEventData( ))
                  PropertiesButton_Hide( *test )
               EndIf
            EndIf
         EndIf
         ;
         Properties_Status( *g\parent, *g, WidgetEventItem( ))
         
      Case #__EVENT_ScrollChange
         Select *g
            Case *g1 
               If GetState( *g2\scroll\v ) <> WidgetEventData( )
                  SetState(*g2\scroll\v, WidgetEventData( ) )
               EndIf
            Case *g2 
               If GetState( *g1\scroll\v ) <> WidgetEventData( )
                  SetState(*g1\scroll\v, WidgetEventData( ) )
               EndIf
               ;
               PropertiesButton_Resize( *test ) 
         EndSelect
         
      Case #__EVENT_Resize
         If *g = *g2
            PropertiesButton_Resize( *test )
         EndIf
         
   EndSelect
   
   ProcedureReturn #PB_Ignore
EndProcedure

Procedure   Properties_Updates( *object._s_WIDGET, type$ )
 EndProcedure


;-
Procedure HideBarButtons( *this._s_WIDGET, state )
   ;    HideItem( *this, #_tb_group_left, state )
   ;    HideItem( *this, #_tb_group_right, state )
   ;    HideItem( *this, #_tb_group_top, state )
   ;    HideItem( *this, #_tb_group_bottom, state )
   ;    HideItem( *this, #_tb_group_height, state )
   ;    HideItem( *this, #_tb_group_width, state )
   
   DisableBarButton( *this, #_tb_group_left, state )
   DisableBarButton( *this, #_tb_group_right, state )
   DisableBarButton( *this, #_tb_group_top, state )
   DisableBarButton( *this, #_tb_group_bottom, state )
   DisableBarButton( *this, #_tb_group_height, state )
   DisableBarButton( *this, #_tb_group_width, state )
EndProcedure


Global NewList *copy._s_WIDGET( )
Global copy_x,copy_y

Procedure  new_widget_copy( )
   copy_x = 0
   copy_y = 0
   ClearList( *copy( ) )
   
   ;    If a_focused( )\anchors
   AddElement( *copy( ) ) 
   *copy.allocate( widget, ( ) )
   *copy( ) = a_focused( )
   ;    Else
   ;       
   ;       ; CopyList( a_group( ), *copy( ) )
   ;       
   ;    EndIf
   ;    
EndProcedure

Procedure  new_widget_paste( )
   If ListSize( *copy( ) )
      copy_x + mouse( )\steps
      copy_y + mouse( )\steps
      
      ForEach *copy( )
         Debug ""+*copy( )\class +" "+ 
               *copy( )\x[#__c_container] +" "+ 
               *copy( )\y[#__c_container] +" "+  
               *copy( )\width[#__c_frame] +" "+ 
               *copy( )\height[#__c_frame]
         
         
         new_widget_add( *copy( )\parent, 
                         ClassFromType(*copy( )\type), 
                         X(*copy( ), #__c_container)+copy_x,
                         Y(*copy( ), #__c_container)+copy_y, 
                         Width(*copy( ), #__c_frame),
                         Height(*copy( ), #__c_frame), *copy( )\flagmask )
         
      Next
      
      ; ClearList( *copy( ) )
   EndIf
EndProcedure

Procedure new_widget_delete( *this._s_WIDGET  )
   If *this <> ide_design_MDI
      ; we delete the object itself
      ; and all its children
      Free( @*this )
      a_focused( ) = 0
      a_entered( ) = 0
   EndIf
EndProcedure

Procedure new_widget_add( *parent._s_widget, type$, X.l,Y.l, Width.l=#PB_Ignore, Height.l=#PB_Ignore, Flag = 0 )
   Protected *new._s_widget
   ; flag.i | #__FLAG_NoFocus
   
   If *parent 
      ; OpenList( *parent, CountItems( *parent ) - 1 )
      *new = new_widget_create( *parent, type$, X,Y, Width, Height, "", 0,100,0, Flag )
      
      If *new
         If LCase(type$) = "panel"
            AddItem( *new, -1, type$+"_item_0" )
         EndIf
         
         ide_inspector_VIEW_ADD_ITEMS( *new )
         
         If Not Flag & #__FLAG_NoFocus 
            If IsContainer( *new )
               If is_window_( *new )
                  a_set(*new, #__a_full, (14))
               Else
                  a_set(*new, #__a_full, (10))
               EndIf 
            Else
               a_set(*new, #__a_full)
            EndIf
         EndIf
         ; CloseList( )
      EndIf
   EndIf
   
   ProcedureReturn *new
EndProcedure

Procedure new_widget_create( *parent._s_widget, type$, X.l,Y.l, Width.l=#PB_Ignore, Height.l=#PB_Ignore, text$="", Param1=0, Param2=0, Param3=0, Flag.q = 0 )
   Protected *new._s_widget
   ; flag.i | #__FLAG_NoFocus
   Protected newtype$
   
   If *parent > 0 
      OpenList( *parent, CountItems( *parent ) - 1 )
      type$ = LCase( Trim( type$ ) )
      
      ; defaul width&height
      If type$ = "scrollarea" Or
         type$ = "container" Or
         type$ = "panel"
         
         If Width = #PB_Ignore
            Width = 200
         EndIf
         If Height = #PB_Ignore
            Height = 150
         EndIf
         
         If Param3 = 0
            If type$ = "scrollarea"
               Param1 = Width
               Param2 = Height
               Param3 = DPIUnScaled( mouse( )\steps )
            EndIf
         EndIf
         
      Else
         If Width = #PB_Ignore
            Width = 100
         EndIf
         If Height = #PB_Ignore
            Height = 30
         EndIf
      EndIf
      
      ; create elements
      Select type$
         Case "window"   
            If GetType( *parent ) = #__type_MDI
               *new = AddItem( *parent, #PB_Any, text$, - 1, Flag | #PB_Window_NoActivate )
               Resize( *new, X, Y, Width, Height )
            Else
               Flag | #PB_Window_SystemMenu | #PB_Window_MaximizeGadget | #PB_Window_MinimizeGadget | #PB_Window_NoActivate
               *new = Window( X,Y,Width,Height, text$, Flag, *parent )
            EndIf
            ; SetFrame( *new, 0)
            
         Case "scrollarea"  : *new = ScrollArea( X,Y,Width,Height, Param1, Param2, Param3, Flag ) : CloseList( ) ; 1 
                                                                                                                 ; SetFrame( *new, 30)
            SetBackgroundColor( *new, $74F6FE )
         Case "container"   : *new = Container( X,Y,Width,Height, Flag ) : CloseList( )
         Case "panel"       : *new = Panel( X,Y,Width,Height, Flag ) : CloseList( )
            ; SetFrame( *new, 0)
            
         Case "button"        : *new = Button(       X, Y, Width, Height, text$, Flag ) 
         Case "string"        : *new = String(       X, Y, Width, Height, text$, Flag )
         Case "text"          : *new = Text(         X, Y, Width, Height, text$, Flag )
         Case "checkbox"      : *new = CheckBox(     X, Y, Width, Height, text$, Flag ) 
            ; Case "web"           : *new = Web(          X, Y, Width, Height, text$, flag )
         Case "explorerlist"  : *new = ExplorerList( X, Y, Width, Height, text$, Flag )                                                                           
            ; Case "explorertree"  : *new = ExplorerTree( X, Y, Width, Height, text$, flag )                                                                           
            ; Case "explorercombo" : *new = ExplorerCombo(X, Y, Width, Height, text$, flag )                                                                          
         Case "frame"         : *new = Frame(        X, Y, Width, Height, text$, Flag )                                                                                  
            
            ; Case "date"          : *new = Date(         X, Y, Width, Height, text$, Param1, flag )         ; 2            
         Case "hyperlink"     : *new = HyperLink(    X, Y, Width, Height, text$, Param1, Flag )                                                          
         Case "listicon"      : *new = ListIcon(     X, Y, Width, Height, text$, Param1, Flag )                                                       
            
         Case "scroll"        : *new = Scroll(       X, Y, Width, Height, Param1, Param2, Param3, Flag )  ; bar                                                             
            
         Case "progress"      : *new = Progress(     X, Y, Width, Height, Param1, Param2, Flag )          ; bar                                                           
         Case "track"         : *new = Track(        X, Y, Width, Height, Param1, Param2, Flag )          ; bar                                                                           
         Case "spin"          : *new = Spin(         X, Y, Width, Height, Param1, Param2, Flag )                                                                             
         Case "splitter"      : *new = Splitter(     X, Y, Width, Height, Param1, Param2, Flag )                                                                         
         Case "mdi"           : *new = MDI(          X, Y, Width, Height, Flag )  ;  , Param1, Param2                                                                          
         Case "image"         : *new = Image(        X, Y, Width, Height, Param1, Flag )                                                                                                     
         Case "buttonimage"   : *new = ButtonImage(  X, Y, Width, Height, Param1, Flag )                                                                                                 
            
            ; Case "calendar"      : *new = Calendar(     X, Y, Width, Height, Param1, flag )                 ; 1                                                 
            
         Case "listview"      : *new = ListView(     X, Y, Width, Height, Flag )                                                                                                                       
         Case "combobox"      : *new = ComboBox(     X, Y, Width, Height, Flag ) 
         Case "editor"        : *new = Editor(       X, Y, Width, Height, Flag )                                                                                                                          
         Case "tree"          : *new = Tree(         X, Y, Width, Height, Flag )                                                                                                                            
            ; Case "canvas"        : *new = Canvas(       X, Y, Width, Height, flag )                                                                                                                          
            
         Case "option"        : *new = Option(       X, Y, Width, Height, text$ )
            ; Case "scintilla"     : *new = Scintilla(    X, Y, Width, Height, Param1 )
            ; Case "shortcut"      : *new = Shortcut(     X, Y, Width, Height, Param1 )
         Case "ipaddress"     : *new = IPAddress(    X, Y, Width, Height )
            
      EndSelect
      
      If *new
         ; Debug ""+*parent\class +" "+ *new\class
         ;\\ первый метод формирования названия переменной
         newtype$ = type$+"_"+CountType( *new )
         ;Debug ""+*parent +" "+ newtype$
         ;\\ второй метод формирования названия переменной
         ;          If *parent = ide_design_MDI
         ;             newtype$ = ClassFromType( *new\type )+"_"+CountType( *new , 2 )
         ;          Else
         ;             newtype$ = ClassFromType( *parent\type )+"_"+CountType( *parent, 2 )+"_"+Class( *new )+"_"+CountType( *new , 2 )
         ;          EndIf
         ;\\
         SetClass( *new, UCase(newtype$) )
         SetText( *new, newtype$ )
         
         ;
         If IsContainer( *new )
            EnableDrop( *new, #PB_Drop_Private, #PB_Drag_Copy, #_DD_CreateNew|#_DD_reParent|#_DD_CreateCopy|#_DD_Group )
            ;           EnableDrop( *new, #PB_Drop_Private, #PB_Drag_Copy, #_DD_CreateNew )
            ;           EnableDrop( *new, #PB_Drop_Private, #PB_Drag_Copy, #_DD_reParent )
            ;           EnableDrop( *new, #PB_Drop_Private, #PB_Drag_Copy, #_DD_CreateCopy )
            ;           EnableDrop( *new, #PB_Drop_Private, #PB_Drag_Copy, #_DD_Group )
            If is_window_( *new )
               Protected *imagelogo = CatchImage( #PB_Any, ?imagelogo ); group_bottom )
                                                                       ;                CompilerIf #PB_Compiler_DPIAware
                                                                       ;                   ResizeImage(*imagelogo, DPIScaled(ImageWidth(*imagelogo)), DPIScaled(ImageHeight(*imagelogo)), #PB_Image_Raw)
                                                                       ;                CompilerEndIf
               
               ;                If AddImages( *imagelogo )
               ;                   ;images( )\file$ = ReplaceString( #PB_Compiler_Home, "\", "/" ) + "ide/include/images/group/group_bottom.png"
               ;                   images( )\file$ = "ide/include/images/group/group_bottom.png"
               ;                   images( )\id$ = "*imagelogo"
               ;                EndIf
               
               SetImage( *new, *imagelogo )
               
               ;                If Not flag & #__FLAG_NoFocus 
               ;                   a_set(*new, #__a_full, (14))
               ;                EndIf
               SetBackColor( *new, $FFECECEC )
               ;
               Properties_Updates( *new, "Resize" )
               Bind( *new, @new_widget_events( ) )
            Else
               ;                If Not flag & #__FLAG_NoFocus 
               ;                   a_set(*new, #__a_full, (10))
               ;                EndIf
               ;                ;SetBackColor( *new, $FFF1F1F1 )
            EndIf 
            
            ; 
            *new\ChangeColor = 0
         Else
            ;             If Not flag & #__FLAG_NoFocus 
            ;                a_set(*new, #__a_full)
            ;             EndIf
         EndIf
         
         Bind( *new, @new_widget_events( ), #__EVENT_Resize )
      EndIf
      
      CloseList( ) 
   EndIf
   
   ProcedureReturn *new
EndProcedure

Procedure new_widget_events( )
   Protected *new
   Protected __item
   Protected *g._s_WIDGET = EventWidget( )
   Protected __event = WidgetEvent( )
   Static anchors_group_show
   
   Select __event 
         ; disable buttons state
      Case #__EVENT_Close, #__EVENT_Maximize, #__EVENT_Minimize
         ProcedureReturn #False
         ;
      Case #__EVENT_Free
         If Not ( ide_design_MDI = *g )
            ; Debug "  do free "+item
            Define key$ = RemoveString( GetClass(*g), "#"+ClassFromType( GetType(*g))+"_" )
            ; remove items 
            RemoveItem( ide_inspector_VIEW, GetData(*g)) 
            ; after remove items 
            If *g = a_focused( )
               Protected i, CountItems = CountItems( ide_inspector_VIEW ) 
               If CountItems 
                  ; update widget data item
                  For i = 0 To CountItems - 1
                     SetData( GetItemData( ide_inspector_VIEW, i ), i )
                  Next 
                  ;
                  ; set anchor focus
                  Define active_item = GetState( ide_inspector_VIEW )
                  If active_item >= 0
                     Define *newFocus = GetItemData( ide_inspector_VIEW, active_item)
                     If *newFocus
                        a_set( *newFocus )
                     EndIf
                  EndIf
               EndIf
            EndIf
            
            ;
            DeleteMapElement( GetObject( ), key$)
         EndIf
         ;
      Case #__EVENT_Focus
         __item = GetData(*g)
         ;
         If Not ( ide_design_MDI = *g )
            ; Debug  ""+GetFocus(*g)  +" "+ GetClass(*g)
            If a_focused( ) = *g
               If GetState( ide_inspector_VIEW ) = __item
                  ;Debug "FOCUS "+ __item  +" "+ GetClass(*g)
               Else
                  ;Debug "CHANGE "+ __item  +" "+ GetClass(*g)
                  If IsGadget( ide_g_inspector_VIEW )
                     SetGadgetState( ide_g_inspector_VIEW, __item )
                  EndIf
                  SetState( ide_inspector_VIEW, __item )
               EndIf
               
               ; чтобы всегда рисовался фокус
               SetItemColor( ide_inspector_VIEW, __item, #__backcolor, GetColor(ide_inspector_VIEW, #__backcolor, 2), 0, 3)
               SetItemColor( ide_inspector_VIEW, __item, #__frontcolor, GetColor(ide_inspector_VIEW, #__frontcolor, 2), 0, 3)
               
               Properties_Updates( *g, "Focus" )
            EndIf
         EndIf
         ;
      Case #__EVENT_LeftDown
         If ( ide_design_MDI = *g )
            If Not a_focused( )
               If GetState( ide_inspector_VIEW ) > 0
                  Debug "select reset "+*g\class
                  SetState( ide_inspector_VIEW, - 1 )
               EndIf
            EndIf
         EndIf
         ;
         If IsContainer(*g)
            If GetState( ide_all_ELEMENTS ) > 0 
               If mouse( )\selector
                  mouse( )\selector\dotted = 0
               EndIf
            EndIf
         EndIf
         ;
         If *g\anchors
            If Not *g\anchors\group\show
               If anchors_group_show
                  anchors_group_show = #False
                  Debug "group hide"
                  HideBarButtons( ide_TOOLBAR, #True )
                  ;
                  Define i, state
                  For i = 0 To CountItems( ide_inspector_VIEW )
                     If i <> GetData(*g)
                        state = GetItemState( ide_inspector_VIEW, i )
                        If state & #PB_Tree_Selected
                           SetItemState( ide_inspector_VIEW, i, state &~ #PB_Tree_Selected )
                        EndIf
                     EndIf
                  Next
               EndIf
            EndIf
         EndIf
         ;
      Case #__EVENT_LeftUp
         If IsContainer(*g)
            If Not MouseDrag( )
               If GetState( ide_all_ELEMENTS) > 0
                  new_widget_add( *g, GetText( ide_all_ELEMENTS ), GetMouseX(*g), GetMouseY(*g))
               EndIf
            EndIf
         EndIf
         ;
         If a_anchors( )\group\show
            If Not *g\anchors\group\show
               anchors_group_show = 1
               Debug "group show"
               HideBarButtons( ide_TOOLBAR, #False )
               ;
               If StartEnum(*g)
                  If widget( )\anchors\group\show
                     SetItemState( ide_inspector_VIEW, GetData( widget( )), #PB_Tree_Selected )
                  EndIf
                  StopEnum( )
               EndIf
            EndIf
         EndIf
         
         ;
         ;
         ;D&D
         ;
      Case #__EVENT_DragStart
         If is_drag_move( )
            If DragDropPrivate( #_DD_reParent )
               ChangeCursor( *g, #PB_Cursor_Arrows )
            EndIf
         Else
            If IsContainer(*g) 
               If MouseEnter(*g)
                  If Not a_index( )
                     If GetState( ide_all_ELEMENTS ) > 0 
                        If DragDropPrivate( #_DD_CreateNew )
                           ChangeCursor( *g, #PB_Cursor_Cross )
                        EndIf
                     Else
                        If DragDropPrivate( #_DD_Group )
                           ChangeCursor( *g, #PB_Cursor_Cross )
                        EndIf
                     EndIf
                  EndIf
               EndIf
            EndIf
         EndIf
         ;
      Case #__EVENT_Drop
         Select DropPrivate( )
            Case #_DD_Group
               Debug " ----- DD_group ----- " + GetClass(*g)
               
               ;             Case #_DD_reParent
               ;                Debug " ----- DD_move ----- " +GetClass(Pressed( )) +" "+ Entered(  )\class
               ;                If SetParent( Pressed( ), Entered(  ) )
               ;                   Protected i = 3 : Debug "re-parent "+ GetClass(Pressed( )\parent) +" "+ Pressed( )\x[i] +" "+ Pressed( )\y[i] +" "+ Pressed( )\width[i] +" "+ Pressed( )\height[i]
               ;                EndIf
               
            Case #_DD_CreateNew 
               Debug " ----- DD_new ----- "+ GetText( ide_all_ELEMENTS ) +" "+ DropX( ) +" "+ DropY( ) +" "+ DropWidth( ) +" "+ DropHeight( )
               new_widget_add( *g, GetText( ide_all_ELEMENTS ), DropX( ), DropY( ), DropWidth( ), DropHeight( ) )
               
            Case #_DD_CreateCopy
               Debug " ----- DD_copy ----- " + GetText( Pressed( ) )
               
               ;            *new = new_widget_add( *g, GetClass( Pressed( ) ), 
               ;                         X( Pressed( ) ), Y( Pressed( ) ), Width( Pressed( ) ), Height( Pressed( ) ) )
               
               *new = new_widget_add( *g, DropText( ), DropX( ), DropY( ), DropWidth( ), DropHeight( ) )
               SetText( *new, "Copy_"+ DropText( ) )
               
         EndSelect
         ;
      Case #__EVENT_MouseMove
         If GetState( ide_all_ELEMENTS ) > 0 
            If IsContainer(*g) 
               If MouseEnter(*g)
                  If MousePress( )
                     ; disable drop 
                     If GetState( ide_all_ELEMENTS ) = 1
                        If *g = ide_design_MDI  
                        Else
                           If Drag( )\enter = 1
                              Drag( )\enter = 0
                           EndIf
                        EndIf
                     Else
                        If *g = ide_design_MDI  
                           If Drag( )\enter = 1
                              Drag( )\enter = 0
                           EndIf
                        Else
                        EndIf
                     EndIf
                  Else
                     ;                      If GetCursor( ) < 255
                     ;                         Debug " mouse enter to change cursor " 
                     ;                         ChangeCursor( *g, Cursor::Create( ImageID( GetItemData( ide_all_ELEMENTS, GetState( ide_all_ELEMENTS ) ) ) ))
                     ;                         a_set(*g)
                     ;                      EndIf
                  EndIf
               EndIf
            EndIf
         EndIf
         
         ; enter
      Case #__EVENT_MouseEnter
         If GetState( ide_all_ELEMENTS ) > 0 
            If Not MousePress( )
               If IsContainer(*g) 
                  If *g\anchors
                     Debug "ë-cursor "+GetState( ide_all_ELEMENTS )
                     SetCursor( *g, Cursor::Create( ImageID( GetItemData( ide_all_ELEMENTS, GetState( ide_all_ELEMENTS )))))
                  EndIf
               EndIf
            EndIf
         EndIf
         
         ; leave
      Case #__EVENT_MouseLeave
         If GetState( ide_all_ELEMENTS ) > 0 
            If Not MousePress( )
               If IsContainer(*g) 
                  ; Передаем ID Canvas-гаджета и текущий курсор виджета
                  ; Функция Free сама зачистит GetMemory у Канваса и удалит курсор из ОС
                  ;If Cursor::Free( *g\root\canvas\gadgetID, GetCursor(*g) )
                  ; Сбрасываем курсоры в самой системе виджетов на дефолтные
                  SetCursor( *g, *g\cursor[1] )
                  ;   ChangeCursor( *g, 0 )
                  ;EndIf
               EndIf
            EndIf
         EndIf
         ;
      Case #__EVENT_Resize
         ; Debug  ""+GetFocus(*g)  +" "+ GetClass(*g)
         If a_focused( ) = *g
            Properties_Updates( *g, "Resize" )
         EndIf
         ;
      Case #__EVENT_CursorChange
         ; Debug "CURSOR events"
         ProcedureReturn #PB_Cursor_Default
         ;
   EndSelect
   
   
   ;\\
   If __event = #__EVENT_Drop  Or 
      __event = #__EVENT_RightUp Or
      __event = #__EVENT_KeyUp Or
      __event = #__EVENT_LeftUp
      ;
      ; end new create
      If Not keyboard( )\key[1]
         If GetState( ide_all_ELEMENTS ) > 0 
            If GetCursor( ) <> GetCursor(*g) 
               Debug " reset cursor " 
               ChangeCursor( *g, GetCursor(*g))
            EndIf
            SetState( ide_all_ELEMENTS, 0 )
         EndIf
      EndIf
   EndIf
   
   ; отключаем дальнейшую обработку всех событий
   ; а также события кнопок окна (Close, Maximize, Minimize)
   ProcedureReturn #PB_Ignore
EndProcedure

;-
;- LENGUAGE
#lng_NEW$                      = "New"
#lng_OPEN$                     = "Open"
#lng_SAVE$                     = "Save"
#lng_MENU$                     = "Menu"
#lng_QUIT$                     = "Quit"
#lng_SAVEAS$                   = "Save as..."
#lng_RUN$                      = "Run"
#lng_FORM$                     = "Form"
#lng_CODE$                     = "Code"
#lng_ELEMENTS$                 = "Elements"
#lng_PROPERTIES$               = "Properties"
#lng_EVENTS$                   = "Events"
#lng_LENGUAGE$                 = "Lenguage"
#lng_MESSAGE$                  = "Message"
#lng_MESSAGE_EXIT_QUESTION$    = "Are you sure you want to go out?"

LoadLng( "../IDE/lng.ini" )

;
Procedure ide_Lng_change( lng_TYPE=0 )
   If ChangeLng(lng_TYPE)
      ; Debug "  LNG CHANGE "+lng_TYPE
      ;
      SetBarItemText( ide_TOOLBAR, 0, lng(#lng_Menu$))
      SetBarItemText( ide_TOOLBAR, #_tb_file_new, lng(#lng_NEW$))
      SetBarItemText( ide_TOOLBAR, #_tb_file_open, lng(#lng_OPEN$))
      SetBarItemText( ide_TOOLBAR, #_tb_file_save, lng(#lng_SAVE$))
      SetBarItemText( ide_TOOLBAR, #_tb_file_run, "["+UCase(lng(#lng_RUN$))+"]")
      SetBarItemText( ide_TOOLBAR, #_tb_LNG, "["+UCase(lng(#lng_LENGUAGE$))+"]")
      ;
      SetBarItemText( ide_MENU, #_tb_file_new, lng(#lng_NEW$)+" (Ctrl+N)")
      SetBarItemText( ide_MENU, #_tb_file_open, lng(#lng_OPEN$)+" (Ctrl+O)")
      SetBarItemText( ide_MENU, #_tb_file_save, lng(#lng_SAVE$)+" (Ctrl+S)")
      SetBarItemText( ide_MENU, #_tb_file_SAVEAS, lng(#lng_SAVEAS$))
      SetBarItemText( ide_MENU, #_tb_QUIT, lng(#lng_QUIT$))
      ;
      ; SetItemText( ide_inspector_PANEL, 0, lng(#lng_ELEMENTS$))
      SetItemText( ide_inspector_PANEL, 0, lng(#lng_PROPERTIES$))
      SetItemText( ide_inspector_PANEL, 1, lng(#lng_EVENTS$))
      
      SetItemText( ide_design_PANEL, 0, lng(#lng_FORM$))
      SetItemText( ide_design_PANEL, 1, lng(#lng_CODE$))
      SetItemText( ide_design_PANEL, 2, "V-"+lng(#lng_CODE$))
      
      
      Protected info = GetAttribute( ide_inspector_PROPERTIES, #PB_Splitter_FirstGadget )
      If info
         SetItemText( info, #_pi_group_COMMON, UCase(lng("Common")))
         SetItemText( info, #_pi_ALIGN, UCase(lng("LAYOUT")))
         SetItemText( info, #_pi_group_VIEW, UCase(lng("View")))
         
         SetItemText( info, #_pi_CLASS, lng("Class"))
         
         SetItemText( info, #_pi_COLOR, UCase(lng("Color")))
         SetItemText( info, #_pi_COLORALPHA, lng("ColorAlpha"))
         SetItemText( info, #_pi_COLORBLUE, lng("ColorBlue"))
         SetItemText( info, #_pi_COLORGREEN, lng("ColorGreen"))
         SetItemText( info, #_pi_COLORRED, lng("ColorRed"))
         SetItemText( info, #_pi_COLORSTATE, lng("ColorState"))
         SetItemText( info, #_pi_COLORTYPE, lng("ColorType"))
         
         SetItemText( info, #_pi_FONT, UCase(lng("Font")))
         SetItemText( info, #_pi_FONTSIZE, lng("FontSize"))
         SetItemText( info, #_pi_FONTSTYLE, lng("FontStyle"))
         
         SetItemText( info, #_pi_DISABLE, lng("Disable"))
         SetItemText( info, #_pi_FLAG, lng("Flag"))
         SetItemText( info, #_pi_HIDE, lng("Hide"))
         
         SetItemText( info, #_pi_X, lng("X"))
         SetItemText( info, #_pi_Y, lng("Y"))
         SetItemText( info, #_pi_WIDTH, lng("Width"))
         SetItemText( info, #_pi_HEIGHT, lng("Height"))
         
         SetItemText( info, #_pi_IMAGE, lng("Image"))
         SetItemText( info, #_pi_TEXT, lng("Text"))
         If lng_TYPE = 0
            SetState(ide_inspector_PROPERTIES, 80)
         ElseIf lng_TYPE = 1
            SetState(ide_inspector_PROPERTIES, 140)
         ElseIf lng_TYPE = 2
         ElseIf lng_TYPE = 3
         EndIf
      EndIf
      
      ;\\
      If lng_TYPE = 0
         DisableBarButton( ide_menu_LENGUAGE, #_tb_lng_ENG, #True )
         DisableBarButton( ide_menu_LENGUAGE, #_tb_lng_RUS, #False )
         DisableBarButton( ide_menu_LENGUAGE, #_tb_lng_GERMAN, #False )
         DisableBarButton( ide_menu_LENGUAGE, #_tb_lng_FRENCH, #False )
      ElseIf lng_TYPE = 1
         DisableBarButton( ide_menu_LENGUAGE, #_tb_lng_RUS, #True )
         DisableBarButton( ide_menu_LENGUAGE, #_tb_lng_ENG, #False )
         DisableBarButton( ide_menu_LENGUAGE, #_tb_lng_GERMAN, #False )
         DisableBarButton( ide_menu_LENGUAGE, #_tb_lng_FRENCH, #False )
      ElseIf lng_TYPE = 2
         DisableBarButton( ide_menu_LENGUAGE, #_tb_lng_FRENCH, #True )
         DisableBarButton( ide_menu_LENGUAGE, #_tb_lng_ENG, #False )
         DisableBarButton( ide_menu_LENGUAGE, #_tb_lng_RUS, #False )
         DisableBarButton( ide_menu_LENGUAGE, #_tb_lng_GERMAN, #False )
      ElseIf lng_TYPE = 3
         DisableBarButton( ide_menu_LENGUAGE, #_tb_lng_GERMAN, #True )
         DisableBarButton( ide_menu_LENGUAGE, #_tb_lng_ENG, #False )
         DisableBarButton( ide_menu_LENGUAGE, #_tb_lng_RUS, #False )
         DisableBarButton( ide_menu_LENGUAGE, #_tb_lng_FRENCH, #False )
      EndIf
   EndIf
EndProcedure

;-
Procedure ide_mdi_clears( )
   ; Очишаем текст
   ClearItems( ide_design_CODE ) 
   ; TEMP
   ClearItems( ide_debug_VIEW ) 
   ;
   ; удаляем всех детей у MDI (то есть освобождаем его)
   Free( ide_design_MDI )
   ;
   ; переключаем на форму 
   SetState( ide_design_PANEL, 0 )
   ;
   ; затем показываем гаджеты для добавления
   SetState( ide_inspector_PANEL, 0 )
EndProcedure

#File = 0
;
Procedure   ide_file_new( )
   ; очищаем MDI
   ide_mdi_clears( )
   ;
   ; затем создаем новое окно
   Define form = new_widget_add( ide_design_MDI, "window", 7, 7, 400, 250 )
   ;    SetPosition( form, #PB_List_After, ide_design_CODE )
   ;    
   ;    Debug "---"
   ;    ForEach widget(  )
   ;       If IsChild(widgets( ), ide_design_PANEL) 
   ;          Debug ""+widgets( )\class +" "+ widget( )\level +" "+ widget( )\tabindex
   ;       EndIf
   ;    Next
   ;    Debug "---"
   
EndProcedure

Procedure   ide_file_open(Path$) ; Открытие файла
   Protected Text$, String$
   
   If Path$
      Debug "Открываю файл '"+Path$+"'"
      ClearDebugOutput( )
      ;
      ; очищаем MDI
      ide_mdi_clears( )
      ;
      If ReadFile( #File, Path$ ) ; Если файл можно прочитать, продолжаем...
         Define Text$ = ReadString( #File, #PB_File_IgnoreEOL ) ; чтение целиком содержимого файла
         FileSeek( #File, 0 )                                   ; 
         
         While Eof( #File ) = 0 ; Цикл, пока не будет достигнут конец файла. (Eof = 'Конец файла')
            String$ = ReadString( #File ) ; Построчный просмотр содержимого файла
            String$ = RemoveString( String$, "?" ) ; https://www.purebasic.fr/english/viewtopic.php?t=86467
            
            MakeLine( ide_design_MDI, String$, Text$ )
         Wend
         
         ;          
         ;          ForEach *parser\Line()
         ;             Debug *parser\Line()\func$ +"?"+ *parser\Line()\arg$
         ;          Next
         ;          ;
         ;          ;          ;
         ;          ;          Text$ = ReadString( #File, #PB_File_IgnoreEOL ) ; чтение целиком содержимого файла
         ;          ;
         ;          ; bug hides
         ;          If Not Hide( ide_design_CODE )
         ;             SetText( ide_design_CODE, Generate_Code( ide_design_MDI ) )
         ;          EndIf
         ;
         
         Define code$ = Generate_Code( ide_design_MDI )
         code$ = Mid( code$, FindString( code$, "Procedure Open_" ))
         code$ = Mid( code$, 1, FindString( code$, "EndProcedure" ))+"ndProcedure"
         SetText( ide_debug_VIEW, code$ )
         
         ;
         CloseFile(#File) ; Закрывает ранее открытый файл
         Debug "..успешно"
         ProcedureReturn 1
      Else
         ProcedureReturn 0
      EndIf
   Else
      ProcedureReturn 1
   EndIf 
EndProcedure

Procedure   ide_file_save(Path$) ; Процедура сохранения файла
   Protected Space$, Text$
   Protected len, Length, Position, Object
   
   If Path$
      ClearDebugOutput()
      Debug "Сохраняю файл '"+Path$+"'"
      
      ;
      If #PB_MessageRequester_Yes = Message("Как вы хотите сохранить",
                                            " Нажмите OK чтобы сохранить PUREBASIC код"+#LF$+
                                            " Нажмите NO чтобы сохранить WIDGET коде", #PB_MessageRequester_YesNo)
         Text$ = Generate_Code( ide_design_MDI )
      Else
         Text$ = GetText( ide_design_CODE )
      EndIf
      
      ;
      If CreateFile( #File, Path$, #PB_UTF8 )
         ; TruncateFile( #File )
         
         WriteStringFormat( #File, #PB_UTF8 )
         WriteString( #File, Text$, #PB_UTF8 )
         CloseFile( #File )
         
         Debug "..успешно"
         ProcedureReturn 1
      Else
         ProcedureReturn 0
      EndIf
   Else
      ProcedureReturn 1
   EndIf
EndProcedure

;-
Procedure.S ide_help_VIEW_elements(Class.s)
   Protected Result.S
   
   Class = UCase(Class)
   
   Select TypeFromClass(Class)
      Case 0
         Result.S = "[" +Class+ "] - Элемент не выбран"
         
      Case #__type_Date
         Result.S = "Первая строка"+#CRLF$+
                    "Вторая строка"
         
      Case #__type_Window
         Result.S = "[" +Class+ "] - Это окно"
         
      Case #__type_Button
         Result.S = "[" +Class+ "] - Это кнопка"
         
      Case #__type_ButtonImage
         Result.S = "[" +Class+ "] - Это кнопка картинка"
         
      Case #__type_CheckBox
         Result.S = "[" +Class+ "] - Это переключатель"
         
      Case #__type_ComboBox
         Result.S = "[" +Class+ "] - Это выподающий список"
         
      Case #__type_Image
         Result.S = "[" +Class+ "] - Это картинка"
         
      Case #__type_Calendar
         Result.S = "[" +Class+ "] - Это календарь"
         
      Case #__type_Canvas
         Result.S = "[" +Class+ "] - Это холст для рисования"
         
      Case #__type_Container
         Result.S = "[" +Class+ "] - Это контейнер для других элементов"
         
      Case #__type_Editor
         Result.S ="[" +Class+ "] - Это многострочное поле ввода"
         
      Default
         Result.S = "[" +Class+ "] - не реализованно"
         
   EndSelect
   
   ProcedureReturn Result.S
EndProcedure

Procedure   ide_inspector_VIEW_ADD_ITEMS( *new._s_widget )
   Protected *parent._s_widget, Param1, Param2, Param3, newClass.s = GetClass( *new )
   
   If ide_inspector_VIEW
      If *new
         *parent = GetParent( *new )
         ;
         ; get new add position & sublevel
         Protected i, count, sublevel, position
         count = CountItems( ide_inspector_VIEW )
         position = GetData( *parent ) 
         ;
         For i = 0 To count - 1
            Position = ( i+1 )
            
            If *parent = GetItemData( ide_inspector_VIEW, i ) 
               SubLevel = GetItemAttribute( ide_inspector_VIEW, i, #PB_Tree_SubLevel ) + 1
               Continue
            EndIf
            
            If SubLevel > GetItemAttribute( ide_inspector_VIEW, i, #PB_Tree_SubLevel )
               Position = i
               Break
            EndIf
         Next 
         
         ; set new widget data
         SetData( *new, position )
         
         ; update new widget data item ;????
         If count > position
            For i = position To count - 1
               SetData( GetItemData( ide_inspector_VIEW, i ), i + 1 )
            Next 
         EndIf
         
         ; get image associated with class
         Protected img =- 1
         count = CountItems( ide_all_ELEMENTS )
         For i = 0 To count - 1
            If LCase( ClassFromType( GetType(*new))) = LCase( GetItemText( ide_all_ELEMENTS, i ))
               img = GetItemData( ide_all_ELEMENTS, i )
               Break
            EndIf
         Next  
         
         ; add to inspector
         AddItem( ide_inspector_VIEW, position, newClass.s, img, sublevel )
         SetItemData( ide_inspector_VIEW, position, *new )
         ; SetItemState( ide_inspector_VIEW, position, #PB_tree_selected )
         ; SetState( ide_inspector_VIEW, position )
         
         If IsGadget( ide_g_inspector_VIEW )
            AddGadgetItem( ide_g_inspector_VIEW, position, newClass.s, ImageID(img), SubLevel )
            SetGadgetItemData( ide_g_inspector_VIEW, position, *new )
            ; SetGadgetItemState( ide_g_inspector_VIEW, position, #PB_tree_selected )
            SetGadgetState( ide_g_inspector_VIEW, position ) ; Bug
         EndIf
         
         ; Debug  " pos "+position + "   ( Debug >> "+ #PB_Compiler_Procedure +" ( "+#PB_Compiler_Line +" ) )"
      EndIf
   EndIf
   
   ProcedureReturn *new
EndProcedure

Procedure.i ide_all_ELEMENTS_ADD_ITEMS( *id, Directory$, Type )
   Protected position
   Protected ZipFile$ = Directory$ + "SilkTheme.zip"
   
   ClearItems( *id )
   
   If Type = 0 : Type = #PB_All : EndIf
   
   ; Проверка пути к файлу темы
   If FileSize( ZipFile$ ) < 1
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
         ZipFile$ = #PB_Compiler_Home + "themes\SilkTheme.zip"
      CompilerElse
         ZipFile$ = #PB_Compiler_Home + "themes/SilkTheme.zip"
      CompilerEndIf
      If FileSize( ZipFile$ ) < 1
         MessageRequester( "Designer Error", "Themes\SilkTheme.zip Not found...", #PB_MessageRequester_Error | #PB_MessageRequester_Ok )
         End
      EndIf
   EndIf
   
   If FileSize( ZipFile$ ) > 0
      CompilerIf #PB_Compiler_Version > 522
         UseZipPacker( )
      CompilerEndIf
      
      Protected PackEntryName.s, ImageSize, *memory, Image, ZipFile, name$
      ZipFile = OpenPack( #PB_Any, ZipFile$, #PB_PackerPlugin_Zip )
      
      If ZipFile  
         If ExaminePack( ZipFile )
            While NextPackEntry( ZipFile )
               
               If PackEntryType( ZipFile ) = #PB_Packer_File
                  PackEntryName.s = PackEntryName( ZipFile )
                  ImageSize = PackEntrySize( ZipFile )
                  
                  If ImageSize > 0
                     *memory = AllocateMemory( ImageSize )
                     If *memory
                        UncompressPackMemory( ZipFile, *memory, ImageSize )
                        
                        ; Заменяем расширение
                        PackEntryName.s = ReplaceString( PackEntryName.s, ".png", "" )
                        
                        ; Преобразование специфических имен под стандарт vd_
                        If PackEntryName.s = "application_form" : PackEntryName.s = "vd_windowgadget"    : EndIf
                        If PackEntryName.s = "page_white_edit"   : PackEntryName.s = "vd_scintillagadget" : EndIf
                        
                        ; Проверяем, относится ли файл к гаджетам дизайнера
                        If FindString( Left( PackEntryName.s, 3 ), "vd_" )
                           PackEntryName.s = ReplaceString( PackEntryName.s, "vd_", "" )
                           PackEntryName.s = ReplaceString( PackEntryName.s, "gadget", "" )
                           PackEntryName.s = ReplaceString( PackEntryName.s, "bar", "" )
                           PackEntryName = LCase( PackEntryName.s )
                           
                           ; Форматируем имя элемента (Первая буква заглавная)
                           name$ = UCase( Left( PackEntryName.s, 1 ) ) + Right( PackEntryName.s, Len( PackEntryName.s ) - 1 )
                           position = -1
                           ; Обработка курсора (добавляется жестко на позицию 0)
                           If FindString( PackEntryName, "cursor" )
                              position = 0
                              ; Группировка и фильтрация по Type
                           ElseIf FindString( PackEntryName, "window" ) Or FindString( PackEntryName, "panel" ) Or FindString( PackEntryName, "container" ) Or FindString( PackEntryName, "scrollarea" ) Or FindString( PackEntryName, "splitter" )
                              If Type = 1 Or Type = #PB_All 
                                 name$ = ReplaceString( name$, "area", "Area", #PB_String_NoCase )
                              Else
                                 name$ = ""
                              EndIf
                              
                           ElseIf FindString( PackEntryName, "button" ) Or FindString( PackEntryName, "option" ) Or FindString( PackEntryName, "checkbox" ) Or FindString( PackEntryName, "combobox" )
                              If Type = 2 Or Type = #PB_All 
                                 name$ = ReplaceString( name$, "image", "Image", #PB_String_NoCase )
                                 name$ = ReplaceString( name$, "box", "Box", #PB_String_NoCase )
                              Else
                                 name$ = ""
                              EndIf
                              
                           ElseIf FindString( PackEntryName, "image" )
                              If Type <> #PB_All : name$ = "" : EndIf
                              
                           ElseIf FindString( PackEntryName, "string" ) Or FindString( PackEntryName, "text" )
                              If Type <> 3 And Type <> #PB_All : name$ = "" : EndIf
                              
                           ElseIf FindString( PackEntryName, "progress" ) Or FindString( PackEntryName, "track" ) Or FindString( PackEntryName, "spin" )
                              If Type <> 4 And Type <> #PB_All : name$ = "" : EndIf
                              
                           ElseIf FindString( PackEntryName, "tree" ) Or FindString( PackEntryName, "listview" )
                              If Type <> #PB_All : name$ = "" : EndIf
                              
                           Else
                              name$ = ""
                           EndIf
                           
                           ; Единая точка добавления для всех остальных элементов
                           If name$
                              Image = CatchImage( #PB_Any, *memory, ImageSize )
                              If Image
                                 AddItem( *id, position, name$, Image )
                                 SetItemData( *id, CountItems( *id ) - 1, Image )
                              EndIf
                           EndIf
                        EndIf    
                        
                        FreeMemory( *memory )
                     EndIf
                  EndIf
               EndIf
               
            Wend  
         EndIf
         
         ;Debug 555
         SetState( *id, 0 )
         ;Debug 666
         ClosePack( ZipFile )
      EndIf
   EndIf
EndProcedure

;-
Procedure   ide_menu_events(  )
   Protected *g._s_WIDGET = EventWidget( ), BarButton = WidgetEventItem( )
   Protected transform, move_x, move_y
   Static NewList *copy._s_WIDGET( )
   
   ; Debug "ide_menu_events "+BarButton
   
   Select BarButton
      Case #_tb_QUIT
         PostClose( *g\root )
         
      Case #_tb_lng_ENG
         ide_Lng_change( #ENG )
         
      Case #_tb_lng_RUS
         ide_Lng_change( #RUS )
         
      Case #_tb_lng_FRENCH
         ide_Lng_change( #FRENCH )
         
      Case #_tb_lng_GERMAN
         ide_Lng_change( #GERMAN )
         
      Case #_tb_widget_copy
         new_widget_copy( )
         
      Case #_tb_widget_paste
         new_widget_paste( )
         
      Case #_tb_widget_delete
         new_widget_delete( a_focused( ))
         
      Case #_tb_widget_cut
         ; new_widget_copy( )
         Protected *i = a_focused( )
         ;          AddElement( *copy( ) ) 
         ;    *copy.allocate( widget, ( ) )
         ;    CopyStructure( *i, *copy( ), _s_WIDGET)
         ;ChangeCurrentElement( widget(  ), a_focused( )\address )
         ;CopyList( widget(  ), *copy( ))
         ;MergeLists( widget(  ), *copy( ))
;          SplitList( widget(  ), *copy( ))
;          Debug ListSize(*copy( ))
         
         ;new_widget_delete( a_focused( ) )
         
         
         
      Case #_tb_group_select
         If GetType(*g) = #__type_ToolBar
            If GetItemState( *g, BarButton )  
               ; group
               group_select = *g
               ; SetAtributte( *g, #PB_Button_PressedImage )
            Else
               ; un group
               group_select = 0
            EndIf
         Else
            If GetState(*g)  
               ; group
               group_select = *g
               ; SetAtributte( *g, #PB_Button_PressedImage )
            Else
               ; un group
               group_select = 0
            EndIf
         EndIf
         
      Case #_tb_group_left
         a_align( a_focused( ), 1 )
      Case #_tb_group_right 
         a_align( a_focused( ), 3 )
      Case #_tb_group_top 
         a_align( a_focused( ), 2 )
      Case #_tb_group_bottom
         a_align( a_focused( ), 4 )
      Case #_tb_group_width 
         a_align( a_focused( ), 5 )
      Case #_tb_group_height
         a_align( a_focused( ), 6 )
         
         
         ;  RUN
      Case #_tb_file_run
         Define Code.s = Generate_Code( ide_design_MDI )
         
         RunPreview( Code )
         
      Case #_tb_file_new
         ide_file_new( )
         
      Case #_tb_file_open
         Protected StandardFile$, Pattern$, File$
         StandardFile$ = "open_example.pb" 
         Pattern$ = "PureBasic (*.pb)|*.pb;*.pbi;*.pbf"
         File$ = OpenFileRequester("Пожалуйста выберите файл для загрузки", StandardFile$, Pattern$, 0)
         
         SetWindowTitle( EventWindow(), File$ )
         
         If Not ide_file_open( File$ )
            Message("Информация", "Не удалось открыть файл.")
         EndIf
         
      Case #_tb_file_save
         StandardFile$ = "save_example.pbf" 
         Pattern$ = "PureBasic (*.pb)|*.pb;*.pbi;*.pbf"
         File$ = SaveFileRequester("Пожалуйста выберите файл для сохранения", StandardFile$, Pattern$, 0)
         
         If Not ide_file_save( File$ )
            Message("Информация","Не удалось сохранить файл.", #PB_MessageRequester_Error)
         EndIf
         
         
   EndSelect
   
EndProcedure

Procedure   ide_events( )

EndProcedure

Procedure   ide_open( X=50,Y=75,Width=1000,Height=700 )
   Define Flag = #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_MaximizeGadget | #PB_Window_MinimizeGadget | #PB_Window_Invisible | #PB_Window_ScreenCentered
   ide_root = Open( 1, X,Y,Width,Height, "ide", Flag ) 
   ide_window = GetCanvasWindow( ide_root )
   ide_g_canvas = GetCanvasGadget( ide_root )
   
   ide_element_PANEL = Panel( 0,0,0,0, #__FLAG_BorderLess ) : SetClass(ide_element_PANEL, "ide_element_PANEL" ) 
   AddItem( ide_element_PANEL, -1, "All")
   ide_all_ELEMENTS = Tree( 0,0,0,0, #__FLAG_autosize | #__FLAG_NoButtons | #__FLAG_NoLines ) : SetClass(ide_all_ELEMENTS, "ide_all_ELEMENTS" )
   If ide_all_ELEMENTS
      ide_all_ELEMENTS_ADD_ITEMS( ide_all_ELEMENTS, GetCurrentDirectory( )+"Themes/", - 1 )
   EndIf
   AddItem( ide_element_PANEL, -1, "1" )
   AddItem( ide_element_PANEL, -1, "2" )
   AddItem( ide_element_PANEL, -1, "3" )
   AddItem( ide_element_PANEL, -1, "4" )
   CloseList( ) ; ide_element_PANEL
   BarPosition( ide_element_PANEL, 4, 20 )
   
   ;\\\ 
   ide_design_PANEL = Panel( 0,0,0,0, #__FLAG_autosize ) : SetClass(ide_design_PANEL, "ide_design_PANEL" ) ; , #__FLAG_Vertical ) : OpenList( ide_design_PANEL )
   AddItem( ide_design_PANEL, -1, lng(#lng_FORM$) )
   ide_design_MDI = MDI( 0,0,0,0, #__FLAG_autosize|#__FLAG_BorderLess ) : SetClass(ide_design_MDI, "ide_design_MDI" ) ;: SetFrame(ide_design_MDI, 10)
   EnableDrop( ide_design_MDI, #PB_Drop_Private, #PB_Drag_Copy, #_DD_CreateNew|#_DD_reParent|#_DD_CreateCopy|#_DD_Group )
   SetColor( ide_design_MDI, #PB_Gadget_BackColor, $FFD3D3D3 )
   a_init( ide_design_MDI);, 0 )
   
   AddItem( ide_design_PANEL, -1, lng(#lng_CODE$) )
   ide_design_CODE = Button( 0,0,0,0, "ide_design_CODE", #__FLAG_autosize ) : SetClass(ide_design_CODE, "ide_design_CODE" ) ; bug then move anchors window
   SetBackColor( ide_design_CODE, $FFDCF9F6)
   
   AddItem( ide_design_PANEL, -1, "V-"+lng(#lng_CODE$) )
   
   ide_inspector_PANELBUTTON =  Button(0,0,0,0, "Events", #PB_Button_Toggle)
   AddButtons( ide_design_PANEL, ide_inspector_PANELBUTTON, #__FLAG_AutoSize|#__FLAG_Right )
   CloseList( )
   ;BarPosition( ide_design_PANEL, 3 )
   
   ;
   ide_debug_VIEW = Button( 0,0,0,0, "ide_debug_VIEW" ) : SetClass(ide_debug_VIEW, "ide_debug_VIEW" )
   ;ide_debug_VIEW = Editor( 0,0,0,0) : SetClass(ide_debug_VIEW, "ide_debug_VIEW" )
   If Not ide_design_CODE
      ide_design_CODE = ide_debug_VIEW
   EndIf
   
   Define Transparent ;= #__FLAG_Transparent
                      ;\\\ open inspector gadgets 
                      ; ide_inspector_PANEL_open
   ide_inspector_PANEL = Panel( 0,0,0,0 ) : SetClass(ide_inspector_PANEL, "ide_inspector_PANEL" )
   
   ; ide_inspector_PANEL_item_1 
   ;AddItem( ide_inspector_PANEL, -1, "elements", 0, 0 ) 
   
   ; ide_inspector_PANEL_item_2
   AddItem( ide_inspector_PANEL, -1, "properties", 0, 0 )  
   ide_inspector_VIEW = Tree( 0,0,0,0, #__FLAG_Borderless ) : SetClass(ide_inspector_VIEW, "ide_inspector_VIEW" ) ;, #__FLAG_gridlines )
   EnableDrop( ide_inspector_VIEW, #PB_Drop_Text, #PB_Drag_Link )
   
   ide_inspector_PROPERTIES = Button( 0,0,0,0, "ide_inspector_PROPERTIES" ) : SetClass(ide_inspector_PROPERTIES, "ide_inspector_PROPERTIES" )
   ide_inspector_SPLITTER = Splitter( 0,0,0,0, ide_inspector_VIEW, ide_inspector_PROPERTIES, #__FLAG_autosize) : SetClass(ide_inspector_SPLITTER, "ide_inspector_SPLITTER" )
   ; ide_inspector_SPLITTER = Splitter( 0,0,0,0, ide_inspector_PROPERTIES, ide_inspector_VIEW, #__FLAG_autosize) : SetClass(ide_inspector_SPLITTER, "ide_inspector_SPLITTER" )
   
   ; ide_inspector_PANEL_item_3 
   AddItem( ide_inspector_PANEL, -1, "events", 0, 0 )  
   ide_inspector_EVENTS = Button( 0,0,0,0, "1" ) : SetClass(ide_inspector_PROPERTIES, "ide_inspector_PROPERTIES" )
   
   ; ide_inspector_PANEL_close
   CloseList( )
   ;SetState( ide_inspector_PANEL, 1 )
   
   
   ; ide_inspector_ide_inspector_SPLITTER_text
   ide_help_VIEW  = Button( 0,0,0,0, "help for the inspector", #PB_Text_Border ) : SetClass(ide_help_VIEW, "ide_help_VIEW" )
   ;\\\ close inspector gadgets 
   
   ;
   ;\\\ ide splitters
   ;
   ;
   ;\\
   ;\\ main splitter example 
   ide_help_SPLITTER = Splitter( 0,0,0,0, ide_element_PANEL, ide_help_VIEW, #PB_Splitter_SecondFixed|Transparent ) : SetClass(ide_help_SPLITTER, "ide_help_SPLITTER" )
   ide_debug_SPLITTER = Splitter( 0,0,0,0, ide_design_PANEL, ide_debug_VIEW, #PB_Splitter_SecondFixed|Transparent ) : SetClass(ide_debug_SPLITTER, "ide_debug_SPLITTER" )
   ide_designer_SPLITTER = Splitter( 0,0,0,0, ide_help_SPLITTER, ide_debug_SPLITTER, #PB_Splitter_FirstFixed | #PB_Splitter_Vertical|Transparent ) : SetClass(ide_designer_SPLITTER, "ide_designer_SPLITTER" )
   ide_SPLITTER = Splitter( 0,0,0,0, ide_designer_SPLITTER, ide_inspector_PANEL, #PB_Splitter_SecondFixed | #PB_Splitter_Vertical|Transparent ) : SetClass(ide_designer_SPLITTER, "ide_designer_SPLITTER" )
   ide_main_SPLITTER = Splitter( 0,0,0,0, ide_TOOLBAR_container, ide_SPLITTER,#__FLAG_autosize | #PB_Splitter_FirstFixed|Transparent ) : SetClass(ide_main_SPLITTER, "ide_main_SPLITTER" )
   
   
   ; set splitters default minimum size
   SetAttribute( ide_debug_SPLITTER, #PB_Splitter_FirstMinimumSize, 350 )
   SetAttribute( ide_debug_SPLITTER, #PB_Splitter_SecondMinimumSize, 80 )
   SetAttribute( ide_help_SPLITTER, #PB_Splitter_FirstMinimumSize, 350 )
   SetAttribute( ide_help_SPLITTER, #PB_Splitter_SecondMinimumSize, 80 )
   ;
   SetAttribute( ide_designer_SPLITTER, #PB_Splitter_FirstMinimumSize, 80 )
   SetAttribute( ide_designer_SPLITTER, #PB_Splitter_SecondMinimumSize, 350 )
   SetAttribute( ide_SPLITTER, #PB_Splitter_FirstMinimumSize, 450 )
   SetAttribute( ide_SPLITTER, #PB_Splitter_SecondMinimumSize, 120 )
   ;
   SetAttribute( ide_inspector_SPLITTER, #PB_Splitter_FirstMinimumSize, 100 )
   SetAttribute( ide_inspector_SPLITTER, #PB_Splitter_SecondMinimumSize, 100 )
   SetAttribute( ide_main_SPLITTER, #PB_Splitter_FirstMinimumSize, 20 )
   SetAttribute( ide_main_SPLITTER, #PB_Splitter_SecondMinimumSize, 350 )
   
   ; set splitters dafault positions
   SetState( ide_main_SPLITTER, 0)
   SetState( ide_SPLITTER, Width( ide_SPLITTER ) - 280 )
   SetState( ide_designer_SPLITTER, 110 )
   SetState( ide_inspector_SPLITTER, 150 )
   SetState( ide_debug_SPLITTER, Height( ide_help_SPLITTER ) - 110 )
   SetState( ide_help_SPLITTER, Height( ide_help_SPLITTER ) - 110 )
   
   
   ;
   ;Bind( #PB_All, @ide_events( ) )
   ProcedureReturn ide_window
EndProcedure

;-
CompilerIf #PB_Compiler_IsMainFile 
   Define event
   ide_open( )
    Define *form = new_widget_add( ide_design_MDI, "window", 10, 10, 350, 200 )
   HideWindow( ide_window, #False )
    WaitClose( )
CompilerEndIf


;\\ include images
DataSection   
   IncludePath #ide_path + "ide/include/images"
   
   image_new_widget_delete:    : IncludeBinary "16/delete.png"
   image_new_widget_paste:     : IncludeBinary "16/paste.png"
   image_new_widget_copy:      : IncludeBinary "16/copy.png"
   image_new_widget_cut:       : IncludeBinary "16/cut.png"
   *imagelogo:       : IncludeBinary "group/group_bottom.png"
   
   image_group:            : IncludeBinary "group/group.png"
   image_group_un:         : IncludeBinary "group/group_un.png"
   image_group_top:        : IncludeBinary "group/group_top.png"
   image_group_left:       : IncludeBinary "group/group_left.png"
   image_group_right:      : IncludeBinary "group/group_right.png"
   image_group_bottom:     : IncludeBinary "group/group_bottom.png"
   image_group_width:      : IncludeBinary "group/group_width.png"
   image_group_height:     : IncludeBinary "group/group_height.png"
EndDataSection
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 635
; FirstLine = 631
; Folding = -------------------------------------
; EnableXP
; DPIAware