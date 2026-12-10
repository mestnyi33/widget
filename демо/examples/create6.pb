IncludePath "../../"
XIncludeFile "widgets.pbi"

; CompilerIf #PB_Compiler_IsMainFile
   ;EnableExplicit
   UseWidgets()
;    
;    Global *MainRoot._s_ROOT
;    Procedure CheckVisibilityAndBounds(*root._s_ROOT)
;    Protected *cur._s_WIDGET = *root\next[0]
;    Protected *scan._s_WIDGET
;    Protected inChain1.i, isHidden.i, idx.i = 0
;    
;    Debug "=================================================="
;    Debug "ПРОВЕРКА ЦЕПОЧКИ [1] И РАЗМЕРОВ:"
;    Debug "=================================================="
;    
;    While *cur And idx < 150
;       idx + 1
;       isHidden = Bool(*cur\mask & #__MASK_Hidden)
;       
;       ; Проверяем наличие элемента в цепочке видимости [1]
;       inChain1 = #False
;       *scan = *root\next[1]
;       While *scan
;          If *scan = *cur
;             inChain1 = #True
;             Break
;          EndIf
;          *scan = *scan\next[1]
;       Wend
;       
;       ; Выводим элементы, у которых есть расхождение или нулевой размер
;       If (Not isHidden And Not inChain1) Or (isHidden And inChain1) Or (Not isHidden And (*cur\width <= 0 Or *cur\height <= 0))
;          Debug RSet(Str(idx), 2, "0") + ". " + *cur\class + " | Hidden=" + Str(isHidden) + " | InChain1=" + Str(inChain1) + " | Size=" + Str(*cur\width) + "x" + Str(*cur\height)
;       EndIf
;       
;       *cur = *cur\next[0]
;    Wend
;    Debug "=================================================="
; EndProcedure
; 
;    Procedure DumpZOrder(tag.s)
;       Protected *cur._s_WIDGET = *MainRoot
;       Protected idx.i = 0, pName.s, hStr.s
;       
;       Debug "=================================================="
;       Debug tag
;       While *cur And idx < 50
;          idx + 1
;          If *cur\parent : pName = *cur\parent\class : Else : pName = "NONE" : EndIf
;          If *cur\mask & #__MASK_Hidden : hStr = " [HIDDEN]" : Else : hStr = "" : EndIf
;          Debug RSet(Str(idx), 2, "0") + ". " + Space(*cur\level * 2) + *cur\class + " (parent=" + pName + ", tab=" + Str(*cur\tabindex) + ")" + hStr
;          *cur = *cur\next[0]
;       Wend
;       Debug "=================================================="
;    EndProcedure
;    
;    *MainRoot = Open(0, 0, 0, 600, 400, "Воспроизведение бага Z-Order", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
;    If *MainRoot
;       SetClass(*MainRoot, "root")
;       
;       ; 1. Создаём панель с ДВУМЯ вкладками (tab = 0 и tab = 1)
;       Define *Panel = Panel(0, 0, 0, 0)
;       SetClass(*Panel, "ide_design_PANEL")
;       
;       AddItem(*Panel, -1, "Tab 0")
;       Define *BtnTab0 = Button(0, 0, 80, 25, "Вкладка 0")
;       SetClass(*BtnTab0, "BTN_TAB_0")
;       
;       AddItem(*Panel, -1, "Tab 1")
;       Define *CodeTab1 = Editor(0, 0, 0, 0)
;       SetClass(*CodeTab1, "ide_design_CODE")
;       
;       CloseList() ; закрываем панель
;       
;       ; 2. Создаём правую панель инспектора (она пока стоит после *Panel в root)
;       Define *RightBox = Container(0, 0, 0, 0)
;       SetClass(*RightBox, "ide_inspector_PANEL")
;       CloseList() ; закрываем панель
;       
;       ; 3. Упаковываем *Panel и *RightBox в сплиттер
;       ; Сплиттер вызывает SetParent(*Panel, *Split, 1) -> вырезает *Panel с фильтром tab=1,
;       ; из-за чего BTN_TAB_0 и ide_design_CODE отрываются и остаются висеть сразу после root!
;       Define *Split = Splitter(0, 0, 600, 400, *Panel, *RightBox)
;       SetClass(*Split, "ide_main_SPLITTER")
;       
;       DumpZOrder("РЕЗУЛЬТАТ (смотри позиции 02-04):")
;       CheckVisibilityAndBounds(Root())
;    WaitClose()
;    EndIf
; CompilerEndIf
   
   Procedure CheckChains(*Root._s_PARENT, Title.s)
  Debug "=================================================="
  Debug Title
  Debug "=================================================="
  
  If Not *Root
    Debug "ОШИБКА: *Root = #Null"
    ProcedureReturn
  EndIf
  
  ; 1. Проверка цепочки [0] (Абсолютный Z-Order)
  Debug "--- ЦЕПОЧКА [0] (Абсолютный Z-Order) ---"
  Protected *cur._s_WIDGET = *Root
  Protected count = 0
  Protected pName.s, status.s
  
  While *cur
    count + 1
    If count > 500
      Debug "КРИТИЧЕСКАЯ ОШИБКА: Зацикливание в цепочке [0]!"
      Break
    EndIf
    
    If *cur\parent : pName = *cur\parent\class : Else : pName = "NONE" : EndIf
    If (*cur\mask & #__MASK_Hidden) : status = " [HIDDEN]" : Else : status = "" : EndIf
    
    Debug RSet(Str(count), 2, "0") + ". " + *cur\class + " (parent=" + pName + ", tab=" + Str(*cur\tabindex) + ")" + status
    
    If *cur\next[0] And *cur\next[0]\prev[0] <> *cur
      Debug "   [!] БИТАЯ ОБРАТНАЯ ССЫЛКА prev[0] у " + *cur\next[0]\class
    EndIf
    
    *cur = *cur\next[0]
  Wend
  
  ; 2. Проверка цепочки [1] (Видимый Z-Order)
  Debug "--- ЦЕПОЧКА [1] (Видимый Z-Order) ---"
  *cur = *Root
  count = 0
  While *cur
    count + 1
    If count > 500
      Debug "КРИТИЧЕСКАЯ ОШИБКА: Зацикливание в цепочке [1]!"
      Break
    EndIf
    
    If (*cur\mask & #__MASK_Hidden)
      status = " [!] ОШИБКА: СКРЫТЫЙ ЭЛЕМЕНТ В ЦЕПОЧКЕ [1]!"
    Else
      status = ""
    EndIf
    
    Debug RSet(Str(count), 2, "0") + ". " + *cur\class + status
    
    If *cur\next[1] And *cur\next[1]\prev[1] <> *cur
      Debug "   [!] БИТАЯ ОБРАТНАЯ ССЫЛКА prev[1] у " + *cur\next[1]\class
    EndIf
    
    *cur = *cur\next[1]
  Wend
  Debug "=================================================="
EndProcedure

Procedure _Test_Splitter_ReParent()
  Define Flag = #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_ScreenCentered
  *Root = Open(0, 0, 0, 800, 500, "Тест ReParent в Splitter", Flag)
  If Not *Root : ProcedureReturn : EndIf
  SetClass(*Root, "Root")
  
  ; 1. Создаём Panel и кнопки внутри неё (привязываются к *Root)
  *Panel = Panel(0, 0, 0, 0, #__FLAG_autosize)
  SetClass(*Panel, "Panel_1")
  
  AddItem(*Panel, -1, "Вкладка 1")
  *Btn1 = Button(10, 10, 120, 30, "Кнопка 1")
  SetClass(*Btn1, "Btn_Tab_0")
  
  AddItem(*Panel, -1, "Вкладка 2")
  *Btn2 = Button(10, 10, 120, 30, "Кнопка 2 (скрыта)")
  SetClass(*Btn2, "Btn_Tab_1")
  CloseList()
  
  ; 2. Создаём правую панель сплиттера
  *RightView = Button(0, 0, 0, 0, "Правая панель")
  SetClass(*RightView, "Right_View")
  
  CheckChains(*Root, "ДО ReParent (созданы Panel_1 и Right_View в Root)")
  
  ; 3. Создаём Splitter -> он делает ReParent для *Panel и *RightView
  *Split = Splitter(0, 0, 0, 0, *Panel, *RightView, #__FLAG_autosize)
  SetClass(*Split, "Main_Splitter")
  
  CheckChains(*Root, "ПОСЛЕ ReParent в Splitter")
  
  ; 4. Проверка порядка в глобальном списке widgets()
  Debug "--- ПОРЯДОК В СПИСКЕ widgets() ---"
  ForEach widgets()
    Protected pName.s = "NONE"
    If widgets()\parent : pName = widgets()\parent\class : EndIf
    Debug Str(ListIndex(widgets())) + ": " + widgets()\class + " (parent=" + pName + ")"
  Next
  
  SetState(*Split, 350)
  ;Bind(#PB_All, @CallBack())
  WaitClose()
EndProcedure

Procedure Test_Splitter_ReParent()
   Define Flag = #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_ScreenCentered
  *Root._s_ROOT = Open(0, 0, 0, 800, 500, "Тест ReParent в Splitter", Flag|#__FLAG_AutoSize)
  If Not *Root : ProcedureReturn : EndIf
  SetClass(*Root, "Root")
  Button(0, 0, 0, 0, "ROOT") 
  
  
;   ; 1. Создаём Container и кнопки внутри неё (привязываются к *Root)
;  *Panel = Button(0, 0, 0, 0, "", #__FLAG_autosize) : SetClass(*Panel, "Container_1")
;   ; *Panel = Button(0, 0, 0, 0, "") : SetClass(*Panel, "Container_1")
;   
;   ; 2. Создаём правую панель сплиттера
;   *RightView = Button(0, 0, 0, 0, "Правая панель")
;   SetClass(*RightView, "Right_View")
; 
;   ; 3. Создаём Splitter -> он делает ReParent для *Panel и *RightView
;  ;  *Split = Splitter(0, 0, 0, 0, *Panel, *RightView)
;  *Split = Splitter(0, 0, 0, 0, *Panel, *RightView, #__FLAG_autosize)
;   SetClass(*Split, "Main_Splitter")
;  
  WaitClose()
EndProcedure

Test_Splitter_ReParent()

; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 205
; FirstLine = 154
; Folding = -4-
; EnableXP
; DPIAware