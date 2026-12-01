script_name('SA-ThsFix')
script_author('SANZZLUA')
script_version('1.3')
script_description('SA-ThsFix - perbaikan & kustomisasi game untuk Android (MonetLoader)')

-- =====================================================================
--  SA-ThsFix v1.0  |  MonetLoader (Android)  |  Perintah chat: /safix
--  (c) Author: SANZZLUA
--  Library: mimgui, monethook, samp.events, sa_renderfix (bawaan MonetLoader)
--  Tidak lagi butuh ADDONS.lua - semua widget digambar sendiri.
-- =====================================================================

local imgui = require 'mimgui'
local ffi = require 'ffi'

local MDS = MONET_DPI_SCALE or 1.0

pcall(require, 'sa_renderfix')
local ev_ok, sampev = pcall(require, 'samp.events')

-- ---------------------------------------------------------------------
--  Path
-- ---------------------------------------------------------------------
local WD = getWorkingDirectory()
local DIR = WD .. '/SA-THSFix'
local BG_URL = 'https://cdn.discordapp.com/attachments/1521242615746662554/1577069308616384703/background.jpg?ex=6b0f37bf&is=6b0de63f&hm=31adabb3f01d04d33f9c18e76050c7f70dbd7aec8ad6737f44085ca0948ad7ed&'
local SCRIPT_VERSION = '1.3'
-- Alamat folder hosting file update (harus diakhiri /). Contoh:
-- 'https://raw.githubusercontent.com/USERNAME/REPO/main/'
local UPDATE_BASE = 'https://raw.githubusercontent.com/supersandi621-lab/SA-ThsFix/main/'
-- (kalau salah tulis ...version.json atau lupa '/', dibetulkan otomatis)
if UPDATE_BASE ~= '' then
    UPDATE_BASE = UPDATE_BASE:gsub('version%.json.*$', '')
    if UPDATE_BASE:sub(-1) ~= '/' then UPDATE_BASE = UPDATE_BASE .. '/' end
end
local URL_COM = 'https://discord.gg/yEnZ6eJfR'
local URL_SERVER = 'https://discord.gg/qVnsznwfh'
local SND_DIR = DIR .. '/sounds/'
local CFG_DIR = WD .. '/config'
local CFG_PATH = CFG_DIR .. '/SA-ThsFix.json'
local BG_CACHE = CFG_DIR .. '/SA-ThsFix-bg.jpg'
local BG_W, BG_H = 16, 9

-- baca ukuran gambar (png / jpg) supaya background tidak gepeng
local function image_size(path)
    local f = io.open(path, 'rb')
    if not f then return nil end
    local head = f:read(24)
    if not head or #head < 24 then f:close(); return nil end
    if head:sub(2, 4) == 'PNG' then
        local w = head:byte(17) * 16777216 + head:byte(18) * 65536 + head:byte(19) * 256 + head:byte(20)
        local h = head:byte(21) * 16777216 + head:byte(22) * 65536 + head:byte(23) * 256 + head:byte(24)
        f:close()
        return w, h
    end
    if head:byte(1) == 0xFF and head:byte(2) == 0xD8 then
        f:seek('set', 2)
        for _ = 1, 4000 do
            local c = f:read(1)
            if not c then break end
            if c:byte() == 0xFF then
                local m = f:read(1)
                if not m then break end
                local mb = m:byte()
                if mb >= 0xC0 and mb <= 0xCF and mb ~= 0xC4 and mb ~= 0xC8 and mb ~= 0xCC then
                    local d = f:read(7)
                    f:close()
                    if d and #d == 7 then
                        return d:byte(6) * 256 + d:byte(7), d:byte(4) * 256 + d:byte(5)
                    end
                    return nil
                elseif mb ~= 0xFF and mb ~= 0x00 and mb ~= 0x01 and not (mb >= 0xD0 and mb <= 0xD9) then
                    local l = f:read(2)
                    if not l then break end
                    f:seek('cur', l:byte(1) * 256 + l:byte(2) - 2)
                end
            end
        end
    end
    f:close()
    return nil
end

-- ---------------------------------------------------------------------
--  Daftar suara
-- ---------------------------------------------------------------------
local SOUND_GROUPS = {
    { key = 'deagle', label = 'Deagle (Desert Eagle)', weapon = 24, default = 'Deagle1.wav',
      files = { 'Deagle1.mp3', 'Deagle1.wav', 'Deagle2.mp3', 'Deagle2.wav', 'Deagle3.mp3', 'Deagle3.wav', 'Deagle4.mp3', 'Deagle4.wav', 'Deagle5.mp3', 'Deagle5.wav', 'Deagle6.wav', 'Deagle7.wav', 'Deagle8.mp3', 'Deagle8.wav', 'Deagle9.mp3', 'Deagle9.wav', 'Deagle10.wav', 'Deagle11.mp3', 'Deagle12.mp3', 'Deagle13.mp3', 'Deagle14.mp3', 'Deagle15.mp3', 'Deagle16.mp3', 'Deagle17.mp3', 'Deagle18.mp3', 'Deagle19.mp3', 'Deagle20.mp3', 'Deagle21.mp3', 'Deagle22.mp3', 'Deagle23.mp3', 'Deagle24.mp3', 'Deagle25.mp3' } },
    { key = 'shotgun', label = 'Shotgun', weapon = 25, default = 'Shotgun.1.wav',
      files = { 'Shotgun.1.wav', 'Shotgun.2.wav', 'Shotgun.4.wav', 'Shotgun.5.wav', 'Shotgun.6.wav', 'Shotgun.8.mp3', 'Shotgun.9.wav', 'Shotgun.10.wav', 'Shotgun.mp3' } },
    { key = 'm4', label = 'M4', weapon = 31, default = 'M4.1.wav',
      files = { 'M4.1.wav', 'M4.2.wav', 'M4.3.wav', 'M4.4.wav', 'M4.5.wav', 'M4.6.wav', 'M4.7.wav', 'M4.8.wav', 'M4.9.wav', 'M4.10.wav', 'M4.wav' } },
    { key = 'mp5', label = 'MP5', weapon = 29, default = 'MP5.mp3',
      files = { 'MP5.1.wav', 'MP5.mp3' } },
    { key = 'uzi', label = 'Micro Uzi', weapon = 28, default = 'Uzi.mp3',
      files = { 'Uzi.mp3' } },
    { key = 'rifle', label = 'Country Rifle', weapon = 33, default = 'Rifle.mp3',
      files = { 'Rifle1.wav', 'Rifle2.wav', 'Rifle3.wav', 'Rifle4.wav', 'Rifle5.wav', 'Rifle6.wav', 'Rifle7.wav', 'Rifle8.wav', 'Rifle9.wav', 'Rifle10.mp3', 'Rifle.mp3' } },
    { key = 'hit', label = 'Suara hit', weapon = nil, default = 'Bell1.mp3',
      files = { 'Bell1.mp3', 'Bell2.mp3', 'Bell3.mp3', 'Bell4.mp3', 'Bell5.mp3', 'Bell6.mp3', 'Bell7.mp3', 'Bell8.mp3', 'Bell9.mp3', 'Bell10.mp3', 'Bell11.mp3', 'Bell12.mp3', 'Bell13.mp3', 'Bell14.mp3', 'Bell15.mp3', 'Bell17.mp3', 'Bell18.mp3', 'Bell19.mp3', 'Bell20.mp3', 'Bell21.mp3' } },
    { key = 'pain', label = 'Suara pain', weapon = nil, default = 'Painmale1.mp3',
      files = { 'Painfemale1.mp3', 'Painfemale2.mp3', 'Painfemale3.mp3', 'Painmale1.mp3', 'Painmale2.mp3', 'Painmale3.mp3' } },
}

