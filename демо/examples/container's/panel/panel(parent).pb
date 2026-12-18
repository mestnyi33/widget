IncludePath "../../../../"
CompilerIf #PB_Compiler_OS = #PB_OS_Windows
   XIncludeFile "include/os/id.pbi"
   XIncludeFile "include/os/win/ClipGadgets.pbi"
CompilerEndIf
XIncludeFile "widgets.pbi"

CompilerIf #PB_Compiler_IsMainFile
   EnableExplicit
   UseWidgets( )
   
   Global i, X = 220, Panel, butt1, butt2
   Global._s_WIDGET *root, *panel, *butt0, *butt1, *butt2
   
   If Open( #PB_Any, 0, 0, X+170, 170, "", #PB_Window_SystemMenu | #PB_Window_ScreenCentered )
      ;\\
      Panel = PanelGadget(#PB_Any, 10, 65, 160,95 ) 
      For i = 0 To 5 
         AddGadgetItem( Panel, i, Hex(i) ) 
         If i
            ButtonGadget(#PB_Any, 10,5,80,35, "_"+Str(i) )
         EndIf
      Next 
      CloseGadgetList( )
      ;
      OpenGadgetList( Panel, 0 )
      ButtonGadget(#PB_Any, 20,25,80,35, "_0" ) 
      CloseGadgetList( )
      ;
      butt1 = ButtonGadget(#PB_Any, 10,5,80,25, "*butt1" ) 
      butt2 = ButtonGadget(#PB_Any, 10,35,80,25, "*butt2" ) 
      ;
      SetGadgetState( Panel, 2 )
      
      ;\\
      *root = Root()
      ;     ;*root = Window( x, 0, 160,170-10, "") :x = 0
      ;     *root = Container( x, 0, 160,170-10) :x = 0
      
      *panel = Panel( X, 65, 160,95 ) 
      For i = 0 To 5 
         AddItem( *panel, i, Hex(i) ) 
         If i
            Button( 10,5,80,35, "_"+Str(i) )  : SetClass(widget( ), "btn"+Str(i) ) 
         EndIf
      Next 
      CloseList( )
      
;           OpenList( *panel, 0 )
;           Button( 20,25,80,35, "_0" ) : SetClass(widget( ), "btn"+Str(0) )  
;           CloseList( )
      
       *butt0 = Button( 20,25,80,35, "_0" ) : SetClass(widget( ), "btn"+Str(0) ) 
       Debug " reparent "
       SetParent( *butt0, *panel, 0 )
      
      ;
      *butt1 = Button( X,5,80,25, "*butt1" ) 
      *butt2 = Button( X,35,80,25, "*butt2" ) 
      
      If *panel
         SetState( *panel, 2 )
      EndIf
      
      Debug "----panel all childrens-----"
      If StartEnum( *panel )
         Debug widget( )\txt\str
         
         StopEnum( *panel)
      EndIf
      
      Define line.s
      Debug "---->>"
       If StartEnum(Root())
       line = "  ";+ widget(  )\class +" "
         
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
      
      
      Debug ""+*panel\FirstWidget( )\class +" <<<< "+ *panel\class +" >>>> "+ *panel\lastWidget( )\class
      
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
         ClipGadgets( UseGadgetList(0) )
      CompilerEndIf
      Repeat: Until WaitWindowEvent() = #PB_Event_CloseWindow
   EndIf   
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 92
; FirstLine = 82
; Folding = --
; EnableXP
; DPIAware