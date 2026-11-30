local new=dofile("tests/support_harness.lua")
local P=dofile("plugins/chimera_autoexp/init.lua")
local function fixture(route)
    local h=new()
    local ids={rooma=1,roomb=2,roomc=3}
    local exits={
        rooma={wschod="roomb",zachod="roomc"},
        roomb={wschod="roomc",zachod="rooma"},
        roomc={wschod="rooma",zachod="roomb"},
    }
    getRoomIDbyHash=function(id) return ids[id] end
    getRoomHashByID=function(num)
        for id,n in pairs(ids) do if num==n then return id end end
    end
    getPath=function(a,b) speedWalkPath={b};return a~=b end
    h.p.vitals={hp=100,fatigue=0}
    local roster={}
    for _,e in ipairs(h.p.entities.entities) do
        if e.relation~="hostile" then roster[#roster+1]=e end
    end
    local function place(id,mob)
        h.p.room={id=id,key=id,exits=exits[id]}
        local entities={}
        for _,e in ipairs(roster) do entities[#entities+1]=e end
        if mob then entities[#entities+1]=mob end
        h.p.entities={room=id,entities=entities}
        h.p.combat={room=id,primary="",self_active=0,relations={}}
    end
    place("rooma")
    local use=h.ctx.use
    h.ctx.use=function(ctx,n)
        if n=="mapper" then return {current_room=function() return ids[h.p.room.id] end} end
        return use(ctx,n)
    end
    h.saved.selected="test"
    h.saved.profiles={test={name="Test",route=route or {"rooma","roomb","roomc"},
        targets={"goblin"},avoid={"pajak"},safeRoom="rooma",
        rules={minRoomRevisit=60,maxEnemies=3}}}
    h.api=P.setup(h.ctx)
    function h.arrive(id,mob,escape)
        place(id,mob)
        h.emit("chimera.room.changed",{id=id,how=escape and "reczny" or "chodzik"})
        h.emit("chimera.room.entities",h.p.entities)
        h.emit("chimera.combat.state",h.p.combat)
        if not escape then h.emit("chimera.walk.arrived",{map_room=ids[id],target=id}) end
        h.advance(.1)
    end
    h.api.request("start");h.advance(.1)
    return h
end

do
    local h=fixture()
    assert(h.moves[1]==2)
    h.arrive("roomb");assert(h.moves[2]==3)
    h.arrive("roomc")
    assert(h.moves[3]==1 and h.time<60,"a completed pass immediately starts another")
    h.arrive("rooma",{id="respawn",name="Goblin",kind="npc",relation="hostile",hp=100,maxhp=100})
    assert(h.sent[1]=="zabij respawn","newly respawned target is immediately attacked")
    h.dispose()
end
do
    local h=fixture()
    assert(h.moves[1]==2)
    h.arrive("roomb",{id="spider",name="Wielki pajak",kind="npc",relation="hostile"})
    assert(h.sent[1]=="e","escape toward remaining safe patrol point")
    h.arrive("roomc",nil,true)
    assert(h.moves[2]==1,"hazard does not impose a global rest when safe route remains")
    h.arrive("rooma")
    assert(h.moves[3]==3,"continue through safe rooms, not the quarantined room")
    assert(not h.api.status().paused and not h.api.status().fallback)
    h.dispose()
end
do
    local h=fixture({"rooma"})
    assert(#h.moves==0 and h.api.status().phase=="COOLDOWN","one-room profile waits for actual respawn")
    h.advance(2)
    assert(#h.moves==0 and #h.sent==0)
    h.dispose()
end
print("PASS continuous patrol: immediate second pass, respawn, individual hazard quarantine and one-room guard")
