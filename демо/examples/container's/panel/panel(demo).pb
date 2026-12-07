XIncludeFile "../../../../widgets.pbi" 
;XIncludeFile "../../../../panel.pbi" 
UseWidgets( )
Global._s_WIDGET *g0, *g1

; #NSTopTabsBezelBorder    = 0
; #NSLeftTabsBezelBorder   = 1
; #NSBottomTabsBezelBorder = 2
; #NSRightTabsBezelBorder  = 3
; CocoaMessage(0, GadgetID( Panel ), "setTabViewType:", #NSTopTabsBezelBorder ) ; ïîëîæåíèå èòåìîâ
            
; - AddItem(): Add a panel. 
; - RemoveItem(): Remove a panel. 
; - CountItems(): Count the number of panels. 
; - ClearItems(): Remove all panels. 
; - GetItemText(): Retrieve the text of the specified item. 
; - SetItemText(): Change the text of the specified item. 
; - SetItemImage(): Change the image of the specified item. ;;;;;;;;;;;(Not supported on OS X) 
; - GetItemData(): Retrieve the value associated With the specified item. 
; - SetItemData(): Associate a value With the specified item. 
; 
; - SetState(): Change the active panel. 
; - GetState(): Get the index of the current panel. 
; - GetAttribute(): With one of the following attributes: (there must be at least 1 item For this To work) 

Procedure events_gadgets()
  Debug ""+EventGadget() + " - gadget  event - " +EventType()+ "  item - " +GetGadgetState(EventGadget())
EndProcedure

Procedure events_widgets()
  If WidgetEvent( ) <> #__event_MouseMove And WidgetEvent( ) <> #__event_Draw
    Debug ""+Str(Index(EventWidget( )))+ " - widget event - " +WidgetEvent( )+ "  item - " +WidgetEventItem( ) ; GetState(EventWidget( )) ; 
  EndIf
EndProcedure

Procedure events_gbuttons()
   Protected item = GetGadgetState(1)
   
  Select EventType()
    Case #PB_EventType_LeftClick
      Select EventGadget()
        Case 2 
          If CountGadgetItems(1) > 1
            RemoveGadgetItem(1, item+1)
            SetGadgetState(1, item)
            Debug ""+CountGadgetItems(1) +" - count gadget items"
          EndIf
          
        Case 4 : ClearGadgetItems(1)
          Debug ""+CountGadgetItems(1) +" - count gadget items"
          
        Case 3 
          OpenGadgetList(1)
          AddGadgetItem(1, item+1, "Sub 2 (add)")
          If CountGadgetItems(1) > 1
            SetGadgetItemText(1, item+1, "Sub 2 (add&set)")
            Debug GetGadgetItemText(1, item+1) + " - get item text"
          Else
            SetGadgetItemText(1, 0, "Sub 1 (add&set)")
            Debug GetGadgetItemText(1, 0) + " - get item text"
          EndIf
          CloseGadgetList()
      EndSelect
  EndSelect
EndProcedure

Procedure events_wbuttons()
   Protected item = GetState(*g1)
   
  Select WidgetEvent( )
    Case #__event_LeftClick
      Select Index( EventWidget( ) )
        Case 2 
          If CountItems( *g1) > 1
            RemoveItem( *g1, item + 1)
            Debug ""+CountItems( *g1) +" - count widget items"
          EndIf
          
        Case 4 : ClearItems( *g1)
          Debug ""+CountItems( *g1) +" - count widget items"
          
        Case 3 
          ;OpenList( *g1)
          AddItem( *g1, item+1, "Sub 2 (add)")
          If CountItems( *g1) > 1
            SetItemText( *g1, item+1, "Sub 2 (add&set)")
            Debug GetItemText( *g1, item+1) + " - get item text"
          Else
            SetItemText( *g1, 0, "Sub 1 (add&set)")
            Debug GetItemText( *g1, 0) + " - get item text"
          EndIf
          ;CloseList()
      EndSelect
      
  EndSelect
EndProcedure

; Shows using of several panels...
If OpenWindow(0, 0, 0, 322 + 322, 220, "PanelGadget", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
  PanelGadget (0, 8, 8, 300, 200)
  AddGadgetItem(0, -1, "Panel 1")
  Define h = GetGadgetAttribute(0, #PB_Panel_ItemHeight )
  Define w = GetGadgetAttribute(0, #PB_Panel_ItemWidth )
  
  PanelGadget (1, 10, 10, w-20, h-20-34*3)
  AddGadgetItem(1, -1, "Sub 1")
  AddGadgetItem(1, -1, "Sub 2")
  AddGadgetItem(1, -1, "Sub 3")
  AddGadgetItem(1, -1, "Sub 4")
  AddGadgetItem(1, -1, "Sub 5")
  AddGadgetItem(1, -1, "Sub 6")
  AddGadgetItem(1, -1, "Sub 7")
  AddGadgetItem(1, -1, "Sub 8")
  AddGadgetItem(1, -1, "Sub 9")
  SetGadgetState(1, 5)
  CloseGadgetList()
  
  ButtonGadget(2, 10, h-34*2, 80, 24,"remove")
  ButtonGadget(3, 10, h-34*3, 80, 24,"add")
  ButtonGadget(4, 10, h-34*1, 80, 24,"clear")
  
  AddGadgetItem (0, -1,"Panel 2")
  ButtonGadget(5, 10, 15, 80, 24,"Button 3")
  ButtonGadget(6, 95, 15, 80, 24,"Button 4")
  CloseGadgetList()
  
  For i = 0 To 1
    BindGadgetEvent(i, @events_gadgets())
  Next
  For i = 2 To 4
    BindGadgetEvent(i, @events_gbuttons())
  Next
  
  Debug ""+CountGadgetItems(1) +" - count gadget items"
  
  Open(0, 322, 0, 322, 220)
  *g0=Panel(8, 8, 300, 200)
  AddItem( *g0, -1, "Panel 1")
  Define h = Height( *g0, #__c_inner )
  Define w = Width( *g0, #__c_inner )
  
  *g1=Panel(10, 10, w-20, h-20-34*3)
  AddItem( *g1, -1, "Sub 1")
  AddItem( *g1, -1, "Sub 2")
  AddItem( *g1, -1, "Sub 3")
  AddItem( *g1, -1, "Sub 4")
  AddItem( *g1, -1, "Sub 5")
  AddItem( *g1, -1, "Sub 6")
  AddItem( *g1, -1, "Sub 7")
  AddItem( *g1, -1, "Sub 8")
  AddItem( *g1, -1, "Sub 9")
  SetState( *g1, 5)
  CloseList()
  
  Button(10, h-34*2, 80, 24,"remove")
  Button(10, h-34*3, 80, 24,"add")
  Button(10, h-34*1, 80, 24,"clear")
  
  AddItem ( *g0, -1,"Panel 2")
  Button(10, 10, 80, 24,"Button 3")
  Button(95, 10, 80, 24,"Button 4")
  CloseList()
  
  For i = 0 To 1
    Bind( ID(i), @events_widgets())
  Next
  For i = 2 To 4
    Bind( ID(i), @events_wbuttons())
  Next
  
  
  ;SetState( *g1, 6)
  
  Debug ""+CountItems( *g1) +" - count widget items"
  
  Repeat : Until WaitWindowEvent() = #PB_Event_CloseWindow
EndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 138
; FirstLine = 133
; Folding = ---
; EnableXP
; DPIAware