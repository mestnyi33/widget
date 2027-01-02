;                                                       - PB
;                                      BarID(*address ) - ToolBarID( #ToolBar )
;                                      IsBar(*address ) - IsToolBar( #ToolBar )
;
;                                   FreeBar( *address ) - FreeToolBar( #ToolBar )
;                                 BarHeight( *address ) - ToolBarHeight( #ToolBar )
;
;                        CreateBar( *parent [, flags] ) - CreateToolBar( #ToolBar, WindowID [, Flags] )
;                            BarSeparator( [*address] ) - ToolBarSeparator( )
;             DisableBarButton( *address, item, state ) - DisableToolBarButton( #ToolBar, Button, State )
;                   GetBarButtonState( *address, item ) - GetToolBarButtonState( #ToolBar, Button )
;            SetBarButtonState( *address, item, state ) - SetToolBarButtonState( #ToolBar, Button, State )
;               BarButtonText( *address, item, text.s ) - ToolBarButtonText( #ToolBar, Button, Text$ )
;              BarButton( button, image, mode, text.s ) - ToolBarImageButton( #Button, ImageID [, Mode [, Text$]] )
;               BarButton( button, icon, mode, text.s ) - ToolBarStandardButton( #Button, #ButtonIcon [, Mode [, Text$]] )
;                BarToolTip( *address, button, text.s ) - ToolBarToolTip( #ToolBar, Button, Text$ )

;\\
XIncludeFile "../../../../widgets.pbi" 

CompilerIf #PB_Compiler_IsMainFile
   EnableExplicit
   UseWidgets( )
   UsePNGImageDecoder()
   
   Enumeration 1
      #_tb_lng_ENG
      #_tb_lng_RUS
      #_tb_lng_FRENCH
      #_tb_lng_GERMAN
   EndEnumeration

   Global *toolbar._s_widget, *g._s_widget, th=24
   
   
   Macro _Free( _ptr_ )
     If Free( _ptr_ )
         _ptr_ = #Null
      EndIf
 EndMacro

   Procedure ToolBarEvents( )
      Debug "["+WidgetEventItem( )+"] WG"
      ; _Free( #PB_All )
     Free( *g )
     Debug *g\parent  ;is_ptr_(*g)
      ;*g=Button( 10,10, 50,150,"DEMO" )
      ;*g=0
   EndProcedure
   
   Procedure PB_ToolBarEvents( )
      Debug "["+EventMenu( ) +"] PB"
   EndProcedure
   
   ;SetGadgetFont(#PB_All, LoadFont(1,"Arial", 50))
   
   If OpenWindow(0, 100, 200, 520, 380, "ToolBar example", #PB_Window_SystemMenu | #PB_Window_SizeGadget)
      
       ;If CreateToolBar(0, WindowID(0), #PB_ToolBar_Small|#PB_ToolBar_Text|#PB_ToolBar_InlineText)
      ;If CreateToolBar(0, WindowID(0), #PB_ToolBar_Large|#PB_ToolBar_Text|#PB_ToolBar_InlineText)
      ;If CreateToolBar(0, WindowID(0), #PB_ToolBar_Large|#PB_ToolBar_Text)
      
     If CreateToolBar(0, WindowID(0), #PB_ToolBar_Small|#PB_ToolBar_Text)
         ToolBarImageButton(10, LoadImage(0, #PB_Compiler_Home + "examples/sources/Data/ToolBar/New.png"), #PB_ToolBar_Normal, "New")
         ToolBarImageButton(1, LoadImage(0, #PB_Compiler_Home + "examples/sources/Data/ToolBar/Open.png"), #PB_ToolBar_Normal, "Open")
         ToolBarImageButton(2, LoadImage(0, #PB_Compiler_Home + "examples/sources/Data/ToolBar/Save.png"), #PB_ToolBar_Normal, "Save")
         
         ToolBarSeparator()
         
         ToolBarImageButton(5, LoadImage(0, #PB_Compiler_Home + "examples/sources/Data/ToolBar/Paste.png"), #PB_ToolBar_Toggle)
         ToolBarToolTip(0, 5, "Paste")
         
         ToolBarImageButton(4, LoadImage(0, #PB_Compiler_Home + "examples/sources/Data/ToolBar/Copy.png"), #PB_ToolBar_Toggle)
         ToolBarToolTip(0, 4, "Copy")
         
         ToolBarImageButton(3, LoadImage(0, #PB_Compiler_Home + "examples/sources/Data/ToolBar/Cut.png"), #PB_ToolBar_Toggle)
         ToolBarToolTip(0, 3, "Cut")
         
         ToolBarSeparator()
         
         ToolBarImageButton(6, LoadImage(0, #PB_Compiler_Home + "examples/sources/Data/ToolBar/Find.png"))
         ToolBarToolTip(0, 6, "Find a document")
      EndIf
      
      DisableToolBarButton(0, 2, 1) ; Disable the button '2'
      BindEvent( #PB_Event_Menu, @PB_ToolBarEvents( ))
   EndIf
   
   If Open( 0, 0, ToolBarHeight( 0 ), 520, 380 )
      ; If Open( 1, 550, 200, 500, 380, "ToolBar example");, #PB_Window_BorderLess ) ;      a_init(root( ))
      ; Window( 10, 10, 420, 260, "ToolBar example", #PB_Window_SystemMenu | #PB_Window_SizeGadget );| #PB_Window_NoActivate )
      
      ;*toolbar = CreateBar( widget( ), #PB_ToolBar_Small|#PB_ToolBar_Text|#PB_ToolBar_InlineText)
      ; *toolbar = CreateBar( widget( ), #PB_ToolBar_Large|#PB_ToolBar_Text|#PB_ToolBar_InlineText)
      ; *toolbar = CreateBar( widget( ), #PB_ToolBar_Large|#PB_ToolBar_Text);|#PB_ToolBar_Buttons)
      *toolbar = CreateBar( widget( ), #PB_ToolBar_Small|#PB_ToolBar_Text)
      
      If *toolbar
         SetColor( *toolbar, #PB_Gadget_BackColor, $FFDFDFDF )
         BarButton(10, LoadImage(#PB_Any, #PB_Compiler_Home + "examples/sources/Data/ToolBar/New.png"), #PB_ToolBar_Normal, "New") ;: Debug widget( )\class
         BarButton(1, LoadImage(#PB_Any, #PB_Compiler_Home + "examples/sources/Data/ToolBar/Open.png"), #PB_ToolBar_Normal, "Open")
         BarButton(2, LoadImage(#PB_Any, #PB_Compiler_Home + "examples/sources/Data/ToolBar/Save.png"), #PB_ToolBar_Normal, "Save")
         BarSeparator( )
         
         
         BarButton(5, LoadImage(#PB_Any, #PB_Compiler_Home + "examples/sources/Data/ToolBar/Paste.png"), #PB_ToolBar_Toggle)
         BarToolTip(*toolbar, 5, "Paste")
         
         BarButton(4, LoadImage(#PB_Any, #PB_Compiler_Home + "examples/sources/Data/ToolBar/Copy.png"), #PB_ToolBar_Toggle)
         BarToolTip(*toolbar, 4, "Copy")
         
         BarButton(3, LoadImage(#PB_Any, #PB_Compiler_Home + "examples/sources/Data/ToolBar/Cut.png"), #PB_ToolBar_Toggle)
         BarToolTip(*toolbar, 3, "Cut")
         
         BarSeparator( )
         
         BarButton(6, LoadImage(#PB_Any, #PB_Compiler_Home + "examples/sources/Data/ToolBar/Find.png"))
         BarToolTip(*toolbar, 6, "Find a document")
         
         BarSeparator( )
         OpenSubBar("[LENGUAGE]")
         BarItem(#_tb_lng_ENG, "ENG")
         BarItem(#_tb_lng_RUS, "RUS")
         BarItem(#_tb_lng_FRENCH, "FRENCH")
         BarItem(#_tb_lng_GERMAN, "GERMAN")
         CloseSubBar( )
         BarSeparator( )
         
         DisableBarButton(*toolbar, 2, 1) ; Disable the button '2'
         Bind( *toolbar, @ToolBarEvents( ));, #__EVENT_Change )
         ; BindBarEvent( *toolbar, #pb_all, @ToolBarEvents( ) )
      EndIf
      
    ;;  OpenList(root(), 0)
      ; SetState(*toolbar, 12 )
      *g=Button( 10,10, 50,150,"DEMO" )
      ; Bind( root( ), #PB_Default )
   EndIf
   
;    Debug "--- Проверка цепочки после Free(*g) ---"
; If StartNext( widget(), root() )
;    If widget()\parent
;       Debug widget()\class + " -> " + widget()\parent\class
;    Else
;       Debug widget()\class + " -> [NO PARENT]"
;    EndIf
;    StopNext( widget(), root() )
; EndIf
;    Debug "выход из проверки"
;    Debug root()\autosize 
;    Debug root()\haschildren

   Define Event, Quit
   Repeat
      Event = WaitWindowEvent()
      
      Select Event
            
         Case #PB_Event_Menu
            Debug Str(EventMenu())+" - event item"
            
         Case #PB_Event_CloseWindow  ; If the user has pressed on the close button
            Quit = 1
            
      EndSelect
      
   Until Quit = 1
   
   
   End   ; All resources are automatically freed
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 95
; FirstLine = 66
; Folding = f-
; EnableXP
; DPIAware