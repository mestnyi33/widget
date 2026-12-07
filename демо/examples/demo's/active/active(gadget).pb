XIncludeFile "../../../../widgets.pbi" 

CompilerIf #PB_Compiler_IsMainFile
   EnableExplicit
   UseWidgets( )
   
;    test_focus_set = 1
   test_focus_draw = 1
   ;test_draw_repaint = 1
   
   Define Width=500, Height=400
   
   Procedure Active()
      Protected._s_WIDGET *e = EventWidget( )
;       If *e\type < 0
;          Debug ""+GetClass( *e ) +" --- "+#PB_Compiler_Procedure +" --- "
;       Else
;          Debug "   "+GetClass( *e ) +" --- focus --- "
;       EndIf
   EndProcedure
   
   Procedure Deactive()
      Protected._s_WIDGET *e = EventWidget( )
;       If *e\type < 0
;          Debug ""+GetClass( *e ) + " --- "+#PB_Compiler_Procedure +" --- "
;       Else
;          Debug "   "+GetClass( *e ) +" --- lostfocus --- "
;       EndIf
   EndProcedure
   
   Procedure TestWindow( win, X,Y,Width,Height, Text.s, Flag.q = 0, *parent = 0)
      Protected._s_WIDGET *g
      ;*g = Window( X,Y,Width,Height, "window_"+Text, Flag, *parent )
      *g = Container( X,Y,Width,Height, #PB_Container_Flat) :  SetText(*g, "window_"+Text )
      
      SetClass(*g, Text)
      ProcedureReturn *g
   EndProcedure
   
   Procedure TestGadget(gad, X,Y,Width,Height)
      Protected Text.s = Str(gad)
     String(X,Y,Width,Height, "string_"+Text)
       ;Button(X,Y,Width,Height, "string_"+Text)
      
      SetClass(widget(), Text)
   EndProcedure
   
   
   ;
   If Open(0, 100, 200, Width, Height, "demo focus widget", #PB_Window_SystemMenu | #PB_Window_MinimizeGadget | #PB_Window_MaximizeGadget)
      
      ;     a_init(root())
      Define._s_WIDGET *parent = TestWindow(10, 10, 10, 430, 350, "00", #PB_Window_SystemMenu | #PB_Window_MinimizeGadget | #PB_Window_MaximizeGadget )
      
      SetParent(TestWindow(10, 10, 10, 190, 150, "10", #PB_Window_SystemMenu | #PB_Window_MinimizeGadget | #PB_Window_MaximizeGadget ), *parent )
      TestGadget(1, 10,10,170,60) 
      TestGadget(2, 10,80,170,60) 
      
      SetParent(TestWindow(20, 110, 30, 190, 150, "20", #PB_Window_SystemMenu | #PB_Window_MinimizeGadget | #PB_Window_MaximizeGadget ), *parent ) 
      TestGadget(3, 10,10,170,40) 
      TestGadget(4, 10,55,170,40)
      TestGadget(5, 10,100,170,40)
      
      SetParent(TestWindow(30, 220, 50, 190, 150, "30", #PB_Window_SystemMenu | #PB_Window_MinimizeGadget | #PB_Window_MaximizeGadget), *parent ) 
      TestGadget(6, 10,10,170,60) 
      TestGadget(7, 10,80,170,60) 
      
      SetActive( widget( ) )
      
      Bind(#PB_All, @active( ), #__event_Focus)
      Bind(#PB_All, @deactive( ), #__event_LostFocus)
      
      Debug "Root() = " + Str(Root()) + " | is_root = " + Str(is_root_(Root())) + " | class = " + GetClass(Root())
Debug "Window 00 = " + Str(*parent) + " | is_root = " + Str(is_root_(*parent)) + " | parent = " + Str(*parent\parent) + " | root = " + Str(*parent\root)
Debug "Gadget 7 = " + Str(widget()) + " | window = " + Str(widget()\window) + " | root = " + Str(widget()\root)

;       Define._s_WIDGET *e
;       If StartNext(*e, Root())
;          Debug ""+*e\class +" "+ *e\mask
;          StopNext(*e, Root())
;       EndIf
      WaitClose( )
   EndIf
   
   End  
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 33
; FirstLine = 29
; Folding = --
; EnableXP