local new=dofile("tests/support_harness.lua")
local P=dofile("plugins/chimera_autoexp/init.lua")
local function fixture(initial_border,configure)
    local h=new();h.width=1000;h.height=700;h.border=initial_border or 12;h.labels={};h.roots={};h.created=0
    h.saved.profiles={
        alpha={name="Jaskinie grimloków",route={"rooma","safe"},targets={"Goblin"},avoid={},loot={},safeRoom="safe",rules={maxEnemies=5},economy={enabled=false}},
        beta={name="Las",route={"rooma","safe"},targets={"Goblin"},avoid={},loot={},safeRoom="safe",rules={maxEnemies=5},economy={enabled=true}},
    };h.saved.selected="alpha"
    getRoomIDbyHash=function(id) return id=="rooma" and 1 or 2 end
    getMainWindowSize=function() return h.width,h.height end
    getBorderTop=function() return h.border end
    setBorderTop=function(value)
        h.border=value;h.border_writes=(h.border_writes or 0)+1
        h.emit("sysWindowResizeEvent")
    end
    setCmdLine=function(value) h.input=value end
    -- Simulate native label stacking: creation and raiseAll preserve the
    -- container's original order, while raiseWindow moves a label to front.
    h.z=0
    raiseWindow=function(name)
        local label=assert(h.labels[name],name)
        h.z=h.z+1;label.z=h.z
    end
    Geyser={
        Container={new=function(_,o)
            local w={name=o.name,x=o.x,y=o.y,w=o.width,h=o.height}
            function w:move(x,y) self.x,self.y=x,y end
            function w:resize(x,y) self.w,self.h=x,y end
            function w:show() self.hidden=false end
            function w:hide() self.hidden=true end
            function w:delete() self.deleted=true end
            function w:raiseAll()
                local ordered={}
                for _,label in pairs(h.labels) do
                    if label.parent==self then ordered[#ordered+1]=label end
                end
                table.sort(ordered,function(a,b)return a.created<b.created end)
                for _,label in ipairs(ordered) do raiseWindow(label.name) end
            end
            h.roots[#h.roots+1]=w;return w
        end},
        Label={new=function(_,o,parent)
            local w={name=o.name,x=o.x,y=o.y,w=o.width,h=o.height,parent=parent};h.created=h.created+1
            w.created=h.created;h.z=h.z+1;w.z=h.z
            function w:move(x,y) self.x,self.y=x,y end
            function w:resize(x,y) self.w,self.h=x,y end
            function w:show() self.hidden=false end
            function w:hide() self.hidden=true end
            function w:delete() self.deleted=true end
            function w:setStyleSheet(css) self.css=css end
            function w:setToolTip(text) self.tooltip=text end
            function w:setAccessibleName(text) self.accessible=text end
            function w:echo(text) self.text=text;self.echoes=(self.echoes or 0)+1 end
            function w:rawEcho(text) self.raw=text;self:echo(text) end
            function w:setClickCallback(fn) self.click=fn;h.bindings=(h.bindings or 0)+1 end
            h.labels[w.name]=w;return w
        end},
    }
    if configure then configure(h) end
    h.api=P.setup(h.ctx)
    return h
end
local function visible_item(h,text)
    for _,item in pairs(h.api.hud.labels) do
        if item.widget.parent~=h.api.hud.root and not item.widget.hidden
            and item.html:find(text,1,true) then return item end
    end
end
local function shown(h,key,text)
    local w=h.api.hud.labels[key]
    return w and not w.widget.hidden and (not text or w.html:find(text,1,true))
end
local function check_bar(h)
    local hud=h.api.hud
    local controls={}
    for key,item in pairs(hud.labels) do
        local w=item.widget
        if w.parent==hud.root and not w.hidden and key~="background" then
            assert(w.w>0 and w.h>0 and w.x>=0 and w.y>=0 and w.x+w.w<=h.width
                and w.y+w.h<=hud.root.h,"bar clipping "..key.." at "..h.width)
            for other,v in pairs(controls) do
                assert(w.x+w.w<=v.x or v.x+v.w<=w.x or w.y+w.h<=v.y or v.y+v.h<=w.y,
                    "overlap "..key.." / "..other.." at "..h.width)
            end
            controls[key]=w
        end
    end
    assert(controls.stage and controls.pause and controls.stop,"state, pause and stop must stay visible")
    assert(controls.areas and controls.party and controls.tactics and controls.more and not controls.settings,
        "navigation must stay accessible at "..h.width)
    assert(controls.stage.y==controls.areas.y)
    local detail=controls.alert or controls.defense_thought
    assert(detail and detail.x==controls.areas.x and detail.y>=controls.areas.y+controls.areas.h,
        "always reserve a separate row below the area")
    if controls.badge then
        assert(controls.badge.x==controls.stage.x and controls.badge.y==detail.y,"clock under stage")
    end
    return controls
end
local function settings(h)
    h.api.hud.labels.more.widget.click()
    assert(visible_item(h,"Ustawienia")).widget.click()
    assert(h.api.hud.menu=="settings")
end
local function protection(h,on)
    local item=h.api.hud.labels.tactics
    return shown(h,"tactics","Taktyka") and item.hint:find(on and "Ochrona wł." or "Ochrona wył.",1,true)
end
do
    local h=fixture();local api=h.api
    for _,name in ipairs({"party","tactics","areas","more"}) do
        api.hud.labels[name].widget.click();assert(api.hud.menu==name)
        api.hud.labels[name].widget.click();assert(api.hud.menu==nil and api.hud.overlay.hidden,"second tab click closes its dropdown")
    end
    settings(h);visible_item(h,"Walka i cele").widget.click()
    api.hud.labels.more.widget.click();assert(api.hud.menu=="more")
    api.hud.labels.more.widget.click();assert(not api.hud.menu,"close overflow menu")
    assert(shown(h,"stage","POSTÓJ") and shown(h,"areas","Jaskinie grimloków") and not shown(h,"badge"),
        "idle state keeps the selected terrain and hides the clock")
    assert(protection(h,false) and shown(h,"stop","Stop"))
    local idle_stop=api.hud.labels.stop.css
    local control=api.hud.labels.pause.widget
    assert(control.accessible=="Rozpocznij" and api.hud.labels.more.widget.tooltip=="Więcej opcji")
    api.tactics.toggle(true)
    assert(protection(h,true),"protection is independent of the current patrol")
    api.hud.labels.pause.widget.click();assert(api.status().started,"play starts the selected terrain")
    assert(shown(h,"stage","PATROL") and api.hud.labels.stop.css~=idle_stop and control.accessible=="Pauza")
    api.hud.labels.pause.widget.click();assert(api.status().paused)
    assert(shown(h,"stage","PAUZA") and protection(h,true),"patrol pause leaves protection enabled")
    assert(control.accessible=="Wznów" and control.tooltip=="Wznów","icon hints follow the current action")
    assert(h.border==64 and #h.roots==2,"pause never adds a separate status strip")
    api.hud.labels.pause.widget.click();assert(not api.status().paused)
    api.hud:open("party")
    assert(not visible_item(h,"Kogo chronić"))
    local pet
    for _,item in pairs(api.hud.labels) do
        if not item.widget.hidden and item.html:find("petone",1,true)
            and item.html:find("Zrównoważony",1,true) then pet=item;break end
    end
    assert(pet and pet.widget.click,"party shows canonical role for recognized retainer")
    pet.widget.click()
    assert(api.hud.menu=="member")
    assert(visible_item(h,"Obrońca") and visible_item(h,"Asekurant")
        and visible_item(h,"Chroniony"),"four roles are inline, not in a nested chooser")
    assert(not visible_item(h,"Zadanie pachołka") and not visible_item(h,"Kogo chronić"),
        "legacy task and targeted protection are absent from the compact member menu")
    local pick=visible_item(h,"Chroniony")
    assert(pick and pick.widget.click)
    pick.widget.click()
    for _,row in ipairs(api.tactics.rows()) do
        if row.id=="petone" then assert(row.role=="chroniony") end
    end
    api.hud.menu=nil;api.hud:render()
    api.stop_all();h.dispose()
end
do
    local h=fixture(nil,function(h)
        h.saved.profiles={};h.maproom=1;h.costcalls=0
        for i=1,6 do h.saved.profiles["p"..i]={name="Teren "..i,route={"p"..i.."0"},targets={},avoid={},loot={},rules={},economy={enabled=false}} end
        h.saved.profiles.p1.route={"p10","p11"};h.saved.selected="p1"
        getRoomIDbyHash=function(hash) return tonumber(hash:match("^p(%d+)$")) or -1 end
        local use=h.ctx.use
        h.ctx.use=function(ctx,name)
            if name=="mapper" then return {current_room=function() return h.maproom end} end
            if name=="walker" then return {cost=function(from,to)
                h.costcalls=h.costcalls+1
                return ({[10]=20,[11]=2,[20]=1,[30]=5,[40]=4})[to]
            end} end
            return use(ctx,name)
        end
    end)
    local api=h.api
    api.hud:open("areas")
    assert(visible_item(h,"Teren 2").y<visible_item(h,"Teren 1").y and visible_item(h,"Teren 1").y<visible_item(h,"Teren 4").y,"three nearest are sorted by the cheapest reachable route point")
    assert(not visible_item(h,"Teren 3") and not visible_item(h,"Teren 5"),"dropdown excludes farther and unreachable areas")
    local row=visible_item(h,"Teren 2");local economy=api.hud.labels.item1_economy
    assert(economy.y>=row.y and economy.y+economy.h<=row.y+row.h and economy.x>=row.x+row.w,
        "economy status chip is vertically centered beside the terrain card")
    economy.widget.click();assert(api.snapshot().profiles.p2.economy.enabled and not api.snapshot().profiles.p1.economy.enabled)
    local calls=h.costcalls;api.hud:render();assert(h.costcalls==calls,"clock updates do not recompute all paths")
    visible_item(h,"Wszystkie expowiska").widget.click()
    assert(api.hud.catalog and not api.hud.catalog.hidden and api.hud.overlay.hidden,"full list opens a separate floating window")
    assert(visible_item(h,"Teren 6"),"full list includes areas with unknown paths")
    visible_item(h,"Teren 3").widget.click();assert(api.status().selected=="p3","full-list rows can select terrain")
    api.hud.labels.catalog_menu_close.widget.click();assert(api.hud.catalog.hidden)
    api.hud:open("areas");h.maproom=30;h.emit("chimera.room.changed")
    assert(visible_item(h,"Teren 3").y<visible_item(h,"Teren 2").y,"nearest list updates after moving")
    h.maproom=nil;h.emit("chimera.room.changed")
    assert(visible_item(h,"Brak osiągalnych") and visible_item(h,"Wszystkie expowiska"),"unknown position keeps the full catalog accessible")
    h.dispose();assert(api.hud.catalog.deleted,"floating catalog is cleaned up")
end
do
    local h=fixture(nil,function(h)
        for i=1,80 do h.saved.profiles["extra"..i]={name=string.format("Teren %03d",i),route={"safe"},rules={},economy={enabled=false}} end
    end)
    h.api.hud:open("areas");visible_item(h,"Wszystkie expowiska").widget.click()
    assert(visible_item(h,"Teren 001") and not visible_item(h,"Teren 080"),"large catalogs render one page at a time")
    local next_page=h.api.hud.labels.catalog_next
    assert(next_page and not next_page.widget.hidden)
    next_page.widget.click();assert(h.api.hud.page==2 and not visible_item(h,"Teren 001"))
    local created=h.created;h.api.hud:render();assert(h.created==created,"catalog rows are reused")
    h.dispose()
end
do
    local h=fixture();local api=h.api
    assert(h.border==64 and api.hud.root.y==0 and not api.status().started,"bar starts at viewport top and reserves console space")
    assert(api.hud.labels.party.w<150 and api.hud.labels.areas.x+api.hud.labels.areas.w<450,"menus keep compact natural widths")
    assert(api.hud.labels.pause.x>h.width-200 and api.hud.labels.stop.x>api.hud.labels.pause.x
        and api.hud.labels.more.x>api.hud.labels.stop.x,"controls stay at the right edge")
    assert(api.hud.labels.party.css:find("background:#1C2330",1,true),"idle menus share the bar background")
    local writes=h.border_writes;api.hud:render();assert(h.border_writes==writes,"unchanged border must not trigger resize loops")
    api.hud:open("tactics")
    assert(api.hud.overlay.x==math.min(api.hud.labels.tactics.x,h.width-api.hud.overlay.w-8),
        "right-aligned tactics menu stays inside the viewport")
    assert(not visible_item(h,"Wróć do drużyny"),"top-level tactics has no redundant navigation")
    assert(visible_item(h,"Automatyczna ochrona") and visible_item(h,"Ochrona innych graczy")
        and visible_item(h,"Wspólna zasłona drużyny") and visible_item(h,"Wycofanie za sojusznika")
        and visible_item(h,"Zasłona kilku wrogów") and visible_item(h,"Doktryny")
        and visible_item(h,"Dołączanie do walki") and visible_item(h,"Wspólny cel ataku"),"all eight tactical toggles visible")
    assert(not api.hud.labels.page or api.hud.labels.page.widget.hidden,"no pagination on normal screen")
    api.tactics.option("doctrines",true)
    assert(visible_item(h,"Doktryny · nieznana") and visible_item(h,"Dołączanie do walki"))
    h.width,h.height=720,360;h.emit("sysWindowResizeEvent")
    assert(visible_item(h,"Doktryny") and visible_item(h,"Dołączanie do walki")
        and (not api.hud.labels.page or api.hud.labels.page.widget.hidden),"all tactics fit a short laptop viewport")
    for key,item in pairs(api.hud.labels) do
        local widget=item.widget
        if not widget.hidden then
            assert(widget.y+widget.h<=widget.parent.h+1,"vertical clipping in compact tactics "..key)
        end
    end
    h.width,h.height=1000,700;h.emit("sysWindowResizeEvent")
    local reported
    h.ctx.report=function(_,title,rows) reported=rows end
    local before_diagnosis=h.border_writes
    h.commands["exp hud"]("diagnoza")
    assert(reported and h.border_writes==before_diagnosis and api.hud.menu=="tactics",
        "HUD diagnosis is read-only and leaves menu open")
    api.tactics.option("doctrines",false)
    api.hud:open("settings");assert(api.hud.overlay.x+api.hud.overlay.w==h.width-8,"right dropdown fits the viewport")
    api.hud:open("party")
    assert(not visible_item(h,"Automatyczna ochrona") and not visible_item(h,"Wspólny cel ataku"),
        "global options belong in tactics only")
    for _,label in pairs(api.hud.labels) do
        if label.widget.parent==api.hud.overlay and not label.widget.hidden then
            local text=label.html:gsub("<[^>]*>","")
            assert(not text:find("%%"),"party list must not duplicate health")
        end
    end
    api.hud:open("settings")
    assert(not visible_item(h,"Większy pasek"),"obsolete large-bar control is removed")
    assert(h.border==64 and visible_item(h,"Kompaktowa belka"),"Commander is the 64px default")
    assert(api.hud.labels.menu_bg.css:find("border-radius:10px",1,true),
        "all popup menus share a rounded Obsidian container")
    assert(api.hud.labels.header_icon and api.hud.labels.header_icon.html:find("⚙",1,true),
        "settings menu has a dedicated icon")
    api.hud:open("party")
    -- Clicking the game outside the popup closes it without a screen-sized
    -- event-catching overlay. Clicking inside leaves the menu usable.
    local rect=api.hud.menu_rect
    assert(rect and api.hud.menu=="party")
    h.emit("sysWindowMousePressEvent","sysWindowMousePressEvent",1,
        rect.x+15,rect.y+20,"main")
    assert(api.hud.menu=="party","click inside the dropdown keeps it open")
    h.emit("sysWindowMousePressEvent","sysWindowMousePressEvent",1,
        h.width-50,h.height-50,"main")
    assert(api.hud.menu==nil and api.hud.overlay.hidden,
        "click anywhere outside the box closes the whole dropdown")
    api.hud:open("party")
    assert(api.hud.overlay.w<=420,"compact party panel never exceeds 420 logical pixels")
    assert(api.hud.labels.item2_state.h<=22,"member status chip does not dominate the row")
    assert(not api.hud.labels.menu_subtitle or api.hud.labels.menu_subtitle.widget.hidden,
        "duplicate large menu subtitles are removed")
    assert(not api.hud.labels.note or api.hud.labels.note.widget.hidden,
        "self-explanatory party view has no oversized footer")

    local copy=api.snapshot();copy.profiles.alpha.route[1]="corrupt"
    assert(api.snapshot().profiles.alpha.route[1]=="rooma","snapshots cannot mutate saved profiles")
    assert(api.set_economy("alpha",true));assert(api.snapshot().profiles.beta.economy.enabled)
    api.request("start");h.advance(2.1)
    assert(api.status().started and api.status().elapsed==2)
    assert(shown(h,"areas","Jaskinie grimloków") and shown(h,"badge","00:00:02"))
    local labels=api.hud.labels
    assert(labels.badge.widget.parent==api.hud.root and h.border==64,"clock belongs to the bar")
    assert(labels.stage.x<labels.areas.x and labels.areas.x<labels.party.x)
    check_bar(h)
    assert(not api.set_economy("alpha",false),"active profile editing is guarded")
    api.request("pauza");local elapsed=api.status().elapsed;h.advance(3)
    assert(api.status().elapsed==elapsed,"paused time is excluded")
    assert(api.set_economy("alpha",false),"economy settings can change in pause")
    assert(api.snapshot().profiles.beta.economy.enabled,"per-area switch must not affect another profile")
    api.request("wybierz","Las");assert(api.status().selected=="alpha","pause does not permit switching terrain")
    api.tactics.toggle(true);assert(api.tactics.status().on)
    assert(protection(h,true) and shown(h,"defense_thought"),"protection and details in Commander")
    h.commands["exp stop"]();assert(not api.status().started and api.tactics.status().on,
        "CLI /exp stop only stops the patrol, not active Obrona tactics")
    api.stop();assert(not api.status().started and api.tactics.status().on,
        "HUD/API STOP also keeps formation active")
    assert(not shown(h,"badge") and shown(h,"stage","POSTÓJ") and shown(h,"areas","Jaskinie grimloków"),
        "STOP removes only the timer")
    api.request("wybierz","Las");assert(api.status().selected=="beta")
    api.request("start");assert(api.status().elapsed==0,"new expedition resets elapsed time")
    api.stop_all();h.dispose();assert(h.border==12,"original top margin restored on disposal")
    api.request("start");for _,timer in ipairs(h.timers) do timer.fn() end
    assert(not api.status().started,"disposed API and queued callbacks cannot restart")
end
do
    local h=fixture(180);local api=h.api
    assert(api.hud.root.y==0 and h.border==180,"existing margin never offsets the bar")
    local writes=h.border_writes or 0
    api.hud:visible(false);assert(h.border==180 and (h.border_writes or 0)==writes,
        "hide never rewrites a border the plugin did not change")
    api.hud:visible(true);h.emit("sysWindowResizeEvent")
    assert((h.border_writes or 0)==writes,"show with sufficient foreign border never triggers native layout")
    assert(api.hud.root.y==0 and h.border==180,"show and resize preserve the absolute top anchor")
    settings(h);visible_item(h,"Kompaktowa belka").widget.click()
    assert(api.hud.root.h==44 and h.border==180,"compact view does not shrink a larger existing margin")
    api.stop_all();h.dispose();assert(h.border==180 and (h.border_writes or 0)==writes,
        "unload never rewrites a sufficient existing border")
end
-- The two layouts use the same controls. Persist only the user's choice,
-- never a transient change of width, pause state or menu.
do
    local h=fixture(50,function(h) h.saved.hud={layout="expedition"} end);local hud=h.api.hud
    assert(hud.root.h==44 and h.border==50,"honour explicit legacy 44 px choice")
    settings(h);visible_item(h,"Kompaktowa belka").widget.click()
    assert(h.saved.hud.layout=="commander" and h.border==64 and hud.root.h==64)
    assert(protection(h,false))
    if hud.menu then assert(hud.menu_rect.y>=64,"open menu follows the new bar height") end
    hud:visible(false);assert(h.border==50,"hide restores the pre-existing margin")
    hud:visible(true);assert(h.border==64 and hud.root.h==64)
    local saved=h.saved.hud
    h.dispose();assert(h.border==50)
    h=fixture(50,function(h) h.saved.hud=saved end);hud=h.api.hud
    assert(hud.root.h==64 and h.border==64,"layout survives a profile reload")
    h.api.tactics.toggle(true)
    assert(protection(h,true) and shown(h,"defense_thought","Ochrona drużyny aktywna"))
    settings(h);visible_item(h,"Kompaktowa belka").widget.click()
    assert(h.saved.hud.layout=="compact" and hud.root.h==44 and h.border==50)
    check_bar(h)
    assert(protection(h,true) and shown(h,"defense_thought"))
    assert(h.api.tactics.status().on and not h.api.status().started and #h.sent==0,
        "layout changes must not affect patrol or protection or issue game commands")
    h.dispose()
end
for _,layout in ipairs({"expedition","tactical","commander","compact"}) do
    local h=fixture(nil,function(h)
        h.saved.hud={layout=layout}
        h.saved.profiles.alpha.name=string.rep("Żółć",40)
    end)
    local api=h.api;local hud=api.hud
    api.tactics.toggle(true);api.request("start");h.advance(2.1)
    for _,width in ipairs({1200,960,760,720,719,700,540,539,480,380,379,320,280,760,1000}) do
        h.width=width;h.emit("sysWindowResizeEvent")
        check_bar(h)
        local size=(layout=="expedition" or layout=="compact") and 44 or 64
        assert(h.border==size+(width<540 and 36 or 0) and h.saved.hud.layout==layout)
        assert(shown(h,"badge","00:00:02"),"long terrain names cannot truncate the clock")
        assert(shown(h,"tactics","Taktyka") and hud.labels.areas.hint:find("Żółć",1,true))
    end
    h.width=320;h.emit("sysWindowResizeEvent")
    hud.labels.party.widget.click();assert(hud.menu=="party")
    local stale=visible_item(h,"petone").widget
    hud.labels.party.widget.click();stale.click();assert(not hud.menu,"stale clicks on hidden controls are ignored")
    for _,entry in ipairs({{"Drużyna","party"},{"Taktyka","tactics"},{"Expowiska","areas"},
        {"Ustawienia","settings"},{"Sesja","session"}}) do
        hud.labels.more.widget.click();assert(hud.menu=="more")
        local item=assert(visible_item(h,entry[1]),entry[1])
        item.widget.click();assert(hud.menu==entry[2],entry[1])
        assert(hud.menu_rect.x>=0 and hud.menu_rect.x+hud.menu_rect.w<=h.width and hud.menu_rect.y>=h.border)
        hud.labels.menu_close.widget.click()
    end
    hud.labels.pause.widget.click();assert(api.status().paused)
    hud.labels.stop.widget.click();assert(not api.status().started and api.tactics.status().on)
    assert(shown(h,"stage","POSTÓJ"));check_bar(h)
    h.dispose()
end
-- Both planners can be retreating with no active emergency object.
do
    local h=fixture();local api=h.api
    local status=api.hud_status
    for _,case in ipairs({{"RETREAT","ODWRÓT"},{"RETREAT","ODWRÓT",true},
        {"AVOID_ESCAPE","ODWRÓT"},{"EMERGENCY_RETREAT","ODWRÓT"},
        {"ASCENDING","AWANS",true},{"WAIT_COMBAT","DANE",true},{"WAIT_HP","DANE"}}) do
        api.hud_status=function()
            local s=status()
            s.started=true;s.phase=case[1];s.tower=case[3];s.emergency=nil
            return s
        end
        api.hud:render()
        assert(shown(h,"stage",case[2]),case[1].." should display "..case[2])
    end
    api.hud_status=status
    h.dispose()
end
-- Feed a known tactical report to the real HUD. This isolates rendering
-- from the decisions and cooldowns exercised by the Defense suites.
do
    local h=fixture(nil,function(h) h.width=1200 end)
    local api=h.api;local hud=api.hud
    api.request("start")
    local before={}
    for _,key in ipairs({"stage","areas","badge","party","tactics","pause","stop","more"}) do before[key]=hud.labels[key].x end
    local status=api.tactics.status
    local pending
    api.tactics.status=function()
        local s=status();s.on=true;s.pending=pending
        s.threat={id="friend",name="Mira",hp=38,level="critical"}
        s.detail="ALARM: Mira 38% HP; brak osłony — brak gotowych obrońców."
        return s
    end
    hud:render();check_bar(h)
    assert(shown(h,"alert","Mira") and shown(h,"alert","38%") and shown(h,"alert","brak osłony")
        and shown(h,"badge","00:00:00"),"critical alert keeps the clock")
    for key,x in pairs(before) do assert(hud.labels[key].x==x,"alert displaced "..key) end
    hud.labels.stage.widget.click();assert(hud.menu=="session","session remains accessible during an alarm")
    hud.labels.menu_close.widget.click()
    pending="cover";hud:render()
    assert(shown(h,"alert","38%") and not shown(h,"alert","brak osłony"),
        "do not infer lack of protection from low HP when cover is pending")
    h.width=320;h.emit("sysWindowResizeEvent");check_bar(h)
    assert(shown(h,"alert","38%"),"the smallest layout keeps critical health visible")
    h.width=1200;h.emit("sysWindowResizeEvent")
    api.tactics.status=status;hud:render()
    assert(not shown(h,"alert") and shown(h,"badge","00:00:00"),"cleared danger leaves the clock in place")
    hud.labels.badge.widget.click();assert(hud.menu=="session")
    h.dispose()
end
do
    local h=fixture(nil,function(h) h.width=700 end)
    local api=h.api
    api.request("start")
    h.emit("chimera.lamp.changed",{lit=false});h.advance(1.1)
    assert(api.status().phase=="DARK_RETREAT")
    assert(shown(h,"stage","ODWRÓT") and shown(h,"alert","Ciemność") and shown(h,"badge"),
        "compact retreat keeps the reason for the alarm")
    check_bar(h)
    api.hud.labels.stop.widget.click();assert(not api.status().started)
    h.dispose()
end
-- Walk through the same transitions on each side of the breakpoints.
-- Changing the message may never reflow its column, the clock or any controls.
do
    local h=fixture();local api=h.api;local hud=api.hud
    local state,report=api.hud_status,api.tactics.status
    local phase,hp,pending="PATROL"
    api.hud_status=function()
        local s=state()
        s.phase=phase;s.started=true;s.elapsed=1420
        s.area_name="Jaskinie <A> & "..string.rep("żółć",20)
        return s
    end
    api.tactics.status=function()
        local s=report()
        s.on=true;s.phase="AUTO";s.pending=pending;s.order_pending=pending;s.own_pending=pending
        s.detail=hp and "ALARM: 38% HP; brak osłony" or "Szyk bezpieczny; monitoruje HP."
        s.threat=hp and {name=string.rep("Żółć",40),hp=hp,level="critical"}
        return s
    end
    for _,width in ipairs({1200,720,719,620,619,540,539,380,320,280}) do
        h.width=width;phase="PATROL";hp=nil;pending=nil
        h.emit("sysWindowResizeEvent")
        local base={}
        for key,v in pairs(check_bar(h)) do base[key]={v.x,v.y,v.w,v.h} end
        assert(shown(h,"areas","&lt;A&gt;") and shown(h,"defense_thought","Szyk bezpieczny"))
        local function stable()
            hud:render()
            local controls=check_bar(h)
            for key,box in pairs(base) do
                local v=key=="defense_thought" and controls.alert or controls[key]
                assert(v.x==box[1] and v.y==box[2] and v.w==box[3] and v.h==box[4],
                    "moved "..key.." at "..width.." in "..phase)
            end
            assert(shown(h,"badge","00:23:40"))
        end
        phase="COMBAT";pending="cover";stable()
        assert(hud.labels.defense_thought.hint=="Czekam na wynik rozkazu i manewru")
        hp=38;stable()
        assert(shown(h,"stage","WALKA") and shown(h,"alert","38%") and not shown(h,"defense_thought"))
        hud.labels.alert.widget.click();assert(hud.menu=="tactics")
        hud.labels.menu_close.widget.click()
        hp=nil;pending=nil;phase="DARK_RETREAT";stable()
        assert(shown(h,"stage","ODWRÓT") and shown(h,"alert","Ciemność"))
        hud.labels.alert.widget.click();assert(hud.menu=="session")
        hud.labels.menu_close.widget.click()
        phase="RETREAT";stable()
        assert(shown(h,"defense_thought","Powrót") and not shown(h,"alert"))
        phase="PATROL";stable()
        assert(shown(h,"defense_thought","Szyk bezpieczny"))
    end
    assert(#h.sent==0,"opening alerts must not send commands")
    h.dispose()
end
-- A routine clock tick should have no reason to copy the catalog or rebuild
-- team rows. Existing Geyser callbacks should survive a status change.
do
    local h=fixture();local api=h.api;local hud=api.hud
    local snapshot,rows=api.snapshot,api.tactics.rows
    local copies,rosters=0,0
    api.snapshot=function() copies=copies+1;return snapshot() end
    api.tactics.rows=function() rosters=rosters+1;return rows() end
    local summary=api.hud_status()
    assert(summary.area_name=="Jaskinie grimloków" and not summary.profiles and not summary.profile)
    summary.area_name="corrupt"
    assert(api.hud_status().area_name=="Jaskinie grimloków","the lightweight summary cannot mutate a terrain")
    h.advance(3)
    assert(copies==0 and rosters==0,"idle bar avoids catalog and roster copies")
    hud.labels.pause.widget.click();h.advance(.1)
    local echoes=hud.labels.badge.widget.echoes
    local bindings=h.bindings
    h.advance(2)
    assert(hud.labels.badge.widget.echoes==echoes+2 and shown(h,"badge","00:00:02"))
    assert(copies==0 and rosters==0 and h.bindings==bindings,"closed-menu clock uses lightweight status")
    hud.labels.pause.widget.click();assert(api.status().paused,"cached play button now pauses")
    h.dispose()
end
do
    local h=fixture();local api=h.api
    h.width,h.height=320,360;h.emit("sysWindowResizeEvent");api.hud:open("areas")
    for key,label in pairs(api.hud.labels) do
        local w=label.widget
        if not w.hidden then
            assert(w.x>=0 and w.y>=0 and w.w>0 and w.h>0,"invalid geometry "..key)
            assert(w.x+w.w<=w.parent.w+1,"horizontal clipping "..key)
            assert(w.y+w.h<=w.parent.h+1,"vertical clipping "..key)
        end
    end
    local created=h.created;api.hud:render();assert(h.created==created,"widgets are cached")
    api.hud:open("profiles")
    local found
    for _,item in pairs(api.hud.labels) do if item.html:find("Zmień nazwę",1,true) and not item.widget.hidden then found=item.widget.click end end
    assert(found);found();assert(h.input=="/exp nazwa ","text editing never sends a game command")
    api.request("start");api.tactics.toggle(true)
    h.border=128;api.hud:render()
    assert(h.border==128 and api.status().paused and not api.tactics.status().on,"foreign margin is preserved and automation paused")
    h.dispose();assert(h.border==128,"cleanup must not clear another addon's margin")
end
do
    local h=fixture();local api=h.api
    h.settings["team.autopogon"]=true;api.request("start")
    assert(not api.status().started and #h.sent==0,"guard applies to API start")
    h.settings["team.autopogon"]=false;api.request("start");api.request("pauza")
    h.settings["team.autowsparcie"]=true;h.commands["exp wznow"]()
    assert(api.status().paused,"guard applies to CLI resume")
    h.settings["team.autowsparcie"]=false;api.request("wznow")
    h.settings["team.autopogon"]=true;h.fresh();h.advance(1)
    assert(api.status().paused,"conflicts enabled during an expedition cause pause")
    h.dispose()
end
-- Graphical controls must call the same validated APIs as CLI/menu actions.
do
    local h=fixture();local api=h.api
    api.hud:open("party")
    assert(visible_item(h,"Taktyka drużyny")).widget.click()
    assert(api.hud.menu=="tactics" and not api.tactics.status().on and #h.sent==0,
        "opening tactics does not start protection or send a command")
    assert(visible_item(h,"OBRONA I MANEWRY") and visible_item(h,"WALKA"))
    for _,pair in ipairs({{"on",1},{"team_orders",3},{"team_broadcast",4},{"mass",5},
        {"retreat",6},{"party_attack",8},{"join_combat",9},{"doctrines",10}}) do
        local key,n=pair[1],"item"..pair[2]
        local marker=api.hud.labels[n.."_state"]
        assert(marker and marker.h==16 and marker.w==16 and marker.widget.accessible)
        local function check_box(enabled)
            assert(marker.css:find("border-radius:4px",1,true) and not marker.html:find("<img",1,true))
            assert(marker.widget.raw==marker.html,"box bypasses Geyser's point-sized wrapper")
            if enabled then
                assert(marker.css:find("#83DBB6",1,true) and marker.html:find("✓",1,true))
            else
                assert(marker.css:find("1px solid #8494AD",1,true) and marker.html=="")
            end
        end
        local before=api.tactics.status()[key]
        check_box(before)
        local old=marker.html
        marker.widget.click()
        assert(api.tactics.status()[key]~=before and marker.html~=old,"marker toggles "..key)
        check_box(not before)
        api.hud.labels[n].widget.click()
        assert(api.tactics.status()[key]==before and marker.html==old,"label restores "..key)
    end
    api.hud:open("party")
    assert(api.hud.labels.item2_state,"party renders a member status chip")
    api.hud.labels.item2.widget.click()
    assert(api.hud.menu=="member","member card opens its details")
    -- Default member configuration has an advanced section.
    for key,item in pairs(api.hud.labels) do
        if item.html and item.html:find("Zaawansowane",1,true) and not item.widget.hidden then
            item.widget.click();break
        end
    end
    assert(api.hud.menu=="member_advanced","advanced controls accessible from member card")
    local before=api.tactics.rows()[1].min_hp
    assert(api.hud.labels.item2_tick0,"HP has a segmented interactive slider")
    api.hud.labels.item2_plus.widget.click()
    assert(api.tactics.rows()[1].min_hp==math.min(100,before+5),"HP increment persists through tactics.configure")
    local load=api.tactics.rows()[1].max_load
    api.hud.labels.item3_minus.widget.click()
    assert(api.tactics.rows()[1].max_load==math.max(0,load-1),"load slider decrements through tactics.configure")
    h.dispose()
end
-- Leave pagination clickable when a slider fills a short tactical panel.
do
    local h=fixture(nil,function(h) h.saved.hud={layout="tactical"} end)
    local hud=h.api.hud
    hud:open("party")
    visible_item(h,"petone").widget.click()
    visible_item(h,"Zaawansowane").widget.click()
    assert(hud.menu=="member_advanced" and shown(h,"note"))
    h.width,h.height=320,240;h.emit("sysWindowResizeEvent")
    assert(shown(h,"next"))
    hud.labels.next.widget.click()
    assert(hud.page==2 and shown(h,"previous"))
    local last=hud.labels.previous.y+hud.labels.previous.h
    assert(last<=hud.menu_rect.h and hud.menu_rect.y+hud.menu_rect.h<=h.height)
    for _,key in ipairs({"note","footer_line"}) do
        assert(not shown(h,key) or hud.labels[key].y>=last,key.." overlaps pagination")
    end
    hud.labels.previous.widget.click();assert(hud.page==1)
    h.height=700;h.emit("sysWindowResizeEvent")
    assert(shown(h,"note"),"restore the hint when space is available")
    h.dispose()
end
-- Same shared toggle in Tower, classic and manual mode.
do
    local h=fixture();local api=h.api
    getRoomHashByID=function(id) if id==1 then return "rooma" end end
    h.commands["exp druzyna"]("on")
    local classic=api.snapshot().profiles.alpha.partyAttack
    h.p.room.area="Kregi Shoona, poziom 4 #852429670"
    h.p.room.area_id="3fa8938ee59274e7"
    assert(api.tower.start())
    h.triggers[ [[^Mozaika tli sie zimnym blaskiem\.]] ]()
    assert(api.tower.status().started)
    assert(shown(h,"badge","Piętro 4"))
    api.hud:open("tactics")
    assert(api.tactics.status().party_attack and api.tower.status().partyAttack)
    visible_item(h,"Wspólny cel ataku").widget.click()
    assert(not api.tactics.status().party_attack and not api.tower.status().partyAttack
        and not api.party_attack_enabled() and h.saved.tactics.party_attack==false)
    assert(api.snapshot().profiles.alpha.partyAttack==classic)
    h.commands["exp druzyna"]("on")
    assert(api.tower.status().partyAttack and api.party_attack_enabled())
    api.tower.stop("Test: end")
    h.p.room.area=nil;h.p.room.area_id=nil
    assert(api.tactics.status().party_attack,"same setting after leaving Tower")
    h.commands["exp druzyna"]("off")
    assert(not api.tactics.status().party_attack and not api.tower.status().partyAttack)
    h.dispose();getRoomHashByID=nil
end
-- After reload, STOP or a finished floor, the generic controls must infer
-- Shoona from GMCP rather than launching the previously selected expowisko.
do
    local h=fixture();local api=h.api
    getRoomHashByID=function(id) if id==1 then return "rooma" end end
    h.p.room.area="Kregi Shoona, poziom 4 #852429670"
    h.p.room.area_id="3fa8938ee59274e7"
    api.hud:render()
    assert(api.status().tower and not api.status().started)
    assert(api.hud.labels.areas.html:find("Wieża",1,true))
    local reply=h.triggers[ [[^Mozaika tli sie zimnym blaskiem\.]] ]
    api.tactics.toggle(true)
    api.hud.labels.pause.widget.click()
    assert(api.tower.status().pending and h.sent[#h.sent]=="ob mozaike",
        "toolbar PLAY verifies the Tower entrance")
    local summary=api.hud_status()
    assert(summary.tower and summary.started and summary.selected=="wieza" and
        summary.area_name==api.snapshot().profile.name,"pending Tower has the same owner in both HUD views")
    api.hud.labels.stop.widget.click()
    assert(not api.tower.status().pending and not api.status().started)
    reply()
    assert(not api.tower.status().started,"late reply after STOP must not start")
    h.commands["exp start"]()
    assert(api.tower.status().pending,"generic CLI start verifies Shoona")
    reply()
    assert(api.tower.status().started and api.status().tower)
    api.hud.labels.pause.widget.click()
    assert(api.tower.status().paused,"toolbar pause targets Tower")
    h.commands["exp wznow"]()
    assert(not api.tower.status().paused,"generic CLI resume targets Tower")
    h.commands["exp pauza"]()
    assert(api.tower.status().paused,"generic CLI pause targets Tower")
    api.hud.labels.pause.widget.click()
    assert(not api.tower.status().paused,"toolbar resumes Tower")
    h.commands["exp stop"]()
    assert(not api.status().started and api.tactics.status().on,
        "generic STOP stops Tower but preserves independent Defense")
    api.hud.labels.pause.widget.click()
    assert(api.tower.status().pending,"toolbar restarts after STOP")
    reply()
    assert(api.tower.status().started)
    api.hud:open("settings")
    assert(visible_item(h,"Automatyczny awans"),"Tower settings do not render classic-only rules")
    api.hud.labels.stop.widget.click()
    h.p.room.area=nil;h.p.room.area_id=nil
    api.hud:render()
    h.commands["exp start"]()
    assert(api.status().started and not api.status().tower,"outside Tower classic start works")
    h.dispose();getRoomHashByID=nil
end
-- Recover a stale paused classic patrol in Shoona (the reported bug).
do
    local h=fixture();local api=h.api
    api.request("start");api.request("pauza")
    assert(api.status().started and api.status().paused)
    getRoomHashByID=function(id) if id==1 then return "rooma" end end
    h.p.room.area="Kregi Shoona, poziom 4 #852429670"
    h.p.room.area_id="3fa8938ee59274e7"
    h.commands["exp start"]()
    assert(api.tower.status().pending and api.status().tower,
        "START in Shoona discards stale classic patrol before entry verification")
    h.triggers[ [[^Mozaika tli sie zimnym blaskiem\.]] ]()
    assert(api.tower.status().started)
    h.commands["exp stop"]()
    assert(not api.status().started)
    h.dispose();getRoomHashByID=nil
end
Geyser=nil
do
    local h=fixture();h.api.request("start")
    h.p.room.key="rooma#2";h.emit("chimera.room.changed",{id="rooma",how="przeniesienie"})
    h.advance(1)
    assert(h.api.status().paused and #h.sent==0,"same world ID in a new instance cannot reuse the previous execution context")
    h.dispose()
end
Geyser=nil
print("PASS compact HUD: no party health, roles, terrain, per-area economy, elapsed, STOP, lifecycle, geometry, guarded entry points")

-- Reuse the party heading as a toggle. Qt must raise it over its new background.
do
    local h=fixture();local api=h.api
    api.hud:open("party")
    local section=api.hud.labels.item1.widget
    assert(section.text:find("CZŁONKOWIE DRUŻYNY",1,true))
    api.hud:open("tactics")
    local function verify()
        local labels=api.hud.labels
        local count=0
        for n=1,10 do
            local key="item"..n
            if shown(h,key.."_state") then
                count=count+1
                local row=labels[key.."_bg"].widget
                assert(row.z>labels.menu_bg.widget.z,"row above panel "..n)
                for _,suffix in ipairs({"","_icon","_state"}) do
                    local child=labels[key..suffix].widget
                    assert(not child.hidden and child.z>row.z,"visible toggle above background "..key..suffix)
                end
            end
        end
        assert(count==8 and labels.item1.widget==section and section.text:find("Automatyczna ochrona",1,true))
    end
    verify()
    local before=api.tactics.status().on
    section.click()
    assert(api.tactics.status().on~=before,"restored title still toggles option")
    verify()
    api.hud:open("party");assert(section.accessible=="","old toggle hint must not survive reuse")
    api.hud:open("tactics");verify()
    h.width,h.height=720,360;h.emit("sysWindowResizeEvent");verify()
    h.dispose();raiseWindow=nil
end
