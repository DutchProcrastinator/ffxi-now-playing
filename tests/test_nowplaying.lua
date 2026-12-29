-- Runs the add-on against a stand-in Windower: luajit tests/test_nowplaying.lua
local events, last, box, saved = {}, {}, {visible = false, x = 0, y = 0, width = 0, height = 0}, 0
local player, info, party = {status = 0, name = 'Hero'}, {logged_in = true, time = 720, mog_house = false}, {party1_count = 1}
local zone = {['Day Music'] = 109, ['Night Music'] = 110, ['Solo Combat Music'] = 101,
              ['Party Combat Music'] = 215, ['Mount Music'] = 84}
local names = {[0] = {en = 'No Music'}}
for _, id in ipairs({84, 101, 109, 110, 212, 215, 900}) do names[id] = {en = 'Song ' .. id} end

-- Packets are raw strings, as in Windower; parsing looks up their fields.
local fields, count = {}, 0
local function raw(t, sequence)
    count = count + 1
    sequence = sequence or 0
    local data = 'pk' .. string.char(sequence % 256, math.floor(sequence / 256)) .. count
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
        function box:extents() return self.width, self.height end
        function box:pos(x, y)
            if not x then return self.x, self.y end
            self.x, self.y = x, y
        end
        function box:register_event(name, f) self[name] = f end
        return box
    end}
end
package.preload.packets = function() return {parse = function(_, data) return fields[data] end} end
package.preload.resources = function() return {music = names} end

-- MountMuzzle's settings file, and the add-on's own state file.
local muzzle_xml = '<global><muzzle>zone</muzzle></global>'
local states = {}
io.open = function(path, mode)
    local is_state = path:match('state[_%d]*%.txt$')
    if is_state and mode == 'w' then
        states[path] = ''
        return {write = function(_, ...) states[path] = states[path] .. table.concat({...}) end, close = function() end}
    end
    local text = muzzle_xml
    if is_state then text = states[path] end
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
local function visit(time, sequence, player_id)
    local t = {['Timestamp 1'] = time, ['Timestamp 2'] = time, Zone = 100, Player = player_id or 1}
    for k, v in pairs(zone) do t[k] = v end
    return raw(t, sequence)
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
player.status = 4; shows('Song 109', 'cutscene')
player.status = 0; chunk(0x05F, change(0, 900)); shows('Song 900', 'music change')
chunk(0x05F, change(0, 999)); shows('Track #999', 'unknown ID')
chunk(0x05F, change(0, 0)); shows('None', 'no music')
chunk(0x05F, change(0, 999)); shows('Track #999', 'music back')
chunk(0x00B, ''); shows('Track #999', 'zoning keeps the title up')
local hero = player
player = nil; shows('Track #999', 'no player while loading'); player = hero
chunk(0x00A, visit(2)); shows('Song 109', 'new zone')
events['addon command']('hide'); shows(nil, 'hide')
events['addon command']('show'); shows('Song 109', 'show')
assert(saved == 2, 'show and hide are saved')
chunk(0x00B, ''); events['addon command']('hide'); shows(nil, 'hide while zoning')
events['addon command']('show'); chunk(0x00A, visit(2))
events.logout(); info.logged_in = false; shows(nil, 'logout'); info.logged_in = true

local function at(x, y, what)
    events.prerender()
    assert(box.x == x and box.y == y, what .. ': got ' .. box.x .. ',' .. box.y)
    print('ok', what)
end
at(0, 0, 'not moved before the text is drawn')
box.width, box.height = 100, 20; at(150, 290, 'centered')
box.width = 61; at(170, 290, 'shorter title keeps the middle')
box.drag(box, 500, 40); box.x, box.y = 500, 40; at(500, 40, 'stays where dragged')
box.width = 101; at(480, 40, 'longer title after a drag')

