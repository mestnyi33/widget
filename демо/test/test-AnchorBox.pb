CompilerIf #PB_Compiler_IsMainFile
  #ide_path = "../../"
  XIncludeFile #ide_path + "widgets.pbi"
  XIncludeFile #ide_path + "include/helper/anchorbox.pbi"
  
  Global *c, w.i, TimerActive.b = #False
  
  Procedure event_target( )
    AnchorBox::SetTarget( widgets::EventWidget( ) )
  EndProcedure
  
  Procedure event_TEST( )
    Protected *g.Structures::_s_WIDGET = widgets::EventWidget( ) 
    Protected win = widgets::GetCanvasWindow(widgets::GetRoot(*g))
    
    If widgets::GetState(*g)
      TimerActive = #True
      AddWindowTimer( win, 1, 80 )
    Else
      TimerActive = #False
      RemoveWindowTimer( win, 1 )
      w = 0
      If widgets::Resize(*c, #PB_Ignore, #PB_Ignore, 220, 220)
        widgets::ReDraw( )
      EndIf
    EndIf
  EndProcedure
  
  Procedure event_timer( )
    If TimerActive And EventTimer() = 1 And *c
      w + 5
      If w > 140 : w = 0 : EndIf
      If widgets::Resize(*c, #PB_Ignore, #PB_Ignore, 220 + w, 220 + w)
        widgets::ReDraw( )
      EndIf
    EndIf
  EndProcedure
  
  If widgets::Open( #PB_Any, 0, 0, 620, 400, "AnchorBox & GetAlignment Test", #PB_Window_SystemMenu | #PB_Window_ScreenCentered )
    widgets::Container(10, 10, 380, 380)
      widgets::a_init(widgets::widget())
      
      *c = widgets::Container(10, 10, 220, 220)
        widgets::SetBackColor(*c, $E0E0E0)
        
        ; 1. DOCK FULL (сверху на всю ширину)
        Define *w1 = widgets::Button(0, 0, 80, 28, "1: DOCK TOP")
        widgets::SetAlignment(*w1, constants::#__FLAG_Full | constants::#__FLAG_Top)
        widgets::Bind(*w1, @event_target(), constants::#__EVENT_Down)
        
        ; 2. DOCK AUTOSIZE (прижат вправо без растяжения)
        Define *w2 = widgets::Button(0, 0, 75, 28, "2: AUTO R")
        widgets::SetAlignment(*w2, constants::#__FLAG_AutoSize | constants::#__FLAG_Right)
        widgets::Bind(*w2, @event_target(), constants::#__EVENT_Down)
        
        ; 3. ANCHOR (жёсткий якорь в левый нижний угол)
        Define *w3 = widgets::Button(10, 180, 85, 28, "3: ANCHOR LB")
        widgets::SetAlignment(*w3, constants::#__FLAG_Left | constants::#__FLAG_Bottom)
        widgets::Bind(*w3, @event_target(), constants::#__EVENT_Down)
        
        ; 4. PROPORTIONAL (тянется пропорционально по X и Y)
        Define *w4 = widgets::Button(15, 45, 95, 35, "4: PROP X/Y")
        widgets::SetAlignment(*w4, constants::#__FLAG_ProportionalX | constants::#__FLAG_ProportionalY)
        widgets::Bind(*w4, @event_target(), constants::#__EVENT_Down)
        
        ; 5. CENTER (плавает за центром)
        Define *w5 = widgets::Button(70, 115, 80, 28, "5: CENTER")
        widgets::SetAlignment(*w5, constants::#__FLAG_Center)
        widgets::Bind(*w5, @event_target(), constants::#__EVENT_Down)
      widgets::CloseList( )
    widgets::CloseList( )
    
    widgets::SetMoveBounds( *c, #PB_Default, #PB_Default, #PB_Default, #PB_Default )
    widgets::SetSizeBounds( *c, #PB_Default, #PB_Default, 360, 360 )
    
    ; Панель AnchorBox справа
    Define *a = AnchorBox::Create(widgets::Root( ), 400, 10, 210, 30)
    AnchorBox::SetTarget( *w1 )
    
    ; Кнопка запуска ресайза
    Define *btnTest = widgets::Button(400, 340, 210, 50, "START RESIZE TEST", #PB_Button_Toggle)
    widgets::Bind( *btnTest, @event_TEST(), constants::#__EVENT_LeftClick )
    
    BindEvent(#PB_Event_Timer, @event_timer())
  EndIf
  widgets::WaitClose( )
CompilerEndIf

; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 43
; FirstLine = 39
; Folding = --
; EnableXP
; DPIAware