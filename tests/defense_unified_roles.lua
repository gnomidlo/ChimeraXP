-- Defense 3.0: one risk planner, exactly four roles, no stale task/target
-- gates, profile persistence and safe migration.
local new=dofile("tests/support_harness.lua")
local M=dofile("src/chimeraxp/tactics_model.lua")
local T=dofile("src/chimeraxp/tactics.lua")
local I=dofile("src/chimeraxp/integration.lua")
local function hp(h,id,value)
    for _,list in ipairs({h.p.group.members,h.p.entities.entities}) do
        for _,m in ipairs(list) do
            if m.id==id then m.hp=value;m.maxhp=100 end
        end
    end
    if id=="me" then h.p.vitals.hp=value end
end
local function configured()
    local h=new()
    h.saved.tactics={
        role="asekuracja",team_orders=false,team_broadcast=false,
        minions={
            {id="petone",name="petone",task="protect",target_id="friend"},
            {id="pettwo",name="pettwo",task="self"},
        },
        profiles={
            petone={name="petone",kind="npc",role="tank",min_hp=55,max_load=4},
            pettwo={name="pettwo",kind="npc",role="standard",min_hp=65,max_load=2},
        }
    }
    h.xp={started=false}
    h.api=T.new(h.ctx,M,I.new(h.ctx),
        {status=function() return h.xp end},function() end)
    return h
end

