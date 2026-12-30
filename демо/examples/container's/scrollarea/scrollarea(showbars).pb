XIncludeFile "../../../../widgets.pbi"

CompilerIf #PB_Compiler_IsMainFile
  UseWidgets( )
  
  EnableExplicit
  Global Event.i, MyCanvas, *spl1,*spl2
  Global X=100,Y=100, Width=420, Height=420 , focus
  
  Procedure ScrollBars_ChangeEvents( )
     Debug " ---- " + EventString( WidgetEvent( ))
  EndProcedure
  
  
  If Not OpenWindow(0, 0, 0, Width+X*2+20, Height+Y*2+20, "Move/Drag Canvas Image", #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_ScreenCentered) 
    MessageRequester("Fatal error", "Program terminated.")
    End
  EndIf
  
  MyCanvas = GetCanvasGadget(Open(0, 10, 10));, #PB_Ignore, #PB_Ignore, #PB_Canvas_Keyboard, @Canvas_CallBack()))
  ; a_init( Root() )
  
  ; Define *mdi = ScrollArea(0,0,0,0, 308,232,1,#__flag_autosize)
  ; Define *mdi = ScrollArea(x,y,width, height, 288,212,1)
  Define *MDI = ScrollArea(10, 10, 160,95, 288,212,1) ; reClip - Window 140 75 - 124 59
  Define._s_WIDGET *v = VBar(*MDI)
  Define._s_WIDGET *h = HBar(*MDI)
  *v\mask &~ #__MASK_Gradient
  ; 
  Debug " * "+Width(*mdi, #__c_inner)+" "+Height(*mdi, #__c_inner)
  
  ; add childrens to mdi gadget
  Define *g0 = Button(20, 20, 288,212, "button1", #PB_Button_Left|#__flag_Top)
  Define *g1 = Button(50, 50, 288,212, "button2", #PB_Button_Left|#__flag_Top)
  
  ; Debug " - test parent - mdi show and size scroll bars - "
  ; Resize(*mdi,#PB_Ignore,#PB_Ignore,308,232 )
  ; Resize(*mdi,#PB_Ignore,#PB_Ignore,307,#PB_Ignore )
   Resize(*mdi,#PB_Ignore,#PB_Ignore,#PB_Ignore,231 )
  ; Resize(*mdi,#PB_Ignore,#PB_Ignore,307,231 )
  
  ; Debug " - test child - mdi show and size scroll bars - "
  ; Resize(*g0,#PB_Ignore,#PB_Ignore,392,368 )
  ; Resize(*g0,113,#PB_Ignore,#PB_Ignore,#PB_Ignore )
  ; Resize(*g0,#PB_Ignore,189,#PB_Ignore,#PB_Ignore )
  ; Resize(*g0,113,189,#PB_Ignore,#PB_Ignore )
  
   
  Bind( *mdi, @ScrollBars_ChangeEvents( ), #__event_ScrollChange ) 
  
  Repeat
    Event = WaitWindowEvent()
  Until Event = #PB_Event_CloseWindow
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 27
; FirstLine = 18
; Folding = -
; EnableXP
; DPIAware