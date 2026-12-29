-- Copyright (C) 2026 DutchProcrastinator
-- SPDX-License-Identifier: GPL-3.0-or-later

_addon.name = 'NowPlaying'
_addon.author = 'DutchProcrastinator'
_addon.version = '1.0'
_addon.commands = {'nowplaying', 'np'}

local config = require('config')
local texts = require('texts')
local packets = require('packets')
local res = require('resources')

local settings = config.load({
    show = true,
    display = {
        pos = {x = 20, y = 300},
        bg = {alpha = 0, visible = false},
        padding = 4,
        text = {font = 'Arial', size = 11, stroke = {width = 1}},
    },
})
local box = texts.new('Music: ${title|}', settings.display, settings)

-- Music types, as numbered in packet 0x05F.
local DAY, NIGHT, SOLO, PARTY, MOUNT, DEAD, MOG, FISHING = 0, 1, 2, 3, 4, 5, 6, 7
local zone_fields = {
    [DAY] = 'Day Music', [NIGHT] = 'Night Music', [SOLO] = 'Solo Combat Music',
    [PARTY] = 'Party Combat Music', [MOUNT] = 'Mount Music',
}
local songs = {}      -- music type -> song ID, for the current zone
local zoning = false
local muzzle          -- MountMuzzle's choice, read when a mount starts
local last_check = 0

local function zone_in(data)
    local packet = packets.parse('incoming', data)
    songs = {}
    for type, field in pairs(zone_fields) do
        songs[type] = packet[field]
    end
    zoning = false
end

local function music_change(data)
    local packet = packets.parse('incoming', data)
    songs[packet['BGM Type']] = packet['Song ID']
end

-- MountMuzzle replaces the mount music, so what the server sends isn't what plays.
local function read_muzzle()
    local file = io.open(windower.windower_path .. 'addons/MountMuzzle/data/settings.xml', 'r')
    if not file then return nil end
    local text = file:read('*a')
    file:close()
    return text:match('<muzzle>(%a+)</muzzle>')
end

local muzzle_songs = {silent = false, zone = 0, mount = 84, chocobo = 212}

local function current_song()
    local player = windower.ffxi.get_player()
    local info = windower.ffxi.get_info()
    if not player or not info.logged_in then return nil end
    local status = player.status

    local mounted = status == 5 or status == 85
    if not mounted then muzzle = nil end

    if status == 4 then return nil end  -- cutscenes play their own music

    local day = info.time >= 6 * 60 and info.time < 18 * 60
    local idle = songs[day and DAY or NIGHT]
    if info.mog_house and songs[MOG] then idle = songs[MOG] end

    if mounted then
        muzzle = muzzle or read_muzzle() or ''
        local song = songs[MOUNT]
        if status == 85 and muzzle_songs[muzzle] ~= nil then song = muzzle_songs[muzzle] end
        if song == false then return nil end
        if song == 0 then return idle end  -- "no mount music": the zone's keeps playing
        return song
    end
    if status == 1 then
        local party = windower.ffxi.get_party()
        return songs[(party and party.party1_count or 1) > 1 and PARTY or SOLO] or idle
    end
    if status == 2 or status == 3 then return songs[DEAD] or idle end
    if status >= 38 and status <= 62 then return songs[FISHING] or idle end
    return idle
end

local function refresh()
    local id = settings.show and not zoning and current_song()
    if not id or id == 0 then
        box:hide()
        return
    end
    local song = res.music[id]
    box.title = song and song.en or ('Track #' .. id)
    box:show()
end

windower.register_event('load', function()
    -- Loaded while already in a zone: use the last packets the game received.
    local zone = windower.packets.last_incoming(0x00A)
    if zone then zone_in(zone) end
    local change = windower.packets.last_incoming(0x05F)
    if change then music_change(change) end
    refresh()
end)

windower.register_event('incoming chunk', function(id, original, modified)
    if id == 0x00A then
        zone_in(modified)
    elseif id == 0x05F then
        music_change(modified)
    elseif id == 0x00B then
        zoning = true
        box:hide()
    end
end)

windower.register_event('prerender', function()
    local now = os.clock()
    if now - last_check < 0.5 then return end
    last_check = now
    refresh()
end)

windower.register_event('logout', function()
    songs = {}
    box:hide()
end)

windower.register_event('addon command', function(command)
    command = command and command:lower()
    if command == 'show' or command == 'hide' then
        settings.show = command == 'show'
        settings:save()
        refresh()
    else
        windower.add_to_chat(207, 'NowPlaying: drag the text to move it. //np hide, //np show')
    end
end)
