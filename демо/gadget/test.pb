IncludePath "../../"
XIncludeFile "widgets.pbi"

CompilerIf #PB_Compiler_IsMainFile
   EnableExplicit
   UseWidgets( )
   
    ; Shows using of several panels...
   If OpenWindow(0, 0, 0, 322, 220, "PanelGadget", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
      
      Gadget(#__TYPE_Scroll, 1, 30, 30, 200, 60, "", 0,301,139 )

;     PanelGadget     (0, 8, 8, 306, 203)
;       AddGadgetItem (0, -1, "Panel 1")
;       Gadget (#__TYPE_Panel, 1, 5, 5, 190, 166)
;       AddItem(widget( ), -1, "Sub-Panel 1")
;       ButtonGadget(7, 20, 15, 80, 24,"Button 7")
;       AddItem(widget( ), -1, "Sub-Panel 2")
;       ButtonGadget(17, 20, 15, 80, 24,"Button 17")
;       CloseList()
;      ButtonGadget(22, 200, 15, 80, 24,"Button 1")
;        
;       AddGadgetItem (0, -1,"Panel 2")
;         ButtonGadget(2, 10, 15, 80, 24,"Button 1")
;         ButtonGadget(3, 95, 15, 80, 24,"Button 2")
;     CloseGadgetList()
      
    Repeat : Until WaitWindowEvent() = #PB_Event_CloseWindow
  EndIf

CompilerEndIf

; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 10
; FirstLine = 3
; Folding = -
; EnableXP
; DPIAware