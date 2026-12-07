XIncludeFile "../../../../widgets.pbi" 
UseWidgets( )

Procedure all_events()
   Protected event = WidgetEvent()
   Protected._s_WIDGET *g = EventWidget( )
   Protected *data = WidgetEventData()
   Protected item = WidgetEventItem( )
   Protected i = Index(*g)
   Protected class$ = GetClass(*g)
   Protected state = GetState(*g)
   Protected._s_ROW *row = *data
   
   ;test_StatusChange = 1
   ;test_PressStatusChange = 1
   
   Protected text$
   Select event
;       Case #__EVENT_StatusChange
;          If *g\RowEntered( )
;             If *g\RowEntered( ) = *row
;                Debug ""+*g\RowEntered( )\txt(0)\text +" "+ *row\txt(0)\text
;             EndIf
;          EndIf
;          If *row\mask & #__MASK_Hover
;             Debug ""+*g\RowEntered( )\txt(0)\text +" "+ *row\txt(0)\text
;          EndIf
;          
      Case #__event_Down, #__event_Up
         
         If *g\row
            ForEach *g\row\__s( ) : *row = @*g\row\__s( )
               text$ = ""
               If *row\ColorState( )
                  If *row\mask & #__MASK_Active
                     text$ + " Active" 
                  EndIf
                  If *row\mask & #__MASK_Hover
                     text$ + " Enter" 
                  EndIf
                  If *row\mask & #__MASK_Press
                     text$ +" Press" 
                  EndIf
                  Debug ""+ *row\index +"  "+ EventString(event)+" "+text$ +" "+ *row\ColorState( )
               EndIf
            Next
         EndIf
         
   EndSelect
EndProcedure

Procedure AddTree(CountItems, X,Y,w,h, text$, Flag.q=0)
   Protected a, *g._s_WIDGET
   Text(X,Y, w,20, text$)
   *g = Tree(X,Y+20,w,h, Flag|#__flag_CheckBoxes|#__Flag_GridLines)
   For a = 0 To CountItems
      If a % 5 = 0
         AddItem(*g, a, "--- ["+Str(a) +"] ---", -1, 0)
      EndIf
   Next
   For a = 0 To CountItems + 5
      If a % 5
         AddItem(*g, a, "item "+Str(a), -1, 1)
      EndIf
   Next
   
   SetState(*g, 0)
   ; Debug "clickselect "+Bool(*g\flagmask & #__FLAG_RowClickSelect) +" multiselect "+ Bool(*g\flagmask & #__FLAG_RowMultiSelect)
   ProcedureReturn *g
EndProcedure

If Open(0, 0, 0, 490, 260, "TreeGadget", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
   AddTree(15, 10, 10, 150, 220, "flag = no")
   AddTree(15, 170, 10, 150, 220, "flag = ClickSelect", #__FLAG_RowClickSelect)
   AddTree(15, 330, 10, 150, 220, "flag = MultiSelect", #__FLAG_RowMultiSelect)
   
   Bind(#PB_All, @all_events( ))
   WaitClose()
EndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 67
; FirstLine = 55
; Folding = --
; EnableXP
; DPIAware