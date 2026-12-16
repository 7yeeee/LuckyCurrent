local Title = require('src.title')
local Progress = require('src.progress')
local Preferences = require('src.preferences')
local L = require('src.locale')
local Auto = require('src.auto_voyage')
local Catalog = require('src.catalog')
local Game = require("src.game")
local Run = require("src.voyage")
local PinUI = require('src.pin_ui')
local VoyageUI = require("src.voyage_ui")
local Reels = require("src.reels")
local Audio = require("src.audio")
local FX = require("src.effects")
local UI = require("src.ui")
local P = require("src.pixel")
local Cabinet = require("src.cabinet")
local Sign = require("src.marquee")
local Symbols = require("src.symbols")
local g = love.graphics
local a = {
    marble=true, speed=1, time=0, page="title", blinkTime=0, hittime=0, crt=true
}
local Display=require('src.display')
local shader, ocean, sprites, dot
local hand, arrow
local rewardPage={reward=true,fusion=true,dock=true,trial=true}
local setupPage={starter=true,core=true}

local function rebuildReels()
    local u=a.game
    a.reels=Reels.new(u.symbols,u.core,u.strips,u.stops)
end

local function restart()
    Progress.save(a.progress)
    if a.changeRules then
        a.marble=not a.marble
        a.game=Run.new(nil,nil,a.marble,a.progress.unlocked)
    elseif not a.game or a.switch then
        a.game=(a.game and a.game.voyage) and Game.new() or Run.new(nil,nil,a.marble,a.progress.unlocked)
    else
        a.game:reset()
    end
    a.resume,a.focus,a.starter=false,nil,nil
    a.switch,a.changeRules=false,false
    a.pin,a.previous,a.record,a.prize,a.fused=nil,nil,nil,nil,nil
    PinUI.reset(a)
    a.reels=nil
    if a.game.voyage then a.game:dealStarters() else rebuildReels() end
    a.fx=FX.new()
    a.matched=nil
    a.display=a.game.balance or 0
    a.pressed,a.hover=nil,nil
    a.page=a.game.voyage and 'starter' or 'main'
    a.book,a.bookFrom=1,nil
    a.hittime=0
end

-- Commit a complete frame before returning to event dispatch on a
-- window shape change. Otherwise a resize can expose an empty back buffer.
local function presentPage()
    love.draw()
    g.present()
end

local function title(resume)
    a.page,a.resume='title',resume
    a.hover,a.pressed,a.focus=nil,nil,nil
    if Display.menu(true) then presentPage() end
end

local function showOutcome()
    if not a.game.voyage or a.page~='main' then return false end
    local phase=a.game.phase
    if rewardPage[phase] then
        a.page=phase
    elseif phase=='won' or phase=='lost' then
        a.page='end'
    else
        return false
    end
    a.pressed=nil
    if not a.game.marble then a.audio:play(phase=='lost' and 'lose' or phase=='won' and 'jackpot' or 'reset') end
    return true
end

local function spin()
    if a.game.spinning then return end
    if showOutcome() then return end
    if a.game.balance==0 then
        restart()
        a.audio:play("reset")
        return
    end
    local target=a.game:spin()
    if not target then return end
    a.prize,a.record,a.previous,a.fused=nil,nil,nil,nil
    if a.game.marble then PinUI.reset(a) end
    a.matched=nil
    a.audio:play("start")
    a.reels:start(target,a.game.locked,a.game.move and a.game.move.stops)
    a.fx.bits={}
    a.blink,a.blinkTime="spin",0.11
end

local function startVoyage(gearIndex,coreIndex)
    if not Auto.start(a.game,gearIndex,coreIndex) then return end
    a.progress.fresh=nil
    rebuildReels()
    a.starter,a.hover,a.pressed,a.page=nil,nil,nil,'main'
    a.audio:play('reset')
end

