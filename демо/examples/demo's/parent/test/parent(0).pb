XIncludeFile "../../../../../widgets.pbi" 
UseWidgets( )

Global i, *w, *p1,*p2, *ch, *b, *bb._s_widget

Procedure events_widgets( )
  Select WidgetEvent( )
    Case #__Event_LeftClick
      If *b = EventWidget( )
        If i 
          SetParent(*w, *p2)
        Else
          SetParent(*w, *p1)
        EndIf
        
        Debug ""+GetParent(*w) +" "+ *w +" "+ GetParent(*ch) +" "+  Y(*ch) +" "+  Y(*ch, 3)
        
        i!1
      EndIf
  EndSelect
EndProcedure

; Shows possible flags of ButtonGadget in action...
If Open(0, 0, 0, 222, 470, "ButtonGadgets", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
  
  SetData(Root( ), 1 )
  *p2 = Container(10, 10, 200, 200) : SetData(*p2, 2 )
  CloseList()
  
  *p1 = Container(20, 180, 200, 200) : SetData(*p1, 3 )
  *bb = Button(-15, 10, 100, 50, "butt" ) : SetData(*bb, 4) 
      *w = Container(10, 20, 100, 100) : SetData(*w, 5 )
        SetData(Container(10, 10, 100, 100), 6 )
           *ch = Button(-25, 10, 100, 20, "Button")  : SetData(*ch, 7 )
        CloseList()
      CloseList()
  CloseList()
  
  
  *b=Button(10,430, 200, 30, "change parent", #PB_Button_Toggle) : SetData(*b, 8) 
  
  i = 1
  
  ;   
  Define parent.s = "  "
  Define first.s = "  "
  Define before.s = "  "
  Define after.s = "  "
  Define last.s = "  "
  Define parentlast.s = "  "
  Define parentfirst.s = "  "
  
  ;ChangeCurrentRoot( Root( )\canvas\address )
  Debug "after " + *bb\AfterWidget( )
  
  Debug ""
   If StartEnum(Root())
      If widget(  )\parent
      If widget(  )\BeforeWidget( )
        before = Str( widget(  )\BeforeWidget( )\data )
      EndIf
      If widget(  )\AfterWidget( )
        after = Str( widget(  )\AfterWidget( )\data )
      Else
        after = "  "
      EndIf
      
      If widget(  )\LastWidget( )
        last = Str( widget(  )\LastWidget( )\data )
      Else
        last = "  "
      EndIf
      
      parent = Str( widget(  )\parent\data )
      If widget(  )\parent\FirstWidget( )
        parentfirst = Str( widget(  )\parent\FirstWidget( )\data )
      EndIf
      If widget(  )\parent\LastWidget( )
        parentlast = Str( widget(  )\parent\LastWidget( )\data )
      EndIf
    
    If widget(  )\FirstWidget( )
      first = Str( widget(  )\FirstWidget( )\data )
    EndIf
    
    Debug  " "+ parentfirst +" ||<< "+ first + " |<< " + before +" << "+ widget(  )\data +" >> "+ after +" >>| "+ last +" >>|| "+ parentlast +" - "+ Root()\data +" - "+ parent
     Else
      Debug " "+ widget(  )\data +" - "+ widget(  )\x +" "+ widget(  )\width
    EndIf
     
    StopEnum(Root())
    EndIf
  
  
  SetParent(*w, *p2)
   SetParent(*w, *p1)
  
  ;   
  Define parent.s = "  "
  Define first.s = "  "
  Define before.s = "  "
  Define after.s = "  "
  Define last.s = "  "
  Define parentlast.s = "  "
  Define parentfirst.s = "  "
  
 ; ChangeCurrentRoot( Root( )\canvas\address )
  Debug "after " + *bb\AfterWidget( )
  
  Debug ""
 If StartEnum(Root())
 If widget(  )\parent
      If widget(  )\BeforeWidget( )
        before = Str( widget(  )\BeforeWidget( )\data )
      EndIf
      If widget(  )\AfterWidget( )
        after = Str( widget(  )\AfterWidget( )\data )
      Else
        after = "  "
      EndIf
      
      If widget(  )\LastWidget( )
        last = Str( widget(  )\LastWidget( )\data )
      Else
        last = "  "
      EndIf
      
      parent = Str( widget(  )\parent\data )
      If widget(  )\parent\FirstWidget( )
      parentfirst = Str( widget(  )\parent\FirstWidget( )\data )
    EndIf
    If widget(  )\parent\LastWidget( )
      parentlast = Str( widget(  )\parent\LastWidget( )\data )
    EndIf 
    
    If widget(  )\FirstWidget( )
      first = Str( widget(  )\FirstWidget( )\data )
    EndIf
    
    Debug  " "+ parentfirst +" ||<< "+ first + " |<< " + before +" << "+ widget(  )\data +" >> "+ after +" >>| "+ last +" >>|| "+ parentlast +" - "+ Root()\data +" - "+ parent
     Else
      Debug " "+ widget( )\data +" - "+ widget(  )\x +" "+ widget(  )\width
    EndIf
     
     StopEnum(Root())
 EndIf
 
  Bind(*b, @events_widgets())
  
  WaitClose( )
  ; Repeat : Until WaitWindowEvent() = #PB_Event_CloseWindow
EndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 141
; FirstLine = 132
; Folding = ----
; EnableXP
; DPIAware