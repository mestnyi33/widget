
IncludePath "../../../../"
XIncludeFile "widgets.pbi"


CompilerIf #PB_Compiler_IsMainFile
   EnableExplicit
   UseWidgets( )
   ;test_delete = 1
   
   Global._S_WIDGET *r1, *r2, *r3
   
   Procedure OpenMessage( title.s, Text.s, flags = 0, parentID = 0)
      ProcedureReturn #PB_MessageRequester_Yes
      ; ProcedureReturn Message(title, Text, flags, parentID )
      ; ProcedureReturn MessageRequester(title, Text, flags, parentID );
   EndProcedure
   
   Procedure CallBack( )
      Protected._s_WIDGET *g = EventWidget( )
      
      Select WidgetEvent( )
         Case #__event_close
            Debug "  do close - [" + *g\class +"]"
            
            Select EventWindow( ) 
               Case 1 
                  Debug "  disable close - [" + *g\class +"]"
                  ProcedureReturn #False
                  
               Default
                  Debug "     ;"
                  
                  If EventWindow( ) = 2 
                     If #PB_MessageRequester_Yes = OpenMessage( "message", "Quit the program?", #PB_MessageRequester_YesNo | #PB_MessageRequester_Info )
                        ProcedureReturn #PB_All
                     Else
                        ProcedureReturn #False
                     EndIf
                  Else
                     ProcedureReturn #True
                  EndIf
            EndSelect
            
         Case #__event_free
            Debug "    do free - [" + *g\class +"]"
            If is_root_(*g) 
               Debug "     ;"
            EndIf
            
;             ;\\ Uncomment to see deletions of buttons only
;             If #__type_button = *g\type
;                ProcedureReturn #True
;             Else
;                ProcedureReturn #False
;             EndIf
            
            ProcedureReturn #True
      EndSelect
   EndProcedure
   
   ;\\
   *r1 = Open(0, 0, 0, 300, 200, "window_0", #PB_Window_SystemMenu |
                                       #PB_Window_SizeGadget |
                                       #PB_Window_MinimizeGadget |
                                       #PB_Window_MaximizeGadget )
   
   SetClass(Root( ), "window_0_root" )
   Container( 10,10,240,140 ) : SetClass(widget( ), "window_0_cont_1" )
   Button(10,10,200,50,"window_0_butt_1")
   SetClass(widget( ), "window_0_butt_1" )
   Button(10,65,200,50,"window_0_butt_2")
   SetClass(widget( ), "window_0_butt_2" )
   
   ;\\
   *r2 = Open(1, 200, 100, 300, 200, "window_1", #PB_Window_SystemMenu |
                                           #PB_Window_SizeGadget |
                                           #PB_Window_MinimizeGadget |
                                           #PB_Window_MaximizeGadget )
   
   SetClass(Root( ), "window_1_root" )
   Container( 10,10,240,140 ) : SetClass(widget( ), "window_1_cont_1" )
   Button(10,10,200,50,"window_1_butt_1")
   SetClass(widget( ), "window_1_butt_1" )
   Button(10,65,200,50,"window_1_butt_2")
   SetClass(widget( ), "window_1_butt_2" )
   
   ;\\
   *r3 = Open(2, 400, 200, 300, 200, "window_2", #PB_Window_SystemMenu |
                                           #PB_Window_SizeGadget |
                                           #PB_Window_MinimizeGadget |
                                           #PB_Window_MaximizeGadget )
   
   SetClass(Root( ), "window_2_root" )
   Container( 10,10,240,140 ) : SetClass(widget( ), "window_2_cont_1" )
   Button(10,10,200,50,"button_2_butt_1")
   SetClass(widget( ), "button_2_butt_1" )
   Button(10,65,200,50,"window_2_butt_2")
   SetClass(widget( ), "window_2_butt_2" )
   
   
   ;    
   ;    ;\\
   ;    ForEach roots( )
   ;       Debug roots( )\class
   ;    Next
   ;    
   ;    ;   Debug ""
   ;    ;   Define canvas, window
   ;    ;   ForEach roots( )
   ;    ;      Debug roots( )\class
   ;    ;      canvas = roots( )\canvas\gadget
   ;    ;      window = roots( )\canvas\window
   ;    ;      
   ;    ;      DeleteMapElement(roots( ))
   ;    ;      FreeGadget( canvas )
   ;    ;      CloseWindow( window )
   ;    ;      
   ;    ;      ResetMap(roots( ))
   ;    ;   Next
   ;    ;   
   ;    ;   If Not MapSize(roots( ))
   ;    ;     Debug "0"
   ;    ;     End
   ;    ;   EndIf
   ;    ;   
   
   ; Bind( *r1, @CallBack( ) ) ; Ok
   ; Bind( *r2, @CallBack( ) ) ; Ok
   ; Bind( *r3, @CallBack( ) ) ; Ok
    Bind( #PB_All, @CallBack( ) ) ; Ok
   
   ;\\
   ; Repeat : Until WaitWindowEvent( ) = #PB_Event_CloseWindow
   WaitClose( )
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 33
; FirstLine = 18
; Folding = --
; EnableXP