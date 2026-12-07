XIncludeFile "constants.pbi"

; StructureUnion
;   b.b[0]    ; BYTE    : 8 Bit signed    [-128..127]
;   a.a[0]    ; ASCII   : 8 Bit unsigned  [0..255]
;
;   w.w[0]    ; WORD    : 2 Byte signed   [-32768..32767]
;   c.c[0]    ; CAHR    : 2 Byte unsigned [0..65535]
;   u.u[0]    ; UNICODE : 2 Byte unsigned [0..65535]
;
;   l.l[0]    ; LONG    : 4 Byte signed   [-2147483648..2147483647]
;   q.q[0]    ; QUAD    : 8 Byte signed   [-9223372036854775808..9223372036854775807]
;
;   f.f[0]    ; FLOAT   : 4 Byte
;   d.d[0]    ; DOUBLE  : 8 Byte float
;   i.i[0]    ; INTEGER : 4 or 8 Byte INT, depending on System
;   *p.TUPtr[0] ; Pointer for TUPtr (it's possible and it's done in PB-IDE Source) This can be used as a PointerPointer like the C **Pointer
; EndStructureUnion

;-
CompilerIf Not Defined(Structures, #PB_Module)
   DeclareModule Structures
      ;-- PROTOTIPEs
      ; Prototype DrawFunc(*this)
      Prototype EventFunc( ) ;*this=#Null, *event=#PB_All, *item=#PB_Any, *data=#NUL )
      
      ;{
      ;--     STRUCTUREs
      Structure _s_ANIMATION
         Min.i
         Max.i
         Value.i
         Delay.i
         Enter.i
         Leave.i
      EndStructure
      ;--     COLOR
      Structure _s_COLOR
         front.l[4]
         fore.l[4]
         back.l[4]
         Frame.l[4]
         state.b ; default=0; entered=1; selected=2; disabled=3;
         StructureUnion
            ialpha.a
            _alpha.a
         EndStructureUnion
      EndStructure
      ;--     D&D
      Structure _s_DROP
         enter.b
         finish.b
         ;
         format.l
         private.i
         *imageID
         StructureUnion
            str$
            files.s
         EndStructureUnion
         actions.b
      EndStructure
      Structure _s_DROPMOUSE Extends _s_DROP
         Y.l
         X.l
         Width.l
         Height.l
      EndStructure
      ;--     SIZE
      Structure _s_SIZE
         Width.l
         Height.l
      EndStructure
      ;--     POINT
      Structure _s_POINT
         Y.l
         X.l
      EndStructure
      ;--     COORDINATE
      Structure _s_COORDINATE Extends _s_SIZE
         X.l
         Y.l
      EndStructure
      ;--     ARROW
      Structure _s_ARROW
         size.a
         Type.b
         direction.b
      EndStructure
      ;--     BOX
      Structure _s_BOX Extends _s_COORDINATE
         size.l
         round.a
         checked.b
         mask.q
      EndStructure
      ;--     BUTTONS
      Structure _s_BTN Extends _s_BOX
         color._s_color
         arrow._s_arrow
         Type.l       
      EndStructure
      ;--     KEYBOARD
      Structure _s_KEYBOARD  ; Ok
         *window._S_WIDGET   ; active window element ; FocusedWindow( )\
         ;*widget._S_WIDGET   
         *active._S_WIDGET ; keyboard focus element ; GetActive( )\
         
         change.b
         input.c
         key.l[2]
      EndStructure
      ;--     ALIGN
      Structure _s_ALIGN Extends _s_COORDINATE
         autodock._s_COORDINATE
         update.b
         left.b
         top.b
         right.b
         bottom.b
      EndStructure
      ;--     CARET
      Structure _s_CARET Extends _s_COORDINATE
         start.l           ; Индекс начала выделения (символ)
         stop.l            ; Индекс конца выделения (символ)
      EndStructure
      Structure _s_SEL Extends _s_CARET 
      EndStructure
      ;--     TXT
      Structure _s_STRINFO Extends _s_COORDINATE
         pos.l
         len.l
         str.s
      EndStructure
      Structure _s_TXT Extends _s_STRINFO
         change.b
         multiline.b
         vertical.b
         invert.b
         
         mode.a    
         rotate.d
         
         datastr.s 
         multistr.s
      EndStructure
      
      ;--     PICTURE
      Structure _s_IMG Extends _s_COORDINATE
         change.b
         imageID.i
         Image.i
         rotate.d
      EndStructure
      
      ;--     FONTS
      Structure _s_FONTS
         key$
         id$
         name.s
         size.a
         font.i
         style.q
      EndStructure
      ;--     IMAGES
      Structure _s_IMAGEs
         key$
         id$
         file$
         *data
         *image
      EndStructure
      ;--     SELECTOR
      Structure _s_SELECTOR Extends _s_COORDINATE
         backcolor.i
         framecolor.i
         fontcolor.i
         dotted.a
         dotline.a
         dotspace.a
      EndStructure
      ;--     ANCHORS
      Structure _s_ANCHORSGROUP Extends _s_COORDINATE
         show.b
      EndStructure
      Structure _s_ANCHORS
         *id._s_COORDINATE[constants::#__a_count]
         group._s_ANCHORSGROUP
         
         state.b
         pos.b
         size.a
         mode.a
      EndStructure
      ;--     TRANSFORM
      Structure _s_TRANSFORM 
         Index.a                             ; a_index( )
         cursor.a[constants::#__a_count]     ;
         grid_type.l
         backcolor.i[3]
         framecolor.i[3]
         *grid_image
         *main._s_PARENT                     ; a_main( )
         *entered._s_WIDGET                  ; a_entered( )
         *focused._s_WIDGET                  ; a_focused( )
         line._s_COORDINATE[4]               ; a_line( )
         group._s_ANCHORSGROUP
      EndStructure
      ;--     MOUSE
      Structure _s_MOUSE Extends _s_POINT
         steps.a
         click.a                 ; mouse clicked count
         buttons.a               ; canvas mouse clicked button
         
         wheel.w
         WheelDirection.b
         
         press._s_POINT
         anchors._s_TRANSFORM    ; a_anchors( )
         
         *cursor                 ; current visible cursor
         
         *drag._s_DROPMOUSE           ;
         *selector._s_SELECTOR        ; mouse select frame
         
         *item._s_ITEMS[3]
         *btn._s_BTN[2]  
         *widget._s_WIDGET[3]    
         ; widget[0] = Leaved( ) - Returns mouse leaved widget
         ; widget[1] = Entered( ) - Returns mouse entered widget
         ; widget[2] = Pressed( ) - Returns mouse button pushed widget
         mask.q 
      EndStructure
      ;;--    margin
      Structure _s_margin Extends _s_COORDINATE
         color._s_color
         Hide.b
      EndStructure
      
      ;--     TITLE
      Structure _s_TITLEBAR
         spacing.a 
         ; indent.a
         btn._s_BTN[3]
      EndStructure
      Structure _s_TITLE Extends _s_BOX
        ; spacing.a 
        ; indent.a
        ; slant.a
         
         txt._s_TXT
         img._s_IMG
         bar._s_TITLEBAR
      EndStructure
      
      ;--     COLUMN
      Structure _s_COL ; ЗАГОЛОВОК
         ID.l          ; <--- Номер элемента в списке данных строки (0, 1, 2...) 
         pos.l         ; Относительный X вкладки в шапке
         size.l        ; Ширина вкладки
         
         txt._s_TXT
         img._s_IMG
         
         align.a          ; Выравнивание (0-лево, 1-центр, 2-право)
         mask.q           ; Маска конкретной вкладки
         
         ; Поля для идеальной математики плавного сдвига
         offset.l        ; Динамический визуальный сдвиг
         minOffset.l     ; Левый ограничитель хода
         maxOffset.l     ; Правый ограничитель хода
      EndStructure
      Structure _s_COLS
         *active._s_COL
         List __s._s_COL( )
      EndStructure
      Structure _s_COLUMN Extends _s_COL
      EndStructure
      Structure _s_COLUMNS Extends _s_COLS
      EndStructure
      
      
      ;--     ITEMS
      Structure _s_ITEMS Extends _s_BOX
         font.i
         fontID.i
         visible.b
         
         StructureUnion
            focus.b
            _focus.b
         EndStructureUnion
         StructureUnion
            Index.i
            lindex.i ; line
            rindex.i ; row
            tindex.i ; tab
         EndStructureUnion
         
         selector.a  ; selected lines last selector size
         
         columnindex.u
         childrens.w ; Row( )\ ; rows( )\ ; row\
         sublevel.w
         
         Array txt._s_TXT(0)       ; Динамический массив ячеек данных
         img._s_IMG
         color._s_color
         
         *parent._s_ROW
         *data  ; set/get item data
      EndStructure
      
      ;--     TAB
      Structure _s_TAB  Extends _s_BOX
         ID.i          ; Номер элемента в списке данных строки (0, 1, 2...) 
         pos.l
         
         ; Поля для идеальной математики плавного сдвига
         offset.l        ; Динамический визуальный сдвиг
         minOffset.l     ; Левый ограничитель хода
         maxOffset.l     ; Правый ограничитель хода
         
         txt._s_TXT    ; Имя поля заголовка
         img._s_IMG
         List btn._s_BTN()
         StructureUnion
            *data 
            ContainerID.i  ; id контейнера, привязанного к этой вкладке
         EndStructureUnion
         
         font.i
         fontID.i
         
         padding.b
         _focus.b  
         childrens.w ; Row( )\ ; rows( )\ ; row\
         *popupbar._s_WIDGET
         color._s_color
      EndStructure
      Structure _s_TABS
         page.l ; Активная страница (используется если у родителя есть таб бар)
         
         align.a               ; Выравнивание (0-лево, 1-центр, 2-право)
         indent.a              ; ОТСТУП ВКЛАДОК
         spacing.a             ; РАССТОЯНИЕ МЕЖДУ ВКЛАДКАМИ
                               ;
         totalwidth.l          ; Общая ширина всех вкладок (уже считаем в update_tab)
                               ;
         ;*pressed2._s_ITEMS
         ;*active2._s_ITEMS
         ;*entered2._s_ITEMS
         
         *active._s_TAB 
         *entered._s_TAB
         List __s._s_TAB()  ; Заголовки вкладок
       EndStructure
      
      ;--     ROW
      Structure _s_STR Extends _s_COORDINATE
         pos.l    ; Позиция начала в строке (от 1)
         len.l    ; Длина куска
         word.s
      EndStructure
      Structure _s_TOKEN Extends _s_STR
         color.l  ; Цвет ($BBGGRR)
         font.i   ; Сюда пишем FontID(Ваш_Шрифт)
      EndStructure
      Structure _s_WRAP Extends _s_STR
         sel._s_SEL
      EndStructure
      Structure _s_WRAPS
         hover.l               ; Индекс текущей подстроки под мышкой (1, 2, 3...)
         List __s._s_WRAP()    ; Результат нарезки
      EndStructure
      
      ; ; Описание одной ячейки данных
      Structure _s_ROW Extends _s_ITEMS
         wrap._s_WRAPS
         List tokens._s_TOKEN()    ; Список раскрашенных сегментов
         edit._s_STRINFO[3]
         ; edit
         margin._s_STRINFO
         
         
         
         *checkBox._s_BOX  ;  checkbox\
         *buttonBox._s_BOX ;  buttonbox\
         *groupRow._s_ROW ; option group row
         
         StructureUnion
            *_last._s_ROW            
            *last._s_ROW             ; if parent - \last\child ; if child - \parent\last\child
         EndStructureUnion
         
         
         *skip_prev._s_ROW         ; <-- Сюда запишем адрес строки, на которую прыгнуть назад
         *skip_next._s_ROW         ; <-- Сюда запишем адрес строки, на которую прыгнуть вперед
         
      EndStructure
      Structure _s_VISIBLE_ROW
       ;  List *__s._s_ROW( )     ; Развернутый рулон (указатели)
      EndStructure
      Structure _s_ROWS
         state.i
         Index.i
         
         autoscroll.b
         sublevelpos.a
         sublevelsize.a
         sellastsize.a
         ;
         *active._s_ROW[2]
         *entered._s_ROW         ; mouse entered item
         
         *first._s_ROW           ; first elemnt in the list
         *last._s_ROW            ; last elemnt in the list
         *new._s_ROW             ; new added last element
         
         visible._s_VISIBLE_ROW
         margin._s_margin
         
         *tt._s_tt
         ;
         *_v_first._s_ROW          ; Указатель на первую видимую строку
         *_v_last._s_ROW           ; Указатель на последнюю видимую строку
         List __s._s_ROW( )
      EndStructure
      
      ;--     PAGE
      Structure _s_PAGE
         pos.l
         len.l
         End.l
      EndStructure
      ;--     BAR
      Structure _s_BAR
         change.w
         
         max.l
         min.l[3]   ; fixed min[1&2] bar size
         fixed.l[3] ; fixed bar[1&2] position (splitter)
         
         direction.b
         vertical.b
         invert.b
         mirror.b 
         percent.f
         
         page._s_page
         area._s_page
         thumb._s_page
         
         *btn._s_BTN[3]
      EndStructure
      
      ;--     SCROLL
      Structure _s_SCROLL Extends _s_COORDINATE
         Gadget.i[3]
         bars.b
         increment.d      ; scrollarea
         *v._s_WIDGET     ; vertical scrollbar
         *h._s_WIDGET     ; horizontal scrollbar
      EndStructure
      
      ;--     line_
      Structure _s_line_
         v._s_coordinate
         h._s_coordinate
      EndStructure
      
      ;--     tt
      Structure _s_tt Extends _s_coordinate
         Window.i
         Gadget.i
         
         visible.b
         
         txt._s_TXT
         img._s_IMG
         color._s_color
      EndStructure
      
      ;--     POPUP
      Structure _s_POPUP
         display.b
         *parent._s_WIDGET
      EndStructure
      
      ;--     BOUNDS
      Structure _s_BOUNDATTACH
         mode.a
         *parent._s_WIDGET
      EndStructure
      Structure _s_BOUNDMOVE
         min._s_POINT
         max._s_POINT
      EndStructure
      Structure _s_BOUNDSIZE
         min._s_SIZE
         max._s_SIZE
      EndStructure
      Structure _s_BOUNDS
         children.b
         *move._s_BOUNDMOVE
         *size._s_BOUNDSIZE
         *attach._s_BOUNDATTACH
      EndStructure
      
      ;--     WIDGET
      Structure _s_WIDGET 
         font.i
         fontID.i
        
         ColumnsHeight.i 
         RowHeight.i
         
         ChangeColor.b
         StructureUnion
            change.b
            textchange.b
         EndStructureUnion
         deffocus.b ; button default focus
         enter.b  
         focus.b
         autosize.b
         Hide.b[2]
         Disable.b[2]
         ;
         child.b                  ; is the widget composite?
         Container.b              
         ; container > 0          ; if the has children ( Root( 1 ); Window( 2 ); MDI( 3 ); Panel( 3 ); Container( 3 ); ScrollArea( 3 ) )
         ; container =- 1         ; if the not has children ( Splitter( ); Frame( ))
         
         
         ; border size
         bs.a                     
         fs.a[5]                  
         ; [0] - frame size
         ; [1] - inner left
         ; [2] - inner top
         ; [3] - inner right
         ; [4] - inner bottom
         round.a
         
         ;
         Level.u
         Class.s
         
         ;                           
         TitleBarHeight.w
         MenuBarHeight.w
         ToolBarHeight.w
         StatusBarHeight.w
         picturesize.w        ; icon small/large
         Type.w                
         ;
         
         notify.l                   ; оповестить об изменении
         lineColor.l
         haschildren.l            ; if the has children
         tabindex.l ; Номер страницы родителя к которому будеть привязан          
         CountItems.l             ; count items
         Y.l[constants::#__c]
         X.l[constants::#__c]
         Height.l[constants::#__c]
         Width.l[constants::#__c]
         ;                        ;*Draw.DrawFunc          ; Function to Draw
         
         ; placing layout
         StructureUnion
            Index.i
            createindex.i         ; index widget
         EndStructureUnion
         layer.i               ; z-oreder position
         
         mask.q 
         flagmask.q
         eventmask.q
         
         
         *caret._s_CARET
         tt._s_tt                 ; notification = уведомление
         menu._s_POPUP
         bounds._s_BOUNDS
         area_align._s_align
         Scroll._s_SCROLL            ; vertical & horizontal scrollbars
         
         
         color._s_COLOR
         padding._s_POINT
         edit._s_STRINFO[3]
         txt._s_TXT
         img._s_IMG[4]
         ; \image[0] - draw image
         ; \image[1] - released image
         ; \image[2] - pressed image
         ; \image[3] - background image
         
         ;                        ;
         *title._s_TITLE
         *root._s_ROOT
         StructureUnion
            *column._s_COLUMNS             ; multi-text; buttons; lists; - gadgets
            *col._s_COLUMNS                ; multi-text; buttons; lists; - gadgets
         EndStructureUnion
         *row._s_ROWS              ; multi-text; buttons; lists; - gadgets
         Tab._s_TABS
         List *__tabs._s_ITEMS()  ; Заголовки вкладок
         
         *bar._s_BAR
         *drop._s_DROP
         *align._s_ALIGN
         *anchors._s_ANCHORS
         *togglebox._s_BOX        ; checkbox; optionbox, ToggleButton
         *combobutton._s_BTN      ; combobox button
         
         
         *tabbar._s_WIDGET
         *menubar._s_WIDGET
         *combobar._s_WIDGET      ; = ComboBox( ) popup list view widget
         *groupbar._s_WIDGET      ; = Option( ) group widget
         *stringbar._s_WIDGET     ; = Spin( ) string box widget
         
         *window._s_PARENT
         *parent._s_PARENT;[2]   ; [1] - это в лист будем переносить так как он нужен только для родителя  
                          ; parent[0] - Родитель ; Иерархия - физический (где лежит) 
                          ; parent[1] - Владелец ; Иерархия - логический (кто открыл)
         
         ; это в лист будем переносить так как он нужен только для родителя
         *first._s_PARENT ; Первый ребенок в списке
         *last._s_PARENT  ; Последний ребенок
                          ;
                          ; НОВЫЕ ПОЛИМОРФНЫЕ УКАЗАТЕЛИ
         *next._s_PARENT[3]
         *prev._s_PARENT[3]
         ;next[0]  ; все Цепочка отрисовки (шаг вперед по Z-Order)
         ;prev[0]  ; все Цепочка мыши (шаг назад по Z-Order для Hit-Test)
         ;next[1]  ; выдимие Цепочка отрисовки (шаг вперед по Z-Order)
         ;prev[1]  ; выдимие Цепочка мыши (шаг назад по Z-Order для Hit-Test)
         ;next[2]  ; Цепочка братьев
         ;prev[2]  ; Цепочка братьев
         
         ;
         *gadget._s_WIDGET[3]
         ; \root\gadget[0] - active gadget
         ; \gadget[0]     ; window active child gadget
         ; \gadget[1]     ; splitter( ) first gadget
         ; \gadget[2]     ; splitter( ) second gadget
         ;
         *data
         *address         ; widget( )\ list address
         *cursor[4]  
         ; \cursor[0]     ; this cursor
         ; \cursor[1]     ; current cursor
         ; \cursor[2]     ; change cursor 1
         ; \cursor[3]     ; change cursor 2
      EndStructure
      
      ; Промежуточный тип для тех, кто имеет детей (Панель, Группа, Сплиттер)
      Structure _s_PARENT Extends _s_WIDGET
         ;          *first._s_PARENT ; Первый ребенок в списке
         ;          *last._s_PARENT  ; Последний ребенок
         *opened._s_PARENT
         openeditem.l
      EndStructure
      
      ; Промежуточный тип для тех, кто имеет детей (Панель, Группа, Сплиттер)
      Structure _s_WINDOW Extends _s_PARENT
      EndStructure
      
      Structure _s_SNAP
         img.i[2]
         *active._s_WIDGET
      EndStructure
      
      ;--     CANVAS
      Structure _s_CANVAS
         drawmode.b
         Repaint.b
         enter.b
         
         Window.i                 ; canvas window
         Gadget.i                 ; canvas gadget
         *gadgetID                ; canvas handle
         
         snap._s_SNAP
      EndStructure
      
      ;--     ROOT
      Structure _s_ROOT Extends _s_WINDOW
         Repaint.b
         Canvas._s_CANVAS  
         
         ; TEMP
         *nextRoot._s_ROOT        ; Следующий Root в Z-порядке на этом холсте
         *prevRoot._s_ROOT        ; Предыдущий Root в Z-порядке на этом холсте
      EndStructure

      ;--     STICKY
      Structure _s_STICKY
         *box._s_ROOT                  ; popup root element
         *message._s_WIDGET            ; message window element
         *tooltip._s_WIDGET            ; tool tip element
         *window._s_ROOT               ; top level window element
         *bar._s_ROOT
      EndStructure
      
      ;--     EVENT
      Structure _s_EVENTDATA
         *widget._s_ROOT   ; eventWidget( )
         *type             ; eventType( )
         *item             ; eventItem( )
         *data             ; eventData( )
      EndStructure
      Structure _s_BINDDATA Extends _s_EVENTDATA
         *function.EventFunc
      EndStructure
      Structure _s_EVENT Extends _s_EVENTDATA
         loop.b
         mask.q
         List binds._s_BINDDATA( )
         List queues._s_EVENTDATA( ) 
      EndStructure
      
      ;--     GUI
      Structure _s_GUI
         fontID.i                         ; current drawing fontID
                                              ;
         *drawingroot._s_ROOT
         *root._s_ROOT                 ; enumerate root
         *widget._s_WIDGET             ; enumerate widget
         *popup._s_WIDGET
         *opened._s_PARENT             ; last opened-list element
         
         mouse._s_mouse                ; mouse( )\
         keyboard._s_KEYBOARD          ; keyboard( )\
         Sticky._s_STICKY              ; sticky( )\
         event._s_EVENT
         
         List *__widgets._s_WIDGET( )  ; __widgets( )
      EndStructure
      ;}
      
      ;Debug SizeOf(_s_WIDGET) ; 5952 - cursor 5924 - color 3924
   EndDeclareModule
   
   Module Structures
      
   EndModule
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 513
; FirstLine = 503
; Folding = ---------n--
; Optimizer
; EnableXP