Structure _s_LINE
   type$
   pos.i
   len.i
   String.s
   
   ; id$
   func$
   arg$
EndStructure
Structure _s_PARSER
   *parent
   *parentWindow
   List *line._s_LINE( )
EndStructure

Global *PARSER._s_PARSER = AllocateStructure( _s_PARSER )

Procedure ResetParser(*MDI)
   ;MakeLine( *MDI, "", "" )
         
   If *PARSER
      ; 1. Освобождаем память каждой структуры _s_LINE
      ForEach *PARSER\Line()
         If *PARSER\Line()
            FreeStructure(*PARSER\Line())
         EndIf
      Next
      
      ; 2. Очищаем сам список указателей
      ClearList(*PARSER\Line())
      
      ; 3. Сбрасываем родительские указатели
      *PARSER\parent = *MDI
      *PARSER\parentWindow = #Null
   EndIf
EndProcedure

; Создание нового парсера с привязкой к *mdi
Procedure.i AddParser(*MDI)
   Protected *p._s_PARSER = AllocateStructure(_s_PARSER)
   If *p
      *p\parent = *MDI
      *p\parentWindow = #Null
   EndIf
   ProcedureReturn *p
EndProcedure

; Полное удаление парсера из памяти (когда вкладка или дизайнер закрываются)
Procedure FreeParser(*p._s_PARSER)
   If *p
      ForEach *p\Line()
         If *p\Line()
            FreeStructure(*p\Line())
         EndIf
      Next
      FreeStructure(*p)
   EndIf
EndProcedure

Procedure.i AddParserLine(*p._s_PARSER, string$, func$ = "", arg$ = "", type$ = "")
   Protected *line._s_LINE
   If *p
      LastElement(*p\Line())
      If AddElement(*p\Line())
         *line = AllocateStructure(_s_LINE)
         If *line
            *line\String = string$
            *line\func$  = func$
            *line\arg$   = arg$
            *line\type$  = type$
            *p\Line()    = *line
         Else
            ; Если память не выделилась — удаляем пустую ячейку из списка
            DeleteElement(*p\Line())
         EndIf
      EndIf
   EndIf
   ProcedureReturn *line
EndProcedure

; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 34
; FirstLine = 10
; Folding = ---
; EnableXP
; DPIAware