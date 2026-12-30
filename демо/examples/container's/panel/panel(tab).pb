

IncludePath "../../../../"
XIncludeFile "widgets.pbi"

;- EXAMPLE
CompilerIf #PB_Compiler_IsMainFile
   EnableExplicit
   UseWidgets( )
   
   Global._s_WIDGET *g
   
   Define img_new  = LoadImage(#PB_Any, #PB_Compiler_Home + "examples/sources/Data/ToolBar/New.png")
   Define img_open = LoadImage(#PB_Any, #PB_Compiler_Home + "examples/sources/Data/ToolBar/Open.png")
   Define img_save = LoadImage(#PB_Any, #PB_Compiler_Home + "examples/sources/Data/ToolBar/Save.png")
   
   If DesktopResolutionX() = 2.0
      ResizeImage(img_new,  32, 32)
      ResizeImage(img_open, 32, 32)
      ResizeImage(img_save, 32, 32)
   EndIf
   
   img_new  = -1
   img_save = -1
   
   ; Базовые параметры сетки
   Define pad     = 5  ; Единый отступ от краёв и зазор между панелями
   Define frame_g = 10  ; Толщина рамки контейнера *g
   
   Define w1 = 150      ; Ширина узкой панели
   Define h1 = 120      ; Высота невысокой панели
   Define w2 = w1 * 2 + pad ; Ширина широкой панели (2 узких + зазор между ними = 300)
   Define h2 = h1 * 2 + pad ; Высота высокой панели (2 невысоких + зазор между ними = 300)
   
   ; Внутренняя область контейнера *g: две колонки по w2 и два ряда по h2 + три отступа (слева, по центру, справа)
   Define inner_w = w2 * 2 + pad * 3
   Define inner_h = h2 * 2 + pad * 3
   
   ; Итоговый размер окна: внутренняя область + рамка *g с двух сторон + внешние отступы от окна
   Define w = inner_w + (frame_g + pad) * 2
   Define h = inner_h + (frame_g + pad) * 2
   
   If Open(0, 270, 100, w, h, "Change tab location")
      
      *g = Container(pad, pad, w - pad * 2, h - pad * 2) 
      SetFrame(*g, frame_g)
      SetBackColor(*g, $BBB5DF)
      ; Левая колонка, верхний ряд: две горизонтальные панели (w2 x h1)
      *g = Panel(pad, pad, w2, h1) 
      AddItem(*g, 0, "1", img_new)
      Button(0, 0, GetAttribute(*g, #PB_Panel_ItemWidth), GetAttribute(*g, #PB_Panel_ItemHeight), "resize full inner size")
      AddItem(*g, 1, "top (default)", img_open, #PB_ToolBar_Normal)
      AddItem(*g, 2, "2g", img_save)
      CloseList() ; *g
      
      *g = Panel(pad, h1 + pad * 2, w2, h1, #__Panel_Bottom)
      AddItem(*g, 0, "1", img_new)
      Button(0, 0, GetAttribute(*g, #PB_Panel_ItemWidth), GetAttribute(*g, #PB_Panel_ItemHeight), "resize full inner size", #__FLAG_Invert)
      AddItem(*g, 1, "bottom (horz)", img_open, #PB_ToolBar_Normal)
      AddItem(*g, 2, "2g", img_save)
      CloseList() ; *g
      
      ; Правая колонка, верхний ряд: две вертикальные панели (w1 x h2)
      *g = Panel(w2 + pad * 2, pad, w1, h2, #__Panel_Left | #__FLAG_Vertical)
      AddItem(*g, 0, "1", img_new)
      Button(0, 0, GetAttribute(*g, #PB_Panel_ItemWidth), GetAttribute(*g, #PB_Panel_ItemHeight), "resize full inner size", #__FLAG_Vertical)
      AddItem(*g, 1, "left (vertical)", img_open, #PB_ToolBar_Normal)
      AddItem(*g, 2, "2g", img_save)
      CloseList() ; *g
      
      *g = Panel(w2 + w1 + pad * 3, pad, w1, h2, #__Panel_Right | #__FLAG_Vertical)
      AddItem(*g, 0, "1", img_new)
      Button(0, 0, GetAttribute(*g, #PB_Panel_ItemWidth), GetAttribute(*g, #PB_Panel_ItemHeight), "resize full inner size", #__FLAG_Vertical | #__FLAG_Invert)
      AddItem(*g, 1, "right (vertical)", img_open)
      AddItem(*g, 2, "2g", img_save)
      CloseList() ; *g
      
      
       ; Левая колонка, верхний ряд: две горизонтальные панели (w2 x h1)
      *g = Panel(pad, h2 + pad * 2, w2, h1, #__FLAG_Vertical ) 
      AddItem(*g, 0, "1", img_new)
      Button(0, 0, GetAttribute(*g, #PB_Panel_ItemWidth), GetAttribute(*g, #PB_Panel_ItemHeight), "resize full inner size")
      AddItem(*g, 1, "top (default)", img_open, #PB_ToolBar_Normal)
      AddItem(*g, 2, "2g", img_save)
      CloseList() ; *g
      
      *g = Panel(pad, h2 + h1 + pad * 3, w2, h1, #__FLAG_Vertical |  #__Panel_Bottom)
      AddItem(*g, 0, "1", img_new)
      Button(0, 0, GetAttribute(*g, #PB_Panel_ItemWidth), GetAttribute(*g, #PB_Panel_ItemHeight), "resize full inner size", #__FLAG_Invert)
      AddItem(*g, 1, "bottom (horz)", img_open, #PB_ToolBar_Normal)
      AddItem(*g, 2, "2g", img_save)
      CloseList() ; *g
      
      ; Правая колонка, нижний ряд: две панели с горизонтальными вкладками сбоку (w1 x h2)
      *g = Panel(w2 + pad * 2, h2 + pad * 2, w1, h2, #__Panel_Left)
      SetBackColor(*g, $BBDFB5)
      AddItem(*g, 0, "1", img_new)
      ScrollArea(10, 10, 140, 140, 180, 180, 1) 
      Button(10, 10, 40, 40, "")
      CloseList()
      AddItem(*g, 1, "open (left)", img_open, #PB_ToolBar_Normal)
      AddItem(*g, 2, "2g", img_save)
      CloseList() ; *g
      
      *g = Panel(w2 + w1 + pad * 3, h2 + pad * 2, w1, h2, #__Panel_Right)
      SetBackColor(*g\tabbar, $BBDFB5)
      AddItem(*g, 0, "1", img_new)
      AddItem(*g, 1, "open (right)", img_open, #PB_ToolBar_Normal)
      AddItem(*g, 2, "2g", img_save)
      CloseList() ; *g
      
      
      ; ; ;       
; ; ;       ;       Debug ""+*g\clip_x() +" "+*g\clip_y() +" "+*g\clip_width() +" "+*g\clip_height()
; ; ; ;       Debug ""+*g\clip_ix() +" "+*g\clip_iy() +" "+*g\clip_iwidth() +" "+*g\clip_iheight()
; ; ; ; ;       Debug ""+*g\tabbar\clip_x() +" "+*g\tabbar\clip_y() +" "+*g\tabbar\clip_width() +" "+*g\tabbar\clip_height()
; ; ; ; ;       Debug ""+*g\tabbar\clip_ix() +" "+*g\tabbar\clip_iy() +" "+*g\tabbar\clip_iwidth() +" "+*g\tabbar\clip_iheight()
; ; ;       

      Repeat
         Select WaitWindowEvent()
            Case #PB_Event_CloseWindow
               Break
         EndSelect
      ForEver
   EndIf
CompilerEndIf

; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 105
; FirstLine = 89
; Folding = -
; EnableXP
; DPIAware