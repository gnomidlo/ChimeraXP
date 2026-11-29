local new=dofile("tests/support_harness.lua")
local P=dofile("plugins/chimera_autoexp/init.lua")
local Safety=dofile("src/chimeraxp/safety.lua")
local function fixture()
    local h=new()
    h.p.vitals={hp=100,fatigue=0}
    h.saved.profiles={test={name="Test",route={"rooma"},targets={"Goblin"},avoid={},safeRoom="safe",rules={maxEnemies=8,retreatHP=35}}}
    h.saved.selected="test"
    h.p.combat.relations={{attacker="petone",defender="enemy1"},{attacker="pettwo",defender="enemy2"}}
    getRoomIDbyHash=function(id) return id=="rooma" and 1 or 2 end
    h.api=P.setup(h.ctx)
    return h
end
do
    local h=fixture()
    h.api.request("start");h.advance(.1)
    assert(h.sent[1]=="wesprzyj","join before choosing the most wounded enemy")
    h.advance(2);assert(#h.sent==1,"wait for confirmation")
    h.advance(2);assert(h.sent[2]=="wesprzyj","retry when no confirmation")
    h.p.combat.relations[3]={attacker="me",defender="enemy3"}
    h.fresh();h.advance(.2)
    assert(#h.sent==2,"any actual target confirms assist")
    h.dispose()
end
do
    local h=fixture()
    h.p.combat.relations={{attacker="enemy1",defender="petone"}}
    assert(Safety.assist_target(h.gmcp)=="enemy1","incoming attack is a party fight")
    h.p.combat.relations[2]={attacker="me",defender="enemy2"}
    assert(not Safety.assist_target(h.gmcp),"already attacking")
    h.p.combat.relations={{attacker="enemy1",defender="petone"}}
    h.p.entities.entities[#h.p.entities.entities+1]={id="outsider",kind="player",relation="neutral"}
    h.p.combat.relations[2]={attacker="outsider",defender="pettwo"}
    assert(not Safety.assist_target(h.gmcp),"never assist PvP")
    h.p.combat.relations={{attacker="enemy1",defender="petone"}}
    assert(not Safety.assist_target(h.gmcp,function() return false end),"unapproved opponent")
    h.p.combat.room="elsewhere";assert(not Safety.assist_target(h.gmcp),"stale combat")
    h.dispose()
end
print("PASS assist first, rate limit, any target confirms, incoming and safety guards")