local function act(id)
    if not id then return end
    if id=='begin' and a.page=='title' then
        a.page=a.resume and 'main' or 'starter'
        a.resume,a.focus,a.hover=false,nil,nil
        if Display.menu(false) then presentPage() end
    elseif id=='back' and a.page=='core' then
        a.starter,a.page,a.hover=nil,'starter',nil
    elseif id=='back' or (id=='cancel' and a.page=='leave') then
        title(a.resume)
    elseif id=='home' then
        if a.page=='end' then
            restart()
            title(false)
        else
            title(true)
        end
    elseif id=='quit' then
        if a.resume then a.page='leave' else love.event.quit() end
    elseif id=='exit' then
        love.event.quit()
    elseif id:match('^startGear[123]$') and a.page=='starter' then
        local gearIndex=tonumber(id:sub(-1))
        if a.game.unlocked==0 then return startVoyage(gearIndex) end
        a.starter,a.page,a.hover=gearIndex,'core',nil
    elseif id:match('^pick[1-6]$') and a.page=='core' then
        return startVoyage(a.starter,tonumber(id:sub(-1)))
    elseif id:match('^rate[124]$') then
        Preferences.set(a,tonumber(id:sub(-1)))
    elseif id=='report' or id=='receipt' then
        local u=a.game
        -- A mid-island pick can leave the last result on the same island.
        -- Read its pre-pick inventory, even after the new rule is in force.
        local record=a.previous or (u.result and u)
        if u.spinning or not record or (id=='report' and (not record.drop or u.phase=='drop')) then return end
        a.record,a.receiptFrom,a.page,a.line=record,a.page,id,1
    elseif id:match('^tab%d+$') then
        a.book=tonumber(id:sub(4))
    elseif id:match('^line%d$') then
        a.line=tonumber(id:sub(-1))
    elseif (id:match('^pick[123]$') or id=='skipFusion') and rewardPage[a.page] then
        local skip=id=='skipFusion' and a.page=='fusion'
        local u,index=a.game,skip and 'skip' or tonumber(id:sub(-1))
        local selected=u.offers and u.offers[index]
        if (not skip and not selected) or a.page~=u.phase then return end
        -- Save the last spin before any card can change its inventory.
        local mid=u.mid
        if mid or a.page=='reward' then
            a.previous={drop=u.drop,batch=u.batch,result=u.result,spins=u.spins,marble=u.marble,
                fusion={unpack(u.fusion)},trial=u.trial,items={unpack(u.items)},symbols={unpack(u.symbols)},plan=u.plan,core=u.core}
        end
        if not Auto.advance(u,index) then return end
        a.hover,a.pressed=nil,nil
        if u.phase=='ready' then
            if a.page=='fusion' then
                a.fused=not skip and {from=selected.from,to=selected.to,time=2.2} or nil
            elseif mid or a.page=='dock' then a.prize={id=selected,time=1.6} end
            a.page,a.display,a.matched,a.record='main',u.score,nil,a.previous
            a.fx.bits={}
            PinUI.reset(a)
            if not mid then rebuildReels() end
        else
            a.page=u.phase
        end
        a.audio:play('win')
        return
    elseif id=='again' then
        restart()
        a.audio:play('reset')
        return
    elseif id=='collection' or id=='trialInfo' or id=='coreInfo' or id=='gear' or id:match('^item%d$') or id:match('^module%d$') then
        a.bookFrom=a.page
        a.book=VoyageUI.tabFor(a,id)
        a.page='collection'
    elseif id=="spin" or id=="lever" then
        spin()
        return
    elseif id=="plus" or id=="minus" then
        if not a.game:changeBet(id=="plus" and 1 or -1) then return end
        a.blink,a.blinkTime=id,0.10
    elseif id:match('^orb%d$') or id:match('^bond%d$') then
        a.page='table'
    elseif id=="table" or id=="settings" then
        a.page=a.page=='title' and 'options' or id
        a.focus=nil
    elseif id=="close" or id=="outside" then
        a.switch,a.changeRules=false,false
        if a.page=='options' or a.page=='leave' or a.page=='starter' then
            title(a.resume)
        else
            a.page=((a.page=='receipt' or a.page=='report') and a.receiptFrom)
                or (a.page=='collection' and a.bookFrom) or (a.page=='confirm' and 'settings') or 'main'
        end
    elseif (id=='reset' or id=='mode' or id=='rules') and not a.game.spinning then
        a.switch,a.changeRules=id=='mode',id=='rules'
        a.page='confirm'
    elseif id=='cancel' then
        a.switch,a.changeRules=false,false
        a.page="settings"
    elseif id=="fresh" then
        restart()
        a.audio:play("reset")
        return
    elseif id=='language' and (a.page=='options' or a.page=='settings') then
        a.langUnsaved=not L.toggle(a.storage)
    elseif id=="sound" then
        a.audio:setMuted(not a.audio.muted)
    elseif id=="crt" then
        a.crt=not a.crt
    elseif id=="full" then
        Display.fullscreen()
    end
    a.audio:play("click")
