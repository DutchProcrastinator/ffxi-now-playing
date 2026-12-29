-- Runs the add-on against a stand-in Windower: luajit tests/test_nowplaying.lua
local events, last, box, saved = {}, {}, {visible = false}, 0
local player, info, party = {status = 0}, {logged_in = true, time = 720, mog_house = false}, {party1_count = 1}
local zone = {['Day Music'] = 109, ['Night Music'] = 110, ['Solo Combat Music'] = 101,
              ['Party Combat Music'] = 215, ['Mount Music'] = 84}
local names = {}
for _, id in ipairs({84, 101, 109, 110, 212, 215, 900}) do names[id] = {en = 'Song ' .. id} end

windower = {
    windower_path = '/nonexistent/', add_to_chat = function() end,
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
package.preload.packets = function() return {parse = function(_, data) return data end} end
package.preload.resources = function() return {music = names} end

-- MountMuzzle's settings file, read while riding.
io.open = function()
    return {read = function() return '<muzzle>zone</muzzle>' end, close = function() end}
end

local clock = 0
os.clock = function() clock = clock + 1 return clock end

last[0x00A] = zone
_addon = {}
dofile((arg[0]:match('^(.*)/') or '.') .. '/../nowplaying/nowplaying.lua')

local function shows(want, what)
    events.prerender()
    local got = box.visible and box.title or nil
    assert(got == want, what .. ': got ' .. tostring(got))
    print('ok', what)
end
local function chunk(id, data) events['incoming chunk'](id, data, data) end

events.load()
shows('Song 109', 'loaded in a zone, day')
info.time = 1200; shows('Song 110', 'night'); info.time = 720
player.status = 1; shows('Song 101', 'solo fight')
party.party1_count = 3; shows('Song 215', 'party fight')
player.status = 85; shows('Song 109', 'mounted, MountMuzzle set to zone')
player.status = 5; shows('Song 84', 'chocobo')
player.status = 4; shows(nil, 'cutscene')
player.status = 0; chunk(0x05F, {['BGM Type'] = 0, ['Song ID'] = 900}); shows('Song 900', 'music change')
chunk(0x05F, {['BGM Type'] = 0, ['Song ID'] = 999}); shows('Track #999', 'unknown ID')
chunk(0x00B, {}); shows(nil, 'zoning')
chunk(0x00A, zone); shows('Song 109', 'new zone')
events['addon command']('hide'); shows(nil, 'hide')
events['addon command']('show'); shows('Song 109', 'show')
assert(saved == 2, 'show and hide are saved')
events.logout(); shows(nil, 'logout')