local GROUP_BY_KEY, GROUP_BY_WEAPON = {}, {}
for _, g in ipairs(SOUND_GROUPS) do
    GROUP_BY_KEY[g.key] = g
    if g.weapon then GROUP_BY_WEAPON[g.weapon] = g end
    g.default_idx = 0
    for i, f in ipairs(g.files) do
        if f == g.default then g.default_idx = i - 1 end
    end
end

-- ---------------------------------------------------------------------
--  Pengaturan
-- ---------------------------------------------------------------------
local defaults = {
    fps_overlay = false, fps_x = 98, fps_y = 2,
    hide_hud = false,
    hide_radar = false, radar_dy = 0,
    weather_lock = false, weather_id = 1,
    time_lock = false, hour = 12, minute = 0,
    aspect = 0,
    snd_on = false, snd_weapon = true, snd_hit = true, snd_pain = true,
    vol_weapon = 1.0, vol_hit = 1.0, vol_pain = 1.0,
}
for _, g in ipairs(SOUND_GROUPS) do defaults['idx_' .. g.key] = g.default_idx end
local INT_KEYS = {
    weather_id = true, hour = true, minute = true, aspect = true,
    fps_x = true, fps_y = true, radar_dy = true,
}
for _, g in ipairs(SOUND_GROUPS) do INT_KEYS['idx_' .. g.key] = true end

local S = {}
local first_run = true

local function load_cfg()
    local cfg = {}
    for k, v in pairs(defaults) do cfg[k] = v end
    local f = io.open(CFG_PATH, 'r')
    if f then
        first_run = false
        local s = f:read('*a')
        f:close()
        local ok, t = pcall(decodeJson, s)
        if ok and type(t) == 'table' then
            for k, v in pairs(t) do
                if defaults[k] ~= nil and type(v) == type(defaults[k]) then cfg[k] = v end
            end
        end
    end
    return cfg
end

do
    local cfg = load_cfg()
    for k, v in pairs(defaults) do
        if type(v) == 'boolean' then
            S[k] = imgui.new.bool(cfg[k])
        elseif INT_KEYS[k] then
            S[k] = imgui.new.int(math.floor(cfg[k]))
        else
            S[k] = imgui.new.float(cfg[k])
        end
    end
end

local function save_cfg()
    local t = {}
    for k, p in pairs(S) do t[k] = p[0] end
    pcall(createDirectory, CFG_DIR)
    local f = io.open(CFG_PATH, 'w')
    if f then
        local ok, j = pcall(encodeJson, t)
        if ok then f:write(j) end
        f:close()
    end
end