do
    local c=M.defaults({role="support",minions={{id="petone",task="reserve"},
        {id="pettwo",task="protect",target_id="me"}},
        profiles={
            petone={name="petone",kind="npc",role="tank",min_hp=55,max_load=4},
            pettwo={name="pettwo",kind="npc",role="offtank",min_hp=60,max_load=3}
        },
        protect=true,protect_id="pettwo",tank_id="petone",schema=2})
    assert(c.schema==3 and c.role=="chroniony")
    assert(c.minions[1].task==nil and c.minions[2].target_id==nil)
    assert(c.protect==nil and c.protect_id==nil and c.tank_id==nil)
    assert(c.profiles.petone.role=="obronca" and not c.profiles.petone.enabled,
        "legacy reserve is disabled, role preserved")
    assert(c.profiles.pettwo.role=="asekurant"
        and c.profiles.pettwo.min_hp==70 and c.profiles.pettwo.max_load==2,
        "old default role thresholds convert to the new preset")
    local defaults=M.defaults({})
    assert(defaults.role=="zrownowazony" and #M.roles==4)
end

do
    local h=configured()
    hp(h,"me",54);hp(h,"petone",100);hp(h,"pettwo",100)
    h.p.combat.relations={{attacker="enemy1",defender="me"},
        {attacker="enemy2",defender="me"},
        {attacker="enemy3",defender="me"}}
    assert(h.api.toggle(true));h.fresh();h.advance(5.2)
    assert(h.sent[1] and h.sent[1]:match("^rozkaz pet%a+ zaslonic ciebie$"),
        "no stale 'protect' task may block a rescue of the wounded leader")
    local rows=h.api.rows()
    for _,r in ipairs(rows) do
        if r.id=="petone" then assert(r.role=="obronca") end
        if r.id=="pettwo" then assert(r.role=="zrownowazony") end
    end
    assert(h.saved.tactics and h.saved.tactics.schema==3
        and h.saved.tactics.minions[1].task==nil
        and h.saved.tactics.minions[1].target_id==nil,
        "legacy tasks and protection targets are permanently removed on migration")
    h.dispose()
end

do
    local h=configured()
    h.fresh()
    assert(h.api.configure("petone","role","asekurant"))
    assert(h.saved.tactics.profiles.petone.role=="asekurant")
    -- Server ID changes on the next summon; name remains unique.
    for _,list in ipairs({h.p.group.members,h.p.entities.entities}) do
        for _,m in ipairs(list) do
            if m.id=="petone" then m.id="petone2" end
        end
    end
    h.fresh()
    assert(h.saved.tactics.profiles.petone2
        and h.saved.tactics.profiles.petone2.role=="asekurant",
        "name+kind identity restores previous pet role after entity ID change")
    assert(not h.saved.tactics.profiles.petone,"avoid ambiguous history")
    local row
    for _,r in ipairs(h.api.rows()) do if r.id=="petone2" then row=r end end
    assert(row and row.role=="asekurant")
    h.dispose()
end

do
    local h=configured()
    h.fresh()
    assert(h.api.configure("pettwo","role","chroniony"))
    local c=h.saved.tactics
    local s=assert(M.snapshot(h.gmcp))
    hp(h,"me",90)
    s=assert(M.snapshot(h.gmcp))
    h.p.combat.relations={{attacker="enemy1",defender="petone"}}
    s=assert(M.snapshot(h.gmcp))
    s.risk={petone={level="critical",hp=30}}
    local plan=M.plan(s,c,{false,false,true,false})
    assert(not (plan and plan.kind=="cover" and plan.actor=="pettwo"),
        "Protected role must not take attackers even for critical rescue")
    local reason=M.explain_cover(s,c,{false,false,true,false},{}, "petone")
    assert(reason:find("rola Chroniony",1,true),
        "explicit role and safety limit are visible in diagnostics")
    h.dispose()
end

do
    local h=new()
    local c=M.defaults({team_orders=true,team_broadcast=false,
        minions={{id="petone"},{id="pettwo"}}})
    h.p.vitals.hp=50
    h.p.combat.relations={{attacker="enemy1",defender="me"}}
    local snap=assert(M.snapshot(h.gmcp))
    snap.risk={me={level="critical",hp=50}}
    local plan=M.plan(snap,c,{true,false,false,true})
    assert(plan and plan.channel==4 and plan.kind=="cover"
        and (plan.actor=="friend" or plan.actor=="tank"),
        "when opted in, players also take individual covers under the same planner")
    assert(M.command(plan,snap)=="rozkaz "..plan.actor.." zaslonic ciebie",
        "player-directed rescue uses the proper untargeted leader-cover command")
    h.dispose()
end

-- A fresh controller models a profile reload with no live state carried over.
local function party(saved,prepare)
    local h=new()
    h.saved.tactics=saved
    if prepare then prepare(h) end
    h.api=T.new(h.ctx,M,I.new(h.ctx),{status=function() return {started=false} end},function() end)
    return h
end
local function rename(h,old,id,name)
    for _,list in ipairs({h.p.group.members,h.p.entities.entities}) do
        for _,m in ipairs(list) do
            if m.id==old then m.id=id;m.name=name end
        end
    end
end
local function row(h,id)
    for _,r in ipairs(h.api.rows()) do if r.id==id then return r end end
    error("missing member "..id)
end
do
    local h=party(nil,function(t)
        rename(t,"friend","player1","Żmija")
        rename(t,"petone","npc1","Żmija")
    end)
    assert(h.api.configure("player1","role","chroniony"))
    assert(h.api.configure("npc1","role","obronca"))
    assert(h.api.configure("npc1","min_hp",75))
    assert(h.api.configure("npc1","max_load",3))
    assert(h.api.configure("npc1","enabled",false))
    local saved=h.saved.tactics
    h.dispose()
    h=party(saved,function(t)
        -- The server swapped IDs on reconnect. No Combat.State yet.
        rename(t,"friend","npc1","  ŻMIJA ")
        rename(t,"petone","player1","żmija")
        t.p.combat=nil
    end)
    local pet=row(h,"player1")
    assert(pet.role=="obronca" and pet.min_hp==75 and pet.max_load==3 and not pet.enabled)
    assert(row(h,"npc1").role=="chroniony" and row(h,"npc1").enabled)
    assert(h.api.configure("npc1","role","asekurant"))
    rename(h,"npc1","player2","Żmija")
    h.emit("chimera.group.state")
    assert(row(h,"player2").role=="asekurant" and not h.saved.tactics.profiles.npc1)
    assert(not h.api.configure("npc1","role","obronca"),"stale ID must be rejected")
    -- Dismiss, then summon with a new ID. Group arrives before entities.
    local group,entities=h.p.group.members,h.p.entities.entities
    local g,e=table.remove(group,4),table.remove(entities,4)
    h.fresh()
    g.id="newpet";table.insert(group,4,g)
    h.emit("chimera.group.state")
    assert(not h.saved.tactics.profiles.newpet)
    e.id=g.id;table.insert(entities,4,e);h.emit("chimera.room.entities")
    assert(row(h,"newpet").role=="obronca" and not row(h,"newpet").enabled)
    assert(#h.sent==0 and not h.api.status().on)
    h.dispose()
end
do
    -- The old format is migrated without AUTO, even with more than two NPCs.
    local old={schema=3,profiles={
        oldplayer={name="friend",kind="player",role="asekurant",min_hp=85},
        oldpet={name="petone",kind="npc",role="chroniony"},
    }}
    local h=party(old,function(t)
        table.insert(t.p.group.members,{id="third",name="Third",here=1})
        table.insert(t.p.entities.entities,{id="third",name="Third",kind="npc",relation="ally"})
    end)
    assert(h.api.status().ambiguous and not row(h,"petone").slot)
    assert(row(h,"petone").role=="chroniony" and row(h,"friend").min_hp==85)
    rename(h,"friend","second","friend")
    h.fresh()
    assert(row(h,"second").role=="asekurant")
    assert(#h.sent==0)
    h.dispose()
end
do
    local h=party()
    assert(h.api.configure("friend","role","chroniony"))
    rename(h,"friend","one","friend")
    rename(h,"tank","two"," FRIEND ")
    h.fresh()
    assert(row(h,"one").role=="zrownowazony" and row(h,"two").role=="zrownowazony")
    assert(h.api.configure("one","role","obronca"))
    assert(row(h,"one").role=="obronca" and row(h,"two").role=="zrownowazony")
    rename(h,"one","other","Else")
    h.fresh()
    assert(row(h,"two").role=="zrownowazony","an ID-only decision must not leak to a namesake")
    h.dispose()
end
do
    local h=party({schema=3,profiles={
        first={name="friend",kind="player",role="obronca"},
        second={name="Friend",kind="player",role="chroniony"},
    }})
    assert(row(h,"friend").role=="zrownowazony","conflicting history needs a fresh decision")
    assert(h.api.configure("friend","role","asekurant"))
    rename(h,"friend","first","friend")
    h.fresh()
    assert(row(h,"first").role=="asekurant","explicit role supersedes old IDs")
    rename(h,"first","first","Other")
    h.fresh()
    assert(row(h,"first").role=="zrownowazony","a reused ID alone is insufficient")
    h.dispose()
end
print("PASS Defense 3.0: named profiles, relog, summon, ambiguity, legacy migration and party safety")
