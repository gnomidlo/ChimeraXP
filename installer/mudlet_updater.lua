-- ChimeraXP online installer/update manager for Mudlet 5.x.
-- Public source only; never needs a GitHub account or access token.
-- Keep this bootstrap independent of the Chimera plugin API.
chimera_xp_updater = chimera_xp_updater or {}
local U = chimera_xp_updater
U.base = "https://raw.githubusercontent.com/gnomidlo/ChimeraXP/"
U.ref_url = "https://api.github.com/repos/gnomidlo/ChimeraXP/git/ref/heads/main"
U.root = getMudletHomeDir() .. "/ChimeraXP"
U.plugin_dir = getMudletHomeDir() .. "/chimera_wtyczki/chimera_autoexp"
U.target = U.plugin_dir .. "/init.lua"
U.version = "1.2"

-- SHA-256 (FIPS 180-4). The bootstrap also works on Lua 5.1 without LuaBitOp.
local word_limit = 2^32
local function shift_right(word, bits)
    return math.floor(word / 2^bits)
end
local function rotate_right(word, bits)
    return shift_right(word, bits) + (word % 2^bits) * 2^(32 - bits)
end

local xor, band
do
    local ok, bit = pcall(require, "bit")
    if ok and type(bit) == "table" and type(bit.bxor) == "function" and type(bit.band) == "function" then
        xor = function(a, b) return bit.bxor(a, b) % word_limit end
        band = function(a, b) return bit.band(a, b) % word_limit end
    else
        local xor_nibbles = {}
        for a = 0, 15 do
            for b = 0, 15 do
                local x, y = a, b
                local value = 0
                for power = 0, 3 do
                    value = value + ((x + y) % 2) * 2^power
                    x, y = math.floor(x / 2), math.floor(y / 2)
                end
                xor_nibbles[a * 16 + b] = value
            end
        end
        xor = function(a, b)
            local result, weight = 0, 1
            while weight < word_limit do
                result = result + weight * xor_nibbles[(a % 16) * 16 + b % 16]
                a, b, weight = math.floor(a / 16), math.floor(b / 16), weight * 16
            end
            return result
        end
        band = function(a, b) return (a + b - xor(a, b)) / 2 end
    end
end

local sha_rounds = {
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
}

local function word_bytes(word)
    return string.char(shift_right(word, 24), shift_right(word, 16) % 256, shift_right(word, 8) % 256, word % 256)
end

local function sha256(data)
    local size = #data
    data = data .. "\128" .. string.rep("\0", (55 - size) % 64)
        .. word_bytes(math.floor(size / 2^29)) .. word_bytes((size * 8) % word_limit)
    local h0, h1, h2, h3, h4, h5, h6, h7 =
        0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19
    local schedule = {}
    for offset = 1, #data, 64 do
        for i = 1, 16 do
            local index = offset + (i - 1) * 4
            local a, b, c, d = data:byte(index, index + 3)
            schedule[i] = ((a * 256 + b) * 256 + c) * 256 + d
        end
        for i = 17, 64 do
            local x, y = schedule[i - 15], schedule[i - 2]
            local sigma0 = xor(xor(rotate_right(x, 7), rotate_right(x, 18)), shift_right(x, 3))
            local sigma1 = xor(xor(rotate_right(y, 17), rotate_right(y, 19)), shift_right(y, 10))
            schedule[i] = (schedule[i - 16] + sigma0 + schedule[i - 7] + sigma1) % word_limit
        end
        local a, b, c, d, e, f, g, h = h0, h1, h2, h3, h4, h5, h6, h7
        for i = 1, 64 do
            local sigma1 = xor(xor(rotate_right(e, 6), rotate_right(e, 11)), rotate_right(e, 25))
            local choose = xor(g, band(e, xor(f, g)))
            local t1 = (h + sigma1 + choose + sha_rounds[i] + schedule[i]) % word_limit
            local sigma0 = xor(xor(rotate_right(a, 2), rotate_right(a, 13)), rotate_right(a, 22))
            local majority = xor(band(a, b), band(c, xor(a, b)))
            a, b, c, d, e, f, g, h = (t1 + sigma0 + majority) % word_limit, a, b, c,
                (d + t1) % word_limit, e, f, g
        end
        h0, h1, h2, h3 = (h0 + a) % word_limit, (h1 + b) % word_limit, (h2 + c) % word_limit, (h3 + d) % word_limit
        h4, h5, h6, h7 = (h4 + e) % word_limit, (h5 + f) % word_limit, (h6 + g) % word_limit, (h7 + h) % word_limit
    end
    return string.format("%08x%08x%08x%08x%08x%08x%08x%08x", h0, h1, h2, h3, h4, h5, h6, h7)
end

local function say(s, color)
    if type(cecho) == "function" then
        cecho("\n<" .. (color or "aquamarine") .. ">[ChimeraXP]<reset> " .. tostring(s) .. "\n")
    end
end

