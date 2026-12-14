
IncludePath "../../../../"
XIncludeFile "widgets.pbi"


CompilerIf #PB_Compiler_IsMainFile
   EnableExplicit
   UseWidgets( )
   test_delete = 1
   
   Declare CallBack( )
   
   Procedure OpenMessage( title.s, Text.s, flags = 0, parentID = 0)
      ProcedureReturn #PB_MessageRequester_Yes
      ProcedureReturn Message(title, Text, flags, parentID )
      ProcedureReturn MessageRequester(title, Text, flags, parentID );
   EndProcedure
   
   ;\\
   Procedure CallBack( )
      Select WidgetEvent( )
         Case #__event_leftclick
            Select GetText( EventWidget( ))
               Case "button_window_0_free"
                  If #PB_MessageRequester_Yes = OpenMessage( "message", "free a "+GetWindowTitle( EventWindow( ) )+"?", #PB_MessageRequester_YesNo | #PB_MessageRequester_Info )
                     
                    ; PostClose( GetRoot( EventWidget( )))
                    Free( GetWindow( EventWidget( )))
                     
                  EndIf
                  
               Case "button_window_1_free"
                  
                  ; PostFree( GetRoot( EventWidget( )))
                  Free( GetWindow( EventWidget( )))
                  
               Case "button_window_all_free"
                  If #PB_MessageRequester_Yes = OpenMessage( "message", "Quit the program?", #PB_MessageRequester_YesNo | #PB_MessageRequester_Info | #__message_ScreenCentered )
                     
                     Free( #PB_All )
                     
                  EndIf
                  
            EndSelect
            
         Case #__event_close
            If EventWindow( ) <> 1
               Debug "  do close [" + EventWidget( )\class +"] --- "+ GetWindowTitle( EventWindow( ) )
            EndIf
            
            ;\\ demo main window
            If EventWindow( ) = 2
               If #PB_MessageRequester_Yes = OpenMessage( "message", "Quit the program?", #PB_MessageRequester_YesNo | #PB_MessageRequester_Info )
                  ProcedureReturn #PB_All ; all close
               Else
                  ProcedureReturn #False ; no close
               EndIf
               
            ElseIf EventWindow( ) = 0
               If #PB_MessageRequester_Yes = OpenMessage( "message", "Close a "+GetWindowTitle( EventWindow( ) )+"?", #PB_MessageRequester_YesNo | #PB_MessageRequester_Info )
                  ProcedureReturn #True ; current close 
               Else
                  ProcedureReturn #False ; no close
               EndIf
               
            ElseIf EventWindow( ) = 1
               Debug "desable close"
               ProcedureReturn #False
            EndIf
            
         Case #__event_free
            Debug "    do free [" + EventWidget( )\class +"]"
            
            ;\\ to send not free
            ProcedureReturn #False
            
      EndSelect
      
      ProcedureReturn #True
   EndProcedure
   
   ;\\
   Open(0, 0, 0, 300, 200, "window_0", #PB_Window_SystemMenu |
                                       #PB_Window_SizeGadget |
                                       #PB_Window_MinimizeGadget |
                                       #PB_Window_MaximizeGadget )
   
   SetClass(Root( ), "window_0_root" )
   SetBackColor( Root( ), $FFB3FDFF )
   Window( 0, 0,200, 180, "window_0", #PB_Window_SystemMenu)
   Button(10,10,200,50,"button_window_0_free")
   SetClass(widget( ), GetText(widget( )) )
   
   ;\\
   Open(1, 200, 100, 300, 200, "window_1", #PB_Window_SystemMenu |
                                           #PB_Window_SizeGadget |
                                           #PB_Window_MinimizeGadget |
                                           #PB_Window_MaximizeGadget )
   
   SetClass(Root( ), "window_1_root" )
   SetBackColor( Root( ), $FFB3FDFF )
   Window( 0, 0,200, 180, "window_1", #PB_Window_SystemMenu)
   Button(10,10,200,50,"button_window_1_free")
   SetClass(widget( ), GetText(widget( )) )
   
   ;\\
   Open(2, 400, 200, 300, 200, "window_2", #PB_Window_SystemMenu |
                                           #PB_Window_SizeGadget |
                                           #PB_Window_MinimizeGadget |
                                           #PB_Window_MaximizeGadget )
   
   SetClass(Root( ), "window_2_root" )
   SetBackColor( Root( ), $FFB3FDFF )
   Window( 0, 0,200, 180, "window_2", #PB_Window_SystemMenu)
   Button(10,10,200,50,"button_window_all_free")
   SetClass(widget( ), GetText(widget( )) )
   
   
   Procedure buttonEvent( )
      If #PB_MessageRequester_Yes = OpenMessage( "message", "Quit the program?", #PB_MessageRequester_YesNo | #PB_MessageRequester_Info )
         
         Free( #PB_All )
         
      EndIf
   EndProcedure
   ButtonGadget(1, 10,70+30,200,50, "all_root_free")
   BindGadgetEvent(1, @buttonEvent( ))
   
   ;\\
   Bind( #PB_All, @CallBack( ) )
   WaitClose( )
   
   
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 125
; FirstLine = 112
; Folding = ---
; EnableXP
; DPIAware