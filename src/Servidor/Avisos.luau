-- Los mensajes entre el servidor y los jugadores.
-- Accion: un jugador pide hacer algo. Efecto: el servidor avisa qué dibujar. Noticia: una línea
-- en el chat (ver Cliente/Noticias).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LEJOS = 400 -- a quien esté a más de estos studs no se le avisa

local eventos = Instance.new("Folder")
eventos.Name = "Eventos"
local accion = Instance.new("RemoteEvent")
accion.Name = "Accion"
accion.Parent = eventos
local efecto = Instance.new("RemoteEvent")
efecto.Name = "Efecto"
efecto.Parent = eventos
local noticia = Instance.new("RemoteEvent")
noticia.Name = "Noticia"
noticia.Parent = eventos
eventos.Parent = ReplicatedStorage

local Avisos = {}

Avisos.Accion = accion

-- Solo se avisa a quien está cerca: en el resto del planeta ni se ve ni se oye.
function Avisos.Efecto(tipo: string, datos: { [string]: any })
	local quien = datos.Personaje or datos.Objetivo
	local lugar = if quien then quien:GetPivot().Position else datos.Posicion or datos.Centro or datos.Desde
	for _, jugador in Players:GetPlayers() do
		local personaje = jugador.Character
		if personaje and (personaje:GetPivot().Position - lugar).Magnitude < LEJOS then
			efecto:FireClient(jugador, tipo, datos)
		end
	end
end

-- Algo que solo ve un jugador.
function Avisos.Solo(jugador: Player, tipo: string, datos: { [string]: any })
	efecto:FireClient(jugador, tipo, datos)
end

-- Se lo dice a uno o, sin decir a quién, a todos.
function Avisos.Decir(texto: string, jugador: Player?)
	if jugador then
		noticia:FireClient(jugador, texto)
	else
		noticia:FireAllClients(texto)
	end
end

return Avisos