local function read(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local d = f:read("*a")
    f:close()
    return d
end

local function mkdirs(path)
    local ok, lfs = pcall(require, "lfs")
    if not ok or not lfs or type(lfs.mkdir) ~= "function" then
        return false, "Brak LuaFileSystem (lfs)."
    end
    local sep = package.config:sub(1, 1)
    local current, prefix = "", ""
    if path:match("^%a:[/\\]") then
        prefix, path = path:sub(1, 2) .. sep, path:sub(4)
    elseif path:sub(1, 1) == sep then
        prefix, path = sep, path:sub(2)
    end
    current = prefix
    for part in path:gmatch("[^/\\]+") do
        if current ~= "" and current:sub(-1) ~= sep then current = current .. sep end
        current = current .. part
        if lfs.attributes(current, "mode") ~= "directory" then
            local done, err = lfs.mkdir(current)
            if not done then return false, tostring(err) end
        end
    end
    return true
end

local function version(v)
    local a, b, c, beta = tostring(v or ""):match("^(%d+)%.(%d+)%.(%d+)%-beta%.(%d+)$")
    if beta then return {tonumber(a), tonumber(b), tonumber(c), 0, tonumber(beta)} end
    a, b, c = tostring(v or ""):match("^(%d+)%.(%d+)%.(%d+)$")
    if a then return {tonumber(a), tonumber(b), tonumber(c), 1, 0} end
    return nil
end

local function compare(a, b)
    local x, y = version(a), version(b)
    if not y then return nil end
    if not x then return -1 end
    for i = 1, 5 do
        if x[i] < y[i] then return -1 end
        if x[i] > y[i] then return 1 end
    end
    return 0
end

local marker = "-- Chimera AutoExp 5 / standalone plugin"
local function plugin_version(data)
    if not data or data:sub(1, #marker) ~= marker then return nil end
    local embedded = data:match('version%s*=%s*"([^"]+)"')
    return version(embedded) and embedded
end

local function parse_manifest(data)
    if not data or not data:find('"name"%s*:%s*"ChimeraXP"') or
        data:match('"schema"%s*:%s*(%d+)') ~= "1" then return nil end
    local v = data:match('"version"%s*:%s*"([^"%s]+)"')
    local file = data:match('"path"%s*:%s*"([^"%s]+)"')
    local sha = data:match('"sha256"%s*:%s*"([0-9a-f]+)"')
    if not version(v) or file ~= "plugins/chimera_autoexp/init.lua" or not sha or #sha ~= 64 then
        return nil
    end
    return {version = v, sha256 = sha}
end

function U:_cleanup()
    if self.handlers then
        for _, handle in ipairs(self.handlers) do
            pcall(killAnonymousEventHandler, handle)
        end
    end
    if self.timeout then pcall(killTimer, self.timeout) end
    self.timeout = nil
    self.handlers = nil
    self.waiting = nil
end

function U:_fail(message)
    local filename = self.waiting
    self:_cleanup()
    self.busy, self.release, self.commit = false, nil, nil
    if filename then pcall(os.remove, filename) end
    say(message, "orange")
end

function U:_fetch(stage, url)
    local destination = self.root .. "/.online-" .. self.request_id .. "-" .. stage .. ".tmp"
    self:_cleanup()
    self.waiting = destination
    pcall(os.remove, destination)
    self.handlers = {
        registerAnonymousEventHandler("sysDownloadDone", function(_, filename)
            if filename ~= destination or self.waiting ~= destination then return end
            self:_downloaded(stage, filename)
        end),
        registerAnonymousEventHandler("sysDownloadError", function(_, err, filename)
            if filename ~= destination or self.waiting ~= destination then return end
            self:_fail("Nie udalo sie pobrac pliku z GitHuba: " .. tostring(err))
        end)
    }
    local ok, result, err = pcall(downloadFile, destination, url)
    if self.waiting ~= destination then return end
    if not ok or result == false or (result == nil and err ~= nil) then
        return self:_fail("Nie mozna uruchomic pobierania: " .. tostring(err or result))
    end
    if type(tempTimer) == "function" then
        self.timeout = tempTimer(60, function()
            if self.waiting == destination then self:_fail("Przekroczono czas pobierania ChimeraXP.") end
        end)
    end
end

function U:_install(downloaded, release)
    local remote_version = release.version
    if not downloaded or downloaded:sub(1, #marker) ~= marker or
        plugin_version(downloaded) ~= remote_version or #downloaded < 10000 or
        #downloaded > 500000 then
        return self:_fail("Pobrany plik nie jest prawidlowa wtyczka ChimeraXP.")
    end
    if sha256(downloaded) ~= release.sha256 then
        return self:_fail("Blad integralnosci SHA-256. Instalacja przerwana.")
    end
    local compile = loadstring or load
    if not compile or not compile(downloaded, "@chimera_autoexp/init.lua") then
        return self:_fail("Pobrany plik zawiera blad skladni Lua.")
    end
    local existing = read(self.target)
    if existing and existing:sub(1, #marker) ~= marker then
        return self:_fail("W katalogu wtyczki jest nierozpoznany plik: " .. self.target)
    end
    local installed = plugin_version(existing)
    if existing and not installed then
        return self:_fail("Nie rozpoznano wersji poprzedniej wtyczki.")
    end
    if existing and compare(installed, remote_version) >= 0 then
        os.remove(self.waiting)
        self:_cleanup(); self.busy, self.release, self.commit = false, nil, nil
        if self.verbose then say("Masz juz wersje " .. installed .. ".") end
        return
    end
    local ok, err = mkdirs(self.plugin_dir)
    if not ok then return self:_fail("Nie udalo sie utworzyc katalogu: " .. tostring(err)) end
    local backup
    if existing then
        local backups = self.root .. "/backups"
        ok, err = mkdirs(backups)
        if not ok then return self:_fail("Nie mozna utworzyc kopii: " .. tostring(err)) end
        for n = 1, 1000 do
            local candidate = backups .. "/init-" .. os.date("%Y%m%d-%H%M%S") .. "-" .. n .. ".lua"
            if not read(candidate) then backup = candidate; break end
        end
        if not backup then return self:_fail("Nie mozna wybrac nazwy kopii zapasowej.") end
        local moved, why = os.rename(self.target, backup)
        if not moved then return self:_fail("Nie mozna zabezpieczyc starej wersji: " .. tostring(why)) end
    end
    local moved, why = os.rename(self.waiting, self.target)
    if not moved then
        if backup then
            local restored, err = os.rename(backup, self.target)
            if not restored then
                return self:_fail("Nie udalo sie zapisac ani przywrocic wtyczki: " .. tostring(err)
                    .. ". Kopia zapasowa: " .. backup)
            end
        end
        return self:_fail("Blad zapisu wtyczki: " .. tostring(why))
    end
    self:_cleanup(); self.busy, self.release, self.commit = false, nil, nil
    say("Zainstalowano AutoExp " .. remote_version .. (backup and " (kopia poprzedniej wersji zachowana)." or "."))
    say("Wylacz stary pakiet EXP, a nastepnie wykonaj /przeladuj. Profile expowisk zostaly zachowane.", "light_slate_blue")
end

function U:_downloaded(stage, filename)
    local body = read(filename)
    if not body then return self:_fail("Nie mozna odczytac pobranego pliku.") end
    if stage == "ref" then
        local commit = body:match('"sha"%s*:%s*"([0-9a-f]+)"')
        if not commit or #commit ~= 40 then
            return self:_fail("GitHub zwrocil nieprawidlowy identyfikator wydania.")
        end
        os.remove(filename)
        self.commit = commit
        self:_fetch("manifest", self.base .. commit .. "/manifest.json")
    elseif stage == "manifest" then
        local release = parse_manifest(body)
        pcall(os.remove, filename)
        if not release then return self:_fail("GitHub zwrocil nieprawidlowy manifest.") end
        self.release = release
        local existing = read(self.target)
        local installed = plugin_version(existing)
        if existing and not installed then
            return self:_fail("Obca lub uszkodzona wtyczka. Nie nadpisuje jej.")
        end
        local cmp = compare(installed, release.version)
        if not cmp then return self:_fail("Niepoprawny numer wersji na GitHubie.") end
        if cmp >= 0 then
            self:_cleanup(); self.busy, self.release, self.commit = false, nil, nil
            if self.verbose then say("ChimeraXP jest aktualna (" .. (installed or "brak") .. ").") end
            return
        end
        self:_fetch("plugin", self.base .. self.commit .. "/plugins/chimera_autoexp/init.lua")
    elseif stage == "plugin" then
        if not self.release then return self:_fail("Utracono dane wersji.") end
        self:_install(body, self.release)
    end
end

-- Called from /exp aktualizuj (verbose=true) or on every profile startup.
function U:check(verbose)
    if self.busy then
        if verbose then say("Pobieranie aktualizacji juz trwa.") end
        return false
    end
    local ok, err = mkdirs(self.root)
    if not ok then say("Brak dostepu do katalogu ChimeraXP: " .. tostring(err), "tomato"); return false end
    if type(downloadFile) ~= "function" then
        say("Twoja wersja Mudleta nie obsluguje downloadFile().", "tomato")
        return false
    end
    self.busy, self.verbose = true, verbose == true
    -- Resolve main once. Manifest and payload then use the same immutable commit.
    self.check_serial = (self.check_serial or 0) + 1
    self.request_id = tostring(os.time()) .. "-" .. tostring(self.check_serial)
    self:_fetch("ref", self.ref_url .. "?check=" .. self.request_id)
    return true
end

-- Each profile has its own package script/global and its own plugin directory.
-- Do not reload an active patrol automatically when an update arrives.
U:_cleanup()
U.busy, U.release, U.commit = false, nil, nil
if type(tempTimer) == "function" then
    tempTimer(0, function() U:check(false) end)
else
    U:check(false)
end
