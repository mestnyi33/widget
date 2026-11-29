XIncludeFile "../../../../widgets.pbi" 
UseWidgets( )

Global g,*g._s_widget

Procedure events_gadgets( )
  Select EventType( )
    Case #PB_EventType_DragStart
      Debug  ""+ EventGadget( ) +" - gadget DragStart "+GetGadgetState(EventGadget( ))
      
    Case #PB_EventType_Change
      Debug  ""+ EventGadget( ) +" - gadget Change "+GetGadgetState(EventGadget( ))
      
    Case #PB_EventType_LeftClick
      Debug  ""+ EventGadget( ) +" - gadget LeftClick "+GetGadgetState(EventGadget( ))
      
    Case #PB_EventType_LeftDoubleClick
      Debug  ""+ EventGadget( ) +" - gadget LeftDoubleClick "+GetGadgetState(EventGadget( ))
      
    Case #PB_EventType_RightClick
      Debug  ""+ EventGadget( ) +" - gadget RightClick "+GetGadgetState(EventGadget( ))
      
  EndSelect
EndProcedure

Procedure events_widgets()
  ;; ClearDebugOutput()
   Protected event = WidgetEvent()
   Protected._s_WIDGET *g = EventWidget( )
   Protected *data = WidgetEventData()
   Protected item = WidgetEventItem( )
   Protected i = Index(*g)
   Protected class$ = GetClass(*g)
   Protected state = GetState(*g)
   
  Select event
      Case #__event_Focus
         Debug  ""+i+" "+class$+" - event( FOCUS ) "+state +" "+ item
      Case #__event_LostFocus
         Debug  ""+i+" "+class$+" - event( LOSTFOCUS ) "+state +" "+ item
         
      Case #__event_Drop
         Debug  ""+i+" "+class$+" - event( DROP ) "+state +" "+ item
         
      Case #__event_DragStart
         Debug  ""+i+" "+class$+" - event( DRAGSTART ) "+state +" "+ item
         
      Case #__event_Up
         Debug  ""+i+" "+class$+" - event( UP ) "+state +" "+ item
         
      Case #__event_Down
         Debug  ""+i+" "+class$+" - event( DOWN ) "+state +" "+ item
         
      Case #__event_Change
         Debug  ""+i+" "+class$+" - event( CHANGE ) "+state +" "+ item
         
      Case #__event_ScrollChange
         Debug  ""+i+" "+class$+" - event( SCROLL ) "+state +" "+ item +" "+ *data
         
      Case #__event_StatusChange
         Debug  ""+i+" "+class$+" - event( STATUS ) "+state +" "+ item
         
      Case #__event_LeftClick
         Debug  ""+i+" "+class$+" - event( LEFTCLICK ) "+state +" "+ item
         
      Case #__event_Left2Click
         Debug  ""+i+" "+class$+" - event( LEFT2CLICK ) "+state +" "+ item
         
      Case #__event_RightClick
         Debug  ""+i+" "+class$+" - event( RIGHTCLICK ) "+state +" "+ item
         
      Case #__event_Right2Click
         Debug  ""+i+" "+class$+" - event( RIGHT2CLICK ) "+state +" "+ item
         
   EndSelect
EndProcedure

#PB_Tree_ClickSelect = 0;#PB_ListView_ClickSelect
#PB_Tree_MultiSelect = 0;#PB_ListView_MultiSelect
Define i,a
  
