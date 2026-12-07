XIncludeFile "../../../../widgets.pbi" : UseWidgets( )

; Shows using of several panels...
EnableExplicit

Procedure Children( *this._s_WIDGET )
   ProcedureReturn *this\haschildren
EndProcedure


If Open(0, 0, 0, 322, 600, "enumeration widgets", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
   Define i, *parent._s_Widget, *container
   
   i = 1
   Window(10+i*30, i*140-120, 150, 95+2, "Window_" + Trim(Str(i)), #PB_Window_SystemMenu | #PB_Window_MaximizeGadget)  
   *container = Container(5, 5, 120+2,85+2, #PB_Container_Flat)                                                    
   Button(10,10,100,30,"Button_" + Trim(Str(i+10)))                                                    
   Button(10,45,100,30,"Button_" + Trim(Str(i+20)))                                                   
   CloseList()                                                                                         
   
   i = 2
   Window(10+i*30, i*140-120, 150, 95+2, "Window_" + Trim(Str(i)), #PB_Window_SystemMenu | #PB_Window_MaximizeGadget)  
   *container = Container(5, 5, 120+2,85+2, #PB_Container_Flat)                                                    
   Button(10,10,100,30,"Button_" + Trim(Str(i+10)))                                                    
   Button(10,45,100,30,"Button_" + Trim(Str(i+20)))                                                   
   CloseList()                                                                                         
   
   i = 3
   Window(10+i*30, i*140-120, 150, 95+2, "Window_" + Trim(Str(i)), #PB_Window_SystemMenu | #PB_Window_MaximizeGadget)  
   *container = ScrollArea(5, 5, 120+2,85+2, 300,300,1, #PB_Container_Flat)                                                    
   Button(10,10,100,30,"Button_" + Trim(Str(i+10)))                                                    
   Button(10,45,100,30,"Button_" + Trim(Str(i+20)))                                                   
   CloseList()                                                                                         
   
   i = 4
   Window(10+i*30, i*140-120, 150, 95+2, "Window_" + Trim(Str(i)), #PB_Window_SystemMenu | #PB_Window_MaximizeGadget)  
   *parent = Panel(5, 5, 120+2,85+2) 
   AddItem(*parent, -1, "item-1")
   Button(10,10,100,30,"Button14")                                                    
   Button(10,45,100,30,"Button15")                                                    
   AddItem(*parent, -1, "item-2")
   Button(10,10,100,30,"Button16")                                                    
   Button(10,45,100,30,"Button17")                                                    
   AddItem(*parent, -1, "item-3")
   Button(10,10,100,30,"Button18")                                                    
   Button(10,45,100,30,"Button19")                                                    
   CloseList()                                                                                         
   SetState(*parent, 1)
   
;    Debug "--- enumerate all widgets ---"
;    If StartEnum( Root( ) )
;       If is_window_( widget( ) )
;          Debug "     window "+ Index( widget( ) )
;       Else
;          Debug "       gadget - "+ Index( widget( ) )
;       EndIf
;       StopEnum( )
;    EndIf
;    
;    Debug "--- enumerate all gadgets ---"
;    If StartEnum( Root( ) )
;       If Not is_window_( widget(  ) )
;          Debug "     gadget - "+Index( widget( ) )
;       EndIf
;       StopEnum( )
;    EndIf
;    
;    Debug "--- enumerate all windows ---"
;    If StartEnum( Root( ) )
;       If is_window_( widget(  ) )
;          Debug "     window " + Index( widget( ) )
;       EndIf
;       StopEnum( )
;    EndIf
;    
;    Define Index = 12
;    *parent = ID( Index )
;    
;    Debug "--- enumerate all (window="+ Str(Index) +") gadgets ---"
;    If StartEnum( *parent )
;       Debug "     gadget - "+ Index( widget( ) )
;       StopEnum( )
;    EndIf
;    
;    Index = 13
;    *parent = ID( Index )
;    Define item = 1
;    
;    Debug "--- enumerate all (gadget="+ Str(Index) +") (item="+Str(item)+") gadgets ---"
;    If StartEnum( *parent, item )
;       Debug "     gadget - "+ Index( widget( ) )
;       StopEnum( )
;    EndIf
   
   Define._s_WIDGET *e
   Debug "--- enumerate all widgets ---"
   If StartNext( *e, Root( ) )
      If is_window_( *e )
         Debug "     window "+ Index( *e )
      Else
         Debug "       gadget - "+ Index( *e )
      EndIf
      StopNext( *e, Root( ) )
   EndIf
   
   Debug "--- enumerate all gadgets ---"
   If StartNext( *e, Root( ) )
      If Not is_window_( *e )
         Debug "     gadget - "+Index( *e )
      EndIf
      StopNext( *e, Root( ) )
   EndIf
   
   Debug "--- enumerate all windows ---"
   If StartNext( *e, Root( ) )
      If is_window_( *e )
         Debug "     window " + Index( *e )
      EndIf
      StopNext( *e, Root( ) )
   EndIf
   
   Define Index = 12
   *parent = ID( Index )
   
   Debug "--- enumerate all (window="+ Str(Index) +") gadgets ---"
   If StartNext( *e, *parent )
      Debug "     gadget - "+ Index( *e )
      StopNext( *e, *parent )
   EndIf
   
   Index = 13
   *parent = ID( Index )
   Define item = 1
   
   Debug "--- enumerate all (gadget="+ Str(Index) +") (item="+Str(item)+") gadgets ---"
   If StartNext( *e, *parent, item )
      Debug "     gadget - "+ Index( *e )
      StopNext( *e, *parent )
   EndIf
   
   Debug ""
   Debug "root childrens - " + Children(Root( ))
   Debug "panel childrens - " + Children(*parent)
   Debug "container childrens - " + Children(*container)
   
   
   Repeat : Until WaitWindowEvent() = #PB_Event_CloseWindow
EndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 137
; FirstLine = 118
; Folding = --
; EnableXP
; DPIAware