-- Reloading.
local function reload() events.unload() load_addon() end
last[0x05F] = change(0, 900)
states = {}
load_addon(); shows('Song 109', 'old change from an earlier zone is ignored')
last[0x05F] = change(0, 212); chunk(0x05F, last[0x05F])
last[0x05F] = change(6, 215); chunk(0x05F, last[0x05F])
reload(); shows('Song 212', 'changes of this zone survive a reload')
events.unload(); last[0x05F] = change(0, 900); load_addon()
shows('Song 900', 'change while unloaded')
events.unload(); last[0x00A] = visit(3); load_addon()
shows('Song 109', 'new zone while unloaded')

-- Two clients share the add-on folder: the other character's unload keeps these songs.
local mine, theirs = visit(4), visit(4, 0, 2)
states, last = {}, {[0x00A] = mine}
load_addon()
chunk(0x05F, change(0, 212)); last[0x05F] = change(6, 215); chunk(0x05F, last[0x05F])
events.unload()
last = {[0x00A] = theirs}; load_addon(); events.unload()
last = {[0x00A] = mine, [0x05F] = change(6, 215)}; load_addon()
shows('Song 212', "another character's unload keeps this one's songs")
chunk(0x05F, change(0, 109))

-- Fishing music only while fishing.
chunk(0x05F, change(7, 900))
for _, status in ipairs({44, 47, 48}) do player.status = status; shows('Song 109', 'not fishing: ' .. status) end
for _, status in ipairs({38, 43, 50, 62}) do player.status = status; shows('Song 900', 'fishing: ' .. status) end

-- MountMuzzle.
player.status = 5; chunk(0x05F, change(4, 9999)); shows('None', 'silent chocobo')
chunk(0x05F, change(4, 84))
player.status = 85; shows('Song 109', 'global muzzle')
muzzle_xml = '<global><muzzle>zone</muzzle></global><hero><muzzle>chocobo</muzzle></hero>'
shows('Song 212', "character's own muzzle, changed while riding")
muzzle_xml = '<global><muzzle>silent</muzzle></global>'; shows('None', 'silent muzzle')

-- MountMuzzle rewrites or injects changes, which the game doesn't keep as the last one.
local function reload_after(original, modified, injected, status, want, what)
    last[0x00A] = visit(10 + count)
    last[0x05F] = change(0, 900)  -- left over from an earlier zone
    states = {}
    load_addon()
    chunk(0x00A, last[0x00A])
    if not injected then last[0x05F] = original end
    events['incoming chunk'](0x05F, original, modified, injected)
    player.status = status
    reload(); shows(want, what)
end
reload_after(change(4, 84), change(4, 9999), false, 5, 'None', 'reload after a rewritten change')
local injected = change(4, 9999)
reload_after(injected, injected, true, 0, 'Song 109', 'reload after an injected change')

-- Cutscenes: a made-up event file, found through made-up file tables.
local function le(value, size)
    local out = ''
    for _ = 1, size do out = out .. string.char(value % 256) value = math.floor(value / 256) end
    return out
