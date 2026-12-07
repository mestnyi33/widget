XIncludeFile "../../../../widgets.pbi"

CompilerIf #PB_Compiler_IsMainFile
   UseWidgets( )
   
   test_focus_set = 1
   test_focus_draw = 1

   Global ide_toolbar, ide_popup_lenguage, *g1._s_WIDGET, *g2._s_WIDGET, *MDI._s_WIDGET
   
   Procedure ide_events( )
      Protected e = WidgetEvent( )
      Protected._s_WIDGET *e = EventWidget( )
      
      ;Debug ""+#PB_Compiler_Procedure +" "+ EventString( e) +" "+ *e\class
   EndProcedure
   
   If Open(0, 0, 0, 700, 320, "MDI", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
      Define i,*t1,*t2
      *t1=Tree( 15,15,80,120 )
      For i=0 To 100
         AddItem( *t1, -1, Str(i)+"item")
      Next
      *t2=Tree( 15,140,80,120 )
      For i=0 To 100
         AddItem( *t2, -1, Str(i)+"item")
      Next
      SetState( *t1, 3)
      ;SetItemState( *t1, 3, #PB_Tree_Selected )
      ;SetActive( *t1)
      
      *MDI = MDI(100, 10, 680, 275) ;, #PB_MDI_AutoSize) ; as they will be sized automatically
                                          ;a_init( *MDI )                       ;, 0 )
      
      ; FORM_1
      ; *g1 = Container( 10,10,290,210, #PB_Container_Flat) : SetText(*g1, "form_0" ) : SetParent( *g1, *MDI)
     *g1 = AddItem( *MDI, -1, "form_0" )
      Button( 15,35,100,20,"button_0" )
      Button( 30,65,100,30,"button_1" )
      Disable(Button( 45,100,100,40,"button_2" ),1)
      
      Button( 175,35,100,20,"button_3" )
      Button( 160,65,100,30,"button_4" )
      Button( 150,100,100,40,"button_5" )
      CloseList( )
      
      ; FORM2
      ;  *g2 = Container( 10,10,290,210, #PB_Container_Flat) : SetText(*g2, "form_1" ) : SetParent( *g2, *MDI)
    *g2 = AddItem( *MDI, -1, "form_1" )
      Button( 15,35,100,20,"button_0" )
      Button( 30,65,100,30,"button_1" )
      Disable(Button( 45,100,100,40,"button_2" ),1)
      
      Button( 175,35,100,20,"button_3" )
      Button( 160,65,100,30,"button_4" )
      Button( 150,100,100,40,"button_5" )
      ; Resize( *g2, X(*g1)+Width(*g1), #PB_Ignore, #PB_Ignore, #PB_Ignore) ; BUG
      Resize( *g2, X(*g1, #__c_container)+Width(*g1, #__c_frame), Y(*g1, #__c_container), #PB_Ignore, #PB_Ignore )
        ;;test_focus_set = 1
      Debug "-"
      SetActive( *MDI )
      ;a_set(*g2)
      Debug "--"
      
      Bind( Root(), @ide_events( ), #__event_focus )
      Bind( Root(), @ide_events( ), #__event_lostfocus )
      Bind( Root(), @ide_events( ), #__event_Up )
         
Debug "=== ПРОВЕРКА MDI И ДОЧЕРНИХ ФОРМ ==="
Debug "*MDI: mask=" + Bin(*MDI\mask) + " | Focus=" + Str(Bool(*MDI\mask & #__MASK_Focus)) + " | haschildren=" + Str(*MDI\haschildren) + " | container=" + Str(*MDI\container)
Debug "*g1: mask=" + Bin(*g1\mask) + " | Focus=" + Str(Bool(*g1\mask & #__MASK_Focus)) + " | is_window=" + Str(is_window_(*g1)) + " | container=" + Str(*g1\container)
Debug "*g2: mask=" + Bin(*g2\mask) + " | Focus=" + Str(Bool(*g2\mask & #__MASK_Focus)) + " | is_window=" + Str(is_window_(*g2)) + " | container=" + Str(*g2\container)

 Debug "=== ПРОВЕРКА ВНУТРЕННЕГО ГАДЖЕТА У MDI-ФОРМ ==="
Debug "*g1\gadget = " + Str(*g1\gadget) + " | *g1\active = " + Str(Bool(*g1\mask & #__MASK_Active))
Debug "*g2\gadget = " + Str(*g2\gadget) + " | *g2\active = " + Str(Bool(*g2\mask & #__MASK_Active))

Debug "=== СТРУКТУРА MDI И ФОРМ ==="
Debug "*MDI: haschildren=" + Str(*MDI\haschildren) + " | first=" + Str(*MDI\FirstWidget()) + " | parent=" + *MDI\parent\class
Debug "*g1: haschildren=" + Str(*g1\haschildren) + " | first=" + Str(*g1\FirstWidget()) + " | parent=" + *g1\parent\class

      Repeat : Until WaitWindowEvent( ) = #PB_Event_CloseWindow
   EndIf
   
CompilerEndIf

; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 47
; FirstLine = 31
; Folding = -
; EnableXP
; DPIAware