end

local function at(x,y)
    x,y=Display.point(x,y,a.page)
    if a.page=='title' then return Title.hit(x,y) end
    if setupPage[a.page] or rewardPage[a.page] then return VoyageUI.hit(a,x,y) end
    if a.game.marble and a.page=='main' then return PinUI.hit(a,x,y) end
    if a.page=='report' then return 'close' end
    if a.game.voyage then
        if a.game.marble and a.page=='table' then return 'close' end
        local id=VoyageUI.hit(a,x,y)
        if id or a.page=='end' or a.page=='collection' or a.page=='receipt' then return id end
    end
    return UI.hit(a,x,y)
end

love.resize=Display.resize

local function initialize(args)
    g.setDefaultFilter("nearest","nearest",1)
    g.setLineStyle("rough")
    Display.build()
    P.fonts()
    a.pinRng=love.math.newRandomGenerator(love.math.random(1,2147483646))
    VoyageUI.build()
    Cabinet.build()
    Sign.build()
    local icon
    sprites,icon=Symbols.build()
    Reels.build(sprites)
    PinUI.build(sprites)
    Title.build(sprites)
    love.window.setIcon(icon)
    dot = P.canvas(1,1,function() P.rect("ffffff",0,0,1,1) end)
    shader=g.newShader("assets/shaders/screen.glsl")
    ocean=g.newShader("assets/shaders/current.glsl")
    a.audio=Audio.new()
    a.storage=love.filesystem
    if args and args[1]=='--test' then
        -- Test speed changes without overwriting the player's preference.
        local mem={}
        a.storage={read=function(path) return mem[path] end,
            write=function(path,value) mem[path]=value; return true end}
    end
    a.progress=Progress.load(a.storage)
    a.speed=Preferences.read(a.storage)
    L.load(a.storage)
    restart()
    title(false)
    love.resize(g.getDimensions())
    hand,arrow=love.mouse.getSystemCursor("hand"),love.mouse.getSystemCursor("arrow")
end

function love.load(args)
    local reveal=Display.open()
    local loaded,reason=xpcall(function()
        initialize(args)
        presentPage()
    end,debug.traceback)
    -- Also bring startup errors onto the desktop instead of hiding them.
    reveal()
    if not loaded then error(reason,0) end
    if args and (args[1]=="--test" or args[1]=="--catalog") then
        local ok,err=xpcall(function()
            if args[1]=="--test" then require("tests.smoke")(a,args[2])
            else VoyageUI.exportCatalog(args[2]) end
        end,debug.traceback)
        if not ok then print("FAILED: "..err) end
        love.event.quit(ok and 0 or 1)
    end
end

function love.quit()
    if a.progress then Progress.save(a.progress) end
end

