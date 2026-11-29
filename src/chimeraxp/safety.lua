-- Session-local evidence for navigating without a current exit list.
-- A directed edge is confirmed only after observing both ends of a move.
local S = {}
-- Generic assist is deliberately independent of the preferred attack target.
-- Only a real, local party PvE fight qualifies; every possible opponent must
-- be permitted by the current patrol. Incoming attacks count too.
function S.assist_target(api,allowed)
    local room,group,packet,combat=api.room(),api.group(),api.entities(),api.combat()
    if not room or not group or not packet or not combat
        or packet.room~=room.id or combat.room~=room.id
        or type(combat.relations)~="table" then return nil end
    local function yes(v) return v==true or v==1 or v=="1" end
    local own,here,entities,me={},{},{},nil
    for _,e in ipairs(packet.entities or {}) do
        if e.id then entities[tostring(e.id)]=e end
    end
    for _,m in ipairs(group.members or {}) do
        if m.id then
            local id=tostring(m.id)
            own[id]=true
            if yes(m.here) and entities[id] then here[id]=true end
            if yes(m.self) then me=id end
        end
    end
    local self=me and entities[me]
    if not self or yes(self.dead) then return nil end
    here[me]=true
    for _,state in ipairs(self.states or {}) do
        if state=="stunned" or state=="casting" then return nil end
    end
    local outgoing,incoming
    for _,rel in ipairs(combat.relations) do
        local a,b=tostring(rel.attacker),tostring(rel.defender)
        if a==me then return nil end
        if here[a] or here[b] then
            if own[a] and own[b] then return nil end
            local ally,enemy=here[a] and a or b,here[a] and b or a
            local e=entities[enemy]
            if not e or own[enemy] or e.kind~="npc" or yes(e.dead)
                or (tonumber(e.hp) and tonumber(e.hp)<=0)
                or (e.relation~="hostile" and e.relation~="neutral")
                or e.group_role=="leader" or e.group_role=="member"
                or (allowed and not allowed(e)) then return nil end
            if ally~=me then
                if here[a] then outgoing=outgoing or enemy
                else incoming=incoming or enemy end
            end
        end
    end
    return outgoing or incoming
end
function S.new()
    local s = {edges={}, visited={}, skipped={}, assist_target=S.assist_target}
    function s.observe(r)
        if not r or not r.id then return end
        local key = r.key or r.id
        local previous = s.last
        if previous and previous.key ~= key then
            local direction
            for cmd, target in pairs(previous.exits) do
                if target == r.id and s.outgoing and (cmd==s.outgoing or s.normalize(cmd)==s.outgoing) then
                    if direction then direction=nil; break end
                    direction=cmd
                end
            end
            if direction and previous.id ~= r.id then
                local edges=s.edges[previous.key] or {}
                edges[key]={command=direction, id=r.id, key=key}
                s.edges[previous.key]=edges
            end
            s.outgoing=nil
        end
        s.last={id=r.id,key=key,exits=r.exits or {}}
    end
    function s.return_step(r, target)
        local key=r.key or r.id
        local queue,first,seen={key},{},{[key]=true}
        local i=1
        while i<=#queue do
            local from=queue[i]
            for dest,edge in pairs(s.edges[from] or {}) do
                if not seen[dest] then
                    local step=first[from] or edge
                    -- Current positive evidence overrides historical evidence.
                    local live=(r.exits or {})[step.command]
                    if not next(r.exits or {}) or live==step.id then
                        if dest==target then return step.command,step.id,step.key end
                        first[dest],seen[dest]=step,true
                        queue[#queue+1]=dest
                    end
                end
            end
            i=i+1
        end
    end
    return s
end
return S
