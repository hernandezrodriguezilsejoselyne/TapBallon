local json = require("json")
local filePath = system.pathForFile("puntuacion.json", system.DocumentsDirectory)

-- Grupo principal para poder limpiar la pantalla fácilmente
local grupoJuego = display.newGroup()

-- Variables de estado
local puntuacion, velocidad, direccionX, direccionY, tiempoRestante, juegoActivo
local marcador, cronometroTexto, textoHS, circulo, timerCronometro

-- 1. FUNCIONES DE PERSISTENCIA
local function cargarHighScore()
    local file = io.open(filePath, "r")
    if file then
        local contenido = file:read("*a")
        io.close(file)
        local datos = json.decode(contenido)
        return datos.highScore or 0
    end
    return 0
end

local function guardarHighScore(nuevaPuntuacion)
    local datos = { highScore = nuevaPuntuacion }
    local file = io.open(filePath, "w")
    if file then
        file:write(json.encode(datos))
        io.close(file)
    end
end

local highscoreActual = cargarHighScore()

-- 2. LÓGICA DE MOVIMIENTO Y TOQUE
local function moverCirculo()
    if juegoActivo then
        circulo.x = circulo.x + (velocidad * direccionX)
        circulo.y = circulo.y + (velocidad * direccionY)

        if circulo.x >= display.contentWidth - 40 or circulo.x <= 40 then direccionX = -direccionX end
        if circulo.y >= display.contentHeight - 40 or circulo.y <= 40 then direccionY = -direccionY end
    end
end

local function tocarCirculo(event)
    if event.phase == "began" and juegoActivo then
        puntuacion = puntuacion + 1
        marcador.text = "Puntos: " .. puntuacion
        circulo.x = math.random(80, display.contentWidth - 80)
        circulo.y = math.random(80, display.contentHeight - 80)
        if puntuacion % 10 == 0 then velocidad = velocidad + 1 end
    end
    return true
end

-- 3. FUNCIÓN DE REINICIO
local iniciarJuego -- Definimos la firma para poder llamarla después

local function reiniciar(event)
    if event.phase == "ended" then
        -- Limpiar todo el grupo visual anterior
        display.remove(grupoJuego)
        grupoJuego = display.newGroup()
        
        -- Cancelar el timer actual si existe
        if timerCronometro then timer.cancel(timerCronometro) end
        
        -- Quitar el listener de movimiento para no duplicarlo
        Runtime:removeEventListener("enterFrame", moverCirculo)
        
        -- Volver a iniciar
        iniciarJuego()
    end
    return true
end

-- 4. FINALIZAR JUEGO Y MOSTRAR BOTÓN
local function actualizarCronometro()
    tiempoRestante = tiempoRestante - 1
    cronometroTexto.text = "Tiempo: " .. tiempoRestante
    
    if tiempoRestante <= 0 then
        juegoActivo = false
        Runtime:removeEventListener("enterFrame", moverCirculo)
        
        if puntuacion > highscoreActual then
            highscoreActual = puntuacion
            guardarHighScore(puntuacion)
            textoHS.text = "Record: " .. highscoreActual
        end

        -- Texto de Fin
        local finTexto = display.newText(grupoJuego, "¡TIEMPO AGOTADO!", display.contentCenterX, display.contentCenterY - 50, native.systemFont, 20)
        finTexto:setFillColor(1, 1, 0)

        -- BOTÓN DE REINICIO
        local botonRect = display.newRect(grupoJuego, display.contentCenterX, display.contentCenterY + 50, 200, 60)
        botonRect:setFillColor(0.2, 0.6, 0.2)
        
        local botonTexto = display.newText(grupoJuego, "REINTENTAR", display.contentCenterX, display.contentCenterY + 50, native.systemFont, 25)
        
        botonRect:addEventListener("touch", reiniciar)
    end
end

-- 5. FUNCIÓN PARA INICIALIZAR EL ESTADO
iniciarJuego = function()
    -- Reset de variables
    puntuacion = 0
    velocidad = 3
    direccionX = 1
    direccionY = 1
    tiempoRestante = 30
    juegoActivo = true

    -- Crear Fondo (Dentro del grupo)
    local fondo = display.newImageRect(grupoJuego, "verde.png", display.contentWidth, display.contentHeight)
    fondo.x = display.contentCenterX; fondo.y = display.contentCenterY

    -- UI (Dentro del grupo)
    marcador = display.newText(grupoJuego, "Puntos: 0", display.contentCenterX, 40, native.systemFont, 30)
    cronometroTexto = display.newText(grupoJuego, "Tiempo: " .. tiempoRestante, display.contentCenterX, 80, native.systemFont, 30)
    cronometroTexto:setFillColor(1, 0, 0)
    
    textoHS = display.newText(grupoJuego, "Record: " .. highscoreActual, display.contentCenterX, 120, native.systemFont, 20)
    textoHS:setFillColor(1, 0.8, 0)

    -- Círculo (Dentro del grupo)
    circulo = display.newImageRect(grupoJuego, "circulo.png", 80, 80)
    circulo.x = display.contentCenterX; circulo.y = display.contentCenterY
    circulo:addEventListener("touch", tocarCirculo)

    -- Eventos
    Runtime:addEventListener("enterFrame", moverCirculo)
    timerCronometro = timer.performWithDelay(1000, actualizarCronometro, tiempoRestante)
end

-- Iniciar por primera vez
iniciarJuego()