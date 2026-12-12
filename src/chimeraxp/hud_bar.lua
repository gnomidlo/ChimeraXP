-- The bar only sees scalar patrol data and the current tactical report.
-- Leave Geyser, menu ownership and all game commands to hud.lua.
return function(P,esc,short,clock)
    local mint,amber,rose,blue="#83DBB6","#E7BC78","#ED8998","#8EBDF5"
    local muted="#96A4BA"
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
        if st.phase=="COMBAT" or st.phase=="ENGAGING" then return "WALKA",blue end
        if st.tower and not phases[st.phase] then return "WIEŻA",P.lavender end
        return phases[st.phase] or "PATROL",mint
    end
    local function warning(st,ts)
        if st.phase=="DARK_STOP" or st.phase=="DARK_RETREAT" then
            if st.phase=="DARK_STOP" then return "Ciemność · wyprawa zatrzymana",rose,"session" end
            return "Ciemność · powrót do schronienia",amber,"session"
        end
        if st.phase=="INTERVENTION" then
            return (st.reason or "Przejmij sterowanie"):gsub("^ALARM: *",""),rose,"session"
        end
        local t=ts.on and ts.threat
        if not t or (t.level~="critical" and t.level~="warning") then return end
        local hp=math.floor(t.hp+0.5).."%"
        local label=t.name.." "..hp.." HP"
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
        safe="M12 2L21 4V11Q21 17 12 22Q3 17 3 11V4ZM8 12L11 15L16 9",
        party="M2 20V18C2 11 15 11 15 18V20M8.5 4A3.5 3.5 0 1 1 8.5 11A3.5 3.5 0 1 1 8.5 4M16 5Q22 8 16 11M17 14Q22 15 22 20",
        back="M4 12H20M10 6L4 12L10 18",
        target="M12 4A8 8 0 1 1 12 20A8 8 0 1 1 12 4M12 1V7M12 17V23M1 12H7M17 12H23M12 12h.1",
        mass="M12 5L6 8V13Q6 17 12 20Q18 17 18 13V8ZM4 6L2 7V12Q2 16 5 18M20 6L22 7V12Q22 16 19 18",
        join="M3 5H7C12 5 11 19 17 19H21M3 19H7C12 19 11 5 17 5H21M17 1L21 5L17 9M17 15L21 19L17 23",
        star="M12 3L15 9L21 10L16 14L18 21L12 18L6 21L8 14L3 10L9 9Z",
        ring="M12 2A10 10 0 1 1 12 22A10 10 0 1 1 12 2Z",
        check="M12 2A10 10 0 1 1 12 22A10 10 0 1 1 12 2ZM7 12L11 16L17 8",
        more="M4 12h.1M12 12h.1M20 12h.1",
        alert="M10.6 3.2Q12 1 13.4 3.2L22 19Q23 21 21 21H3Q1 21 2 19ZM12 9V14M12 17v.1"
    }
    local strokes={more=4.8,arrow=3.3,pause=3.1,alert=1.9}
    local icons={}
    local function icon(name,color,size)
        local key=name..color..size
        if not icons[key] then
            local fill=name=="play" or name=="stop"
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
    -- One geometry for every phase. Only a narrow viewport moves the controls
    -- to a separate row. Preserve space for the menu on very short windows.
    local function measure(w,h,compact)
        local stacked=w<540
        local rows=(compact or h<300) and 44 or 64
        return rows+(stacked and 36 or 0),rows,stacked
    end

    local function report(st,ts,name,tint)
        local alert,color,target,hp,member=warning(st,ts)
        if alert then return alert,color,target,"alert",hp,member end
        if name=="ODWRÓT" then
            local reason=st.phase=="AVOID_ESCAPE" and "Opuszczam niebezpieczną lokację"
                or st.tower and "Powrót do bezpiecznej komnaty"
                or "Powrót do schronienia"
            if st.fallback and st.fallback~="" then reason=reason.." · "..st.fallback end
            return reason,tint,"session","back"
        end
        if st.paused then
            local reason=st.reason and st.reason~="" and st.reason~="Pauza uzytkownika" and st.reason
            return reason or "Wyprawa wstrzymana",amber,"session","pause"
        end
        if not st.started and not ts.pending then
            return ts.on and "Ochrona drużyny aktywna" or "Ochrona drużyny wyłączona",muted,"tactics","shield"
        end
        if st.tower and st.searching and not ts.pending then
            return "Szukam mozaiki przejścia",P.lavender,"session","target"
        end
        return thought(ts),muted,"tactics",name=="WALKA" and "target" or "shield"
    end

    local function render(w,rows,stacked,st,ts,put)
        local narrow=w<720 and not stacked
        local gap=w<720 and 3 or 5
        local right=w-gap*2
        local cy=stacked and rows+2 or (rows-32)/2
        local function button(key,width,html,menu,hint,style)
            right=right-width
            put(key,right,cy,width,32,html,menu,hint,style)
            right=right-gap
        end
        local small=narrow or w<380
        local active=st.started or st.paused or st.phase~="OFF"
        local stopcolor=active and "#F5A1AE" or muted
        local stoptext=icon("stop",stopcolor,12)
        if not small then stoptext=stoptext.."&nbsp; "..span("Stop",stopcolor,13) end
        button("more",32,icon("more",P.muted,20),"more","Więcej opcji")
        button("stop",small and 32 or 68,stoptext,nil,"Zatrzymaj wyprawę",active and "halt" or "idle")
        local play=not st.started or st.paused
        button("pause",32,play and icon("play",mint,18) or icon("pause",P.text,17),nil,
            not st.started and "Rozpocznij" or st.paused and "Wznów" or "Pauza")
        put("separator",right-5,cy+5,1,22,"",nil,nil,"divider",P.line)
        right=right-10
        local arrow=w>=720 and "&nbsp;"..icon("arrow",muted,12) or ""
        local protection=ts.on and "Ochrona wł." or "Ochrona wył."
        local shield=icon(ts.on and "safe" or "shield",ts.on and mint or muted,16)
        button("tactics",w>=720 and 111 or 86,shield.."&nbsp; "..span("Taktyka",P.text,13,nil,true)..arrow,
            "tactics","Taktyka · "..protection)
        local party=icon("party",P.muted,16)
        local party_label=w>=620 or (stacked and w>=320)
        if party_label then party=party.."&nbsp; "..span("Drużyna",P.text,13,nil,true)..arrow end
        button("party",party_label and (w>=720 and 111 or 90) or 32,party,"party","Drużyna i role")

        local name,ink=stage(st)
        local x=w<720 and 11 or 16
        local split=w<720 and 91 or 106
        local start=split+x
        local width=(stacked and w-gap or right)-start-gap
        local line=rows==64 and 24 or 22
        local top=(rows-line*2)/2
        local sub=top+line
        put("accent",0,top+2,3,line*2-4,"",nil,nil,"divider",ink)
        put("split",split,top+2,1,line*2-4,"",nil,nil,"divider",P.line)
        put("stage",x,top,split-x-2,line,span(name,ink,#name>10 and 10 or 12),"session",name.." · Sesja","left")
        if st.tower or st.started then
            local value=st.tower and "Piętro "..tostring(st.floor or "?") or clock(st.elapsed)
            put("badge",x,sub,split-x-2,line,span(value,muted,13,"Consolas",true),"session","Sesja wyprawy","left")
        end

        local area=st.tower and "Wieża · Kręgi Shoona" or st.area_name or "Expowiska"
        local px=rows==44 and 13 or 14
        local text,size=fit(area,width-24,px)
        put("areas",start,top,math.min(width,size+24),line,span(text,P.text,px).."&nbsp;"..icon("arrow",muted,12),
            "areas",area.." · "..(st.tower and "Wieża" or "Expowiska"),"left")

        local full,tint,target,symbol,hp,member=report(st,ts,name,ink)
        local room=width-24
        local message=fit(full,room,12)
        if message~=full then
            if hp then
                -- Retain the percentage even if only a few letters of the name fit.
                local suffix=full:find("brak osłony",1,true) and " · bez osłony" or ""
                local brief=member.." "..hp..suffix
                if fit(brief,room,12)==brief then message=brief
                else
                    local left=room-#hp*8-6
                    message=left>=24 and fit(member,left,12).." "..hp or hp
                end
            elseif st.phase=="DARK_RETREAT" then
                message=fit("Ciemność → schronienie",room,12)
            elseif st.phase=="DARK_STOP" then
                message=fit("Ciemność · stop",room,12)
            end
        end
        local color=symbol=="shield" and ts.on and mint or symbol=="target" and blue or tint
        local html=icon(symbol,color,14).."&nbsp; "..span(message,tint,12,nil,true)
        put(symbol=="alert" and "alert" or "defense_thought",start,sub,width,line,html,target,full,"left")
    end
    return render,measure,icon
end
