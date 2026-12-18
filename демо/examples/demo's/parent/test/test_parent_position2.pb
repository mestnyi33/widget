
XIncludeFile "../../../../../widgets.pbi" 

CompilerIf #PB_Compiler_IsMainFile
   
   EnableExplicit
   UseWidgets( )
   
   Global  pos_x = 10
   Global._S_widget *PARENT, *CHILD1, *CHILD2
   
   UsePNGImageDecoder()
   
   If Not LoadImage(0, #PB_Compiler_Home + "examples/sources/Data/Background.bmp")
      End
   EndIf
   
   If Not LoadImage(1, #PB_Compiler_Home + "examples/sources/Data/ToolBar/Paste.png")
      End
   EndIf
   
    Procedure Show_DEBUG( )
      Define line.s
      ;\\
      Debug "---->>"
         If StartEnum(Root())
         ;Debug widget(  )\class
         line = "  "
         
         If widget(  )\BeforeWidget( )
            line + widget(  )\BeforeWidget( )\class +" <<  "    ;  +"_"+widgets( )\BeforeWidget( )\text\string
         Else
            line + "-------- <<  " 
         EndIf
         
         line + widget(  )\class ; widget(  )\text\string
         
         If widget(  )\AfterWidget( )
            line +"  >> "+ widget(  )\AfterWidget( )\class ;+"_"+widgets( )\AfterWidget( )\text\string
         Else
            line + "  >> --------" 
         EndIf
         
         Debug line
    StopEnum(Root())
    EndIf
      Debug "<<----"
   EndProcedure
   
   If Open(10, 0, 0, 220, 620, "demo set  new parent", #PB_Window_SystemMenu | #PB_Window_ScreenCentered )
      ;Button(10,10,80,20,"((0>>))") : SetClass(widget(), "((0>>))") 
      *CHILD1 = Button(10,10,80,20,"((1>>))") : SetClass(widget(), "((1>>))") 
      *CHILD2 = Button(10,30,80,20,"((2>>))") : SetClass(widget(), "((2>>))") 
      
      Show_DEBUG()
      
;       ;\\ test 1 ok
;       *PARENT = Container( 10, 60, 150, 150)
;       SetParent( *CHILD1, *PARENT )
;       SetParent( *CHILD2, *PARENT )
      
      ;\\ test 2
     *PARENT = Splitter( 10, 60, 150, 150, *CHILD1, *CHILD2 )
      
      Debug ""+*PARENT\FirstWidget( )\class
      Debug ""+*PARENT\LastWidget( )\class
      
      Show_DEBUG()
      
      
      WaitClose()
   EndIf
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 26
; FirstLine = 11
; Folding = --
; EnableXP
; DPIAware