
IncludePath "../../../../"
XIncludeFile "widgets.pbi"


;- EXAMPLE
CompilerIf #PB_Compiler_IsMainFile
   UseWidgets( )
   EnableExplicit
   
   Global tree_view
   Global *this._s_widget
   Global *root._S_widget
   Global NewMap wlist.i()
   Global.i Canvas_0, gEvent, gQuit, X=10,Y=10
   Global state, direction = 1, Width, Height, Window, defWidth, defHeight
   
   
   Procedure all_events()
      Protected *eventWidget._s_widget = EventWidget()
      Select WidgetEvent()
         Case #__event_MouseEnter
            If tree_view
               ClearItems(tree_view)
               
               ;Debug *eventWidget
               If *eventWidget And *eventWidget\align
                  ;Debug AnchorLeft(*eventWidget)
                  If GetText(*eventWidget) = "parent stretch"
                     ; *eventWidget = *eventWidget\parent
                  EndIf
                  
                  If *eventWidget And *eventWidget\align
                     If *eventWidget\align\left > 0
                        AddItem(tree_view, -1, "LEFT")
                     ElseIf *eventWidget\align\left < 0
                        AddItem(tree_view, -1, "LEFT-PROPORTIONAL")
                     EndIf
                     
                     If *EventWidget\align\right > 0
                        AddItem(tree_view, -1, "RIGHT")
                     ElseIf *eventWidget\align\right < 0
                        AddItem(tree_view, -1, "RIGHT-PROPORTIONAL")
                     EndIf
                     
                     If *EventWidget\align\top > 0
                        AddItem(tree_view, -1, "TOP")
                     ElseIf *eventWidget\align\top < 0
                        AddItem(tree_view, -1, "TOP-PROPORTIONAL")
                     EndIf
                     
                     If *EventWidget\align\bottom > 0
                        AddItem(tree_view, -1, "BOTTOM")
                     ElseIf *eventWidget\align\bottom < 0
                        AddItem(tree_view, -1, "BOTTOM-PROPORTIONAL")
                     EndIf
                     
                     If Not (*eventWidget\align\left Or *EventWidget\align\top Or *EventWidget\align\right Or *EventWidget\align\bottom)
                        AddItem(tree_view, -1, "CENTER")
                     EndIf
                     
                     ReDraw( GetRoot(tree_view))
                  EndIf
               EndIf
            EndIf
            
