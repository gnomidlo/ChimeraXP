local new=dofile("tests/support_harness.lua")
local P=dofile("plugins/chimera_autoexp/init.lua")
local Safety=dofile("src/chimeraxp/safety.lua")
local function fixture()
    local h=new();h.saved.tactics={join_combat=true}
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
    h.emit("chimera.room.entities",h.p.entities);h.emit("chimera.group.state",h.p.group);h.emit("chimera.combat.state",h.p.combat);h.advance(.2)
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
-- Reproduction of the reported GMCP snapshot. Profile intentionally contains
-- only ettins: the goblinka is already attacking an ally, not a new target.
local function marsh()
    local h=new();h.saved.tactics={join_combat=true}
    local room="a72a154af8909144"
    local me,uz,za,gob="ebd955e645286cc27-1","ebd955e645286cc27-2","ebd955e645286cc27-3","ebd955e645286cc27-258"
    h.p.char={id=me,name="Xochitl"}
    h.p.room={id=room,area="Bagna",exits={wyjscie="safe"}}
    h.p.vitals={hp=100,fatigue=0,encumbrance=24}
    h.p.group={leader=me,members={
        {id=me,name="Xochitl",self=1,here=1,hp=2800,maxhp=2800},
        {id=uz,name="Uzzarna",self=0,here=1,hp=1900,maxhp=2020},
        {id=za,name="Zathrika",self=0,here=1,hp=1576,maxhp=1700}}}
    h.p.entities={room=room,entities={
        {id=me,name="Xochitl",kind="player",relation="self",group_role="leader",hp=2800,maxhp=2800,states={}},
        {id=za,name="Zathrika",kind="npc",relation="ally",group_role="member",hp=1576,maxhp=1700,states={}},
        {id=uz,name="Uzzarna",kind="npc",relation="ally",group_role="member",hp=1900,maxhp=2020,states={}},
        {id=gob,name="Wsciekla duza goblinka",kind="npc",relation="hostile",group_role="none",hp=823,maxhp=1380,states={}}}}
    h.p.combat={room=room,primary="",covers={},relations={{attacker=uz,defender=gob},{attacker=gob,defender=uz}}}
    h.saved.profiles={test={name="Bagna",route={room},targets={"ettin"},avoid={},safeRoom="safe",rules={maxEnemies=8,retreatHP=35}}}
    h.saved.selected="test"
    getRoomIDbyHash=function(id) return id==room and 1 or 2 end
    return h,me,uz,za,gob
end
do
    local h,me,uz,za,gob=marsh()
    h.api=P.setup(h.ctx);h.api.request("start");h.advance(.1)
    assert(h.sent[1]=="wesprzyj","reported GMCP: ally fights an NPC outside profile targets")
    h.p.combat.relations[3]={attacker=me,defender=gob}
    h.emit("chimera.room.entities",h.p.entities);h.emit("chimera.group.state",h.p.group);h.emit("chimera.combat.state",h.p.combat);h.advance(5);assert(#h.sent==1,"confirmed actual target stops retries")
    h.dispose()
end
do
    local h,me,uz,za,gob=marsh()
    local ettin="ebd955e645286cc27-257"
    local gobfight=h.p.combat.relations
    table.insert(h.p.entities.entities,{id=ettin,name="Brunatnoszary dwuglowy ettin",kind="npc",relation="hostile",hp=10,maxhp=100})
    h.p.combat.relations={{attacker=za,defender=ettin}}
    h.api=P.setup(h.ctx);h.api.request("start");h.advance(.1)
    assert(h.sent[1]=="wesprzyj")
    table.remove(h.p.entities.entities)
    h.p.combat.relations=gobfight
    h.emit("chimera.room.entities",h.p.entities);h.emit("chimera.group.state",h.p.group);h.emit("chimera.combat.state",h.p.combat);h.advance(.1)
    assert(h.sent[2]=="wesprzyj","dead pending target cannot delay supporting a different live fight")
    h.dispose()
end
do
    local h=marsh()
    h.saved.profiles.test.avoid={"goblinka"}
    h.api=P.setup(h.ctx);h.api.request("start");h.advance(.1)
    for _,cmd in ipairs(h.sent) do assert(cmd~="wesprzyj","explicit avoid remains a guard") end
    h.dispose()
end
do
    local h=marsh()
    h.api=P.setup(h.ctx);h.api.request("start")
    h.emit("sysDataSendRequest","sysDataSendRequest","zabij ettin")
    h.advance(2);assert(#h.sent==0,"manual acknowledgement window respected")
    h.advance(2);assert(h.sent[1]=="wesprzyj","manual target hold no longer prevents joining")
    h.dispose()
end
print("PASS assist first, rate limit, any target confirms, incoming and safety guards; marsh GMCP regression")
