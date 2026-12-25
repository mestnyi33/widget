XIncludeFile "../../widgets.pbi"

CompilerIf #PB_Compiler_IsMainFile
  UseWidgets()
  Global g, *g._s_widget, cb, *cb._s_widget, i, Sw = 400, Sh = 450

  If Open(0, 0, 0, 620, 420, "ComboBox in ScrollArea Test", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
    ; 1. Нативный ScrollAreaGadget + ComboBoxGadget (для эталона)
    g = ScrollAreaGadget(#PB_Any, 10, 10, 295, 400, Sw, Sh, 20, #PB_ScrollArea_Flat)
    SetGadgetColor(g, #PB_Gadget_BackColor, $00FFFF)
    
    cb = ComboBoxGadget(#PB_Any, 30, 40, 200, 28)
    For i = 1 To 10 : AddGadgetItem(cb, -1, "Native Item " + Str(i)) : Next
    SetGadgetState(cb, 0)
    
    Define cb_bottom = ComboBoxGadget(#PB_Any, 120, Sh - 45, 200, 28)
    For i = 1 To 10 : AddGadgetItem(cb_bottom, -1, "Bottom Item " + Str(i)) : Next
    SetGadgetState(cb_bottom, 0)
    CloseGadgetList()

    ; 2. Ваш виджет ScrollArea + ComboBox
    *g = ScrollArea(315, 10, 295, 400, Sw, Sh, 20, #PB_ScrollArea_Flat)
    SetColor(*g, #PB_Gadget_BackColor, $00FFFF)
    
    *cb = ComboBox(30, 40, 200, 28)
    For i = 1 To 10 : AddItem(*cb, -1, "Widget Item " + Str(i)) : Next
    SetState(*cb, 0)
    
    Define *cb_bottom = ComboBox(120, Sh - 45, 200, 28)
    For i = 1 To 10 : AddItem(*cb_bottom, -1, "Bottom Item " + Str(i)) : Next
    SetState(*cb_bottom, 0)
    CloseList()

    ; Прокрутим оба контейнера по X и Y, чтобы проверить смещение выпадающего списка
    SetGadgetAttribute(g, #PB_ScrollArea_X, 25)
    SetAttribute(*g, #PB_ScrollArea_X, 25)
    SetGadgetAttribute(g, #PB_ScrollArea_Y, 20)
    SetAttribute(*g, #PB_ScrollArea_Y, 20)

    WaitClose()
  EndIf
CompilerEndIf

; IDE Options = PureBasic 6.40 (Windows - x64)
; Folding = -
; EnableXP
; DPIAware