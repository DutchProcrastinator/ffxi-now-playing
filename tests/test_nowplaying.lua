-- Runs the add-on against a stand-in Windower: luajit tests/test_nowplaying.lua
local events, last, box, saved = {}, {}, {visible = false}, 0
local player, info, party = {status = 0, name = 'Hero'}, {logged_in = true, time = 720, mog_house = false}, {party1_count = 1}
local zone = {['Day Music'] = 109, ['Night Music'] = 110, ['Solo Combat Music'] = 101,
              ['Party Combat Music'] = 215, ['Mount Music'] = 84}
local names = {}
for _, id in ipairs({84, 101, 109, 110, 212, 215, 900}) do names[id] = {en = 'Song ' .. id} end

-- Packets are raw strings, as in Windower; parsing looks up their fields.
local fields, count = {}, 0
local function raw(t)
    count = count + 1
    local data = 'packet ' .. count
    fields[data] = t
    return data
end

windower = {
    windower_path = '/nonexistent/', addon_path = '/nonexistent/addon/', add_to_chat = function() end,
    packets = {last_incoming = function(id) return last[id] end},
    register_event = function(name, f) events[name] = f end,
    ffxi = {get_player = function() return player end, get_info = function() return info end,
            get_party = function() return party end},
}
package.preload.config = function()
    return {load = function(d) d.save = function() saved = saved + 1 end return d end}
end
package.preload.texts = function()
    return {new = function()
        function box:show() self.visible = true end
        function box:hide() self.visible = false end
        return box
    end}
end
package.preload.packets = function() return {parse = function(_, data) return fields[data] end} end
package.preload.resources = function() return {music = names} end

-- MountMuzzle's settings file, and the add-on's own state file.
local muzzle_xml = '<global><muzzle>zone</muzzle></global>'
local state
io.open = function(path, mode)
    local is_state = path:match('state%.txt$')
    if is_state and mode == 'w' then
        state = ''
        return {write = function(_, ...) state = state .. table.concat({...}) end, close = function() end}
    end
    local text = muzzle_xml
    if is_state then text = state end
    if not text then return nil end
    return {read = function() return text end, close = function() end}
end

local clock = 0
os.clock = function() clock = clock + 1 return clock end

local function load_addon()
    events, _addon = {}, {}
    dofile((arg[0]:match('^(.*)/') or '.') .. '/../nowplaying/nowplaying.lua')
    events.load()
end
local function visit(time)
    local t = {['Timestamp 1'] = time, ['Timestamp 2'] = time, Zone = 100, Player = 1}
    for k, v in pairs(zone) do t[k] = v end
    return raw(t)
end
local function change(type, song) return raw({['BGM Type'] = type, ['Song ID'] = song}) end

local function shows(want, what)
    events.prerender()
    local got = box.visible and box.title or nil
    assert(got == want, what .. ': got ' .. tostring(got))
    print('ok', what)
end
local function chunk(id, data) events['incoming chunk'](id, data, data) end

last[0x00A] = visit(1)
load_addon()
shows('Song 109', 'loaded in a zone, day')
info.time = 1200; shows('Song 110', 'night'); info.time = 720
player.status = 1; shows('Song 101', 'solo fight')
party.party1_count = 3; shows('Song 215', 'party fight')
player.status = 85; shows('Song 109', 'mounted, MountMuzzle set to zone')
player.status = 5; shows('Song 84', 'chocobo')
player.status = 4; shows(nil, 'cutscene')
player.status = 0; chunk(0x05F, change(0, 900)); shows('Song 900', 'music change')
chunk(0x05F, change(0, 999)); shows('Track #999', 'unknown ID')
chunk(0x00B, ''); shows(nil, 'zoning')
chunk(0x00A, visit(2)); shows('Song 109', 'new zone')
events['addon command']('hide'); shows(nil, 'hide')
events['addon command']('show'); shows('Song 109', 'show')
assert(saved == 2, 'show and hide are saved')
events.logout(); shows(nil, 'logout')

-- Reloading.
local function reload() events.unload() load_addon() end
last[0x05F] = change(0, 900)
state = nil
load_addon(); shows('Song 109', 'old change from an earlier zone is ignored')
last[0x05F] = change(0, 212); chunk(0x05F, last[0x05F])
last[0x05F] = change(6, 215); chunk(0x05F, last[0x05F])
reload(); shows('Song 212', 'changes of this zone survive a reload')
events.unload(); last[0x05F] = change(0, 900); load_addon()
shows('Song 900', 'change while unloaded')
events.unload(); last[0x00A] = visit(3); load_addon()
shows('Song 109', 'new zone while unloaded')

-- Fishing music only while fishing.
chunk(0x05F, change(7, 900))
for _, status in ipairs({44, 47, 48}) do player.status = status; shows('Song 109', 'not fishing: ' .. status) end
for _, status in ipairs({38, 43, 50, 62}) do player.status = status; shows('Song 900', 'fishing: ' .. status) end

-- MountMuzzle.
player.status = 5; chunk(0x05F, change(4, 9999)); shows(nil, 'silent chocobo')
chunk(0x05F, change(4, 84))
player.status = 85; shows('Song 109', 'global muzzle')
muzzle_xml = '<global><muzzle>zone</muzzle></global><hero><muzzle>chocobo</muzzle></hero>'
shows('Song 212', "character's own muzzle, changed while riding")
muzzle_xml = '<global><muzzle>silent</muzzle></global>'; shows(nil, 'silent muzzle')
