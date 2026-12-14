
IncludePath "../../../../"
XIncludeFile "widgets.pbi"


CompilerIf #PB_Compiler_IsMainFile
   EnableExplicit
   UseWidgets( )
   test_delete = 1
   
   Declare CallBack( )
    
   Procedure OpenMessage( title.s, Text.s, flags = 0, parentID = 0)
     ProcedureReturn Message(title, Text, flags, parentID )
     ; ProcedureReturn MessageRequester(title, Text, flags, parentID );
   EndProcedure

   ;\\
   Open(1, 0, 0, 300, 200, "window_1",
                                       #PB_Window_SystemMenu |
                                       #PB_Window_SizeGadget |
                                       #PB_Window_MinimizeGadget |
                                       #PB_Window_MaximizeGadget )
   
   SetClass(Root( ), "window_1_root" ) : SetBackColor( Root( ), $FFB3FDFF )
   Window( 0, 0,200, 180, "window_1", #PB_Window_SystemMenu)
   Button(10,10,200,50,"button_close") : SetClass(widget( ), GetText(widget( ))+"_1" )
   Button(10,70,200,50,"button_all_close") : SetClass(widget( ), GetText(widget( ))+"_1" )
   Button(10,130,200,50,"button_post_close") : SetClass(widget( ), GetText(widget( ))+"_1" )
   
   Open(2, 0, 0, 300, 200, "window_2", #PB_Window_ScreenCentered |
                                       #PB_Window_SystemMenu |
                                       #PB_Window_SizeGadget |
                                       #PB_Window_MinimizeGadget |
                                       #PB_Window_MaximizeGadget )
   
   SetClass(Root( ), "window_2_root" ) : SetBackColor( Root( ), $FFB3FDFF )
   Window( 0, 0,200, 180, "window_2", #PB_Window_SystemMenu)
   Button(10,10,200,50,"button_close") : SetClass(widget( ), GetText(widget( ))+"_2" )
   Button(10,70,200,50,"button_all_close") : SetClass(widget( ), GetText(widget( ))+"_2" )
   Button(10,130,200,50,"button_post_close") : SetClass(widget( ), GetText(widget( ))+"_2" )
   ;Window( 100, 40,200, 180, "window_2", #PB_Window_SystemMenu)
   
   ;\\
   Bind( #PB_All, @CallBack( ) )
   WaitClose( )
   
   ;\\
   Procedure CallBack( )
      Protected widget = EventWidget( )
      Protected Window = GetWindow( widget )
      
      Select WidgetEvent( )
         Case #__event_leftclick
            Select GetText( widget )
               Case "button_close"
                  Close( Window )
                  
               Case "button_all_close"
                  Close( #PB_All )
               
               Case "button_post_close"
                  Post( widget, #__event_Close )
                 ; PostClose( Window ) 
                 
            EndSelect
             
         Case #__event_close
            Debug "  do close - [" + EventWidget( )\class +"]"
            
            ;\\ demo main window
            If EventWindow( ) = 2
               If is_root_(EventWidget( ))
                  ProcedureReturn #PB_All ; all close
               ElseIf is_window_(EventWidget( ))
                  ProcedureReturn #True ; current close 
               Else
                  ProcedureReturn #PB_All ; current close 
               EndIf
            ElseIf EventWindow( ) = 0
               ProcedureReturn #True ; current close 
               
            ElseIf EventWindow( ) = 1
               ; CloseWindow( 1 )
               ;
               ProcedureReturn #False
            EndIf
            
            
         Case #__event_free
            Debug "    do free - [" + EventWidget( )\class +"]" 
            
            ;\\ to send not free
            ProcedureReturn #False
            
      EndSelect
      
      ProcedureReturn #True
   EndProcedure
   
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 54
; FirstLine = 49
; Folding = --
; EnableXP
; DPIAware