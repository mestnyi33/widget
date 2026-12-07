XIncludeFile "../../../../widgets.pbi" 

;- EXAMPLE
CompilerIf #PB_Compiler_IsMainFile   
   EnableExplicit  
   UseWidgets( )  
   Global *this._s_widget 
   Global *current._s_widget  
   #first=99 
   #before=100 
   #after=101  
   #last=102  
   #return = 103 
   
   
   Enumeration
  #__LIST_LAST      ; На самый верх (конец списка)
  #__LIST_FIRST   ; В самый низ (начало списка)
  #__LIST_UP       ; На один шаг вверх (ближе к переднему плану)
  #__LIST_DOWN     ; На один шаг вниз (дальше на задний план)
  #__LIST_BEFORE   ; Сразу перед указанным окном *ref (ниже него)
  #__LIST_AFTER    ; Сразу за указанным окном *ref (выше него)
EndEnumeration

Procedure MoveAddress( *target._s_ROOT, Mode.i, *ref._s_ROOT = 0 )
  Protected *p._s_ROOT, *n._s_ROOT
  
  If *target = 0 : ProcedureReturn 0 : EndIf
  
  ; 1. Определяем опорный элемент *ref для относительных сдвигов
  Select Mode
    Case #__LIST_UP
      *ref = *target\nextRoot
      If *ref = 0 : ProcedureReturn 0 : EndIf ; Уже на самом верху
      Mode = #__LIST_AFTER
      
    Case #__LIST_DOWN
      *ref = *target\prevRoot
      If *ref = 0 : ProcedureReturn 0 : EndIf ; Уже в самом низу
      Mode = #__LIST_BEFORE
      
    Case #__LIST_BEFORE, #__LIST_AFTER
      If *ref = 0 Or *ref = *target : ProcedureReturn 0 : EndIf
      
    Case #__LIST_LAST
      If *target\nextRoot = 0 : ProcedureReturn 0 : EndIf ; Уже наверху
      *ref = *target\nextRoot
      While *ref\nextRoot : *ref = *ref\nextRoot : Wend
      Mode = #__LIST_AFTER
      
    Case #__LIST_FIRST
      If *target\prevRoot = 0 : ProcedureReturn 0 : EndIf ; Уже внизу
      *ref = *target\prevRoot
      While *ref\prevRoot : *ref = *ref\prevRoot : Wend
      Mode = #__LIST_BEFORE
  EndSelect
  
  ; 2. Вырезаем *target из старого места (сшиваем бывших соседей)
  *p = *target\prevRoot
  *n = *target\nextRoot
  If *p : *p\nextRoot = *n : EndIf
  If *n : *n\prevRoot = *p : EndIf
  
  ; 3. Вставляем *target перед или за опорным окном *ref
  If Mode = #__LIST_BEFORE
    *p = *ref\prevRoot
    *target\prevRoot = *p
    *target\nextRoot = *ref
    *ref\prevRoot = *target
    If *p : *p\nextRoot = *target : EndIf
    
  ElseIf Mode = #__LIST_AFTER
    *n = *ref\nextRoot
    *target\nextRoot = *n
    *target\prevRoot = *ref
    *ref\nextRoot = *target
    If *n : *n\prevRoot = *target : EndIf
  EndIf
