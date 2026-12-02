local new=dofile("tests/support_harness.lua")
local P=dofile("plugins/chimera_autoexp/init.lua")
local function fixture(settings)
    local h=new();h.saved.tactics=settings or {}
    h.p.vitals.hp=100
    for _,m in ipairs(h.p.group.members) do m.hp=m.maxhp end
    for _,e in ipairs(h.p.entities.entities) do e.hp=e.maxhp end
    h.api=P.setup(h.ctx)
    return h
end
do
    local h=fixture()
    assert(not h.api.tactics.status().on and not h.api.status().started)
    h.p.combat.relations={{attacker="petone",defender="enemy1"},{attacker="enemy1",defender="petone"}}
    h.api.tactics.option("join_combat",true)
    h.fresh();h.advance(1)
    assert(h.sent[1]=="wesprzyj","no profile, no protection, no patrol")
    h.p.combat.relations[3]={attacker="me",defender="enemy1"}
    h.api.tactics.option("party_attack",true)
    h.fresh();h.advance(1)
    assert(h.sent[2]=="rozkaz druzynie zaatakowac enemy1","focus without either cover option")
    h.api.tactics.toggle(false)
    assert(h.api.tactics.status().party_attack and h.api.tactics.status().join_combat)
    h.api.stop();assert(h.api.tactics.status().party_attack,"stop patrol leaves tactics")
    h.api.stop_all();local n=#h.sent;h.advance(10)
    assert(#h.sent==n and not h.api.tactics.status().party_attack and not h.api.tactics.status().join_combat)
    h.dispose()
end
do
    local h=fixture({doctrines=true})
    h.fresh();h.advance(1)
    assert(h.sent[1]=="doktryna" and not h.api.tactics.status().on,"doctrines independently active")
    h.dispose()
end
do
    local h=fixture({party_attack=true})
    h.p.room.area="Kregi Shoona, poziom 4 #852429670";h.p.room.area_id="3fa8938ee59274e7"
    h.p.combat.relations={{attacker="me",defender="enemy1"}}
    h.fresh();h.advance(2)
    assert(h.sent[1]=="rozkaz druzynie zaatakowac enemy1","manual Tower combat is not defensive-only (after roster stabilization)")
    h.emit("chimera.session.end");local n=#h.sent;h.advance(10);assert(#h.sent==n)
    h.dispose()
end
do
    local h=fixture({party_attack=false,join_combat=false})
    h.p.combat.relations={{attacker="petone",defender="enemy1"}}
    h.fresh();h.advance(8);assert(#h.sent==0)
    h.dispose()
end
do
    local h=new()
    h.saved.selected="a"
    h.saved.profiles={a={name="a",route={"rooma"},targets={"Goblin"},safeRoom="safe",partyAttack=true},
        b={name="b",route={"rooma"},targets={"Goblin"},safeRoom="safe",partyAttack=false}}
    h.api=P.setup(h.ctx)
    assert(h.api.tactics.status().party_attack,"migrate selected legacy profile once")
    h.api.request("wybierz","b")
    assert(h.api.tactics.status().party_attack,"selecting a different terrain does not alter global state")
    h.api.tactics.option("party_attack",false)
    local saved=h.saved
    h.dispose()
    local reload=new();reload.saved=saved
    reload.api=P.setup(reload.ctx)
    assert(not reload.api.tactics.status().party_attack,"explicit global OFF wins on reload")
    reload.dispose()
end
print("PASS global independent tactics, manual Tower, persistence and stop semantics")
