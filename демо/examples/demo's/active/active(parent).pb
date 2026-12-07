XIncludeFile "../../../../widgets.pbi" 

CompilerIf #PB_Compiler_IsMainFile 
   EnableExplicit
   UseWidgets( )
   ;    test_focus_set = 1
   test_focus_draw = 1
   
   ; ===========================================================================
   ; ОТЛАДОЧНЫЙ ВЫВОД МАСОК ПО КЛАВИШЕ F1 (для контроля битов в реальном времени)
   ; ===========================================================================
   Procedure DebugMasks( *w._s_WIDGET, name.s )
      If *w
         Debug name + ": TabStop=" + Str( Bool( *w\mask & #__MASK_TabStop ) ) +
               " | Focus(31)=" + Str( Bool( *w\mask & #__MASK_Focus ) ) +
               " | Active(9)=" + Str( Bool( *w\mask & #__MASK_Active ) )
      EndIf
   EndProcedure
   
   ; ==============================================================================
   ; ТЕСТОВЫЙ СТЕНД: ТРЁХУРОВНЕВАЯ НАВИГАЦИЯ (TabStop -> Focus -> Active)
   ; ==============================================================================
   
   ; Запускаем после инициализации вашей библиотеки (UseWidgets)
   If Open( 0, 0, 0, 750, 450, "Тест новой навигации (Tab / Arrows / Enter / Esc)", #PB_Window_SystemMenu | #PB_Window_ScreenCentered )
      
      ; 1. СПИСОК СЛЕВА (сложный контрол: Tab ставит рамку, Enter включает работу со строками)
      Define i, *List = Tree( 15, 15, 220, 420 )
      For i = 0 To 5
         AddItem( *list, -1, "Элемент списка " + Str( i ) )
      Next
      
      ; 2. КОНТЕЙНЕР СПРАВА СВЕРХУ С ДВУМЯ КНОПКАМИ
      Define *Panel = Panel( 250, 15, 485, 120 )
      AddItem( *panel, -1, "Вкладка 1" )
      Define *btn1 = Button( 20, 40, 130, 32, "Кнопка 1" )
      Define  *btn2 = Button( 170, 40, 130, 32, "Кнопка 2 (Применить)" )
      Define  *btn3 = Button( 320, 40, 130, 32, "Кнопка 3 (Отключена)" )
      Disable( *btn3, #True ) ; Проверяем пропуск заблокированного элемента
      CloseList( )
      
      ; 3. MDI-КОНТЕЙНЕР СПРАВА СНИЗУ С ДВУМЯ ДОЧЕРНИМИ ОКНАМИ
      Define *mdi = MDI( 250, 150, 485, 285 )
      Define *win1 = AddItem( *mdi, -1, "Форма 1" ) : Resize( *win1, 10, 10, 220, 220)
      Define  *w1_b1 = Button( 15, 35, 180, 30, "Форма 1 - Кнопка А" )
      Define *w1_b2 = Button( 15, 75, 180, 30, "Форма 1 - Кнопка Б" )
      CloseList( )
      
      Define  *win2 = AddItem( *mdi, -1, "Форма 2" ) : Resize( *win2, 245, 10, 220, 220)
      Define  *w2_b1 = Button( 15, 35, 180, 30, "Форма 2 - Кнопка В" )
      CloseList( )
      CloseList( )
      
      ; Ставим начальный фокус (рамку) на список
      SetActive( *list )
      
      Repeat
         Define Event = WaitWindowEvent( )
         
         ; Нажмите F1 в любой момент, чтобы увидеть точное состояние битов у всех ключевых узлов
         If Event = #PB_Event_Gadget And EventType( ) = #PB_EventType_KeyDown
            If GetGadgetAttribute( EventGadget( ), #PB_Canvas_Key ) = #PB_Shortcut_F1
               Debug "=== СРЕЗ МАСОК (F1) ==="
               DebugMasks( *list,  "*list " )
               DebugMasks( *panel, "*panel" )
               DebugMasks( *btn1,  "*btn1 " )
               DebugMasks( *btn2,  "*btn2 " )
               DebugMasks( *mdi,   "*mdi  " )
               DebugMasks( *win1,  "*win1 " )
               DebugMasks( *win2,  "*win2 " )
               DebugMasks( *w1_b1, "*w1_b1" )
            EndIf
         EndIf
         
      Until Event = #PB_Event_CloseWindow
   EndIf
CompilerEndIf

CompilerIf #PB_Compiler_IsMainFile = 99
   EnableExplicit
   UseWidgets( )
   
   ;    test_focus_set = 1
   test_focus_draw = 1
   
   Define Width=500, Height=400
   
   ;
   If Open(0, 100, 200, Width, Height, "demo focus widget", #PB_Window_SystemMenu | #PB_Window_MinimizeGadget | #PB_Window_MaximizeGadget)
      ;\\
      Window(7, 7, 127, 127, "1")
      ;Define R1Y1G1 = Container( 7, 7, 127, 127,  #PB_Container_Single  )
      Define R1Y1G1B1 = Container( 7, 7, 50, 50,  #PB_Container_Single  )
      Define R1Y1G1B1P1 = Container( 7, 7, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B1P1
      
      Define R1Y1G1B1P2 = Container( 28, 7, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B1P2
      
      Define R1Y1G1B1P3 = Container( 7, 28, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B1P3
      
      Define R1Y1G1B1P4 = Container( 28, 28, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B1P4
      CloseList( ) ; R1Y1G1B1
      
      Define R1Y1G1B2 = Container( 63, 7, 50, 50,  #PB_Container_Single  )
      Define R1Y1G1B2P1 = Container( 7, 7, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B2P1
      
      Define R1Y1G1B2P2 = Container( 28, 7, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B2P2
      
      Define R1Y1G1B2P3 = Container( 7, 28, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B2P3
      
      Define R1Y1G1B2P4 = Container( 28, 28, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B2P4
      CloseList( ) ; R1Y1G1B2
      
      Define R1Y1G1B3 = Container( 7, 63, 50, 50,  #PB_Container_Single  )
      Define R1Y1G1B3P1 = Container( 7, 7, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B3P1
      
      Define R1Y1G1B3P2 = Container( 28, 7, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B3P2
      
      Define R1Y1G1B3P3 = Container( 7, 28, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B3P3
      
      Define R1Y1G1B3P4 = Container( 28, 28, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B3P4
      CloseList( ) ; R1Y1G1B3
      
      Define R1Y1G1B4 = Container( 63, 63, 50, 50,  #PB_Container_Single  )
      Define R1Y1G1B4P1 = Container( 7, 7, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B4P1
      
      Define R1Y1G1B4P2 = Container( 28, 7, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B4P2
      
      Define R1Y1G1B4P3 = Container( 7, 28, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B4P3
      
      Define R1Y1G1B4P4 = Container( 28, 28, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B4P4
      CloseList( ) ; R1Y1G1B4
      CloseList( ) ; R1Y1G1
      
      ;\\
      Window(140, 7, 127, 127, "2")
      ;Define R1Y1G1 = Container( 140, 7, 127, 127,  #PB_Container_Single  )
      Define R1Y1G1B1 = Container( 7, 7, 50, 50,  #PB_Container_Single  )
      Define R1Y1G1B1P1 = Container( 7, 7, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B1P1
      
      Define R1Y1G1B1P2 = Container( 28, 7, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B1P2
      
      Define R1Y1G1B1P3 = Container( 7, 28, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B1P3
      
      Define R1Y1G1B1P4 = Container( 28, 28, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B1P4
      CloseList( ) ; R1Y1G1B1
      
      Define R1Y1G1B2 = Container( 63, 7, 50, 50,  #PB_Container_Single  )
      Define R1Y1G1B2P1 = Container( 7, 7, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B2P1
      
      Define R1Y1G1B2P2 = Container( 28, 7, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B2P2
      
      Define R1Y1G1B2P3 = Container( 7, 28, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B2P3
      
      Define R1Y1G1B2P4 = Container( 28, 28, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B2P4
      CloseList( ) ; R1Y1G1B2
      
      Define R1Y1G1B3 = Container( 7, 63, 50, 50,  #PB_Container_Single  )
      Define R1Y1G1B3P1 = Container( 7, 7, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B3P1
      
      Define R1Y1G1B3P2 = Container( 28, 7, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B3P2
      
      Define R1Y1G1B3P3 = Container( 7, 28, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B3P3
      
      Define R1Y1G1B3P4 = Container( 28, 28, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B3P4
      CloseList( ) ; R1Y1G1B3
      
      Define R1Y1G1B4 = Container( 63, 63, 50, 50,  #PB_Container_Single  )
      Define R1Y1G1B4P1 = Container( 7, 7, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B4P1
      
      Define R1Y1G1B4P2 = Container( 28, 7, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B4P2
      
      Define R1Y1G1B4P3 = Container( 7, 28, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B4P3
      
      Define R1Y1G1B4P4 = Container( 28, 28, 15, 15,  #PB_Container_Single  )
      CloseList( ) ; R1Y1G1B4P4
      CloseList( ) ; R1Y1G1B4
      CloseList( ) ; R1Y1G1
      WaitClose( )
   EndIf
   
   End  
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 82
; Folding = +-
; EnableXP
; DPIAware