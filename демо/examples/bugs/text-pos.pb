
IncludePath "../../../"
XIncludeFile "widgets.pbi"


;- EXAMPLE
CompilerIf #PB_Compiler_IsMainFile
   UseWidgets( )
   EnableExplicit
   test_draw_area = 1
   
   Global Window, i, i1, i2
   
   Window = GetCanvasWindow( Open( 5, 70, 70, 200, 200, #PB_Compiler_Procedure+"(auto-alignment)", #PB_Window_SizeGadget ))
   
   For i=0 To 9
      Button(0, 0, 20, 20, Str(i))  
   Next
   For i1=i To i+9
      Button(0, 20, 20, 20, Str(i1))  
   Next
   
   For i = 0 To 9
      If i = 0
         SetAlignment(ID(i), #__FLAG_auto, 1, 1, 0, 0)
      Else
         SetAlignment(ID(i), #__FLAG_auto, -(i * 20), 1, 0, 0)
      EndIf
   Next
   
   For i1 = i To i + 9
      If i1 = 10
         SetAlignment(ID(i1), #__FLAG_auto, 1, -20, 0, 0)
      Else
         SetAlignment(ID(i1), #__FLAG_auto, -((i1 - 10) * 20), -20, 0, 0)
      EndIf
   Next

   
   Repaint( )
   ResizeWindow(Window, #PB_Ignore, #PB_Ignore, 600,#PB_Ignore) ;460,360)
   
   Debug "scroll "+Root()\scroll_x() +" "+ Root()\scroll_y() +" "+ Root()\scroll_width() +" "+ Root()\scroll_height() 
   WaitClose( )
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 23
; FirstLine = 13
; Folding = -
; EnableXP
; DPIAware