EndProcedure

   Procedure Demo() 
      Protected   ParentID = OpenWindow(0, 0, 0, 250, 180, "Demo z-order position", #PB_Window_SystemMenu|#PB_Window_ScreenCentered) 
      Open(0, 10, 10, 230, 160)             
      ;{ first container   
      Container(55, 95, 30, 45)           
      SetColor(widget(), #PB_Gadget_BackColor, $00ffff)  
      SetClass(widget(), "first_0")     
      Container(3, 20, 24-4, 25+6)     
      SetColor(widget(), #PB_Gadget_BackColor, $00ffff)   
      SetClass(widget(), "first_1")         
      Container(3, 4, 17-8, 25+6)         
      SetColor(widget(), #PB_Gadget_BackColor, $00ffff)      
      SetClass(widget(), "first_2")      
      
      CloseList()    
      Button(3, 4, 17, 25+6, "1", #__flag_left) 
      SetClass(widget(), GetText(widget()))    
      CloseList()       
      CloseList()     
      ;}          
      Button(55, 86, 170, 25, "2",#__flag_Right) 
      SetClass(widget(), GetText(widget()))  
      ;Gadget(8, 
      Button(55, 82, 150, 25, "3",#__flag_Right) 
      SetClass(widget(), GetText(widget())) 
      ; Gadget(7,     
      Button(55, 78, 130, 25, "4",#__flag_Right) 
      
      SetClass(widget(), GetText(widget()))  
      ; Gadget(6,             
      *current = Button(55, 74, 110, 25, "5",#__flag_Right) 
      
      SetClass(widget(), GetText(widget()))  
      ; Gadget(5,             
      ;{ current container 
      *this = Container(10, 50, 60, 80)             
      ; Gadget(10,   
      SetColor(widget(), #PB_Gadget_BackColor, $ffff00)    
      SetClass(widget(), "this_container")          
      Container(10, 4, 60, 74-4)       
      SetColor(widget(), #PB_Gadget_BackColor, $ffff00)    
      Button(10, 4, 60, 68-8, "5", #__flag_left) 
      SetClass(widget(), GetText(widget()))    
      CloseList()         
      CloseList()      
      ;}          
      Button(55, 70, 90, 25, "6",#__flag_Right) 
      SetClass(widget(), GetText(widget()))  
      ; Gadget(4,      
      Button(55, 66, 70, 25, "7",#__flag_Right) 
      SetClass(widget(), GetText(widget())) 
      ; Gadget(3,    
      Button(55, 62, 50, 25, "8",#__flag_Right) 
      SetClass(widget(), GetText(widget()))  
      ; Gadget(2,             
      ;{ last container   
      Container(55, 40, 30, 43)                     
      ; Gadget(1,   
      SetColor(widget(), #PB_Gadget_BackColor, $ff00ff)  
      SetClass(widget(), "last_0")           
      Container(3, -3, 24-4, 25+8)      
      
      SetColor(widget(), #PB_Gadget_BackColor, $ff00ff)    
      SetClass(widget(), "last_1")            
      
      Container(3, -3, 17-8, 25+6)         
      SetColor(widget(), #PB_Gadget_BackColor, $ff00ff)      
      SetClass(widget(), "last_2")      
      CloseList()     
      Button(3, -3, 17, 25+6, "9", #__flag_left) 
      SetClass(widget(), GetText(widget()))   
      CloseList()     
      CloseList()      
      ;}           
      ForEach widgets()      
         Debug widgets()\class    
      Next          
      ResizeWindow(0,WindowX(0)-200,#PB_Ignore,#PB_Ignore,#PB_Ignore)      
      ; BindEvent(#PB_Event_MoveWindow, @Resize(), 0)          
      
      OpenWindow(10, 0, 0, 130, 180, "", #PB_Window_TitleBar|#PB_Window_ScreenCentered, ParentID)  
      ButtonGadget(#return, 5, 10, 120, 30, "return")          
      ButtonGadget(#last, 5, 55, 120, 30, "last (top)")     
      ButtonGadget(#after, 5, 85, 120, 30, "after (next)       ^")   
      ButtonGadget(#before, 5, 115, 120, 30, "before (prev)    v")    
      ButtonGadget(#first, 5, 145, 120, 30, "first (bottom)")   
   EndProcedure      
   
   Demo( )     
   Define gEvent, gQuit, after, before      
   before = GetPosition( *this, #PB_List_Before )  
   after = GetPosition(*this, #PB_List_After)  
   Debug " "+GetClass(before) +"<<< "+ GetClass(*this) +" >>>"+ GetClass(after)     
   
   Repeat    
      gEvent= WaitWindowEvent()  
      Select gEvent       
         Case #PB_Event_Gadget    
            Select EventType()     
               Case #PB_EventType_LeftClick   
                  Select EventGadget()        
                     Case #first       
                        If SetPosition(*this, #PB_List_First)    
                           DisableGadget(#first,1)                      
                           DisableGadget(#before,1)            
                           DisableGadget(#after,0)                  
                           DisableGadget(#last,0)             
                        EndIf                            
                     Case #before             
                        If SetPosition(*this, #PB_List_Before)    
                           If *this = GetPosition( GetParent( *this ), #PB_List_First, *this\tabindex )   
                              DisableGadget(#first,1)                  
                              DisableGadget(#before,1)            
                           Else                         
                              DisableGadget(#after,0)     
                              DisableGadget(#last,0)     
                           EndIf                   
                        EndIf                
                     Case #after    
                        If SetPosition(*this, #PB_List_After)   
                           If *this = GetPosition( GetParent( *this ), #PB_List_Last, *this\tabindex )    
                              DisableGadget(#after,1)                   
                              DisableGadget(#last,1)         
                           Else                       
                              DisableGadget(#first,0)  
                              DisableGadget(#before,0)  
                           EndIf                     
                        EndIf                       
                     Case #last                  
                        Debug "Æìåì Last äëÿ: " + *this\class
                        Define *temp._s_WIDGET = GetLast(*this)
                        Debug "Åãî ïîñëåäíèé ïîòîìîê: " + *temp\class
   
                        If SetPosition(*this, #PB_List_Last)  
                           DisableGadget(#after,1)      
                           DisableGadget(#last,1)      
                           DisableGadget(#first,0)   
                           DisableGadget(#before,0) 
                        EndIf                 
                     Case #return              
                        If after           
                           SetPosition(*this, #PB_List_Before, after)    
                        EndIf                     
                        If before            
                           SetPosition(*this, #PB_List_After, before)   
                        EndIf                              
                        
                        DisableGadget(#after,0)              
                        DisableGadget(#last,0)         
                        DisableGadget(#first,0)     
                        DisableGadget(#before,0)    
                  EndSelect                         
                  ;ClearDebugOutput()           
;                   Debug "--- enumerate all gadgets ---"    
;                   If StartEnum( Root( ) )                
;                      If Not is_window_( Widget(  ) )     
;                         Debug ""+ Index( Widget( ) ) +" "+ Widget( )\class 
;                      EndIf                    
;                      StopEnum( )               
;                   EndIf                      
                  ReDraw( Root( ) )           
            EndSelect                  
         Case #PB_Event_CloseWindow   
            gQuit= #True    
      EndSelect        
   Until gQuit
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 200
; FirstLine = 190
; Folding = -----
; EnableXP
; DPIAware