-- RUIN Finder: flags
-- RUIN members flag players they've grouped with as a Ninja, a Quitter, a
-- Scrub or Toxic, for the whole org. Join a party or raid with a flagged
-- player and Finder tells you: a line in chat, a window, a sound for the tag
-- (each can be turned on or off, and the sound picked), and a glow around
-- their party or raid frame in the tag's colour. The Flags tab lists the
-- org's flags; anyone can remove their own, officers any.
local ADDON, ns = ...
local R = RUIN_API
if not R then return end
local W = R.Widgets
local C = W.COLORS

local Flags = {}
ns.Flags = Flags
local M, db, cdb
local ui = {}

local MEDIA = "Interface\\AddOns\\RUIN_Finder\\Media\\"
Flags.TAGS = {
    { key = "ninja",   label = "Ninja",   rgb = { 1.00, 0.84, 0.10 }, hex = "ffd71a", sound = "ninja",
      tip = "Took loot that wasn't theirs: needed on everything, or ran off with it." },
    { key = "quitter", label = "Quitter", rgb = { 0.70, 0.42, 1.00 }, hex = "b36bff", sound = "quitter",
      tip = "Left the group partway, with no word." },
    { key = "scrub",   label = "Scrub",   rgb = { 1.00, 0.27, 0.25 }, hex = "ff4540", sound = "scrub",
      tip = "Didn't know their class or the fight, and wouldn't learn." },
    { key = "toxic",   label = "Toxic",   rgb = { 0.30, 1.00, 0.38 }, hex = "4dff61", sound = "toxic",
      tip = "Abusive or hostile to the group." },
}
local TAG = {}
for i, t in ipairs(Flags.TAGS) do TAG[t.key] = t; t.order = i end

-- sounds a tag can make: RUIN's own four, a few of the game's, or none
Flags.SOUNDS = {
    { key = "ninja",   label = "Swipe",          file = MEDIA .. "FlagNinja.ogg" },
    { key = "quitter", label = "Bell toll",      file = MEDIA .. "FlagQuitter.ogg" },
    { key = "scrub",   label = "Confusion",      file = MEDIA .. "FlagScrub.ogg" },
    { key = "toxic",   label = "Bubbling",       file = MEDIA .. "FlagToxic.ogg" },
    { key = "raid",    label = "Raid warning",   kit = "RAID_WARNING" },
    { key = "ready",   label = "Ready check",    kit = "READY_CHECK" },
    { key = "none",    label = "None" },
}
local SOUND = {}
for _, s in ipairs(Flags.SOUNDS) do SOUND[s.key] = s end

local KEEP = 180 * 86400        -- a flag lasts half a year
local DAILY = 40                -- flags one member can give in a day
local NOTE = 80

local function now() return GetServerTime() end
local function short(n) return R.Util.ShortName(n or "?") end
-- the same player however the name is spelt (spaces, realm, case)
local function key(name)
    if type(name) ~= "string" then return "" end
    return (name:gsub("%-.*$", ""):gsub("%s+", ""):lower())
end
Flags.Key = key

local function store()
    db.flags = type(db.flags) == "table" and db.flags or {}
    return db.flags
end
local function settings()
    cdb.flagAlerts = type(cdb.flagAlerts) == "table" and cdb.flagAlerts or {}
    local s = cdb.flagAlerts
    for k, v in pairs({ chat = true, popup = true, sound = true, glow = true }) do if s[k] == nil then s[k] = v end end
    s.sounds = type(s.sounds) == "table" and s.sounds or {}
    for _, t in ipairs(Flags.TAGS) do if not SOUND[s.sounds[t.key] or ""] then s.sounds[t.key] = t.sound end end
    return s
end
Flags.Settings = settings

