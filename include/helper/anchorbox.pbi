CompilerIf #PB_Compiler_IsMainFile
   XIncludeFile "../../widgets.pbi"
CompilerEndIf

DeclareModule AnchorBox
   EnableExplicit
   
   Declare SetTarget( *this )
   Declare Create( *parent, X, Y, Width, Height )
EndDeclareModule

Module AnchorBox
   EnumerationBinary
      #Side_Left   ; 1
      #Side_Top    ; 2
      #Side_Right  ; 4
      #Side_Bottom ; 8
   EndEnumeration
   
   #Side_Full = #Side_Left | #Side_Top | #Side_Right | #Side_Bottom
   #Side_Auto = constants::#__FLAG_AutoSize
   
   Global LTBUTTON, LBUTTON, RTBUTTON,
          TBUTTON,  CENTER,  RBUTTON,
          LBBUTTON, BBUTTON, RBBUTTON
   
   Global *button.Structures::_s_WIDGET
   Global *popup.Structures::_s_WIDGET
   Global *target.Structures::_s_WIDGET
   
   ; Сохранение исходной геометрии текущего виджета
   Global *SavedTarget.Structures::_s_WIDGET
   Global OrigX.i, OrigY.i, OrigW.i, OrigH.i
   
   Enumeration
      #Mode_Anchor
      #Mode_Dock
      #Mode_Prop
   EndEnumeration
   
   ; 1. Режим ввода (меняется ТОЛЬКО правым кликом)
   Global InputMode.i = #Mode_Anchor
   Global InputPropH.i = #False
   Global InputPropV.i = #False
   
   ; 2. Фактическое состояние выбранного виджета (читается в Sync)
   Global TargetDock.i = #False
   Global TargetPropH.i = #False
   Global TargetPropV.i = #False
   
   Global MaskH.i = #Side_Left ; Горизонтальные стороны (#Side_Left, #Side_Right)
   Global MaskV.i = #Side_Top  ; Вертикальные стороны (#Side_Top, #Side_Bottom)
   
   Global size = 24*2
   Global radius = size
   
   ; Актуализация исходной геометрии (учитывает ручное перемещение/ресайз мышью)
   Procedure SaveOrigin( *this.Structures::_s_WIDGET, Force.b = #False )
      If Not *this : ProcedureReturn : EndIf
      
      If Force Or *this <> *SavedTarget
         *SavedTarget = *this
         OrigX = widgets::X(*this)
         OrigY = widgets::Y(*this)
         OrigW = widgets::Width(*this)
         OrigH = widgets::Height(*this)
      Else
         ; Если виджет не прижат доком и не растянут по оси — обновляем актуальную геометрию
         If Not TargetDock
            OrigX = widgets::X(*this)
            OrigY = widgets::Y(*this)
            If MaskH <> (#Side_Left | #Side_Right) : OrigW = widgets::Width(*this) : EndIf
            If MaskV <> (#Side_Top | #Side_Bottom) : OrigH = widgets::Height(*this) : EndIf
         EndIf
      EndIf
   EndProcedure
   
   Procedure Sync( *this.Structures::_s_WIDGET )
    TargetDock  = #False
    TargetPropH = #False
    TargetPropV = #False
    
    If *this
      Protected align.q = widgets::GetAlignment(*this)
      
      If align = 0
        ; Виджет ещё не настроен (по умолчанию Left & Top)
        MaskH = #Side_Left
        MaskV = #Side_Top
      ElseIf align & constants::#__FLAG_Center
        ; Свободное центрирование (все стороны = 0)
        MaskH = 0
        MaskV = 0
      Else
        MaskH = 0
        MaskV = 0
        
        If align & constants::#__FLAG_Left   : MaskH | #Side_Left   : EndIf
        If align & constants::#__FLAG_Right  : MaskH | #Side_Right  : EndIf
        If align & constants::#__FLAG_Top    : MaskV | #Side_Top    : EndIf
        If align & constants::#__FLAG_Bottom : MaskV | #Side_Bottom : EndIf
        
        If align & constants::#__FLAG_ProportionalX
          TargetPropH = #True
          If MaskH = 0 : MaskH = #Side_Left | #Side_Right : EndIf
        EndIf
        
        If align & constants::#__FLAG_ProportionalY
          TargetPropV = #True
          If MaskV = 0 : MaskV = #Side_Top | #Side_Bottom : EndIf
        EndIf
        
        If (align & constants::#__FLAG_AutoSize) Or (align & constants::#__FLAG_Full)
          TargetDock = #True
          If (align & constants::#__FLAG_Full) And MaskH = 0 And MaskV = 0
            MaskH = #Side_Left | #Side_Right
            MaskV = #Side_Top | #Side_Bottom
          EndIf
        EndIf
      EndIf
    Else
      MaskH = #Side_Left
      MaskV = #Side_Top
    EndIf
  EndProcedure

   Procedure Alignment( *this.Structures::_s_WIDGET, CurrentMask.q )
      Protected useDock.i  = Bool(InputMode = #Mode_Dock)
      Protected usePropH.i = Bool(InputMode = #Mode_Prop Or InputPropH)
      Protected usePropV.i = Bool(InputMode = #Mode_Prop Or InputPropV)
      
      Protected restoreW = #PB_Ignore
      Protected restoreH = #PB_Ignore
      Protected restoreX = #PB_Ignore
      Protected restoreY = #PB_Ignore
      
      If MaskH <> (#Side_Left | #Side_Right) : restoreW = OrigW : EndIf
      If MaskV <> (#Side_Top | #Side_Bottom) : restoreH = OrigH : EndIf
      
      ; Восстанавливаем координаты при выходе из Dock, если сторона больше не растянута
      If TargetDock And Not useDock
         If MaskH <> (#Side_Left | #Side_Right) : restoreX = OrigX : EndIf
         If MaskV <> (#Side_Top | #Side_Bottom) : restoreY = OrigY : EndIf
      EndIf
      
      TargetDock  = useDock
      TargetPropH = usePropH
      TargetPropV = usePropV
      
      If restoreX <> #PB_Ignore Or restoreY <> #PB_Ignore Or restoreW <> #PB_Ignore Or restoreH <> #PB_Ignore
         widgets::Resize(*this, restoreX, restoreY, restoreW, restoreH)
      EndIf
      
      Protected align.q = 0
      If MaskH & #Side_Left   : align | constants::#__FLAG_Left   : EndIf
      If MaskH & #Side_Right  : align | constants::#__FLAG_Right  : EndIf
      If MaskV & #Side_Top    : align | constants::#__FLAG_Top    : EndIf
      If MaskV & #Side_Bottom : align | constants::#__FLAG_Bottom : EndIf
      
      If CurrentMask = 0
         If useDock
            widgets::SetAlignment(*this, #Side_Auto)
         Else
            widgets::SetAlignment(*this, 0)
         EndIf
      ElseIf useDock
         ;          widgets::SetAlignment(*this, align | #Side_Auto) ; constants::#__FLAG_Full);
         ; Если в режиме Dock выбрана одна сторона с растяжением поперёк (Full Left/Right/Top/Bottom)
         ; или все 4 стороны — передаём #__FLAG_Full, иначе — #Side_Auto (#__FLAG_AutoSize)
         If CurrentMask = #Side_Full Or
            CurrentMask = (#Side_Right | #Side_Top | #Side_Bottom) Or
            CurrentMask = (#Side_Left  | #Side_Top | #Side_Bottom) Or
            CurrentMask = (#Side_Top   | #Side_Left | #Side_Right) Or
            CurrentMask = (#Side_Bottom| #Side_Left | #Side_Right)
            widgets::SetAlignment(*this, align | constants::#__FLAG_Full)
         Else
            widgets::SetAlignment(*this, align | #Side_Auto)
         EndIf
      Else
         If usePropH : align | constants::#__FLAG_ProportionalX : EndIf
         If usePropV : align | constants::#__FLAG_ProportionalY : EndIf
         widgets::SetAlignment(*this, align)
      EndIf
   EndProcedure
     
   Procedure UpdateUI( ApplyToTarget = #True )
      Protected *this = *target
      If Not *this
         Protected *focused = widgets::a_focused()
         If *focused
            *target = *focused
            SaveOrigin(*focused)
            Sync(*focused)
            *this = *focused
         EndIf
      EndIf
      
      If ApplyToTarget And *this
         Alignment( *this, MaskH | MaskV )
      EndIf
      
      Protected CurrentMask = MaskH | MaskV
      Protected text$ = "NONE"
      Protected inputPrefix$ = "[ANCHOR]"
      Protected targetPrefix$ = ""
      
      ; Боковые стороны
      widgets::SetState( LBUTTON, Bool(MaskH & #Side_Left) )
      widgets::SetState( TBUTTON, Bool(MaskV & #Side_Top) )
      widgets::SetState( RBUTTON, Bool(MaskH & #Side_Right) )
      widgets::SetState( BBUTTON, Bool(MaskV & #Side_Bottom) )
      
      ; Углы горят всегда, когда активны обе смежные стороны (включая Full Top / Full Left / FULL)
      widgets::SetState( LTBUTTON, Bool((CurrentMask & (#Side_Left | #Side_Top)) = (#Side_Left | #Side_Top)) )
      widgets::SetState( RTBUTTON, Bool((CurrentMask & (#Side_Right | #Side_Top)) = (#Side_Right | #Side_Top)) )
      widgets::SetState( RBBUTTON, Bool((CurrentMask & (#Side_Right | #Side_Bottom)) = (#Side_Right | #Side_Bottom)) )
      widgets::SetState( LBBUTTON, Bool((CurrentMask & (#Side_Left | #Side_Bottom)) = (#Side_Left | #Side_Bottom)) )
      
      ; Центр горит ТОЛЬКО когда нет ни одного угла: при 0, чистом L&R или чистом T&B
      widgets::SetState( CENTER, Bool(CurrentMask = 0 Or CurrentMask = #Side_Full Or 
                                      CurrentMask = (#Side_Left | #Side_Right) Or 
                                      CurrentMask = (#Side_Top | #Side_Bottom)) )
      
      ; Иконки на боковых кнопках (показывают активный РЕЖИМ ВВОДА по осям)
      Protected showPropH = Bool(InputMode = #Mode_Prop Or InputPropH)
      Protected showPropV = Bool(InputMode = #Mode_Prop Or InputPropV)
      
      If showPropH And InputMode <> #Mode_Dock
         widgets::SetText(LBUTTON, "╟")
         widgets::SetText(RBUTTON, "╢")
      Else
         widgets::SetText(LBUTTON, "├")
         widgets::SetText(RBUTTON, "┤")
      EndIf
      
      If showPropV And InputMode <> #Mode_Dock
         widgets::SetText(TBUTTON, "╤")
         widgets::SetText(BBUTTON, "╧")
      Else
         widgets::SetText(TBUTTON, "┬")
         widgets::SetText(BBUTTON, "┴")
      EndIf
      
      ; Иконка в центре
      Select CurrentMask
         Case #Side_Left | #Side_Right : widgets::SetText(CENTER, "↔")
         Case #Side_Top | #Side_Bottom : widgets::SetText(CENTER, "↕")
         Case #Side_Full               : widgets::SetText(CENTER, "╬")
         Default                       : widgets::SetText(CENTER, "┼")
      EndSelect
      
      ; 1. Формируем метку активного РЕЖИМА ВВОДА (переключается правым кликом)
      If InputMode = #Mode_Dock
         inputPrefix$ = "[DOCK]"
      ElseIf showPropH And showPropV
         inputPrefix$ = "[PROP]"
      ElseIf showPropH
         inputPrefix$ = "[PROP-X]"
      ElseIf showPropV
         inputPrefix$ = "[PROP-Y]"
      Else
         inputPrefix$ = "[ANCHOR]"
      EndIf
      
      ; 2. Формируем метку фактического состояния ТАРГЕТА
      If TargetDock
         targetPrefix$ = "DOCK: "
      ElseIf TargetPropH And TargetPropV
         targetPrefix$ = "PROP: "
      ElseIf TargetPropH
         targetPrefix$ = "PROP-X: "
      ElseIf TargetPropV
         targetPrefix$ = "PROP-Y: "
      EndIf
      
      Select CurrentMask
         Case 0                                              : text$ = "CENTER"
         Case #Side_Left                                     : text$ = "LEFT"
         Case #Side_Top                                      : text$ = "TOP"
         Case #Side_Right                                    : text$ = "RIGHT"
         Case #Side_Bottom                                   : text$ = "BOTTOM"
         Case #Side_Left | #Side_Top                         : text$ = "LEFT & TOP"
         Case #Side_Right | #Side_Top                        : text$ = "RIGHT & TOP"
         Case #Side_Left | #Side_Bottom                      : text$ = "LEFT & BOTTOM"
         Case #Side_Right | #Side_Bottom                     : text$ = "RIGHT & BOTTOM"
         Case #Side_Left | #Side_Right                       : text$ = "LEFT & RIGHT"
         Case #Side_Top | #Side_Bottom                       : text$ = "TOP & BOTTOM"
         Case #Side_Left | #Side_Top | #Side_Bottom          : text$ = "FULL LEFT"
         Case #Side_Right | #Side_Top | #Side_Bottom         : text$ = "FULL RIGHT"
         Case #Side_Top | #Side_Left | #Side_Right           : text$ = "FULL TOP"
         Case #Side_Bottom | #Side_Left | #Side_Right        : text$ = "FULL BOTTOM"
         Case #Side_Full                                     : text$ = "FULL (ALL)"
      EndSelect
      
      widgets::SetText(*button, inputPrefix$ + " → " + targetPrefix$ + text$)
   EndProcedure
   
   Procedure.i SetTarget( *this.Structures::_s_WIDGET )
      *target = *this
      SaveOrigin( *this )
      Sync( *this )
      UpdateUI( #False )
   EndProcedure
   
   Procedure Display( *this, *display )
      If widgets::GetState(*display)
         widgets::Hide(*this, #False)
         widgets::Resize(*this, widgets::X(*display), widgets::Y(*display) + widgets::Height(*display), widgets::Width(*display), widgets::Width(*display))
      Else
         widgets::Hide(*this, #True)
      EndIf
   EndProcedure
   
   Procedure SetMask( NewMask.i )
      MaskH = NewMask & (#Side_Left | #Side_Right)
      MaskV = NewMask & (#Side_Top | #Side_Bottom)
   EndProcedure
   
   Procedure Events( )
      Protected *this.Structures::_s_WIDGET = widgets::EventWidget( )
      Protected CurrentMask = MaskH | MaskV
      
      Select widgets::WidgetEvent( )
            ; Правый клик: переключение режимов Anchor / Dock / Proportional
         Case constants::#__event_RightClick
            Select *this
               Case *button, *popup, CENTER
                  InputPropH = #False
                  InputPropV = #False
                  Select InputMode
                     Case #Mode_Anchor : InputMode = #Mode_Dock
                     Case #Mode_Dock   : InputMode = #Mode_Prop
                     Default           : InputMode = #Mode_Anchor
                  EndSelect
                  UpdateUI(#False) ; Меняем только режим ввода, виджет не трогаем до левого клика!
                  
               Case LBUTTON, RBUTTON
                  InputMode  = #Mode_Anchor
                  InputPropH = Bool(Not InputPropH)
                  UpdateUI(#False)
                  
               Case TBUTTON, BBUTTON
                  InputMode  = #Mode_Anchor
                  InputPropV = Bool(Not InputPropV)
                  UpdateUI(#False)
            EndSelect
            ProcedureReturn #PB_Ignore
            
            
            ; Левый клик: открытие панели или выбор привязок
         Case constants::#__event_LeftClick
            If *this = *button
               ProcedureReturn  Display( *popup, *this )
            Else
               If widgets::IsContainer( *this )
                  ProcedureReturn #PB_Ignore
               EndIf
            EndIf
            
            ;
            Select *this
               Case LTBUTTON : SetMask(#Side_Left | #Side_Top)
               Case RTBUTTON : SetMask(#Side_Right | #Side_Top)
               Case RBBUTTON : SetMask(#Side_Right | #Side_Bottom)
               Case LBBUTTON : SetMask(#Side_Left | #Side_Bottom)
                  
               Case LBUTTON
                  If CurrentMask = #Side_Left
                     SetMask(#Side_Left | #Side_Top | #Side_Bottom) ; 2-й клик по одиночному Left -> Full Left
                  ElseIf CurrentMask & (#Side_Left | #Side_Right) = (#Side_Left | #Side_Right)
                     MaskH = #Side_Left                             ; Если уже было Left & Right -> убираем Right, оставляем Left (MaskV сохраняется!)
                  ElseIf CurrentMask & #Side_Right
                     MaskH | #Side_Left                             ; Если был только Right -> дополняем до Left & Right
                  Else
                     SetMask(#Side_Left)                            ; Иначе -> чистый Left
                  EndIf
                  
               Case RBUTTON
                  If CurrentMask = #Side_Right
                     SetMask(#Side_Right | #Side_Top | #Side_Bottom)
                  ElseIf CurrentMask & (#Side_Left | #Side_Right) = (#Side_Left | #Side_Right)
                     MaskH = #Side_Right
                  ElseIf CurrentMask & #Side_Left
                     MaskH | #Side_Right
                  Else
                     SetMask(#Side_Right)
                  EndIf
                  
               Case TBUTTON
                  If CurrentMask = #Side_Top
                     SetMask(#Side_Top | #Side_Left | #Side_Right)
                  ElseIf CurrentMask & (#Side_Top | #Side_Bottom) = (#Side_Top | #Side_Bottom)
                     MaskV = #Side_Top
                  ElseIf CurrentMask & #Side_Bottom
                     MaskV | #Side_Top
                  Else
                     SetMask(#Side_Top)
                  EndIf
                  
               Case BBUTTON
                  If CurrentMask = #Side_Bottom
                     SetMask(#Side_Bottom | #Side_Left | #Side_Right)
                  ElseIf CurrentMask & (#Side_Top | #Side_Bottom) = (#Side_Top | #Side_Bottom)
                     MaskV = #Side_Bottom
                  ElseIf CurrentMask & #Side_Top
                     MaskV | #Side_Bottom
                  Else
                     SetMask(#Side_Bottom)
                  EndIf
                  
               Case CENTER
                  If CurrentMask = 0
                     SetMask(#Side_Full)
                  Else
                     SetMask(0)
                  EndIf
                  
            EndSelect
            
            
            UpdateUI(#True)
            
      EndSelect
      
      If *this <> *button
         ProcedureReturn #PB_Ignore
      EndIf
   EndProcedure
   
   Procedure Create( *parent, X, Y, Width, Height )
      Protected Flag = constants::#__flag_NoFocus
      Protected ToggleFlag = Flag | #PB_Button_Toggle
      If *parent
         widgets::OpenList( *parent )
      EndIf
      
      *button = widgets::Button(X, Y, Width, Height, "LEFT & TOP", ToggleFlag)
      *popup  = widgets::Container(0, 0, size * 5, size * 5, Flag)
      widgets::SetBackgroundColor(*popup, $ECECEC)
      widgets::Hide(*popup, #True)
      widgets::SetData(*popup, *button)
      
      LTBUTTON = widgets::Button(0, 0, size, size, "┌", ToggleFlag, radius)
      TBUTTON  = widgets::Button(0, 0, size, size, "┬", ToggleFlag, radius)
      RTBUTTON = widgets::Button(0, 0, size, size, "┐", ToggleFlag, radius)
      LBUTTON  = widgets::Button(0, 0, size, size, "├", ToggleFlag, radius)
      CENTER   = widgets::Button(0, 0, size, size, "┼", ToggleFlag, radius)
      RBUTTON  = widgets::Button(0, 0, size, size, "┤", ToggleFlag, radius)
      LBBUTTON = widgets::Button(0, 0, size, size, "└", ToggleFlag, radius)
      BBUTTON  = widgets::Button(0, 0, size, size, "┴", ToggleFlag, radius)
      RBBUTTON = widgets::Button(0, 0, size, size, "┘", ToggleFlag, radius)
      widgets::CloseList()
      
      Define pad = -4
      widgets::SetAlignment( LBUTTON,  #Side_Auto, pad, 0, 0, 0 )
      widgets::SetAlignment( TBUTTON,  #Side_Auto, 0, pad, 0, 0 )
      widgets::SetAlignment( RBUTTON,  #Side_Auto, 0, 0, pad, 0 )
      widgets::SetAlignment( BBUTTON,  #Side_Auto, 0, 0, 0, pad )
      widgets::SetAlignment( CENTER,   #Side_Auto,  0, 0, 0, 0 )
      widgets::SetAlignment( LTBUTTON, #Side_Auto, pad, pad, 0, 0 )
      widgets::SetAlignment( RTBUTTON, #Side_Auto, 0, pad, pad, 0 )
      widgets::SetAlignment( RBBUTTON, #Side_Auto, 0, 0, pad, pad )
      widgets::SetAlignment( LBBUTTON, #Side_Auto, pad, 0, 0, pad )
      
      widgets::Bind(*button,  @Events())
      widgets::Bind(*popup,   @Events())
      widgets::Bind(LTBUTTON, @Events())
      widgets::Bind(TBUTTON,  @Events())
      widgets::Bind(RTBUTTON, @Events())
      widgets::Bind(LBUTTON,  @Events())
      widgets::Bind(CENTER,   @Events())
      widgets::Bind(RBUTTON,  @Events())
      widgets::Bind(LBBUTTON, @Events())
      widgets::Bind(BBUTTON,  @Events())
      widgets::Bind(RBBUTTON, @Events())
      
      If *parent
         widgets::CloseList()
      EndIf
      ProcedureReturn *button
   EndProcedure
EndModule

;-
CompilerIf #PB_Compiler_IsMainFile
  Global *c, w.i, TimerActive.b = #False
  
  Procedure event_target( )
    AnchorBox::SetTarget( widgets::EventWidget( ) )
  EndProcedure
  
  Procedure event_TEST( )
    Protected *g.Structures::_s_WIDGET = widgets::EventWidget( ) 
    Protected win = widgets::GetCanvasWindow(widgets::GetRoot(*g))
    
    If widgets::GetState(*g)
      TimerActive = #True
      AddWindowTimer( win, 1, 100 )
    Else
      TimerActive = #False
      RemoveWindowTimer( win, 1 )
      w = 0
      If widgets::Resize(*c, #PB_Ignore, #PB_Ignore, 200, 200)
        widgets::ReDraw( )
      EndIf
    EndIf
  EndProcedure
  
  Procedure event_taimer( )
    If TimerActive And EventTimer() = 1 And *c
      w + 5
      If w > 160 : w = 0 : EndIf ; 200 + 160 = 360 (ровно до границ SetSizeBounds: 380 - 10*2)
      If widgets::Resize(*c, #PB_Ignore, #PB_Ignore, 200 + w, 200 + w)
        widgets::ReDraw( )
      EndIf
    EndIf
  EndProcedure
  
  If widgets::Open( #PB_Any, 0, 0, 600, 400, "Buttons on the canvas", #PB_Window_SystemMenu | #PB_Window_ScreenCentered )
    widgets::Container(10, 10, 380, 380)
      widgets::a_init(widgets::widget())
      *c = widgets::Container(10, 10, 200, 200) 
        Define *t1 = widgets::Button(10, 10, 50, 50, "TEST1")  : widgets::Bind( *t1, @event_target(), constants::#__EVENT_Down)
        Define *t2 = widgets::Button(10, 65, 50, 50, "TEST2")  : widgets::Bind( *t2, @event_target(), constants::#__EVENT_Down)
        Define *t3 = widgets::Button(10, 120, 50, 50, "TEST3") : widgets::Bind( *t3, @event_target(), constants::#__EVENT_Down)
      widgets::CloseList( )
    widgets::CloseList( )
    
    widgets::SetMoveBounds( *c, #PB_Default, #PB_Default, #PB_Default, #PB_Default )
    widgets::SetSizeBounds( *c, #PB_Default, #PB_Default, 380 - widgets::X(*c) * 2, 380 - widgets::Y(*c) * 2 )
    
    Define *a = AnchorBox::Create(widgets::Root( ), 600 - 200, 10, 190, 30)
    AnchorBox::SetTarget( *t1 )
    
    Define *btnTest = widgets::Button(600 - 200, 400 - 60, 190, 50, "START TEST", #PB_Button_Toggle)
    widgets::Bind( *btnTest, @event_TEST(), constants::#__EVENT_LeftClick )
    
    BindEvent(#PB_Event_Timer, @event_taimer())
  EndIf
  widgets::WaitClose( )
CompilerEndIf

; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 181
; FirstLine = 160
; Folding = --------------
; EnableXP
; DPIAware