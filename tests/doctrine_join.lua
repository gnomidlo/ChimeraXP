local new=dofile("tests/support_harness.lua")
local M=dofile("src/chimeraxp/tactics_model.lua")
local T=dofile("src/chimeraxp/tactics.lua")
local I=dofile("src/chimeraxp/integration.lua")
local function fixture()
    local h=new()
    h.saved.tactics={doctrines=true}
    h.p.vitals.hp=100
    for _,list in ipairs({h.p.group.members,h.p.entities.entities}) do
        for _,m in ipairs(list) do m.hp=100 end
    end
    h.xp={started=false,phase="OFF"}
    h.api=T.new(h.ctx,M,I.new(h.ctx),{status=function() return h.xp end},function() end)
    return h
end
local function hp(h,id,value)
    for _,list in ipairs({h.p.group.members,h.p.entities.entities}) do
        for _,m in ipairs(list) do if m.id==id then m.hp=value end end
    end
    if id=="me" then h.p.vitals.hp=value end
    h.fresh()
end
local function trigger(h,prefix,value)
    for pattern,fn in pairs(h.triggers) do
        if pattern:find(prefix,1,true)==1 then
            matches={"",value};fn();matches=nil;return
        end
    end
    error("missing trigger "..prefix)
end
do
    local h=fixture()
    assert(h.api.toggle(true));h.fresh();h.advance(5.2)
    assert(#h.sent==1 and h.sent[1]=="doktryna")
    trigger(h,"^Kierujesz sie Doktryna","Wojny")
    hp(h,"petone",60);h.advance(1);assert(#h.sent==1)
    hp(h,"petone",59);h.advance(1);assert(h.sent[2]=="doktryna przetrwania")
    trigger(h,"^Przyjmujesz Doktryne","Przetrwania")
    hp(h,"petone",85);hp(h,"pettwo",84);h.advance(11)
    assert(#h.sent==2)
    hp(h,"pettwo",85);h.advance(1);assert(h.sent[3]=="doktryna wojny")
    h.triggers["Ta doktryna jest juz aktywna."]()
    assert(h.api.status().doctrine=="Wojny")
    hp(h,"petone",59);h.advance(1);assert(h.sent[4]=="doktryna przetrwania","urgent switch after confirmed war must not wait 10s")
    h.api.stop();h.advance(20);assert(#h.sent==4)
    h.dispose()
end
do
    local h=fixture()
    h.api.toggle(true);h.fresh();h.advance(30)
    assert(#h.sent==1 and h.api.status().doctrine_detail:find("Brak potwierdzenia",1,true))
    h.dispose()
end
do
    local h=fixture()
    h.api.option("doctrines",false);h.api.option("join_combat",true)
    h.p.combat.relations={{attacker="petone",defender="enemy1"}}
    h.api.toggle(true);h.fresh();h.advance(5.2)
    assert(h.sent[1]=="wesprzyj")
    h.advance(2);assert(#h.sent==1)
    h.p.combat.relations[2]={attacker="me",defender="enemy1"}
    h.fresh();h.advance(10);assert(#h.sent==1)
    h.dispose()
end
do
    local h=fixture()
    h.api.option("doctrines",false);h.api.option("join_combat",true)
    h.p.combat.relations={{attacker="petone",defender="enemy1"}}
    h.xp={started=true,phase="RETREAT",defensive_only=true}
    h.api.toggle(true);h.fresh();h.advance(10);assert(#h.sent==0)
    h.dispose()
end
do
    local h=fixture()
    h.api.option("doctrines",false);h.api.option("join_combat",true)
    h.p.combat.relations={{attacker="enemy1",defender="petone"},{attacker="pettwo",defender="enemy2"}}
    h.api.toggle(true);h.fresh();h.advance(5.2)
    assert(h.sent[1]=="wesprzyj","different targets / incoming attacks must not block generic assist")
    h.advance(5.2);assert(h.sent[2]=="wesprzyj","retry without confirmation, not every frame")
    h.p.combat.relations[3]={attacker="me",defender="enemy2"}
    h.fresh();h.advance(10);assert(#h.sent==2,"own attack confirms generic support")
    h.dispose()
end
print("PASS doctrine hysteresis, confirmation, timeout, standalone join and retreat guard")
