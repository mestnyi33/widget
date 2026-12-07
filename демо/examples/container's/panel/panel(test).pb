
XIncludeFile "../../../../widgets.pbi"

;- example 1
CompilerIf #PB_Compiler_IsMainFile 
   EnableExplicit
   UseWidgets( )
   
   Global i = 0
   Global._s_widget *PANEL_0, *PANEL_1
   Global img = (LoadImage(#PB_Any, #PB_Compiler_Home + "examples/sources/Data/ToolBar/Open.png"))
   
   If DesktopResolutionX() > 1
      ResizeImage(img, DesktopScaledX(ImageWidth(img)),DesktopScaledY(ImageHeight(img)))
   EndIf
   
   If Open( 3, 0, 0, 750, 300, "Panel add childrens hide state", #PB_Window_SystemMenu | #PB_Window_ScreenCentered )
      SetColor(Root(), #PB_Gadget_BackColor, $FFE8E8E6)
      
      *PANEL_1 = Panel( 30, 30, 340, 240);, #__flag_Vertical )
      BarPosition( *PANEL_1\tabbar, 1, 100 )
      
      ;\\
      AddItem( *PANEL_1, 0, "*PANEL_0 - 1", img )
      Button( 10,10,80,30,"Button1" )
      
      ;\\
      AddItem( *PANEL_1, 0, "*PANEL_0 - 2", img )
      Button( 10,60,80,30,"Button2" )
      
      ;\\
      AddItem( *PANEL_1, 0, "*PANEL_0 - 3", img )
      Button( 10,135,80,30,"Button3" )
      
      
      Debug "=== 1. БРАТЬЯ ПО next[2] (от *PANEL_1\first) ==="
      Define *dbg._s_WIDGET = *PANEL_1\first
      While *dbg
         Debug "  " + *dbg\text\string + " | tabindex=" + *dbg\tabindex + " | hidden=" + Bool(*dbg\mask & #__MASK_Hidden)
         *dbg = *dbg\next[2]
      Wend
      
      Debug "=== 2. АБСОЛЮТНЫЙ Z-ORDER ПО next[0] ==="
      *dbg = *PANEL_1\next[0]
      While *dbg And *dbg\level > *PANEL_1\level
         Debug "  " + *dbg\class + " (" + *dbg\text\string + ") | tabindex=" + *dbg\tabindex + " | level=" + *dbg\level + " | hidden=" + Bool(*dbg\mask & #__MASK_Hidden)
         *dbg = *dbg\next[0]
      Wend
      
      Debug "=== 3. ВИДИМЫЙ Z-ORDER ПО next[1] (от *PANEL_1) ==="
      *dbg = *PANEL_1\next[1]
      While *dbg And *dbg\level > *PANEL_1\level
         Debug "  " + *dbg\class + " (" + *dbg\text\string + ") | tabindex=" + *dbg\tabindex + " | hidden=" + Bool(*dbg\mask & #__MASK_Hidden)
         *dbg = *dbg\next[1]
      Wend
      
      WaitClose( )
   EndIf   
CompilerEndIf

; example 2
CompilerIf #PB_Compiler_IsMainFile= 99
   EnableExplicit
   UseWidgets( )
   
   Global i = 0
   Global._s_widget *PANEL_1, *PANEL_2
   
   If Open( 3, 0, 0, 400, 300, "Panel add childrens hide state", #PB_Window_SystemMenu | #PB_Window_ScreenCentered )
      
      *PANEL_1 = Panel( 30, 30, 340, 240 )
      
      For i=0 To 3
         AddItem( *PANEL_1, i, "item_"+Str(i) )
         Button( 10,10*i,80,30,"Button_"+Str(i)  )
      Next
      
      Debug "items count "+CountItems( *PANEL_1 )
      
      WaitClose( )
   EndIf   
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 52
; FirstLine = 38
; Folding = -
; EnableXP
; DPIAware