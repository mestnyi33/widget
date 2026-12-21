XIncludeFile "../../widgets.pbi" ; укажите ваш путь к widgets.pbi

CompilerIf #PB_Compiler_IsMainFile
   UseWidgets( )
   EnableExplicit
   
   If Open( 0, 0, 0, 600, 420, "Test SetParent & OpenList Scenarios", #PB_Window_SystemMenu | #PB_Window_ScreenCentered )
      
      ; =====================================================================
      ; СЦЕНАРИЙ 1: Обычный контейнер (открыт без индекса -> корень #PB_Ignore)
      ; =====================================================================
      Define._s_WIDGET *box1 = Container( 10, 10, 270, 120 ) ; внутри сам делает OpenList(*box1)
      Define._s_WIDGET *b1 = Button( 10, 10, 110, 30, "Внутри Box1" )
      CloseList( )
      Debug "1. Обычный контейнер: b1\tabindex = " + Str( *b1\tabindex ) + " (ожидается " + Str( #PB_Ignore ) + ")"
      
      ; =====================================================================
      ; СЦЕНАРИЙ 2: Перенос (SetParent) в ЗАКРЫТЫЙ контейнер (имитация Drag&Drop)
      ; =====================================================================
      Define._s_WIDGET *box2 = Container( 300, 10, 270, 120 )
      *box2\fs[2] = DesktopScaledY(30)
      Resize(*box2, #PB_Ignore, #PB_Ignore, #PB_Ignore, #PB_Ignore)
      CloseList( ) ; Сразу закрыли Box2!
      
      OpenList( *box2, #PB_Ignore )
      Define._s_WIDGET *box2btn = Button( 180, 1, 80, 22, "Общая" )
      CloseList( )
      
      Define._s_WIDGET *freeBtn = Button( 10, 150, 140, 30, "Переносимая кнопка" )
      SetParent( *freeBtn, *box2 ) ; Вызов без OpenList (tabindex = #PB_Default)
      Debug "2. Перенос в закрытый Box2: *box2btn\tabindex = " + Str( *box2btn\tabindex ) + " (ожидается " + Str( 0 ) + ")"
      Debug "2.1. Перенос в закрытый Box2: freeBtn\tabindex = " + Str( *freeBtn\tabindex ) + " (ожидается " + Str( #PB_Ignore ) + ")"
      
      ; =====================================================================
      ; СЦЕНАРИЙ 3: Panel — общий элемент в корень + элементы по вкладкам
      ; =====================================================================
      Define._s_WIDGET *panel = Panel( 10, 190, 270, 200 )
      Define._s_WIDGET *btnTop = Button( 80, 1, 80, 22, "Общая" )
      AddItem( *panel, 0, "Вкладка 0" )
      AddItem( *panel, 1, "Вкладка 1" )
      
      ; 3.1. Открываем сам Panel без индекса (-1 -> #PB_Ignore) — кнопка поверх всех вкладок
      OpenList( *panel );, #PB_Ignore )
      Define._s_WIDGET *btnTop = Button( 180, 1, 80, 22, "Общая" )
      CloseList( )
      
      ; 3.2. Открываем вкладку 0
      OpenList( *panel, 0 )
      Define._s_WIDGET *btnTab0 = Button( 10, 40, 120, 30, "На вкладке 0" )
      CloseList( )
      
      ; 3.3. Открываем вкладку 1
      OpenList( *panel, 1 )
      Define._s_WIDGET *btnTab1 = Button( 10, 40, 120, 30, "На вкладке 1" )
      CloseList( )
      
      Debug "3.1. Panel корень: btnTop\tabindex = " + Str( *btnTop\tabindex ) + " (ожидается " + Str( #PB_Ignore ) + ")"
      Debug "3.2. Panel вкладка 0: btnTab0\tabindex = " + Str( *btnTab0\tabindex ) + " (ожидается 0)"
      Debug "3.3. Panel вкладка 1: btnTab1\tabindex = " + Str( *btnTab1\tabindex ) + " (ожидается 1)"
      
      ; =====================================================================
      ; СЦЕНАРИЙ 4: Перенос в ЗАКРЫТЫЙ Panel (должен попасть на активную вкладку)
      ; =====================================================================
      ; После сценария 3.3 в *panel\openeditem осталась активной вкладка 1, но сам Panel закрыт
      Define._s_WIDGET *dragBtn = Button( 100, 10, 150, 30, "Бросили в Panel" )
      SetParent( *dragBtn, *panel )
      Debug "4. Перенос в закрытый Panel: dragBtn\tabindex = " + Str( *dragBtn\tabindex ) + " (ожидается 1)"
      
      ; =====================================================================
      ; СЦЕНАРИЙ 5: Сплиттер (явный tabindex 1 и 2)
      ; =====================================================================
      Define._s_WIDGET *t1 = Button( 0, 0, 0, 0, "1" )
      Define._s_WIDGET *t2 = Button( 0, 0, 0, 0, "2" )
      Define._s_WIDGET *split = Splitter( 300, 190, 270, 200, *t1, *t2, #PB_Splitter_Vertical )
      Debug "5. Splitter: t1\tabindex = " + Str( *t1\tabindex ) + ", t2\tabindex = " + Str( *t2\tabindex ) + " (ожидается 1 и 2)"
      
      WaitClose( )
   EndIf
CompilerEndIf

; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 24
; FirstLine = 9
; Folding = -
; EnableXP
; DPIAware