---------------------------------------------------------------------------
-- The flags
---------------------------------------------------------------------------
-- A player's flags still standing: { { tag, by, t, note } ... } newest first, and counts by tag
function Flags.Of(name)
    local e = store()[key(name)]
    if not e then return nil end
    local list, counts = {}, {}
    for _, f in pairs(e.by or {}) do
        if not f.del and TAG[f.tag] and now() - (f.t or 0) <= KEEP then
            list[#list + 1] = f
            counts[f.tag] = (counts[f.tag] or 0) + 1
        end
    end
    if #list == 0 then return nil end
    table.sort(list, function(a, b) return (a.t or 0) > (b.t or 0) end)
    return list, counts, e.name
end

-- The tag a player shows: the one most members gave (the worse one on a tie)
function Flags.TopTag(name)
    local list, counts = Flags.Of(name)
    if not list then return nil end
    local best
    for _, t in ipairs(Flags.TAGS) do
        if counts[t.key] and (not best or counts[t.key] > counts[best.key]) then best = t end
    end
    return best, counts, list
end

local function clean(d)
    if type(d) ~= "table" or type(d.p) ~= "string" or type(d.by) ~= "string" or not TAG[d.tag] then return nil end
    local t = R:SaneTime(d.t)
    if not t then return nil end
    return { p = d.p:sub(1, 48), by = d.by:sub(1, 48), tag = d.tag, t = t, del = d.del and true or nil,
             note = tostring(d.note or ""):gsub("|", "/"):gsub("[\r\n]", " "):sub(1, NOTE) }
end

-- keep a flag (newer wins); true when it changed anything
local function keep(f)
    local s = store()
    local k = key(f.p)
    local e = s[k] or { name = f.p, by = {} }
    local bk = key(f.by)
    local old = e.by[bk]
    if old and (old.t or 0) >= f.t then return false end
    e.by[bk] = { tag = f.tag, by = f.by, t = f.t, note = f.note, del = f.del }
    e.name = f.p
    s[k] = e
    return true
end

local function myName() return R:GetPlayer().name end

-- Flag a player for the whole org.
function Flags.Add(name, tag, note)
    name = R.Util.Trim(name or "")
    if name == "" then return false, "Who? Type a name, or target them." end
    if not TAG[tag] then return false, "Pick Ninja, Quitter, Scrub or Toxic." end
    if key(name) == key(myName()) then return false, "You can't flag yourself." end
    -- no more than DAILY a day, so one bad evening can't flood the org
    local today, mine = now() - 86400, 0
    for _, e in pairs(store()) do
        local f = e.by and e.by[key(myName())]
        if f and not f.del and (f.t or 0) > today then mine = mine + 1 end
    end
    if mine >= DAILY then return false, "That's " .. DAILY .. " flags today. Try again tomorrow." end
    local f = clean({ p = name, by = myName(), tag = tag, t = now(), note = note })
    if not f then return false, "That flag couldn't be made." end
    keep(f)
    M:Send("FLAG", f, "ORG")
    Flags.Refresh()
    Flags.CheckGroup(true)
    return true, f
end

-- Take a flag back: your own, or (officers) anyone's.
function Flags.Remove(name, by)
    local e = store()[key(name)]
    local f = e and e.by[key(by or myName())]
    if not f or f.del then return false, "No such flag." end
    if key(f.by) ~= key(myName()) and not R:IsOfficer() then return false, "Only whoever gave a flag, or an officer, can remove it." end
    local gone = clean({ p = e.name, by = f.by, tag = f.tag, t = math.max(now(), (f.t or 0) + 1), note = f.note, del = true })
    keep(gone)
    M:Send("FLAG", gone, "ORG")
    Flags.Refresh()
    Flags.CheckGroup(true)
    return true
end

-- a flag from another member: they give their own; only officers take others' away
local lastHeard = -999
function Flags.OnFlag(_, d, sender)
    lastHeard = GetTime()
    local f = clean(d)
    if not f then return end
    local own = R:SameName(f.by, sender)
    if not own and not (f.del and R:IsOfficerName(sender)) then
        -- a share of someone else's flag: kept only when it isn't a removal
        if f.del then return end
    end
    if keep(f) then
        Flags.Refresh()
        Flags.CheckGroup(true)
    end
end

-- someone connected: one member (whoever goes first) shares the last months' flags
local sharePending = false
function Flags.Share()
    if sharePending then return end
    sharePending = true
    local asked = GetTime()
    C_Timer.After(6 + math.random() * 12, function()
        sharePending = false
        if lastHeard >= asked then return end
        local list = {}
        for _, e in pairs(store()) do
            for _, f in pairs(e.by or {}) do
                if now() - (f.t or 0) <= KEEP then
                    list[#list + 1] = { p = e.name, by = f.by, tag = f.tag, t = f.t, note = f.note, del = f.del }
                end
            end
        end
        table.sort(list, function(a, b) return (a.t or 0) > (b.t or 0) end)        -- the newest, when there are many
        for i = 1, math.min(120, #list) do M:Send("FLAG", list[i], "ORG", nil, R.PRIORITY.BULK) end
    end)
end

---------------------------------------------------------------------------
-- Your group: who's flagged, the alerts, the glow
---------------------------------------------------------------------------
local function groupUnits()
    local out = {}
    if IsInRaid and IsInRaid() then
        for i = 1, (GetNumGroupMembers and GetNumGroupMembers() or 0) do out[#out + 1] = "raid" .. i end
    elseif IsInGroup and IsInGroup() then
        for i = 1, 4 do out[#out + 1] = "party" .. i end
    end
    return out
end
local function unitName(unit)
    if not (UnitExists and UnitExists(unit)) or (UnitIsUnit and UnitIsUnit(unit, "player")) then return nil end
    local n = GetUnitName and GetUnitName(unit, true) or (UnitName and UnitName(unit))
    return n
end

-- the flagged players in your group now: { [unit] = { name, tag, counts, list } }
function Flags.InGroup()
    local out = {}
    for _, u in ipairs(groupUnits()) do
        local n = unitName(u)
        local tag, counts, list
        if n then tag, counts, list = Flags.TopTag(n) end
        if tag then out[u] = { name = n, tag = tag, counts = counts, list = list } end
    end
    return out
end

local told = {}            -- players already announced in this group
local function countsText(counts)
    local parts = {}
    for _, t in ipairs(Flags.TAGS) do
        if counts[t.key] then parts[#parts + 1] = ("|cff%s%s|r%s"):format(t.hex, t.label, counts[t.key] > 1 and (" x" .. counts[t.key]) or "") end
    end
    return table.concat(parts, ", ")
end
Flags.CountsText = countsText

function Flags.PlaySound(tagKey)
    local s = SOUND[settings().sounds[tagKey] or ""] or SOUND[tagKey]
    if not s or s.key == "none" then return false end
    if s.file and PlaySoundFile then return pcall(PlaySoundFile, s.file, "Master") end
    local kit = s.kit and SOUNDKIT and SOUNDKIT[s.kit]
    if kit and PlaySound then return pcall(PlaySound, kit, "Master") end
    return false
end

-- the window that names them
local function popup(entries)
    local f = ui.popup
    if not f then
        f = W.HudFrame and W.HudFrame("RUIN_FinderFlagAlert", "Finder", cdb, "flagPopupPos", { "TOP", UIParent, "TOP", 0, -160 })
            or CreateFrame("Frame", "RUIN_FinderFlagAlert", UIParent)
        f:SetSize(340, 120)
        if W.HudHeader then W.HudHeader(f, "Flagged by RUIN") end
        f.text = W.Label(f, "")
        f.text:SetPoint("TOPLEFT", 14, -36)
        f.text:SetPoint("RIGHT", -14, 0)
        f.text:SetJustifyH("LEFT")
        f.text:SetWordWrap(true)
        f.ok = W.Button(f, "Got it", 90, function() f:Hide() end)
        f.ok:SetPoint("BOTTOMRIGHT", -12, 10)
        if W.CloseButton then local x = W.CloseButton(f, function() f:Hide() end); x:SetPoint("TOPRIGHT", -4, -4) end
        f:SetFrameStrata("DIALOG")
        ui.popup = f
    end
    local lines = {}
    for _, e in ipairs(entries) do
        local latest = e.list[1]
        lines[#lines + 1] = ("%s%s|r  %s"):format(C.white, short(e.name), countsText(e.counts))
        if latest then
            lines[#lines + 1] = ("%s%s, %s%s|r"):format(C.dim, short(latest.by), W.Ago(now() - (latest.t or now())),
                (latest.note or "") ~= "" and (': "' .. latest.note .. '"') or "")
        end
    end
    f.text:SetText(table.concat(lines, "\n"))
    f:SetHeight(math.max(110, 64 + (f.text:GetStringHeight() or 40)))
    f:Show()
end
Flags.Popup = popup

-- Tell about anyone flagged who joined (once per player per group).
function Flags.CheckGroup(quiet)
    local here = Flags.InGroup()
    local present = {}
    for _, e in pairs(here) do present[key(e.name)] = true end
    for k in pairs(told) do if not present[k] then told[k] = nil end end
    if not quiet then
        local fresh = {}
        for _, e in pairs(here) do if not told[key(e.name)] then told[key(e.name)] = true; fresh[#fresh + 1] = e end end
        table.sort(fresh, function(a, b) return a.tag.order < b.tag.order end)
        if #fresh > 0 then
            local s = settings()
            if s.chat then
                for _, e in ipairs(fresh) do
                    local latest = e.list[1]
                    M:Print(("%s in your group is flagged %s by RUIN%s."):format(short(e.name), countsText(e.counts),
                        latest and (latest.note or "") ~= "" and (' (' .. short(latest.by) .. ': "' .. latest.note .. '")') or ""))
                end
            end
            if s.popup then popup(fresh) end
            if s.sound then Flags.PlaySound(fresh[1].tag.key) end
        end
    else
        -- a flag given or shared while they're with you: no alarm, just the glow
        for _, e in pairs(here) do told[key(e.name)] = true end
    end
    Flags.UpdateGlows(here)
end

-- the party and raid frames on screen, the game's and the compact ones
local function unitFrames()
    local out = {}
    local function add(f)
        if type(f) == "table" and f.IsShown then
            local u = f.unit or (f.GetAttribute and f:GetAttribute("unit")) or (f.displayedUnit)
            if type(u) == "string" then out[#out + 1] = { f = f, unit = u } end
        end
    end
    for i = 1, 5 do add(rawget(_G, "CompactPartyFrameMember" .. i)) end
    for i = 1, 4 do add(rawget(_G, "PartyMemberFrame" .. i)) end
    local pf = rawget(_G, "PartyFrame")
    if type(pf) == "table" then for i = 1, 4 do add(pf["MemberFrame" .. i]) end end
    for i = 1, 40 do add(rawget(_G, "CompactRaidFrame" .. i)) end
    for g = 1, 8 do for i = 1, 5 do add(rawget(_G, "CompactRaidGroup" .. g .. "Member" .. i)) end end
    return out
end

-- a glow around one frame, in a tag's colour
local glows = {}
local function glowFor(f)
    local g = glows[f]
    if g then return g end
    g = CreateFrame("Frame", nil, f)
    g:SetPoint("TOPLEFT", -3, 3)
    g:SetPoint("BOTTOMRIGHT", 3, -3)
    g:SetFrameLevel((f.GetFrameLevel and f:GetFrameLevel() or 1) + 8)
    g.edges = {}
    for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
        local t = g:CreateTexture(nil, "OVERLAY")
        t:SetTexture("Interface\\Buttons\\WHITE8X8")
        if t.SetBlendMode then t:SetBlendMode("ADD") end
        if side == "TOP" or side == "BOTTOM" then
            t:SetPoint(side .. "LEFT"); t:SetPoint(side .. "RIGHT"); t:SetHeight(2)
        else
            t:SetPoint("TOP" .. side); t:SetPoint("BOTTOM" .. side); t:SetWidth(2)
        end
        g.edges[#g.edges + 1] = t
    end
    -- a soft halo outside the edge
    g.halo = g:CreateTexture(nil, "BACKGROUND")
    g.halo:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    if g.halo.SetBlendMode then g.halo:SetBlendMode("ADD") end
    g.halo:SetPoint("TOPLEFT", -8, 8)
    g.halo:SetPoint("BOTTOMRIGHT", 8, -8)
    g.halo:SetTexCoord(0.2, 0.8, 0.2, 0.8)
    if g.CreateAnimationGroup then
        local ag = g:CreateAnimationGroup()
        if ag then
            ag:SetLooping("BOUNCE")
            local a = ag:CreateAnimation("Alpha")
            if a then a:SetFromAlpha(1); a:SetToAlpha(0.45); a:SetDuration(0.9) end
            g.pulse = ag
        end
    end
    g:Hide()
    glows[f] = g
    return g
end

function Flags.UpdateGlows(inGroup)
    inGroup = inGroup or Flags.InGroup()
    local byName = {}
    for _, e in pairs(inGroup) do byName[key(e.name)] = e end
    local on = settings().glow
    local seen = {}
    for _, uf in ipairs(unitFrames()) do
        local n = unitName(uf.unit)
        local e = on and n and byName[key(n)]
        if e then
            local g = glowFor(uf.f)
            local c = e.tag.rgb
            for _, t in ipairs(g.edges) do t:SetVertexColor(c[1], c[2], c[3], 1) end
            g.halo:SetVertexColor(c[1], c[2], c[3], 0.85)
            g.tag = e.tag.key
            g:Show()
            if g.pulse and not g.pulse:IsPlaying() then g.pulse:Play() end
            seen[uf.f] = true
        end
    end
    for f, g in pairs(glows) do if not seen[f] then g:Hide(); g.tag = nil end end
end
Flags.Glows = glows

---------------------------------------------------------------------------
-- The Flags tab
---------------------------------------------------------------------------
local function tagButtons(parent, onPick)
    local row = {}
    for i, t in ipairs(Flags.TAGS) do
        local b = W.Button(parent, ("|cff%s%s|r"):format(t.hex, t.label), 74, function() onPick(t.key) end)
        b.tip = t.tip
        row[i] = b
    end
    return row
end

function Flags.Build(page)
    -- flag someone
    local h = W.Header(page, "Flag a player")
    h:SetPoint("TOPLEFT", 0, -2)
    ui.name = W.EditBox(page, 180, nil, "Name (or target them)")
    ui.name:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 2, -8)
    ui.note = W.EditBox(page, 240, nil, "What happened (optional)")
    ui.note:SetPoint("LEFT", ui.name, "RIGHT", 8, 0)
    if ui.note.SetMaxLetters then ui.note:SetMaxLetters(NOTE) end
    ui.tagRow = tagButtons(page, function(tag)
        local name = R.Util.Trim(ui.name:GetText() or "")
        if name == "" and UnitExists and UnitExists("target") and UnitIsPlayer and UnitIsPlayer("target") then name = GetUnitName("target", true) or "" end
        local ok, err = Flags.Add(name, tag, ui.note:GetText())
        if ok then
            M:Print(("Flagged %s as %s for RUIN."):format(short(name), TAG[tag].label))
            ui.name:SetText(""); ui.note:SetText("")
        else M:Print(err) end
    end)
    for i, b in ipairs(ui.tagRow) do
        if i == 1 then b:SetPoint("TOPLEFT", ui.name, "BOTTOMLEFT", -2, -8) else b:SetPoint("LEFT", ui.tagRow[i - 1], "RIGHT", 6, 0) end
    end

    -- alerts
    local a = W.Header(page, "When a flagged player is in your group")
    a:SetPoint("TOPLEFT", ui.tagRow[1], "BOTTOMLEFT", 2, -14)
    local s = settings()
    local checks = {
        { "chat", "Say it in chat" }, { "popup", "Pop up a window" }, { "sound", "Play the tag's sound" }, { "glow", "Glow around their frame" },
    }
    ui.checks = {}
    for i, c in ipairs(checks) do
        local cb = W.Check(page, c[2], function() return settings()[c[1]] end, function(v) settings()[c[1]] = v and true or false; if c[1] == "glow" then Flags.UpdateGlows() end end)
        if i == 1 then cb:SetPoint("TOPLEFT", a, "BOTTOMLEFT", -2, -6)
        elseif i == 3 then cb:SetPoint("TOPLEFT", ui.checks[1], "TOPLEFT", 220, 0)
        else cb:SetPoint("TOPLEFT", ui.checks[i - 1], "BOTTOMLEFT", 0, -2) end
        ui.checks[i] = cb
    end
    ui.checks[4]:ClearAllPoints(); ui.checks[4]:SetPoint("TOPLEFT", ui.checks[3], "BOTTOMLEFT", 0, -2)
    -- a sound for each tag, with a test
    ui.sounds = {}
    local opts = {}
    for _, so in ipairs(Flags.SOUNDS) do opts[#opts + 1] = so.key end
    local prev
    for i, t in ipairs(Flags.TAGS) do
        local lbl = W.Label(page, ("|cff%s%s|r"):format(t.hex, t.label))
        if i == 1 then lbl:SetPoint("TOPLEFT", ui.checks[2], "BOTTOMLEFT", 4, -12) else lbl:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -10) end
        local dd = W.Dropdown(page, 130, opts, function() return settings().sounds[t.key] end, function(v) settings().sounds[t.key] = v; Flags.PlaySound(t.key) end)
        dd.format = function(v) return SOUND[v] and SOUND[v].label or tostring(v) end
        if dd.Refresh then dd.Refresh() end
        dd:SetPoint("LEFT", lbl, "LEFT", 64, 0)
        local test = W.Button(page, "Test", 54, function() Flags.PlaySound(t.key) end)
        test:SetPoint("LEFT", dd, "RIGHT", 6, 0)
        ui.sounds[t.key] = dd
        prev = lbl
    end

    -- the org's flags
    local l = W.Header(page, "Flagged by RUIN")
    l:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", -4, -18)
    ui.list = W.List(page, 26, function(row)
        row.text = W.Label(row, "")
        row.text:SetPoint("LEFT", 4, 0)
        row.text:SetPoint("RIGHT", row, "RIGHT", -90, 0)
        row.text:SetWordWrap(false)
        row.del = W.Button(row, "Remove", 76)
        row.del:SetPoint("RIGHT", -4, 0)
    end, function(row, e)
        local latest = e.list[1]
        row.text:SetText(("%s%s|r  %s  %s%s|r"):format(C.white, short(e.name), countsText(e.counts), C.dim,
            latest and (short(latest.by) .. " · " .. W.Ago(now() - (latest.t or now()))) or ""))
        local mine
        for _, f in ipairs(e.list) do if key(f.by) == key(myName()) then mine = f end end
        local can = mine or R:IsOfficer()
        row.del:SetShown(can and true or false)
        row.del:SetScript("OnClick", function() local ok, err = Flags.Remove(e.name, (mine or latest).by); if not ok then M:Print(err) end end)
        row.del.tip = mine and "Take back your flag" or "Remove the latest flag (officers)"
        row.tip = function(tip)
            tip:AddLine(short(e.name), 1, 1, 1)
            for _, f in ipairs(e.list) do
                local t = TAG[f.tag]
                tip:AddLine(("|cff%s%s|r  %s, %s%s"):format(t.hex, t.label, short(f.by), W.Ago(now() - (f.t or now())),
                    (f.note or "") ~= "" and (': "' .. f.note .. '"') or ""), 0.85, 0.85, 0.85, true)
            end
        end
    end)
    ui.list:SetEmptyText("Nobody is flagged yet. Flag someone above after a group goes wrong, and every RUIN member will know.")
    ui.list.frame:SetPoint("TOPLEFT", l, "BOTTOMLEFT", 0, -6)
    ui.list.frame:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -24, 0)
    page:SetScript("OnShow", Flags.Refresh)
    Flags.Refresh()
end

function Flags.Rows()
    local rows = {}
    for k, e in pairs(store()) do
        local list, counts = Flags.Of(e.name)
        if list then rows[#rows + 1] = { name = e.name, list = list, counts = counts } end
    end
    table.sort(rows, function(a, b) return (a.list[1].t or 0) > (b.list[1].t or 0) end)
    return rows
end

function Flags.Refresh()
    if not (ui.list and ui.list.frame and ui.list.frame:IsVisible()) then return end
    ui.list:SetItems(Flags.Rows())
end

function Flags.Init(module, chardb, accountdb)
    M, cdb, db = module, chardb, accountdb
    settings()
    -- forget old flags
    for k, e in pairs(store()) do
        for bk, f in pairs(e.by or {}) do if now() - (f.t or 0) > KEEP + 30 * 86400 then e.by[bk] = nil end end
        if not next(e.by or {}) then store()[k] = nil end
    end
    M:Listen("FLAG", Flags.OnFlag)
    -- a member connecting asks Finder's ASK: share the flags too
    local orig = M.OnAsk
    M.OnAsk = function(...) if orig then orig(...) end; Flags.Share() end
    local ev = CreateFrame("Frame")
    for _, e in ipairs({ "GROUP_ROSTER_UPDATE", "PLAYER_ENTERING_WORLD", "UNIT_NAME_UPDATE" }) do pcall(ev.RegisterEvent, ev, e) end
    Flags.events = ev
    local queued = false
    ev:SetScript("OnEvent", function(_, event)
        if queued then return end
        queued = true
        -- after the game has set up its frames for the new group
        C_Timer.After(0.6, function() queued = false; pcall(Flags.CheckGroup, false) end)
    end)
    -- the compact frames change unit as the group shuffles
    if hooksecurefunc and type(rawget(_G, "CompactUnitFrame_SetUnit")) == "function" then
        hooksecurefunc("CompactUnitFrame_SetUnit", function() if next(glows) or next(told) then C_Timer.After(0, function() pcall(Flags.UpdateGlows) end) end end)
    end
    M.Flags = Flags
end
