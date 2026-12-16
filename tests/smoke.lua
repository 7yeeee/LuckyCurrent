-- Run under LÖVE with --test. Optionally pass a directory for PNG captures.
return function(a,dir)
    require('tests.game_spec')
    require('tests.relics_spec')
    require('tests.voyage_spec')
    require('tests.cores_spec')()
    require('tests.fixed_core_spec')
    require('tests.advanced_core_spec')
    require('tests.progress_spec')
    require('tests.pegboard_spec')
    require('tests.sweep_spec')
    require('tests.board_items_spec')
    require('tests.board_rules_spec')
    require('tests.arcade_items_spec')
    require('tests.arcade_demo_spec')
    require('tests.surprise_board_spec')
    require('tests.chance_spec')
    require('tests.fusion_spec')
    require('tests.color_match_spec')
    require('tests.supply_spec')
    require('tests.strategy_spec')
    require('tests.table_spec')
    local Board=require('src.pegboard')
    local function rail(time)
        local x,dir=Board.track(time)
        assert(math.abs(a.pin.time-time)<1e-8 and math.abs(a.pin.x-x)<1e-6)
        if math.abs(time%2-1)>1e-8 then assert(a.pin.dir==dir) end
    end
    require('tests.marble_spec')
    require('tests.auto_drop_spec')
    require('tests.auto_voyage_spec')
    require('tests.playback_spec')
    local L=require('src.locale')
    local P=require('src.pixel')
    local utf8=require('utf8')
    local function assertEnglish(t)
        if not L.en() or t=='中文' then return end
        assert(P.font:hasGlyphs(tostring(t)),'Missing glyph on '..a.page..' / '..t)
        for _,code in utf8.codes(tostring(t)) do
            assert(code<0x4e00 or code>0x9fff,'Untranslated text on '..a.page..' / '..t)
        end
    end
    require('tests.locale_spec')(a.storage,assertEnglish)
    P.checkText=assertEnglish
    if os.getenv('RELLROLL_TEST_LANGUAGE')=='en' then L.toggle(a.storage) end
    local english=L.en()
    local g=love.graphics
    local game=a.game
    local function step(n)
        for i=1,n do love.update(1/60) end
    end
    local function key(k) love.keypressed(k,nil,false) end
    local function settle()
        local frames=0
        while game.spinning or game.phase=='drop' do
            step(1)
            frames=frames+1
            assert(frames<1600)
        end
        step(53)
    end
    local function click(x,y,presses)
        local w,h=g.getDimensions()
        -- Menu popups keep their own coordinates on the portrait canvas.
        local title=a.page=='title'
        local portrait=title or a.page=='options' or a.page=='leave'
        local k=portrait and math.min(w/360,h/480) or math.min(w/640,h/360)
        local cx,cy=title and 180 or 320,title and 240 or 180
        x,y=(x-cx)*k+w/2,(y-cy)*k+h/2
        love.mousepressed(x,y,1,false,presses or 1)
        love.mousereleased(x,y,1,false,presses or 1)
    end
    local function draw(name)
        a.hover=nil
        love.draw()
        if name and (dir or name=='resized') then
            g.captureScreenshot(function(data)
                if name=='resized' then
                    -- Check the cream paper beside the cherry. A lost reel
                    -- texture after a mode change would expose the dark sea.
                    local w,h=data:getDimensions()
                    local scale=math.min(w/640,h/360)
                    local red,green=data:getPixel(math.floor(w/2-162*scale),math.floor(h/2-30*scale))
                    assert(red>0.7 and green>0.6,'reel texture missing after resize')
                end
                if not dir then return end
                local file=assert(io.open(dir..'/'..name..'.png','wb'))
                file:write(data:encode('png'):getString())
                file:close()
            end)
        end
        g.present()
    end
    local function result(...)
        local row,k={...},0
        game.rng=function()
            k=k+1
            return row[k]
        end
    end
    step(32)
    assert(a.page=='title' and not game.gear and game.spins==0 and a.speed==1)
    local menuW,menuH=g.getDimensions()
    assert(math.abs(menuW-menuH*.75)<=1,'expected a 3:4 title window')
    if love.system.getOS()=='Windows' then
        local left,top,display=love.window.getPosition()
        local dw,dh=love.window.getDesktopDimensions(display)
        assert(left<dw and top<dh and left+menuW>0 and top+menuH>0,'title was not revealed after loading')
    end
    draw('arcade')
    key('down')
    assert(a.focus=='settings')
    key('right')
    assert(a.focus=='quit')
    key('up')
    assert(a.focus=='begin')
    a.focus=nil
    key('f11')
    assert(love.window.getFullscreen())
    draw('portraitWide')
    click(132,384)
    assert(a.page=='starter' and love.window.getFullscreen())
    click(320,180,2)
    assert(a.page=='starter' and not a.starter,'double-click selected starter')
    draw()
    key('escape')
    assert(a.page=='title' and love.window.getFullscreen())
    key('f11')
    assert(not love.window.getFullscreen() and g.getWidth()==menuW and g.getHeight()==menuH)
    step(123)
    draw('demoLever')
    step(62)
    draw('demoDrums')
    step(113)
    draw('demoPairs')
    step(94)
    assert(game.spins==0 and a.page=='title' and not game.gear and game.phase=='outfit')
    click(77,438)
    assert(a.page=='options' and g.getWidth()==menuW and g.getHeight()==menuH)
    click(382,68)
    assert(L.en()~=english and a.game==game and a.page=='options')
    L.load(a.storage)
    assert(L.en()~=english)
    draw('switchedLanguage')
    key('l')
    assert(L.en()==english)
    local prefs=require('src.preferences')
    assert(prefs.read({read=function()return '9' end})==1)
    assert(not prefs.set(a,3))
    key('4')
    assert(a.speed==4 and prefs.read(a.storage)==4)
    click(354,105)
    key('3')
    assert(a.speed==2 and prefs.read(a.storage)==2)
    draw('titleSettings')
    click(319,278)
    assert(a.page=='title')
    key('space')
    assert(a.page=='starter' and not game.gear)
    local playW,playH=g.getDimensions()
    assert(playW>playH,'expected landscape from the starter page onward')
    assert(game.dealt and #game.starters==3)
    local offered=game.starters
    -- Exercise both halves of the starter pool without rerolling on Back.
    game.starters={'dicecup','sextant','parrot'}
    draw('chanceStarter')
    game.starters=offered
    draw('starter')
    key('escape')
    assert(a.page=='title' and not a.resume and game.starters==offered)
    assert(g.getWidth()==menuW and g.getHeight()==menuH)
    click(292,400)
    assert(a.page=='starter' and not game.gear and game.spins==0)
    key('escape')
    click(132,384)
    click(320,320)
    key('down')
    key('return')
    assert(a.page=='options' and a.speed==2)
    click(300,104)
    assert(a.speed==1)
    key('escape')
    key('return')
    -- A new profile picks only gear. A loss, restart or rules switch must
    -- not grant access to the Core choice before a full six-island clear.
    assert(a.page=='starter' and a.progress.unlocked==0 and game.unlocked==0)
    game.starters={'sail','helm','diver'}
    draw('firstGear')
    click(320,171)
    assert(a.page=='main' and game.core=='standard' and game.gear=='helm')
    assert(game.selected and game.used==2 and #game.strips==3 and game.spins==0)
    draw('firstMachine')
    click(76,119)
    assert(a.page=='collection' and a.book==require('src.loadout').coreTab)
    draw('lockedCores')
    key('escape')
    key('p')
    draw('standardRules')
    key('escape')
    local function switchRules()
        key('escape')
        key('t')
        assert(a.page=='confirm')
        key('return')
        game=a.game
        assert(a.page=='starter' and game.unlocked==0 and not game.gear)
        game.starters={'sail','helm','diver'}
        game.rng,game.lootRng=function() return 1 end,function() return 1 end
    end
    switchRules()
    key('kp3')
    assert(a.page=='main' and not game.marble and game.core=='standard' and game.gear=='diver')
    draw('standardDirect')
    game.target=1e9
    for turn=1,game.maxSpins do
        key('space')
        settle()
    end
    assert(a.page=='end' and game.phase=='lost' and a.progress.unlocked==0)
    key('return')
    key('1')
    assert(a.page=='main' and game.core=='standard' and game.spins==0)
    switchRules()
    key('1')
    assert(a.page=='main' and game.marble and game.core=='standard')
    for win,core in ipairs({'standard','quad','grid'}) do
        for island=1,6 do
            assert(a.page=='main' and game.stage==island and game.core==core)
            game.target=1
            key('space')
            settle()
            if island<6 then
                assert(a.page=='reward' and game.unlocked==win-1 and a.progress.unlocked==win-1)
                if win==1 and island==1 then
                    key('v')
                    draw('standardReceipt')
                    key('escape')
                end
                key('1')
                if a.page=='dock' or a.page=='fusion' then key('1') end
            end
        end
        local id=({'quad','grid','lock'})[win]
        assert(game.award==id and a.progress.fresh==id and a.page=='end' and game.phase=='won')
        assert(require('src.progress').load(a.storage).unlocked==win)
        draw(({'firstUnlock','secondUnlock','thirdUnlock'})[win])
        key('return')
        assert(a.page=='starter' and game.unlocked==win)
        if win<3 then
            key('1')
            assert(a.page=='core' and not game.selected)
            key(tostring(win+1))
            click(147,183)
            assert(a.page=='core' and not game.gear and game.spins==0)
            draw(win==1 and 'oneCore' or 'twoCores')
            click(win==1 and 320 or 406,183)
            assert(a.page=='main' and game.core==id and game.selected and game.spins==0)
            assert(not a.progress.fresh)
        end
    end
    assert(a.page=='starter')
    game.starters={'sail','helm','diver'}
    click(320,171)
    assert(a.page=='core' and not game.gear and a.starter==2)
    assert(game.unlocked==3 and a.progress.unlocked==3)
    key('4')
    key('kp5')
    key('6')
    assert(a.page=='core' and not game.selected)
    draw('selectCore')
    key('escape')
    assert(a.page=='starter' and not a.starter)
    key('2')
    step(94)
    key('space')
    assert(a.page=='core' and not game.gear and not game.spinning)
    game.lootRng=function(n) return n end
    click(320,177)
    assert(game.core=='grid')
    assert(game.voyage and game.marble and game.stage==1 and game.gear=='helm' and game.used==2)
    assert(a.page=='main' and game.phase=='ready' and game.edits==0)
    key('p')
    draw('pinrules')
    click(320,315)
    key('i')
    key('6')
    assert(a.page=='collection' and a.book==6)
    draw('arcadeItems')
    click(317,70)
    assert(a.book==11)
    draw('machines')
    for i,tab in ipairs({12,13,16,17,18,19,21}) do
        local pos=8+i
        click(72+35*(pos-1),71)
        assert(a.book==tab)
        draw('chanceTab'..tab)
    end
    click(400,39)
    click(90,70)
    assert(a.page=='collection' and a.book==require('src.loadout').coreTab)
    draw('autoCores')
    click(168,70)
    assert(a.book==0)
    draw('allStarters')
    for pos,tab in ipairs({14,15,20}) do
        click(416+(pos-1)*66,70)
        assert(a.book==tab)
        draw('chanceTab'..tab)
    end
    key('escape')

    -- Check an actual new card offer and a manual pick, not just the gallery.
    game.target=1
    game.lootRng=function(n) return n==33 and 7 or n==9 and 6 or n end
    a.pinRng:setSeed(3257)
    local sevens={6,6,6}
    for i in pairs(game.modified) do
        for pos,id in ipairs(game.strips[i]) do if id==6 then sevens[i]=pos break end end
    end
    for spin=1,game.maxSpins do
        result(unpack(sevens))
        key('space')
        for frame=1,1400 do
            step(1)
            if a.page=='reward' or (game.phase=='ready' and a.hittime>0.9) then break end
        end
        if a.page=='reward' then break end
    end
    assert(a.page=='reward' and game.offers[1]=='ufo' and game.offers[3]=='split')
    draw('arcadeChoice')
    local deal=0
    game.lootRng=function(n)
        deal=deal+1
        return ({1,3,1,3,1,4})[deal] or n
    end
    click(493,180)
    assert(a.page=='fusion' and game.stage==1 and game.items[1]=='split')
    assert(table.concat(game.fusion)=='000000' and not game.plan.board.split)
    click(493,180,2) -- second half of a double-click cannot choose a fusion
    assert(a.page=='fusion' and not a.fused)
    draw('firstFusion')
    local selected=game.offers[3]
    key('kp3')
    assert(game.stage==2 and game.items[1]=='split' and game.plan.board.split)
    assert(game.fusion[selected.from]==selected.to and game.fusion[1]==0)
    assert(a.fused.from==selected.from and a.previous.fusion[selected.from]==0)
    a.hover='bond3'
    love.draw()
    a.hover='orb6'
    love.draw()
    draw('fusedPair')

    -- Simulate a mid-island draft. The first dealt direction is red to blue.
    local roll=0
    game.lootRng=function(n)
        roll=roll+1
        return ({5,4,2,1,1,3})[roll] or n
    end
    game.rng=function() return 1 end
    for pull=1,2 do
        key('space')
        for _=1,1600 do
            step(1)
            if a.page=='fusion' or (game.phase=='ready' and a.hittime>.9) then break end
        end
        if a.page=='fusion' then break end
    end
    assert(a.page=='fusion' and game.mid and game.offers[1].from==6 and game.offers[1].to==4)
    local bank,turns,railTime=game.score,game.spins,a.pin.time
    draw('midFusion')
    key('v')
    assert(a.page=='receipt' and a.record.fusion[6]==0)
    key('escape')
    click(147,304)
    assert(a.page=='main' and game.phase=='ready' and game.stage==2 and game.fusion[6]==4)
    assert(game.score==bank and game.spins==turns and a.pin.time==railTime)
    key('v')
    assert(a.page=='receipt' and a.record.fusion[6]==0)
    key('escape')
    draw('dualReady')
    local picks={6,4,4}
    for i,id in ipairs(picks) do
        if game.modified[i] then
            for pos,v in ipairs(game.strips[i]) do if v==id then picks[i]=pos break end end
        end
    end
    result(unpack(picks))
    key('space')
    for _=1,180 do if game.phase=='drop' then break end step(1) end
    assert(game.result.lines[2].kind=='triple' and game.result.lines[2].fusionHit)
    step(31)
    draw('dualHit')
    for _=1,1500 do if game.phase~='drop' then break end step(1) end
    key('v')
    key('right')
    draw('dualReceipt')
    key('escape')

    -- Drive a real volley through the new launch, impact and pocket hooks.
    a.fused=nil
    game.fusion={2,0,0,0,0,4}
    game.items={'split','spring','flare','lantern','rainbowrail','fork','nova','mirrorboard'}
    game.modules={'clock','lens'}
    game:enter(6)
    game.target=16000
    game.rng=function() return 1 end
    a.pinRng:setSeed(1555)
    local V=require('src.pin_ui')
    local gallery=require('src.loadout')
    local catalog=require('src.catalog')
    -- Exercise the complete inventory plus the installed core. Each
    -- route must lead to its actual category, including double-digit tabs.
    local cards={
        {76,119,'coreInfo',gallery.coreTab},{34,176,'gear',0},
        {76,176,'module1',catalog.info.clock.group},{118,176,'module2',catalog.info.lens.group},
        {28,238,'item1',11},{60,238,'item2',11},{92,238,'item3',11},{124,238,'item4',11},
        {28,278,'item5',11},{60,278,'item6',18},{92,278,'item7',18},{124,278,'item8',18}
    }
    for _,slot in ipairs(cards) do
        local x,y,id,tab=unpack(slot)
        assert(V.hit(a,x,y)==id)
        a.hover=id
        love.draw()
        click(x,y)
        assert(a.page=='collection' and a.book==tab)
        key('escape')
        assert(a.page=='main' and game.spins==0)
    end
    assert(V.hit(a,320,52):match('^orb') and not V.hit(a,320,200))
    assert(V.hit(a,29,330)=='bond1')
    click(29,330)
    assert(a.page=='table')
    draw('fusionBook')
    key('escape')
    assert(V.hit(a,563,142)=='lever' and V.hit(a,563,194)=='lever')
    assert(V.hit(a,563,280)=='spin' and not V.hit(a,563,314))
    assert(V.hit(a,552,18)=='collection' and V.hit(a,590,18)=='sound')
    draw('stacked')
    click(563,194)
    assert(game.spins==1 and game.spinning and not V.hit(a,563,142))
    click(563,280)
    click(563,194)
    assert(game.spins==1)
    for frame=1,150 do
        if game.phase=='drop' then break end
        step(1)
    end
    assert(game.phase=='drop' and game.batch[2].copy)
    step(21)
    assert(game.drop.lamp and game.drop.triggers.split)
    assert(not V.hit(a,563,142) and not V.hit(a,563,280))
    click(563,142)
    click(563,280)
    assert(game.spins==1 and game.phase=='drop')
    draw('arcadePins')
    local fireworks=false
    for frame=1,1400 do
        if game.phase~='drop' then break end
        step(1)
        if not fireworks and game.drop.triggers.flare then
            fireworks=true
            step(5)
            draw('arcadeFlare')
        end
    end
    assert(fireworks)
    assert(game.phase=='ready' and game.drop.landed==#game.batch)
    key('b')
    assert(a.page=='report')
    draw('arcadeReport')
    key('escape')
    click(585,76)
    assert(a.page=='receipt' and a.line==1)
    draw('splitReceipt')
    key('escape')

    -- Fixed loadout, real ball physics, receipt and reward draw.
    game.gear,game.seed='dicecup',608
    game.items={'potluck','bullseye','meteor','firefly'}
    game.modules={'token','cannon'}
    game.fusion={0,0,0,0,0,4}
    game:enter(5)
    game.lootRng=function(n) return n end
    a.pinRng:setSeed(1555)
    local function jackpot()
        for i=1,3 do
            if game.modified[i] then
                for pos,id in ipairs(game.strips[i]) do if id==6 then sevens[i]=pos break end end
            end
        end
        result(unpack(sevens))
        key('space')
    end
    jackpot()
    for _=1,180 do
        if game.phase=='drop' then break end
        step(1)
    end
    step(28)
    assert(game.phase=='drop' and game.result.active.dicecup and game.result.active.cannon)
    draw('luckyBoard')
    for _=1,1500 do
        if game.phase~='drop' then break end
        step(1)
    end
    key('b')
    assert(a.page=='report')
    draw('luckyReport')
    key('escape')
    key('v')
    assert(a.page=='receipt')
    if not game.result.lines[1].active.cannon then key('right') end
    if not game.result.lines[a.line].active.cannon then key('right') end
    assert(game.result.lines[a.line].active.cannon)
    draw('luckyReceipt')
    key('escape')
    for _=1,6000 do
        if a.page=='reward' then
            if not game.mid then break end
            draw('midItem')
            key('1')
            assert(a.page=='main' and game.stage==5 and game.spins>0 and #game.items==5)
        end
        if game.phase=='ready' then jackpot() end
        step(1)
    end
    assert(a.page=='reward' and not game.mid)
    local item=game.offers[3]
    draw('chanceChoice')
    key('3')
    assert(game.phase=='fusion' and a.page=='fusion' and game.stage==5)
    assert(game.items[#game.items]==item and table.concat(game.fusion)=='000004')
    local rule=game.offers[2]
    draw('chanceFusion')
    click(320,304)
    assert(game.stage==6 and game.plan.board[item] and a.page=='main')
    assert(game.fusion[rule.from]==rule.to and a.fused.from==rule.from)

    -- A full budget turns the last supply into a temporary board device.
    game.rng=function() return 1 end
    for shot=1,2 do
        key('space')
        for frame=1,1600 do
            step(1)
            if a.page=='trial' or (game.phase=='ready' and a.hittime>.9) then break end
        end
    end
    assert(game.phase=='trial' and a.page=='trial' and game.mid and not game.trial)
    local loan=game.offers[1]
    local owned=#game.items
    key('s')
    click(147,180,2)
    assert(a.page=='trial' and not game.trial)
    draw('trial22')
    key('1')
    assert(a.page=='main' and game.trial==loan and game.plan.board[loan] and #game.items==owned)
    assert(a.previous.trial==nil)
    assert(V.hit(a,78,206)=='trialInfo')
    click(78,206)
    assert(a.book==catalog.info[loan].group)
    draw('trialBook22')
    key('escape')
    draw('loan22')
    key('space')
    for _=1,1600 do
        step(1)
        if game.phase=='ready' then break end
    end
    assert(game.phase=='ready' and game.drop.sim.rules[loan])
    key('b')
    assert(a.page=='report' and a.record.trial==loan)
    draw('trialReport22')
    key('escape')

    -- A skipped draft must not consume the slot or replay the same offer.
    game.fusion={0,0,0,0,0,4}
    game:enter(5)
    game.target=1
    key('space')
    for frame=1,1600 do
        step(1)
        if a.page=='reward' then break end
    end
    assert(a.page=='reward' and not game.mid and not game.trial)
    key('2')
    assert(a.page=='fusion' and not game.mid)
    click(480,344)
    assert(a.page=='main' and game.stage==6 and not a.fused)
    assert(table.concat(game.fusion)=='000004' and game.supply=='fusion')
    game.rng=function() return 1 end
    game.target=1e8
    for pull=1,2 do
        key('space')
        for frame=1,1600 do
            step(1)
            if a.page=='fusion' or (game.phase=='ready' and a.hittime>.9) then break end
        end
    end
    assert(a.page=='fusion' and game.mid)
    draw('lastFusion22')
    local lastScore=game.score
    key('s')
    assert(a.page=='main' and not game.mid and game.score==lastScore and not a.fused)
    assert(table.concat(game.fusion)=='000004' and not game.supply and not game.trial)

    -- A known four-reel run: one physical seven is now at stop four.
    game.lootRng=function() return 1 end
    key('r')
    key('return')
    assert(a.page=='starter' and not game.gear)
    key('1')
    assert(a.page=='core' and a.starter==1)
    key('1')
    assert(game.core=='quad' and game.gear=='sail' and game.strips[1][4]==6)
    a.pinRng:setSeed(1681)
    step(24)
    rail(0.4)
    for _,k in ipairs({'1','2','3','4','g','z','t','left','right'}) do key(k) end
    click(206,43)
    assert(a.page=='table')
    key('escape')
    assert(a.page=='main' and game.phase=='ready' and not next(game.locked))
    draw('autoReady')
    result(4,6,6,6)
    click(563,142)
    assert(game.spinning)
    step(13)
    draw('leverDown')
    step(11)
    rail(0.8)
    draw('pull')
    step(98)
    local release=0.4+2.03
    rail(0.4+122/60)
    assert(game.phase=='drop' and game.drop.launched==1)
    assert(math.abs(game.drop.sim.startTime-release)<1e-8)
    assert(math.abs(game.drop.records[1].originX-Board.track(release))<1e-6)
    assert(a.page=='main' and #game.batch==8 and game.score==0)
    draw('sevenLink')
    step(35)
    local pauseAt=0.4+157/60
    rail(pauseAt)
    for i=1,3 do
        local x=Board.track(release+(i-1)*game.drop.sim.interval/240)
        assert(math.abs(game.drop.records[i].originX-x)<1e-6)
    end
    click(511,18)
    assert(a.page=='table')
    local tick=game.drop.sim.tick
    step(12)
    rail(pauseAt)
    assert(tick==game.drop.sim.tick)
    key('p')
    key('escape')
    assert(a.page=='settings')
    local savedSpeed,savedScore,state=a.speed,game.score,a.pinRng:getState()
    click(385,119)
    assert(L.en()~=english)
    draw('switchedPaused')
    key('l')
    assert(L.en()==english and a.speed==savedSpeed and a.game==game and game.score==savedScore)
    assert(game.drop.sim.tick==tick and a.pinRng:getState()==state)
    draw('autoSettings')
    click(320,307)
    assert(a.page=='title' and a.resume)
    assert(g.getWidth()==menuW and g.getHeight()==menuH)
    draw('resume')
    local pinState=a.pinRng:getState()
    step(420)
    rail(pauseAt)
    assert(game.drop.sim.tick==tick and a.pinRng:getState()==pinState)
    click(292,400)
    assert(a.page=='main' and game.phase=='drop' and game.drop.sim.tick==tick)
    assert(g.getWidth()==playW and g.getHeight()==playH)
    key('escape')
    click(320,307)
    assert(a.page=='title' and a.resume)
    click(188,438)
    assert(a.page=='leave' and g.getWidth()==menuW and g.getHeight()==menuH)
    draw('quitCheck')
    click(260,209)
    assert(a.page=='title' and a.resume)
    click(77,438)
    click(415,106)
    assert(a.speed==4)
    key('escape')
    click(132,384)
    assert(a.page=='main' and game.phase=='drop' and game.drop.sim.tick==tick)
    key('escape')
    key('1')
    assert(a.speed==1)
    step(15)
    rail(pauseAt)
    assert(tick==game.drop.sim.tick)
    key('escape')
    key('space')
    click(561,282)
    key('right')
    step(18)
    rail(pauseAt+18/60)
    assert(game.spins==1 and game.phase=='drop')
    draw('autoDrop')
    key('escape')
    key('kp4')
    key('escape')
    step(3)
    rail(pauseAt+30/60)
    draw('fastDrop')
    local picks={3,1,2,3,2}
    for stage=1,6 do
        if stage>1 then
            game.target=1
            game.rng=function() return 1 end
            if stage==2 then click(562,280) else key('space') end
            assert(game.spinning and not a.prize and not a.previous and not a.record)
        end
        settle()
        assert(game.drop.landed==#game.batch and game.score==game.drop.total)
        if stage<6 then
            assert(a.page=='reward' and game.phase=='reward' and #game.offers==3)
            local choice=picks[stage]
            local id=game.offers[choice]
            assert(require('src.catalog').info[game.offers[3]].kind=='board')
            if stage==1 then
                draw('chooseItem')
                key('x')
                key('escape')
                key('space')
                click(50,24)
                step(134)
                assert(a.page=='reward' and game.offers[3]==id and #game.items==0)
                key('b')
                assert(a.page=='report')
                draw('autoScore')
                key('b')
                key('i')
                assert(a.page=='collection')
                key('escape')
                assert(a.page=='reward')
            end
            local time=a.pin.time
            if stage==1 or stage==3 then click(147+(choice-1)*173,183)
            else key(tostring(choice)) end
            if stage==2 or stage==4 then
                local expected='dock'
                local count=#game.modules
                assert(a.page==expected and game.phase==expected and game.stage==stage)
                assert(game.items[stage]==id and not game.spinning)
                assert(#game.offers==3)
                local pick=stage==2 and 2 or 3
                local selected=game.offers[pick]
                key('space')
                key('escape')
                key('return')
                click(53,190)
                step(101)
                assert(a.page==expected and #game.modules==count and game.core=='quad')
                assert(game.offers[pick]==selected)
                draw('equipment'..stage)
                key('b')
                assert(a.page=='report' and #a.record.items==stage-1)
                key('escape')
                assert(a.page==expected)
                if stage==2 then click(320,183)
                else key('3') end
                assert(a.prize.id==selected and #a.previous.items==stage-1)
                assert(game.modules[count+1]==selected)
            elseif stage<5 then
                local before=table.concat(game.fusion)
                assert(a.page=='fusion' and game.phase=='fusion' and game.stage==stage)
                assert(game.items[stage]==id and #game.offers==3)
                local link=game.offers[1]
                assert(a.previous and #a.previous.items==stage-1 and not game.spinning)
                key('space')
                key('escape')
                key('return')
                click(50,24)
                love.keypressed('1',nil,true)
                step(97)
                assert(a.page=='fusion' and table.concat(game.fusion)==before)
                for _,k in ipairs({'b','v','i'}) do
                    key(k)
                    assert(a.page==({b='report',v='receipt',i='collection'})[k])
                    if k~='i' then assert(a.record==a.previous and #a.record.items==stage-1) end
                    draw()
                    key('escape')
                    assert(a.page=='fusion' and table.concat(game.fusion)==before)
                end
                draw('chooseFusion'..stage)
                if stage==1 then click(147,180)
                else key('1') end
                assert(game.fusion[link.from]==link.to and a.fused.from==link.from and not a.prize)
            end
            assert(a.page=='main' and game.phase=='ready' and game.stage==stage+1)
            assert(game.items[stage]==id and #game.items==stage and #game.modules==math.floor(stage/2))
            assert(game.used==#game.changes and game.edits==0)
            rail(time)
            if stage==1 then
                assert(game.plan.board.portal and game.changes[1].amount==-1)
                draw('autoNext')
                click(563,338)
                assert(a.page=='report' and a.record.drop.total==game.history[1])
                key('escape')
                key('v')
                assert(a.page=='receipt')
                key('right')
                draw('lastReceipt')
                key('escape')
            elseif stage==2 then
                assert(a.prize.id==game.modules[1])
                draw('autoModule')
            elseif stage==3 then
                assert(game.core=='quad' and game.layout.rows==1 and not a.prize)
                assert(game.target==require('src.marbles').targets('quad')[4])
                draw('fixedCore')
            end
        end
    end
    assert(game.phase=='won' and a.page=='end' and #game.history==6)
    assert(table.concat(game.fusion)=='210000')
    assert(game.award=='cross' and game.unlocked==4 and a.progress.unlocked==4)
    assert(require('src.progress').load(a.storage).unlocked==4)
    draw('autoWon')
    key('space')
    assert(a.page=='starter' and not game.gear and a.speed==4)
    key('kp3')
    assert(a.page=='core')
    key('5')
    assert(a.page=='core')
    draw('fourCores')
    key('kp3')
    assert(game.gear=='diver' and game.core=='lock')
    assert(table.concat(game.fusion)=='000000' and not a.fused)
    assert(a.page=='main' and not a.previous and #game.items==0 and not game.spinning)
    game.target=1e8
    for i=1,6 do
        key('space')
        settle()
        if i==2 then
            assert(a.page=='reward' and game.mid and game.spins==2)
            key('1')
            assert(game.spins==2 and game.phase=='ready' and #game.items==1)
        end
        if i==1 then
            assert(next(game.locked))
            draw('autoHeld')
        end
    end
    assert(game.phase=='lost' and a.page=='end')
    assert(a.progress.unlocked==4 and not game.award)
    draw('autoLost')
    click(457,62)
    assert(a.page=='title' and not a.resume)
    key('space')
    assert(a.page=='starter')
    key('2')
    key('1')
    assert(a.page=='main' and game.spins==0 and game.gear)
    click(621,18)
    assert(a.page=='settings')
    key('t')
    assert(a.page=='confirm')
    key('escape')
    assert(a.page=='settings')
    click(320,285)
    key('return')
    game=a.game
    assert(a.page=='starter' and not game.gear)
    local directGear=game.starters[3]
    click(493,167)
    click(147,180)
    assert(a.page=='main' and game.voyage and not game.marble and game.gear==directGear)
    draw('directAuto')
    game.target=1
    click(378,277)
    settle()
    assert(a.page=='reward')
    draw('directPick')
    key('kp2')
    assert(game.stage==2 and #game.items==1 and a.page=='main')
    key('b')
    assert(a.page=='receipt')
    draw()
    key('escape')
    key('escape')
    click(378,249)
    key('return')
    game=a.game
    assert(not game.voyage)
    print('OK: stacked cabinet, core, all gear and item slots, lever head, shaft, button and input blocking')
    print('OK: independent item and fusion pages, mouse and keyboard, double-click guard, history, mid-stage supply')
    print('OK: title, speed settings, pause/resume, all starters, one pull, three item choices, separate gear and core picks, six stages, defeat and mode switch')
    draw('idle')
    click(44,28)
    assert(a.page=='table')
    draw('paytable')
    key('space')
    assert(game.round==0)
    key('escape')
    click(611,26)
    assert(a.page=='settings')
    draw('settings')
    click(375,165)
    assert(not a.crt)
    click(375,165)
    key('escape')
    key('m')
    assert(a.audio.muted)
    click(575,28)
    assert(not a.audio.muted)
    click(350,280)
    assert(game.bet==10)
    key('left')
    assert(game.bet==5)
    result(1,4,1)
    click(552,115)
    assert(game.spinning and game.balance==95)
    step(13)
    draw('moving')
    key('space')
    key('right')
    assert(game.round==1 and game.bet==5)
    step(110)
    assert(game.balance==105 and game.lastWin==10 and not game.spinning)
    assert(a.matched[1] and a.matched[3] and not a.matched[2])
    draw('pair')
    result(6,6,6)
    click(427,270)
    step(135)
    assert(game.balance==250 and game.lastWin==150)
    draw('jackpot')
    key('r')
    assert(a.page=='confirm')
    draw('reset')
    key('return')
    assert(game.round==0 and game.balance==100)
    game.balance=5
    result(2,3,5)
    key('space')
    step(150)
    assert(game.balance==0 and game.lastWin==0)
    draw('empty')
    key('space')
    assert(game.balance==100 and game.round==0)
    key('f11')
    assert(love.window.getFullscreen())
    draw()
    key('f11')
    assert(not love.window.getFullscreen())
    assert(love.window.updateMode(960,600))
    love.resize(g.getDimensions())
    click(354,280)
    assert(game.bet==10)
    step(20)
    draw('resized')
    key('escape')
    click(378,249)
    key('return')
    assert(a.game.voyage and a.game.stage==1)
    assert(a.page=='starter' and not a.game.gear)
    key('3')
    key('2')
    assert(a.page=='main' and not a.game.marble and a.game.gear)
    key('space')
    step(140)
    assert(a.game.score>=4 and a.game.spins==1)
    draw()

    -- Two direct clears unlock the remaining cores even after toggling
    -- between modes. Then play all three in the pin cabinet.
    local function restartAtCore()
        key('r')
        key('return')
        game=a.game
        assert(a.page=='starter')
        game.starters={'sail','helm','diver'}
        game.lootRng=function() return 1 end
        key('1')
        assert(a.page=='core')
    end
    restartAtCore()
    for index=4,6 do
        local id=require('src.cores').order[index]
        assert(game.unlocked==index and not game.marble)
        if index==4 then click(320,236)
        elseif index==5 then
            key('kp6')
            assert(a.page=='core')
            draw('fiveCores')
            key('kp5')
        else
            draw('sixCores')
            click(517,234)
        end
        assert(game.core==id and a.page=='main')
        game.rng=function() return 6 end
        for stage=1,(index==6 and 1 or 6) do
            game.target=index==6 and 1e8 or 1
            key('space')
            for tick=1,200 do
                step(1)
                if not game.spinning then break end
            end
            assert(game.result and game.result.lines)
            if stage==1 then draw(id..'Direct') end
            step(54)
            if index==6 then break end
            if stage<6 then
                assert(a.page=='reward')
                key('1')
                if a.page=='dock' then key('2') end
            end
        end
        if index<6 then
            assert(a.page=='end' and game.unlocked==index+1)
            assert(game.award==require('src.cores').order[index+1])
            draw(id..'Win')
            key('b')
            key('escape')
            assert(a.page=='end' and game.unlocked==index+1)
            key('space')
            key('1')
        end
    end
    key('escape')
    key('t')
    key('return')
    game=a.game
    assert(a.page=='starter' and game.marble and game.unlocked==6)
    for index=4,6 do
        if index>4 then restartAtCore() else key('1') end
        local id=require('src.cores').order[index]
        key(tostring(index))
        assert(game.core==id and game.phase=='ready')
        -- Choose a real stop on each edited strip with the same central symbol.
        local function stopsFor(v)
            local stops={}
            for i,strip in ipairs(game.strips) do
                stops[i]=v
                if game.modified[i] then
                    for j,s in ipairs(strip) do if s==v then stops[i]=j break end end
                end
            end
            result(unpack(stops))
        end
        stopsFor(6)
        if index==4 then
            click(76,119)
            draw('allCoresBook')
            key('escape')
        end
        key('space')
        for tick=1,200 do step(1) if game.phase=='drop' then break end end
        assert(game.phase=='drop' and #game.result.lines==(index==6 and 4 or 3))
        step(5)
        draw(id..'Pin')
        game.target=1e8 -- keep the test on this island to inspect all lines
        settle()
        key('v')
        for i=2,#game.result.lines do key('right') end
        assert(a.line==#game.result.lines)
        draw(id..'Receipt')
        key('escape')
    end
    assert(a.progress.unlocked==6 and require('src.progress').load(a.storage).unlocked==6)
    P.checkText=nil
    assert(L.en()==english)
    print('OK: language switch, persistence, cards and live HUD ('..(english and 'en' or 'zh')..')')
    print('OK: multi-run unlocks, 1/2/3/4/5/6 selectable cores, direct and pin cabinets, receipts')
    if dir then
        require('src.voyage_ui').exportCatalog(dir)
        local result=assert(io.open(dir..'/tests-passed.txt','w'))
        result:write('OK: main menu, gear, speeds 1/2/4, pin table, drops, Standard until first clear, 0/1/2/3/4/5/6 selectable cores, 87 items, 6 starters, 36 dock modules, two optional fusions and board trials, 300 simulations, 96 manual loadouts, 6 stages, classic and display\n')
        result:close()
    end
    print('OK: input, modal focus, reel sequence, win, loss, restart, fullscreen and resize')
end
