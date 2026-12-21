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
   
   Global MaskH.i  = #Side_Left ; Горизонтальные стороны (#Side_Left, #Side_Right)
   Global MaskV.i  = #Side_Top  ; Вертикальные стороны (#Side_Top, #Side_Bottom)
   Global PropH.i  = #False     ; Пропорциональность по X
   Global PropV.i  = #False     ; Пропорциональность по Y
   Global IsDock.i = #False     ; Режим прижатия (#__FLAG_AutoSize)
   
   
   Global size = 24*2
   Global radius = size
   
   Procedure.i GetTarget()
      If Not *target
         *target = widgets::a_focused()
      EndIf
      ProcedureReturn *target
   EndProcedure
   
   ; 2. Всегда обновляем исходную геометрию при явном выборе цели
   Procedure SaveOrigin( *this.Structures::_s_WIDGET )
      If *this
         *SavedTarget = *this
         OrigX = widgets::X(*this)
         OrigY = widgets::Y(*this)
         OrigW = widgets::Width(*this)
         OrigH = widgets::Height(*this)
      EndIf
   EndProcedure
   
   Procedure Sync( *this.Structures::_s_WIDGET  )
      PropH  = #False
      PropV  = #False
      IsDock = #False
      
      If *this And *this\align
         With *this\align
            MaskH = 0
            MaskV = 0
            If \left   : MaskH | #Side_Left   : EndIf
            If \right  : MaskH | #Side_Right  : EndIf
            If \top    : MaskV | #Side_Top    : EndIf
            If \bottom : MaskV | #Side_Bottom : EndIf
            
            If \left = -1 Or \right = -1
               PropH = #True
            EndIf
            If \top = -1 Or \bottom = -1
               PropV = #True
            EndIf
            If \dock
               IsDock = #True
            EndIf
         EndWith
      Else
         ; По умолчанию для нового виджета без *_s_ALIGN ставим LEFT & TOP
         MaskH = #Side_Left
         MaskV = #Side_Top
      EndIf
      
   EndProcedure
   
   Procedure Alignment( *this.Structures::_s_WIDGET, CurrentMask.q )
      
      ; Применение настроек к целевому виджету
         ; Восстанавливаем исходный размер по тем осям, которые не растягиваются двумя краями
         Protected restoreW = #PB_Ignore
         Protected restoreH = #PB_Ignore
         Protected restoreX = #PB_Ignore
         Protected restoreY = #PB_Ignore
         
         If MaskH <> (#Side_Left | #Side_Right) : restoreW = OrigW : EndIf
         If MaskV <> (#Side_Top | #Side_Bottom) : restoreH = OrigH : EndIf
         
         ; Если вышли из режима Dock обратно в обычный Anchor — возвращаем и исходные отступы
         If Not IsDock
            If MaskH <> (#Side_Left | #Side_Right) : restoreX = OrigX : EndIf
            If MaskV <> (#Side_Top | #Side_Bottom) : restoreY = OrigY : EndIf
         EndIf
         
         If restoreX <> #PB_Ignore Or restoreY <> #PB_Ignore Or restoreW <> #PB_Ignore Or restoreH <> #PB_Ignore
            widgets::Resize(*this, restoreX, restoreY, restoreW, restoreH)
         EndIf
         
         ; Формируем флаги для widgets::SetAlignment()
         Protected align.q = 0
         If MaskH & #Side_Left   : align | constants::#__FLAG_Left   : EndIf
         If MaskH & #Side_Right  : align | constants::#__FLAG_Right  : EndIf
         If MaskV & #Side_Top    : align | constants::#__FLAG_Top    : EndIf
         If MaskV & #Side_Bottom : align | constants::#__FLAG_Bottom : EndIf
         
         If CurrentMask = 0
            If IsDock
               widgets::SetAlignment(*this, #Side_Auto) ; В режиме Dock: ставит строго в середину
            Else
               widgets::SetAlignment(*this, 0);constants::#__FLAG_Center)                          ; Без Dock: оставляет на месте и плавает за центром
            EndIf
         ElseIf IsDock
            ;             If CurrentMask = #Side_Full
            ;                widgets::SetAlignment(*this, constants::#__FLAG_Full)
            ;             Else
            widgets::SetAlignment(*this, align | #Side_Auto)
            ;             EndIf
         Else
            If PropH : align | constants::#__FLAG_ProportionalX : EndIf
            If PropV : align | constants::#__FLAG_ProportionalY : EndIf
            widgets::SetAlignment(*this, align)
         EndIf
   EndProcedure
   
   Procedure UpdateUI( ApplyToTarget = #True )
      Protected *this = GetTarget()
      Protected CurrentMask = MaskH | MaskV
      Protected text$ = "NONE"
      Protected prefix$ = ""
      
      ; Подсветка кнопок сетки
      widgets::SetState( LBUTTON,  Bool(MaskH & #Side_Left) )
      widgets::SetState( TBUTTON,  Bool(MaskV & #Side_Top) )
      widgets::SetState( RBUTTON,  Bool(MaskH & #Side_Right) )
      widgets::SetState( BBUTTON,  Bool(MaskV & #Side_Bottom) )
      
      widgets::SetState( LTBUTTON, Bool((CurrentMask & (#Side_Left | #Side_Top)) = (#Side_Left | #Side_Top)) )
      widgets::SetState( RTBUTTON, Bool((CurrentMask & (#Side_Right | #Side_Top)) = (#Side_Right | #Side_Top)) )
      widgets::SetState( RBBUTTON, Bool((CurrentMask & (#Side_Right | #Side_Bottom)) = (#Side_Right | #Side_Bottom)) )
      widgets::SetState( LBBUTTON, Bool((CurrentMask & (#Side_Left | #Side_Bottom)) = (#Side_Left | #Side_Bottom)) )
      
      Protected isCenterMode = Bool(CurrentMask = 0 Or 
                                    CurrentMask = #Side_Full Or 
                                    CurrentMask = (#Side_Left | #Side_Right) Or 
                                    CurrentMask = (#Side_Top | #Side_Bottom))
      widgets::SetState( CENTER, isCenterMode )
      
      ; Иконки на боковых кнопках (показывают пропорциональность по осям)
      If PropH And Not IsDock
         widgets::SetText(LBUTTON, "╟")
         widgets::SetText(RBUTTON, "╢")
      Else
         widgets::SetText(LBUTTON, "├")
         widgets::SetText(RBUTTON, "┤")
      EndIf
      
      If PropV And Not IsDock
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
      
      ; Формирование текста привязки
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
      
      ; Префикс текущего режима
      If IsDock
         prefix$ = "[DOCK] "
      ElseIf PropH And PropV
         prefix$ = "[PROP] "
      ElseIf PropH
         prefix$ = "[PROP-X] "
      ElseIf PropV
         prefix$ = "[PROP-Y] "
      EndIf
      
      widgets::SetText(*button, prefix$ + text$)
      
      If ApplyToTarget And *this
         Alignment( *this, CurrentMask )
     EndIf
   EndProcedure
   
   Procedure.i SetTarget( *this.Structures::_s_WIDGET )
      *target = *this
      
      SaveOrigin( *this )
      
      Sync( *this )
      
      UpdateUI(#False)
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
                  If Not IsDock And Not PropH And Not PropV
                     IsDock = #True
                  ElseIf IsDock
                     IsDock = #False
                     PropH = #True
                     PropV = #True
                  Else
                     IsDock = #False
                     PropH = #False
                     PropV = #False
                  EndIf
                  UpdateUI(#True)
                  
               Case LBUTTON, RBUTTON
                  IsDock = #False
                  PropH = Bool(Not PropH)
                  UpdateUI(#True)
                  
               Case TBUTTON, BBUTTON
                  IsDock = #False
                  PropV = Bool(Not PropV)
                  UpdateUI(#True)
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
                     SetMask(#Side_Left | #Side_Top | #Side_Bottom)
                  Else
                     SetMask(#Side_Left)
                  EndIf
               Case TBUTTON
                  If CurrentMask = #Side_Top
                     SetMask(#Side_Top | #Side_Left | #Side_Right)
                  Else
                     SetMask(#Side_Top)
                  EndIf
               Case RBUTTON
                  If CurrentMask = #Side_Right
                     SetMask(#Side_Right | #Side_Top | #Side_Bottom)
                  Else
                     SetMask(#Side_Right)
                  EndIf
               Case BBUTTON
                  If CurrentMask = #Side_Bottom
                     SetMask(#Side_Bottom | #Side_Left | #Side_Right)
                  Else
                     SetMask(#Side_Bottom)
                  EndIf
                  
                  ; Цикл: CENTER -> L&R -> T&B -> FULL
               Case CENTER
                  Select CurrentMask
                     Case 0
                        SetMask(#Side_Left | #Side_Right)
                     Case #Side_Left | #Side_Right
                        SetMask(#Side_Top | #Side_Bottom)
                     Case #Side_Top | #Side_Bottom
                        SetMask(#Side_Full)
                     Default
                        SetMask(0)
                  EndSelect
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
   Procedure event_target( )
      AnchorBox::SetTarget( widgets::EventWidget( ) )
   EndProcedure
   
   If widgets::Open( #PB_Any, 0, 0, 600, 400, "Buttons on the canvas", #PB_Window_SystemMenu | #PB_Window_ScreenCentered )
      widgets::Container(10,10,380,380)
      widgets::a_init(widgets::widget())
      Define *c = widgets::Container(10,10,200,200) 
      Define *t = widgets::Button(10,10,50,50, "TEST1") : widgets::Bind( *t, @event_target(), constants::#__EVENT_Down)
      Define *t = widgets::Button(10,60,50,50, "TEST2") : widgets::Bind( *t, @event_target(), constants::#__EVENT_Down)
      Define *t = widgets::Button(10,120,50,50, "TEST3") : widgets::Bind( *t, @event_target(), constants::#__EVENT_Down)
      widgets::CloseList( )
      widgets::CloseList( )
      
      widgets::SetMoveBounds( *c, #PB_Default, #PB_Default, #PB_Default, #PB_Default )
      widgets::SetSizeBounds( *c, #PB_Default, #PB_Default, 380-widgets::X(*c)*2, 380-widgets::Y(*c)*2 )
      
      Define *a = AnchorBox::Create(widgets::Root( ), 600-200,10,190,30)
      AnchorBox::SetTarget( *t )
   EndIf
   widgets::WaitClose( )
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 138
; FirstLine = 116
; Folding = -----------
; EnableXP
; DPIAware