
XIncludeFile "../../widgets.pbi" 

CompilerIf #PB_Compiler_IsMainFile
   EnableExplicit
   UseWidgets( )
   
   Define *Right, *Bottom, *Full
   Define s = 18
   Define i;=5
   Define round ;= s/2
   
   If Open(0, 0, 0, 305+305, 140, "Alignment demo", #PB_Window_SystemMenu |#PB_Window_SizeGadget | #PB_Window_ScreenCentered)
      *Right = Scroll   (120, 0,  s, 120, 30, 100, 30, #PB_ScrollBar_Vertical, round)
      *Bottom = Scroll   (0, 120, 120, s ,0, 300, 50,0, round)
      *Full = Button   (0, 0, 120, 120 ,"btn")
      
;       ; 1 example ok
;       SetAlignment( *Full, #__FLAG_Full  )
;       SetAlignment( *Right,  #__FLAG_Full | #__FLAG_Right )
;       SetAlignment( *Bottom, #__FLAG_Full | #__FLAG_Bottom, 0, 0, -s+i,   0 )
      
      ;  2 example ok
      SetAlignment( *Full, #__FLAG_AutoSize, 1,1,-s,-s  )
      SetAlignment( *Right, #__FLAG_AutoSize, 0, 1, 1, -s+i )
      SetAlignment( *Bottom, #__FLAG_AutoSize, 1, 0, -s+i, 1 )
      
; ;       SetAlignment( *Full, #__FLAG_AutoSize, -s,-s, 1,1  )
; ;       SetAlignment( *Right, #__FLAG_AutoSize, 1, -s+i, 0, 1 )
; ;       SetAlignment( *Bottom, #__FLAG_AutoSize, -s+i, 1, 1, 0 )
;       
;       SetAlignment( *Full, #__FLAG_AutoSize, -s*2,-s, 0,1  )
;       SetAlignment( *Right, #__FLAG_AutoSize, 1, 1, 0, 1 )
;       SetAlignment( *Bottom, #__FLAG_AutoSize, -s+i, 1, 0, 1 )
; 
; ;       ; 3
; ;       SetAlignment( *Full,   #__FLAG_AutoSize, 1, 1, *Right, *Bottom )
; ;       SetAlignment( *Right,  #__FLAG_AutoSize, 0, 1, 1, *Bottom )
; ;       SetAlignment( *Bottom, #__FLAG_AutoSize, 1, 0, *Right, 1 )
; ;       
      SetState (*Right,  50)
      SetState (*Bottom, 100)
   EndIf
   
   WaitClose( )
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 39
; FirstLine = 25
; Folding = -
; EnableXP
; DPIAware