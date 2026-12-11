-- The bar only sees scalar patrol data and the current tactical report.
-- Leave Geyser, menu ownership and all game commands to hud.lua.
return function(P,esc,short,clock)
    local mint,amber,rose="#9EF5B8","#FFDC82","#FF918F"
    local phases={
        DARK_STOP="STOP", DARK_RETREAT="ODWRÓT", INTERVENTION="ALARM",
        REST_FATIGUE="SIŁY", RECOVERY="REGENERACJA", WAIT_VISIBILITY="WIDOCZNOŚĆ",
        WAIT_ENTITIES="DANE", MANUAL_MOVE="RĘCZNIE", COOLDOWN="OCZEKIWANIE",
        COMBAT="WALKA", ENGAGING="WALKA", LOOTING="ŁUPY", VERIFY_ENTRY="WEJŚCIE",
        COMPLETE="KONIEC", ASCENDING="AWANS", WAIT_COMBAT="DANE", WAIT_HP="DANE"
    }
    local function stage(st)
        if st.phase=="DARK_STOP" or st.phase=="INTERVENTION" then return phases[st.phase],rose end
        if st.phase=="DARK_RETREAT" then return "ODWRÓT",amber end
        if st.emergency or st.phase=="EMERGENCY_RETREAT" or st.phase=="AVOID_ESCAPE" then return "ODWRÓT",rose end
        if st.phase=="RETREAT" then return "ODWRÓT",amber end
        if st.phase=="MANUAL_MOVE" then return "RĘCZNIE",amber end
        if st.paused then return "PAUZA",amber end
        if not st.started then return phases[st.phase] or "POSTÓJ",P.muted end
        if st.economy then return "HANDEL",mint end
        return phases[st.phase] or "PATROL",mint
    end
    local function warning(st,ts)
        if st.phase=="DARK_STOP" or st.phase=="DARK_RETREAT" then
            return "Ciemność",st.phase=="DARK_STOP" and rose or amber,"session"
        end
        if st.phase=="INTERVENTION" then
            return (st.reason or "Przejmij sterowanie"):gsub("^ALARM: *",""),rose,"session"
        end
        local t=ts.on and ts.threat
        if not t or (t.level~="critical" and t.level~="warning") then return end
        local hp=math.floor(t.hp+0.5).."%"
        local label=t.name.." "..hp
        -- Low HP alone doesn't tell us whether someone is already covering.
        if not ts.pending and (ts.detail or ""):find("HP; brak osłony",1,true) then
            label=label.." · brak osłony"
        end
        return label,t.level=="critical" and rose or amber,"tactics",hp,t.name
    end
    local function thought(ts)
        local detail=ts.detail or ts.phase
        if ts.order_pending and ts.own_pending then detail="Czekam na wynik rozkazu i manewru"
        elseif ts.pending then detail=ts.order_pending and "Czekam na wynik rozkazu" or "Czekam na wynik manewru"
        elseif not ts.on then detail=ts.party_attack and "Wspólny cel wł." or "Wspólny cel wył."
        elseif ts.phase=="WYŁĄCZONA" then detail="Oczekiwanie na dane"
        elseif ts.phase=="ODNOWIENIE" then detail="Odnowienie"
        elseif detail=="Szyk bezpieczny; monitoruje HP." then detail="Szyk bezpieczny" end
        if ts.doctrines then detail=detail.." · "..(ts.doctrine_detail or ts.doctrine or "Doktryny") end
        return detail
    end
    -- Geyser wraps its message in a point-sized div. Specify the actual
    -- logical pixel size inside it so that it matches our fixed bar height.
    local function span(s,color,px,font,regular)
        return "<span style='font-family:"..(font or "Segoe UI")..";font-size:"..px.."px;color:"..
            color..";white-space:nowrap;'>"..(regular and esc(s) or "<b>"..esc(s).."</b>").."</span>"
    end
    -- Qt renders the small inline SVGs from the plugin itself. This keeps
    -- sizes stable across fonts without downloading or installing assets.
    local paths={
        shield="M12 2L21 4V11Q21 17 12 22Q3 17 3 11V4Z",
        arrow="M4 8L12 16L20 8",pause="M7.5 4V20M16.5 4V20",
        play="M5 3L21 12L5 21Z",stop="M3 3H21V21H3Z",
        dot="M12 2A10 10 0 1 1 12 22A10 10 0 1 1 12 2Z",
        more="M4 12h.1M12 12h.1M20 12h.1",
        alert="M10.6 3.2Q12 1 13.4 3.2L22 19Q23 21 21 21H3Q1 21 2 19ZM12 9V14M12 17v.1",
        gear="M10 2H14L15 4.5L17 5.3L19.6 4.5L22 8L20 10.1V13.9L22 16L19.6 19.5L17 18.7L15 19.5L14 22H10L9 19.5L7 18.7L4.4 19.5L2 16L4 13.9V10.1L2 8L4.4 4.5L7 5.3L9 4.5ZM16 12A4 4 0 1 1 8 12A4 4 0 1 1 16 12Z"
    }
    local strokes={more=4.8,arrow=3.3,pause=3.1,gear=2,alert=1.9}
    local icons={}
    local function icon(name,color,size)
        local key=name..color..size
        if not icons[key] then
            local fill=name=="play" or name=="dot" or name=="stop"
            local stroke=strokes[name] or 2.2
            local svg='<svg xmlns="http://www.w3.org/2000/svg" width="'..size..'" height="'..size..
                '" viewBox="0 0 24 24"><path stroke="'..color..'" stroke-width="'..stroke..
                '" fill="'..(fill and color or "none")..'" stroke-linecap="round" stroke-linejoin="round" d="'..paths[name]..'"/></svg>'
            local data=svg:gsub("[^%w%-%.]",function(c) return string.format("%%%02X",c:byte()) end)
            icons[key]="<img style='vertical-align:middle;' src='data:image/svg+xml,"..data.."'>"
        end
        return icons[key]
    end
    -- Limit variable-length text by glyphs, never by UTF-8 bytes.
    local function fit(text,width,px)
        local est,count=0,0
        for c in text:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
            local em=c:find("[ilI%. ,j:']") and .32 or c:find("[WMmw]") and .95
                or c:find("[A-Z]") and .75 or .61
            est=est+px*em
            if est>width then return short(text,math.max(1,count-1)),width end
            count=count+1
        end
        return text,math.ceil(est)
    end
    return function(w,tactical,st,ts,put)
        local narrow,tiny=w<760,w<480
        local wide=w>=960 or (narrow and w>=640)
        local px=tiny and 13 or (wide and 18 or 15)
        local gap=wide and 6 or 4
        local x,right=gap,w-gap
        local y,h=tactical and 1 or 5,tactical and 31 or 34
        local cy=tactical and 15 or 5
        local arrow="&nbsp;"..icon("arrow",P.text,px-1)
        local function from_right(key,width,html,menu,hint,style)
            right=right-width
            local control=key=="pause" or key=="stop" or key=="settings" or key=="more"
            put(key,right,control and cy or y,width,control and 34 or h,html,menu,hint,style)
            right=right-gap
        end
        -- Allocate controls first. Neither changing an area nor raising an
        -- alarm may displace Pause or Stop, even when the clock is hidden.
        if not narrow then
            from_right("settings",38,icon("gear",P.text,25),"settings","Ustawienia")
        elseif wide then
            right=w-14
        end
        local active=st.started or st.paused or st.phase~="OFF"
        local stopcolor=active and "#111721" or "#9299A4"
        local stoptext=icon("stop",stopcolor,px-2)
        if w>=300 then stoptext=stoptext.."&nbsp; "..span("Stop",stopcolor,px) end
        from_right("stop",w<300 and 34 or tiny and 65 or wide and 84 or 76,
            stoptext,nil,"Zatrzymaj wyprawę",active and "halt" or "idle")
        local play=not st.started or st.paused
        from_right("pause",tiny and 32 or 38,play and icon("play",mint,px+3)
            or icon("pause",P.text,px+4),nil,
            not st.started and "Rozpocznij" or st.paused and "Wznów" or "Pauza")
        if narrow then from_right("more",tiny and 32 or 42,icon("more",P.text,px+4),"more","Więcej") end
        local second_end=right
        local protection=ts.on and "Ochrona wł." or "Ochrona wył."
        local color=ts.on and mint or P.muted
        local shield=icon("shield",
            ts.on and st.started and not tactical and P.text or color,px+5).."&nbsp; "
        if tactical and not narrow then
            from_right("tactics",px*6+6,span("Taktyka",P.text,px)..arrow,"tactics","Taktyka")
        elseif not tactical and w>=540 then
            from_right("tactics",px*10,shield..span(protection,P.text,px)..arrow,"tactics",protection.." · Taktyka")
        end
        if not narrow then
            from_right("party",px*6+6,span("Drużyna",P.text,px)..arrow,"party","Drużyna")
        end

        local name,ink=stage(st)
        local alert,tint,target,hp,member=warning(st,ts)
        local dot=not tactical and not narrow
        local stagew=math.min(right-x,px*6+(dot and 9 or 0))
        local size=#name>10 and px-2 or tiny and px or px+2
        if #name>10 and stagew<125 then name=short(name,8) end
        put("stage",x,y,stagew,h,(dot and icon("dot",ink,px-5).."&nbsp; " or "")..
            span(name,ink,size),"session",name.." · Sesja wyprawy")
        x=x+stagew+gap
        local timer=st.started and not st.tower and not alert
        local reserve=alert and (narrow and right-x or math.min(px*14,math.max(0,right-x-82)))
            or timer and (px*6+gap) or 0
        local space=right-x-reserve
        if not narrow or space>=100 then
            local area=st.tower and "Wieża" or st.area_name or "Expowiska"
            local text,tw=fit(area,math.min(px*17,space-px-18),px)
            local aw=math.min(space,tw+px+10)
            put("areas",x,y,aw,h,span(text,P.text,px)..arrow,"areas",area.." · Expowiska")
            x=x+aw+gap
        end
        local remaining=right-x
        if alert and remaining>=24 then
            local aw=math.min(remaining,px*(alert=="Ciemność" and 8 or 15))
            local text=fit(alert,aw-px-14,px)
            if hp and text~=alert then
                local room=aw-px-12-(#hp+.5)*px*.62
                text=room>=px*2 and fit(member,room,px).." "..hp or hp
            end
            if alert=="Ciemność" and remaining<96 then text="Ciemno" end
            local mark=icon("alert",tint,px+7)
            put("alert",x,y,aw,h,mark..
                (remaining>=60 and "&nbsp; "..span(text,tint,px) or ""),target,alert)
        elseif timer and remaining>=px*5+4 then
            put("badge",x,y,math.min(remaining,px*6),h,
                span(clock(st.elapsed),P.muted,px+1,"Consolas",true),"session","Sesja wyprawy")
        end
        if tactical then
            local sw=math.min(px*9,second_end-gap)
            put("shield",gap,32,sw,30,shield..span(protection,color,px),"tactics",protection.." · Taktyka")
            local dx=sw+gap*2
            local width=second_end-dx
            if width>=80 then
                local full=thought(ts)
                local text,tw=fit(full,width-28,px)
                put("defense_thought",dx,32,math.min(width,tw+28),30,
                    span("│  "..text,P.muted,px,nil,true),"tactics",ts.detail or full)
            end
        end
    end
end