;             If window <> *eventWidget\root\canvas\window
;                window = *eventWidget\root\canvas\window
;                defWidth = Width(Root())
;                defHeight = Height(Root())
;                Width = defWidth
;                Height = defHeight
;                
;                AddWindowTimer(window, 1, 10)
;                StickyWindow( window, 1 )
;                ;SetActiveWindow( window )
;             EndIf
;          Case #__event_MouseLeave
;             If Not *EventWidget\mask & #__mask_hover
;                RemoveWindowTimer(window, 1)
;                StickyWindow( window, 0 )
;                ResizeWindow(window, #PB_Ignore, #PB_Ignore, defWidth, defHeight)
;                window = -1
;             EndIf
            
      EndSelect
   EndProcedure
   
   Procedure example_1( )
      *root = Open( 1, 30, 465, 190, 200, #PB_Compiler_Procedure+"(proportional-alignment (alexample_1))", #PB_Window_SizeGadget)
      Canvas_0 = GetCanvasGadget(*root)
      Window = GetCanvasWindow(*root)
      SetColor(*root, #PB_Gadget_BackColor, $FFACE3FF )
      
      wlist(Hex(2)) = Button(55, 5, 80, 20, "center")   ; center \2     align_proportional_horizontal
      wlist(Hex(3)) = Button(55, 25, 80, 20, "right")   ; right         #right
      wlist(Hex(4)) = Container(55, 45, 80, 20)         ; stretch       #stretch 
      wlist(Hex(44)) = Button(0, 5, 80, 20, "parent stretch")
      CloseList()
      
      wlist(Hex(5)) = Button(55, 65, 80, 20, ">>|<<")    ; proportional  #proportion
      
      wlist(Hex(6)) = Button(10, 90, 80, 20, ">>|", #PB_Button_Right) ; proportional
      wlist(Hex(7)) = Button(100, 90, 80, 20, "|<<", #PB_Button_Left) ; proportional
      
      wlist(Hex(8)) = Button(10, 115, 50, 20, ">>|", #PB_Button_Right) ; proportional
      wlist(Hex(9)) = Button(60, 115, 20, 20, "|")                     ; proportional
      wlist(Hex(10)) = Button(80, 115, 30, 20, "<<>>")                 ; proportional
      wlist(Hex(11)) = Button(110, 115, 20, 20, "|")                   ; proportional
      wlist(Hex(12)) = Button(130, 115, 50, 20, "|<<", #PB_Button_Left); proportional
      
      
      SetAlignment(wlist(Hex(2)), 0, 0,1,0,#__FLAG_proportional )    
      SetAlignment(wlist(Hex(3)), 0, 0,0,1,0 )
      SetAlignment(wlist(Hex(4)), 0, 1,#__FLAG_proportional,1,1 )
      
      SetAlignment(wlist(Hex(44)), 0, 0,1,0,0 )
      SetAlignment(wlist(Hex(5)), 0, #__FLAG_proportional,0,#__FLAG_proportional,1 )
      
      SetAlignment(wlist(Hex(6)), 0, 1,0,#__FLAG_proportional,1 )
      SetAlignment(wlist(Hex(7)), 0, #__FLAG_proportional,0,1,1 )
      
      SetAlignment(wlist(Hex(8)), 0, 1,0,0,1 )
      SetAlignment(wlist(Hex(9)), 0, 1,0,0,1 )
      SetAlignment(wlist(Hex(10)), 0, 1,0,1,1 )
      SetAlignment(wlist(Hex(11)), 0, 0,0,1,1 )
      SetAlignment(wlist(Hex(12)), 0, 0,0,1,1 )
      
      ResizeWindow(Window, #PB_Ignore, #PB_Ignore, 260,260)
   EndProcedure
   
   Procedure example_2( )
      *root = Open( 2, 310, 30, 190, 200, #PB_Compiler_Procedure+"(alignment-auto-indent)", #PB_Window_SizeGadget)
      Canvas_0 = GetCanvasGadget(*root)
      Window = GetCanvasWindow(*root)
      
      wlist(Hex(10)) = Button(0, 0, 90, 50, "left&center&right")      
      wlist(Hex(11)) = Button(0, 0, 90, 50, "top&center&bottom")      
      
      wlist(Hex(1)) = Button(0, 0, 80, 40, "left")        ; center \2     align_proportional_horizontal
      wlist(Hex(2)) = Button(0, 0, 80, 40, "top")         ; center \2     align_proportional_horizontal
      wlist(Hex(3)) = Button(0, 0, 80, 40, "right")       ; right         #right
      wlist(Hex(4)) = Button(0, 0, 80, 40, "bottom")      ; right         #right
      
      wlist(Hex(5)) = Button(0, 0, 80, 40, "center")      ; center \2     align_proportional_horizontal
      
      wlist(Hex(6)) = Button(0, 0, 80, 40, "left&top")    ; right         #right
      wlist(Hex(7)) = Button(0, 0, 80, 40, "right&top")   ; right         #right
      wlist(Hex(8)) = Button(0, 0, 80, 40, "left&bottom") ; right         #right
      wlist(Hex(9)) = Button(0, 0, 80, 40, "right&bottom"); right         #right
      
      Define position = 1;#__FLAG_AutoSize
      Define mode = #__FLAG_AutoSize
      SetAlignment( wlist(Hex(1)), mode, position,0,0,0 )
      SetAlignment( wlist(Hex(2)), mode, 0,position,0,0 )
      SetAlignment( wlist(Hex(3)), mode, 0,0,position,0 )
      SetAlignment( wlist(Hex(4)), mode, 0,0,0,position )
      
      SetAlignment( wlist(Hex(6)), mode, position,position,0,0 )
      SetAlignment( wlist(Hex(7)), mode, 0,position,position,0 )
      SetAlignment( wlist(Hex(8)), mode, position,0,0,position )
      SetAlignment( wlist(Hex(9)), mode, 0,0,position,position )
      
      SetAlignment( wlist(Hex(10)), mode, position,0,position,0 )
      SetAlignment( wlist(Hex(11)), mode, 0,position,0,position )
      
      SetAlignment( wlist(Hex(5)), #__FLAG_center ) ; , 0,0,0,0 )
      
      
      ResizeWindow(Window, #PB_Ignore, #PB_Ignore, 249,129)
   EndProcedure
   
   Procedure example_3( )
      *root = Open( 3, 310, 200, 390, 200, #PB_Compiler_Procedure+"(gadget-auto-dock)", #PB_Window_SizeGadget)
      Canvas_0 = GetCanvasGadget(*root)
      Window = GetCanvasWindow(*root)
      
      wlist(Hex(1)) = Button(0, 0, 60, 20, "left1")  
      wlist(Hex(2)) = Button(0, 0, 80, 40, "top1")   
      wlist(Hex(3)) = Button(0, 0, 40, 20, "right1")    
      wlist(Hex(4)) = Button(0, 0, 80, 20, "bottom1")   
      
      wlist(Hex(11)) = Button(0, 0, 40, 20, "left2")   
      wlist(Hex(33)) = Button(0, 0, 60, 40, "right2")   
      wlist(Hex(22)) = Button(0, 0, 80, 20, "top2")   
      wlist(Hex(44)) = Button(0, 0, 80, 40, "bottom2")   
      
      ;wlist(Hex(5)) = Window(0, 0, 80, 20, "")   
      ;wlist(Hex(5)) = Container(0, 0, 80, 20)   
      wlist(Hex(5)) = ScrollArea(0, 0, 80, 20, 500,500,1)   
      ;SetFrame(wlist(Hex(5)), 1 )
      
      wlist(Hex(51)) = Button(0, 0, 60, 20, "left3")  
      wlist(Hex(52)) = Button(0, 0, 80, 40, "top3")   
      wlist(Hex(53)) = Button(0, 0, 60, 20, "right3")    
      wlist(Hex(54)) = Button(0, 0, 80, 20, "bottom3")   
      
      wlist(Hex(55)) = Button(0, 0, 80, 20, "center")   
      
      CloseList()
      
      
      SetAlignment(wlist(Hex(1)), #__FLAG_full|#__FLAG_left ) 
      SetAlignment(wlist(Hex(2)), #__FLAG_full|#__FLAG_top ) 
      SetAlignment(wlist(Hex(3)), #__FLAG_full|#__FLAG_right )              
      SetAlignment(wlist(Hex(4)), #__FLAG_full|#__FLAG_bottom )      
      ;     SetAlignment(wlist(Hex(1)), #__FLAG_full, 1,0,0,0 ) 
      ;     SetAlignment(wlist(Hex(2)), #__FLAG_full, 0,1,0,0 ) 
      ;     SetAlignment(wlist(Hex(3)), #__FLAG_full, 0,0,1,0 )              
      ;     SetAlignment(wlist(Hex(4)), #__FLAG_full, 0,0,0,1 )      
      
      SetAlignment(wlist(Hex(11)), #__FLAG_full, 1,0,0,0 ) 
      SetAlignment(wlist(Hex(22)), #__FLAG_full, 0,1,0,0 ) 
      SetAlignment(wlist(Hex(33)), #__FLAG_full, 0,0,1,0 )              
      SetAlignment(wlist(Hex(44)), #__FLAG_full, 0,0,0,1 )      
      
      SetAlignment(wlist(Hex(5)), #__FLAG_full )
      
      SetAlignment(wlist(Hex(51)), #__FLAG_full, 1,0,0,0 ) 
      SetAlignment(wlist(Hex(52)), #__FLAG_full, 0,1,0,0 ) 
      SetAlignment(wlist(Hex(53)), #__FLAG_full, 0,0,1,0 )              
      SetAlignment(wlist(Hex(54)), #__FLAG_full, 0,0,0,1 )      
      
      SetAlignment(wlist(Hex(55)), #__FLAG_full )
      
      ResizeWindow(Window, #PB_Ignore, #PB_Ignore, 370,229) ;460,360)
   EndProcedure
   
   Procedure example_4( )
      ;ProcedureReturn 
      *root = Open( 4, 450, 460, 390, 200, #PB_Compiler_Procedure+"(window-auto-dock)", #PB_Window_SizeGadget)
      Canvas_0 = GetCanvasGadget(*root)
      Window = GetCanvasWindow(*root)
      
      wlist(Hex(1)) = Window(0, 0, 60, 20, "left1", #__FLAG_nogadgets)  
      wlist(Hex(2)) = Window(0, 0, 80, 40, "top1", #__FLAG_nogadgets)   
      wlist(Hex(3)) = Window(0, 0, 40, 20, "right1", #__FLAG_nogadgets)    
      wlist(Hex(4)) = Window(0, 0, 80, 20, "bottom1", #__FLAG_nogadgets)   
      
      wlist(Hex(11)) = Window(0, 0, 40, 20, "left2", #__FLAG_nogadgets)   
      wlist(Hex(33)) = Window(0, 0, 60, 40, "right2", #__FLAG_nogadgets)   
      wlist(Hex(22)) = Window(0, 0, 80, 20, "top2", #__FLAG_nogadgets)   
      wlist(Hex(44)) = Window(0, 0, 80, 40, "bottom2", #__FLAG_nogadgets)   
      
      wlist(Hex(5)) = Window(0, 0, 80, 20, "")   
      ;wlist(Hex(5)) = Container(0, 0, 80, 20)   
      wlist(Hex(51)) = Window(0, 0, 60, 20, "left3", #__FLAG_nogadgets, wlist(Hex(5)))  
      wlist(Hex(52)) = Window(0, 0, 80, 40, "top3", #__FLAG_nogadgets, wlist(Hex(5)))   
      wlist(Hex(53)) = Window(0, 0, 60, 20, "right3", #__FLAG_nogadgets, wlist(Hex(5)))    
      wlist(Hex(54)) = Window(0, 0, 80, 20, "bottom3", #__FLAG_nogadgets, wlist(Hex(5)))   
      
      wlist(Hex(55)) = Window(0, 0, 80, 20, "center", #__FLAG_nogadgets, wlist(Hex(5)))   
      
      CloseList()
      ;     SetFrame(wlist(Hex(5)), 10 )
      ;     SetFrame(wlist(Hex(1)), 10 )
      ;     SetFrame(wlist(Hex(55)), 1 )
      
      SetAlignment(wlist(Hex(1)), #__FLAG_full|#__FLAG_left ) 
      SetAlignment(wlist(Hex(2)), #__FLAG_full|#__FLAG_top ) 
      SetAlignment(wlist(Hex(3)), #__FLAG_full|#__FLAG_right )              
      SetAlignment(wlist(Hex(4)), #__FLAG_full|#__FLAG_bottom )      
      ;     SetAlignment(wlist(Hex(1)), #__FLAG_full, 1,0,0,0 ) 
      ;     SetAlignment(wlist(Hex(2)), #__FLAG_full, 0,1,0,0 ) 
      ;     SetAlignment(wlist(Hex(3)), #__FLAG_full, 0,0,1,0 )              
      ;     SetAlignment(wlist(Hex(4)), #__FLAG_full, 0,0,0,1 )      
      
      SetAlignment(wlist(Hex(11)), #__FLAG_full, 1,0,0,0 ) 
      SetAlignment(wlist(Hex(22)), #__FLAG_full, 0,1,0,0 ) 
      SetAlignment(wlist(Hex(33)), #__FLAG_full, 0,0,1,0 )              
      SetAlignment(wlist(Hex(44)), #__FLAG_full, 0,0,0,1 )      
      
      SetAlignment(wlist(Hex(5)), #__FLAG_full )
      
      SetAlignment(wlist(Hex(51)), #__FLAG_full, 1,0,0,0 ) 
      SetAlignment(wlist(Hex(52)), #__FLAG_full, 0,1,0,0 ) 
      SetAlignment(wlist(Hex(53)), #__FLAG_full, 0,0,1,0 )              
      SetAlignment(wlist(Hex(54)), #__FLAG_full, 0,0,0,1 )      
      
      SetAlignment(wlist(Hex(55)), #__FLAG_full )
      
      ResizeWindow(Window, #PB_Ignore, #PB_Ignore, 460,360)
   EndProcedure
   
   Procedure example_5( )
      *root = Open( 5, 700, 200, 390, 200, #PB_Compiler_Procedure+"(auto-alignment)", #PB_Window_SizeGadget)
      Canvas_0 = GetCanvasGadget(*root)
      Window = GetCanvasWindow(*root)
      
      wlist(Hex(1)) = Button(0, 0, 60, 20, "left1")  
      wlist(Hex(2)) = Button(0, 0, 80, 40, "top1")   
      wlist(Hex(3)) = Button(0, 0, 60, 20, "right1")    
      wlist(Hex(4)) = Button(0, 0, 80, 20, "bottom1")   
      
      wlist(Hex(11)) = Button(0, 0, 40, 20, "left2")   
      wlist(Hex(33)) = Button(0, 0, 40, 40, "right2")   
      wlist(Hex(22)) = Button(0, 0, 80, 20, "top2")   
      wlist(Hex(44)) = Button(0, 0, 80, 40, "bottom2")   
      
      wlist(Hex(5)) = Window(0, 0, 80, 20, "")   
      ;wlist(Hex(5)) = Container(0, 0, 80, 20)   
      wlist(Hex(51)) = Button(0, 0, 60, 20, "left3")  
      wlist(Hex(52)) = Button(0, 0, 80, 40, "top3")   
      wlist(Hex(53)) = Button(0, 0, 60, 20, "right3")    
      wlist(Hex(54)) = Button(0, 0, 80, 20, "bottom3")   
      
      wlist(Hex(55)) = Button(0, 0, 80, 20, "center")   
      
      CloseList()
      
      SetAlignment(wlist(Hex(1)), #__FLAG_AutoSize|#__FLAG_left ) 
      SetAlignment(wlist(Hex(2)), #__FLAG_AutoSize|#__FLAG_top ) 
      SetAlignment(wlist(Hex(3)), #__FLAG_AutoSize|#__FLAG_right )              
      SetAlignment(wlist(Hex(4)), #__FLAG_AutoSize|#__FLAG_bottom )      
      ;     SetAlignment(wlist(Hex(1)), #__FLAG_AutoSize, 1,0,0,0 ) 
      ;     SetAlignment(wlist(Hex(2)), #__FLAG_AutoSize, 0,1,0,0 ) 
      ;     SetAlignment(wlist(Hex(3)), #__FLAG_AutoSize, 0,0,1,0 )              
      ;     SetAlignment(wlist(Hex(4)), #__FLAG_AutoSize, 0,0,0,1 )      
      
      SetAlignment(wlist(Hex(11)), #__FLAG_AutoSize, 1,0,0,0 ) 
      SetAlignment(wlist(Hex(22)), #__FLAG_AutoSize, 0,1,0,0 ) 
      SetAlignment(wlist(Hex(33)), #__FLAG_AutoSize, 0,0,1,0 )              
      SetAlignment(wlist(Hex(44)), #__FLAG_AutoSize, 0,0,0,1 )      
      
      
      SetAlignment(wlist(Hex(5)), #__FLAG_Full )
      
      SetAlignment(wlist(Hex(51)), #__FLAG_AutoSize, 1,0,0,0 ) 
      SetAlignment(wlist(Hex(52)), #__FLAG_AutoSize, 0,1,0,0 ) 
      SetAlignment(wlist(Hex(53)), #__FLAG_AutoSize, 0,0,1,0 )              
      SetAlignment(wlist(Hex(54)), #__FLAG_AutoSize, 0,0,0,1 )      
      ;     
      SetAlignment(wlist(Hex(55)), #__FLAG_Full )
      
      ResizeWindow(Window, #PB_Ignore, #PB_Ignore, 370,229) ;460,360)
   EndProcedure
   
   Procedure example_6( )
      Protected Width = 460
      Protected Height = 200
      
      *root = Open( 6, 570, 30, Width, Height, #PB_Compiler_Procedure+"(Proportional)", #PB_Window_SizeGadget)
      Canvas_0 = GetCanvasGadget(*root)
      Window = GetCanvasWindow(*root)
      
      ;\\
      wlist(Hex(6)) = Button(10, 10, 120, 40, "left&top") 
      wlist(Hex(2)) = Button((Width-120)/2, 10, 120, 40, "top")
      wlist(Hex(7)) = Button(Width-130, 10, 120, 40, "top&right") 
      
      wlist(Hex(1)) = Button(10, (Height-40)/2, 120, 40, "left") 
      wlist(Hex(5)) = Button((Width-120)/2, (Height-40)/2, 120, 40, "center")
      wlist(Hex(3)) = Button(Width-130, (Height-40)/2, 120, 40, "right")
      
      wlist(Hex(8)) = Button(10, Height-50, 120, 40, "left&bottom")
      wlist(Hex(4)) = Button((Width-120)/2, Height-50, 120, 40, "bottom")
      wlist(Hex(9)) = Button(Width-130, Height-50, 120, 40, "bottom&right")
      
      ;\\ OK example - 1
      SetAlignment( wlist(Hex(6)), #__FLAG_proportional, 1,1,0,0 )
      SetAlignment( wlist(Hex(2)), #__FLAG_proportional, 0,1,0,0 )
      SetAlignment( wlist(Hex(7)), #__FLAG_proportional, 0,1,1,0 )
      
      SetAlignment( wlist(Hex(1)), #__FLAG_proportional, 1,0,0,0 )
      SetAlignment( wlist(Hex(5)), #__FLAG_proportional ) ; , 0,0,0,0 )
      SetAlignment( wlist(Hex(3)), #__FLAG_proportional, 0,0,1,0 )
      
      SetAlignment( wlist(Hex(8)), #__FLAG_proportional, 1,0,0,1 )
      SetAlignment( wlist(Hex(4)), #__FLAG_proportional, 0,0,0,1 )
      SetAlignment( wlist(Hex(9)), #__FLAG_proportional, 0,0,1,1 )
      
      ;      ;\\ Ok example - 2
      ;     SetAlignment( wlist(Hex(6)), #__FLAG_proportional|#__FLAG_top|#__FLAG_left )
      ;     SetAlignment( wlist(Hex(2)), #__FLAG_proportional|#__FLAG_top )
      ;     SetAlignment( wlist(Hex(7)), #__FLAG_proportional|#__FLAG_top|#__FLAG_right )
      ;     
      ;     SetAlignment( wlist(Hex(1)), #__FLAG_proportional|#__FLAG_left )
      ;     SetAlignment( wlist(Hex(5)), #__FLAG_proportional )
      ;     SetAlignment( wlist(Hex(3)), #__FLAG_proportional|#__FLAG_right )
      ;     
      ;     SetAlignment( wlist(Hex(8)), #__FLAG_proportional|#__FLAG_bottom|#__FLAG_left )
      ;     SetAlignment( wlist(Hex(4)), #__FLAG_proportional|#__FLAG_bottom )
      ;     SetAlignment( wlist(Hex(9)), #__FLAG_proportional|#__FLAG_bottom|#__FLAG_right )
      ;    
      ;     ;\\ OK example - 3
      ;     SetAlignment( wlist(Hex(6)), 0, 0                    ,0                    ,#__FLAG_proportional,#__FLAG_proportional )
      ;     SetAlignment( wlist(Hex(2)), 0, #__FLAG_proportional,0                    ,#__FLAG_proportional,#__FLAG_proportional )
      ;     SetAlignment( wlist(Hex(7)), 0, #__FLAG_proportional,0                    ,0                    ,#__FLAG_proportional )
      ;     
      ;     SetAlignment( wlist(Hex(1)), 0, 0                    ,#__FLAG_proportional,#__FLAG_proportional,#__FLAG_proportional )
      ;     SetAlignment( wlist(Hex(5)), 0, #__FLAG_proportional,#__FLAG_proportional,#__FLAG_proportional,#__FLAG_proportional )
      ;     SetAlignment( wlist(Hex(3)), 0, #__FLAG_proportional,#__FLAG_proportional,0                    ,#__FLAG_proportional )
      ;     
      ;     SetAlignment( wlist(Hex(8)), 0, 0                    ,#__FLAG_proportional,#__FLAG_proportional,0 )
      ;     SetAlignment( wlist(Hex(4)), 0, #__FLAG_proportional,#__FLAG_proportional,#__FLAG_proportional,0 )
      ;     SetAlignment( wlist(Hex(9)), 0, #__FLAG_proportional,#__FLAG_proportional,0                    ,0 )
      
      ;     ;\\ example - 4
      ;     SetAlignment( wlist(Hex(6)), #__FLAG_proportional, -5,-5,0,0 )
      ;     SetAlignment( wlist(Hex(2)), #__FLAG_proportional, 0,-5,0,0 )
      ;     SetAlignment( wlist(Hex(7)), #__FLAG_proportional, 0,-5,-5,0 )
      ;     
      ;     SetAlignment( wlist(Hex(1)), #__FLAG_proportional, -5,0,0,0 )
      ;     SetAlignment( wlist(Hex(5)), #__FLAG_proportional ) ; , 0,0,0,0 )
      ;     SetAlignment( wlist(Hex(3)), #__FLAG_proportional, 0,0,-5,0 )
      ;     
      ;     SetAlignment( wlist(hex(8)), #__FLAG_proportional, -5,0,0,-5 )
      ;     SetAlignment( wlist(Hex(4)), #__FLAG_proportional, 0,0,0,-5 )
      ;     SetAlignment( wlist(Hex(9)), #__FLAG_proportional, 0,0,-5,-5 )
      
      ResizeWindow(Window, #PB_Ignore, #PB_Ignore, 249,129);490,390)
   EndProcedure
   
   Procedure example_7( )
      Protected Width = 384
      Protected Height = 144
      
      *root = Open( 7, 830, 30, Width, Height, #PB_Compiler_Procedure+"(indent-auto-alignment (example_2))", #PB_Window_SizeGadget)
      Canvas_0 = GetCanvasGadget(*root)
      Window = GetCanvasWindow(*root)
      
      ;\\
      wlist(Hex(6)) = Button(10, 10, 120, 40, "left&top") 
      wlist(Hex(2)) = Button((Width-120)/2, 10, 120, 40, "top")
      wlist(Hex(7)) = Button(Width-130, 10, 120, 40, "top&right") 
      
      wlist(Hex(1)) = Button(10, (Height-40)/2, 120, 40, "left") 
      wlist(Hex(5)) = Button((Width-120)/2, (Height-40)/2, 120, 40, "center")
      wlist(Hex(3)) = Button(Width-130, (Height-40)/2, 120, 40, "right")
      
      wlist(Hex(8)) = Button(10, Height-50, 120, 40, "left&bottom")
      wlist(Hex(4)) = Button((Width-120)/2, Height-50, 120, 40, "bottom")
      wlist(Hex(9)) = Button(Width-130, Height-50, 120, 40, "bottom&right")
      
      ;      ;\\ Ok example - 1
      ;     SetAlignment( wlist(Hex(2)), #__FLAG_center|#__FLAG_proportional|#__FLAG_top )
      ;     SetAlignment( wlist(Hex(1)), #__FLAG_center|#__FLAG_proportional|#__FLAG_left )
      ;     SetAlignment( wlist(Hex(5)), #__FLAG_center )
      ;     SetAlignment( wlist(Hex(3)), #__FLAG_center|#__FLAG_proportional|#__FLAG_right )
      ;     SetAlignment( wlist(Hex(4)), #__FLAG_center|#__FLAG_proportional|#__FLAG_bottom )
      
      ;\\ OK example - 3
      SetAlignment( wlist(Hex(6)), 0, 1,1,#__FLAG_proportional,#__FLAG_proportional )
      SetAlignment( wlist(Hex(2)), 0, 0,1,0,#__FLAG_proportional )
      SetAlignment( wlist(Hex(7)), 0, #__FLAG_proportional,1,1,#__FLAG_proportional )
      
      SetAlignment( wlist(Hex(1)), 0, 1,0,#__FLAG_proportional,0 )
      SetAlignment( wlist(Hex(5)), #__FLAG_center ) ; , 0,0,0,0 )
      SetAlignment( wlist(Hex(3)), 0, #__FLAG_proportional,0,1,0 )
      
      SetAlignment( wlist(Hex(8)), 0, 1,#__FLAG_proportional,#__FLAG_proportional,1 )
      SetAlignment( wlist(Hex(4)), 0, 0,#__FLAG_proportional,0,1 )
      SetAlignment( wlist(Hex(9)), 0, #__FLAG_proportional,#__FLAG_proportional,1,1 )
      
      ResizeWindow(Window, #PB_Ignore, #PB_Ignore, 249,129) ;690,490)
   EndProcedure
   
   Procedure example_8( )
      *root = Open( 9, 100, 100, 300, 200, "test full + AutoSize", #PB_Window_SizeGadget)
      Window = GetCanvasWindow(*root)
      
      wlist(Hex(101)) = Button(10, 10, 80, 30, "top (full|AutoSize)")
      wlist(Hex(102)) = Button(10, 50, 80, 30, "left (full|AutoSize)")
      
      ; Передаем оба взаимоисключающих флага одновременно
      SetAlignment( wlist(Hex(101)), #__FLAG_full | #__FLAG_AutoSize | #__FLAG_top )
      SetAlignment( wlist(Hex(102)), #__FLAG_full | #__FLAG_AutoSize | #__FLAG_left )
      
      ResizeWindow(Window, #PB_Ignore, #PB_Ignore, 400, 250)
   EndProcedure
   
   ;
   Procedure example_demo()
      *root = Open( 8, 30, 30, 250, 410, "test", #PB_Window_SizeGadget)
      Canvas_0 = GetCanvasGadget(*root)
      Window = GetCanvasWindow(*root)
      
      ;     ;\\
      ;     tree_view = Tree(0, 0, 0, 0, #__FLAG_AutoSize)   
      
      ;\\
      Define tree_button1 = Button( 5,   345, 240,  25, "")
      Define tree_button2 = Button( 5,   345+30, 240, 30,"")
      
      Define hfs = #__window_FrameSize*2
      Define vfs = #__window_CaptionHeight+hfs
      Define tree_container = Window( 10, 10, 230-hfs,  325-vfs, "", #PB_Window_SystemMenu)
      tree_view = Tree(10, 10, 230-hfs-20,  325-vfs-20)  : CloseList( )
      
      SetAlignment(tree_container, 0, 1,1,1,1 )
      SetAlignment(tree_view, 0, 1,1,1,1 )
      
      SetAlignment(tree_button1, 0, 1,0,1,1 )
      SetAlignment(tree_button2, 0, 1,0,1,1 )
      
      ResizeWindow(Window, #PB_Ignore, #PB_Ignore, 260,400)
   EndProcedure
   
   example_1()
   example_2()
   example_3()
   example_4()
   example_5()
   example_6()
   example_7()
   ; example_8()
   
   example_demo( )
   
   Bind(#PB_All, @all_events())
   
   Repeat
      gEvent= WaitWindowEvent()
      
      Select gEvent
         Case #PB_Event_CloseWindow
            gQuit= #True
            
         Case #PB_Event_Timer
            If Width = defWidth
               direction = 1
            ElseIf Width = 600
               direction =- 1
            EndIf
            ;         
            Width + direction
            Height + direction
            
            If ResizeWindow(Window, #PB_Ignore, #PB_Ignore, Width, Height)
            EndIf
            
            ;          Case #PB_Event_Gadget
            ;             Select EventType( )
            ;                Case #PB_EventType_MouseEnter
            ;                   window = EventWindow()
            ;                   defWidth = Width(root())
            ;                   defHeight = Height(root())
            ;                   Width = defWidth
            ;                   Height = defHeight
            ;                   
            ;                   AddWindowTimer(window, 1, 10)
            ;                   ;StickyWindow( window, 1 )
            ;                   SetActiveWindow( window )
            ;                Case #PB_EventType_MouseLeave
            ;                   RemoveWindowTimer(window, 1)
            ;                   ;StickyWindow( window, 0 )
            ;                   ResizeWindow(window, #PB_Ignore, #PB_Ignore, defWidth, defHeight)
            ;             EndSelect
            
      EndSelect
      
   Until gQuit
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 493
; FirstLine = 471
; Folding = -----
; EnableXP
; DPIAware