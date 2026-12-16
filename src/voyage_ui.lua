local P=require('src.pixel')
local UI=require('src.ui')
local R=require('src.relics')
local Loadout=require('src.loadout')
local Reels=require('src.reels')
local Cores=require('src.cores')
local Marbles=require('src.marbles')
local PinUI=require('src.pin_ui')
local Orbs=require('src.orb_ui')
local Fusion=require('src.fusion')
local L=require('src.locale')
local V={}
local t,r,b,d,q=P.text,P.rect,P.box,P.disc,P.poly
local ink,white,gold,mint,dim='10182c','fff8da','ffdc50','79efd2','a9cbd1'
local icons,islands
local function frame(x,y,w,h,c)
    b(ink,x-1,y-1,w+2,h+6,7)
    b('192c3d',x,y+3,w,h,6)
    b(c or '648a94',x,y,w,h,6)
    b(ink,x+2,y+2,w-4,h-4,5)
    b('264358',x+3,y+3,w-6,h-6,4)
end

function V.build()
    icons=require('src.relic_icons').build()
    for id,image in pairs(require('src.dock_icons').build()) do icons[id]=image end
    for id,image in pairs(require('src.trophy_icons').build()) do icons[id]=image end
    for id,image in pairs(require('src.extra_icons').build()) do icons[id]=image end
    for id,image in pairs(require('src.board_icons').build()) do icons[id]=image end
    for id,image in pairs(require('src.arcade_icons').build()) do icons[id]=image end
    for _,name in ipairs({'chance_icons','chance_board_icons','chance_gear_icons','legacy_icons','strategy_icons','table_icons'}) do
        for id,image in pairs(require('src.'..name).build()) do icons[id]=image end
    end
    for id,image in pairs(Loadout.build()) do icons[id]=image end
    for id in pairs(R.info) do assert(icons[id],'Missing icon: '..id) end
    islands=require('src.islands').build()
    V.icons,V.islands=icons,islands
end

function V.exportCatalog(dir)
    require('tools.export')(icons,dir)
end

function V.tabFor(a,id)
    if id=='trialInfo' and a.game.trial then return R.info[a.game.trial].group end
    if id=='coreInfo' then return Loadout.coreTab end
    if id=='gear' then return 0 end
    local slot=tonumber(id:match('^module(%d)$'))
    if slot then
        local mod=a.game.modules[slot]
        return mod and R.info[mod].group or R.info.hourglass.group
    end
    local n=tonumber(id:match('^item(%d)$'))
    local relic=n and a.game.items[n]
    return relic and R.info[relic].group or 1
end

local function contains(x,y,l,u,w,h)
    return x>=l and x<l+w and y>=u and y<u+h
end
local pullButton=UI.button('spin',253,255,251,44)
local choices={
    starter={title='选择起始装备',verb='选定',back='返回主菜单'},
    core={title='选择机芯',verb='开局',back='重选装备'},
    reward={title='挑选一件道具',verb='收下'},
    fusion={title='选择弹珠融合',verb='融合'},
    trial={title='本关道具试用',verb='试用'},
    dock={title='选择进阶装备',verb='装备'}
}
local choicesEN={
    starter={title='Starter Gear',verb='Pick',back='Main Menu'},
    core={title='Pick a Core',verb='Start',back='Change Gear'},
    reward={title='Pick an Item',verb='Take'},
    fusion={title='Pick a Fusion',verb='Fuse'},
    trial={title='Item Trial',verb='Try'},
    dock={title='Pro Gear',verb='Equip'}
}
local function choice(page)
    return L.en() and choicesEN[page] or choices[page]
end

-- Use large cards until a second row is needed.
local cardColumns=3
local function coreRect(i,count)
    local row=math.floor((i-1)/cardColumns)
    local n=math.min(cardColumns,count-row*cardColumns)
    return 229+196*((i-1)%cardColumns-(n-1)/2),76+112*row,182,105
end
local cardH,fusionH=204,244
local function offers(a)
    if a.page=='starter' then return a.game.starters end
    if a.page=='core' then return {unpack(Cores.order,1,a.game.unlocked)} end
    return a.game.offers
end
local function cardX(i,count)
    -- Use an even step for two cards so their centers stay on whole pixels.
    local step=count==2 and 172 or 173
    return 243+step*(i-(count+1)/2)
end
local function pickId(page,i)
    return (page=='starter' and 'startGear' or 'pick')..i
end

