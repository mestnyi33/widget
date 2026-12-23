EnableExplicit
UsePNGImageDecoder()

Enumeration #PB_Event_FirstCustomValue
   #Event_SystemThemeChanged
EndEnumeration

Enumeration
   #WinMain
EndEnumeration

#Canvas = #PB_GadgetType_Canvas

#BtnThemeToggle = 999
Global CurrentDark.b


CompilerIf #PB_Compiler_OS = #PB_OS_Windows
   Prototype.l ProtoDwmSetWindowAttribute(hwnd.i, dwAttribute.l, *pvAttribute, cbAttribute.l)
CompilerEndIf

; 1. Определение текущей темы ОС (Windows / macOS / Linux)
Procedure.b IsSystemDark()
   Protected Result.b = #False
   
   CompilerSelect #PB_Compiler_OS
      CompilerCase #PB_OS_Windows
         Protected hKey.i, Value.l, Size.l = SizeOf(Long)
         If RegOpenKeyEx_(#HKEY_CURRENT_USER, "Software\Microsoft\Windows\CurrentVersion\Themes\Personalize", 0, #KEY_READ, @hKey) = #ERROR_SUCCESS
            If RegQueryValueEx_(hKey, "AppsUseLightTheme", 0, #Null, @Value, @Size) = #ERROR_SUCCESS
               Result = Bool(Value = 0)
            EndIf
            RegCloseKey_(hKey)
         EndIf
         
      CompilerCase #PB_OS_MacOS
         Protected Key.s = "AppleInterfaceStyle"
         Protected Defaults.i = CocoaMessage(0, 0, "NSUserDefaults standardUserDefaults")
         If Defaults
            Protected StyleObj.i = CocoaMessage(0, Defaults, "stringForKey:$", @Key)
            If StyleObj
               Protected StyleStr.s = PeekS(CocoaMessage(0, StyleObj, "UTF8String"), -1, #PB_UTF8)
               If FindString(LCase(StyleStr), "dark")
                  Result = #True
               EndIf
            EndIf
         EndIf
         
      CompilerCase #PB_OS_Linux
         Protected *Settings = gtk_settings_get_default_()
         Protected *ThemeName, PreferDark.l
         If *Settings
            g_object_get_(*Settings, @"gtk-application-prefer-dark-theme", @PreferDark, @"gtk-theme-name", @*ThemeName, #Null)
            If PreferDark
               Result = #True
            ElseIf *ThemeName
               If FindString(LCase(PeekS(*ThemeName, -1, #PB_UTF8)), "dark")
                  Result = #True
               EndIf
               g_free_(*ThemeName)
            EndIf
         EndIf
         If Not Result
            Protected Prog.i = RunProgram("gsettings", "get org.gnome.desktop.interface color-scheme", "", #PB_Program_Open | #PB_Program_Read | #PB_Program_Hide)
            If Prog
               Protected Out.s
               While ProgramRunning(Prog)
                  If AvailableProgramOutput(Prog) : Out + ReadProgramString(Prog) : EndIf
               Wend
               CloseProgram(Prog)
               If FindString(LCase(Out), "dark") : Result = #True : EndIf
            EndIf
         EndIf
   CompilerEndSelect
   
   ProcedureReturn Result
EndProcedure

; 2. Перекраска системного заголовка окна (TitleBar)
Procedure UpdateTitleBar(Window.i, DarkMode.b)
   If Not IsWindow(Window) : ProcedureReturn : EndIf
   Protected Dark.l = Bool(DarkMode)
   
   CompilerSelect #PB_Compiler_OS
      CompilerCase #PB_OS_Windows
         Protected Lib.i, Hwnd.i, Active.i, Ok.i
         Protected DwmSet.ProtoDwmSetWindowAttribute
         Lib = OpenLibrary(#PB_Any, "dwmapi.dll")
         If Lib
            DwmSet = GetFunction(Lib, "DwmSetWindowAttribute")
            If DwmSet
               Hwnd = WindowID(Window)
               If DwmSet(Hwnd, 20, @Dark, SizeOf(Long)) = 0
                  Ok = #True
               ElseIf DwmSet(Hwnd, 19, @Dark, SizeOf(Long)) = 0
                  Ok = #True
               EndIf
               If Ok
                  SetWindowPos_(Hwnd, 0, 0, 0, 0, 0, #SWP_NOMOVE | #SWP_NOSIZE | #SWP_NOZORDER | #SWP_NOACTIVATE | #SWP_FRAMECHANGED)
                  If IsWindowVisible_(Hwnd)
                     Active = Bool(GetActiveWindow_() = Hwnd)
                     SendMessage_(Hwnd, #WM_NCACTIVATE, 1 - Active, 0)
                     SendMessage_(Hwnd, #WM_NCACTIVATE, Active, 0)
                  EndIf
               EndIf
            EndIf
            CloseLibrary(Lib)
         EndIf
         
      CompilerCase #PB_OS_MacOS
         Protected AppearanceName.s, Appearance.i
         If Dark : AppearanceName = "NSAppearanceNameDarkAqua" : Else : AppearanceName = "NSAppearanceNameAqua" : EndIf
         Appearance = CocoaMessage(0, 0, "NSAppearance appearanceNamed:$", @AppearanceName)
         If Appearance : CocoaMessage(0, WindowID(Window), "setAppearance:", Appearance) : EndIf
         ;     CompilerCase #PB_OS_MacOS
         ;       Protected AppearanceName.s, Appearance.i, NSWindow.i
         ;       If Dark
         ;         AppearanceName = "NSAppearanceNameDarkAqua"
         ;       Else
         ;         AppearanceName = "NSAppearanceNameAqua"
         ;       EndIf
         ;       
         ;       ; Получаем объект NSAppearance по имени
         ;       Appearance = CocoaMessage(0, 0, "NSAppearance appearanceNamed:$", @AppearanceName)
         ;       If Appearance
         ;         ; В PureBasic WindowID() возвращает NSWindow, применяем тему напрямую к нему
         ;         CocoaMessage(0, WindowID(Window), "setAppearance:", Appearance)
         ;       EndIf
         
      CompilerCase #PB_OS_Linux
         Protected *Settings = gtk_settings_get_default_()
         If *Settings : g_object_set_(*Settings, @"gtk-application-prefer-dark-theme", Dark, #Null) : EndIf
   CompilerEndSelect
EndProcedure

Procedure UpdateButtonTheme(Gadget.i, DarkMode.b)
   CompilerIf #PB_Compiler_OS = #PB_OS_Windows
      If IsGadget(Gadget)
         Protected Lib.i = OpenLibrary(#PB_Any, "uxtheme.dll")
         If Lib
            Protected SetWindowTheme.i = GetFunction(Lib, "SetWindowTheme")
            If SetWindowTheme
               If DarkMode
                  CallFunctionFast(SetWindowTheme, GadgetID(Gadget), @"DarkMode_Explorer", #Null)
               Else
                  CallFunctionFast(SetWindowTheme, GadgetID(Gadget), @"Explorer", #Null)
               EndIf
               InvalidateRect_(GadgetID(Gadget), #Null, #True)
            EndIf
            CloseLibrary(Lib)
         EndIf
      EndIf
   CompilerEndIf
EndProcedure

; 3. Отрисовка нашего холста под выбранную тему
Procedure RedrawUI(DarkMode.b)
   Protected BgColor.i, CardColor.i, TextColor.i, AccentColor.i, ModeText.s
   
   If DarkMode
      BgColor     = RGB(30, 30, 34)
      CardColor   = RGB(45, 45, 52)
      TextColor   = RGB(240, 240, 245)
      AccentColor = RGB(75, 155, 255)
      ModeText    = "Активна ТЁМНАЯ тема"
   Else
      BgColor     = RGB(243, 244, 246)
      CardColor   = RGB(255, 255, 255)
      TextColor   = RGB(25, 28, 35)
      AccentColor = RGB(0, 110, 220)
      ModeText    = "Активна СВЕТЛАЯ тема"
   EndIf
   
   SetWindowColor(#WinMain, BgColor)
   UpdateTitleBar(#WinMain, DarkMode)
   UpdateButtonTheme(#BtnThemeToggle, DarkMode) ; <-- Вызываем здесь для нашей кнопки
   
   If StartDrawing(CanvasOutput(#Canvas))
      ; Масштабируем отступы и радиусы под текущий DPI экрана
      Protected Pad.i   = DesktopScaledX(20)
      Protected Rad.i   = DesktopScaledX(12)
      Protected CardH.i = DesktopScaledY(120)
      
      Box(0, 0, OutputWidth(), OutputHeight(), BgColor)
      RoundBox(Pad, Pad, OutputWidth() - Pad * 2, CardH, Rad, Rad, CardColor)
      
      DrawingMode(#PB_2DDrawing_Transparent)
      DrawText(DesktopScaledX(40), DesktopScaledY(40), ModeText, AccentColor)
      DrawText(DesktopScaledX(40), DesktopScaledY(70), "Переключите тему в настройках ОС или нажмите кнопку ниже.", TextColor)
      StopDrawing()
   EndIf
EndProcedure

; 4. Колбэки отслеживания смены темы ОС
CompilerSelect #PB_Compiler_OS
   CompilerCase #PB_OS_Windows
      Procedure WinThemeCallback(Hwnd.i, uMsg.i, wParam.i, lParam.i)
         If uMsg = #WM_SETTINGCHANGE And lParam
            If PeekS(lParam, -1, #PB_Unicode) = "ImmersiveColorSet"
               PostEvent(#Event_SystemThemeChanged)
            EndIf
         EndIf
         ProcedureReturn #PB_ProcessPureBasicEvents
      EndProcedure
      
   CompilerCase #PB_OS_Linux
      ProcedureC GtkThemeChangedCallback(*Settings, *ParamSpec, UserData.i)
         PostEvent(#Event_SystemThemeChanged)
      EndProcedure
      
   CompilerCase #PB_OS_MacOS
      ImportC ""
         objc_allocateClassPair(superclass.i, name.p-ascii, extraBytes.i)
         objc_registerClassPair(cls.i)
         class_addMethod(cls.i, sel.i, imp.i, types.p-ascii)
         sel_registerName(str.p-ascii)
      EndImport
      
      ; Аналог GtkThemeChangedCallback — вызывается самой macOS мгновенно при смене темы
      ProcedureC MacThemeChangedCallback(obj.i, sel.i, notification.i)
         PostEvent(#Event_SystemThemeChanged)
      EndProcedure
      
      
CompilerEndSelect

Procedure InitThemeWatcher(Window.i)
   CompilerSelect #PB_Compiler_OS
      CompilerCase #PB_OS_Windows
         SetWindowCallback(@WinThemeCallback(), Window)
         
      CompilerCase #PB_OS_Linux
         Protected *Settings = gtk_settings_get_default_()
         If *Settings
            g_signal_connect_data_(*Settings, @"notify::gtk-theme-name", @GtkThemeChangedCallback(), 0, 0, 0)
            g_signal_connect_data_(*Settings, @"notify::gtk-application-prefer-dark-theme", @GtkThemeChangedCallback(), 0, 0, 0)
         EndIf
         
      CompilerCase #PB_OS_MacOS
         Static MacObserverInitialized.b
         
         If Not MacObserverInitialized
            Protected BaseClass.i = CocoaMessage(0, 0, "NSObject class")
            Protected ObserverClass.i = objc_allocateClassPair(BaseClass, "PBThemeObserver", 0)
            If ObserverClass
               Protected Selector.i = sel_registerName("themeChanged:")
               class_addMethod(ObserverClass, Selector, @MacThemeChangedCallback(), "v@:@")
               objc_registerClassPair(ObserverClass)
               
               Protected Observer.i = CocoaMessage(0, CocoaMessage(0, ObserverClass, "alloc"), "init")
               Protected Center.i   = CocoaMessage(0, 0, "NSDistributedNotificationCenter defaultCenter")
               Protected NotifName.s = "AppleInterfaceThemeChangedNotification"
               
               CocoaMessage(0, Center, "addObserver:", Observer, "selector:", Selector, "name:$", @NotifName, "object:", #Null)
               MacObserverInitialized = #True
            EndIf
         EndIf
         
   CompilerEndSelect
EndProcedure

CompilerIf #PB_Compiler_OS = #PB_OS_Windows
   Procedure.i IDGadget( GadgetID.i )  ; Return the id of the gadget from the gadget handle
      If GadgetID
         Protected Gadget = GetProp_( GadgetID, "PB_ID" )
         If IsGadget( Gadget ) And GadgetID( Gadget ) = GadgetID
            ProcedureReturn Gadget
         EndIf
         ProcedureReturn - 1
      Else
         ProcedureReturn - 1
      EndIf
   EndProcedure
   
   Procedure GadgetsClipCallBack( GadgetID, lParam )
      ; https://www.purebasic.fr/english/viewtopic.php?t=64799
      ;
      ; Для виндовс чтобы приклепить гаджеты на место
      ; надо вызывать процедуру в конце создания всех гаджетов
      ; надо вызвать после создания всех гаджетов
      ; 
      If GadgetID
         Protected Gadget = IDGadget(GadgetID)
         
         If GetWindowLongPtr_( GadgetID, #GWL_STYLE ) & #WS_CLIPSIBLINGS = #False 
            If IsGadget( Gadget ) 
               Select GadgetType( Gadget )
                  Case #PB_GadgetType_Spin
                     Protected SpinNext = GetWindow_( GadgetID( Gadget ), #GW_HWNDNEXT )
                     SetWindowLongPtr_( SpinNext, #GWL_STYLE, GetWindowLongPtr_( SpinNext, #GWL_STYLE ) | #WS_CLIPSIBLINGS | #WS_CLIPCHILDREN )
                     SetWindowPos_( SpinNext, #GW_HWNDFIRST, 0,0,0,0, #SWP_NOMOVE|#SWP_NOSIZE )
                     
                  Case #PB_GadgetType_Panel
                     SetWindowLongPtr_( GadgetID( Gadget ), #GWL_EXSTYLE, GetWindowLongPtr_( GadgetID( Gadget ), #GWL_EXSTYLE ) | #WS_EX_COMPOSITED )
                  Case #PB_GadgetType_ComboBox
                     Protected Height = GadgetHeight( Gadget )
                     
                     ;             Case #PB_GadgetType_Container 
                     ;             ; Из-за бага когда устанавливаешь фоновый рисунок (например точки на кантейнер)
                     ;               SetGadgetColor( Gadget, #PB_Gadget_BackColor, GetSysColor_( #COLOR_BTNFACE ))
                     ;               
                     ;             Case #PB_GadgetType_Panel 
                     ;             ; Для панел гаджета темный фон убирать
                     ;               If Not IsGadget( Gadget ) And (GetWindowLongPtr_(GadgetID, #GWL_EXSTYLE) & #WS_EX_TRANSPARENT) = #False
                     ;                 SetWindowLongPtr_(GadgetID, #GWL_EXSTYLE, GetWindowLongPtr_(GadgetID, #GWL_EXSTYLE) | #WS_EX_TRANSPARENT)
                     ;               EndIf
                     ;               ; SetClassLongPtr_(GadgetID, #GCL_HBRBACKGROUND, GetStockObject_(#NULL_BRUSH))
                     
               EndSelect
            EndIf
            
            SetWindowLongPtr_( GadgetID, #GWL_STYLE, GetWindowLongPtr_( GadgetID, #GWL_STYLE ) | #WS_CLIPSIBLINGS | #WS_CLIPCHILDREN )
            
            If Height
               ResizeGadget( Gadget, #PB_Ignore, #PB_Ignore, #PB_Ignore, Height )
            EndIf
            
            SetWindowPos_( GadgetID, #HWND_TOP, 0,0,0,0, #SWP_NOMOVE | #SWP_NOSIZE )
         Else
            If IsGadget( Gadget ) 
               Select GadgetType( Gadget )
                  Case #PB_GadgetType_Panel
                     SetWindowLongPtr_( GadgetID, #GWL_EXSTYLE, GetWindowLongPtr_( GadgetID, #GWL_EXSTYLE ) | #WS_EX_COMPOSITED )
               EndSelect
            EndIf
         EndIf
         
         UpdateButtonTheme(Gadget, CurrentDark) ; <-- Вызываем здесь для нашей кнопки
   
      EndIf
      
      ProcedureReturn #True
   EndProcedure
CompilerEndIf

Procedure ClipGadgets( WindowID )
   CompilerIf #PB_Compiler_OS = #PB_OS_Windows
      EnumChildWindows_( WindowID, @GadgetsClipCallBack(), 0 )
      SetWindowLongPtr_( WindowID, #GWL_STYLE, GetWindowLongPtr_( WindowID, #GWL_STYLE ) | #WS_CLIPSIBLINGS | #WS_CLIPCHILDREN )
      SetWindowPos_( WindowID, #HWND_TOP, 0,0,0,0, #SWP_NOMOVE|#SWP_NOSIZE )
   CompilerEndIf
EndProcedure

; === ЗАПУСК ПРОГРАММЫ ===
; If OpenWindow(#WinMain, 0, 0, 460, 220, "Авто-смена темы (Windows / Linux / macOS)", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
;    CanvasGadget(#Canvas, 0, 0, 460, 160)
;    ButtonGadget(#BtnThemeToggle, 20, 170, 200, 32, "Переключить тему вручную")
; EndIf
; --- ЗАГРУЗКА РЕСУРСОВ ТЕСТА ---
If Not LoadImage(0, #PB_Compiler_Home + "examples/sources/Data/Background.bmp")
   End
EndIf

If Not LoadImage(1, #PB_Compiler_Home + "examples/sources/Data/ToolBar/Paste.png")
   End
EndIf

Global X, Y, i
Global Disable ; = 1

Procedure scrolled()
EndProcedure

If OpenWindow(#WinMain, 0, 0, 995, 605, "Gadgets Theme Test (Windows / Linux / macOS)", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
   ButtonGadget(#PB_GadgetType_Button, 5, 5, 160, 95, "Multiline Button_" + Str(#PB_GadgetType_Button) + " (longer text gets automatically multiline)", #PB_Button_MultiLine) 
   StringGadget(#PB_GadgetType_String, 5, 105, 160, 95, "String_" + Str(#PB_GadgetType_String) + " set" + #LF$ + "multi" + #LF$ + "line" + #LF$ + "text")                                 
   TextGadget(#PB_GadgetType_Text, 5, 205, 160, 95, "Text_" + Str(#PB_GadgetType_Text) + #LF$ + "set" + #LF$ + "multi" + #LF$ + "line" + #LF$ + "text", #PB_Text_Border)        
   CheckBoxGadget(#PB_GadgetType_CheckBox, 5, 305, 160, 95, "CheckBox_" + Str(#PB_GadgetType_CheckBox), #PB_CheckBox_ThreeState) : SetGadgetState(#PB_GadgetType_CheckBox, #PB_Checkbox_Inbetween)
   OptionGadget(#PB_GadgetType_Option, 5, 405, 160, 95, "Option_" + Str(#PB_GadgetType_Option)) : SetGadgetState(#PB_GadgetType_Option, 1)                                                       
   ListViewGadget(#PB_GadgetType_ListView, 5, 505, 160, 95) : AddGadgetItem(#PB_GadgetType_ListView, -1, "ListView_" + Str(#PB_GadgetType_ListView)) : For i = 1 To 5 : AddGadgetItem(#PB_GadgetType_ListView, i, "item_" + Str(i)) : Next
   FrameGadget(#PB_GadgetType_Frame, 170, 5, 160, 95, "Frame_" + Str(#PB_GadgetType_Frame))
   ComboBoxGadget(#PB_GadgetType_ComboBox, 170, 105, 160, 45) : AddGadgetItem(#PB_GadgetType_ComboBox, -1, "ComboBox_" + Str(#PB_GadgetType_ComboBox)) : For i = 1 To 5 : AddGadgetItem(#PB_GadgetType_ComboBox, i, "item_" + Str(i)) : Next : SetGadgetState(#PB_GadgetType_ComboBox, 0)
   ComboBoxGadget(100 + #PB_GadgetType_ComboBox, 170, 155, 160, 45, #PB_ComboBox_Editable) : AddGadgetItem(100 + #PB_GadgetType_ComboBox, -1, "ComboBox_" + Str(100 + #PB_GadgetType_ComboBox)) : For i = 1 To 5 : AddGadgetItem(100 + #PB_GadgetType_ComboBox, i, "item_" + Str(i)) : Next : SetGadgetState(100 + #PB_GadgetType_ComboBox, 0)
   ImageGadget(#PB_GadgetType_Image, 170, 205, 160, 95, 0, #PB_Image_Border)
   HyperLinkGadget(#PB_GadgetType_HyperLink, 170, 305, 160, 95, "HyperLink_" + Str(#PB_GadgetType_HyperLink), $00FF00, #PB_HyperLink_Underline)
   ContainerGadget(#PB_GadgetType_Container, 170, 405, 160, 95, #PB_Container_Flat)
   OptionGadget(101, 10, 10, 110, 20, "Container_" + Str(#PB_GadgetType_Container)) : SetGadgetState(101, 1)
   OptionGadget(102, 10, 40, 110, 20, "Option_widget")
   CloseGadgetList()
   ListIconGadget(#PB_GadgetType_ListIcon, 170, 505, 160, 95, "ListIcon_" + Str(#PB_GadgetType_ListIcon), 120)
   IPAddressGadget(#PB_GadgetType_IPAddress, 335, 5, 160, 95) : SetGadgetState(#PB_GadgetType_IPAddress, MakeIPAddress(1, 2, 3, 4))
   ProgressBarGadget(#PB_GadgetType_ProgressBar, 335, 105, 160, 95, 0, 100) : SetGadgetState(#PB_GadgetType_ProgressBar, 50)
   ScrollBarGadget(#PB_GadgetType_ScrollBar, 335, 205, 160, 95, 0, 100, 0) : SetGadgetState(#PB_GadgetType_ScrollBar, 40)
   ScrollAreaGadget(#PB_GadgetType_ScrollArea, 335, 305, 160, 95, 180, 90, 1, #PB_ScrollArea_Flat)
   ButtonGadget(201, 0, 0, 150, 20, "ScrollArea_" + Str(#PB_GadgetType_ScrollArea))
   ButtonGadget(202, 180 - 150, 90 - 20, 150, 20, "Button_" + Str(202))
   CloseGadgetList()
   TrackBarGadget(#PB_GadgetType_TrackBar, 335, 405, 160, 95, 0, 21, #PB_TrackBar_Ticks) : SetGadgetState(#PB_GadgetType_TrackBar, 11)
   ButtonImageGadget(#PB_GadgetType_ButtonImage, 500, 5, 160, 95, ImageID(0), 1)
   CalendarGadget(#PB_GadgetType_Calendar, 500, 105, 160, 95)
   DateGadget(#PB_GadgetType_Date, 500, 205, 160, 95)
   EditorGadget(#PB_GadgetType_Editor, 500, 305, 160, 95) : AddGadgetItem(#PB_GadgetType_Editor, -1, "set" + #LF$ + "editor" + #LF$ + "_" + Str(#PB_GadgetType_Editor) + #LF$ + "add" + #LF$ + "multi" + #LF$ + "line" + #LF$ + "text")
   ExplorerListGadget(#PB_GadgetType_ExplorerList, 500, 405, 160, 95, "")
   ExplorerTreeGadget(#PB_GadgetType_ExplorerTree, 500, 505, 160, 95, "")
   ExplorerComboGadget(#PB_GadgetType_ExplorerCombo, 665, 5, 160, 95, "")
   SpinGadget(#PB_GadgetType_Spin, 665, 105, 160, 95, 20, 100)
   TreeGadget(#PB_GadgetType_Tree, 665, 205, 160, 95)
   AddGadgetItem(#PB_GadgetType_Tree, -1, "Tree_" + Str(#PB_GadgetType_Tree))
   For i = 1 To 5 : AddGadgetItem(#PB_GadgetType_Tree, i, "item_" + Str(i)) : Next
   ButtonGadget(-1, 665 + 10, 205 + 5, 50, 35, "444444")
   PanelGadget(#PB_GadgetType_Panel, 665, 305, 160, 95)
   AddGadgetItem(#PB_GadgetType_Panel, -1, "Panel_" + Str(#PB_GadgetType_Panel))
   ButtonGadget(255, 0, 0, 90, 20, "Button_255")
   For i = 1 To 5 : AddGadgetItem(#PB_GadgetType_Panel, i, "item_" + Str(i)) : ButtonGadget(-1, 10, 5, 50, 35, "butt_" + Str(i)) : Next
   CloseGadgetList()
   OpenGadgetList(#PB_GadgetType_Panel, 1)
   ContainerGadget(-1, 10, 5, 150, 55, #PB_Container_Flat)
   ContainerGadget(-1, 10, 5, 150, 55, #PB_Container_Flat)
   ButtonGadget(-1, 10, 5, 50, 35, "butt_1")
   CloseGadgetList()
   CloseGadgetList()
   CloseGadgetList()
   SetGadgetState(#PB_GadgetType_Panel, 4)
   ButtonGadget(301, 0, 0, 100, 20, "301");SpinGadget(301, 0, 0, 100, 20, 0, 10)
   ButtonGadget(302, 0, 0, 100, 20, "302");SpinGadget(302, 0, 0, 100, 20, 0, 10)
   SplitterGadget(#PB_GadgetType_Splitter, 665, 405, 160, 95, 301, 302)
   ScintillaGadget(#PB_GadgetType_Scintilla, 830, 5, 160, 95, 0)
   ShortcutGadget(#PB_GadgetType_Shortcut, 830, 105, 160, 95, -1)
   CanvasGadget(#PB_GadgetType_Canvas, 830, 205, 160, 95)
   ; Кнопка ручного переключения темы на свободном месте сетки
   ButtonGadget(#BtnThemeToggle, 830, 505, 160, 95, "Toggle Theme" + #LF$ + "(Light / Dark)", #PB_Button_MultiLine)
   If Disable
      DisableGadget(#PB_GadgetType_Button, 1)
      DisableGadget(#PB_GadgetType_ButtonImage, 1)
      DisableGadget(#PB_GadgetType_Calendar, 1)
      DisableGadget(#PB_GadgetType_Canvas, 1)
      DisableGadget(#PB_GadgetType_CheckBox, 1)
      DisableGadget(#PB_GadgetType_ComboBox, 1)
      DisableGadget(#PB_GadgetType_Container, 1)
      DisableGadget(#PB_GadgetType_Date, 1)
      DisableGadget(#PB_GadgetType_Editor, 1)
      DisableGadget(#PB_GadgetType_ExplorerCombo, 1)
      DisableGadget(#PB_GadgetType_ExplorerList, 1)
      DisableGadget(#PB_GadgetType_ExplorerTree, 1)
      DisableGadget(#PB_GadgetType_Frame, 1)
      DisableGadget(#PB_GadgetType_HyperLink, 1)
      DisableGadget(#PB_GadgetType_Image, 1)
      DisableGadget(#PB_GadgetType_IPAddress, 1)
      DisableGadget(#PB_GadgetType_ListIcon, 1)
      DisableGadget(#PB_GadgetType_ListView, 1)
      DisableGadget(#PB_GadgetType_Option, 1)
      DisableGadget(#PB_GadgetType_Panel, 1)
      DisableGadget(#PB_GadgetType_ProgressBar, 1)
      DisableGadget(#PB_GadgetType_Scintilla, 1)
      DisableGadget(#PB_GadgetType_ScrollArea, 1)
      DisableGadget(#PB_GadgetType_Shortcut, 1)
      DisableGadget(#PB_GadgetType_Spin, 1)
      DisableGadget(#PB_GadgetType_Splitter, 1)
      DisableGadget(#PB_GadgetType_String, 1)
      DisableGadget(#PB_GadgetType_Text, 1)
      DisableGadget(#PB_GadgetType_TrackBar, 1)
      DisableGadget(#PB_GadgetType_Tree, 1)
   EndIf
   ClipGadgets( WindowID(#WinMain) )
EndIf

; Определяем тему системы при запуске и применяем
CurrentDark = IsSystemDark()
RedrawUI(CurrentDark)
InitThemeWatcher(#WinMain)

Define Event.i
Repeat
   Event = WaitWindowEvent()
   
   Select Event
      Case #Event_SystemThemeChanged
         CurrentDark = IsSystemDark()
         RedrawUI(CurrentDark)
         
      Case #PB_Event_Gadget
         If EventGadget() = #BtnThemeToggle
            CurrentDark = Bool(Not CurrentDark)
            RedrawUI(CurrentDark)
           ClipGadgets( WindowID(#WinMain) )
        EndIf
   EndSelect
Until Event = #PB_Event_CloseWindow


; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 475
; FirstLine = 417
; Folding = --------+--
; EnableXP
; DPIAware