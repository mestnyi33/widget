IncludePath "../../"
XIncludeFile "widgets.pbi"

CompilerIf #PB_Compiler_IsMainFile
   EnableExplicit
   UseWidgets()
   
   Global *MainRoot._s_ROOT
   Global *Box._s_PARENT ; MDI
   Global ItemCounter = 0
   
   ; =========================================================================
   ; ПРОВЕРКА ЦЕЛОСТНОСТИ ВСЕХ ЦЕПОЧЕК (Вперед, Назад, First / Last)
   ; =========================================================================
   Procedure CheckChains(tag.s)
      Protected *cur._s_WIDGET, *prev._s_WIDGET
      Protected s0.s, s1.s, s2.s
      
      If Not *MainRoot Or Not *Box : ProcedureReturn : EndIf
      
      Debug "=================================================="
      Debug "ДЕЙСТВИЕ: " + tag + " (Окон в MDI: " + Str(*Box\haschildren) + ")"
      
      ; 1. Цепочка [0] (Все виджеты в Z-Order) — вперед и назад
      *cur = *MainRoot
      While *cur
         s0 + *cur\class + " -> "
         *prev = *cur
         *cur = *cur\next[0]
      Wend
      Debug "[0] Z-Order вперед: " + s0 + "NULL"
      
      s0 = ""
      While *prev
         s0 + *prev\class + " <- "
         *prev = *prev\prev[0]
      Wend
      Debug "[0] Z-Order назад : " + s0 + "NULL"
      
      ; 2. Цепочка [1] (Видимые) — вперед и назад
      *cur = *MainRoot
      While *cur
         s1 + *cur\class + " -> "
         *prev = *cur
         *cur = *cur\next[1]
      Wend
      Debug "[1] Видимые вперед: " + s1 + "NULL"
      
      ; 3. Цепочка [2] (Дочерние окна внутри MDI *Box)
      *cur = *Box\first
      While *cur
         s2 + *cur\class + " -> "
         *cur = *cur\next[2]
      Wend
      Debug "[2] Окна в MDI: " + s2 + "NULL"
      
      If *Box\first
         Debug "    MDI\First = " + *Box\first\class + " | MDI\Last = " + *Box\last\class
      ElseIf *Box\last
         Debug "    MDI\First = NULL | MDI\Last = " + *Box\last\class + " (должен указывать на MDI)"
      EndIf
      Debug ""
   EndProcedure
   
   ; =========================================================================
   ; ПЕРЕСТАНОВКА НОВОГО ОКНА ПЕРЕД *target ВО ВСЕХ 3 ЦЕПОЧКАХ
   ; =========================================================================
   Procedure MoveBefore(*item._s_WIDGET, *target._s_WIDGET)
      Protected i
      If Not *item Or Not *target Or *item = *target : ProcedureReturn : EndIf
      
      ; Обновляем *parent\last до перевязки связей
      If *item\parent And *item\parent\last = *item
         *item\parent\last = *item\prev[2]
      EndIf
      
      ; 1. Вырезаем *item из хвоста всех трех цепочек [0..2]
      For i = 0 To 2
         If *item\prev[i] : *item\prev[i]\next[i] = *item\next[i] : EndIf
         If *item\next[i] : *item\next[i]\prev[i] = *item\prev[i] : EndIf
      Next
      
      ; 2. Вшиваем *item строго ПЕРЕД *target во всех трех цепочках [0..2]
      For i = 0 To 2
         *item\prev[i] = *target\prev[i]
         *item\next[i] = *target
         If *target\prev[i]
            *target\prev[i]\next[i] = *item
         EndIf
         *target\prev[i] = *item
      Next
      
      ; 3. Если *target был первым ребенком родителя, обновляем *parent\first
      If *item\parent And *item\parent\first = *target
         *item\parent\first = *item
      EndIf
   EndProcedure
   
   ; =========================================================================
   ; ПОИСК ОКНА В MDI ПО ПОЗИЦИИ (0=первое, 1=среднее, 2=последнее)
   ; =========================================================================
   Procedure.i GetMdiWin(pos.i)
      Protected *cur._s_WIDGET = *Box\first
      Protected count, midIdx, i
      
      If Not *cur : ProcedureReturn #Null : EndIf
      
      Select pos
         Case 0 ; Первое окно
            ProcedureReturn *Box\first
            
         Case 2 ; Последнее окно
            ProcedureReturn *Box\last
            
         Case 1 ; Среднее окно
            While *cur
               count + 1
               *cur = *cur\next[2]
            Wend
            midIdx = count / 2
            *cur = *Box\first
            For i = 1 To midIdx
               If *cur\next[2] : *cur = *cur\next[2] : EndIf
            Next
            ProcedureReturn *cur
      EndSelect
      
      ProcedureReturn #Null
   EndProcedure
   
   ; Каскадная раскладка окон внутри *Box для наглядности
   Procedure LayoutMdiWins()
      Protected *cur._s_WIDGET = *Box\first
      Protected pos = 10
      While *cur
         Resize(*cur, pos, pos, #PB_Ignore, #PB_Ignore)
         pos + 28
         *cur = *cur\next[2]
      Wend
   EndProcedure
   
   Procedure AddMdiWin( *Box,  itemName.s, info.s )
      Protected *newWin._s_WIDGET
      *newWin = AddItem( *Box, -1, itemName + info )
      Button(10, 10, 85, 32, itemName+"_BTN")
      SetClass(*newWin, itemName)
      Resize(*newWin, #PB_Ignore, #PB_Ignore, 160, 110)
      ProcedureReturn *newWin
   EndProcedure
   
   Procedure.s AddMdiWins( *Box )
      Protected *newWin._s_WIDGET
      Protected itemName.s, k
      For k = 1 To 9
         ItemCounter + 1
         itemName = "form_" + Str(ItemCounter)
         AddMdiWin(*Box, itemName, " (пачка)")
      Next
      ProcedureReturn itemName
   EndProcedure
   
   Procedure.i VerifyAllChains(tag.s)
   Protected *cur._s_WIDGET, *tail._s_WIDGET
   Protected i.i, cFwd.i, cBwd.i
   Protected sFwd.s, sBwd.s
   Protected ok.i = #True
   
   If Not *MainRoot Or Not *Box : ProcedureReturn #False : EndIf
   
   Debug "=================================================="
   Debug "ПРОВЕРКА: " + tag + " (haschildren = " + Str(*Box\haschildren) + ")"
   
   ; --- ПРОВЕРКА ЦЕПОЧЕК [0] (Z-Order) И [1] (Видимые) ---
   For i = 0 To 1
      *cur = *MainRoot
      *tail = #Null
      cFwd = 0
      sFwd = ""
      
      While *cur And cFwd < 500
         sFwd + *cur\class + " -> "
         cFwd + 1
         *tail = *cur
         *cur = *cur\next[i]
      Wend
      
      If cFwd >= 500
         Debug "!!! КРИТИЧЕСКАЯ ОШИБКА: Зацикливание вперед в цепочке [" + Str(i) + "]!"
         ok = #False
      EndIf
      
      ; Идем строго назад от найденного хвоста *tail по prev[i]
      *cur = *tail
      cBwd = 0
      sBwd = ""
      While *cur And cBwd < 500
         sBwd + *cur\class + " <- "
         cBwd + 1
         *cur = *cur\prev[i]
      Wend
      
      If cBwd >= 500
         Debug "!!! КРИТИЧЕСКАЯ ОШИБКА: Зацикливание назад в цепочке [" + Str(i) + "]!"
         ok = #False
      EndIf
      
      Debug "[" + Str(i) + "] Вперед (" + Str(cFwd) + "): " + sFwd + "NULL"
      Debug "[" + Str(i) + "] Назад  (" + Str(cBwd) + "): " + sBwd + "NULL"
      
      If cFwd <> cBwd
         Debug "!!! РАЗРЫВ ЦЕПОЧКИ [" + Str(i) + "]: вперед = " + Str(cFwd) + ", назад = " + Str(cBwd)
         ok = #False
      EndIf
   Next
   
   ; --- ПРОВЕРКА ЦЕПОЧКИ [2] (Братья внутри *Box) ---
   *cur = *Box\first
   *tail = #Null
   cFwd = 0
   sFwd = ""
   While *cur And cFwd < 500
      sFwd + *cur\class + " -> "
      cFwd + 1
      *tail = *cur
      *cur = *cur\next[2]
   Wend
   
   *cur = *Box\last
   cBwd = 0
   sBwd = ""
   While *cur And cBwd < 500
      sBwd + *cur\class + " <- "
      cBwd + 1
      *cur = *cur\prev[2]
   Wend
   
   Debug "[2] Братья вперед (" + Str(cFwd) + "): " + sFwd + "NULL"
   Debug "[2] Братья назад  (" + Str(cBwd) + "): " + sBwd + "NULL"
   
   If cFwd <> cBwd Or cFwd <> *Box\haschildren
      Debug "!!! ОШИБКА В: вперед=" + Str(cFwd) + ", назад=" + Str(cBwd) + ", haschildren=" + Str(*Box\haschildren)
      ok = #False
   EndIf
   
   If *Box\first And *tail <> *Box\last
      Debug "!!! ОШИБКА *Box\last: реальный хвост=" + *tail\class + ", а *Box\last=" + Str(*Box\last)
      ok = #False
   EndIf
   
   ProcedureReturn ok
EndProcedure

Procedure UnlinkWidget(*e._s_WIDGET)
   Protected i
   
   ; 1. Сшиваем соседей по цепочкам Z-Order [0] и видимости [1]
   For i = 0 To 1
      If *e\prev[i] : *e\prev[i]\next[i] = *e\next[i] : EndIf
      If *e\next[i] : *e\next[i]\prev[i] = *e\prev[i] : EndIf
   Next
   
   ; 2. Сшиваем локальных братьев через ваши макросы (цепочка)
   If *e\BeforeWidget() : *e\BeforeWidget()\AfterWidget() = *e\AfterWidget() : EndIf
   If *e\AfterWidget()  : *e\AfterWidget()\BeforeWidget() = *e\BeforeWidget() : EndIf
   
   ; 3. Перевязка FirstWidget / LastWidget у непосредственного родителя
   If *e\parent
      If *e\parent\FirstWidget() = *e
         *e\parent\FirstWidget() = *e\AfterWidget()
      EndIf
      
      If *e\parent\LastWidget() = *e
        ; If *e\BeforeWidget() ; TEST LAST
            *e\parent\LastWidget() = *e\BeforeWidget()
;          Else
;             *e\parent\LastWidget() = *e\parent ; Если детей больше нет, возвращаем ссылку на родителя
       ;  EndIf
      EndIf
   EndIf
   
   ; 4. Зануляем связи самого удаляемого элемента
   For i = 0 To 2
      *e\prev[i] = #Null
      *e\next[i] = #Null
   Next
EndProcedure
  
  Procedure FreeWidget(*this._s_WIDGET)
   Protected *parent._s_PARENT
   Protected *root._s_ROOT
   Protected *win._s_PARENT
   Protected i.i
   
   If Not *this : ProcedureReturn : EndIf
   
   ; 1. Рекурсивно удаляем всех дочерних виджетов (снизу вверх)
   While *this\first
      FreeWidget(*this\first)
   Wend
   
   *parent = *this\parent
   *root   = *this\root
   *win    = *this\window
   
   ; 2. Сбрасываем все ссылки на удаляемый виджет у Root
   If *root
      For i = 0 To 2
         If *root\gadget[i] = *this : *root\gadget[i] = #Null : EndIf
      Next
      If *root\Canvas\snap\active = *this : *root\Canvas\snap\active = #Null : EndIf
      If *root\opened = *this            : *root\opened = #Null            : EndIf
      If *root\tabbar = *this            : *root\tabbar = #Null            : EndIf
      If *root\menubar = *this           : *root\menubar = #Null           : EndIf
      If *root\combobar = *this          : *root\combobar = #Null          : EndIf
      If *root\groupbar = *this          : *root\groupbar = #Null          : EndIf
      If *root\stringbar = *this         : *root\stringbar = #Null         : EndIf
      
      ; Сбрасываем глобальные состояния наведения/клика (если используются)
      If Entered() = *this : Entered() = #Null : EndIf
      If Leaved()  = *this : Leaved()  = #Null : EndIf
      If a_entered() = *this : a_entered() = #Null : EndIf
      If a_focused() = *this : a_focused() = #Null : EndIf
      If Pressed()   = *this : Pressed()   = #Null : EndIf
      If Sticked()   = *this : Sticked()   = #Null : EndIf
      If GetActive() = *this : GetActive() = #Null : EndIf
   EndIf
   
   ; 3. Сбрасываем ссылки у родительского окна и прямого контейнера
   If *win
      For i = 0 To 2
         If *win\gadget[i] = *this : *win\gadget[i] = #Null : EndIf
      Next
      If *win\opened = *this : *win\opened = #Null : EndIf
   EndIf
   
   If *parent
      For i = 0 To 2
         If *parent\gadget[i] = *this : *parent\gadget[i] = #Null : EndIf
      Next
      If *parent\opened = *this : *parent\opened = #Null : EndIf
      
      ; 4. Обновляем first / last / haschildren у родителя ДО обнуления цепочек [0..2]
      If *parent\first = *this : *parent\first = *this\next[2] : EndIf
      If *parent\last  = *this : *parent\last  = *this\prev[2] : EndIf
   EndIf
   
   ; Обновляем общий счётчик в Root (если родитель не сам Root)
   If Not is_integral_(*this)
      If *parent And Not is_root_(*parent) And *parent\haschildren > 0
         *parent\haschildren - 1
      EndIf
      If *root And *root\haschildren > 0
         *root\haschildren - 1
      EndIf
   EndIf

   ; 5. Вырезаем виджет из всех трёх двусвязных цепочек [0..2]
   For i = 0 To 2
      If *this\prev[i]
         *this\prev[i]\next[i] = *this\next[i]
      EndIf
      If *this\next[i]
         *this\next[i]\prev[i] = *this\prev[i]
      EndIf
      *this\prev[i] = #Null
      *this\next[i] = #Null
   Next
   
   ; 6. Очищаем вложенные структуры и отвязываем события (из вашего оригинального _Delete)
   If *this\bar
      For i = 0 To 2
         If EnteredButton() = *this\bar\BTN[i] : EnteredButton() = #Null : EndIf
         If *this\bar\BTN[i] : FreeStructure(*this\bar\BTN[i]) : EndIf
      Next
      FreeStructure(*this\bar) : *this\bar = #Null
   EndIf
   
   If *this\row
      If *this\row\tt : FreeStructure(*this\row\tt) : EndIf
      FreeStructure(*this\row) : *this\row = #Null
   EndIf
   
   If *this\combobutton   : FreeStructure(*this\combobutton)   : EndIf
   If *this\togglebox     : FreeStructure(*this\togglebox)     : EndIf
   If *this\bounds\attach : FreeStructure(*this\bounds\attach) : EndIf
   
   CountType(*this, -1)
   Unbind(*this, #PB_All)
   
   ; 7. Включаем перерисовку холста
   If *root
      *root\Repaint = 1
      *root\Canvas\Repaint = 1
      PostRepaint(*root)
   EndIf
   
   ; 8. Удаляем сам узел из списка __GUI\__widgets() — PureBasic сам очистит строки и память структуры!
   If *this\address
      ChangeCurrentElement(widgets(), *this\address)
      DeleteElement(widgets())
   EndIf
   
   FreeStructure(*this)
EndProcedure

   ; =========================================================================
   ; ОБРАБОТЧИК НАЖАТИЙ НА 8 КНОПОК УПРАВЛЕНИЯ
   ; =========================================================================
   Procedure CallBack()
      Protected *g._s_WIDGET = EventWidget()
      Protected *target._s_WIDGET, *newWin._s_WIDGET
      Protected itemName.s, k
      Protected event = WidgetEvent() 
      
      Select event 
         Case #__event_leftclick
            Select *g\class
                  
                  ; --- ДОБАВЛЕНИЕ ОКНА В MDI ---
               Case "btn_add_first"
                  ItemCounter + 1
                  itemName = "form_" + Str(ItemCounter)
                  *target = GetMdiWin(0)
                  *newWin = AddMdiWin(*Box, itemName, " (начало)")
                  If *target : MoveBefore(*newWin, *target) : EndIf
                  LayoutMdiWins()
                  CheckChains("Добавлено окно в НАЧАЛО: " + itemName)
                  
               Case "btn_add_mid"
                  ItemCounter + 1
                  itemName = "form_" + Str(ItemCounter)
                  *target = GetMdiWin(1)
                  *newWin = AddMdiWin(*Box, itemName, " (середина)")
                  If *target : MoveBefore(*newWin, *target) : EndIf
                  LayoutMdiWins()
                  CheckChains("Добавлено окно в СЕРЕДИНУ: " + itemName)
                  
               Case "btn_add_last"
                  ItemCounter + 1
                  itemName = "form_" + Str(ItemCounter)
                  *newWin = AddMdiWin(*Box, itemName, " (конец)")
                  LayoutMdiWins()
                  CheckChains("Добавлено окно в КОНЕЦ: " + itemName)
                  
                  ; --- НОВАЯ КНОПКА: ДОБАВИТЬ ПАЧКУ (3 ОКНА) ---
               Case "btn_AddMdiWins"
                  ; Debug "ДО добавления: MDI\first = " + Str(*Box\first) + " | MDI\last = " + Str(*Box\last) + " (сам MDI = " + Str(*Box) + ")"
                  
                  itemName = AddMdiWins( *Box )
                  LayoutMdiWins()
                  CheckChains("Добавлена ПАЧКА из 3 окон (до " + itemName + ")")
                  
                  ; --- УДАЛЕНИЕ ОКНА ИЗ MDI ---
               Case "btn_del_first"
                  *target = GetMdiWin(0)
                  If *target
                     itemName = *target\class
                     Free(@*target)
                     LayoutMdiWins()
                     CheckChains("Удалено окно из НАЧАЛА: " + itemName)
                  Else
                     Debug "MDI пуст — удалять нечего!"
                  EndIf
                  
               Case "btn_del_mid"
                  *target = GetMdiWin(1)
                  If *target
                     itemName = *target\class
                     Free(@*target)
                     LayoutMdiWins()
                     CheckChains("Удалено окно из СЕРЕДИНЫ: " + itemName)
                  Else
                     Debug "MDI пуст — удалять нечего!"
                  EndIf
                  
               Case "btn_del_last"
                  *target = GetMdiWin(2)
                  If *target
                     itemName = *target\class
                     Free(@*target)
                     LayoutMdiWins()
                     CheckChains("Удалено окно из КОНЦА: " + itemName)
                  Else
                     Debug "MDI пуст — удалять нечего!"
                  EndIf
                  
                  ; --- НОВАЯ КНОПКА: УДАЛИТЬ ВСЕХ ДЕТЕЙ MDI РАЗОМ ---
               Case "btn_del_all"
                  If *Box\haschildren > 0 Or *Box\first
                     ; Удаляем все дочерние окна внутри *Box (оставляя сам *Box)
                     Free(*Box)
                     CheckChains("Удалены ВСЕ дети MDI разом")
                     Debug "stop FREE "
                  Else
                     Debug "MDI уже пуст!"
                  EndIf
                  
            EndSelect
            
         Case #__event_FREE
            Debug "event_FREE "+ *g\class
            
      EndSelect
      
      ProcedureReturn #True
   EndProcedure
   
   ; =========================================================================
   ; СОЗДАНИЕ ОКНА: MDI СЛЕВА, 8 КНОПОК УПРАВЛЕНИЯ СПРАВА
   ; =========================================================================
   Define test = 200
   Define w = 330+test
   *MainRoot = Open(0, 0, 0, w + 190, 480+test, "Тест MDI: Вставка и Удаление окон", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
   If *MainRoot
      SetClass(*MainRoot, "Root")
      SetBackColor(*MainRoot, $FFF0F0F0)
      
      ; Левая часть: MDI
      *Box = MDI(20, 20, w - 45, 430)
      SetClass(*Box, "MDI_Box")
      SetBackColor(*Box, $FFD8E4F0)
      
      ; Правая колонка: кнопки добавления (X = w)
      Button(w, 15, 165, 32, "Добавить в НАЧАЛО")
      SetClass(widget(), "btn_add_first")
      Button(w, 52, 165, 32, "Добавить в СЕРЕДИНУ")
      SetClass(widget(), "btn_add_mid")
      Button(w, 89, 165, 32, "Добавить в КОНЕЦ")
      SetClass(widget(), "btn_add_last")
      Button(w, 126, 165, 32, "Добавить ПАЧКУ (3)")
      SetClass(widget(), "btn_AddMdiWins")
      
      ; Правая колонка: кнопки удаления (X = w)
      Button(w, 180, 165, 32, "Удалить из НАЧАЛА")
      SetClass(widget(), "btn_del_first")
      Button(w, 217, 165, 32, "Удалить из СЕРЕДИНЫ")
      SetClass(widget(), "btn_del_mid")
      Button(w, 254, 165, 32, "Удалить из КОНЦА")
      SetClass(widget(), "btn_del_last")
      Button(w, 291, 165, 32, "Удалить ВСЕХ детей")
      SetClass(widget(), "btn_del_all")
      
      ; Добавим сразу 3 стартовых окна в MDI
      AddMdiWins( *Box )
      LayoutMdiWins()
      CheckChains("СТАРТ (созданы form_1, form_2, form_3 в MDI)")
      
      Bind(#PB_All, @CallBack())
      WaitClose()
   EndIf
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 144
; FirstLine = 141
; Folding = ---+0----------
; EnableXP
; DPIAware