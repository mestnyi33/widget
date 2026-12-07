XIncludeFile "../../../demo.pb"

CompilerIf #PB_Compiler_IsMainFile
   ClearDebugOutput()
   Debug " ---disable root widgets--- "
   Define._s_WIDGET *e
   If StartNext( *e, Root( ), 0 )
      Debug "      "+*e\class
      Disable( *e, 1)
      StopNext( *e )
   EndIf
   
   WaitClose( )
CompilerEndIf

; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 6
; Folding = -
; EnableXP