local function lineTab(lines,i)
    local step=math.floor(360/#lines)
    return 140+(i-1)*step,step-3
end

function V.hit(a,x,y)
    local game=a.game
    if a.page=='collection' then
        return Loadout.hit(a,x,y)
    elseif a.page=='receipt' then
        local lines=(a.record or game).result.lines
        for i in ipairs(lines or {}) do
            local left,w=lineTab(lines,i)
            if contains(x,y,left,57,w,32) then return 'line'..i end
        end
        if contains(x,y,477,28,28,24) or not contains(x,y,126,17,388,321) then return 'close' end
    elseif choices[a.page] then
        if a.page=='fusion' and contains(x,y,416,331,131,24) then return 'skipFusion' end
        local n=#offers(a)
        for i=1,n do
            if a.page=='core' and n>cardColumns then
                if contains(x,y,coreRect(i,n)) then return pickId(a.page,i) end
            elseif contains(x,y,cardX(i,n),81,154,a.page=='fusion' and fusionH or cardH) then
                return pickId(a.page,i)
            end
        end
        if choices[a.page].back and contains(x,y,251,304,138,30) then return 'back' end
    elseif a.page=='end' then
        if contains(x,y,430,51,55,24) then return 'home' end
        if contains(x,y,234,256,172,36) then return 'again' end
        if contains(x,y,244,295,152,18) then return game.marble and 'report' or 'receipt' end
    elseif a.page=='main' then
        if contains(x,y,9,248,97,57) then return 'gear' end
        if contains(x,y,10,305,96,42) then return x<58 and 'module1' or 'module2' end
        if not game.spinning then
            local btn=pullButton
            if contains(x,y,btn.x,btn.y,btn.w,btn.h) then return 'spin' end
            if (a.record or game.result) and contains(x,y,111,329,421,25) then return 'receipt' end
        end
        for i=1,5 do
            if contains(x,y,583,91+(i-1)*42,40,39) then return 'item'..i end
        end
        if contains(x,y,580,58,47,30) then return 'collection' end
        if contains(x,y,578,313,52,37) then return 'coreInfo' end
    end
end

local function voyage(a)
    local u=a.game
    frame(9,52,97,185,'618897')
    b('192e44',14,57,87,21,3)
    t(L('第 '..u.stage..' / 6 关','Stage '..u.stage..' / 6'),57,67,gold,1,ink)
    P.blit(islands[u.stage],57,109)
    t(L.island(u.stage),57,147,white,1,ink,false,86)
    local points=tostring(math.floor(a.display+0.5))
    t(points,57,171,gold,#points>6 and 1 or 2,'7e3831',true)
    b(ink,18,186,79,10,3)
    local w=math.floor(math.min(1,a.display/u.target)*75)
    if w>0 then
        b('21ae91',20,188,w,6,1)
        r('9cffe1',20,188,w,2)
    end
    t(L('目标 ','Goal ')..u.target,57,207,white,1,ink)
    -- Each chart marker represents one island.
    r('0e243b',22,223,71,2)
    for i=1,6 do
        local x=22+(i-1)*14
        d(ink,x,224,5)
        d(i==u.stage and gold or i<u.stage and mint or u.docks[i] and 'cf8b40' or '47687d',x,224,3)
        if i==u.stage then P.spark('fff8df',x,224,2) end
    end
end

local function equipment(a)
    local u=a.game
    local id=u.gear
    local info=R.info[id]
    local shining=u.result and u.result.active[id]
    local color=shining and gold or info.color
    frame(9,249,97,96,a.hover=='gear' and white or 'ac8751')
    t(L('装备  ','Gear  ')..(1+#u.modules)..'/3',57,261,gold,1,ink)
    b(shining and '754326' or ink,15,271,85,30,3)
    P.blit(icons[id],30,286,0.7)
    local name=L.name(info)
    local first,last=name:match('^(%S+) (.+)$')
    if first and P.font:getWidth(name)>51 then
        t(first,72,280,color,1,ink,false,51)
        t(last,72,292,color,1,ink,false,51)
    else
        t(name,72,286,color,1,ink,false,51)
    end
    if shining then P.spark(white,43,275,3) end
    for i=1,2 do
        local x=35+44*(i-1)
        local mod=u.modules[i]
        local active=mod and u.result and u.result.active[mod]
        local outline=a.hover=='module'..i and white or active and gold or mod and R.info[mod].color or '597487'
        b(outline,x-19,305,39,35,4)
        b(active and '674328' or ink,x-17,307,35,31,3)
        if mod then
            P.blit(icons[mod],x,322,1.2)
            if active then P.spark(white,x+13,310,3) end
        else
            b('7896a0',x-4,311,9,10,2)
            r(ink,x-2,313,5,6)
            b('a7c5c3',x-6,316,13,7,1)
            t(L(i*2 ..'关','St. '..(i*2)),x,331,dim)
        end
    end
    -- Direct mode keeps the current machine below the item rack.
    frame(578,313,52,37,a.hover=='coreInfo' and white or Cores.info[u.core].color)
    P.blit(icons[u.core],604,331,.8)
    frame(578,60,52,244)
    t(L('道具','Items'),604,75,a.hover=='collection' and gold or white,1,ink)
    for i=1,5 do
        local x,y=604,109+(i-1)*42
        local id=u.items[i]
        local hover=a.page=='main' and a.hover=='item'..i
        local shining=id and u.result and u.result.active[id]
        local border=hover and white or (shining and gold or id and R.info[id].color or '4c6b7b')
        b(border,x-19,y-19,38,38,4)
        b(shining and '61472d' or '112539',x-17,y-17,34,34,3)
        if id then
            P.blit(icons[id],x,y,1.25)
            if shining then P.spark(white,x+12,y-11,math.floor(3+math.sin(a.time*6))) end
        else
            r('305368',x-5,y-1,12,2)
            r('305368',x,y-6,2,12)
        end
    end
end

function V.tooltip(a)
    if a.page~='main' then return end
    if a.hover=='coreInfo' then
        local u=a.game
        local info=Cores.info[u.core]
        frame(390,247,180,92,info.color)
        t(L.name(info),480,263,info.color,1,ink,true)
        if u.core=='standard' then
            t(L('单行三轮，中排计分','3 reels, middle row scores'),480,284,white)
            t(L('首通六关解锁四轴机芯','First clear unlocks Quad'),480,300,gold)
        else
            for i=1,2 do t(Marbles.description(u,info,i),480,268+i*16,white,1,nil,false,166) end
        end
        t(L('点击查看机芯图鉴','Click to browse Cores'),480,322,mint)
        return
    end
    local slot=tonumber((a.hover or ''):match('^module(%d)$'))
    if slot then
        local id=a.game.modules[slot]
        local info=id and R.info[id]
        frame(112,247,180,92,info and info.color or gold)
        t(info and L.name(info) or L('进阶装备槽','Pro Gear Slot'),202,263,info and info.color or gold,1,ink)
        t(info and Marbles.description(a.game,info,1) or L('通过第 '..(slot*2)..' 关后开放','Clear Stage '..(slot*2)..' to unlock'),202,284,white,1,nil,false,166)
        t(info and Marbles.description(a.game,info,2) or L('选完道具再挑一件装备','Pick gear after your item'),202,300,white,1,nil,false,166)
        t(L('点击查看装备图鉴','Click to browse gear'),202,322,mint)
        return
    end
    if a.hover=='gear' then
        local info=R.info[a.game.gear]
        frame(112,247,180,92,info.color)
        t(L.name(info),202,263,info.color,1,ink)
        t(Marbles.description(a.game,info,1),202,284,white,1,nil,false,166)
        t(Marbles.description(a.game,info,2),202,300,white,1,nil,false,166)
        t(L('全程生效，不占道具槽','Lasts all run  ·  Slot-free'),202,322,mint)
        return
    end
    local n=tonumber((a.hover or ''):match('^item(%d)$'))
    if not n then return end
    local id=a.game.items[n]
    local y=math.min(248,66+42*(n-1))
    frame(408,y,164,79,id and R.info[id].color)
    if not id then
        t(L('空道具槽','Empty Item Slot'),490,y+17,gold,1,ink)
        t(L('过关后三选一','Pick 1 of 3 after a win'),490,y+40,white,1,nil,false,150)
        t(L('点击查看全部道具','Click to see all items'),490,y+60,mint)
    else
        local info=R.info[id]
        t(L.group(R.groups[info.group])..' · '..L.name(info),490,y+17,info.color,1,ink,false,150)
        t(Marbles.description(a.game,info,1),490,y+40,white,1,nil,false,150)
        t(Marbles.description(a.game,info,2),490,y+59,white,1,nil,false,150)
    end
end

local function lockBadges(u,layout)
    for i,x in ipairs(layout.xs) do
        if u.locked[i] then
            local left=x-layout.width/2
            local h=u.layout.rows==3 and 132 or 88
            for _,xx in ipairs({left+1,left+layout.width-4}) do
                r(ink,xx-1,164-h/2,5,h)
                r('ffb144',xx,164-h/2,3,h)
                for k=1,h-8,8 do r('724137',xx,164-h/2+k,3,3,0.7) end
            end
            local xx=left+11
            b(ink,xx-9,151,18,26,3)
            b(gold,xx-4,154,9,9,2)
            r(ink,xx-2,156,5,6)
            b(gold,xx-6,161,13,12,1)
            r(ink,xx-1,165,3,5)
        end
    end
end

local function indicators(a)
    local game=a.game
    local layout=Reels.layout(game.core)
    if game.layout.rows==3 then
        local rows={120,208}
        if game.core=='cascade' then
            local lines=not game.spinning and game.result and game.result.lines or {}
            rows={lines[2] and 120 or nil,lines[3] and 208 or nil}
        end
        for _,y in ipairs(rows) do
            for _,side in ipairs({-1,1}) do
                local x=320+side*183
                q(ink,x+side*5,y-8,x-side*8,y,x+side*5,y+8)
                q('ffc539',x+side*4,y-6,x-side*6,y,x+side*4,y+6)
            end
        end
    end
    if game.layout.lock then lockBadges(game,layout) end
end

local function counter(x,w,label,value,limit,color)
    UI.well(x,255,w,43)
    local mid=x+math.floor(w/2)
    t(label,mid,265,dim)
    t(value..'/'..limit,mid,283,color,2,ink,true)
end

local rules={
    quad='每行左右各算一组',grid='上中下三行同时计分',lock='出现对子时自动保留',
    cross='中行和两条斜线',cascade='中行命中追加计分线',orbit='首尾相连，每轮起算'
}
local rulesEN={
    quad='Score the left and right trios',grid='Score all three rows',lock='Pairs lock automatically',
    cross='Middle row and both diagonals',cascade='Match in the middle to add lines',orbit='Start at each reel and wrap around'
}
local matches={pair='两枚相同',triple='三枚相同',miss='各不相同'}
local matchesEN={pair='Pair',triple='Triple',miss='Miss'}
local function matchLabel(res)
    return L(matches[res.kind],matchesEN[res.kind])
end

local function hint(a)
    local u=a.game
    local msg,c
    if u.spinning then
        msg=next(u.locked) and L('已自动保留对子  ·  其余转轮转动中','Pair locked  ·  Spinning the other reel...') or L('转动中…','Spinning...')
    elseif u.phase=='won' then
        msg,c=L('达到目标！本关获得 '..u.score..' 分','Goal reached!  '..u.score..' pts this stage'),gold
    elseif not u.result then
        local note=L.autoNote(u) or L(rules[u.core],rulesEN[u.core]) or L('按空格拉杆','Press Space to spin')
        msg=Cores.board(u.core)..'  ·  '..note
    elseif u.phase=='lost' then
        msg=L('本关还差 '..(u.target-u.score)..' 分',(u.target-u.score)..' pts short of the goal')
    elseif u.result.lines then
        local res=u.result
        if u.core~='quad' then
            local parts={}
            for i,line in ipairs(res.lines) do
                parts[i]=L.line(line.label)..' '..line.score
            end
            msg=table.concat(parts,' + ')..(#parts>1 and ' = '..res.score or '')
        else
            local calc=res.lines[1].score..' + '..res.lines[2].score
            msg=res.doubled[1] and L('四同！ (','Four of a kind! (')..calc..') ×2'
                or L('左 ','Left ')..res.lines[1].score..L(' + 右 ',' + Right ')..res.lines[2].score
            msg=msg..' = '..res.score
        end
        msg=msg..L(' 分',' pts')
        c=mint
    else
        local res=u.result
        local label=matchLabel(res)
        local calc=tostring(res.base)
        if res.bonus>0 then calc='('..res.base..'+'..res.bonus..')' end
        if res.factor~=1 then calc=calc..'×'..res.factor end
        msg=label..'  '..(calc~=tostring(res.score) and calc..' = ' or '')..res.score..L(' 分',' pts')
        c=mint
    end
    if u.phase=='ready' and (u.result or a.record) then
        local notice=u.result and a.hittime<1.35 and L.notice(u.result)
        if notice then msg,c=notice..L('  ·  本转 ','  ·  Spin ')..u.result.score..L(' 分',' pts'),gold end
        if next(u.locked) then msg=msg..L('  ·  已留对子','  ·  Pair locked') end
        msg=msg..L('  ·  [B] 明细','  ·  [B] Details')
        if a.hover=='receipt' then c=gold end
    end
    local w=math.min(418,P.font:getWidth(msg)+24)
    b('0c1f32',320-w/2,330,w,22,5,0.9)
    t(msg,320,341,c or white,1,ink,false,404)
end

function V.deck(a,sprites)
    UI.top(a)
    local u=a.game
    voyage(a)
    equipment(a)
    counter(137,110,L('剩余旋转','Spins Left'),u.maxSpins-u.spins,u.maxSpins,gold)
    local x,y,c=UI.face(a,pullButton,'red')
    if u.spinning then
        t(L('转动中','Spinning'),x,y,c,2,ink)
    else
        q('9c2334',x-69,y-7,x-55,y+2,x-69,y+11)
        q('ffdf56',x-69,y-10,x-55,y-1,x-69,y+8)
        q('fff4af',x-69,y-10,x-55,y-1,x-67,y-5)
        t(L('拉杆','Spin'),x-17,y-1,white,2,'9a2534',true)
        b('9a2534',x+24,y-10,48,19,3)
        t(L('空格','Space'),x+48,y-1,'ffefc5',1,ink,true)
    end
    if a.page=='main' then hint(a) end
end

function V.foreground(a,sprites)
    indicators(a)
    local u=a.game
    if u.spinning or not u.result or a.hittime>=0.95 or a.page~='main' then return end
    local value=u.lastWin
    local four=u.result and u.result.doubled and next(u.result.doubled)
    local text=(four and L('四同 ×2   ','Four of a kind ×2   ') or '')..(value>0 and '+' or '')..value
    local w=math.max(70,P.font:getWidth(text)*2+26)
    local y=math.floor(77+6*math.exp(-16*a.hittime)-math.max(0,a.hittime-0.81)*150)
    local tint=value>0 and gold or 'ff998d'
    b(ink,320-w/2,y-16,w,33,5)
    b(tint,322-w/2,y-14,w-4,29,4)
    b('922e40',324-w/2,y-12,w-8,25,3)
    t(text,320,y,white,2,ink,true)
end

local function choiceHeader(a)
    local u,page=a.game,a.page
    local text
    local island=L('第 '..u.stage..' 关','Stage '..u.stage)
    local spins=u.maxSpins-u.spins
    local left=L('剩余 '..spins..' 转',spins..(spins==1 and ' spin left' or ' spins left'))
    if page=='starter' then
        local nextStep=u.unlocked==0 and L('首通六关解锁四轴机芯   ·   每次通关解锁一枚',
            'Clear all 6 stages for Quad   ·   One new Core per clear')
            or L('下一步选机芯','Choose a Core next')
        text=(u.marble and L('弹珠模式','Pinball') or L('直计模式','Direct'))
            ..L('   ·   每局随机 3 件   ·   ','   ·   Pick 1 of 3   ·   ')..nextStep
    elseif page=='core' then
        text=L('已选装备  ','Gear  ')..L.name(R.info[u.starters[a.starter]])
            ..L('   ·   机芯 ','   ·   Cores ')..u.unlocked..' / '..Cores.playable..L('   ·   本局固定','   ·   Fixed for the run')
    elseif page=='fusion' then
        local remaining=Fusion.limit-Fusion.count(u.fusion)
        local when=u.mid and L('关中补给','Supply drop') or L('过关奖励','Stage reward')
        text=island..'  ·  '..when..L('   ·   本局剩余 ','   ·   ')..remaining..' / '..Fusion.limit
            ..L(' 次融合   ·   选定后不可更换',' fusions left this run   ·   Permanent choice')
    elseif page=='trial' then
        text=island..L('   ·   融合已满   ·   本关','   ·   Fusion full   ·   ')..left..L('   ·   不占道具槽','   ·   Uses no item slot')
    elseif u.mid then
        text=island..L('   ·   关中补给   ·   ','   ·   Supply drop   ·   ')..left..L('   ·   下一转生效','   ·   Active next spin')
    elseif page=='reward' then
        text=island..L('通过   ·   ',' cleared   ·   ')..u.score..' / '..u.target..L(' 分',' pts')
        if u.docks[u.stage] then text=text..L('   ·   下一步选装备','   ·   Choose gear next') end
        if u.marble and Fusion.reward(u.stage,u.fusion) then text=text..L('   ·   下一步选融合','   ·   Choose a fusion next') end
    else
        text=island..L('通过   ·   已选道具  ',' cleared   ·   New item  ')..L.name(R.info[u.items[#u.items]])
    end
    t(text,320,22,mint,1,ink,false,608)
    t(choice(page).title,320,51,gold,2,'8e4135',true,156)
    if u.marble and not choices[page].back then Orbs.links(u.fusion) end
    for _,side in ipairs({-1,1}) do
        r('eda952',side<0 and 193 or 404,51,43,2)
        P.spark(gold,320+side*134,52,4)
    end
end

local function choiceFooter(a)
    local u,page=a.game,a.page
    local back=choice(page).back
    if back then
        local btn=UI.button('back',251,304,138,30)
        btn.page=page
        local x,y,c=UI.face(a,btn,'slate')
        t(back..'  [Esc]',x,y,c,1,ink)
        if page=='starter' and u.unlocked==0 then
            P.blit(icons.standard,89,319,.8)
            t(L('标准三轮','Standard · 3 reels'),165,319,mint,1,ink,true)
            t(L('点击装备或按 1～3 开局','Click gear or press 1-3 to start'),503,319,white,1,ink)
        elseif page=='core' then
            local nextId=Cores.order[u.unlocked+1]
            local nextText=u.unlocked<Cores.playable and L('通关解锁  ','Win to unlock  ')..L.name(Cores.info[nextId])
                or L('全部机芯已解锁','All Cores unlocked')
            local keys=u.unlocked==1 and L('点击卡片或按 1 开局','Click the card or press 1')
                or L('点击卡片或按 1～','Click a card or press 1-')..u.unlocked
            t(keys,137,319,white,1,ink)
            t(nextText,503,319,mint,1,ink,true)
        end
    else
        local dock=page=='dock'
        local owned=dock and {u.gear,unpack(u.modules)} or u.items
        local limit=dock and 3 or u.slots
        local x0=320-(66+18*limit)
        b('10263a',x0,301,640-2*x0,39,6)
        t((dock and L('已有装备  ','Gear  ') or L('已有道具  ','Items  '))..#owned..' / '..limit,x0+64,320,dim,1,ink)
        for i=1,limit do
            local x=x0+143+36*(i-1)
            local id=owned[i]
            local nextSlot=i==#owned+1
            b(id and R.info[id].color or nextSlot and gold or '38556a',x-15,305,30,30,4)
            b(ink,x-13,307,26,26,3)
            if id then P.blit(icons[id],x,320,dock and i==1 and 0.6 or 1)
            elseif nextSlot then t('+',x,319,gold,2,ink) end
        end
    end
end

local function choiceCard(a,i,color,height,count)
    local hot=a.hover==pickId(a.page,i)
    local x=cardX(i,count)
    local y=81+(hot and (a.pressed==a.hover and 1 or -4) or 0)
    frame(x,y,154,height,hot and white or color)
    return x,y,x+77,hot
end

local function choiceButton(i,mid,y,hot,color,verb)
    b('0a182b',mid-65,y+2,130,23,4)
    b(hot and 'fff4bb' or color,mid-65,y,130,22,4)
    b('173048',mid-31,y+3,17,16,2)
    t(tostring(i),mid-23,y+11,white,1,nil,true)
    t(verb,mid+11,y+11,ink,1,nil,true)
end

local function fusion(a)
    choiceHeader(a)
    for i,link in ipairs(a.game.offers) do
        local color=Marbles.types[link.to].color
        local x,y,mid,hot=choiceCard(a,i,color,fusionH,#a.game.offers)
        Orbs.option(link,x,y,a.time,hot,a.game)
        choiceButton(i,mid,y+fusionH-32,hot,color,choice(a.page).verb)
    end
    local hot=a.hover=='skipFusion'
    local last=a.game.stage==#a.game.targets
    b(hot and white or '78bdcf',416,331,131,24,4)
    b(hot and '315574' or '14354e',417,332,129,22,4)
    t(last and L('放弃融合  [S]','Skip Fusion  [S]') or L('保留次数  [S]','Save for later  [S]'),481,343,hot and gold or white,1,ink,true)
    t(last and L('最后一次机会  ·  放弃后本局不再发融合卡','Last chance  ·  No more fusions this run')
        or L('保留原色和能力  ·  跳过后可等下次发牌','Keep colors and abilities  ·  Wait for the next deal'),241,343,mint,1,ink,false,324)
end

local function coreCard(a,id,i,count)
    local info=Cores.info[id]
    local fresh=a.progress.fresh==id
    local color=info.color
    local hot=a.hover==pickId('core',i)
    local x,y,w,h=coreRect(i,count)
    if hot then y=y-(a.pressed==a.hover and 0 or 2) end
    frame(x,y,w,h,hot and white or fresh and gold or color)
    b(fresh and '38263b' or '101c37',x+5,y+5,w-10,55,5)
    d(color,x+33,y+32,24,nil,hot and .29 or .14)
    P.blit(icons[id],x+33,y+32+math.floor(math.sin(a.time*2+i)*1.5),1.25)
    t(L.name(info),x+115,y+21,color,2,ink,true,106)
    b(hot and white or fresh and gold or color,x+63,y+38,106,17,3)
    b(ink,x+65,y+39,16,15,2)
    t(tostring(i),x+73,y+46,white,1,nil,true)
    local label=id=='lock' and L('3×1  锁轮','3×1  Lock') or Cores.board(id)
    t(fresh and L('新解锁','New Core') or hot and L('立即开局','Start Run') or label,x+125,y+46,ink,1,nil,true,82)
    if fresh then
        P.spark(gold,x+9,y+10,4)
        P.spark(white,x+171,y+35,3+math.floor(math.sin(a.time*6)))
    end
    local one=Marbles.description(a.game,info,1)
    if id=='quad' and not L.en() then one='四列转轮，左右各算三枚' end
    t(one,x+w/2,y+72,white,1,nil,false,w-14)
    t(Marbles.description(a.game,info,2),x+w/2,y+89,white,1,nil,false,w-14)
end

local function reward(a)
    local u=a.game
    local options=offers(a)
    choiceHeader(a)
    if a.page=='core' and #options>cardColumns then
        for i,id in ipairs(options) do coreCard(a,id,i,#options) end
        choiceFooter(a)
        return
    end
    for i,id in ipairs(options) do
        local info=Cores.info[id] or R.info[id]
        local group=R.groups[info.group]
        local device=info.kind=='board'
        local core=info.kind=='core'
        local large=core or info.kind=='starter'
        local x,y,mid,hot=choiceCard(a,i,info.color,cardH,#options)
        b(device and '103e48' or core and '21193e' or '10243e',x+6,y+6,142,93,4)
        d(info.color,mid,y+54,41,nil,0.10)
        d(info.color,mid,y+54,34,nil,0.14)
        if device then
            for row=0,3 do
                for col=0,6 do
                    local px=x+18+col*18+row%2*9
                    local py=y+33+row*18
                    d('71d6df',px,py,2,nil,0.36)
                    r('bdffed',px-1,py-1,2,1,0.6)
                end
            end
        end
        for j=1,6 do
            local dx=j%2==0 and 1 or -1
            local dy=math.floor(math.sin(a.time*2+j+i)*2)
            P.spark(info.color,mid+dx*(45+j%3*6),y+30+(j%3)*26+dy,1+j%3)
        end
        P.blit(icons[id],mid,y+(large and 53 or 56)+math.floor(math.sin(a.time*2+i)*2),large and 2 or 3)
        if core then
            local layout=Cores.layouts[id]
            b('0e1631',x+8,y+8,29,17,3)
            t(layout.cols..'×'..layout.rows,x+22,y+16,info.color,1,nil,true)
            if a.progress.fresh==id then
                b(gold,x+116,y+8,30,17,3)
                t(L('新','New'),x+131,y+16,ink,1,nil,true)
            end
        elseif group then
            local label=device and L('弹珠道具','Pinball Item') or L.group(group)
            local width=math.min(86,math.max(device and 60 or 36,P.font:getWidth(label)+10))
            b(device and mint or '173249',x+8,y+8,width,19,3)
            t(label,x+8+width/2,y+17,device and ink or group.color,1,nil,device,width-6)
        end
        t(L.name(info),mid,y+115,info.color,2,ink,true,139)
        local first=Marbles.description(u,info,1)
        local second=Marbles.description(u,info,2)
        if id=='quad' and not L.en() then
            first=u.marble and '四列弹珠，左右各算三颗' or '四列图案，左右各算三枚'
            if not u.marble then second='四同让本行得分翻倍' end
        end
        t(first,mid,y+141,white,1,nil,false,142)
        t(second,mid,y+157,white,1,nil,false,142)
        local verb=a.page=='starter' and u.unlocked==0 and L('开局','Start') or choice(a.page).verb
        choiceButton(i,mid,y+cardH-32,hot,info.color,verb)
    end
    if a.page=='trial' then
        b('10263a',122,301,396,39,6)
        t(L('下一转生效  ·  仅本关可用  ·  不计入持有道具数','Starts next spin  ·  This stage only  ·  No item slot used'),320,320,mint,1,ink,true)
    else choiceFooter(a) end
end

local function ending(a)
    local u=a.game
    local won=u.phase=='won'
    frame(145,41,350,272,won and gold or 'ed8876')
    b(a.hover=='home' and '376880' or '193046',430,51,55,24,4)
    t(L('主菜单','Menu'),457,63,white,1,ink)
    t(won and L('六关全通！','All 6 Cleared!') or L('本局结束','Run Over'),320,71,won and gold or 'ff998d',2,ink,true,206)
    if won and u.award then
        local info=Cores.info[u.award]
        b('13213c',174,86,292,29,4)
        P.blit(icons[u.award],195,100,.68)
        t(L('解锁 ','Unlocked ')..L.name(info),265,100,info.color,1,ink,true,106)
        t(a.progress.dirty and L('进度保存失败','Save failed') or L('下局可选  ','Next run  ')..u.unlocked..' / '..Cores.playable,
            393,100,a.progress.dirty and 'ff9272' or gold,1,ink,true)
        P.spark(gold,207,90,3)
    else
        local gap=u.target-u.score
        local result=won and L('成功通过红七宫  ·  机芯已全部解锁',L.island(6)..' reached  ·  All Cores unlocked')
            or L('第 '..u.stage..' 关 ','Stage '..u.stage..'  ·  ')..L.island(u.stage)..L('   还差 '..gap..' 分','  ·  '..gap..' pts short')
        t(result,320,102,white,1,nil,false,330)
    end
    for j=1,6 do
        local x=195+50*(j-1)
        r('112239',x-21,119,42,44)
        t(L('第'..j..'关','St. '..j),x,131,dim)
        local value=u.history[j] or (j==u.stage and u.score) or '-'
        t(tostring(value),x,150,u.history[j] and gold or j==u.stage and 'ff9d89' or dim)
    end
    t(L('总得分  ','Total Score  ')..u:total(),320,187,gold,2,ink,true,326)
    local owned={u.gear,unpack(u.modules)}
    local n=#owned+#u.items
    local step=math.min(40,math.floor(328/n))
    local left=#u.items==0 and 222 or 320-(n-1)*step/2
    local size=2*math.floor(math.min(36,step-3)/2)
    for j,id in ipairs(owned) do
        local x=math.floor(left+(j-1)*step)
        b(j==1 and R.info[id].color or gold,x-size/2,224-size/2,size,size,4)
        b(ink,x-size/2+2,226-size/2,size-4,size-4,3)
        P.blit(icons[id],x,224,(j==1 and .8 or 1.28)*size/36)
    end
    for j,id in ipairs(u.items) do
        P.blit(icons[id],left+(j+#u.modules)*step,224,1.35*size/36)
    end
    if #u.items==0 then
        local hint=u.marble and L('关中补给或过关后挑选道具','Items drop mid-stage or on wins')
            or L('通过第一关即可挑选道具','Clear Stage 1 to pick an item')
        t(hint,337,224,mint,1,nil,false,186)
    end
    local btn=UI.button('again',234,256,172,36)
    btn.page='end'
    local x,y=UI.face(a,btn,'red')
    t(L('再来一局','Play Again'),x,y,white,2,ink,true)
    t(L('查看最后一转  [B]','Last Spin  [B]'),320,302,(a.hover=='receipt' or a.hover=='report') and gold or mint,1,ink)
end

-- Use the actual volley, since a shared cell can be charged by another
-- line and the art of a wildcard bonus can differ from its original.
local function launchGroups(u,index)
    local groups={{},{},{}}
    local sum,other=0,0
    for _,ball in ipairs(u.batch) do
        if ball.line==index then
            local group=groups[(ball.copy or ball.child) and 3 or ball.bonus and 2 or 1]
            group[#group+1]=ball
            sum=sum+ball.charge
        elseif ball.line==0 then
            other=other+ball.charge
        end
    end
    local labels=L({'原球','同色','道具'},{'Base','Match','Item'})
    local colors={white,gold,mint}
    for i,group in ipairs(groups) do
        local x=141+(i-1)*120
        b('102639',x,254,118,30,4)
        t(labels[i]..' '..#group,x+28,269,#group>0 and colors[i] or dim,1,ink,true,50)
        for j,ball in ipairs(group) do
            P.blit(Orbs.small(ball),x+85+(j-(#group+1)/2)*19,269,1.5)
        end
    end
    return sum,other
end

local function receipt(a,sprites)
    local u=a.record or a.game
    local lines=u.result.lines
    local res=lines and lines[a.line] or u.result
    if u.marble then sprites=Orbs.faces(u.fusion) end
    frame(126,17,388,319,'77b7ab')
    local unit=u.marble and L(' 能量',' Energy') or L(' 分',' pts')
    local title
    if u.marble then
        title=L('能量 ','Energy ')..Marbles.energy(u.batch)..'  ·  '..#u.batch..L(' 颗',#u.batch==1 and ' ball' or ' balls')
    elseif lines then
        title=L('本转 ','Spin Total  ')..u.result.score..unit
    else
        title=L('本转明细','Spin Details')
    end
    t(title,320,39,gold,2,ink,true,292)
    if lines then
        for i,line in ipairs(lines) do
            local x,w=lineTab(lines,i)
            local on=a.line==i
            local color=u.result.doubled[line.row] and gold or mint
            b(on and color or a.hover=='line'..i and '416b83' or '102639',x,57,w,32,3)
            t(L.line(line.label),x+w/2,65,on and ink or color,1,nil,false,w-4)
            local value=u.marble and L('每球 ','Each ')..Marbles.lineCharge(u.result,line) or tostring(line.score)
            t(value,x+w/2,80,on and ink or white,1,nil,true,w-4)
        end
    end
    if lines or u.marble then
        for i,id in ipairs(res.symbols) do P.blit(sprites[id],161+22*(i-1),lines and 105 or 68,0.48) end
    end
    b('ba3841',477,28,28,24,4)
    t('×',491,39,white,2,ink)
    local name=matchLabel(res)
    if res.fusionHit then
        name=L.color(res.match)..L('色'..(res.kind=='pair' and '对子' or '三同'),' '..name)
    end
    local details=L('第 '..u.spins..' 转    ','Spin '..u.spins..'  ·  ')..name..L('    基础 ','  ·  Base ')..res.base..unit
    local hasIcons=lines or u.marble
    t(details,hasIcons and 347 or 320,lines and 105 or 68,white,1,nil,false,hasIcons and 252 or 356)
    local n=0
    local entries={unpack(res.entries)}
    for _,e in ipairs(u.result.redirects or {}) do
        entries[#entries+1]={id=e.id,op='reel',column=e.column,value=L.ball(e.symbol)}
    end
    -- A packed marble loadout can trigger eleven effects on one line.
    local top=lines and 119 or 82
    local bottom=u.marble and 252 or 288
    local pitch=math.min(lines and 21 or 25,math.floor((bottom-top)/math.max(1,#entries)))
    local height=math.min(23,pitch-1)
    for _,op in ipairs({'reel','wild','add','factor'}) do
        for _,entry in ipairs(entries) do
            if entry.op==op then
                local info=R.info[entry.id]
                local y=top+math.floor(height/2)+pitch*n
                b(n%2==0 and '12293c' or '1b3447',141,top+pitch*n,358,height,3)
                P.blit(icons[entry.id],158,y,(info.kind=='starter' and .5 or .87)*math.min(1,height/20))
                t(L.name(info),218,y,info.color,1,ink,false,84)
                local note=entry.column and L('第 '..entry.column..' 轮改停','Reel '..entry.column..' changed')
                    or L.note(entry.note)
                local cls=info.kind=='starter' and L('起始装备','Starter Gear')
                    or L.group(R.groups[info.group])..(info.kind=='module' and L('装备',' Gear') or L('道具',' Item'))
                t(note or cls,332,y,note and mint or dim,1,nil,false,134)
                t(op=='reel' and entry.value or op=='wild' and L('星星百搭','Wild Star') or (op=='add' and '+' or '×')..entry.value,
                    452,y,op=='factor' and gold or mint,1,ink,false,84)
                n=n+1
            end
        end
    end
    if n==0 then
        t(u.marble and L('只有基础能量','Base Energy only') or lines and L('此线只有基础分','Base score only for this line')
            or L('本转只有基础分','Base score only for this spin'),320,181,dim)
    end
    r('567686',152,288,336,1)
    local formula='('..res.base..' + '..res.bonus..') × '..res.factor..' = '..res.score..unit
    local help=L('先加后乘，最后向下取整   ·   按 B 返回','Add, multiply, then round down   ·   [B] Back')
    if lines and not u.marble then
        local row=res.row
        local subtotal=u.result.doubled[row] and L('本行四同 ×2','Four of a kind ×2')
            or u.core=='cross' and L('本线合计','Line total') or L('本行合计','Row total')
        help=subtotal..'  '..u.result.rowScores[row]..L(' 分    ·    ← → 切线    B 返回',' pts    ·    ← → Lines    [B] Back')
    end
    if u.marble then
        local sum,other=launchGroups(u,a.line)
        local charge=Marbles.lineCharge(u.result,res)
        formula=L('每球  ','Each  ')..'('..res.base..' + '..res.bonus..') × '..res.factor
            ..(charge~=res.score and L('  四同 ×2','  Match 4 ×2') or '')..' = '..charge..unit
        help=sum==0 and L('共用球已计入其他线','Shared balls counted on other lines')
            or L('本线总能量 ','Line Energy ')..sum
        if other>0 then help=help..L('  ·  线外总能量 ','  ·  Outside lines ')..other end
        help=help..(lines and L('  ← → 换线','  ← → Lines') or L('  B 返回','  [B] Back'))
        if not L.en() and P.font:getWidth(help)>365 then help=help:gsub(' ','') end
    end
    if not L.en() and P.font:getWidth(formula)>355 then formula=formula:gsub(' ','') end
    t(formula,320,301,gold,1,ink,true,356)
    t(help,320,321,dim,1,nil,false,365)
end

function V.popup(a,sprites)
    if a.page=='main' then
        if a.game.marble then return PinUI.tooltip(a) end
        return V.tooltip(a)
    end
    local start=a.page=='starter' or a.page=='core'
    r(start and '0a0821' or '061424',0,0,640,360,start and 0.77 or 0.87)
    if a.page=='fusion' then fusion(a)
    elseif choices[a.page] then reward(a)
    elseif a.page=='receipt' then receipt(a,sprites)
    elseif a.page=='end' then ending(a)
    elseif a.page=='collection' then Loadout.gallery(a,icons,frame) end
end
return V
