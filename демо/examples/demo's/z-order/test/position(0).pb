XIncludeFile "../../../../../widgets.pbi"
; надо исправить scroll\v draw width

CompilerIf #PB_Compiler_IsMainFile
  UseWidgets( )
  
  EnableExplicit
  Global Event.i, MyCanvas
  Global X=100,Y=100, Width=420, Height=420 , focus
  
  If Not OpenWindow(0, 0, 0, Width+X*2+20, Height+Y*2+20, "Move/Drag Canvas Image", #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_ScreenCentered) 
    MessageRequester("Fatal error", "Program terminated.")
    End
  EndIf
  
  MyCanvas = GetCanvasGadget(Open(0, 10, 10));, #PB_Ignore, #PB_Ignore, #PB_Canvas_Keyboard, @Canvas_CallBack()))
  
  ; last-root
   Define *w = Window(10,10,200,200, "window_main", #PB_Window_SystemMenu|#__flag_autosize) : SetClass(*w, "window_main")
  
  Define *f0 = Window(10,10,200,200, "form_0", #PB_Window_SystemMenu, *w) : SetClass(*f0, "form_0")
;   Button(10,10,100,30,"button_0_0") : SetClass(widget(), GetText(widget()))
;   Button(10,50,100,30,"button_0_1") : SetClass(widget(), GetText(widget()))
;   Button(10,90,100,30,"button_0_2") : SetClass(widget(), GetText(widget()))
  
  Define *g1 = Container(30,10,200,200) : SetClass(*g1, "container_1")
  Button(10,10,100,30,"button_1_0") : SetClass(widget(), GetText(widget()))
  Button(10,50,100,30,"button_1_1") : SetClass(widget(), GetText(widget()))
  Button(10,90,100,30,"button_1_2") : SetClass(widget(), GetText(widget()))

  Define *g2 = Container(50,10,200,200) : SetClass(*g2, "container_2")
  Button(10,10,100,30,"button_2_0") : SetClass(widget(), GetText(widget()))
  Button(10,50,100,30,"button_2_1") : SetClass(widget(), GetText(widget()))
  Button(10,90,100,30,"button_2_2") : SetClass(widget(), GetText(widget()))
;   
  Define *f1 = Window(120,40,200,200, "form_1", #PB_Window_SystemMenu, *w) : SetClass(*f1, "form_1")
  Button(10,10,80,30,"button_0") : SetClass(widget(), GetText(widget()))
  Button(10,50,80,30,"button_1") : SetClass(widget(), GetText(widget()))
  Button(10,90,80,30,"button_2") : SetClass(widget(), GetText(widget()))
  
  OpenList(*f0)
  Button(10,10,130,30,"button_0_0") : SetClass(widget(), GetText(widget()))
  Button(10,50,130,30,"button_0_1") : SetClass(widget(), GetText(widget()))
  Button(10,90,130,30,"button_0_2") : SetClass(widget(), GetText(widget()))
  CloseList()
  
;   ;SortStructuredList(widget(), #PB_Sort_Ascending, OffsetOf(_s_count\index), TypeOf(_s_count\index))
            
           
;   Resize(*g2, #PB_Ignore, 300, #PB_Ignore, #PB_Ignore)
;   Resize(*g1, 300, #PB_Ignore, #PB_Ignore, #PB_Ignore)
  Debug "---->>"
  If StartNext(widget(), Root())
    Debug ""+ Space((widget()\level-1)*5) +" "+ widget()\class
    StopNext(widget(), Root())
    EndIf
  Debug "<<----"
  
  
; debug >> result 
;   ---->>
;    window_main
;        form_0
;            container_1
;                button_1_0
;                button_1_1
;                button_1_2
;                container_2
;                    button_2_0
;                    button_2_1
;                    button_2_2
;            button_0_0
;            button_0_1
;            button_0_2
;        form_1
;            button_0
;            button_1
;            button_2
;   <<----

  WaitClose( )
  Repeat
    Event = WaitWindowEvent()
  Until Event = #PB_Event_CloseWindow
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 53
; FirstLine = 42
; Folding = -
; EnableXP