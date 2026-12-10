IncludePath "../../"
XIncludeFile "widgets.pbi"

CompilerIf #PB_Compiler_IsMainFile
   EnableExplicit
   UseWidgets( )
   
   Procedure all_events( )
      Debug EventGadget( )
   EndProcedure
   
   ; Shows possible flags of ButtonGadget in action...
   If OpenWindow(0, 0, 0, 222, 200, "ButtonGadgets", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
      ButtonGadget(0, 10, 10, 200, 20, "Standard Button")
      Gadget(#__TYPE_Button, 1, 10, 40, 200, 20, "Left Button", #PB_Button_Left)
      ButtonGadget(2, 10, 70, 200, 20, "Right Button", #PB_Button_Right)
      Gadget(#__TYPE_Button, 3, 10,100, 200, 60, "Multiline Button  (longer text gets automatically wrapped)", #PB_Button_MultiLine)
      ButtonGadget(4, 10,170, 200, 20, "Toggle Button", #PB_Button_Toggle)
      
      Bind( 0, @all_events( ), #PB_EventType_LeftClick)
      Bind( 1, @all_events( ), #PB_EventType_LeftClick)
      Bind( 2, @all_events( ), #PB_EventType_LeftClick)
      Bind( 3, @all_events( ), #PB_EventType_LeftClick)
        
      ; Bind( #PB_Event_Gadget, @all_events( ), #PB_EventType_LeftClick)
      ; BindEvent( #PB_Event_Gadget, @all_events( ))
      Repeat : Until WaitWindowEvent() = #PB_Event_CloseWindow
   EndIf   
CompilerEndIf

; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 23
; FirstLine = 2
; Folding = -
; EnableXP
; DPIAware