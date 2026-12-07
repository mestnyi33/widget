;-\\ WINDOWS OS ; #GCLP_HCURSOR = -12 : SetClassLongPtr_(hWnd, #GCLP_HCURSOR, hCursor)
CompilerIf #PB_Compiler_IsMainFile
   XIncludeFile "../../../constants.pbi"
CompilerEndIf

XIncludeFile "../events.pbi"

Module Events
   #WM_DPICHANGED = $02E0
   
   Global hHook.i
   Global HookRefCount.i
   
   Procedure.w HIWORD(Value.L)
      ProcedureReturn (((Value) >> 16) & $FFFF)
   EndProcedure
   
   Procedure.w LOWORD(Value)
      ProcedureReturn ((Value) & $FFFF)
   EndProcedure
   
   Procedure.i KeyboardHook( nCode.l, wParam.i, lParam.i )
      If nCode = #HC_ACTION And wParam = #VK_TAB
         Protected hFocus.i = GetFocus_( )
         If hFocus And GetProp_( hFocus, "sysProc" )
            If ( lParam & $80000000 ) = 0
               SendMessage_( hFocus, #WM_KEYDOWN, wParam, lParam )
            EndIf
            ProcedureReturn 1
         EndIf
      EndIf
      ProcedureReturn CallNextHookEx_( hHook, nCode, wParam, lParam )
   EndProcedure

   ; Callback для перехвата смены DPI
   Procedure WindowCallback(hWnd, uMsg, wParam, lParam)
      Select uMsg
         Case #WM_DPICHANGED
            Debug "DPI изменился!"
      EndSelect
      ProcedureReturn #PB_ProcessPureBasicEvents
   EndProcedure
   
   Procedure CallbackHandler(hWnd, uMsg, wParam, lParam) 
      Protected Gadget = GetProp_( hWnd, "PB_ID" )
      Protected sysProc = GetProp_(hWnd, "sysProc")
      Protected eventtype = GetProp_(hWnd, "sysProcType")
      Protected *callBack = GetProp_(hWnd, "sysProc" + Str(eventtype))
      
      Select uMsg
         Case #WM_DPICHANGED
            Debug "gadget DPI изменился!"
            
         Case #WM_NCDESTROY 
            Debug "gadget DESTROY " + Gadget
            
            ; Возвращаем штатную оконную процедуру и очищаем все наши свойства
            SetWindowLongPtr_(hWnd, #GWLP_WNDPROC, sysProc)
            RemoveProp_(hWnd, "sysProc")
            RemoveProp_(hWnd, "sysProcType")
            RemoveProp_(hWnd, "sysProc" + Str(eventtype))
            
            ; Уменьшаем счётчик активных гаджетов и снимаем хук только на последнем
            If HookRefCount = 1 And hHook
               Debug "DESTROY " + hHook
               UnhookWindowsHookEx_( hHook )
               hHook = 0
            EndIf
            HookRefCount - 1
   
         Case #WM_MOUSEHWHEEL 
            CallFunctionFast( *callBack, Gadget, constants::#PB_EventType_MouseWheelX, - HIWORD(wparam) )
            ProcedureReturn 0
            
         Case #WM_MOUSEWHEEL 
            CallFunctionFast( *callBack, Gadget, constants::#PB_EventType_MouseWheelY, HIWORD(wparam) )
            ProcedureReturn 0
            
             ;             
            ;          Case #WM_LBUTTONDOWN : move = 0
            ;          Case #WM_LBUTTONUP : move = 0
            ;          Case #WM_MOUSEFIRST
            ;             Protected Track.TRACKMOUSEEVENT
            ;             Track\cbSize = SizeOf(Track)
            ;             Track\dwFlags = #TME_HOVER|#TME_LEAVE
            ;             Track\hwndTrack = hWnd
            ;             Track\dwHoverTime = 1
            ;             TrackMouseEvent_(@TRACK)
            ;             
            ;             ; Case #WM_MOUSEMOVE
            ;             If move
            ;                CallFunctionFast( *callBack,  gadget, #PB_EventType_MouseMove )
            ;                ProcedureReturn 0
            ;             Else
            ;                move = 1
            ;             EndIf
            ;             
      EndSelect
      
      ProcedureReturn CallWindowProc_(sysProc, hWnd, uMsg, wParam, lParam)
   EndProcedure 
   
   Procedure SetCallBack( Gadget, *callBack, eventtype = #PB_All )
      Protected hWnd = GadgetID( Gadget )
      Protected sysProc = SetWindowLongPtr_(hWnd, #GWL_WNDPROC, @CallbackHandler())
      SetProp_(hWnd, "sysProc", sysProc)
      SetProp_(hWnd, "sysProcType", eventtype)
      SetProp_(hWnd, "sysProc" + Str(eventtype), *callBack)
      
      ; Увеличиваем счётчик и ставим хук при привязке первого гаджета
      HookRefCount + 1
      If Not hHook
         SetWindowCallback(@WindowCallback())
         hHook = SetWindowsHookEx_( #WH_KEYBOARD, @KeyboardHook( ), 0, GetCurrentThreadId_( ) )
      EndIf
   EndProcedure
EndModule

; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 110
; FirstLine = 94
; Folding = ---
; EnableXP