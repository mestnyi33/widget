XIncludeFile "../../../../widgets.pbi" 
; пока не наведеш на скролл бар правильно не отрисовивает
CompilerIf #PB_Compiler_IsMainFile
   UseWidgets( )
   Global g,*g._s_widget, b,*b, oc, ic, i, time, Sw = 350, Sh = 300, count;=1000
   
   Procedure events_gadgets()
      Debug ""+EventGadget()+ " - gadget event - " +EventType()
   EndProcedure
   
   Procedure events_widgets()
      ; Debug ""+Str(Index(EventWidget( )))+ " - widget event - " +WidgetEvent( )+ " bar - " +GetClass(this()\item)+ " direction - " +this()\data 
      
      Select WidgetEvent( )
         Case #__event_Resize
            ;         ;oc = EventWidget( )\scroll\gadget[1]
            ;         ResizeGadget(oc, X(EventWidget( ), #__c_inner), Y(EventWidget( ), #__c_inner), Width(EventWidget( ), #__c_inner), Height(EventWidget( ), #__c_inner))
            ;         CompilerIf #PB_Compiler_OS = #PB_OS_Windows
            ;           UpdateWindow_(GadgetID(oc))
            ;         CompilerEndIf
            
            ;
         Case #__Event_ScrollChange
            ;         ; ResizeGadget(ic, -DesktopUnscaledX(*g\scroll\h\bar\page\pos), -DesktopUnscaledY(*g\scroll\v\bar\page\pos), #PB_Ignore, #PB_Ignore)
            ;         ResizeGadget(ic, X(*g, #__c_required), Y(*g, #__c_required), #PB_Ignore, #PB_Ignore)
            ;         CompilerIf #PB_Compiler_OS = #PB_OS_Windows
            ;           UpdateWindow_(GadgetID(ic))
            ;         CompilerEndIf
      EndSelect
   EndProcedure
   
   ;-
   Procedure CloseArea( )
;       If Opened( )
;          If Opened( )\scroll\gadget[1]
;             CloseGadgetList( ) ; ic
;          EndIf
;          If Opened( )\scroll\gadget[2]
;             CloseGadgetList( ) ; oc
;          EndIf
;       EndIf
      CloseList( )
   EndProcedure
   
   Procedure OpenArea( X,Y,Width,Height, areawidth,areaheight,scrollstep, Flag.q=0)
      scrollstep = 1
      Protected._s_WIDGET *g 
      *g = ScrollArea(X,Y,Width,Height, areawidth,areaheight,scrollstep, Flag)
      *g\scroll\gadget[1] = ContainerGadget(#PB_Any, 0,0,0,0)
      *g\scroll\gadget[2] = ContainerGadget(#PB_Any, 0, 0, (areawidth), (areaheight))
      
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
         SetWindowLongPtr_( GadgetID(*g\scroll\gadget[1]), #GWL_STYLE, GetWindowLongPtr_( GadgetID(*g\scroll\gadget[1]), #GWL_STYLE ) | #WS_CLIPCHILDREN )
         SetWindowLongPtr_( GadgetID(*g\scroll\gadget[2]), #GWL_STYLE, GetWindowLongPtr_( GadgetID(*g\scroll\gadget[2]), #GWL_STYLE ) | #WS_CLIPCHILDREN )
      CompilerEndIf
      
      
      ;SetGadgetColor(*g\scroll\gadget[1], #PB_Gadget_BackColor, $00FFFF)
      ;SetColor(*g, #PB_Gadget_BackColor, $FFFF00)
      
      ProcedureReturn *g
   EndProcedure
   
   ;-
   If Open(0, 0, 0, 305+305, 500, "ScrollArea", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
      g = ScrollAreaGadget(#PB_Any, 0, 0, 0, 0, Sw, Sh, 30, #PB_ScrollArea_Flat)
      SetGadgetColor(g, #PB_Gadget_BackColor, $00FFFF)
      
      ButtonGadget  (#PB_Any,  10,  10, 230, 30,"Button 1")
      ButtonGadget  (#PB_Any,  50,  50, 230, 30,"Button 2")
      ButtonGadget  (#PB_Any,  90,  90, 230, 30,"Button 3")
      TextGadget    (#PB_Any, 130, 130, 330, 20,"This is the content of a ScrollAreaGadget!", #PB_Text_Right)
      
      b = ButtonGadget  (#PB_Any, Sw-130, Sh-30, 130, 30,"Button")
      CloseGadgetList()
      
      
      *g = OpenArea(0, 0, 100, 100, Sw, Sh, 30, #PB_ScrollArea_Flat)
      SetGadgetColor(*g\scroll\gadget[2], #PB_Gadget_BackColor, $00FFFF)
      SetBackColor(*g, $00FFFF)
      
      ButtonGadget  (#PB_Any,  10,  10, 230, 30,"Button 1")
      ButtonGadget  (#PB_Any,  50,  50, 230, 30,"Button 2")
      ButtonGadget  (#PB_Any,  90,  90, 230, 30,"Button 3")
      TextGadget    (#PB_Any, 130, 130, 330, 20,"This is the content of a ScrollAreaGadget!", #PB_Text_Right)
      
      *b = ButtonGadget  (#PB_Any, Sw-130, Sh-30, 130, 30,"Button")
      CloseArea( )
      
      ;
      Splitter(10,10,590,480, Splitter(0,0,0,0, g,*g, #PB_Splitter_Vertical),0)
      
      ;     BindGadgetEvent(g, @events_gadgets())
      ;     Bind(*g, @events_widgets())
      
      ; set&get demos
      If count
         OpenGadgetList(g)
         time = ElapsedMilliseconds()
         For i=0 To count
            If Bool(i>count-110)
               ButtonGadget  (#PB_Any, (count-i)*2, (count-i)*2, 130, 30,"Button"+Str(i))
            Else
               ButtonGadget  (#PB_Any, Sw-130, Sh-30, 130, 30,"Button"+Str(i))
            EndIf
         Next
         Debug  Str(ElapsedMilliseconds()-time) + " - time add gadget" 
         CloseGadgetList()
         
         OpenGadgetList(*g\scroll\gadget[2])
         time = ElapsedMilliseconds()
         For i=0 To count
            If Bool(i>count-110)
               ButtonGadget  (#PB_Any, (count-i)*2, (count-i)*2, 130, 30,"Button"+Str(i))
            Else
               ButtonGadget  (#PB_Any, Sw-130, Sh-30, 130, 30,"Button"+Str(i))
            EndIf
         Next
         Debug  Str(ElapsedMilliseconds()-time) + " - time add widget"
         CloseGadgetList()
      Else
         SetGadgetAttribute(g, #PB_ScrollArea_Y, 50)
         SetAttribute(*g, #PB_ScrollArea_Y, 50)
         
         SetGadgetAttribute(g, #PB_ScrollArea_InnerHeight, sh+80)
         SetAttribute(*g, #PB_ScrollArea_InnerHeight, sh+80)
         
         ResizeGadget(b, #PB_Ignore, GetGadgetAttribute(g, #PB_ScrollArea_InnerHeight)-30, #PB_Ignore, #PB_Ignore)
         ResizeGadget(*b, #PB_Ignore, GetAttribute(*g, #PB_ScrollArea_InnerHeight)-30, #PB_Ignore, #PB_Ignore)
         
         SetGadgetAttribute(g, #PB_ScrollArea_Y, 0)
         SetAttribute(*g, #PB_ScrollArea_Y, 0)
         
         SetGadgetAttribute(g, #PB_ScrollArea_Y, sh)
         SetAttribute(*g, #PB_ScrollArea_Y, sh)
      EndIf
      
      Debug "gadget"
      Debug "x - "+GetGadgetAttribute(g, #PB_ScrollArea_X)
      Debug "y - "+GetGadgetAttribute(g, #PB_ScrollArea_Y)
      Debug "iw - "+GetGadgetAttribute(g, #PB_ScrollArea_InnerWidth)
      Debug "ih - "+GetGadgetAttribute(g, #PB_ScrollArea_InnerHeight)
      Debug "step - "+GetGadgetAttribute(g, #PB_ScrollArea_ScrollStep)
      
      Debug "widget"
      Debug "x - "+GetAttribute(*g, #PB_ScrollArea_X)
      Debug "y - "+GetAttribute(*g, #PB_ScrollArea_Y)
      Debug "iw - "+GetAttribute(*g, #PB_ScrollArea_InnerWidth)
      Debug "ih - "+GetAttribute(*g, #PB_ScrollArea_InnerHeight)
      Debug "step - "+GetAttribute(*g, #PB_ScrollArea_ScrollStep)
      
      BindGadgetEvent(g, @events_gadgets())
      Bind(*g, @events_widgets())
      
      WaitClose( )
   EndIf
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 78
; FirstLine = 51
; Folding = 6-
; EnableXP
; DPIAware