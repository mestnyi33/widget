IncludePath "../../../../"
XIncludeFile "widgets.pbi"

CompilerIf #PB_Compiler_IsMainFile
   EnableExplicit
   UseWidgets( )
   test_draw_area = 1
   
   Enumeration 
      #tree_item_default
      #tree_item_multiline
      #tree_item_text
      #tree_item_top
      #tree_item_left
      #tree_item_center
      #tree_item_right
      #tree_item_bottom
      #tree_item_toggle
      #tree_item_vertical
      #tree_item_invert
   EndEnumeration
   
   Procedure.s get_text(m.s = #LF$)
      Protected Text.s = "This is a long line." + m.s +
                         "Who should show." + m.s +
                         m.s + ;                        m.s + ;                        m.s +
                         "I have to write the text in the box or not." + m.s +
                         m.s + ;                        m.s + ;                        m.s +
                         "The string must be very long." + m.s +
                         "Otherwise it will not work." ;+ m.s; +
      
      ProcedureReturn Text
   EndProcedure
   
   Define cr.s = #LF$, Text.s
   Text = get_text( )
   Text = "V & H" + cr + " multiline" + cr + "text"
   ;Text = "text ";
   
   Global multiline = #__FLAG_TextWordWrap
   Global *b16, *b32, *b0
   Global *this._s_widget,
          Tree,
          Gadget,
          Button_type,
          button_default,
          button_multiline,
          button_left,
          button_right,
          button_toggle,
          button_top,
          button_bottom,
          button_center,
          button_vertical,
          button_invert,
          button_mirror,
          Splitter_0,
          Splitter_1,
          Splitter_2,
          Splitter_3,
          Splitter_4
   
   Define Width = 560, Height = 560, pos = 60
   
   UsePNGImageDecoder()
   
   Global img = LoadImage(#PB_Any, #PB_Compiler_Home + "examples/sources/Data/ToolBar/Paste.png") ; world.png") ; File.bmp") ; Измените путь/имя файла на собственное изображение 32x32 пикселя
   If Not img
      End
   EndIf
   
   CopyImage( img, 16 ) : ResizeImage( 16, 16, 16 )
   CopyImage( img, 32 ) : ResizeImage( 32, 32, 32 )
   
   Procedure change_image_events( )
      Select EventWidget( )
         Case *b16
            SetImage( *this, 16)
         Case *b32
            SetImage( *this, 32)
         Case *b0
            SetImage( *this, 0)
      EndSelect
   EndProcedure
   
   Procedure Flag_(*this._s_WIDGET, Flag.q, state.b = #PB_Default )
      If Flag
         If state > 0
            ProcedureReturn SetFlag( *this, Flag )
         ElseIf state < 0
            ProcedureReturn Bool( GetFlag( *this ) & Flag )
         Else
            ProcedureReturn RemoveFlag( *this, Flag )
         EndIf
      Else
         ProcedureReturn GetFlag( *this )
      EndIf
   EndProcedure
   
   Procedure all_events()
      Protected Flag.q, EventWidget = EventWidget( )
      
      Select WidgetEvent( )
         Case #__event_LeftClick
            Select EventWidget
               Case Button_type
                  If GetState(EventWidget)
                     Hide(*this, 1)
                     HideGadget(Gadget, 0)
                     If Splitter_0
                        SetAttribute(Splitter_0, #PB_Splitter_SecondGadget, Gadget)
                     EndIf
                     SetText(Button_type, "widget")
                  Else
                     Hide(*this, 0)
                     HideGadget(Gadget, 1)
                     If Splitter_0
                        SetAttribute(Splitter_0, #PB_Splitter_SecondGadget, *this)
                     EndIf
                     SetText(Button_type, "gadget")
                  EndIf
                  
                  ;
               Case button_top,
                    button_left,
                    button_right,
                    button_bottom,
                    button_center
                  
                  
                  ; reset state
                  If EventWidget = button_top Or EventWidget = button_center
                     SetState(button_bottom,0) 
                  EndIf
                  If EventWidget = button_bottom Or EventWidget = button_center
                     SetState(button_top,0) 
                  EndIf
                  If EventWidget = button_left Or EventWidget = button_center
                     SetState(button_right,0) 
                  EndIf
                  If EventWidget = button_right Or EventWidget = button_center
                     SetState(button_left,0) 
                  EndIf
                  
                  ;
                  If EventWidget = button_top Or
                     EventWidget = button_bottom Or 
                     EventWidget = button_left Or 
                     EventWidget = button_right 
                     ;
                     If SetState(button_center,0) 
                        Debug "reset"
                        RemoveFlag( *this, #__FLAG_Center )
                     EndIf
                  EndIf
                  
                  ; 
                  If (GetState(button_left)=0 And 
                      GetState(button_top)=0 And
                      GetState(button_right)=0 And 
                      GetState(button_bottom)=0) 
                     
                     ;
                     If SetState(button_center,1) 
                     Else
                        If GetFlag(*this) & #__FLAG_Left
                           RemoveFlag(*this, #__FLAG_Left)
                           SetFlag(*this, #__FLAG_Center|#__FLAG_Left)
                        EndIf
                        If GetFlag(*this) & #__FLAG_Top
                           RemoveFlag(*this, #__FLAG_Top)
                           SetFlag(*this, #__FLAG_Center|#__FLAG_Top)
                        EndIf
                        If GetFlag(*this) & #__FLAG_Right
                           RemoveFlag(*this, #__FLAG_Right)
                           SetFlag(*this, #__FLAG_Center|#__FLAG_Right)
                        EndIf
                        If GetFlag(*this) & #__FLAG_Bottom
                           RemoveFlag(*this, #__FLAG_Bottom)
                           SetFlag(*this, #__FLAG_Center|#__FLAG_Bottom)
                        EndIf
                        
                        Debug "set"
                        
                     EndIf
                  EndIf
                  
                   
                  ;
                  Flag_(*this, #__FLAG_Left, GetState(button_left))
                  Flag_(*this, #__FLAG_Top, GetState(button_top))
                  Flag_(*this, #__FLAG_Right, GetState(button_right))
                  Flag_(*this, #__FLAG_Bottom, GetState(button_bottom))
                  
                  
               Case button_toggle  
                  If GetState(EventWidget)
                     SetFlag(*this, #PB_Button_Toggle)
                     SetState( *this, 1 )
                  Else
                     RemoveFlag(*this, #PB_Button_Toggle)
                  EndIf
                  
               Case button_multiline
                  Flag_(*this, multiline, GetState(EventWidget))
                  
               Case button_invert    
                  Flag_(*this, #__FLAG_Invert, GetState(EventWidget))
                  
               Case button_vertical  
                  Flag_(*this, #__FLAG_Vertical, GetState(EventWidget))
                  
               Case button_default  
                  Flag_(*this, #PB_Button_Default, GetState(EventWidget))
                  
               Case button_mirror    ;: flag = #__FLAG_TextMirror
                  Debug "ЕЩЕ НЕ РЕАЛИЗОВАНО"
            EndSelect
            
            
      EndSelect
      
   EndProcedure
   
   
   ;- 
   If Open(0, 0, 0, Width + 180, Height + 20, "change button flags", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
      ;gadget = ButtonGadget(#PB_Any, 100, 100, 250, 200, Text, #PB_Button_MultiLine) : HideGadget(gadget, 1)
      *this  = Button(100, 100, 250, 200, Text, multiline) : SetImage( *this, img ) 
      
      Define Y  = 10
      Define bh = 24
      Define p = bh+5
      ;
      *b0 = Button( Width + 45, Y, 30, bh, "0")
      *b16 = Button( Width + 45 + 35, Y, 30, bh, "16")
      *b32 = Button( Width + 45 + 70, Y, 30, bh, "32")
      Bind( *b0, @change_image_events( ), #__event_LeftClick )
      Bind( *b16, @change_image_events( ), #__event_LeftClick )
      Bind( *b32, @change_image_events( ), #__event_LeftClick )
      
      
      Define Container = Container( Width + 45, Y + bh * 1+10, 100, 100, #__FLAG_BorderLess | #__FLAG_Transparent) 
      button_top       = Button(0,0,bh,bh, "v", #PB_Button_Toggle|#__FLAG_Invert,20)
      button_left      = Button(0,0,bh,bh, "v", #PB_Button_Toggle|#__FLAG_Vertical|#__FLAG_Invert,20)
      button_center    = Button(0,0,bh,bh, "O", #PB_Button_Toggle,20)
      button_right     = Button(0,0,bh,bh, "v", #PB_Button_Toggle|#__FLAG_Vertical,20)
      button_bottom    = Button(0,0,bh,bh, "v", #PB_Button_Toggle,20)
      
      SetAlignment( button_left, #__FLAG_AutoSize, 1,0,0,0, 0)
      SetAlignment( button_top, #__FLAG_AutoSize, 0,1,0,0, 0)
      SetAlignment( button_right, #__FLAG_AutoSize, 0,0,1,0, 0)
      SetAlignment( button_bottom, #__FLAG_AutoSize, 0,0,0,1, 0)
      SetAlignment( button_center, #__FLAG_Center, 0,0,0,0, 0)
      
      Resize(Container, #PB_Ignore, #PB_Ignore, #PB_Ignore, #PB_Ignore)
      CloseList( )
      
      ; flag
      Button_type      = Button(Width + 45, Y, 100, p, "gadget", #PB_Button_Toggle)
      button_default   = Button(Width + 45, Y + p * 5, 100, bh, "default", #PB_Button_Toggle)
      button_toggle    = Button(Width + 45, Y + p * 6, 100, bh, "toggle", #PB_Button_Toggle)
      button_multiline = Button(Width + 45, Y + p * 7, 100, bh, "multiline", #PB_Button_Toggle)
      button_vertical  = Button(Width + 45, Y + p * 8, 100, bh, "vertical", #PB_Button_Toggle)
      button_invert    = Button(Width + 45, Y + p * 9, 100, bh, "invert", #PB_Button_Toggle)
      ;button_mirror    = Button(Width + 45, Y + p * 13, 100, bh, "mirror", #PB_Button_Toggle)
      
      Bind(#PB_All, @all_events())
      
      
      ;\\ set button toggled state
      SetState(button_toggle, Flag(*this, #PB_Button_Toggle ))
      SetState(button_vertical, Flag(*this, #__FLAG_Vertical ))
      SetState(button_invert, Flag(*this, #__FLAG_Invert ))
      SetState(button_multiline, Flag(*this, multiline ))
      SetState(button_left, Flag(*this, #__FLAG_Left ))
      SetState(button_Top, Flag(*this, #__FLAG_Top ))
      SetState(button_Right, Flag(*this, #__FLAG_Right ))
      SetState(button_Bottom, Flag(*this, #__FLAG_Bottom ))
      SetState(button_center, Flag(*this, #__FLAG_Center))
      Hide(Button_type, 1)
      
      
      ;\\
      Splitter_0 = Splitter(0, 0, 0, 0, #Null, *this, #PB_Splitter_FirstFixed)
      Splitter_1 = Splitter(0, 0, 0, 0, #Null, Splitter_0, #PB_Splitter_FirstFixed | #PB_Splitter_Vertical)
      Splitter_2 = Splitter(0, 0, 0, 0, Splitter_1, #Null, #PB_Splitter_SecondFixed)
      Splitter_3 = Splitter(10, 10, Width, Height, Splitter_2, #Null, #PB_Splitter_Vertical | #PB_Splitter_SecondFixed)
      
      
      SetState(Splitter_3, 350 )
      SetState(Splitter_2, 350 )
      
      
      Repeat : Until WaitWindowEvent() = #PB_Event_CloseWindow
   EndIf
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 253
; FirstLine = 248
; Folding = -----
; EnableXP
; DPIAware