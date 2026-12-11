-- Run from ChimeraXP repository root (Lua >= 5.1 compatible).
local os_execute = os.execute
local dir = (TEST_TMP or "/tmp") .. "/chimera_xp_updater_smoke_" .. os.time()
assert(os_execute('mkdir -p "' .. dir .. '"'))
getMudletHomeDir = function() return dir end
package.preload.lfs = function()
    return {
        attributes = function(path, field)
            local p = io.popen('test -d "' .. path .. '" && printf yes')
            local s = p:read("*a"); p:close()
            return s == "yes" and "directory" or nil
        end,
        mkdir = function(path)
            return os_execute('mkdir -p "' .. path .. '"')
        end,
    }
end
local function contents(path)
    local f = assert(io.open(path, "rb"))
    local data = f:read('*a'); f:close(); return data
end
local function exists(path)
    local f = io.open(path, "rb")
    if f then f:close(); return true end
    return false
end
local logs={}
cecho=function(s) logs[#logs+1]=s end
local events, next_id = {},0
registerAnonymousEventHandler=function(event,handler)
    next_id=next_id+1
    events[next_id]={name=event,fn=handler}
    return next_id
end
killAnonymousEventHandler=function(id) events[id]=nil end
local function emit(name,...)
    local arr={}
    for _,record in pairs(events) do if record.name==name then arr[#arr+1]=record.fn end end
    for _,fn in ipairs(arr) do fn(name,...) end
end
local manifest = contents('manifest.json')
local plugin = contents('plugins/chimera_autoexp/init.lua')
local original_version=assert(manifest:match('"version"%s*:%s*"([^"]+)"'))
local release_hashes = {
    '903093da0d2dd0cb40d00f14d09577705ee5aae344e1ac2f198f02cc4898b62b',
    'b9881ff1a1f43df33dadd6382a3fe9a8e51145a80203d3022c7e810e4e50f5c8',
}
local branch = string.rep('a', 40)
local function release(beta)
    local version = '99.0.0-beta.' .. beta
    local sha = assert(release_hashes[beta])
    branch = string.rep(tostring(beta), 40)
    manifest = string.format('{"name":"ChimeraXP","schema":1,"version":"%s","files":'
        .. '[{"path":"plugins/chimera_autoexp/init.lua","sha256":"%s"}]}', version, sha)
    plugin = '-- Chimera AutoExp 5 / standalone plugin\nreturn {version = "' .. version .. '"}\n-- '
        .. string.char(195, 182) .. string.rep('x', 10000) .. '\n'
end
local missing=false
local urls={}
local commit
local corrupt, defer = false, false
local deferred
local start_error
downloadFile=function(destination,url)
    urls[#urls+1]=url
    if start_error then return nil, 'cannot start' end
    if defer then
        deferred = destination
        return true
    end
    if missing then
        emit('sysDownloadError',"offline",destination,url)
        return true
    end
    local body
    if url:find('/git/ref/heads/main?check=',1,true) then
        commit, branch = branch, string.rep('b', 40)
        body = '{"object":{"sha":"' .. commit .. '","type":"commit"}}'
    elseif url:find('/' .. commit .. '/manifest.json',1,true) then body=manifest
    elseif url:find('/' .. commit .. '/plugins/chimera_autoexp/init.lua',1,true) then
        body = corrupt and plugin:gsub('xx', 'xy', 1) or plugin
    else error('Unexpected '.. url) end
    local f=assert(io.open(destination,'wb'));f:write(body);f:close()
    emit('sysDownloadDone',destination,#body,url)
    return true
end
local timer, timer_id
tempTimer = function(delay, fn)
    if delay == 0 then return fn() end
    timer, timer_id = fn, (timer_id or 0) + 1
    return timer_id
end
killTimer = function(id)
    if timer_id == id then timer = nil end
end
assert(loadfile('installer/mudlet_updater.lua'))()
local target=dir..'/chimera_wtyczki/chimera_autoexp/init.lua'
assert(contents(target)==plugin,'initial install must use public GitHub version')
assert(#urls==3,'installer fetches commit, manifest and plugin')
local U=chimera_xp_updater
assert(not U.busy,'download completes')
assert(U:check(true),'manual update request starts')
assert(contents(target)==plugin,'noop update retains current source')
assert(#urls==5,'no need to redownload source when already on version')
-- A newer public release must replace plugin with a backup.
release(1)
assert(U:check(true),'new release download')
assert(contents(target)==plugin,'updated source')
local old=io.popen('find "'..dir..'/ChimeraXP/backups" -type f | head -1')
local backup=old:read('*l');old:close()
assert(backup and contents(backup):find('version = "'..original_version..'"',1,true),'backups work')
local working = contents(target)
release(2)
corrupt = true
local rename = os.rename
os.rename = function()
    error('a checksum failure must happen before renaming any file')
end
assert(U:check(true), 'corrupt update attempted')
assert(not U.busy and logs[#logs]:find('SHA-256', 1, true), 'wrong hash is reported')
assert(contents(target) == working, 'corrupt source preserves working plugin')
corrupt = false
os.rename = function(from, to)
    if to == target and from:match('%-plugin%.tmp$') then return nil, 'simulated swap failure' end
    return rename(from, to)
end
assert(U:check(true), 'update with a write failure attempted')
os.rename = rename
assert(not U.busy and logs[#logs]:find('Blad zapisu', 1, true))
assert(contents(target) == working, 'failed swap restores working plugin')
-- Network errors must not touch working code.
missing=true
assert(U:check(true),'offline check attempted')
assert(contents(target)==working,'offline update must preserve installed source')
-- Another request and an unrelated download must not complete an active request.
missing = false
defer = true
assert(U:check(true))
assert(not U:check(true))
emit('sysDownloadDone', deferred .. '.unrelated')
assert(U.busy)
assert(timer, 'active download starts a timeout')()
assert(not U.busy and not timer and logs[#logs]:find('Przekroczono czas', 1, true))
start_error = true
assert(U:check(true), 'request after timeout attempted')
assert(not U.busy and not timer and logs[#logs]:find('cannot start', 1, true))
start_error = false
defer = false
-- Unknown file in the plugin location must not be overwritten.
missing=false
local f=assert(io.open(target,'wb'));f:write('-- foreign package, not AutoExp');f:close()
assert(U:check(true),'foreign target check attempted')
assert(contents(target)=='-- foreign package, not AutoExp','foreign file must not be touched')
-- Do not cache main between checks. Download files by the resolved commit.
local previous = {}
for _,url in ipairs(urls) do
    if url:find("/git/ref/heads/main",1,true) then
        assert(url:find("?check=",1,true), "main ref request needs cache busting")
        assert(not previous[url], "every ref fetch URL should be unique")
        previous[url] = true
    end
end
print('online-updater smoke tests PASS: pinned release, backup, checksum, rollback, offline, concurrent check, foreign file',#urls)
os_execute('rm -rf "'..dir..'"')

