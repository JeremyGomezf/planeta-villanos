-- Lo que se cuenta en el chat de Roblox: a quién le toca una tierra, con quién vas y si no se pudo
-- leer tu partida. En ese caso esta visita no se guarda, para no borrar lo que ya tenías.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

local jugador = Players.LocalPlayer
local canal = TextChatService:WaitForChild("TextChannels"):WaitForChild("RBXGeneral") :: TextChannel

local function decir(texto: string)
	canal:DisplaySystemMessage(texto)
end

ReplicatedStorage:WaitForChild("Eventos"):WaitForChild("Noticia").OnClientEvent:Connect(decir)

while jugador:GetAttribute("SinGuardar") == nil do
	jugador:GetAttributeChangedSignal("SinGuardar"):Wait()
end
if jugador:GetAttribute("SinGuardar") then
	decir("No se pudo leer tu partida guardada. Lo que hagas en esta visita no se guardará.")
end
