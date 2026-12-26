-- Con quién va cada jugador: por su cuenta, en un escuadrón de hasta cuatro amigos o con uno de
-- los dos bandos. Los que van juntos no se hacen daño. Los bandos son los equipos de Roblox, así
-- que salen en la lista de jugadores. El escuadrón se arma escribiendo /escuadron y un nombre en
-- el chat, y dura lo que dure la visita.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")
local TextChatService = game:GetService("TextChatService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Ajustes = require(Compartido:WaitForChild("Ajustes"))
local Planeta = require(Compartido:WaitForChild("Planeta"))
local Avisos = require(script.Parent.Avisos)
local Combatiente = require(script.Parent.Combatiente)
local Perfiles = require(script.Parent.Perfiles)

local COLORES = {
	Conquistadores = BrickColor.new("Crimson"),
	Renegados = BrickColor.new("Bright bluish green"),
}
local SEGURA = "Colinas Tranquilas" -- ahí los jugadores no se hacen daño
local AMIGOS = 4 -- los que caben en un escuadrón
local SUERTE = 1.5 -- quien va solo encuentra más cosas

local equipos: { [Player]: string } = {}
local escuadrones: { [string]: string } = {} -- del nombre que le pusieron al de su equipo
local cuantos = 0

for bando in Ajustes.Bandos do
	local equipo = Instance.new("Team")
	equipo.Name = bando
	equipo.TeamColor = COLORES[bando]
	equipo.AutoAssignable = false
	equipo.Parent = Teams
end

local Bandos = {}

local function suyo(jugador: Player): string
	return "Jugador" .. jugador.UserId
end

function Bandos.Equipo(jugador: Player): string
	return equipos[jugador] or suyo(jugador)
end

-- El bando con el que pelea, si pelea con alguno.
function Bandos.De(jugador: Player): string?
	local equipo = equipos[jugador]
	return if equipo and Ajustes.Bandos[equipo] then equipo else nil
end

function Bandos.Suerte(jugador: Player): number
	return if Bandos.Equipo(jugador) == suyo(jugador) then SUERTE else 1
end

local function cambiar(jugador: Player, equipo: string?)
	equipos[jugador] = equipo
	local bando = Bandos.De(jugador)
	jugador.Team = if bando then Teams[bando] else nil
	Perfiles.De(jugador).Bando = bando
	local c = Combatiente.Obtener(jugador.Character)
	if c then
		Combatiente.CambiarEquipo(c, Bandos.Equipo(jugador))
	end
end

-- Se une a un bando o, si ya era el suyo, lo deja.
function Bandos.Elegir(jugador: Player, bando: string)
	cambiar(jugador, if Bandos.De(jugador) ~= bando then bando else nil)
end

local function los(equipo: string): { Player }
	local lista = {}
	for jugador, otro in equipos do
		if otro == equipo then
			table.insert(lista, jugador)
		end
	end
	return lista
end

local function escuadron(jugador: Player, nombre: string)
	if nombre == "" then
		cambiar(jugador, nil)
		Avisos.Decir("Vas por tu cuenta.", jugador)
		return
	end
	local equipo = escuadrones[nombre]
	if not equipo then
		cuantos += 1
		equipo = "Escuadron" .. cuantos
		escuadrones[nombre] = equipo
	end
	if equipos[jugador] ~= equipo then
		if #los(equipo) >= AMIGOS then
			Avisos.Decir("Ese escuadrón ya está completo.", jugador)
			return
		end
		cambiar(jugador, equipo)
	end
	local nombres = {}
	for _, otro in los(equipo) do
		table.insert(nombres, otro.DisplayName)
	end
	for _, otro in los(equipo) do
		Avisos.Decir("En tu escuadrón: " .. table.concat(nombres, ", "), otro)
	end
end

local orden = Instance.new("TextChatCommand")
orden.Name = "Escuadron"
orden.PrimaryAlias = "/escuadron"
orden.SecondaryAlias = "/escuadrón"
orden.Triggered:Connect(function(origen: TextSource, texto: string)
	local jugador = Players:GetPlayerByUserId(origen.UserId)
	local nombre = string.match(texto, "^%S+%s*(.-)%s*$") or ""
	if jugador then
		escuadron(jugador, string.lower(string.sub(nombre, 1, 40)))
	end
end)
orden.Parent = TextChatService

local function alEntrar(jugador: Player)
	local bando = Perfiles.De(jugador).Bando
	if bando and Ajustes.Bandos[bando] and jugador.Parent and not equipos[jugador] then
		cambiar(jugador, bando)
	end
end
Players.PlayerAdded:Connect(alEntrar)
for _, jugador in Players:GetPlayers() do
	task.spawn(alEntrar, jugador)
end
Players.PlayerRemoving:Connect(function(jugador)
	equipos[jugador] = nil
end)

-- Quién está en la ciudad segura.
task.spawn(function()
	while true do
		for _, jugador in Players:GetPlayers() do
			local c = Combatiente.Obtener(jugador.Character)
			if c then
				local aqui = c.Raiz.Position
				local tierra = Planeta.En(aqui)
				c.EnPaz = tierra.Nombre == SEGURA and Planeta.Falta(tierra, aqui) < 0
				c.Modelo:SetAttribute("EnPaz", c.EnPaz) -- para las pantallas
			end
		end
		task.wait(0.5)
	end
end)

return Bandos
