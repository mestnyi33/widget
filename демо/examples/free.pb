IncludePath "../../"
XIncludeFile "widgets.pbi"

CompilerIf #PB_Compiler_IsMainFile
   EnableExplicit
   UseWidgets( )
   

   If Open(0, 0, 0, 400, 400, "read", #PB_Window_SystemMenu | #PB_Window_ScreenCentered )
     EndIf
   
   ;
   Define *root = root( )
   If *root
      Define Width = Width( *root )
      Define TEST = GetCanvasWindow( *root )
      
      If Open( 1, 0, 0, Width*2, 600, "enumeration widgets", #PB_Window_SystemMenu | #PB_Window_ScreenCentered )
         
         WaitClose() ; Repeat : Until WaitWindowEvent( ) = #PB_Event_CloseWindow
      EndIf
   EndIf
CompilerEndIf

CompilerIf #PB_Compiler_IsMainFile = 99
   EnableExplicit
   UseWidgets( )
   
   Global._s_widget *g_OBJECT, *g_TYPE
   
   Procedure new_create( *parent._s_widget, type$, X.l,Y.l, Width.l, Height.l )
      Protected *new._s_widget, Flag.q 
      
      Protected newtype$
      Protected AddItem
      Protected SetState
      
      If *parent > 0 
         OpenList( *parent, CountItems( *parent ) - 1 )
         type$ = LCase( Trim( type$ ) )
         
         ; create elements
         Select type$
            Case "window"    
               Flag | #PB_Window_SystemMenu | #PB_Window_MaximizeGadget | #PB_Window_MinimizeGadget | #PB_Window_NoActivate
               *new = Window( X,Y,Width,Height, type$, Flag, *parent )
               
            Case "scrollarea"  : *new = ScrollArea( X,Y,Width,Height, Width*2, Height*2, 1, Flag ) : CloseList( ) ; 1 
            Case "container"   : *new = Container( X,Y,Width,Height, Flag ) : CloseList( )
               
            Case "button"      : *new = Button(       X, Y, Width, Height, type$, Flag ) 
            Case "string"        : *new = String(       X, Y, Width, Height, type$, Flag )
            Case "text"          : *new = Text(         X, Y, Width, Height, type$, Flag )
            Case "checkbox"      : *new = CheckBox(     X, Y, Width, Height, type$, Flag ) 
               ; Case "web"           : *new = Web(          X, Y, Width, Height, type$, flag )
            Case "explorerlist"  : *new = ExplorerList( X, Y, Width, Height, type$, Flag )                                                                           
               ; Case "explorertree"  : *new = ExplorerTree( X, Y, Width, Height, type$, flag )                                                                           
               ; Case "explorercombo" : *new = ExplorerCombo(X, Y, Width, Height, type$, flag )                                                                          
            Case "frame"         : *new = Frame(        X, Y, Width, Height, type$, Flag )                                                                                  
               
               ; Case "date"          : *new = Date(         X, Y, Width, Height, type$, Param1, flag )         ; 2            
            Case "hyperlink"     : *new = HyperLink(    X, Y, Width, Height, type$, $00FF5DE6, Flag )                                                          
               
            Case "scroll"        : *new = Scroll(       X, Y, Width, Height, 0, 10, 0, Flag ) : SetState = 1  ; bar                                                             
            Case "progress"      : *new = Progress(     X, Y, Width, Height, 0, 10, Flag ) : SetState = 1     ; bar                                                           
            Case "track"         : *new = Track(        X, Y, Width, Height, 0, 10, Flag ) : SetState = 1     ; bar                                                                           
            Case "spin"          : *new = Spin(         X, Y, Width, Height, 0, 10, Flag )  : SetState = 1                                                                            
            Case "splitter"      : *new = Splitter(     X, Y, Width, Height, Button( 0,0,0,0,"child_1"), Button( 0,0,0,0,"child_2"), Flag )              
               
            Case "mdi"           : *new = MDI(          X, Y, Width, Height, Flag )  
               Resize(AddItem( *new, #PB_Any, "MDI_Form_1", - 1, #PB_Window_NoActivate ) ,#PB_Ignore ,#PB_Ignore ,150 ,50)  
               Resize(AddItem( *new, #PB_Any, "MDI_Form_2", - 1, #PB_Window_NoActivate ) ,#PB_Ignore ,#PB_Ignore ,150 ,50)  
            Case "image"         : *new = Image(        X, Y, Width, Height, -1, Flag )                                                                                                     
            Case "buttonimage"   : *new = ButtonImage(  X, Y, Width, Height, -1, Flag )                                                                                                 
               
               ; Case "calendar"      : *new = Calendar(     X, Y, Width, Height, Param1, flag )                 ; 1                                                 
               
            Case "listicon"      : *new = ListIcon(     X, Y, Width, Height, type$, Width, Flag ) ;: AddItem = 1                                                        
            Case "panel"       : *new = Panel( X,Y,Width,Height, Flag ) : CloseList( ) : AddItem = 1
            Case "listview"      : *new = ListView(     X, Y, Width, Height, Flag ) : AddItem = 1                                                                                                                    
            Case "combobox"      : *new = ComboBox(     X, Y, Width, Height, Flag ) : AddItem = 1 
            Case "editor"        : *new = Editor(       X, Y, Width, Height, Flag ) : AddItem = 1                                                                                                                           
            Case "tree"          : *new = Tree(         X, Y, Width, Height, Flag ) : AddItem = 1                                                                                                                             
               ; Case "canvas"        : *new = Canvas(       X, Y, Width, Height, flag )                                                                                                                          
               
            Case "option"        : *new = Option(       X, Y, Width, Height, type$ )
               ; Case "scintilla"     : *new = Scintilla(    X, Y, Width, Height, Param1 )
               ; Case "shortcut"      : *new = Shortcut(     X, Y, Width, Height, Param1 )
            Case "ipaddress"     : *new = IPAddress(    X, Y, Width, Height )
               
         EndSelect
         
         If *new
            Select type$
               Case  "scrollarea", "container", "panel"
                  OpenList( *new )
                  Button( 10,10, 100,50,"child_1")
                  Button( 30,30, 100,50,"child_2")
                  CloseList( )
            EndSelect
            
            newtype$ = type$+"_"+CountType( *new )
            SetClass( *new, UCase(newtype$) )
            SetText( *new, newtype$ )
            
            ;
            SetBackColor( *new, $FFF1F1F1 ) : *new\ChangeColor = 0
            
            If AddItem
               Protected i
               For i = 0 To 3
                  AddItem(*new, -1, GetClass(*new)+"_"+Str(i))
               Next
            EndIf
            
            If SetState 
               SetState(*new, 5)
            EndIf
         EndIf
         
         CloseList( ) 
      EndIf
      
      ProcedureReturn *new
   EndProcedure
   
   Procedure all_events()
      Protected._s_WIDGET *g = EventWidget( )
      Protected Y = (Height(*g_TYPE)-200)/2
      
      Select WidgetEvent( )
         Case #__event_Change
            If *g = *g_TYPE
               ClearDebugOutput( )
               
               If *g_OBJECT
                  Free( *g_OBJECT )
               EndIf
               *g_OBJECT = new_create(root(), GetItemText( *g_TYPE, GetState( *g_TYPE)), 100, Y, 250, 200)
               If *g_OBJECT
                  PostRepaint(*g_OBJECT\root)
               EndIf
            Else
               Debug "" + *g\class
            EndIf
           
         Case #__event_Free
            Debug "    do free - [" + *g\class +"]"
            ProcedureReturn #True
      EndSelect
   EndProcedure
   
   Define  i, Width=400, Height=300
   If Open( 0, 0, 0, Width+205, Height+20, "flag", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
      ; a_init(Root())
      
      *g_TYPE = ListView(Width+45, 10, 150, Height) 
      AddItem(*g_TYPE, -1, "Reset")
      For i=1 To 33-3 
         AddItem(*g_TYPE, -1, ClassFromType(i)) 
      Next
      SetState(*g_TYPE, 1)
      WaitClose( @all_events( ))
   EndIf
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 136
; FirstLine = 135
; Folding = ----
; EnableXP
; DPIAware