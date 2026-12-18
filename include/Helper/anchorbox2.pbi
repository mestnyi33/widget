CompilerIf #PB_Compiler_IsMainFile
  XIncludeFile "../../widgets.pbi"
CompilerEndIf

DeclareModule AnchorBox
  EnableExplicit
  Declare Create(*parent, X, Y, Width, Height)
EndDeclareModule

Module AnchorBox
  Enumeration
    #Btn_LT : #Btn_T : #Btn_RT
    #Btn_L  : #Btn_C : #Btn_R
    #Btn_LB : #Btn_B : #Btn_RB
    #Btn_Count
  EndEnumeration

  Structure _s_AnchorData
    *panel.Structures::_s_widget
    btn.i[#Btn_Count]
  EndStructure

  Global size = 16
  Global radius = 7
  
    Procedure _SyncAutoButtons(*data._s_AnchorData, clickedIdx)
    Protected l = widgets::GetState(*data\btn[#Btn_L])
    Protected r = widgets::GetState(*data\btn[#Btn_R])
    Protected t = widgets::GetState(*data\btn[#Btn_T])
    Protected b = widgets::GetState(*data\btn[#Btn_B])

    ; 1. Авто-заполнение углов между двумя соседними сторонами
    If l And t : widgets::SetState(*data\btn[#Btn_LT], 1) : EndIf
    If r And t : widgets::SetState(*data\btn[#Btn_RT], 1) : EndIf
    If l And b : widgets::SetState(*data\btn[#Btn_LB], 1) : EndIf
    If r And b : widgets::SetState(*data\btn[#Btn_RB], 1) : EndIf

    ; 2. Авто-заполнение центра при противоположных сторонах
    If (l And r) Or (t And b)
      widgets::SetState(*data\btn[#Btn_C], 1)
    ElseIf clickedIdx <> #Btn_C
      widgets::SetState(*data\btn[#Btn_C], 0)
    EndIf
  EndProcedure

  Procedure SyncAutoButtons(*data._s_AnchorData, clickedIdx)
    Protected lt = widgets::GetState(*data\btn[#Btn_LT])
    Protected t  = widgets::GetState(*data\btn[#Btn_T])
    Protected rt = widgets::GetState(*data\btn[#Btn_RT])
    Protected l  = widgets::GetState(*data\btn[#Btn_L])
    Protected r  = widgets::GetState(*data\btn[#Btn_R])
    Protected lb = widgets::GetState(*data\btn[#Btn_LB])
    Protected b  = widgets::GetState(*data\btn[#Btn_B])
    Protected rb = widgets::GetState(*data\btn[#Btn_RB])

    ; 1. Две крайние по периметру зажигают середину между ними
    If lt And rt : t = 1 : widgets::SetState(*data\btn[#Btn_T], 1) : EndIf
    If lb And rb : b = 1 : widgets::SetState(*data\btn[#Btn_B], 1) : EndIf
    If lt And lb : l = 1 : widgets::SetState(*data\btn[#Btn_L], 1) : EndIf
    If rt And rb : r = 1 : widgets::SetState(*data\btn[#Btn_R], 1) : EndIf

    ; 2. Две смежные стороны зажигают угол между ними
    If l And t : lt = 1 : widgets::SetState(*data\btn[#Btn_LT], 1) : EndIf
    If r And t : rt = 1 : widgets::SetState(*data\btn[#Btn_RT], 1) : EndIf
    If l And b : lb = 1 : widgets::SetState(*data\btn[#Btn_LB], 1) : EndIf
    If r And b : rb = 1 : widgets::SetState(*data\btn[#Btn_RB], 1) : EndIf

    ; 3. Любые две противоположные через центр (горизонталь, вертикаль или диагональ) зажигают центр
    If (l And r) Or (t And b) Or (lt And rb) Or (rt And lb)
      widgets::SetState(*data\btn[#Btn_C], 1)
    ElseIf clickedIdx <> #Btn_C
      widgets::SetState(*data\btn[#Btn_C], 0)
    EndIf
  EndProcedure

  Procedure UpdateAlign(*mainBtn, *data._s_AnchorData)
    Protected l  = widgets::GetState(*data\btn[#Btn_L])
    Protected t  = widgets::GetState(*data\btn[#Btn_T])
    Protected r  = widgets::GetState(*data\btn[#Btn_R])
    Protected b  = widgets::GetState(*data\btn[#Btn_B])
    Protected c  = widgets::GetState(*data\btn[#Btn_C])
    Protected lt = widgets::GetState(*data\btn[#Btn_LT])
    Protected rt = widgets::GetState(*data\btn[#Btn_RT])
    Protected lb = widgets::GetState(*data\btn[#Btn_LB])
    Protected rb = widgets::GetState(*data\btn[#Btn_RB])
    Protected text$ = "CUSTOM"

    If l And t And r And b And c
       text$ = "FULL"
    ElseIf l And r And c And Not (t Or b Or lt Or rt Or lb Or rb)
       text$ = "HORIZONTAL" ; или "LEFT&RIGHT"
    ElseIf t And b And c And Not (l Or r Or lt Or rt Or lb Or rb)
       text$ = "VERTICAL"   ; или "TOP&BOTTOM"
    ElseIf c And Not (l Or t Or r Or b Or lt Or rt Or lb Or rb)
      text$ = "CENTER"
    ElseIf l And lt And lb And Not (r Or t Or b Or rt Or rb)
      text$ = "FULLLEFT"
    ElseIf r And rt And rb And Not (l Or t Or b Or lt Or lb)
      text$ = "FULLRIGHT"
    ElseIf t And lt And rt And Not (l Or r Or b Or lb Or rb)
      text$ = "FULLTOP"
    ElseIf b And lb And rb And Not (l Or r Or t Or lt Or rt)
      text$ = "FULLBOTTOM"
    ElseIf l And Not (t Or r Or b Or lt Or rt Or lb Or rb)
      text$ = "LEFT"
    ElseIf t And Not (l Or r Or b Or lt Or rt Or lb Or rb)
      text$ = "TOP"
    ElseIf r And Not (l Or t Or b Or lt Or rt Or lb Or rb)
      text$ = "RIGHT"
    ElseIf b And Not (l Or t Or r Or lt Or rt Or lb Or rb)
      text$ = "BOTTOM"
    ElseIf (lt And Not (l Or t Or r Or b Or rt Or lb Or rb)) Or (lt And l And t And Not (r Or b Or rt Or lb Or rb))
      text$ = "LEFT&TOP"
    ElseIf (lb And Not (l Or t Or r Or b Or lt Or rt Or rb)) Or (lb And l And b And Not (r Or t Or rt Or lt Or rb))
      text$ = "LEFT&BOTTOM"
    ElseIf (rt And Not (l Or t Or r Or b Or lt Or lb Or rb)) Or (rt And r And t And Not (l Or b Or lt Or lb Or rb))
      text$ = "RIGHT&TOP"
    ElseIf (rb And Not (l Or t Or r Or b Or lt Or rt Or lb)) Or (rb And r And b And Not (l Or t Or lt Or rt Or lb))
      text$ = "RIGHT&BOTTOM"
    ElseIf Not (l Or t Or r Or b Or c Or lt Or rt Or lb Or rb)
      text$ = "NONE"
    EndIf

    widgets::SetText(*mainBtn, text$)

    Protected *target = widgets::a_focused()
    If *target
      Select text$
        Case "LEFT"         : widgets::SetAlignment(*target, 0, 1, 0, 0, 0)
        Case "TOP"          : widgets::SetAlignment(*target, 0, 0, 1, 0, 0)
        Case "RIGHT"        : widgets::SetAlignment(*target, 0, 0, 0, 1, 0)
        Case "BOTTOM"       : widgets::SetAlignment(*target, 0, 0, 0, 0, 1)
        Case "LEFT&TOP"     : widgets::SetAlignment(*target, 0, 1, 1, 0, 0)
        Case "LEFT&BOTTOM"  : widgets::SetAlignment(*target, 0, 1, 0, 0, 1)
        Case "RIGHT&TOP"    : widgets::SetAlignment(*target, 0, 0, 1, 1, 0)
        Case "RIGHT&BOTTOM" : widgets::SetAlignment(*target, 0, 0, 0, 1, 1)
      EndSelect
    EndIf
  EndProcedure

  Procedure SetAllButtons(*data._s_AnchorData, state)
    Protected i
    For i = 0 To #Btn_Count - 1
      widgets::SetState(*data\btn[i], state)
    Next
  EndProcedure

  Procedure HasPerimeterSelected(*data._s_AnchorData)
    Protected i
    For i = 0 To #Btn_Count - 1
      If i <> #Btn_C And widgets::GetState(*data\btn[i])
        ProcedureReturn #True
      EndIf
    Next
    ProcedureReturn #False
  EndProcedure

  Procedure SelectRingNeighbors(*data._s_AnchorData, clickedIdx)
    If clickedIdx = #Btn_C
      SetAllButtons(*data, 1)
      ProcedureReturn
    EndIf

    Protected Dim ring(7)
    ring(0) = #Btn_LT : ring(1) = #Btn_T : ring(2) = #Btn_RT : ring(3) = #Btn_R
    ring(4) = #Btn_RB : ring(5) = #Btn_B : ring(6) = #Btn_LB : ring(7) = #Btn_L

    Protected i, pos = -1
    For i = 0 To 7
      If ring(i) = clickedIdx
        pos = i
        Break
      EndIf
    Next

    If pos <> -1
      SetAllButtons(*data, 0)
      widgets::SetState(*data\btn[ring((pos + 7) % 8)], 1)
      widgets::SetState(*data\btn[ring(pos)],           1)
      widgets::SetState(*data\btn[ring((pos + 1) % 8)], 1)
    EndIf
  EndProcedure
  
    Procedure SyncCenter(*data._s_AnchorData, clickedIdx)
    Protected l = widgets::GetState(*data\btn[#Btn_L])
    Protected r = widgets::GetState(*data\btn[#Btn_R])
    Protected t = widgets::GetState(*data\btn[#Btn_T])
    Protected b = widgets::GetState(*data\btn[#Btn_B])

    If (l And r) Or (t And b)
      widgets::SetState(*data\btn[#Btn_C], 1)
    ElseIf clickedIdx <> #Btn_C
      ; Если нажали не сам центр, а противоположных пар нет — гасим центр
      widgets::SetState(*data\btn[#Btn_C], 0)
    EndIf
  EndProcedure

  Procedure Events()
    Protected *this.Structures::_s_widget = widgets::EventWidget()
    If widgets::IsContainer(*this)
      ProcedureReturn #PB_Ignore
    EndIf

    If widgets::WidgetEvent() <> constants::#__event_LeftClick
      ProcedureReturn #PB_Ignore
    EndIf

    Protected *data._s_AnchorData = widgets::GetData(*this)
    If Not *data : ProcedureReturn #PB_Ignore : EndIf

    ; 1. Клик по главной кнопке открытия/закрытия панели
    If *data\panel And widgets::GetData(*data\panel) = *this
      If widgets::GetState(*this)
        widgets::Hide(*data\panel, #False)
        widgets::Resize(*data\panel, widgets::X(*this), widgets::Y(*this) + widgets::Height(*this), size * 8, size * 8)
      Else
        widgets::Hide(*data\panel, #True)
      EndIf
      ProcedureReturn
    EndIf

    ; 2. Клик по одной из 9 кнопок внутри панели
    Protected *mainBtn = widgets::GetData(*data\panel)
    Protected i, clickedIdx = -1
    For i = 0 To #Btn_Count - 1
      If *data\btn[i] = *this
        clickedIdx = i
        Break
      EndIf
    Next

        If clickedIdx <> -1
      Select widgets::MouseClick()
        Case 1
          If clickedIdx = #Btn_C And HasPerimeterSelected(*data)
            SetAllButtons(*data, 0)
          EndIf

        Case 2
          SelectRingNeighbors(*data, clickedIdx)
      EndSelect

            SyncAutoButtons(*data, clickedIdx)
      UpdateAlign(*mainBtn, *data)


      ProcedureReturn #PB_Ignore
    EndIf

  EndProcedure

  Procedure Create(*parent, X, Y, Width, Height)
    Protected Flag = constants::#__flag_NoFocus
    Protected pos = -radius
    Protected *data._s_AnchorData = AllocateStructure(_s_AnchorData)
    Protected i

    If *parent
      widgets::OpenList(*parent)
    EndIf

    Protected *button = widgets::Button(X, Y, Width, Height, "LEFT&TOP", Flag | #PB_Button_Toggle)
    *data\panel = widgets::Container(0, 0, size * 8, size * 8, Flag)
    widgets::SetBackgroundColor(*data\panel, $A3E9ED)

    For i = 0 To #Btn_Count - 1
      *data\btn[i] = widgets::Button(0, 0, size, size, "", Flag | #PB_Button_Toggle, radius)
      widgets::SetData(*data\btn[i], *data)
      widgets::Bind(*data\btn[i], @Events())
    Next

    widgets::SetAlignment(*data\btn[#Btn_LT], constants::#__FLAG_AutoSize, pos, pos, 0,   0)
    widgets::SetAlignment(*data\btn[#Btn_T],  constants::#__FLAG_AutoSize, 0,   pos, 0,   0)
    widgets::SetAlignment(*data\btn[#Btn_RT], constants::#__FLAG_AutoSize, 0,   pos, pos, 0)
    widgets::SetAlignment(*data\btn[#Btn_L],  constants::#__FLAG_AutoSize, pos, 0,   0,   0)
    widgets::SetAlignment(*data\btn[#Btn_C],  constants::#__FLAG_center,   0,   0,   0,   0)
    widgets::SetAlignment(*data\btn[#Btn_R],  constants::#__FLAG_AutoSize, 0,   0,   pos, 0)
    widgets::SetAlignment(*data\btn[#Btn_LB], constants::#__FLAG_AutoSize, pos, 0,   0,   pos)
    widgets::SetAlignment(*data\btn[#Btn_B],  constants::#__FLAG_AutoSize, 0,   0,   0,   pos)
    widgets::SetAlignment(*data\btn[#Btn_RB], constants::#__FLAG_AutoSize, 0,   0,   pos, pos)

    widgets::SetState(*data\btn[#Btn_LT], 1)

    widgets::SetData(*button, *data)
    widgets::SetData(*data\panel, *button)
    widgets::Bind(*button, @Events())
    widgets::Hide(*data\panel, #True)

    If *parent
      widgets::CloseList()
    EndIf

    ProcedureReturn *button
  EndProcedure
EndModule

CompilerIf #PB_Compiler_IsMainFile
  If widgets::Open(#PB_Any, 0, 0, 222 + 222, 205 + 70 + 100, "Buttons on the canvas", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
    widgets::Tree(50, 50, 300, 200)
    AnchorBox::Create(widgets::widget(), 30, 30, 250, 30)
  EndIf
  widgets::WaitClose()
CompilerEndIf

; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 279
; FirstLine = 256
; Folding = ---------
; EnableXP
; DPIAware
; DisableDebugger