local function snapshot()
    local keys = {}
    for k in pairs(S) do keys[#keys + 1] = k end
    table.sort(keys)
    local out = {}
    for i, k in ipairs(keys) do out[i] = k .. '=' .. tostring(S[k][0]) end
    return table.concat(out, ';')
end

local function reset_defaults()
    for k, v in pairs(defaults) do S[k][0] = v end
end

-- ---------------------------------------------------------------------
--  Rasio layar (hook CameraSize)
-- ---------------------------------------------------------------------
local aspect_names = { 'Otomatis', '3:2', '4:3', '5:4', '16:9', '16:10', '21:9', '32:9' }
local aspect_nums = { 0.0, 3.0 / 2.0, 4.0 / 3.0, 5.0 / 4.0, 16.0 / 9.0, 16.0 / 10.0, 21.0 / 9.0, 32.0 / 9.0 }
local aspect_ok = false
local orig_camera_size = nil

pcall(function()
    local shared = require 'SAMemory.shared'
    shared.require 'RenderWare'
end)
pcall(ffi.cdef, [[
    typedef struct RwRect RwRect;
    typedef struct RwCamera RwCamera;
    void _Z10CameraSizeP8RwCameraP6RwRectff(RwCamera *camera, RwRect *rect, float unk, float aspect);
]])

local hook_lib, gta_lib = nil, nil
local hook_ok, hook_err = pcall(function()
    hook_lib = require('monethook')
    gta_lib = ffi.load('GTASA')
    local function camera_size_cb(camera, rect, unk, aspect)
        local idx = S.aspect[0]
        if idx == nil or idx == 0 or aspect_nums[idx + 1] == nil then
            return orig_camera_size(camera, rect, unk, aspect)
        end
        return orig_camera_size(camera, rect, unk, aspect_nums[idx + 1])
    end
    orig_camera_size = hook_lib.new(
        'void(*)(RwCamera *camera, RwRect *rect, float unk, float aspect)',
        camera_size_cb,
        ffi.cast('uintptr_t', ffi.cast('void*', gta_lib._Z10CameraSizeP8RwCameraP6RwRectff))
    )
    aspect_ok = true
end)
if not hook_ok then print('[SA-ThsFix] Hook rasio layar gagal: ' .. tostring(hook_err)) end

-- ---------------------------------------------------------------------
--  Posisi radar (hook CRadar::TransformRadarPointToScreenSpace)
--  Hanya dipasang kalau simbolnya ada di libGTASA. Kalau tidak ada,
--  slider radar otomatis nonaktif (tidak ada risiko crash).
-- ---------------------------------------------------------------------
local radar_ok = false
local orig_radar_tf = nil

pcall(ffi.cdef, [[
    typedef struct { float x; float y; } safix_v2;
    void _ZN6CRadar32TransformRadarPointToScreenSpaceER9CVector2DRKS0_(safix_v2 *out, const safix_v2 *in);
]])

local radar_err = nil
if hook_ok and hook_lib and gta_lib then
    local ok, err = pcall(function()
        local sym = gta_lib._ZN6CRadar32TransformRadarPointToScreenSpaceER9CVector2DRKS0_
        local function radar_cb(out, inp)
            orig_radar_tf(out, inp)
            local dy = S.radar_dy[0]
            if dy ~= 0 then out.y = out.y + dy end
        end
        orig_radar_tf = hook_lib.new(
            'void(*)(safix_v2 *out, const safix_v2 *inp)',
            radar_cb,
            ffi.cast('uintptr_t', ffi.cast('void*', sym))
        )
        radar_ok = true
    end)
    if not ok then radar_err = tostring(err) end
end
if not radar_ok then print('[SA-ThsFix] Hook radar tidak tersedia: ' .. tostring(radar_err)) end

-- ---------------------------------------------------------------------
--  Akses libGTASA: buka link + jam game
-- ---------------------------------------------------------------------
local GTA_ok, GTA = pcall(ffi.load, 'GTASA')
if not GTA_ok then GTA = nil end

local has_openlink = pcall(ffi.cdef, 'void _Z12AND_OpenLinkPKc(const char* link);')
-- kunci jam visual: hanya mengatur langit/pencahayaan game.
-- Jam di HUD (jam server) sengaja tidak disentuh.
local function write_clock(h, m)
    pcall(setTimeOfDay, h, m)
end

-- ---------------------------------------------------------------------
--  Suara senjata
-- ---------------------------------------------------------------------
local FIXED_SND = {
    [22] = '9mm.mp3', [23] = 'Silecent-Pistol.mp3', [26] = 'Sawnoff-shotgun.mp3',
    [27] = 'Combat-Shotgun.mp3', [30] = 'AK-47.mp3', [32] = 'TEC-9.mp3', [34] = 'Sniper.mp3',
}

local function group_file(g)
    local idx = S['idx_' .. g.key][0]
    return g.files[idx + 1] or g.default
end

local function weapon_file(w)
    local g = GROUP_BY_WEAPON[w]
    if g then return group_file(g) end
    return FIXED_SND[w]
end
local WEAPON_CD = { [22] = 0.25, [23] = 0.25, [24] = 0.35, [25] = 0.8, [26] = 0.8, [27] = 0.6, [33] = 1.0, [34] = 1.2 }

local streams = {}
local want_hit, want_pain = false, false
local last_shot = 0

local function play_sound(file, vol)
    if not file then return end
    local path = SND_DIR .. file
    if not doesFileExist(path) then return end
    local ok, a = pcall(loadAudioStream, path)
    if ok and a then
        pcall(setAudioStreamVolume, a, vol)
        pcall(setAudioStreamState, a, 1)
        streams[#streams + 1] = a
    end
end

local function clean_streams()
    for i = #streams, 1, -1 do
        local ok, st = pcall(getAudioStreamState, streams[i])
        if (not ok) or st ~= 1 then
            pcall(releaseAudioStream, streams[i])
            table.remove(streams, i)
        end
    end
end

if ev_ok and sampev then
    -- server SAMP sering memaksa jam/cuaca: batalkan paketnya kalau dikunci
    function sampev.onSetPlayerTime(hour, minute)
        if S.time_lock[0] then return false end
    end
    function sampev.onSetWorldTime(hour)
        if S.time_lock[0] then return false end
    end
    function sampev.onSetWeather(id)
        if S.weather_lock[0] then return false end
    end
    function sampev.onSendGiveDamage()
        if S.snd_on[0] and S.snd_hit[0] then want_hit = true end
    end
    function sampev.onSendTakeDamage()
        if S.snd_on[0] and S.snd_pain[0] then want_pain = true end
    end
end

-- ---------------------------------------------------------------------
--  Tema GUI
-- ---------------------------------------------------------------------
local ACCENT = { 0.58, 0.28, 1.00 }
local bg_tex = nil

local function apply_theme()
    local style = imgui.GetStyle()
    local c = style.Colors
    local V = imgui.ImVec4
    local a = ACCENT

    style.WindowRounding = 12
    style.ChildRounding = 8
    style.FrameRounding = 6
    style.PopupRounding = 8
    style.GrabRounding = 6
    style.ScrollbarRounding = 8
    style.WindowBorderSize = 1
    style.ChildBorderSize = 1
    style.FrameBorderSize = 0
    style.GrabMinSize = 26
    style.ScrollbarSize = 22
    style.WindowPadding = imgui.ImVec2(10, 8)
    style.FramePadding = imgui.ImVec2(10, 8)
    style.ItemSpacing = imgui.ImVec2(8, 8)
    style.ButtonTextAlign = imgui.ImVec2(0.5, 0.5)

    c[imgui.Col.Text] = V(0.94, 0.91, 1.00, 1.00)
    c[imgui.Col.TextDisabled] = V(0.66, 0.54, 0.88, 1.00)
    c[imgui.Col.WindowBg] = V(0.05, 0.02, 0.12, 0.97)
    c[imgui.Col.ChildBg] = V(0.00, 0.00, 0.00, 0.00)
    c[imgui.Col.PopupBg] = V(0.08, 0.03, 0.18, 0.98)
    c[imgui.Col.Border] = V(a[1], a[2], a[3], 0.85)
    c[imgui.Col.BorderShadow] = V(0, 0, 0, 0)
    c[imgui.Col.FrameBg] = V(0.33, 0.11, 0.72, 0.95)
    c[imgui.Col.FrameBgHovered] = V(0.40, 0.15, 0.84, 0.95)
    c[imgui.Col.FrameBgActive] = V(0.47, 0.20, 0.95, 1.00)
    c[imgui.Col.TitleBg] = V(0.05, 0.02, 0.12, 1.00)
    c[imgui.Col.TitleBgActive] = V(0.10, 0.04, 0.24, 1.00)
    c[imgui.Col.ScrollbarBg] = V(0.00, 0.00, 0.00, 0.35)
    c[imgui.Col.ScrollbarGrab] = V(a[1], a[2], a[3], 0.80)
    c[imgui.Col.ScrollbarGrabHovered] = V(a[1], a[2], a[3], 0.92)
    c[imgui.Col.ScrollbarGrabActive] = V(a[1], a[2], a[3], 1.00)
    c[imgui.Col.CheckMark] = V(1.00, 1.00, 1.00, 1.00)
    c[imgui.Col.SliderGrab] = V(0.72, 0.48, 1.00, 1.00)
    c[imgui.Col.SliderGrabActive] = V(0.85, 0.65, 1.00, 1.00)
    c[imgui.Col.Button] = V(0.36, 0.12, 0.78, 1.00)
    c[imgui.Col.ButtonHovered] = V(0.46, 0.20, 0.92, 1.00)
    c[imgui.Col.ButtonActive] = V(a[1], a[2], a[3], 1.00)
    c[imgui.Col.Header] = V(a[1], a[2], a[3], 0.95)
    c[imgui.Col.HeaderHovered] = V(a[1], a[2], a[3], 0.55)
    c[imgui.Col.HeaderActive] = V(a[1], a[2], a[3], 1.00)
    c[imgui.Col.Separator] = V(a[1], a[2], a[3], 0.45)
    c[imgui.Col.ModalWindowDimBg] = V(0.02, 0.0, 0.06, 0.70)

    style:ScaleAllSizes(MDS)
end

imgui.OnInitialize(function()
    imgui.GetIO().IniFilename = nil
    apply_theme()
end)

-- ---------------------------------------------------------------------
--  Helper widget
-- ---------------------------------------------------------------------
local ACC4 = imgui.ImVec4(ACCENT[1], ACCENT[2], ACCENT[3], 1.0)

-- state sentuhan: geser dengan jari
local drag_moved = false      -- true kalau jari sedang menggeser (klik dibatalkan)
local sl_active = false       -- true kalau jari sedang memegang slider
local scroll_owner = nil

local function tap(pressed)
    return pressed and not drag_moved
end

-- geser isi child dengan jari, di mana saja (tanpa scrollbar)
local function touch_scroll(id)
    if imgui.IsMouseClicked(0) and imgui.IsWindowHovered() then
        scroll_owner = id
    end
    if scroll_owner == id and not sl_active and imgui.IsMouseDown(0)
        and imgui.IsMouseDragging(0, 6 * MDS) then
        drag_moved = true
        imgui.SetScrollY(imgui.GetScrollY() - imgui.GetIO().MouseDelta.y)
    end
end

local function slider_int(id, ptr, mn, mx, fmt)
    imgui.SliderInt(id, ptr, mn, mx, fmt)
    if imgui.IsItemActive() then sl_active = true end
end

local function slider_float(id, ptr, mn, mx, fmt)
    imgui.SliderFloat(id, ptr, mn, mx, fmt)
    if imgui.IsItemActive() then sl_active = true end
end

local function col32(r, g, b, a)
    return imgui.ColorConvertFloat4ToU32(imgui.ImVec4(r, g, b, a))
end

-- tombol saklar (satu baris penuh bisa disentuh)
local function toggle(label, ptr)
    local text = label:gsub('##.*$', '')
    local id = label:match('##(.*)$') or label
    local avail = imgui.GetContentRegionAvail().x
    local h = 38 * MDS
    local p = imgui.GetCursorScreenPos()
    local pressed = imgui.InvisibleButton('##tg_' .. id, imgui.ImVec2(avail, h))
    if tap(pressed) then ptr[0] = not ptr[0] end

    local dl = imgui.GetWindowDrawList()
    local on = ptr[0]
    local rowc = imgui.IsItemActive() and col32(0.40, 0.15, 0.85, 0.95) or col32(0.16, 0.05, 0.38, 0.88)
    dl:AddRectFilled(p, imgui.ImVec2(p.x + avail, p.y + h), rowc, 7 * MDS)

    local ts_ = imgui.CalcTextSize(text)
    dl:AddText(imgui.ImVec2(p.x + 12 * MDS, p.y + (h - ts_.y) / 2), col32(0.96, 0.94, 1, 1), text)

    local sw, sh = 48 * MDS, 24 * MDS
    local sx = p.x + avail - sw - 12 * MDS
    local sy = p.y + (h - sh) / 2
    local trackc = on and col32(ACCENT[1], ACCENT[2], ACCENT[3], 1) or col32(0.28, 0.20, 0.45, 1)
    dl:AddRectFilled(imgui.ImVec2(sx, sy), imgui.ImVec2(sx + sw, sy + sh), trackc, sh / 2)
    local kx = on and (sx + sw - sh / 2) or (sx + sh / 2)
    dl:AddCircleFilled(imgui.ImVec2(kx, sy + sh / 2), sh / 2 - 3 * MDS, col32(1, 1, 1, 1), 24)
end

-- kotak centang (muat 2 per baris, seperti referensi)
local function checkbox(label, ptr, width)
    local text = label:gsub('##.*$', '')
    local id = label:match('##(.*)$') or label
    local h = 36 * MDS
    local p = imgui.GetCursorScreenPos()
    local pressed = imgui.InvisibleButton('##cb_' .. id, imgui.ImVec2(width, h))
    if tap(pressed) then ptr[0] = not ptr[0] end

    local dl = imgui.GetWindowDrawList()
    local on = ptr[0]
    local bx = 24 * MDS
    local x0, y0 = p.x + 4 * MDS, p.y + (h - bx) / 2
    local fill = on and col32(ACCENT[1], ACCENT[2], ACCENT[3], 1) or col32(0.16, 0.05, 0.38, 1)
    dl:AddRectFilled(imgui.ImVec2(x0, y0), imgui.ImVec2(x0 + bx, y0 + bx), fill, 5 * MDS)
    dl:AddRect(imgui.ImVec2(x0, y0), imgui.ImVec2(x0 + bx, y0 + bx), col32(0.72, 0.48, 1, 1), 5 * MDS, 15, 1.5 * MDS)
    if on then
        local w = 2.6 * MDS
        dl:AddLine(imgui.ImVec2(x0 + bx * 0.22, y0 + bx * 0.52), imgui.ImVec2(x0 + bx * 0.43, y0 + bx * 0.74), col32(1, 1, 1, 1), w)
        dl:AddLine(imgui.ImVec2(x0 + bx * 0.43, y0 + bx * 0.74), imgui.ImVec2(x0 + bx * 0.80, y0 + bx * 0.26), col32(1, 1, 1, 1), w)
    end
    local ts_ = imgui.CalcTextSize(text)
    dl:AddText(imgui.ImVec2(x0 + bx + 10 * MDS, p.y + (h - ts_.y) / 2), col32(0.94, 0.91, 1, 1), text)
end

-- judul bagian: batang ungu penuh seperti referensi
local function heading(text)
    local avail = imgui.GetContentRegionAvail().x
    local h = 30 * MDS
    local p = imgui.GetCursorScreenPos()
    imgui.Dummy(imgui.ImVec2(avail, h))
    local dl = imgui.GetWindowDrawList()
    dl:AddRectFilled(p, imgui.ImVec2(p.x + avail, p.y + h), col32(0.50, 0.22, 0.95, 1), 6 * MDS)
    local ts_ = imgui.CalcTextSize(text)
    dl:AddText(imgui.ImVec2(p.x + 12 * MDS, p.y + (h - ts_.y) / 2), col32(1, 1, 1, 1), text)
end

-- ikon tab (digambar sendiri, tanpa font ikon)
local ICON_COL = nil
local function icon_draw(i, dl, cx, cy, r)
    local col = col32(1, 1, 1, 1)
    local th = 2.4 * MDS
    local V = imgui.ImVec2
    if i == 1 then        -- rumah
        dl:AddTriangleFilled(V(cx - r * 1.15, cy - r * 0.05), V(cx, cy - r * 1.1), V(cx + r * 1.15, cy - r * 0.05), col)
        dl:AddRectFilled(V(cx - r * 0.75, cy - r * 0.05), V(cx + r * 0.75, cy + r * 0.95), col)
    elseif i == 2 then    -- mata
        dl:AddCircle(V(cx, cy), r, col, 28, th)
        dl:AddCircleFilled(V(cx, cy), r * 0.42, col, 20)
    elseif i == 3 then    -- layar
        dl:AddRect(V(cx - r * 1.15, cy - r * 0.9), V(cx + r * 1.15, cy + r * 0.4), col, 3 * MDS, 15, th)
        dl:AddLine(V(cx, cy + r * 0.4), V(cx, cy + r * 0.95), col, th)
        dl:AddLine(V(cx - r * 0.6, cy + r * 0.95), V(cx + r * 0.6, cy + r * 0.95), col, th)
    elseif i == 4 then    -- nada musik
        dl:AddCircleFilled(V(cx - r * 0.45, cy + r * 0.7), r * 0.42, col, 18)
        dl:AddLine(V(cx - r * 0.05, cy + r * 0.65), V(cx - r * 0.05, cy - r * 0.9), col, th)
        dl:AddLine(V(cx - r * 0.05, cy - r * 0.9), V(cx + r * 0.8, cy - r * 0.5), col, th)
    else                  -- info
        dl:AddCircle(V(cx, cy), r * 1.05, col, 28, th)
        dl:AddCircleFilled(V(cx, cy - r * 0.45), r * 0.15, col, 12)
        dl:AddLine(V(cx, cy - r * 0.1), V(cx, cy + r * 0.6), col, th)
    end
end

local function full_button(label, h, active)
    local w = imgui.GetContentRegionAvail().x
    if active then imgui.PushStyleColor(imgui.Col.Button, ACC4) end
    local r = imgui.Button(label, imgui.ImVec2(w, h))
    if active then imgui.PopStyleColor() end
    return tap(r)
end

local win = imgui.new.bool(false)
local tab = 1
local TABS = { 'Utama', 'Visual', 'Layar', 'Suara', 'INFO' }
local open_group = nil            -- daftar suara yang sedang terbuka
local wpos = nil                  -- posisi jendela (digeser lewat header)

-- ---------------------------------------------------------------------
--  Unduh file (background + auto-update)
-- ---------------------------------------------------------------------
local bg_path, bg_tried = nil, false
local bg_status = 'Belum diunduh'

local function read_file(path)
    local f = io.open(path, 'rb')
    if not f then return nil end
    local d = f:read('*a')
    f:close()
    return d
end

local function write_file(path, data)
    local f = io.open(path, 'wb')
    if not f then return false end
    f:write(data)
    f:close()
    return true
end

-- buat folder induk (relatif ke folder monetloader)
local function ensure_dirs(path)
    local rel = path:sub(#WD + 2)
    local cur = WD
    for seg in rel:gmatch('([^/]+)/') do
        cur = cur .. '/' .. seg
        pcall(createDirectory, cur)
    end
end

-- gambar lengkap? (jpg diakhiri FFD9, png diakhiri IEND)
local function complete_image(d)
    if not d or #d < 2000 then return false end
    if d:byte(1) == 0xFF and d:byte(2) == 0xD8 then
        local tail = d:sub(-2)
        return tail:byte(1) == 0xFF and tail:byte(2) == 0xD9
    end
    if d:sub(2, 4) == 'PNG' then return d:sub(-12, -9) == 'IEND' end
    return false
end

local function http_get(url)
    local okh, https = pcall(require, 'ssl.https')
    if okh and https then
        local okt, http = pcall(require, 'socket.http')
        if okt and http then http.TIMEOUT = 10 end
        local okl, ltn12 = pcall(require, 'ltn12')
        if okl then
            local t = {}
            local ok3, r, code = pcall(https.request, {
                url = url, sink = ltn12.sink.table(t),
                headers = { ['User-Agent'] = 'Mozilla/5.0' },
            })
            if ok3 and r and code == 200 then return table.concat(t) end
        end
    end
    local okr, requests = pcall(require, 'requests')
    if okr and requests then
        local ok4, resp = pcall(requests.get, url)
        if ok4 and resp and resp.status_code == 200 then return resp.text end
    end
    return nil
end

-- ambil isi URL. validate(data) -> true kalau isinya lengkap/benar.
-- (pakai wait, jadi hanya boleh dipanggil dari main())
local function fetch_url(url, validate)
    if type(downloadUrlToFile) == 'function' then
        local tmp = CFG_DIR .. '/safix_dl.tmp'
        pcall(createDirectory, CFG_DIR)
        os.remove(tmp)
        if pcall(downloadUrlToFile, url, tmp) then
            local last, stable = -1, 0
            for _ = 1, 200 do
                wait(100)
                local d = read_file(tmp)
                local n = d and #d or 0
                if n > 0 and n == last then stable = stable + 1 else stable = 0 end
                last = n
                if stable >= 5 then
                    os.remove(tmp)
                    if d and (not validate or validate(d)) then return d end
                    break
                end
            end
        end
        os.remove(tmp)
    end
    local d = http_get(url)
    if d and #d > 0 and (not validate or validate(d)) then return d end
    return nil
end

local function fetch_background()
    if complete_image(read_file(BG_CACHE)) then
        bg_path = BG_CACHE
        bg_status = 'OK (cache)'
        return
    end
    pcall(createDirectory, CFG_DIR)
    local data = fetch_url(BG_URL, complete_image)
    if data then
        write_file(BG_CACHE, data)
        bg_path = BG_CACHE
        bg_status = 'OK'
    else
        bg_status = 'Gagal diunduh (link kadaluarsa / tidak ada internet / library HTTP tidak ada)'
        print('[SA-ThsFix] Background: ' .. bg_status)
    end
end

local function ensure_bg_texture()
    if bg_tex or bg_tried or not bg_path then return end
    bg_tried = true
    local ok, tex = pcall(imgui.CreateTextureFromFile, bg_path)
    if ok and tex then
        bg_tex = tex
        local w, h = image_size(bg_path)
        if w and h and w > 0 and h > 0 then BG_W, BG_H = w, h end
    end
end

-- ---------------------------------------------------------------------
--  Auto-update (semua pemakai otomatis ikut update)
--  Isi UPDATE_BASE di atas dengan alamat folder hosting file update.
--  Isi folder itu: version.json + file-file script (lihat README-UPDATE.txt)
-- ---------------------------------------------------------------------
local update_status = (UPDATE_BASE == '') and 'Auto-update belum diatur' or 'Belum dicek'
local update_req = false

local function ver_parts(v)
    local t = {}
    for n in tostring(v):gmatch('%d+') do t[#t + 1] = tonumber(n) end
    return t
end

local function ver_gt(a, b)
    local pa, pb = ver_parts(a), ver_parts(b)
    for i = 1, math.max(#pa, #pb) do
        local x, y = pa[i] or 0, pb[i] or 0
        if x ~= y then return x > y end
    end
    return false
end

local function is_lua(rel) return rel:lower():match('%.luac?$') ~= nil end

local function lua_ok(d)
    local f = loadstring and loadstring(d)
    return f ~= nil
end

local function check_update()
    if UPDATE_BASE == '' then
        update_status = 'Auto-update belum diatur'
        return
    end
    update_status = 'Mengecek update...'
    local raw = fetch_url(UPDATE_BASE .. 'version.json?t=' .. os.time(), function(d)
        local ok, t = pcall(decodeJson, d)
        return ok and type(t) == 'table' and t.version ~= nil
    end)
    if not raw then
        update_status = 'Gagal mengambil version.json (cek internet / UPDATE_BASE)'
        return
    end
    local m = decodeJson(raw)
    if not ver_gt(m.version, SCRIPT_VERSION) then
        update_status = 'Sudah versi terbaru (v' .. SCRIPT_VERSION .. ')'
        return
    end

    update_status = 'Mengunduh update v' .. tostring(m.version) .. '...'

    -- file tambahan: diunduh kalau belum ada (mis. suara baru)
    for _, rel in ipairs(m.files or {}) do
        local path = WD .. '/' .. rel
        if not doesFileExist(path) then
            local d = fetch_url(UPDATE_BASE .. rel, is_lua(rel) and lua_ok or nil)
            if d then ensure_dirs(path); write_file(path, d) end
        end
    end

    -- file yang selalu diganti saat update (mis. script lain)
    for _, rel in ipairs(m.replace or {}) do
        local d = fetch_url(UPDATE_BASE .. rel, is_lua(rel) and lua_ok or nil)
        if d then ensure_dirs(WD .. '/' .. rel); write_file(WD .. '/' .. rel, d) end
    end

    -- script utama (dicek sintaksnya dulu supaya update rusak tidak merusak script)
    local main_rel = m.script or 'SA-ThsFix.lua'
    local code = fetch_url(UPDATE_BASE .. main_rel, lua_ok)
    if not code then
        update_status = 'Gagal mengunduh script update'
        return
    end
    local newv = code:match("local SCRIPT_VERSION%s*=%s*'([^']+)'")
    if not newv or not ver_gt(newv, SCRIPT_VERSION) then
        update_status = 'Script di hosting belum dinaikkan versinya (SCRIPT_VERSION harus ' .. tostring(m.version) .. ')'
        return
    end
    local okp, spath = pcall(function() return thisScript().path end)
    local path = (okp and type(spath) == 'string' and spath ~= '') and spath or (WD .. '/' .. main_rel)
    local old = read_file(path)
    if old then write_file(path .. '.bak', old) end
    if not write_file(path, code) then
        update_status = 'Gagal menyimpan update'
        return
    end
    update_status = 'Update v' .. tostring(m.version) .. ' terpasang, memuat ulang...'
    wait(800)
    local okr = pcall(function() thisScript():reload() end)
    if not okr then update_status = 'Update v' .. tostring(m.version) .. ' terpasang. Restart game untuk memakainya.' end
end

-- buka link (Android, sama seperti AND_OpenLink bawaan game)
local link_msg, link_msg_t = nil, 0
local function open_url(url)
    local done = false
    if GTA and has_openlink then
        done = pcall(function() GTA._Z12AND_OpenLinkPKc(url) end)
    end
    if not done and type(openLink) == 'function' then
        done = pcall(openLink, url)
    end
    if done then
        link_msg = 'Membuka link...'
    else
        pcall(imgui.SetClipboardText, url)
        link_msg = 'Tidak bisa membuka otomatis. Link disalin, tempel di browser: ' .. url
    end
    link_msg_t = os.clock()
end

local function draw_background()
    local p = imgui.GetWindowPos()
    local s = imgui.GetWindowSize()
    local dl = imgui.GetWindowDrawList()
    local rounding = imgui.GetStyle().WindowRounding
    local pmax = imgui.ImVec2(p.x + s.x, p.y + s.y)

    if bg_tex then
        local wa = s.x / s.y
        local ia = BG_W / BG_H
        local u0, v0, u1, v1 = 0.0, 0.0, 1.0, 1.0
        if wa > ia then
            local vh = ia / wa
            v0 = (1.0 - vh) / 2.0
            v1 = v0 + vh
        else
            local uw = wa / ia
            u0 = (1.0 - uw) / 2.0
            u1 = u0 + uw
        end
        dl:AddImageRounded(bg_tex, p, pmax, imgui.ImVec2(u0, v0), imgui.ImVec2(u1, v1), 0xFFFFFFFF, rounding, 15)
        local dim = imgui.ColorConvertFloat4ToU32(imgui.ImVec4(0.04, 0.01, 0.10, 0.80))
        dl:AddRectFilled(p, pmax, dim, rounding, 15)
    end
end

-- ---------------------------------------------------------------------
--  Isi tab
-- ---------------------------------------------------------------------
local function tab_utama()
    heading('Info')
    imgui.Text(string.format('FPS saat ini: %d', math.floor(imgui.GetIO().Framerate)))
    imgui.Spacing()

    heading('Komunitas')
    imgui.PushStyleColor(imgui.Col.Text, ACC4)
    imgui.TextWrapped('JOIN MY COMMUNITY FOR NEXT UPDATES AND JOIN MY SERVER')
    imgui.PopStyleColor()
    if full_button('Join my com##joincom', 46 * MDS, false) then open_url(URL_COM) end
    if full_button('Join THSRP##jointhsrp', 46 * MDS, false) then open_url(URL_SERVER) end
    if link_msg and os.clock() - link_msg_t < 8 then
        imgui.TextWrapped(link_msg)
    end
    imgui.Spacing()

    heading('Pengaturan')
    local w = imgui.GetContentRegionAvail().x
    local bw = (w - imgui.GetStyle().ItemSpacing.x) / 2
    if tap(imgui.Button('Simpan', imgui.ImVec2(bw, 44 * MDS))) then
        save_cfg()
        link_msg, link_msg_t = 'Pengaturan disimpan.', os.clock()
    end
    imgui.SameLine()
    if tap(imgui.Button('Reset bawaan', imgui.ImVec2(bw, 44 * MDS))) then
        reset_defaults()
    end
end

local function tab_visual()
    heading('Cuaca')
    toggle('Kunci cuaca##weather', S.weather_lock)
    if S.weather_lock[0] then
        imgui.PushItemWidth(-1)
        slider_int('##weather_id', S.weather_id, 0, 45, 'ID cuaca: %d')
        imgui.PopItemWidth()
    end
    imgui.Spacing()

    heading('Waktu')
    toggle('Kunci jam##time', S.time_lock)
    if S.time_lock[0] then
        imgui.PushItemWidth(-1)
        slider_int('##hour', S.hour, 0, 23, 'Jam: %d')
        slider_int('##minute', S.minute, 0, 59, 'Menit: %d')
        imgui.PopItemWidth()
    end
    imgui.Spacing()

    heading('Rasio layar')
    if aspect_ok then
        -- tombol pilihan (tetap terbuka, tidak hilang setelah dipilih)
        local avail = imgui.GetContentRegionAvail().x
        local sp = imgui.GetStyle().ItemSpacing.x
        local cols = 2
        local cw = (avail - sp * (cols - 1)) / cols
        for i, name in ipairs(aspect_names) do
            local sel = (S.aspect[0] == i - 1)
            if sel then imgui.PushStyleColor(imgui.Col.Button, ACC4) end
            local r = imgui.Button(name .. '##asp' .. i, imgui.ImVec2(cw, 38 * MDS))
            if sel then imgui.PopStyleColor() end
            if tap(r) then S.aspect[0] = i - 1 end
            if i % cols ~= 0 and i < #aspect_names then imgui.SameLine() end
        end
        imgui.TextDisabled('Diterapkan saat kamera/layar dimuat ulang.')
    else
        imgui.TextDisabled('Tidak tersedia (hook gagal dimuat).')
    end
end

local function tab_layar()
    heading('Tampilan FPS')
    toggle('Tampilkan FPS di layar##fps', S.fps_overlay)
    if S.fps_overlay[0] then
        imgui.PushItemWidth(-1)
        slider_int('##fps_x', S.fps_x, 0, 100, 'Posisi FPS kiri-kanan: %d%%')
        slider_int('##fps_y', S.fps_y, 0, 100, 'Posisi FPS atas-bawah: %d%%')
        imgui.PopItemWidth()
    end
    imgui.Spacing()

    heading('HUD')
    toggle('Sembunyikan HUD##hud', S.hide_hud)
    imgui.Spacing()

    heading('Radar map')
    toggle('Sembunyikan radar##radar', S.hide_radar)
    if not S.hide_radar[0] then
        if radar_ok then
            imgui.PushItemWidth(-1)
            slider_int('##radar_dy', S.radar_dy, -400, 400, 'Radar atas-bawah: %d')
            imgui.PopItemWidth()
            if tap(imgui.Button('Reset posisi radar##rr', imgui.ImVec2(imgui.GetContentRegionAvail().x, 38 * MDS))) then
                S.radar_dy[0] = 0
            end
            imgui.TextDisabled('Minus = atas, plus = bawah.')
        else
            imgui.TextDisabled('Geser radar tidak tersedia di versi game ini.')
        end
    end
end

local SHORT = { deagle = 'Deagle', shotgun = 'Shotgun', m4 = 'M4', mp5 = 'MP5', uzi = 'Uzi', rifle = 'Rifle', hit = 'Hit', pain = 'Pain' }
local lb_inited = {}

local function tab_suara()
    local sp = imgui.GetStyle().ItemSpacing.x
    heading('Suara senjata')
    local avail = imgui.GetContentRegionAvail().x
    local half = (avail - sp) / 2
    checkbox('Aktifkan suara kustom##snd', S.snd_on, avail)
    checkbox('Suara tembakan##snd_w', S.snd_weapon, half)
    imgui.SameLine()
    checkbox('Suara kena musuh##snd_h', S.snd_hit, half)
    checkbox('Suara terkena damage##snd_p', S.snd_pain, half)
    imgui.TextDisabled('Suara bawaan game tetap ada. Kecilkan volume SFX game.')
    imgui.Spacing()

    heading('Volume')
    imgui.PushItemWidth(-1)
    slider_float('##vol_w', S.vol_weapon, 0.0, 1.0, 'Volume tembakan: %.2f')
    slider_float('##vol_h', S.vol_hit, 0.0, 1.0, 'Volume hit: %.2f')
    slider_float('##vol_p', S.vol_pain, 0.0, 1.0, 'Volume pain: %.2f')
    imgui.PopItemWidth()
    imgui.Spacing()

    heading('Pilih suara')
    imgui.TextDisabled('Tap suara untuk memilih (langsung berbunyi). Geser daftar dengan jari.')
    avail = imgui.GetContentRegionAvail().x
    local cols = math.floor(avail / (190 * MDS))
    if cols < 2 then cols = 2 elseif cols > 4 then cols = 4 end
    local cw = (avail - sp * (cols - 1)) / cols
    local row_h = 30 * MDS
    local pitch = row_h + imgui.GetStyle().ItemSpacing.y
    local list_h = 6.5 * pitch + 6 * MDS

    for k, g in ipairs(SOUND_GROUPS) do
        local vol = (g.key == 'hit') and S.vol_hit[0] or (g.key == 'pain') and S.vol_pain[0] or S.vol_weapon[0]
        local ptr = S['idx_' .. g.key]
        if (k - 1) % cols ~= 0 then imgui.SameLine() end
        imgui.BeginGroup()
        imgui.TextColored(imgui.ImVec4(0.78, 0.62, 1.0, 1.0), (SHORT[g.key] or g.label) .. ':')
        imgui.PushStyleColor(imgui.Col.ChildBg, imgui.ImVec4(0.03, 0.0, 0.09, 0.88))
        imgui.PushStyleVar(imgui.StyleVar.ScrollbarSize, 18 * MDS)
        imgui.BeginChild('##lb_' .. g.key, imgui.ImVec2(cw, list_h), true)
        if not lb_inited[g.key] then
            lb_inited[g.key] = true
            imgui.SetScrollY(math.max(0, (ptr[0] - 1) * pitch))
        end
        for i, f in ipairs(g.files) do
            local sel = (ptr[0] == i - 1)
            if tap(imgui.Selectable(f .. '##lb_' .. g.key .. '_' .. i, sel, 0, imgui.ImVec2(0, row_h))) then
                ptr[0] = i - 1
                play_sound(f, vol)
            end
        end
        touch_scroll('lb_' .. g.key)
        imgui.EndChild()
        imgui.PopStyleVar()
        imgui.PopStyleColor()
        imgui.EndGroup()
    end
end

local function tab_tampilan()
    heading('Update')
    imgui.Text('Versi: v' .. SCRIPT_VERSION)
    imgui.TextWrapped(update_status)
    if full_button('Cek update##chkupd', 44 * MDS, false) then update_req = true end
    imgui.Spacing()

    heading('Background menu')
    if bg_tex then
        imgui.TextDisabled('Background: OK')
    else
        imgui.TextWrapped('Background: ' .. bg_status)
    end
    imgui.Spacing()

    heading('Tentang')
    imgui.TextWrapped('SA-ThsFix v' .. SCRIPT_VERSION .. ' untuk Android (MonetLoader).')
    imgui.TextWrapped('Perintah chat: /safix')
    imgui.TextColored(ACC4, 'Author: SANZZLUA')
end

local TAB_FUNCS = { tab_utama, tab_visual, tab_layar, tab_suara, tab_tampilan }

-- ---------------------------------------------------------------------
--  Jendela utama
-- ---------------------------------------------------------------------
imgui.OnFrame(function() return win[0] end, function()
    local rx, ry = getScreenResolution()
    local ww = math.min(rx * 0.72, 700 * MDS)
    local wh = math.min(ry * 0.86, 440 * MDS)

    if not wpos then wpos = { x = (rx - ww) / 2, y = (ry - wh) / 2 } end
    local keep = 90 * MDS   -- bagian header selalu tersisa di layar supaya masih bisa ditarik
    if wpos.x < keep - ww then wpos.x = keep - ww elseif wpos.x > rx - keep then wpos.x = rx - keep end
    if wpos.y < 0 then wpos.y = 0 elseif wpos.y > ry - keep then wpos.y = ry - keep end

    imgui.SetNextWindowPos(imgui.ImVec2(wpos.x, wpos.y), imgui.Cond.Always)
    imgui.SetNextWindowSize(imgui.ImVec2(ww, wh), imgui.Cond.Always)

    local flags = imgui.WindowFlags.NoTitleBar + imgui.WindowFlags.NoCollapse
        + imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.NoScrollWithMouse
        + imgui.WindowFlags.NoMove + imgui.WindowFlags.NoResize
    imgui.Begin('SA-ThsFix##main', win, flags)

    -- reset state sentuhan setiap jari menekan layar
    if imgui.IsMouseClicked(0) then
        drag_moved = false
        scroll_owner = nil
    end
    sl_active = false

    pcall(ensure_bg_texture)
    local ok_bg, err_bg = pcall(draw_background)
    if not ok_bg then print('[SA-ThsFix] background: ' .. tostring(err_bg)) end

    -- header: seluruh area judul bisa dipegang untuk memindah menu
    local sp = imgui.GetStyle().ItemSpacing.x
    local close_size = 34 * MDS
    local header_h = close_size
    local content_w = imgui.GetContentRegionAvail().x
    local hp = imgui.GetCursorScreenPos()
    imgui.InvisibleButton('##drag_header', imgui.ImVec2(content_w - close_size - sp, header_h))
    if imgui.IsItemActive() then
        local d = imgui.GetIO().MouseDelta
        wpos.x = wpos.x + d.x
        wpos.y = wpos.y + d.y
    end
    local hdl = imgui.GetWindowDrawList()
    local ty = imgui.CalcTextSize('SA-ThsFix').y
    hdl:AddText(imgui.ImVec2(hp.x + 4 * MDS, hp.y + (header_h - ty) / 2), col32(0.85, 0.72, 1.0, 1.0), 'SA-THSFIX V ' .. SCRIPT_VERSION)
    imgui.SameLine()
    imgui.PushStyleColor(imgui.Col.Button, imgui.ImVec4(0.70, 0.15, 0.20, 0.95))
    local close_pressed = imgui.Button('X##close', imgui.ImVec2(close_size, close_size))
    imgui.PopStyleColor()
    if tap(close_pressed) then
        win[0] = false
        save_cfg()
    end
    imgui.Separator()

    -- sidebar kiri: tombol ikon (seperti referensi)
    local side_w = 68 * MDS
    imgui.PushStyleColor(imgui.Col.ChildBg, imgui.ImVec4(0.03, 0.0, 0.08, 0.80))
    imgui.BeginChild('##sidebar', imgui.ImVec2(side_w, 0), true, imgui.WindowFlags.NoScrollbar)
    local bs = imgui.GetContentRegionAvail().x
    for i = 1, #TABS do
        local p = imgui.GetCursorScreenPos()
        local pressed = imgui.InvisibleButton('##tab' .. i, imgui.ImVec2(bs, bs))
        if tap(pressed) then tab = i end
        local dl = imgui.GetWindowDrawList()
        local act = (tab == i)
        local bgc = act and col32(0.62, 0.30, 1.0, 1.0) or col32(0.22, 0.08, 0.50, 0.90)
        dl:AddRectFilled(p, imgui.ImVec2(p.x + bs, p.y + bs), bgc, 8 * MDS)
        icon_draw(i, dl, p.x + bs / 2, p.y + bs / 2, bs * 0.26)
    end
    touch_scroll('side')
    imgui.EndChild()
    imgui.PopStyleColor()

    imgui.SameLine()

    -- isi (bisa digeser jari, scrollbar tetap ada tapi lebih besar)
    imgui.BeginChild('##content', imgui.ImVec2(0, 0), false)
    local ok, err = pcall(TAB_FUNCS[tab])
    if not ok then
        imgui.TextWrapped('Error: ' .. tostring(err))
        print('[SA-ThsFix] tab ' .. tab .. ': ' .. tostring(err))
    end
    touch_scroll('content')
    imgui.EndChild()

    imgui.End()
end)

-- ---------------------------------------------------------------------
--  Overlay FPS (tetap muncul walau menu terbuka)
-- ---------------------------------------------------------------------
imgui.OnFrame(function() return S.fps_overlay[0] end, function(self)
    self.HideCursor = true
    local rx, ry = getScreenResolution()
    local px = S.fps_x[0] / 100.0
    local py = S.fps_y[0] / 100.0
    imgui.SetNextWindowPos(imgui.ImVec2(px * rx, py * ry), imgui.Cond.Always, imgui.ImVec2(px, py))
    local flags = imgui.WindowFlags.NoTitleBar + imgui.WindowFlags.NoResize + imgui.WindowFlags.AlwaysAutoResize
        + imgui.WindowFlags.NoMove + imgui.WindowFlags.NoInputs + imgui.WindowFlags.NoSavedSettings
        + imgui.WindowFlags.NoFocusOnAppearing
    imgui.PushStyleColor(imgui.Col.WindowBg, imgui.ImVec4(0.05, 0.06, 0.18, 0.55))
    imgui.Begin('##safix_fps', nil, flags)
    imgui.TextColored(imgui.ImVec4(0.72, 0.70, 1.00, 1.00), string.format('FPS: %d', math.floor(imgui.GetIO().Framerate)))
    imgui.End()
    imgui.PopStyleColor()
end)

-- ---------------------------------------------------------------------
--  Perintah chat
-- ---------------------------------------------------------------------
local function toggle_menu()
    win[0] = not win[0]
    if not win[0] then save_cfg() end
end

pcall(sampRegisterChatCommand, 'safix', toggle_menu)

-- ---------------------------------------------------------------------
--  Loop utama
-- ---------------------------------------------------------------------
function main()
    wait(1500)
    print('[SA-ThsFix] Aktif. Perintah: /safix')
    pcall(fetch_background)
    pcall(check_update)

    local last_sig = snapshot()
    local t_slow = 0
    local prev_weather, prev_hud, prev_radar = false, false, false
    local player = PLAYER_PED or playerPed

    while true do
        wait(0)
        local now = os.clock()

        if update_req then
            update_req = false
            pcall(check_update)
        end

        -- kunci jam (tiap frame supaya tidak berjalan / ditimpa server)
        if S.time_lock[0] then
            write_clock(S.hour[0], S.minute[0])
        end

        -- suara
        if S.snd_on[0] then
            if S.snd_weapon[0] and player then
                local ok, shooting = pcall(isCharShooting, player)
                if ok and shooting then
                    local ok2, w = pcall(getCurrentCharWeapon, player)
                    local wf = ok2 and weapon_file(w) or nil
                    if wf and now - last_shot > (WEAPON_CD[w] or 0.11) then
                        last_shot = now
                        play_sound(wf, S.vol_weapon[0])
                    end
                end
            end
            if want_hit then want_hit = false; play_sound(group_file(GROUP_BY_KEY.hit), S.vol_hit[0]) end
            if want_pain then want_pain = false; play_sound(group_file(GROUP_BY_KEY.pain), S.vol_pain[0]) end
        else
            want_hit, want_pain = false, false
        end

        -- tugas berkala (setiap 0,5 detik)
        if now - t_slow > 0.5 then
            t_slow = now

            if S.weather_lock[0] then
                pcall(forceWeatherNow, S.weather_id[0])
            elseif prev_weather then
                pcall(releaseWeather)
            end
            prev_weather = S.weather_lock[0]

            if S.hide_hud[0] then
                pcall(displayHud, false)
            elseif prev_hud then
                pcall(displayHud, true)
            end
            prev_hud = S.hide_hud[0]

            if S.hide_radar[0] then
                pcall(displayRadar, false)
            elseif prev_radar then
                pcall(displayRadar, true)
            end
            prev_radar = S.hide_radar[0]

            clean_streams()

            local sig = snapshot()
            if sig ~= last_sig then
                last_sig = sig
                save_cfg()
            end
        end

    end
end

function onScriptTerminate(scr, quit_game)
    if scr == thisScript() then
        save_cfg()
        for i = #streams, 1, -1 do pcall(releaseAudioStream, streams[i]) end
        if S.hide_hud[0] then pcall(displayHud, true) end
        if S.hide_radar[0] then pcall(displayRadar, true) end
        if S.weather_lock[0] then pcall(releaseWeather) end
    end
end