function love.keypressed(key,_,repeating)
    if repeating then return end
    if key=="m" then act("sound")
    elseif key=="f11" then Display.fullscreen()
    elseif a.page=='title' then act(Title.key(a,key))
    elseif setupPage[a.page] then
        local index=key:match('^([1-6])$') or key:match('^kp([1-6])$')
        if index then act((a.page=='starter' and 'startGear' or 'pick')..index)
        elseif key=='escape' then act('back') end
    elseif a.page=='options' or a.page=='settings' then
        local rate=key:match('^([124])$') or key:match('^kp([124])$')
        if rate then act('rate'..rate)
        elseif key=='l' then act('language')
        elseif key=='escape' or key=='return' then act('close')
        elseif a.page=='settings' and a.game.voyage and key=='t' then act('rules') end
    elseif a.page=='leave' then
        if key=='escape' then act('cancel')
        elseif key=='return' then act('exit') end
    elseif a.page=='report' then
        if key=='escape' or key=='b' or key=='return' then act('close') end
    elseif a.page=='collection' then
        if key=='i' or key=='escape' then act('close')
        elseif key=='left' or key=='right' then act('tab'..((a.book+(key=='right' and 1 or -1))%(#Catalog.groups+2)))
        elseif key:match('^%d$') and tonumber(key)<=#Catalog.groups+1 then act('tab'..key) end
    elseif a.page=='receipt' then
        local lines=a.record.result.lines
        if key=='b' or key=='escape' or key=='return' then act('close')
        elseif lines and (key=='left' or key=='right') then
            act('line'..((a.line-1+(key=='left' and -1 or 1))%#lines+1))
        end
    elseif a.game.voyage and (key=='b' or (key=='v' and a.game.marble)) and
        (a.page=='main' or rewardPage[a.page] or a.page=='end') then
        act(key=='b' and a.game.marble and a.game.phase~='drop' and 'report' or 'receipt')
    elseif a.game.voyage and key=='i' and (a.page=='main' or rewardPage[a.page]) then
        act('collection')
    elseif rewardPage[a.page] then
        local index=key:match('^([123])$') or key:match('^kp([123])$')
        if index then act('pick'..index)
        elseif a.page=='fusion' and key=='s' then act('skipFusion') end
    elseif a.page=='end' then
        if key=='return' or key=='space' then act('again')
        elseif key=='escape' then act('home') end
    elseif key=="escape" then act(a.page=="main" and "settings" or "close")
    elseif key=="p" and (a.page=="main" or a.page=="table") then
        act(a.page=="main" and "table" or "close")
    elseif a.page=="main" then
        if key=="space" or key=="return" or key=="kpenter" then spin()
        elseif not a.game.voyage and (key=="left" or key=="-" or key=="kp-") then act("minus")
        elseif not a.game.voyage and (key=="right" or key=="=" or key=="kp+") then act("plus")
        elseif key=="r" and not a.game.spinning then act("reset") end
    elseif a.page=="confirm" and key=="return" then act("fresh") end
end

function love.mousemoved()
    a.focus=nil
end

function love.mousepressed(x,y,button,_,presses)
    if button~=1 then return end
    -- A double-click on one card must not accept the card underneath it
    -- on the next choice screen.
    if presses and presses>1 and (rewardPage[a.page] or setupPage[a.page]) then
        a.pressed=nil
        return
    end
    a.focus=nil
    a.pressed=at(x,y)
    if a.pressed=="lever" then act("lever") end
end

function love.mousereleased(x,y,button)
    if button~=1 then return end
    local id=at(x,y)
    if id and id==a.pressed and id~="lever" then act(id) end
    a.pressed=nil
end

function love.focus(focused)
    if not focused then a.pressed=nil end
end

function love.update(dt)
    dt=math.min(dt,0.1)
    a.time=a.time+dt
    a.blinkTime=math.max(0,a.blinkTime-dt)
    a.audio:update(dt)
    local hovered=at(love.mouse.getPosition())
    if hovered~=a.hover then
        a.hover=hovered
        love.mouse.setCursor(hovered and hovered~="outside" and hand or arrow)
    end
    if a.page=='title' then Title.update(dt) end
    -- Modal panels pause both halves of the same turn.
    if a.page~='main' then return end
    a.hittime=a.hittime+dt
    a.fx:update(dt)
    local inTurn=a.game.spinning or a.game.phase=='drop'
    if a.fused then
        a.fused.time=a.fused.time-dt
        if a.fused.time<=0 then a.fused=nil end
    end
    if a.prize then
        a.prize.time=a.prize.time-dt
        if a.prize.time<=0 then a.prize=nil end
    end
    local stopped,remaining
    if a.game.spinning then stopped,remaining=a.reels:update(dt,a.audio) end
    if stopped then
        if a.game.marble then
            a.game:finish(a.pin.time+(dt-remaining),a.pinRng:random(1,2147483646))
        else
            a.game:finish()
        end
        a.hittime=0
        if a.game.voyage then
            local res=a.game.result
            a.matched=res.mask
            if a.game.marble then
                a.audio:play(res.kind=='triple' and 'win' or 'chime')
            elseif res.kind=='triple' or a.game.score>=a.game.target then
                a.fx:burst(res.kind=='triple')
                a.audio:play(res.kind=='triple' and 'jackpot' or 'win')
            elseif res.kind=='pair' or next(res.active) then
                a.audio:play('win')
            end
        elseif a.game.lastWin>0 then
            local _,mask=Game.evaluate(a.game.symbols)
            a.matched=mask
            local triple=a.game.lastMultiplier>Game.pairPayout
            a.fx:burst(triple)
            a.audio:play(triple and "jackpot" or "win")
        else
            a.audio:play("lose")
        end
    end
    -- Process the first spawn in the same update as the last reel stop.
    if a.game.marble then PinUI.update(a,dt,remaining) end
    if inTurn and a.game.phase=='won' then Progress.complete(a.progress,a.game) end
    a.display=a.display+((a.game.balance or a.game.score)-a.display)*(1-math.exp(-12*dt))
    if inTurn and a.game.voyage and a.game.phase=='ready' and Auto.hold(a.game) then
        a.audio:play('lock')
    end
    if a.hittime>0.8 then showOutcome() end
end

local function background()
    g.setShader(ocean)
    ocean:send("time",a.time)
    g.setColor(1,1,1)
    g.draw(dot,0,0,0,640,360)
    g.setShader()
    for i=1,23 do
        local x=math.floor((i*183.47+3*math.sin(i+a.time*0.57))%640)
        local y=math.floor((i*113.33-a.time*2.0)%360)
        local u=math.sin(i*31+a.time*1.7)
        if i%4==0 then P.spark("a9ffea",x,y,2,0.3+u*0.19)
        else P.rect("c6fff0",x,y,2,2,0.26+u*0.15) end
    end
end

local function playfield()
    local pull=0
    if a.game.spinning then
        local elapsed=a.reels.elapsed
        pull=math.sin(math.min(1,elapsed/0.43)*math.pi)^2
    end
    if a.game.marble then
        PinUI.draw(a,sprites,pull,VoyageUI.icons,VoyageUI.islands)
        return
    end
    local win=a.game.lastWin>0 and a.hittime<1.5 and (not a.game.voyage or a.game.result.kind~='miss')
    Cabinet.draw(a.time,pull,a.hover=="lever",win)
    a.reels:draw(sprites,a.matched,a.time,a.hittime,a.game.result)
    Cabinet.pointers(a.time,win)
    if a.game.voyage then VoyageUI.deck(a,sprites) else UI.deck(a) end
    a.fx:draw(a)
    if a.game.voyage then VoyageUI.foreground(a,sprites) end
end

function love.draw()
    Display.begin()
    if a.page=='title' or setupPage[a.page] or a.page=='options' or a.page=='leave' then
        Title.draw(a)
    else
        background()
        if not a.game.marble then Sign.draw(a.time) end
        playfield()
    end
    if a.game.voyage and (setupPage[a.page] or a.page=='main' or a.page=='collection' or rewardPage[a.page] or a.page=='end' or a.page=='receipt') then
        if a.prize and a.page=='main' and not a.game.marble then UI.notice(a,VoyageUI.icons) end
        VoyageUI.popup(a,sprites)
    elseif a.game.marble and a.page=='table' then PinUI.rules(a.game)
    elseif a.page=='report' then PinUI.report(a.record,VoyageUI.icons)
    elseif a.page~='title' then
        Display.dialog()
        UI.popup(a,sprites)
    end
    Display.present(shader,a.crt)
end
