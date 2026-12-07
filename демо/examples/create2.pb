IncludePath "../../"
XIncludeFile "widgets.pbi"

CompilerIf #PB_Compiler_IsMainFile
   EnableExplicit
   UseWidgets()
   
   Global *MainRoot._s_ROOT
   Global *Box._s_PARENT
   Global ItemCounter = 0
   
   ; =========================================================================
   ; ПРОВЕРКА ЦЕЛОСТНОСТИ ВСЕХ ЦЕПОЧЕК (Вперед, Назад, First / Last)
   ; =========================================================================
   Procedure CheckChains(tag.s)
      Protected *cur._s_WIDGET, *prev._s_WIDGET
      Protected s0.s, s1.s, s2.s
      
      If Not *MainRoot Or Not *Box : ProcedureReturn : EndIf
      
      Debug "=================================================="
      Debug "ДЕЙСТВИЕ: " + tag + " (Детей в Panel: " + Str(*Box\haschildren) + ")"
      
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
      
      ; 3. Цепочка [2] (Братья внутри Panel *Box)
      *cur = *Box\first
      While *cur
         s2 + *cur\class + " -> "
         *cur = *cur\next[2]
      Wend
      Debug "[2] Дети в Box: " + s2 + "NULL"
      
      If *Box\first
         Debug "    Box\First = " + *Box\first\class + " | Box\Last = " + *Box\last\class
      Else
         Debug "    Box\First = NULL | Box\Last = " + *Box\last\class
      EndIf
      Debug ""
   EndProcedure
   
   ; =========================================================================
   ; ПЕРЕСТАНОВКА НОВОГО ЭЛЕМЕНТА ПЕРЕД *target ВО ВСЕХ 3 ЦЕПОЧКАХ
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
   ; ПОИСК ПОЛЬЗОВАТЕЛЬСКОГО ЭЛЕМЕНТА В PANEL (пропуская служебный tabbar)
   ; =========================================================================
   Procedure.i GetBoxItem(pos.i)
      Protected *cur._s_WIDGET = *Box\first
      Protected *firstUser._s_WIDGET, *lastUser._s_WIDGET
      Protected count, midIdx, i
      
      While *cur
         If *cur <> *Box\tabbar
            If Not *firstUser : *firstUser = *cur : EndIf
            *lastUser = *cur
            count + 1
         EndIf
         *cur = *cur\next[2]
      Wend
      
      If count = 0 : ProcedureReturn #Null : EndIf
      
      Select pos
         Case 0 ; Первый пользовательский
            ProcedureReturn *firstUser
            
         Case 2 ; Последний пользовательский
            ProcedureReturn *lastUser
            
         Case 1 ; Средний пользовательский
            midIdx = count / 2
            *cur = *firstUser
            For i = 1 To midIdx
               If *cur\next[2] And *cur\next[2] <> *Box\tabbar
                  *cur = *cur\next[2]
               EndIf
            Next
            ProcedureReturn *cur
      EndSelect
      
      ProcedureReturn #Null
   EndProcedure
   
   ; Перерасчет координат кнопок внутри *Box (с учетом высоты *Box\tabbar)
   Procedure LayoutBoxItems()
      Protected *cur._s_WIDGET = *Box\first
      Protected Y = 10
      
      ; Если у Panel координаты считаются от верха рамки, смещаем ниже полосы вкладок
      If *Box\tabbar And *Box\tabbar\Height[0] > 0
         Y = *Box\tabbar\Height[0] + 10
      EndIf
      
      While *cur
         If *cur <> *Box\tabbar
            Resize(*cur, #PB_Ignore, Y, #PB_Ignore, #PB_Ignore)
            Y + 32
         EndIf
         *cur = *cur\next[2]
      Wend
   EndProcedure
   
   ; =========================================================================
   ; ОБРАБОТЧИК НАЖАТИЙ НА 6 КНОПОК УПРАВЛЕНИЯ
   ; =========================================================================
   Procedure CallBack()
      Protected *target._s_WIDGET, *newBtn._s_WIDGET
      Protected itemName.s
      
      If WidgetEvent() = #__event_leftclick
         Select EventWidget()\class
            
            ; --- ДОБАВЛЕНИЕ ---
            Case "btn_add_first"
               ItemCounter + 1
               itemName = "Item_" + Str(ItemCounter)
               *target = GetBoxItem(0)
               OpenList(*Box)
               *newBtn = Button(10, 10, 220, 28, itemName + " (в начало)")
               SetClass(*newBtn, itemName)
               If *target : MoveBefore(*newBtn, *target) : EndIf
               CloseList()
               LayoutBoxItems()
               CheckChains("Добавлен в НАЧАЛО: " + itemName)
               
            Case "btn_add_mid"
               ItemCounter + 1
               itemName = "Item_" + Str(ItemCounter)
               *target = GetBoxItem(1)
               OpenList(*Box)
               *newBtn = Button(10, 10, 220, 28, itemName + " (в середину)")
               SetClass(*newBtn, itemName)
               If *target : MoveBefore(*newBtn, *target) : EndIf
               CloseList()
               LayoutBoxItems()
               CheckChains("Добавлен в СЕРЕДИНУ: " + itemName)
               
            Case "btn_add_last"
               ItemCounter + 1
               itemName = "Item_" + Str(ItemCounter)
               OpenList(*Box)
               *newBtn = Button(10, 10, 220, 28, itemName + " (в конец)")
               SetClass(*newBtn, itemName)
               CloseList()
               LayoutBoxItems()
               CheckChains("Добавлен в КОНЕЦ: " + itemName)
               
            ; --- УДАЛЕНИЕ ---
            Case "btn_del_first"
               *target = GetBoxItem(0)
               If *target
                  itemName = *target\class
                  Free(*target)
                  LayoutBoxItems()
                  CheckChains("Удален из НАЧАЛА: " + itemName)
               Else
                  Debug "Вкладка пуста — удалять нечего!"
               EndIf
               
            Case "btn_del_mid"
               *target = GetBoxItem(1)
               If *target
                  itemName = *target\class
                  Free(*target)
                  LayoutBoxItems()
                  CheckChains("Удален из СЕРЕДИНЫ: " + itemName)
               Else
                  Debug "Вкладка пуста — удалять нечего!"
               EndIf
               
            Case "btn_del_last"
               *target = GetBoxItem(2)
               If *target
                  itemName = *target\class
                  Free(*target)
                  LayoutBoxItems()
                  CheckChains("Удален из КОНЦА: " + itemName)
               Else
                  Debug "Вкладка пуста — удалять нечего!"
               EndIf
               
         EndSelect
      EndIf
      
      ProcedureReturn #True
   EndProcedure
   
   ; =========================================================================
   ; СОЗДАНИЕ ОКНА: PANEL СЛЕВА, 6 КНОПОК УПРАВЛЕНИЯ СПРАВА
   ; =========================================================================
   Define w = 330
   
   If Open(0, 0, 0, w + 190, 480, "Тест Panel: Вставка и Удаление", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
      *MainRoot = widget()
      SetClass(*MainRoot, "Root")
      SetBackColor(*MainRoot, $FFF0F0F0)
      
      ; Левая часть: Panel вместо Container с вашими координатами
      *Box = Panel(20, 20, w - 45, 430)
      SetClass(*Box, "Box")
      If *Box\tabbar : SetClass(*Box\tabbar, "Panel_TabBar") : EndIf
      
      AddItem(*Box, 0, "Tab_0")
      AddItem(*Box, 1, "Tab_1")
      
      ; Добавим сразу 3 стартовых элемента (начало, середина, конец)
      OpenList(*Box)
      For ItemCounter = 1 To 3
         Button(10, 10, 220, 28, "Item_" + Str(ItemCounter) + " (старт)")
         SetClass(widget(), "Item_" + Str(ItemCounter))
      Next
      ItemCounter = 3
      CloseList()
      LayoutBoxItems()
      
      ; Правая колонка: кнопки добавления (X = w)
      Button(w, 20, 165, 35, "Добавить в НАЧАЛО")
      SetClass(widget(), "btn_add_first")
      
      Button(w, 65, 165, 35, "Добавить в СЕРЕДИНУ")
      SetClass(widget(), "btn_add_mid")
      
      Button(w, 110, 165, 35, "Добавить в КОНЕЦ")
      SetClass(widget(), "btn_add_last")
      
      ; Правая колонка: кнопки удаления (X = w)
      Button(w, 175, 165, 35, "Удалить из НАЧАЛА")
      SetClass(widget(), "btn_del_first")
      
      Button(w, 220, 165, 35, "Удалить из СЕРЕДИНЫ")
      SetClass(widget(), "btn_del_mid")
      
      Button(w, 265, 165, 35, "Удалить из КОНЦА")
      SetClass(widget(), "btn_del_last")
      
CheckChains("СТАРТ (созданы Item_1, Item_2, Item_3)")
Bind(#PB_All, @CallBack())
WaitClose()
EndIf
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 294
; FirstLine = 273
; Folding = ------
; EnableXP
; DPIAware