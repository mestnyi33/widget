CompilerIf #PB_Compiler_IsMainFile
  #ide_path = "../../"
  XIncludeFile #ide_path + "widgets.pbi"
  
  UseWidgets()
  EnableExplicit
  
  Global *mdi, win_counter.i = 3
  
  ; Кнопка динамического создания нового MDI-окна (проверка при прокрученном MDI)
  Procedure event_AddWindow()
    OpenList(*mdi)
      Protected *newWin = AddItem(*mdi, -1, "MDI Win #" + Str(win_counter))
      Resize(*newWin, 20, 20, 160, 110)
      Button(15, 35, 110, 28, "Inside #" + Str(win_counter))
      CloseList()
    CloseList()
    win_counter + 1
  EndProcedure
  
  If Open(#PB_Any, 0, 0, 560, 420, "MDI Scroll & Drag Stress Test", #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_ScreenCentered)
    
    ; Верхняя панель с кнопкой добавления окна
    Define *btnAdd = Button(10, 10, 220, 30, "+ Add MDI Window (at 20, 20)")
    Bind(*btnAdd, @event_AddWindow(), #__EVENT_LeftClick)
    
    ; Контейнер MDI (растянут на всё окно с отступом сверху под кнопку)
    *mdi = MDI(10, 50, 540, 360)
      SetAlignment(*mdi, #__FLAG_AutoSize, -10, -50, -10, -10)
      
      ; Окно №1 в обычной зоне (0..200)
      Define *w1 = AddItem(*mdi, -1, "Win 1 (Normal)") : Resize(*w1, 20, 20, 180, 120)
        Button(15, 40, 120, 28, "Button 1")
      CloseList()
      
      ; Окно №2 далеко за пределами видимой области (650, 480) — включает оба скроллбара MDI
      Define *w2 = AddItem(*mdi, -1, "Win 2 (Far Scroll)") : Resize(*w2, 650, 480, 180, 120)
        Button(15, 40, 120, 28, "Button 2")
      CloseList()
      
    CloseList()
  EndIf
  
  WaitClose()
CompilerEndIf

; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 45
; FirstLine = 24
; Folding = -
; EnableXP
; DPIAware