IncludePath "../../"
XIncludeFile "widgets.pbi"

CompilerIf #PB_Compiler_IsMainFile
   EnableExplicit
   UseWidgets()
   
   Global *MainRoot._s_ROOT
   Global *PanelBox._s_PARENT
   Global *Box._s_PARENT ; Вложенный Container внутри Panel
   Global ItemCounter = 0
   
   ; =========================================================================
   ; ПРОВЕРКА ЦЕЛОСТНОСТИ ВСЕХ ЦЕПОЧЕК (Вперед, Назад, First / Last)
   ; =========================================================================
   Procedure CheckChains(tag.s)
      Protected *cur._s_WIDGET, *prev._s_WIDGET
      Protected s0.s, s1.s, s2.s
      
      If Not *MainRoot : ProcedureReturn : EndIf
      
      Debug "=================================================="
      If *Box
         Debug "ДЕЙСТВИЕ: " + tag + " (Детей в InnerContainer: " + Str(*Box\haschildren) + ")"
      Else
         Debug "ДЕЙСТВИЕ: " + tag + " (Panel и InnerContainer удалены)"
      EndIf
      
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
      
      ; 3. Цепочка [2] (Братья внутри вложенного *Box)
      If *Box
         *cur = *Box\first
         While *cur
            s2 + *cur\class + " -> "
            *cur = *cur\next[2]
         Wend
         Debug "[2] Дети в InnerBox: " + s2 + "NULL"
         
         If *Box\first
            Debug "    InnerBox\First = " + *Box\first\class + " | InnerBox\Last = " + *Box\last\class
         Else
            Debug "    InnerBox\First = NULL | InnerBox\Last = " + *Box\last\class + " (должен быть InnerBox)"
         EndIf
      EndIf
      Debug ""
   EndProcedure
   
   ; =========================================================================
   ; ПЕРЕСТАНОВКА НОВОГО ЭЛЕМЕНТА ПЕРЕД *target ВО ВСЕХ 3 ЦЕПОЧКАХ
   ; =========================================================================
   Procedure MoveBefore(*item._s_WIDGET, *target._s_WIDGET)
      Protected i
      If Not *item Or Not *target Or *item = *target : ProcedureReturn : EndIf
      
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
   ; ПОИСК ЭЛЕМЕНТА ВО ВЛОЖЕННОМ КОНТЕЙНЕРЕ *Box
   ; =========================================================================
   Procedure.i GetBoxItem(pos.i)
      If Not *Box : ProcedureReturn #Null : EndIf
      Protected *cur._s_WIDGET = *Box\first
      Protected count, midIdx, i
      
      If Not *cur : ProcedureReturn #Null : EndIf
      
      Select pos
         Case 0 ; Первый
            ProcedureReturn *Box\first
            
         Case 2 ; Последний
            If *Box\last <> *Box
               ProcedureReturn *Box\last
            EndIf
            
         Case 1 ; Средний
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
   
   ; Перерасчет координат кнопок внутри вложенного *Box
   Procedure LayoutBoxItems()
      If Not *Box : ProcedureReturn : EndIf
      Protected *cur._s_WIDGET = *Box\first
      Protected Y = 10
      While *cur
         Resize(*cur, #PB_Ignore, Y, #PB_Ignore, #PB_Ignore)
         Y + 32
         *cur = *cur\next[2]
      Wend
   EndProcedure
   
   ; =========================================================================
   ; ОБРАБОТЧИК НАЖАТИЙ НА КНОПКИ УПРАВЛЕНИЯ
   ; =========================================================================
   Procedure CallBack()
      Protected *target._s_WIDGET, *newBtn._s_WIDGET
      Protected itemName.s
      
      If WidgetEvent() = #__event_leftclick
         Select EventWidget()\class
            
            ; --- ДОБАВЛЕНИЕ ВО ВЛОЖЕННЫЙ КОНТЕЙНЕР ---
            Case "btn_add_first"
               If Not *Box : ProcedureReturn #True : EndIf
               ItemCounter + 1
               itemName = "Item_" + Str(ItemCounter)
               *target = GetBoxItem(0)
               OpenList(*Box)
               *newBtn = Button(10, 10, 200, 28, itemName + " (в начало)")
               SetClass(*newBtn, itemName)
               If *target : MoveBefore(*newBtn, *target) : EndIf
               CloseList()
               LayoutBoxItems()
               CheckChains("Добавлен в НАЧАЛО: " + itemName)
               
            Case "btn_add_mid"
               If Not *Box : ProcedureReturn #True : EndIf
               ItemCounter + 1
               itemName = "Item_" + Str(ItemCounter)
               *target = GetBoxItem(1)
               OpenList(*Box)
               *newBtn = Button(10, 10, 200, 28, itemName + " (в середину)")
               SetClass(*newBtn, itemName)
               If *target : MoveBefore(*newBtn, *target) : EndIf
               CloseList()
               LayoutBoxItems()
               CheckChains("Добавлен в СЕРЕДИНУ: " + itemName)
               
            Case "btn_add_last"
               If Not *Box : ProcedureReturn #True : EndIf
               ItemCounter + 1
               itemName = "Item_" + Str(ItemCounter)
               OpenList(*Box)
               *newBtn = Button(10, 10, 200, 28, itemName + " (в конец)")
               SetClass(*newBtn, itemName)
               CloseList()
               LayoutBoxItems()
               CheckChains("Добавлен в КОНЕЦ: " + itemName)
               
            ; --- УДАЛЕНИЕ ИЗ ВЛОЖЕННОГО КОНТЕЙНЕРА ---
            Case "btn_del_first"
               *target = GetBoxItem(0)
               If *target
                  itemName = *target\class
                  Free(*target)
                  LayoutBoxItems()
                  CheckChains("Удален из НАЧАЛА: " + itemName)
               Else
                  Debug "Вложенный контейнер пуст — удалять нечего!"
               EndIf
               
            Case "btn_del_mid"
               *target = GetBoxItem(1)
               If *target
                  itemName = *target\class
                  Free(*target)
                  LayoutBoxItems()
                  CheckChains("Удален из СЕРЕДИНЫ: " + itemName)
               Else
                  Debug "Вложенный контейнер пуст — удалять нечего!"
               EndIf
               
            Case "btn_del_last"
               *target = GetBoxItem(2)
               If *target
                  itemName = *target\class
                  Free(*target)
                  LayoutBoxItems()
                  CheckChains("Удален из КОНЦА: " + itemName)
               Else
                  Debug "Вложенный контейнер пуст — удалять нечего!"
               EndIf
               
            ; --- КАСКАДНОЕ УДАЛЕНИЕ ВСЕЙ PANEL С ВЛОЖЕННЫМ КОНТЕЙНЕРОМ ---
            Case "btn_del_panel"
               If *PanelBox
                  Free(*PanelBox)
                  *PanelBox = #Null
                  *Box = #Null
                  CheckChains("Каскадное удаление всей Panel + InnerBox + Items")
               EndIf
               
         EndSelect
      EndIf
      
      ProcedureReturn #True
   EndProcedure
   
   ; =========================================================================
   ; СОЗДАНИЕ ОКНА: PANEL -> INNER CONTAINER СЛЕВА, УПРАВЛЕНИЕ СПРАВА
   ; =========================================================================
   Define w = 330
   Define topY = 10
   
   If Open(0, 0, 0, w + 190, 480, "Тест: Container внутри Panel", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
      *MainRoot = widget()
      SetClass(*MainRoot, "Root")
      SetBackColor(*MainRoot, $FFF0F0F0)
      
      ; 1. Создаем Panel слева
      *PanelBox = Panel(20, 20, w - 45, 430)
      SetClass(*PanelBox, "PanelBox")
      AddItem(*PanelBox, 0, "Tab_0")
      AddItem(*PanelBox, 1, "Tab_1")
      
      If *PanelBox\tabbar And *PanelBox\tabbar\Height[0] > 0
         topY = *PanelBox\tabbar\Height[0] + 10
      EndIf
      
      ; 2. Внутрь Panel помещаем Container (*Box)
      OpenList(*PanelBox)
      *Box = Container(10, topY, w - 65, 430 - topY - 10)
      SetClass(*Box, "InnerBox")
      SetBackColor(*Box, $FFFFFFFF)
      
      ; 3. Внутрь вложенного Container добавляем 3 стартовые кнопки
      OpenList(*Box)
      For ItemCounter = 1 To 3
         Button(10, 10, 200, 28, "Item_" + Str(ItemCounter) + " (старт)")
         SetClass(widget(), "Item_" + Str(ItemCounter))
      Next
      ItemCounter = 3
      CloseList() ; Закрываем *Box
      CloseList() ; Закрываем *PanelBox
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
; Кнопка проверки полного каскадного удаления всей матрёшки
Button(w, 335, 165, 35, "Удалить ВСЮ Panel")
SetClass(widget(), "btn_del_panel")
CheckChains("СТАРТ (Root -> PanelBox -> InnerBox -> Item_1..3)")
Bind(#PB_All, @CallBack())
WaitClose()
EndIf
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 306
; FirstLine = 285
; Folding = ------
; EnableXP
; DPIAware