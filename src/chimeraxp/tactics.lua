-- Own maneuvers and orders have independent in-flight confirmations.
-- Every plan is re-evaluated against current GMCP.
local T={}
function T.new(ctx,M,integration,patrol,changed,legacy_focus)
    local gmcp=ctx:use("gmcp")
    local api={};for k,v in pairs(gmcp) do api[k]=v end
    api.char=api.char or function() return {} end
    local persisted=ctx:saved("tactics",nil)
    local imported=persisted or integration.migrate_tactics()
    local config=M.defaults(imported or {})
    -- One-time migration: existing explicit global value wins; otherwise
    -- preserve an opt-in from the selected profile, saved Tower or old team flags.
    if legacy_focus~=nil and config.party_attack==nil then
        config.party_attack=legacy_focus==true or (config.team_orders and config.team_broadcast)
    end
    if not config.self_profile then
        config.self_profile=M.profile_defaults({role=config.role})
    end
    config.confirmed_minions=type(persisted)=="table" and type(persisted.confirmed_minions)=="table" and persisted.confirmed_minions or {}
    -- Collective commands need live server verification before opt-in.
    if not persisted then config.team_broadcast=false end
    local S={on=config.protection,phase="WYŁĄCZONA",detail="Brak aktywnych funkcji taktyki.",
        enabled={true,true,true,true},received={},blocked={0,0,0,0},support={0,0,0,0},
        retreat_until=0,last={},transfers={},pending=nil,own_pending=nil,barrier=0,destroyed=false,sending=false,
        actor_ready_at={},health={},threat=nil,
        doctrine=nil,doctrine_wait=nil,doctrine_retry=0,doctrine_failed=false,join_until=0}
    local E={}
    local function now() return type(getEpoch)=="function" and getEpoch() or os.time() end
    local function notify() if not S.destroyed and changed then changed() end end
    local function save() ctx:save("tactics",config) end
    local function phase(name,detail) S.phase=name;S.detail=detail;notify() end
    local function actor_ready(id)
        return id and (S.actor_ready_at[id] or 0) or 0
    end
    local function lock_actor(id,t,duration)
        if id then S.actor_ready_at[id]=math.max(actor_ready(id),t+(duration or 15)) end
    end
    local function unlock_actor(id)
        if id then S.actor_ready_at[id]=now() end
    end
    -- Health telemetry remains session-local. A hit is a negative HP delta
    -- observed in live GMCP, not damage inferred from the number of attackers.
    local function observe_health(s,t)
        if not s or not s.members then return end
        for id,member in pairs(s.members) do
            if type(member.hp)=="number" then
                local value=math.max(0,math.min(100,member.hp))
                local h=S.health[id]
                if not h or t<h.at or t-h.at>45 then
                    S.health[id]={hp=value,at=t,hits={}}
                else
                    if value<h.hp then
                        h.hits[#h.hits+1]={at=t,damage=h.hp-value}
                    end
                    h.hp=value;h.at=t
                    local kept={}
                    for _,hit in ipairs(h.hits) do
                        if hit.at>=t-30 then kept[#kept+1]=hit end
                    end
                    h.hits=kept
                end
            end
        end
    end
    local function evaluate_health(s,t)
        local risk,most={},nil
        for id,member in pairs(s.members or {}) do
            local hp=member.hp or 100
            local h=S.health[id];local short,long=0,0
            if h then
                for _,hit in ipairs(h.hits) do
                    if hit.at>=t-5 then short=short+hit.damage end
                    if hit.at>=t-25 then long=long+hit.damage end
                end
            end
            -- Use fixed windows; a pair of near-simultaneous GMCP packets
            -- cannot create an unbounded damage-per-second estimate.
            local rate=math.max(short/5,long/25)
            local eta=rate>0 and math.max(0,(hp-35)/rate) or nil
            local attackers=#(s.attackers[id] or {})
            local level="stable"
            -- Massive aggro is a threat multiplier once HP is already low;
            -- eight weak mobs at full HP alone do not force a panic maneuver.
            if hp<=35 or short>=18 or (hp<=80 and eta and eta<=15)
                or (attackers>=5 and hp<=65) then level="critical"
            elseif hp<=55 or short>=8 or (eta and eta<=30)
                or (attackers>=5 and hp<=85) then level="warning" end
            local data={level=level,hp=hp,damage5=short,damage25=long,
                rate=rate,eta=eta,attackers=attackers}
            risk[id]=data
            if data.attackers>0 and (not most or
                (level=="critical" and most.level~="critical") or
                (level=="warning" and most.level=="stable") or
                (level==most.level and hp<most.hp)) then
                most={id=id,name=member.name,level=level,hp=hp,rate=rate,eta=eta}
            end
        end
        S.threat=most
        return risk
    end
    local function collect_health()
        local s=M.party(api)
        if s then observe_health(s,now()) end
        return s
    end
    local function snapshot() return M.snapshot(api) end
    local function display() return snapshot() or M.party(api) end
    -- The stable profile is independent of P1/P2 and of the GMCP ID.
    -- Keep the ID view for exact matches, legacy callers and namesakes.
    local function index_profile(id,p,key)
        if key then
            for previous,other in pairs(config.profiles) do
                if previous~=id and M.profile_key(other)==key then config.profiles[previous]=nil end
            end
        end
        config.profiles[id]=p
    end
    local function restore_profiles(s)
        if not s then return false end
        local dirty=false
        for id,member in pairs(s.members) do
            local key=member.profile_key
            local old=config.profiles[id]
            if id~=s.self_id and old and not old.name and old.enabled==false
                and old.kind=="npc" and member.minion and key then
                old.name=member.name
                config.named_profiles[key]=M.profile_defaults(old)
                dirty=true
            end
            local saved=config.named_profiles[key]
            if saved and (not old or old.name~=member.name or old.kind~=member.kind) then
                local copy=M.profile_defaults(saved)
                copy.name=member.name
                index_profile(id,copy,key)
                dirty=true
            end
        end
        return dirty
    end
    local function detect(party)
        local roster=M.roster(api)
        if not roster then return end
        local restored=restore_profiles(party or M.party(api))
        S.ambiguous=#roster>2
        -- Never guess which two NPCs to command in a larger party.
        if S.ambiguous then
            if restored then save() end
            return
        end
        local used,dirty={},false
        for _,p in ipairs(config.minions) do
            for _,member in ipairs(roster) do
                if member.id==p.id then
                    if p.name and p.name~=member.name then
                        p.id=nil -- server recycled this ID for a different NPC
                    else
                        used[p.id]=true
                    end
                end
            end
        end
        -- Prefer the previous name over the alphabetical roster position.
        for _,p in ipairs(config.minions) do
            if not used[p.id] then
                for _,member in ipairs(roster) do
                    if not used[member.id] and member.name==p.name then
                        p.id,p.name=member.id,member.name
                        used[member.id]=true
                        dirty=true
                        break
                    end
                end
            end
        end
        for i,p in ipairs(config.minions) do
            if not used[p.id] then
                local candidate
                for _,member in ipairs(roster) do
                    if not used[member.id] then candidate=member;break end
                end
                if candidate then
                    p.id,p.name=candidate.id,candidate.name
                    used[p.id]=true;dirty=true
                    -- Readiness belongs to an entity ID, never a slot.
                    S.blocked[i+1]=0
                    S.support[i+1]=math.max(S.support[i+1],now()+1)
                    S.enabled[i+1]=true
                    if S.pending and S.pending.channel==i+1 then S.pending=nil end
                else
                    p.id=nil
                    p.name=nil
                end
            end
            if p.id and used[p.id] then
                local member=nil
                for _,m in ipairs(roster) do if m.id==p.id then member=m end end
                if member then
                    config.confirmed_minions[i]={id=p.id,name=p.name}
                end
            end
        end
        if dirty then
            -- A new GMCP identity can arrive between group/entity packets.
            -- Hold only routine party target orders for one second; urgent
            -- individual protection remains fully available.
            S.support[4]=math.max(S.support[4],now()+1)
        end
        if dirty or restored then save() end
    end
    local doctrine_names={wojny="Wojny",przetrwania="Przetrwania",wiedzy="Wiedzy"}
    local function doctrine_reset()
        S.doctrine=nil;S.doctrine_wait=nil;S.doctrine_retry=0;S.doctrine_failed=false
    end
    local function doctrine_send(cmd)
        S.sending=true
        local ok,err=pcall(ctx.send,ctx,cmd,true)
        S.sending=false
        if not ok then
            S.doctrine_wait=nil;S.doctrine_failed=true
            ctx.log.warn("Doktryny: "..tostring(err))
        end
        return ok
    end
    local function doctrine_tick(s,t)
        if not config.doctrines or S.doctrine_failed then return false end
        local me=s.members[s.self_id]
        if not me or not me.hp or me.hp<=0 or me.stunned then return false end
        local has_ally=false
        for id in pairs(s.members) do if id~=s.self_id then has_ally=true;break end end
        if not has_ally then return false end
        local wait=S.doctrine_wait
        if wait then
            if t-wait.at<4 then return false end
            S.doctrine_wait=nil;S.doctrine=nil
            if wait.kind=="query" then
                S.doctrine_failed=true;notify();return false
            end
        end
        if t<S.doctrine_retry then return false end
        if not S.doctrine then
            S.doctrine_wait={kind="query",at=t}
            return doctrine_send("doktryna")
        end
        local wanted=M.doctrine(s,S.doctrine)
        if wanted and wanted~=S.doctrine then
            S.doctrine_wait={kind="set",value=wanted,at=t}
            S.doctrine_retry=t+10
            return doctrine_send("doktryna "..wanted)
        end
        return false
    end
    local function active()
        return S.on or config.party_attack==true or config.join_combat or config.doctrines
    end
    local function activate()
        local current=snapshot()
        S.received=current and {entities=now(),group=now(),combat=now()} or {}
        collect_health()
        phase("SYNCHRONIZACJA",current and "Oceniam stan drużyny." or "Czekam na aktualne dane GMCP.")
    end
    function E.stop(reason)
        S.on=false;config.protection=false;config.party_attack=false
        config.join_combat=false;config.doctrines=false
        S.pending=nil;S.own_pending=nil;S.received={};doctrine_reset();S.join_until=0
        S.barrier=math.max(S.barrier,now()+3)
        save()
        phase("WYŁĄCZONA",reason or "Zatrzymano wszystkie funkcje taktyki.")
    end
    function E.toggle(value)
        if S.destroyed then return false end
        local enable=value==true or (value==nil and not S.on)
        if enable then
            local reason=integration.check(nil)
            if reason then phase("BLOKADA",reason);return false,reason end
        end
        local was=active()
        S.on=enable;config.protection=enable
        if not enable then
            S.own_pending=nil
            if S.pending and S.pending.kind~="support" and S.pending.kind~="team_attack" then S.pending=nil end
        end
        if enable then
            S.barrier=now()+5
            if not was then activate() end
        end
        save()
        if not active() then phase("WYŁĄCZONA","Brak aktywnych funkcji taktyki.") else notify() end
        return true
    end
    function E.rows()
        local s=display();local rows={}
        if not s then return rows end
        local function add(id)
            local m=s.members[id];local policy=M.policy(s,config,id)
            local ch=id==s.self_id and 1 or 4;local slot
            for i,p in ipairs(config.minions) do
                if m.minion and p.id==id and (not p.name or p.name==m.name) then ch=i+1;slot=i end
            end
            rows[#rows+1]={id=id,name=m.name,kind=m.kind,role=id==s.self_id and config.role or policy.role,
                enabled=policy.enabled and S.enabled[ch],channel=ch,slot=slot,
                min_hp=policy.min_hp,max_load=policy.max_load,
                cooldown=math.max(0,math.ceil(math.max(S.blocked[ch] or 0,actor_ready(id))-now())),
                self=id==s.self_id}
        end
        add(s.self_id)
        local ids={};for id in pairs(s.members) do if id~=s.self_id then ids[#ids+1]=id end end
        table.sort(ids,function(a,b) if s.members[a].name==s.members[b].name then return a<b end return s.members[a].name<s.members[b].name end)
        for _,id in ipairs(ids) do add(id) end
        return rows
    end
    function E.configure(id,key,value,expected)
        if S.destroyed then return false end
        local current=display()
        local member=current and current.members[id]
        if not member then return false end
        if expected and (member.name~=expected.name or member.kind~=expected.kind) then
            return false
        end
        local own=id==current.self_id
        local old=M.profile_for(current,config,id)
        local p=M.profile_defaults(old or {name=member.name,kind=member.kind})
        p.name,p.kind=member.name,member.kind
        if key=="role" then
            if not M.labels[value] then return false end
            p.role=value
            p.min_hp=M.presets[value].min_hp
            p.max_load=M.presets[value].max_load
            if own then config.role=value end
        elseif key=="enabled" then p.enabled=value==true
        elseif key=="min_hp" then
            p.min_hp=math.max(40,math.min(100,math.floor(tonumber(value) or p.min_hp)))
        elseif key=="max_load" then
            p.max_load=math.max(0,math.min(5,math.floor(tonumber(value) or p.max_load)))
        else return false end
        if own then
            config.self_profile=p
        else
            index_profile(id,p,member.profile_key)
            if member.profile_key then
                config.named_profiles[member.profile_key]=M.profile_defaults(p)
            else
                -- A manual change among namesakes applies to this ID only.
                local key=M.profile_key(p)
                if key then config.named_profiles[key]=nil end
            end
        end
        if key=="enabled" then
            for _,row in ipairs(E.rows()) do
                if row.id==id and row.channel<4 then
                    S.enabled[row.channel]=p.enabled
                end
            end
        end
        save();notify();return true
    end
    function E.option(key,value)
        if S.destroyed then return false end
        if key=="team_orders" or key=="team_broadcast" or key=="retreat" or key=="mass"
            or key=="doctrines" or key=="join_combat" or key=="party_attack" then
            local was=active()
            config[key]=value==true
            if key=="doctrines" then doctrine_reset() end
            if key=="join_combat" then S.join_until=0 end
            if key=="party_attack" and not config.party_attack and S.pending
                and (S.pending.kind=="support" or S.pending.kind=="team_attack") then S.pending=nil end
            if not was and active() then activate() end
            save()
            if not active() then phase("WYŁĄCZONA","Brak aktywnych funkcji taktyki.") else notify() end
            return true
        end
        return false
    end
    function E.bind(slot,id,expected)
        if S.destroyed or (slot~=1 and slot~=2) then return false end
        local s=display();local member=s and s.minions[id]
        if not member or (expected and (member.name~=expected.name or member.kind~=expected.kind)) then return false end
        if config.minions[3-slot].id==id then return false end
        local pet=config.minions[slot];pet.id=id;pet.name=member.name
        config.confirmed_minions[slot]={id=id,name=member.name}
        S.enabled[slot+1]=true;S.blocked[slot+1]=0
        restore_profiles(s)
        save();phase("PRZYPISANO","Pachołek przypisany. Rola zapamiętana; automat wybierze manewr.");return true
    end
    function E.status()
        return {on=S.on,phase=S.phase,detail=S.detail,
            pending=S.pending and S.pending.kind or S.own_pending and S.own_pending.kind,
            order_pending=S.pending and S.pending.kind,
            own_pending=S.own_pending and S.own_pending.kind,
            threat=S.threat,ambiguous=S.ambiguous,team_orders=config.team_orders,
            team_broadcast=config.team_broadcast,retreat=config.retreat,mass=config.mass,
            doctrines=config.doctrines,join_combat=config.join_combat,party_attack=config.party_attack==true,
            doctrine=S.doctrine and doctrine_names[S.doctrine] or nil,
            doctrine_detail=S.doctrine_failed and "Brak potwierdzenia; przełącz Doktryny ponownie."
                or S.doctrine_wait and "Oczekuję na potwierdzenie" or nil}
    end
    local function invalid_room()
        S.received={};S.pending=nil;S.own_pending=nil;S.health={};S.threat=nil
        if active() then phase("SYNCHRONIZACJA","Nowa lokacja: czekam na aktualne dane.") end
    end
    local schedule
    local function evaluate()
        if S.destroyed or not active() then return end
        local reason=integration.check(nil)
        if reason then phase("BLOKADA",reason);return end
        local xp=patrol.status()
        if xp.dry then return end
        local t=now()
        -- Group.State is a *state*, not a guaranteed room-change event.
        -- After moving, an unchanged group may never send another packet.
        -- Require fresh room entities and combat from the new room, but
        -- trust the existing Group.State once M.snapshot has validated it.
        for _,key in ipairs({"entities","combat"}) do
            if not S.received[key] then
                phase("SYNCHRONIZACJA","Brak danych: "..key);return
            end
        end
        -- M.snapshot validates room identity, membership and live relations.
        local s,err=snapshot()
        if not s then phase("BLOKADA GMCP",err);return end
        observe_health(s,t)
        s.risk=evaluate_health(s,t)
        s.maneuver_locked={}
        for id in pairs(s.members) do
            if actor_ready(id)>t then s.maneuver_locked[id]=true end
        end
        -- Routine orders may be preempted by urgent protection. An
        -- outstanding order never occupies the character's own maneuver lane.
        if S.pending and S.threat and S.threat.level=="critical"
            and (S.pending.kind=="support" or S.pending.kind=="team_attack") then
            S.pending=nil
        end
        local function destinations(p)
            if p.kind=="team_cover" then return p.recipients or {} end
            if p.kind=="retreat" then return {p.protected} end
            if p.kind=="cover" or p.kind=="mass" then return {p.actor} end
            return {}
        end
        local function source(p)
            return p.kind=="retreat" and p.actor or p.protected
        end
        local function settle(key)
            local p=S[key]
            if not p then return end
            if M.confirmed(p,s) then
                S.last[p.channel]=p;S[key]=nil
                for _,enemy in ipairs(p.confirmation_targets or p.before_targets or {}) do
                    for _,id in ipairs(destinations(p)) do
                        if s.targets[enemy]==id then
                            S.transfers[enemy]={from=source(p),until_at=t+12}
                        end
                    end
                end
                phase("POTWIERDZONA","Wynik manewru potwierdzony przez dane walki.")
            elseif t-p.sent_at>=3 then
                S[key]=nil
                phase("NIEPOTWIERDZONA","Brak potwierdzenia; zachowuję odstęp przed kolejną próbą.")
            end
        end
        settle("pending");settle("own_pending")
        -- Reserve possible incoming enemies until GMCP confirms the action.
        -- Two actions drawing from the same protected member cannot transfer
        -- more than that member's current attackers; different sources add.
        s.pending_load={}
        for _,key in ipairs({"pending","own_pending"}) do
            local p=S[key]
            if p then
                local from=source(p)
                if from then
                    local n=p.kind=="cover" and 1 or #(p.before_targets or {})
                    n=math.min(n,#(s.attackers[from] or {}))
                    for _,id in ipairs(destinations(p)) do
                        s.pending_load[id]=s.pending_load[id] or {}
                        s.pending_load[id][from]=math.max(s.pending_load[id][from] or 0,n)
                    end
                end
            end
        end
        -- Emergency protection does not wait for initial idle-sync delay.
        -- Normal orders keep the original five-second safety barrier.
        if t<S.barrier and not (S.threat and S.threat.level=="critical") then return end
        local blocked={math.max(S.blocked[1],actor_ready(s.self_id))>t,
            {cover=math.max(S.blocked[2],actor_ready(config.minions[1].id))>t,
             support=S.support[2]>t},
            {cover=math.max(S.blocked[3],actor_ready(config.minions[2].id))>t,
             support=S.support[3]>t},
            {cover=S.blocked[4]>t,support=S.support[4]>t}}
        if S.own_pending then blocked[1]=true end
        if S.pending then
            for ch=2,4 do blocked[ch]=true end
        end
        if S.ambiguous then
            for i,pet in ipairs(config.minions) do
                local confirmed=config.confirmed_minions[i]
                local current=s.minions[pet.id]
                if not confirmed or confirmed.id~=pet.id or not current or current.name~=confirmed.name then blocked[i+1]=true end
            end
        end
        -- During an expedition its existing immediate attack executor reads
        -- the very same global switches. Never issue a parallel focus order.
        local suppress_attack = xp.started or (not S.on and config.party_attack~=true)
            or (not S.on and S.threat and S.threat.level=="critical")
        if xp.defensive_only then
            for ch=2,4 do
                if type(blocked[ch])=="table" then blocked[ch].support=true end
            end
            suppress_attack=true
        end
        local d=M.plan(s,config,S.enabled,blocked,nil,suppress_attack,S.on)
        -- Life-saving formation actions take precedence. Doctrine selection is
        -- independent of formation cooldown and also runs during recovery.
        if not d and (S.pending or S.own_pending) then
            phase("PRÓBA",S.pending and S.own_pending and "Czekam na wynik rozkazu i własnego manewru."
                or S.pending and "Czekam na wynik rozkazu." or "Czekam na wynik własnego manewru.")
            return
        end
        local routine=not d or d.kind=="support" or d.kind=="team_attack"
        if routine and config.join_combat and not xp.started and not xp.defensive_only
            and t>=S.join_until and not (S.threat and S.threat.level=="critical") then
            local target=M.join_target(s,config)
            if target then
                S.join_until=t+5
                S.sending=true
                local ok,err=pcall(ctx.send,ctx,"wesprzyj",true)
                S.sending=false
                phase(ok and "PRÓBA" or "BŁĄD",ok and "Dołączam do walki drużyny." or tostring(err))
                return
            end
        end
        if routine and doctrine_tick(s,t) then return end
        if not d then
            local detail=S.ambiguous and "Niejednoznaczne pachołki: wymagane jawne przypisanie do P1/P2."
                or config.team_orders and s.leader~=s.self_id and "Rozkazy graczom czekają: nie prowadzisz drużyny."
                or "Nie potrzeba zmiany szyku."
            local target=s.targets[s.self_id]
            local missing={}
            if target and s.enemies[target] then
                for id,member in pairs(s.members) do
                    if id~=s.self_id and s.targets[id]~=target then missing[#missing+1]=member.name end
                end
            end
            if #missing>0 then
                table.sort(missing)
                local wait=math.ceil(math.max(0,S.blocked[4]-t,S.support[4]-t))
                local why=config.party_attack==false and "włącz Wspólny cel ataku"
                    or config.party_attack==nil and not config.team_orders and "włącz Rozkazy graczom"
                    or config.party_attack==nil and not config.team_broadcast and "włącz Rozkazy zbiorowe"
                    or s.leader~=s.self_id and "nie prowadzisz drużyny"
                    or wait>0 and ("odnowienie/ręczna blokada: "..wait.." s")
                    or "sprawdź udział jednostek, rezerwę i blokady pachołków"
                detail="Inny cel lub brak ataku: "..table.concat(missing,", ").."; "..why.."."
            end
            if S.threat and S.threat.level~="stable" then
                -- Report the *planner's actual inputs*, not 'ready; no
                -- plan'. The latter checked cooldown/HP but missed stale
                -- tasks, invalid NPC classification and zero incoming
                -- enemies in Combat.State.
                local explanation=M.explain_cover(s,config,S.enabled,blocked,S.threat.id)
                detail=(S.threat.level=="critical" and "ALARM: " or "Uwaga: ")
                    ..S.threat.name.." "..math.floor(S.threat.hp+0.5)
                    .."% HP; brak osłony — "..explanation
            elseif detail=="Nie potrzeba zmiany szyku." then
                detail="Szyk bezpieczny; monitoruje HP."
            end
            phase("AUTO",detail);return
        end
        for _,enemy in ipairs(d.before_targets or {}) do
            local transfer=S.transfers[enemy];local target=d.kind=="retreat" and d.protected or d.actor
            if transfer and transfer.until_at>t and transfer.from==target and not d.emergency then
                phase("STABILIZACJA","Nie odwracam świeżej zmiany szyku.");return
            end
        end
        -- At most one outstanding action per lane; the other lane may act
        -- against the same protected member if the planner's safety gates allow.
        local command=M.command(d,s)
        if not command then phase("BLOKADA","Nie można zbudować poprawnego rozkazu.");return end
        local lane=d.channel==1 and "own_pending" or "pending"
        d.sent_at=t;S[lane]=d
        -- A maneuver locks the *actor* for fifteen seconds, never the
        -- command issuer or the slot used to address that actor.
        if d.kind=="team_cover" then
            for _,id in ipairs(d.recipients or {}) do
                if id~=s.self_id then lock_actor(id,t,15) end
            end
        elseif d.kind=="cover" or d.kind=="mass" or d.kind=="retreat" then
            lock_actor(d.actor,t,15)
        elseif d.kind=="support" then
            S.support[d.channel]=t+1 -- command flood guard, not formation CD
        end
        if d.kind=="retreat" then S.retreat_until=t+15 end
        S.sending=true;local ok,problem=pcall(function() ctx:send(command,true) end);S.sending=false
        if not ok then S[lane]=nil;S.enabled[d.channel]=false;phase("BŁĄD",tostring(problem));return end
        phase("PRÓBA",d.reason)
        -- Re-evaluate the independent lane promptly, without waiting for
        -- confirmation or the regular half-second polling timer.
        local routine_order=d.kind=="support" or d.kind=="team_attack"
        if (not S.pending or not S.own_pending)
            and not (routine_order and S.threat and S.threat.level=="critical") then
            schedule()
        end
    end
    local queued=false
    schedule=function()
        if queued or S.destroyed then return end
        queued=true
        ctx:timer(0.08,function()
            queued=false;if S.destroyed then return end
            local ok,err=pcall(evaluate)
            if not ok then E.stop("Błąd taktyki: "..tostring(err));ctx.log.warn(S.detail) end
        end)
    end
    for _,pair in ipairs({{"entities","chimera.room.entities"},{"group","chimera.group.state"},{"combat","chimera.combat.state"}}) do
        local key,event=pair[1],pair[2]
        ctx:on(event,function()
            S.received[key]=now()
            if key=="entities" or key=="group" then detect(collect_health()) end
            schedule();notify()
        end)
    end
    ctx:on("chimera.char.vitals",function() collect_health();schedule() end)
    ctx:on("chimera.room.changed",invalid_room)
    ctx:on("chimera.step.manual",function() if not S.sending then invalid_room() end end)
    ctx:on("chimera.session.end",function() E.stop("Rozłączono. Taktyka pozostaje wyłączona.") end)
    ctx:on("sysDataSendRequest",function(_,command)
        if S.sending or (patrol.issuing_attack_order and patrol.issuing_attack_order()) then return end
        local text=tostring(command or ""):lower():gsub("^%s+","")
        if text:match("^zabij%s") or text:match("^wesprzyj%s*$") then
            S.join_until=now()+3
        end
        local manual_doctrine=text:match("^doktryna%s+(%a+)%s*$")
        if doctrine_names[manual_doctrine] then
            S.doctrine_wait={kind="set",value=manual_doctrine,at=now()}
            S.doctrine_retry=now()+10;S.doctrine_failed=false
        elseif text:match("^doktryna%s*$") then
            S.doctrine_wait={kind="query",at=now()};S.doctrine_failed=false
        end
        local manual=M.manual(command,snapshot(),config)
        if manual then
            local t=now()
            local focus=manual.kind=="support" or manual.kind=="target"
            if focus then
                -- Attacks/orders have no maneuver cooldown. Only guard
                -- against duplicate commands during the next GMCP frame.
                for ch in pairs(manual.channels) do
                    S.support[ch]=math.max(S.support[ch] or 0,t+1)
                end
            elseif manual.actor then
                lock_actor(manual.actor,t,15)
            elseif manual.group then
                -- A collective cover is performed by the recipients,
                -- never by the character issuing the order.
                local current=snapshot()
                if current then
                    for id in pairs(current.members) do
                        if id~=current.self_id then lock_actor(id,t,15) end
                    end
                end
            else
                -- Unknown target: do not guess; protect both known minions
                -- from conflicting fresh manual commands.
                for i,p in ipairs(config.minions) do
                    if manual.channels[i+1] then lock_actor(p.id,t,15) end
                end
            end
            local pending=S.pending
            if pending then
                local same=(pending.kind=="support" or pending.kind=="team_attack")== focus
                local affected=manual.channels[pending.channel]
                if pending.channel==4 then
                    for i,p in ipairs(config.minions) do
                        for _,id in ipairs(pending.recipients or {}) do
                            if p.id==id and manual.channels[i+1] then affected=true end
                        end
                    end
                end
                if not focus and manual.actor then
                    -- Another actor's manual cover is not a cancellation
                    -- of this actor's outstanding confirmation.
                    affected=pending.actor==manual.actor
                    if pending.kind=="team_cover" then
                        for _,id in ipairs(pending.recipients or {}) do
                            if id==manual.actor then affected=true end
                        end
                    end
                end
                if same and affected then S.pending=nil end
            end
            phase("RĘCZNIE",focus and "Ręczny rozkaz ataku/wsparcia: bez odnowienia szyku."
                or "Ręczny rozkaz osłony: czekam na gotowość wykonawcy.")
        elseif text:match("^zaslon%s") or text:match("^wycofaj%s") or text:match("^przelam%s") then
            -- Manual commands never disable automation. Let the server
            -- readiness message clear the maneuver cooldown early.
            if text:match("^wycofaj%s") then S.retreat_until=math.max(S.retreat_until,now()+15) end
            local current=snapshot()
            if current then lock_actor(current.self_id,now(),15) end
            S.blocked[1]=math.max(S.blocked[1],now()+15)
            S.own_pending=nil
            phase("RĘCZNIE","Ręczny manewr: czekam na odnowienie, automatyka nadal działa.")
        end
    end)
    local function doctrine_confirm(value)
        if not doctrine_names[value] then return end
        S.doctrine=value;S.doctrine_wait=nil;S.doctrine_retry=0;S.doctrine_failed=false;notify();schedule()
    end
    ctx:trigger([[^Kierujesz sie Doktryna (Wojny|Przetrwania|Wiedzy)\..*$]],function()
        doctrine_confirm(tostring(matches and matches[2] or ""):lower())
    end)
    ctx:trigger([[^Przyjmujesz Doktryne (Wojny|Przetrwania|Wiedzy),.*$]],function()
        doctrine_confirm(tostring(matches and matches[2] or ""):lower())
    end)
    if type(ctx.trigger_exact)=="function" then
        ctx:trigger_exact("Ta doktryna jest juz aktywna.",function()
            local wait=S.doctrine_wait
            if wait and wait.kind=="set" and now()-wait.at<=4 then doctrine_confirm(wait.value) end
        end)
        for _,text in ipairs({"Jestes gotowa do zmiany w szyku.","Jestes gotowy do zmiany w szyku.",
            "Jestes gotowa do kolejnej zmiany w szyku.","Jestes gotowy do kolejnej zmiany w szyku."}) do
            ctx:trigger_exact(text,function()
                local current=snapshot()
                if current then
                    unlock_actor(current.self_id)
                    S.own_pending=nil
                end
                S.retreat_until=now()
                S.blocked[1]=now()
                schedule()
            end)
        end
        ctx:trigger_exact("Musisz chwile odpoczac po ostatniej zmianie w szyku.",function()
            local current=snapshot()
            if current then lock_actor(current.self_id,now(),15) end
            S.blocked[1]=math.max(S.blocked[1],now()+15)
            S.own_pending=nil
            phase("ODNOWIENIE","MUD odmówił manewru; czekam na gotowość.")
        end)
        ctx:trigger_exact("Komu i jaki rozkaz chcesz wydac?",function()
            if S.pending and S.pending.channel==4 and now()-S.pending.sent_at<=3 then
                S.blocked[4]=math.max(S.blocked[4],now()+30);S.pending=nil
                phase("ODRZUCONY ROZKAZ","Rozkaz odrzucony przez MUD; kanał drużyny wstrzymany na 30 s.")
            end
        end)
    end
    -- A minion who regained formation readiness can maneuver immediately.
    -- Do not clear the wrong minion if names are ambiguous.
    ctx:trigger([[^(.+) jest gotow[ay] do kolejnej zmiany w szyku\.$]],function()
        local name=tostring(matches and matches[2] or ""):lower():gsub("^%s+",""):gsub("%s+$","")
        local matches_by_name={}
        for _,row in ipairs(E.rows()) do
            if not row.self and row.name:lower()==name then
                matches_by_name[#matches_by_name+1]=row
            end
        end
        if #matches_by_name==1 then
            local row=matches_by_name[1]
            unlock_actor(row.id)
            if row.channel<4 then S.blocked[row.channel]=now() end
            if S.pending and S.pending.actor==row.id then S.pending=nil end
            phase("GOTOWA","Pachołek gotowy do kolejnego manewru.")
            schedule()
        elseif #matches_by_name>1 then
            phase("BLOKADA","Niejednoznaczna nazwa postaci; nie kasuję blokad.")
        end
    end)
    ctx:trigger([[^(.+) wciaz lapie rownowage po ostatniej zmianie w szyku\.$]],function()
        local name=tostring(matches and matches[2] or ""):lower():gsub("^%s+",""):gsub("%s+$","")
        local matches_by_name={}
        for _,row in ipairs(E.rows()) do
            if not row.self and row.name:lower()==name then
                matches_by_name[#matches_by_name+1]=row
            end
        end
        if #matches_by_name==1 then
            local row=matches_by_name[1]
            lock_actor(row.id,now(),15)
            if S.pending and S.pending.actor==row.id then S.pending=nil end
            phase("ODNOWIENIE","Jednostka nadal łapie równowagę; lokalny odstęp przedłużony.")
        else phase("BLOKADA","Nie rozpoznano jednoznacznie jednostki z komunikatu równowagi.") end
    end)
    if legacy_focus~=nil then save() end
    if active() then activate() end
    ctx:timer(0.5,schedule,true)
    ctx:cleanup(function() S.destroyed=true;S.on=false;S.pending=nil;S.own_pending=nil end)
    detect()
    -- Persist migrations even when the party is not yet available.
    if type(persisted)=="table" and (persisted.schema~=3
        or type(persisted.named_profiles)~="table") then save() end
    return E
end
return T
