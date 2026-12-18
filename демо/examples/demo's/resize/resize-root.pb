
IncludePath "../../../../"
XIncludeFile "widgets.pbi"

CompilerIf #PB_Compiler_IsMainFile
   EnableExplicit
   UseWidgets( )
   
   Procedure resize_events( )
      Protected._s_WIDGET *g = EventWidget( )
      If WidgetEvent( ) = #__EVENT_Resize
         Debug "resize - " + *g\class +"( "+ *g\x +" "+ *g\y +" "+ *g\width +" "+ *g\height +" ) "; + *g\root\canvas\gadget
       EndIf
   EndProcedure
   
   If Open(0, 0, 0, 300, 301, "resize demo", #PB_Window_SystemMenu |
                                            #PB_Window_SizeGadget |
                                            #PB_Window_MinimizeGadget |
                                            #PB_Window_MaximizeGadget | 
                                            #PB_Window_ScreenCentered )
      SetBackColor( widget( ), $fff000f0)
      
      Button(0,0,50,50,"auto-resize-root-size" ) ;: widget( )\bindresize = 1
      
      SetAlignment( widget( ), #__FLAG_Auto|#__FLAG_Right )
      Bind( widget( ), @resize_events( ), #__EVENT_Resize )
      
      Bind( #PB_All, @resize_events( ));, #__EVENT_Resize )
      WaitClose( ) ; @resize_events( ))
   EndIf
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 27
; FirstLine = 10
; Folding = -
; EnableXP