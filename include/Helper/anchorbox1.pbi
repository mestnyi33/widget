CompilerIf #PB_Compiler_IsMainFile
   XIncludeFile "../../widgets.pbi"
CompilerEndIf

DeclareModule AnchorBox
   EnableExplicit
   
   Declare Create( *parent, X, Y, Width, Height )
   Declare Sync( *target ) ; Обновляет виджет при выделении другого элемента на форме
EndDeclareModule

Module AnchorBox
   EnumerationBinary
      #Side_Left   ; 1
      #Side_Top    ; 2
      #Side_Right  ; 4
      #Side_Bottom ; 8
   EndEnumeration
   
   #Side_Full = #Side_Left | #Side_Top | #Side_Right | #Side_Bottom
   
;       #Side_Left   = constants::#__FLAG_Left
;       #Side_Top    = constants::#__FLAG_Top
;       #Side_Right   = constants::#__FLAG_Right
;       #Side_Bottom  = constants::#__FLAG_Bottom
;       #Side_Full = constants::#__FLAG_Full
   
   Global LTBUTTON, LBUTTON, RTBUTTON,
          TBUTTON,  CENTER,  RBUTTON,
          LBBUTTON, BBUTTON, RBBUTTON
   
   Global *button.Structures::_s_POPUP
   Global *popup.Structures::_s_widget
   Global CurrentMask.i = #Side_Left | #Side_Top
   
   Global size = 24
   Global radius = 5
   
   ; Обновляет визуальное состояние всех 9 кнопок и текст на главной кнопке
   Procedure UpdateUI( ApplyToTarget = #True )
      Protected *target = widgets::GetData( *button ) ; widgets::a_focused()
      Protected text$ = "NONE"
      
      ; Подсвечиваем кнопки в зависимости от активных сторон
      widgets::SetState( LBUTTON,  Bool(CurrentMask & #Side_Left) )
      widgets::SetState( TBUTTON,  Bool(CurrentMask & #Side_Top) )
      widgets::SetState( RBUTTON,  Bool(CurrentMask & #Side_Right) )
      widgets::SetState( BBUTTON,  Bool(CurrentMask & #Side_Bottom) )
      
      widgets::SetState( LTBUTTON, Bool((CurrentMask & (#Side_Left | #Side_Top)) = (#Side_Left | #Side_Top)) )
      widgets::SetState( RTBUTTON, Bool((CurrentMask & (#Side_Right | #Side_Top)) = (#Side_Right | #Side_Top)) )
      widgets::SetState( RBBUTTON, Bool((CurrentMask & (#Side_Right | #Side_Bottom)) = (#Side_Right | #Side_Bottom)) )
      widgets::SetState( LBBUTTON, Bool((CurrentMask & (#Side_Left | #Side_Bottom)) = (#Side_Left | #Side_Bottom)) )
      widgets::SetState( CENTER,   Bool(CurrentMask = 0 Or CurrentMask = #Side_Full) )
      
      ; Формируем читаемый текст для кнопки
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
      
      widgets::SetText(*button, text$)
      
      ; Применяем выравнивание к выделенному виджету
      If ApplyToTarget And *target
         Protected L = Bool(CurrentMask & #Side_Left)
         Protected T = Bool(CurrentMask & #Side_Top)
         Protected R = Bool(CurrentMask & #Side_Right)
         Protected B = Bool(CurrentMask & #Side_Bottom)
         
         If CurrentMask = 0
            widgets::SetAlignment(*target, constants::#__FLAG_center, 0, 0, 0, 0)
         Else
            widgets::SetAlignment(*target, constants::#__FLAG_AutoSize, L, T, R, B)
         EndIf
      EndIf
   EndProcedure
   
      Procedure Sync( *target.Structures::_s_WIDGET )
      CurrentMask = 0
      
      If *target And *target\align
         If *target\align\left   : CurrentMask | #Side_Left   : EndIf
         If *target\align\top    : CurrentMask | #Side_Top    : EndIf
         If *target\align\right  : CurrentMask | #Side_Right  : EndIf
         If *target\align\bottom : CurrentMask | #Side_Bottom : EndIf
      EndIf
      
      UpdateUI(#False)
   EndProcedure

   Procedure Events( )
      Protected *this.Structures::_s_POPUP = widgets::EventWidget( )
      
      If widgets::WidgetEvent( ) = constants::#__event_LeftClick
         If widgets::IsContainer( *this )
            ProcedureReturn #PB_Ignore
         EndIf
         
         ; Открытие / закрытие выпадающей панели
         If *this = *button
            If *popup
               If widgets::GetState(*this)
                  widgets::Hide(*popup, #False)
                  widgets::Resize(*popup, widgets::X(*this), widgets::Y(*this) + widgets::Height(*this), widgets::Width(*this), widgets::Width(*this))
               Else
                  widgets::Hide(*popup, #True)
               EndIf
            EndIf
            ProcedureReturn 0
         EndIf
         
         ; Обработка кликов по сетке 3x3
         Select *this
               ; Углы: фиксируют две смежные стороны
            Case LTBUTTON : CurrentMask = #Side_Left | #Side_Top
            Case RTBUTTON : CurrentMask = #Side_Right | #Side_Top
            Case RBBUTTON : CurrentMask = #Side_Right | #Side_Bottom
            Case LBBUTTON : CurrentMask = #Side_Left | #Side_Bottom
               
               ; Стороны: 1-й клик = только эта сторона, 2-й клик = растянуть вдоль всей стороны
            Case LBUTTON
               If CurrentMask = #Side_Left
                  CurrentMask = #Side_Left | #Side_Top | #Side_Bottom
               Else
                  CurrentMask = #Side_Left
               EndIf
               
            Case TBUTTON
               If CurrentMask = #Side_Top
                  CurrentMask = #Side_Top | #Side_Left | #Side_Right
               Else
                  CurrentMask = #Side_Top
               EndIf
               
            Case RBUTTON
               If CurrentMask = #Side_Right
                  CurrentMask = #Side_Right | #Side_Top | #Side_Bottom
               Else
                  CurrentMask = #Side_Right
               EndIf
               
            Case BBUTTON
               If CurrentMask = #Side_Bottom
                  CurrentMask = #Side_Bottom | #Side_Left | #Side_Right
               Else
                  CurrentMask = #Side_Bottom
               EndIf
               
               ; Центр: цикл CENTER -> HORIZONTAL (L&R) -> VERTICAL (T&B) -> FULL
            Case CENTER
               Select CurrentMask
                  Case 0
                     CurrentMask = #Side_Left | #Side_Right  ; Горизонтально
                  Case #Side_Left | #Side_Right
                     CurrentMask = #Side_Top | #Side_Bottom  ; Вертикально
                  Case #Side_Top | #Side_Bottom
                     CurrentMask = #Side_Full                ; На весь родитель
                  Default
                     CurrentMask = 0                         ; По центру (1-й клик)
               EndSelect
               
         EndSelect
         
         UpdateUI(#True)
      EndIf
      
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
      
      ; Создаем кнопки сетки с наглядными символами
      LTBUTTON = widgets::Button(0, 0, size, size, "┌", ToggleFlag, radius)
      TBUTTON  = widgets::Button(0, 0, size, size, "┬", ToggleFlag, radius)
      RTBUTTON = widgets::Button(0, 0, size, size, "┐", ToggleFlag, radius)
      
      LBUTTON  = widgets::Button(0, 0, size, size, "├", ToggleFlag, radius)
      CENTER   = widgets::Button(0, 0, size, size, "┼", ToggleFlag, radius)
      RBUTTON  = widgets::Button(0, 0, size, size, "┤", ToggleFlag, radius)
      
      LBBUTTON = widgets::Button(0, 0, size, size, "└", ToggleFlag, radius)
      BBUTTON  = widgets::Button(0, 0, size, size, "┴", ToggleFlag, radius)
      RBBUTTON = widgets::Button(0, 0, size, size, "┘", ToggleFlag, radius)
      
      Define pad = 4 ; небольшой отступ от краев контейнера
      widgets::SetAlignment( LBUTTON,  constants::#__FLAG_AutoSize, pad, 0, 0, 0 )
      widgets::SetAlignment( TBUTTON,  constants::#__FLAG_AutoSize, 0, pad, 0, 0 )
      widgets::SetAlignment( RBUTTON,  constants::#__FLAG_AutoSize, 0, 0, pad, 0 )
      widgets::SetAlignment( BBUTTON,  constants::#__FLAG_AutoSize, 0, 0, 0, pad )
      widgets::SetAlignment( CENTER,   constants::#__FLAG_center,   0, 0, 0, 0 )
      widgets::SetAlignment( LTBUTTON, constants::#__FLAG_AutoSize, pad, pad, 0, 0 )
      widgets::SetAlignment( RTBUTTON, constants::#__FLAG_AutoSize, 0, pad, pad, 0 )
      widgets::SetAlignment( RBBUTTON, constants::#__FLAG_AutoSize, 0, 0, pad, pad )
      widgets::SetAlignment( LBBUTTON, constants::#__FLAG_AutoSize, pad, 0, 0, pad )
      
      widgets::CloseList()
      
      *button\owner = *popup
      widgets::Bind(*button,  @Events())
      widgets::Bind(LTBUTTON, @Events())
      widgets::Bind(TBUTTON,  @Events())
      widgets::Bind(RTBUTTON, @Events())
      widgets::Bind(LBUTTON,  @Events())
      widgets::Bind(CENTER,   @Events())
      widgets::Bind(RBUTTON,  @Events())
      widgets::Bind(LBBUTTON, @Events())
      widgets::Bind(BBUTTON,  @Events())
      widgets::Bind(RBBUTTON, @Events())
      
      widgets::Hide(*popup, #True)
      widgets::SetData(*popup, *button)
      
      If *parent
         widgets::CloseList()
      EndIf
      
      UpdateUI(#False)
      ProcedureReturn *button
   EndProcedure
EndModule


CompilerIf #PB_Compiler_IsMainFile
   If widgets::Open( #PB_Any, 0, 0, 600, 400, "Buttons on the canvas", #PB_Window_SystemMenu | #PB_Window_ScreenCentered ) 
      
      widgets::Container(10,10,380,380)
      widgets::a_init(widgets::widget())
      widgets::Container(10,10,180,180)
      Define *t = widgets::Button(10,10,80,80, "TEST")
      widgets::CloseList( )
      
      widgets::CloseList( )
      
      Define *a = AnchorBox::Create(widgets::Root( ), 600-200,10,190,30)
      widgets::SetData( *a, *t )
   EndIf
   
   widgets::WaitClose( )
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 220
; FirstLine = 197
; Folding = ------
; EnableXP
; DPIAware