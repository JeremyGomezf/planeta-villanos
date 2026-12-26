-- Los mensajes entre el servidor y los jugadores.
-- Accion: un jugador pide hacer algo. Efecto: el servidor avisa qué dibujar.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local eventos = Instance.new("Folder")
eventos.Name = "Eventos"
local accion = Instance.new("RemoteEvent")
accion.Name = "Accion"
accion.Parent = eventos
local efecto = Instance.new("RemoteEvent")
efecto.Name = "Efecto"
efecto.Parent = eventos
eventos.Parent = ReplicatedStorage

local Avisos = {}

Avisos.Accion = accion

function Avisos.Efecto(tipo: string, datos: { [string]: any })
	efecto:FireAllClients(tipo, datos)
end

return Avisos