If Open(0, 0, 0, 270+260, 160+150+150, "TreeGadget", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
  ;{
  ;
  g = TreeGadget(0, 10, 30, 250, 120, #PB_Tree_CheckBoxes) 
  For a = 0 To 6
    AddGadgetItem (0, -1, "Item " + Str(a) + " of the Tree",0,0) ; define Tree content
    AddGadgetItem (0, -1, "Subtem " + Str(a) + " of the Tree",0,1) ; define Tree content
    i = (CountGadgetItems( 0 )-1)
    
    If i%2
      SetGadgetItemState(0, i, #PB_Tree_Selected) 
    EndIf
  Next
  For i=0 To CountGadgetItems(0) : SetGadgetItemState(0, i, #PB_Tree_Expanded) : Next
  
  SetGadgetState(0, 7) ; set (beginning with 0) the tenth item as the active one
  SetGadgetState(0, 8) ; set (beginning with 0) the tenth item as the active one
  SetGadgetState(0, 9) ; set (beginning with 0) the tenth item as the active one
  
  ;
  TreeGadget(1, 10, 30+150, 250, 120, #PB_Tree_CheckBoxes|#PB_Tree_ClickSelect)
  For a = 0 To 6
    AddGadgetItem (1, -1, "Item " + Str(a) + " of the Tree long long long long long",0,0) ; define Tree content
    AddGadgetItem (1, -1, "Subtem " + Str(a) + " of the Tree",0,1)                        ; define Tree content
    i = (CountGadgetItems( 1 )-1)
    
    If i%2
      SetGadgetItemState(1, i, #PB_Tree_Selected) 
    EndIf
  Next
  For i=0 To CountGadgetItems(1) : SetGadgetItemState(1, i, #PB_Tree_Expanded) : Next
  
  SetGadgetState(1, 8) ; set (beginning with 0) the tenth item as the active one
  SetGadgetState(1, 7) ; set (beginning with 0) the tenth item as the active one
  SetGadgetState(1, 8) ; set (beginning with 0) the tenth item as the active one
  SetGadgetState(1, 9) ; set (beginning with 0) the tenth item as the active one
  
  ;
  TreeGadget(2, 10, 30+150+150, 250, 120, #PB_Tree_CheckBoxes|#PB_Tree_MultiSelect)
  For a = 0 To 6
    AddGadgetItem (2, -1, "Item " + Str(a) + " of the Tree",0,0) ; define Tree content
    AddGadgetItem (2, -1, "Subtem " + Str(a) + " of the Tree",0,1) ; define Tree content
    
    i = (CountGadgetItems( 2 )-1)
    
    If i%2
      SetGadgetItemState(2, i, #PB_Tree_Selected) 
    EndIf
  Next
  For i=0 To CountGadgetItems(2) : SetGadgetItemState(2, i, #PB_Tree_Expanded) : Next
  
  SetGadgetState(2, 7) ; set (beginning with 0) the tenth item as the active one
  SetGadgetState(2, 8) ; set (beginning with 0) the tenth item as the active one
  SetGadgetState(2, 9) ; set (beginning with 0) the tenth item as the active one
  
  For i = 0 To 2
    BindGadgetEvent(i, @events_gadgets( ))
  Next
  
  TextGadget(#PB_Any, 10,10, 250,20, "flag = no")
  TextGadget(#PB_Any, 10,10+150, 250,20, "flag = ClickSelect")
  TextGadget(#PB_Any, 10,10+150+150, 250,20, "flag = MultiSelect")
  ;}
  ;--------------
  
  *g = Tree(270, 30, 250, 120, #__flag_CheckBoxes|#__Flag_GridLines)
  For a = 0 To 6
    AddItem (*g, -1, "Item " + Str(a) + " of the Tree", -1, 0) ; define Tree content
    AddItem (*g, -1, "Subitem " + Str(a) + " of the Tree", -1, 1) ; define Tree content
    
    i = (CountItems( *g )-1)
    If i%2
      SetItemState(*g, i, #PB_Tree_Selected) 
    EndIf
  Next
  
  
  Tree(270, 30+150, 250, 120, #__flag_CheckBoxes|#__flag_RowClickSelect|#__Flag_GridLines)
  For a = 0 To 2
    AddItem (ID(1), -1, "Item " + Str(a) + " of the Tree long long long long long", -1, 0) ; define Tree content
    AddItem (ID(1), -1, "Subitem " + Str(a) + " of the Tree", -1, 1)                       ; define Tree content
    
    i = (CountItems( ID(1) )-1)
    
    If i%2
      SetItemState(ID(1), i, #PB_Tree_Selected) 
    EndIf
  Next
  SetState(ID(1), 5) 
  SetState(ID(1), 7) 
  SetState(ID(1), 9) 
  
  
  Tree(270, 30+150+150, 250, 120, #__flag_CheckBoxes|#__flag_RowMultiSelect|#__Flag_GridLines)
  For a = 0 To 6
    AddItem (ID(2), -1, "Item " + Str(a) + " of the Tree", -1, 0) ; define Tree content
    AddItem (ID(2), -1, "Subitem " + Str(a) + " of the Tree", -1, 1) ; define Tree content
    
    i = (CountItems( ID(2) )-1)
    
    If i%2
      SetItemState(ID(2), i, #PB_Tree_Selected) 
    EndIf
  Next
  SetState(ID(2), 5) 
  SetState(ID(2), 7) 
  SetState(ID(2), 9) 
  
  For i = 0 To 2
    Bind(ID(i), @events_widgets( ))
  Next
  ;Bind(*g, @events_widgets( ))
  
  Text(270,10, 250,20, "flag = no")
  Text(270,10+150, 250,20, "flag = ClickSelect")
  Text(270,10+150+150, 250,20, "flag = MultiSelect")
  
  
  Repeat : Until WaitWindowEvent( ) = #PB_Event_CloseWindow
EndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 36
; FirstLine = 23
; Folding = ---
; EnableXP
; DPIAware