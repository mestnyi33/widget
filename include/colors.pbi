
CompilerIf #PB_Compiler_IsMainFile
   CompilerIf Not Defined( structures, #PB_Module )
      XIncludeFile "../structures.pbi"
   CompilerEndIf
CompilerEndIf
;

DeclareModule colors
   Structure _s_PALETTE 
      isdark.b ; #False = активна светлая тема, #True = активна тёмная тема
      light.structures::_s_color
      dark.structures::_s_color
      black.structures::_s_color
      gray.structures::_s_color
      blue.structures::_s_color
      green.structures::_s_color
      red.structures::_s_color
   EndStructure
   
   Global PALETTE._s_PALETTE
   
   Macro _get_colors_( ) 
      colors::PALETTE\light
   EndMacro
   
   Declare   Init()
    ; В DeclareModule colors:
Declare.i GetPalette(DarkMode.b = -1)

Declare.l Extract(SourceColor.l, Factor.f, MakeLight.b = #True)
   Declare   BuildTheme(*C.structures::_s_color, BaseBack.l, AccentColor.l = 0)
EndDeclareModule

Module colors
   ; Проверка яркости цвета (0..255): #True если цвет тёмный
   Procedure.b IsDark(Color.l)
      Protected.l r = Color & $FF
      Protected.l g = (Color >> 8) & $FF
      Protected.l b = (Color >> 16) & $FF
      
      ; Быстрый целочисленный расчёт яркости (0..255) без Float:
      ; (0.299 * R + 0.587 * G + 0.114 * B)
      ProcedureReturn Bool(((r * 77 + g * 150 + b * 29) >> 8) < 128)
   EndProcedure
   
  ; В Module colors:
Procedure.i GetPalette(DarkMode.b = -1)
;    If DarkMode = -1 : DarkMode = PALETTE\isDark : EndIf
;    If DarkMode
   ;   ProcedureReturn @PALETTE\dark
;    Else
  ;  Debug "             "+ PALETTE\light\back
      ProcedureReturn @PALETTE\light
;    EndIf
EndProcedure

   ; Быстрая целочисленная версия изменения яркости цвета
   Procedure.l Extract(SourceColor.l, Factor.f, MakeLight.b = #True)
      If Factor <= 0.0 : ProcedureReturn SourceColor : EndIf
      If Factor > 1.0  : Factor = 1.0 : EndIf
      
      Protected.l f = Int(Factor * 256.0 + 0.5)
      Protected.l r = SourceColor & $FF
      Protected.l g = (SourceColor >> 8) & $FF
      Protected.l b = (SourceColor >> 16) & $FF
      Protected.l a = SourceColor & $FF000000
      
      If MakeLight
         r + (((255 - r) * f) >> 8)
         g + (((255 - g) * f) >> 8)
         b + (((255 - b) * f) >> 8)
      Else
         r - ((r * f) >> 8)
         g - ((g * f) >> 8)
         b - ((b * f) >> 8)
      EndIf
      
      ProcedureReturn r | (g << 8) | (b << 16) | a
   EndProcedure
   
   ; Универсальный генератор всех 4 состояний (0..3) из 1-2 базовых цветов
   Procedure BuildTheme(*C.structures::_s_color, BaseBack.l, AccentColor.l = 0)
      If Not *C : ProcedureReturn : EndIf
      
      ; Извлекаем реальную прозрачность из базового цвета
      Protected.l a = Alpha(BaseBack)
      Protected.l aShift = a << 24
      *C\_alpha = a
      *C\dark = IsDark(BaseBack)

      If IsDark(BaseBack)
         ; === ТЁМНАЯ БАЗА (с чётким контрастом между Normal, Hover и Pressed) ===
         Protected.l accDark = (AccentColor & $00FFFFFF) | aShift
         
         ; 0: По умолчанию (спокойный тёмный)
         *C\front[0] = $00E6E6E6 | aShift
         *C\fore[0]  = Extract(BaseBack, 0.06, #True)  ; Тело чуть светлее подложки (~$FF2C2C2C)
         *C\back[0]  = BaseBack                        ; Фон (~$FF1E1E1E)
         *C\frame[0] = Extract(BaseBack, 0.16, #True)  ; Сдержанная рамка (~$FF424242)
         
         ; 1: Курсор на виджете (Hover — заметно светлее + акцент)
         *C\front[1] = $00FFFFFF | aShift              ; Текст становится ярко-белым
         *C\fore[1]  = Extract(BaseBack, 0.19, #True)  ; Тело заметно светлеет (~$FF484848)
         If AccentColor
            ; Подложка слегка окрашивается акцентом (на 15%), а рамка загорается ярким акцентом
            *C\back[1]  = Extract(accDark, 0.78, #False)
            *C\frame[1] = accDark
         Else
            *C\back[1]  = Extract(BaseBack, 0.12, #True)
            *C\frame[1] = Extract(BaseBack, 0.38, #True)
         EndIf
         
         ; 2: Нажатие на виджет (Pressed — глубокий залитый акцент)
         *C\front[2] = $00FFFFFF | aShift
         If AccentColor
            *C\fore[2]  = Extract(accDark, 0.25, #False) ; Насыщенное тёмно-акцентное тело
            *C\back[2]  = Extract(accDark, 0.45, #False) ; Тёмно-акцентная подложка
            *C\frame[2] = Extract(accDark, 0.20, #True)  ; Яркая вспышка на рамке
         Else
            *C\fore[2]  = Extract(BaseBack, 0.28, #True)
            *C\back[2]  = Extract(BaseBack, 0.22, #True)
            *C\frame[2] = Extract(BaseBack, 0.55, #True)
         EndIf
         
         ; 3: Отключённый виджет (Disabled)
         *C\front[3] = $005A5A5A | aShift
         *C\fore[3]  = Extract(BaseBack, 0.02, #True)
         *C\back[3]  = BaseBack
         *C\frame[3] = Extract(BaseBack, 0.09, #True)
      Else
         ; === СВЕТЛАЯ / ЦВЕТНАЯ ПАСТЕЛЬНАЯ БАЗА (настроено под твой эталон) ===
         Protected.l accLight = (AccentColor & $00FFFFFF) | aShift
         
         ; 0: По умолчанию (спокойная серая рамка, без синевы)
         *C\front[0] = $002C2C2C | aShift
         *C\fore[0]  = Extract(BaseBack, 0.75, #True)  ; -> $FFF8F8F8
         *C\back[0]  = BaseBack                        ; -> $FFE2E2E2
         *C\frame[0] = Extract(BaseBack, 0.45, #False) ; -> спокойная серая рамка $FF7C7C7C
         
         ; 1: Курсор на виджете (мягкая голубая подсветка)
         *C\front[1] = $00000000 | aShift
         *C\fore[1]  = Extract(BaseBack, 0.85, #True)  ; -> $FFFAFAFA
         If AccentColor
            *C\back[1]  = Extract(accLight, 0.82, #True) ; -> $FFFCEADA (нежно-голубой фон)
            *C\frame[1] = Extract(accLight, 0.40, #True) ; -> $FFFFC288 (мягкая голубая рамка)
         Else
            *C\back[1]  = Extract(BaseBack, 0.10, #False)
            *C\frame[1] = Extract(BaseBack, 0.48, #False)
         EndIf
         
         ; 2: Нажатие на виджет (насыщенный акцент)
         *C\front[2] = $00FEFEFE | aShift
         If AccentColor
            *C\fore[2]  = Extract(accLight, 0.35, #True)  ; -> $FFE9BA81
            *C\back[2]  = accLight                        ; -> $FFE89C3D
            *C\frame[2] = Extract(accLight, 0.06, #False) ; -> $FFDC9338
         Else
            *C\fore[2]  = Extract(BaseBack, 0.30, #False)
            *C\back[2]  = Extract(BaseBack, 0.60, #False)
            *C\frame[2] = Extract(BaseBack, 0.75, #False)
         EndIf
         
         ; 3: Отключённый виджет (строгий серый без лишней синевы)
         *C\front[3] = $00BABABA | aShift
         *C\fore[3]  = Extract(BaseBack, 0.55, #True)  ; -> $FFF3F3F3
         *C\back[3]  = BaseBack                        ; -> $FFE2E2E2
         *C\frame[3] = Extract(BaseBack, 0.10, #False) ; -> $FFCCCCCC
      EndIf
      
   EndProcedure
   
   Procedure Init()
      With PALETTE
         BuildTheme(\light, RGBA(226, 226, 226, 255), RGBA(61, 156, 232, 255)) ; Твой эталон Light
         BuildTheme(\dark,  RGBA(60, 60, 60, 255),    RGBA(229, 112, 0, 255))  ; Твой эталон Dark
         BuildTheme(\black, RGBA(20, 20, 23, 255),    0)                       ; Монохромная чёрная
         BuildTheme(\gray,  RGBA(224, 224, 224, 255), 0)                       ; Монохромная серая
         BuildTheme(\green, RGBA(220, 245, 230, 255), RGBA(22, 163, 74, 255))  ; Зелёная
         BuildTheme(\red,   RGBA(252, 228, 228, 255), RGBA(220, 38, 38, 255))  ; Красная
         BuildTheme(\blue,  RGBA(224, 238, 255, 255), RGBA(0, 120, 215, 255))  ; Синяя
         
         ;          ; 1. Светлая (классическая чистая светлая тема с синим акцентом)
         ;         ; BuildTheme(\light, RGBA(243, 244, 246, 255), RGBA(37, 99, 235, 255))
         ;         ; BuildTheme(\light, RGBA(243, 244, 246, 255), RGBA(0, 120, 215, 255)) ; как в Windows
         ;         BuildTheme(\light, RGBA(243, 244, 246, 255), RGBA(0, 102, 204, 255)) ; как в macOS
         ;          
         ;          BuildTheme(\light, RGBA(226, 226, 226, 255), RGBA(61, 156, 232, 255) )
         ;         
         ;          ; 2. Тёмная (современная графитовая тёмная тема с янтарно-оранжевым акцентом)
         ;          BuildTheme(\dark,  RGBA(30, 30, 34, 255),    RGBA(245, 158, 11, 255))
         ; 
         ;          ; 3. Строгая чёрная (глубокий тёмный фон с нейтральным серебристым акцентом)
         ;          BuildTheme(\black, RGBA(20, 20, 23, 255),    0)
         ; 
         ;          ; 4. Офисная серая (спокойный нейтральный серый без ярких цветов)
         ;          BuildTheme(\gray,  RGBA(226, 228, 232, 255), 0)
         ; 
         ;          ; 5. Зелёная (мягкий мятный фон + насыщенный изумрудный акцент)
         ;          BuildTheme(\green, RGBA(220, 245, 230, 255), RGBA(22, 163, 74, 255)) ; RGBA(0, 185, 200, 255)
         ; 
         ;          ; 6. Красная (нежный кораллово-розовый фон + благородный алый акцент)
         ;          BuildTheme(\red,   RGBA(252, 228, 228, 255), RGBA(220, 38, 38, 255))
         ; 
         ;          ; 7. Синяя (воздушный небесный фон + глубокий королевский синий акцент)
         ;          BuildTheme(\blue,  RGBA(224, 238, 255, 255), RGBA(37, 99, 235, 255))
      EndWith
   
        Define *color.structures::_s_color = @PALETTE\light
   Debug "        "+*color\back +"    "+ PALETTE\light\back
   EndProcedure
  
EndModule


colors::Init()

; CompilerSelect #PB_Compiler_OS
;   CompilerCase #PB_OS_Windows
;     CanvasEx()\Scrollbar\Color\Front  = GetSysColor_(#COLOR_SCROLLBAR)
;     CanvasEx()\Scrollbar\Color\Button = GetSysColor_(#COLOR_BTNFACE)
;     CanvasEx()\Scrollbar\Color\Focus  = GetSysColor_(#COLOR_MENUHILIGHT)
;     CanvasEx()\Scrollbar\Color\Hover  = GetSysColor_(#COLOR_ACTIVEBORDER)
;     CanvasEx()\Scrollbar\Color\Arrow  = GetSysColor_(#COLOR_grayTEXT)
;     CanvasEx()\Scrollbar\Color\Back   = GetSysColor_(#COLOR_MENU)
;     CanvasEx()\Color\Gadget           = GetSysColor_(#COLOR_MENU)
;   CompilerCase #PB_OS_MacOS
;     CanvasEx()\Scrollbar\Color\Front  = OSX_NSColorToRGB(CocoaMessage(0, 0, "NSColor grayColor"))
;     CanvasEx()\Scrollbar\Color\Button = OSX_NSColorToRGB(CocoaMessage(0, 0, "NSColor windowBackgroundColor"))
;     CanvasEx()\Scrollbar\Color\Focus  = OSX_NSColorToRGB(CocoaMessage(0, 0, "NSColor selectedControlColor"))
;     CanvasEx()\Scrollbar\Color\Hover  = OSX_NSColorToRGB(CocoaMessage(0, 0, "NSColor grayColor"))
;     CanvasEx()\Scrollbar\Color\Arrow  = OSX_NSColorToRGB(CocoaMessage(0, 0, "NSColor grayColor"))
;     CanvasEx()\Scrollbar\Color\Back   = OSX_NSColorToRGB(CocoaMessage(0, 0, "NSColor windowBackgroundColor"))
;     CanvasEx()\Color\Gadget           = OSX_NSColorToRGB(CocoaMessage(0, 0, "NSColor windowBackgroundColor"))
;   CompilerCase #PB_OS_Linux
;     
; CompilerEndSelect

;     CompilerSelect #PB_Compiler_OS ;{ Color
;       CompilerCase #PB_OS_Windows
;         colors::_get_colors_( )\Front         = GetSysColor_(#COLOR_WINDOWTEXT)
;         colors::_get_colors_( )\Back          = GetSysColor_(#COLOR_WINDOW)
;         colors::_get_colors_( )\Focus         = GetSysColor_(#COLOR_HIGHLIGHT)
;         colors::_get_colors_( )\Gadget        = GetSysColor_(#COLOR_mENU)
;         colors::_get_colors_( )\Button        = GetSysColor_(#COLOR_3DLIGHT)
;         colors::_get_colors_( )\Border        = GetSysColor_(#COLOR_WINDOWFRAME)
;         colors::_get_colors_( )\WordColor     = GetSysColor_(#COLOR_HOTLIGHT)
;         colors::_get_colors_( )\Highlight     = GetSysColor_(#COLOR_HIGHLIGHT)
;         colors::_get_colors_( )\HighlightText = GetSysColor_(#COLOR_HIGHLIGHTTEXT)
;
;       CompilerCase #PB_OS_MacOS
;         colors::_get_colors_( )\Front         = OSX_NSColorToRGBa(CocoaMessage(0, 0, "NSColor textColor"))
;         ;colors::_get_colors_( )\Back          = BlendColor_(OSX_NSColorToRGB(CocoaMessage(0, 0, "NSColor textBackgroundColor")), $FFFFFF, 80)
;         ;colors::_get_colors_( )\back[2]      = OSX_NSColorToRGB(CocoaMessage(0, 0, "NSColor keyboardFocusIndicatorColor"))
;         ;colors::_get_colors_( )\Back         = OSX_NSColorToRGB(CocoaMessage(0, 0, "NSColor windowBackgroundColor"))
;         colors::_get_colors_( )\Back         = OSX_NSColorToRGB(CocoaMessage(0, 0, "NSColor controlBackgroundColor"))
;         colors::_get_colors_( )\frame         = OSX_NSColorToRGBa(CocoaMessage(0, 0, "NSColor grayColor"))
;         ;colors::_get_colors_( )\back[2]       = OSX_NSColorToRGB(CocoaMessage(0, 0, "NSColor selectedTextBackgroundColor"))
;         ;colors::_get_colors_( )\front[2]      = OSX_NSColorToRGB(CocoaMessage(0, 0, "NSColor selectedTextColor"))
;       CompilerCase #PB_OS_Linux
;
;     CompilerEndSelect ;}

CompilerIf #PB_Compiler_IsMainFile
   
   
   ;-
   ; --- НОМЕРА ГАДЖЕТОВ ДЛЯ УДОБСТВА ---
   Enumeration
      #MainCanvas
      #SliderR
      #SliderG
      #SliderB
      #SliderA
      #LabelR
      #LabelG
      #LabelB
      #LabelA
   EndEnumeration
   
   ; --- СТРУКТУРЫ И ЛОГИКА ---
   Structure WidgetPalette
      bgNormal.l 
      bgHover.l 
      bgActive.l 
      bgPressed.l
      
      borderNormal.l 
      borderHover.l 
      borderActive.l 
      borderPressed.l
      
      textNormal.l 
      textHover.l
   EndStructure
   
   Structure WidgetState
      isHover.b
      isActive.b
      isPressed.b
   EndStructure
   
   ; Единая структура для всех элементов UI
   Structure widget
      logX.i : logY.i : logW.i : logH.i ; Логические (исходные) координаты
      physX.i : physY.i : physW.i : physH.i : physRadius.i ; Физические (скалированные) координаты
      Text.s
      color.l
      state.WidgetState
   EndStructure
   
   Global MainBtn.widget
   ; Круглые селекторы цвета (теперь как массив виджетов со своими координатами)
   Global Dim LogSelX.i(2) : LogSelX(0) = 65  : LogSelX(1) = 105 : LogSelX(2) = 145
   Global Dim ColorSels.widget(2)
   ; --- ГЛОБАЛЬНЫЕ ДАННЫЕ И ИНИЦИАЛИЗАЦИЯ ---
   Global ButtonPalette.WidgetPalette
   Global AppFont.i
   Global ActiveColorIndex.i = 0
   
   Procedure.w ClampChannel(value.l)
      If value > 255 : ProcedureReturn 255 : EndIf
      If value < 0   : ProcedureReturn 0   : EndIf
      ProcedureReturn value
   EndProcedure
   
   Procedure CalcWidgetPalette(baseColor.l, *p.WidgetPalette)
      Protected.l r = Red(baseColor), g = Green(baseColor), b = Blue(baseColor), a = Alpha(baseColor)
      Protected.l brightness = (r * 299 + g * 587 + b * 114) / 1000
      
      ; ... обновление слайдеров ...
      SetGadgetState(#SliderR, r)
      SetGadgetState(#SliderG, g)
      SetGadgetState(#SliderB, b)
      SetGadgetState(#SliderA, a)
      
      SetGadgetText(#LabelR, "R: "+Str(r))
      SetGadgetText(#LabelG, "G: "+Str(g))
      SetGadgetText(#LabelB, "B: "+Str(b))
      SetGadgetText(#LabelA, "A: "+Str(a))
      
      *p\bgNormal = baseColor
      
      If brightness > 128
         ; === БАЗА СВЕТЛАЯ (работаем в сторону затемнения) ===
         *p\bgHover       = Colors::Extract(baseColor, 0.08, #False) ; Чуть темнее (8%)
         *p\bgActive      = Colors::Extract(baseColor, 0.15, #False) ; Активный (15%)
         *p\bgPressed     = Colors::Extract(baseColor, 0.25, #False) ; Нажатый (25%)
         
         *p\borderNormal  = Colors::Extract(baseColor, 0.22, #False)
         *p\borderHover   = Colors::Extract(baseColor, 0.40, #False)
         *p\borderActive  = Colors::Extract(baseColor, 0.50, #False)
         *p\borderPressed = *p\borderActive
         
         *p\textNormal    = RGBA(35, 35, 40, a)
         *p\textHover     = RGBA(0, 0, 0, a)
      Else
         ; === БАЗА ТЁМНАЯ (работаем в сторону осветления) ===
         *p\bgHover       = Colors::Extract(baseColor, 0.08, #True)  ; Чуть светлее (8%)
         *p\bgActive      = Colors::Extract(baseColor, 0.14, #True)  ; Активный (14%)
         *p\bgPressed     = Colors::Extract(baseColor, 0.20, #True)  ; Нажатый (20%)
         
         *p\borderNormal  = Colors::Extract(baseColor, 0.18, #True)
         *p\borderHover   = Colors::Extract(baseColor, 0.35, #True)
         *p\borderActive  = Colors::Extract(baseColor, 0.45, #True)
         *p\borderPressed = *p\borderActive
         
         *p\textNormal    = RGBA(235, 235, 240, a)
         *p\textHover     = RGBA(255, 255, 255, a)
      EndIf
   EndProcedure
   
   ; Универсальная функция проверки мыши по физическим координатам структуры
   Procedure.b CheckMouseInWidget(*w.widget, mx.i, my.i)
      ProcedureReturn Bool(mx >= *w\physX And mx <= *w\physX + *w\physW And my >= *w\physY And my <= *w\physY + *w\physH)
   EndProcedure
   
   ; --- ФУНКЦИИ ОТРИСОВКИ ---
   Procedure DrawButton(*w.widget, *palette.WidgetPalette, fontID.i = 0)
      If fontID : DrawingFont(fontID) : EndIf
      Protected.i textWidth = TextWidth(*w\text)
      Protected.i textHeight = TextHeight(*w\text)
      Protected.l currentBg, currentBorder, currentText
      
      If *w\state\isPressed And *w\state\isHover
         currentBg = *palette\bgPressed : currentBorder = *palette\borderPressed : currentText = *palette\textNormal
      ElseIf *w\state\isHover
         currentBg = *palette\bgHover   : currentBorder = *palette\borderHover   : currentText = *palette\textHover
      ElseIf *w\state\isActive
         currentBg = *palette\bgActive  : currentBorder = *palette\borderActive  : currentText = *palette\textNormal
      Else
         currentBg = *palette\bgNormal  : currentBorder = *palette\borderNormal  : currentText = *palette\textNormal
      EndIf
      
      DrawingMode(#PB_2DDrawing_AlphaBlend)
      RoundBox(*w\physX, *w\physY, *w\physW, *w\physH, *w\physRadius, *w\physRadius, currentBg)
      
      DrawingMode(#PB_2DDrawing_AlphaBlend | #PB_2DDrawing_Outlined)
      RoundBox(*w\physX, *w\physY, *w\physW, *w\physH, *w\physRadius, *w\physRadius, currentBorder)
      
      DrawingMode(#PB_2DDrawing_AlphaBlend | #PB_2DDrawing_Transparent)
      DrawText(*w\physX + (*w\physW - textWidth) / 2, *w\physY + (*w\physH - textHeight) / 2, *w\text, currentText)
   EndProcedure
   
   ; Процедура пересчета ВСЕХ метрик разом
   Procedure ApplyLayoutDPI()
      ; Масштабируем главную кнопку
      MainBtn\physX = DesktopScaledX(MainBtn\logX)
      MainBtn\physY = DesktopScaledY(MainBtn\logY)
      MainBtn\physW = DesktopScaledX(MainBtn\logW)
      MainBtn\physH = DesktopScaledY(MainBtn\logH)
      MainBtn\physRadius = DesktopScaledX(6)
      
      ; Масштабируем селекторы в цикле
      Define i
      For i = 0 To 2
         ColorSels(i)\physX = DesktopScaledX(ColorSels(i)\logX)
         ColorSels(i)\physY = DesktopScaledY(ColorSels(i)\logY)
         ColorSels(i)\physW = DesktopScaledX(ColorSels(i)\logW)
         ColorSels(i)\physH = DesktopScaledY(ColorSels(i)\logH)
         ColorSels(i)\physRadius = ColorSels(i)\physW / 2 ; Радиус окружности
      Next
   EndProcedure
   
   ; --- ОБНОВЛЕНИЕ ЭКРАНА ---
   Procedure RefreshCanvas()
      If StartDrawing(CanvasOutput(0))
         Protected.i canvasW = OutputWidth()
         Protected.i canvasH = OutputHeight()
         
         DrawingMode(#PB_2DDrawing_Default)
         Box(0, 0, canvasW, canvasH, RGB(245, 245, 245))
         
         Box(0, DesktopScaledY(45), canvasW, DesktopScaledY(10), RGB(220, 220, 220))
         
         ; 1. Рисуем главную кнопку из структуры
         DrawButton(@MainBtn, @ButtonPalette, FontID(AppFont))
         
         ; 2. Рисуем переключатели цвета из массива структур
         Protected.i i
         For i = 0 To 2
            Protected.i radius = ColorSels(i)\physRadius
            Protected.i centerX = ColorSels(i)\physX + radius
            Protected.i centerY = ColorSels(i)\physY + radius
            
            DrawingMode(#PB_2DDrawing_AlphaBlend)
            Circle(centerX, centerY, radius, ColorSels(i)\color)
            
            DrawingMode(#PB_2DDrawing_AlphaBlend | #PB_2DDrawing_Outlined)
            Circle(centerX, centerY, radius, RGBA(100, 100, 100, 255))
            
            If i = ActiveColorIndex
               DrawingMode(#PB_2DDrawing_AlphaBlend)
               Protected.i dotRadius = DesktopScaledX(3)
               Protected.l dotColor
               If i = 1 : dotColor = RGBA(40, 40, 40, 255) : Else : dotColor = RGBA(255, 255, 255, 255) : EndIf
               Circle(centerX, centerY, dotRadius, dotColor)
            EndIf
         Next i
         
         StopDrawing()
      EndIf
   EndProcedure
   
   
   ; Главная кнопка
   MainBtn\logX = 50 : MainBtn\logY = 30 : MainBtn\logW = 150 : MainBtn\logH = 40 : MainBtn\text = "Тестовый виджет"
   
   Global Dim Colors.l(2) 
   Colors(0) = RGBA(52, 152, 219,160) 
   Colors(1) = RGBA(46, 204, 113, 160) 
   Colors(2) = RGBA(231, 76, 60, 160)
   
   Define i
   For i = 0 To 2
      ColorSels(i)\logX = LogSelX(i)
      ColorSels(i)\logY = 100
      ColorSels(i)\logW = 24
      ColorSels(i)\logH = 24
      ColorSels(i)\color = Colors(i)
   Next
   
   AppFont = LoadFont(#PB_Any, "Segoe UI", 10, #PB_Font_HighQuality)
   
   
   If OpenWindow(0, 0, 0, 500, 160, "Structured DPI Demo", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
      CanvasGadget(0, 0, 0, 250, 160)
      
      
      ContainerGadget(-1, 260,0,250,160)
      ; Добавляем текстовые подписи и трекбары под холстом
      TextGadget(#LabelR, 10,  10, 60, 20, "R: ")
      TrackBarGadget(#SliderR, 20,  30, 30, 125, 0, 255, #PB_TrackBar_Vertical)
      
      TextGadget(#LabelG, 70, 10, 60, 20, "G: ")
      TrackBarGadget(#SliderG, 80, 30, 30, 125, 0, 255, #PB_TrackBar_Vertical)
      
      TextGadget(#LabelB, 130, 10, 60, 20, "B: ")
      TrackBarGadget(#SliderB, 140, 30, 30, 125, 0, 255, #PB_TrackBar_Vertical)
      
      TextGadget(#LabelA, 190, 10, 60, 20, "A: ")
      TrackBarGadget(#SliderA, 200, 30, 30, 125, 0, 255, #PB_TrackBar_Vertical)
      CloseGadgetList()
      
      CalcWidgetPalette( ColorSels(ActiveColorIndex)\color, @ButtonPalette)
      ApplyLayoutDPI()
      RefreshCanvas()
      
      Repeat
         Define Event = WaitWindowEvent()
         
         If Event = #PB_Event_Gadget 
            Select EventGadget() 
               Case #SliderR, #SliderG, #SliderB, #SliderA
                  ; 1. Собираем новый цвет из ползунков
                  Define newColor.l = RGBA(GetGadgetState(#SliderR), GetGadgetState(#SliderG), GetGadgetState(#SliderB), GetGadgetState(#SliderA))
                  
                  ; 2. Сохраняем его в текущий выбранный кружок!
                  ColorSels(ActiveColorIndex)\color = newColor
                  
                  ; 3. Пересчитываем палитру кнопки и перерисовываем холст
                  CalcWidgetPalette(newColor, @ButtonPalette)
                  RefreshCanvas()
                  
                  ;               ; If EventType() = #PB_EventType_Change
                  ;                  ; Debug 444
                  ;                   CalcWidgetPalette( RGBA(GetGadgetState(#SliderR), GetGadgetState(#SliderG), GetGadgetState(#SliderB), GetGadgetState(#SliderA)), @ButtonPalette)
                  ;                   RefreshCanvas()
                  ;                ;EndIf
            EndSelect
            
            If EventGadget() = 0
               Define EventType = EventType()
               Define mx = GetGadgetAttribute(0, #PB_Canvas_MouseX)
               Define my = GetGadgetAttribute(0, #PB_Canvas_MouseY)
               
               Define inBtn.b = CheckMouseInWidget(@MainBtn, mx, my)
               Define needRefresh.b = #False
               
               Select EventType
                  Case #PB_EventType_MouseMove
                     If inBtn
                        If MainBtn\state\isHover = #False
                           MainBtn\state\isHover = #True
                           needRefresh = #True
                        EndIf
                     Else
                        If MainBtn\state\isHover = #True
                           MainBtn\state\isHover = #False
                           needRefresh = #True
                        EndIf
                     EndIf
                     
                  Case #PB_EventType_MouseLeave
                     If MainBtn\state\isHover
                        MainBtn\state\isHover = #False
                        needRefresh = #True
                     EndIf
                     
                  Case #PB_EventType_LeftButtonDown
                     If inBtn
                        MainBtn\state\isPressed = #True
                        needRefresh = #True
                     Else
                        Define i
                        For i = 0 To 2
                           If CheckMouseInWidget(@ColorSels(i), mx, my)
                              If ActiveColorIndex <> i
                                 ActiveColorIndex = i
                                 CalcWidgetPalette(ColorSels(i)\color, @ButtonPalette)
                                 needRefresh = #True
                              EndIf
                              Break
                           EndIf
                        Next i
                     EndIf
                     
                  Case #PB_EventType_LeftButtonUp
                     If MainBtn\state\isPressed
                        MainBtn\state\isPressed = #False
                        If inBtn
                           If MainBtn\state\isActive : MainBtn\state\isActive = #False : Else : MainBtn\state\isActive = #True : EndIf
                        EndIf
                        needRefresh = #True
                     EndIf
               EndSelect
               
               If needRefresh
                  RefreshCanvas()
               EndIf
            EndIf
         EndIf
         
      Until Event = #PB_Event_CloseWindow
   EndIf
   
   ;- --- ПРОВЕРКА НА ВАШИХ ЦВЕТАХ ---
   ; Наш исходный цвет (светло-серый из первого вопроса)
   BaseColor = $ffE2E2E2 
   
   ; 1. Чтобы получить ТОЧНЫЙ темно-серый $ff404040 из $ffE2E2E2, фактор затемнения должен быть ~0.716
   Darkgray = Colors::Extract(BaseColor, 0.716, #False)
   Debug "Получили темно-серый: $" + Hex(Darkgray, #PB_Long) ; Выведет $FF404040
   
   ; 2. Чтобы получить ТОЧНЫЙ светло-серый $ffD3D3D3, мы можем взять стандартный серый ($ff808080)
   ; и применить фактор осветления ~0.65
   Standardgray = $ff808080
   Lightgray = Colors::Extract(Standardgray, 0.65, #True)
   Debug "Получили светло-серый: $" + Hex(Lightgray, #PB_Long) ; Выведет $FFD3D3D3
   
   
   ;- --- РАБОТА С ДРУГИМИ ЦВЕТАМИ (Пример) ---
   
   BlueColor = RGBA(0, 0, 255, 255) ; Чистый синий
   
   ; Делаем светло-синий (небесный)
   LightBlue = Colors::Extract(BlueColor, 0.5, #True)
   Debug "Светло-синий: R=" + Red(LightBlue) + " G=" + Green(LightBlue) + " B=" + Blue(LightBlue)
   
   ; Делаем темно-синий (navy)
   DarkBlue = Colors::Extract(BlueColor, 0.5, #False)
   Debug "Темно-синий: R=" + Red(DarkBlue) + " G=" + Green(DarkBlue) + " B=" + Blue(DarkBlue)
CompilerEndIf
; IDE Options = PureBasic 6.40 (Windows - x64)
; CursorPosition = 50
; FirstLine = 47
; Folding = ----------
; EnableXP