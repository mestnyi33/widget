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
   
   ;-
   ; =========================================================================
   ; ОБРАБОТЧИК НАЖАТИЙ НА 8 КНОПОК УПРАВЛЕНИЯ
   ; =========================================================================
   Procedure all_events()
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
   *MainRoot = Open(0, 0, 0, w + 180, 270+test, "Тест MDI: Вставка и Удаление окон", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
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
      
      Bind(#PB_All, @all_events())
      WaitClose()
   EndIf
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 269
; FirstLine = 161
; Folding = ---+-
; EnableXP
; DPIAware