end
local function block(actor, id, constants, code)
    local out = le(actor, 4) .. le(1, 4) .. le(0, 2) .. le(id, 2) .. le(#constants, 4)
    for _, c in ipairs(constants) do out = out .. le(c, 4) end
    return out .. le(#code, 4) .. code .. string.rep('\0', -#code % 4)
end
local function set(slot, constant) return string.char(0x5C, slot) .. le(0x8000 + constant, 2) end
local function dat(blocks)
    local out = le(#blocks, 4)
    for _, b in ipairs(blocks) do out = out .. le(#b, 4) end
    return out .. table.concat(blocks)
end
local event_dat = dat({
    block(7, 200, {900, 0, 109, 101}, set(0, 1) .. set(0, 0) .. set(1, 0) .. set(2, 3) .. set(0, 2)),
    block(8, 200, {212}, set(0, 0)),
    block(0x7FFFFFF0, 100, {212, 84, 0}, set(0, 0) .. set(1, 1) .. set(0, 2)),
    block(0x7FFFFFF0, 101, {0}, set(0, 0)),
    block(0x7FFFFFF0, 102, {109}, set(0, 0)),
    block(9, 103, {900}, 'no music here'),
    block(10, 104, {900}, 'no music here'),
    block(11, 104, {900}, set(0, 0)),
    -- A list of constants 92 and 0: its bytes 5C 80 00 80 look like the music opcode.
    block(12, 105, {900}, '\92\128\0\128\92\129\0\128'),
})
local files = {
    ['ffxi/VTABLE.DAT'] = string.rep('\0', 5920) .. '\1',
    ['ffxi/FTABLE.DAT'] = string.rep('\0', 5920 * 2) .. le(20 * 128 + 17, 2),
    ['ffxi/ROM/20/17.DAT'] = event_dat,
}
local stub_open = io.open
io.open = function(path, mode)
    if not path:match('^ffxi/') then return stub_open(path, mode) end
    local text, at = files[path], 0
    if not text then return nil end
    return {
        seek = function(_, _, offset) at = offset end,
        read = function(_, n) return n == '*a' and text:sub(at + 1) or text:sub(at + 1, at + n) end,
        close = function() end,
    }
end
windower.ffxi_path = 'ffxi/'
info.zone = 100
local function start(id, npc, sequence)
    local data = 'ev' .. le(sequence or 1, 2) .. tostring(id) .. ' ' .. tostring(npc)
    fields[data] = {Zone = 100, ['Menu ID'] = id, NPC = npc}
    return data
end

last, states, muzzle_xml = {[0x00A] = visit(1000)}, {}, ''
player.status, info.time = 0, 720
load_addon()
chunk(0x032, start(200, 7)); shows('Song 109', 'event before the status changes')
player.status = 4; shows('Song 900', "the NPC's cutscene, without silence and zone music")
chunk(0x034, start(200, 8)); shows('Song 212', 'the same event ID of another NPC')
chunk(0x033, start(100, 55)); shows('Song 212 / Song 84', 'zone event with two songs')
chunk(0x032, start(101, 55)); shows('None', 'silent cutscene')
chunk(0x032, start(102, 55)); shows('Song 109', "only the zone's song")
chunk(0x032, start(103, 9)); shows('Song 109', 'no music in the script')
chunk(0x032, start(999, 9)); shows('Song 109', 'unknown event')
chunk(0x032, start(104, 10)); shows('Song 900', "the music is in another actor's script")
chunk(0x032, start(104, 55)); shows('Song 900', 'the named actor has no script')
chunk(0x032, start(105, 12)); shows('Song 109', 'operand bytes are not a music instruction')
chunk(0x032, start(200, 7)); player.status = 0; shows('Song 109', 'after the cutscene')
player.status = 4
chunk(0x00B, ''); chunk(0x00A, visit(1001)); shows('Song 109', 'new zone forgets the event')
local arrival = visit(1002)
fields[arrival]['Menu Zone'], fields[arrival]['Menu ID'] = 100, 101
chunk(0x00A, arrival); shows('None', 'cutscene on arrival')
last[0x032], last[0x034] = start(100, 55, 5), start(200, 7, 9)
load_addon(); shows('Song 900', 'loaded during a cutscene: the latest event')
local function loaded(zone_sequence, menu, early, late, want, what)
    local arrival = visit(2000 + zone_sequence, zone_sequence)
    if menu then fields[arrival]['Menu Zone'], fields[arrival]['Menu ID'] = 100, menu end
    last = {[0x00A] = arrival, [0x032] = early, [0x034] = late}
    load_addon(); shows(want, what)
end
loaded(10, 101, start(100, 55, 3), nil, 'None', 'an event older than the zone packet is ignored')
loaded(65000, nil, start(100, 55, 65530), start(200, 7, 4), 'Song 900', 'latest event after the counter wraps')
loaded(65000, 101, start(100, 55, 4), nil, 'Song 212 / Song 84', 'event newer than the zone packet, across the wrap')
files['ffxi/ROM/20/17.DAT'] = nil
load_addon(); shows('Song 109', 'event file missing')
