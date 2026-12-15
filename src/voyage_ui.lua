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
    fusion={title='选择弹珠融合'},
    trial={title='本关道具试用',verb='试用'},
    dock={title='选择船坞装备',verb='装备'}
}
-- Keep the large three-card opening on a new save. Once a core is
-- unlocked, the second row contains only the available extra cores.
local function coreRect(i,count)
    local row=math.floor((i-1)/3)
    local n=row==0 and 3 or count-3
    return 229+196*((i-1)%3-(n-1)/2),76+112*row,182,105
end
local cardH,fusionH=204,244
local function offers(a)
    if a.page=='starter' then return a.game.starters end
    if a.page=='core' then return {unpack(Cores.order,1,a.game.unlocked)} end
    return a.game.offers
end
local function cardX(i)
    return 70+173*(i-1)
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
            if a.page=='core' and n>Cores.initial then
                if contains(x,y,coreRect(i,n)) then return pickId(a.page,i) end
            elseif contains(x,y,cardX(i),81,154,a.page=='fusion' and fusionH or cardH) then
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
    end
end

local function voyage(a)
    local u=a.game
    frame(9,52,97,185,'618897')
    b('192e44',14,57,87,21,3)
    t('第 '..u.stage..' / 6 关',57,67,gold,1,ink)
    P.blit(islands[u.stage],57,109)
    t(u.islands[u.stage],57,147,white,1,ink)
    local points=tostring(math.floor(a.display+0.5))
    t(points,57,171,gold,#points>6 and 1 or 2,'7e3831',true)
    b(ink,18,186,79,10,3)
    local w=math.floor(math.min(1,a.display/u.target)*75)
    if w>0 then
        b('21ae91',20,188,w,6,1)
        r('9cffe1',20,188,w,2)
    end
    t('目标 '..u.target,57,207,white,1,ink)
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
    t('装备  '..(1+#u.modules)..'/3',57,261,gold,1,ink)
    b(shining and '754326' or ink,15,271,85,30,3)
    P.blit(icons[id],30,286,0.7)
    t(info.name,72,286,color,1,ink)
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
            t(i*2 ..'关',x,331,dim)
        end
    end
    frame(578,60,52,244)
    t('道具',604,75,a.hover=='collection' and gold or white,1,ink)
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
    local slot=tonumber((a.hover or ''):match('^module(%d)$'))
    if slot then
        local id=a.game.modules[slot]
        local info=id and R.info[id]
        frame(112,247,180,92,info and info.color or gold)
        t(info and info.name or '船坞装备槽',202,263,info and info.color or gold,1,ink)
        t(info and Marbles.description(a.game,info,1) or ('通过第 '..(slot*2)..' 关后开放'),202,284,white)
        t(info and Marbles.description(a.game,info,2) or '选完道具再挑一件装备',202,300,white)
        t('点击查看装备图鉴',202,322,mint)
        return
    end
    if a.hover=='gear' then
        local info=R.info[a.game.gear]
        frame(112,247,180,92,info.color)
        t(info.name,202,263,info.color,1,ink)
        t(Marbles.description(a.game,info,1),202,284,white)
        t(Marbles.description(a.game,info,2),202,300,white)
        t('全程生效，不占道具槽',202,322,mint)
        return
    end
    local n=tonumber((a.hover or ''):match('^item(%d)$'))
    if not n then return end
    local id=a.game.items[n]
    local y=math.min(248,66+42*(n-1))
    frame(408,y,164,79,id and R.info[id].color)
    if not id then
        t('空道具槽',490,y+17,gold,1,ink)
        t('过关后三选一',490,y+40,white)
        t('点击查看全部道具',490,y+60,mint)
    else
        local info=R.info[id]
        t(R.groups[info.group].name..' · '..info.name,490,y+17,info.color,1,ink)
        t(Marbles.description(a.game,info,1),490,y+40,white)
        t(Marbles.description(a.game,info,2),490,y+59,white)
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

local function hint(a)
    local u=a.game
    local msg,c
    if u.spinning then
        msg=next(u.locked) and '已自动保留对子  ·  其余转轮转动中' or '转动中…'
    elseif u.phase=='won' then
        msg,c='达到目标！本关获得 '..u.score..' 分',gold
    elseif not u.result then
        local rules={quad='每行左右各算一组',grid='上中下三行同时计分',
            lock='出现对子时自动保留',cross='中行和两条斜线',cascade='中行命中追加计分线',orbit='首尾相连，每轮起算'}
        local note=u.autoNote or rules[u.core] or '按空格拉杆'
        msg=Cores.board(u.core)..'  ·  '..note
    elseif u.phase=='lost' then
        msg='本关还差 '..(u.target-u.score)..' 分'
    elseif u.result.lines then
        local res=u.result
        if u.core~='quad' then
            local parts={}
            for i,line in ipairs(res.lines) do
                parts[i]=line.label..' '..line.score
            end
            msg=table.concat(parts,' + ')..(#parts>1 and ' = '..res.score or '')
        else
            local calc=res.lines[1].score..' + '..res.lines[2].score
            msg=res.doubled[1] and '四同！ ('..calc..') ×2' or '左 '..res.lines[1].score..' + 右 '..res.lines[2].score
            msg=msg..' = '..res.score
        end
        msg=msg..' 分'
        c=mint
    else
        local res=u.result
        local label=({pair='两枚相同',triple='三枚相同',miss='各不相同'})[res.kind]
        local calc=tostring(res.base)
        if res.bonus>0 then calc='('..res.base..'+'..res.bonus..')' end
        if res.factor~=1 then calc=calc..'×'..res.factor end
        msg=label..'  '..(calc~=tostring(res.score) and calc..' = ' or '')..res.score..' 分'
        c=mint
    end
    if u.phase=='ready' and (u.result or a.record) then
        local notice=u.result and a.hittime<1.35 and R.notice(u.result)
        if notice then msg,c=notice..'  ·  本转 '..u.result.score..' 分',gold end
        if next(u.locked) then msg=msg..'  ·  已留对子' end
        msg=msg..'  ·  [B] 明细'
        if a.hover=='receipt' then c=gold end
    end
    local w=P.font:getWidth(msg)+24
    b('0c1f32',320-w/2,330,w,22,5,0.9)
    t(msg,320,341,c or white,1,ink)
end

function V.deck(a,sprites)
    UI.top(a)
    local u=a.game
    voyage(a)
    equipment(a)
    counter(137,110,'剩余旋转',u.maxSpins-u.spins,u.maxSpins,gold)
    local x,y,c=UI.face(a,pullButton,'red')
    if u.spinning then
        t('转动中',x,y,c,2,ink)
    else
        q('9c2334',x-69,y-7,x-55,y+2,x-69,y+11)
        q('ffdf56',x-69,y-10,x-55,y-1,x-69,y+8)
        q('fff4af',x-69,y-10,x-55,y-1,x-67,y-5)
        t('拉杆',x-17,y-1,white,2,'9a2534',true)
        b('9a2534',x+24,y-10,48,19,3)
        t('空格',x+48,y-1,'ffefc5',1,ink,true)
    end
    if a.page=='main' then hint(a) end
end

function V.foreground(a,sprites)
    indicators(a)
    local u=a.game
    if u.spinning or not u.result or a.hittime>=0.95 or a.page~='main' then return end
    local value=u.lastWin
    local four=u.result and u.result.doubled and next(u.result.doubled)
    local text=(four and '四同 ×2   ' or '')..(value>0 and '+' or '')..value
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
    if page=='starter' then
        text=(u.marble and '弹珠模式' or '直计模式')..'   ·   每局随机 3 件   ·   下一步选机芯'
    elseif page=='core' then
        text='已选装备  '..R.info[u.starters[a.starter]].name..'   ·   机芯 '..u.unlocked..' / '..Cores.playable..'   ·   本局固定'
    elseif page=='fusion' then
        local remaining=Fusion.limit-Fusion.count(u.fusion)
        local when=u.mid and '关中补给' or '过关奖励'
        text='第 '..u.stage..' 关  ·  '..when..'   ·   本局剩余 '..remaining..' / '..Fusion.limit..' 次融合   ·   选定后不可更换'
    elseif page=='trial' then
        text='第 '..u.stage..' 关   ·   融合已满   ·   本关剩余 '..(u.maxSpins-u.spins)..' 转   ·   不占道具槽'
    elseif u.mid then
        text='第 '..u.stage..' 关   ·   关中补给   ·   剩余 '..(u.maxSpins-u.spins)..' 转   ·   下一转生效'
    elseif page=='reward' then
        text='第 '..u.stage..' 关通过   ·   '..u.score..' / '..u.target..' 分'
        if u.docks[u.stage] then text=text..'   ·   下一步选装备' end
        if u.marble and Fusion.reward(u.stage,u.fusion) then text=text..'   ·   下一步选融合' end
    else
        text='第 '..u.stage..' 关通过   ·   已选道具  '..R.info[u.items[#u.items]].name
    end
    t(text,320,22,mint,1,ink)
    t(choices[page].title,320,51,gold,2,'8e4135',true)
    if u.marble and not choices[page].back then Orbs.links(u.fusion) end
    for _,side in ipairs({-1,1}) do
        r('eda952',side<0 and 193 or 404,51,43,2)
        P.spark(gold,320+side*134,52,4)
    end
end

local function choiceFooter(a)
    local u,page=a.game,a.page
    local back=choices[page].back
    if back then
        local btn=UI.button('back',251,304,138,30)
        btn.page=page
        local x,y,c=UI.face(a,btn,'slate')
        t(back..'  [Esc]',x,y,c,1,ink)
        if page=='core' then
            local nextId=Cores.order[u.unlocked+1]
            local nextText=u.unlocked<Cores.playable and '通关解锁  '..Cores.info[nextId].name or '全部机芯已解锁'
            t('点击卡片或按 1～'..u.unlocked,137,319,white,1,ink)
            t(nextText,503,319,mint,1,ink,true)
        end
    else
        local dock=page=='dock'
        local owned=dock and {u.gear,unpack(u.modules)} or u.items
        local limit=dock and 3 or u.slots
        local x0=320-(66+18*limit)
        b('10263a',x0,301,640-2*x0,39,6)
        t((dock and '已有装备  ' or '已有道具  ')..#owned..' / '..limit,x0+64,320,dim,1,ink)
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

local function choiceCard(a,i,color,height)
    local hot=a.hover==pickId(a.page,i)
    local x=cardX(i)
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
        local x,y,mid,hot=choiceCard(a,i,color,fusionH)
        Orbs.option(link,x,y,a.time,hot,a.game)
        choiceButton(i,mid,y+fusionH-32,hot,color,'融合')
    end
    local hot=a.hover=='skipFusion'
    local last=a.game.stage==#a.game.targets
    b(hot and white or '78bdcf',416,331,131,24,4)
    b(hot and '315574' or '14354e',417,332,129,22,4)
    t(last and '放弃融合  [S]' or '保留次数  [S]',481,343,hot and gold or white,1,ink,true)
    t(last and '最后一次机会  ·  放弃后本局不再发融合卡' or '保留原色和能力  ·  跳过后可等下次发牌',241,343,mint,1,ink)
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
    t(info.name,x+115,y+21,color,2,ink,true)
    b(hot and white or fresh and gold or color,x+63,y+38,106,17,3)
    b(ink,x+65,y+39,16,15,2)
    t(tostring(i),x+73,y+46,white,1,nil,true)
    local label=id=='lock' and '3×1  锁轮' or Cores.board(id)
    t(fresh and '新解锁' or hot and '立即开局' or label,x+125,y+46,ink,1,nil,true)
    if fresh then
        P.spark(gold,x+9,y+10,4)
        P.spark(white,x+171,y+35,3+math.floor(math.sin(a.time*6)))
    end
    local one=Marbles.description(a.game,info,1)
    if id=='quad' then one='四列转轮，左右各算三枚' end
    t(one,x+w/2,y+72,white)
    t(Marbles.description(a.game,info,2),x+w/2,y+89,white)
end

local function reward(a)
    local u=a.game
    local options=offers(a)
    choiceHeader(a)
    if a.page=='core' and #options>Cores.initial then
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
        local x,y,mid,hot=choiceCard(a,i,info.color,cardH)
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
        elseif group then
            local width=device and 60 or 36
            b(device and mint or '173249',x+8,y+8,width,19,3)
            t(device and '弹珠道具' or group.name,x+8+width/2,y+17,device and ink or group.color,1,nil,device)
        end
        t(info.name,mid,y+115,info.color,2,ink,true)
        local first=Marbles.description(u,info,1)
        local second=Marbles.description(u,info,2)
        if id=='quad' then
            first=u.marble and '四列弹珠，左右各算三颗' or '四列图案，左右各算三枚'
            if not u.marble then second='四同让本行得分翻倍' end
        end
        t(first,mid,y+141,white)
        t(second,mid,y+157,white)
        choiceButton(i,mid,y+cardH-32,hot,info.color,choices[a.page].verb)
    end
    if a.page=='trial' then
        b('10263a',122,301,396,39,6)
        t('下一转生效  ·  仅本关可用  ·  不计入持有道具数',320,320,mint,1,ink,true)
    else choiceFooter(a) end
end

local function ending(a)
    local u=a.game
    local won=u.phase=='won'
    frame(145,41,350,272,won and gold or 'ed8876')
    b(a.hover=='home' and '376880' or '193046',430,51,55,24,4)
    t('主菜单',457,63,white,1,ink)
    t(won and '六岛通关！' or '本次航行结束',320,71,won and gold or 'ff998d',2,ink,true)
    if won and u.award then
        local info=Cores.info[u.award]
        b('13213c',174,86,292,29,4)
        P.blit(icons[u.award],195,100,.68)
        t('解锁 '..info.name,265,100,info.color,1,ink,true)
        t(a.progress.dirty and '进度保存失败' or '下局可选  '..u.unlocked..' / '..Cores.playable,393,100,a.progress.dirty and 'ff9272' or gold,1,ink,true)
        P.spark(gold,207,90,3)
    else
        t(won and '成功抵达月潮岛  ·  机芯已全部解锁' or ('第 '..u.stage..' 关 '..u.islands[u.stage]..'   还差 '..(u.target-u.score)..' 分'),320,102,white)
    end
    for j=1,6 do
        local x=195+50*(j-1)
        r('112239',x-21,119,42,44)
        t('第'..j..'关',x,131,dim)
        local value=u.history[j] or (j==u.stage and u.score) or '-'
        t(tostring(value),x,150,u.history[j] and gold or j==u.stage and 'ff9d89' or dim)
    end
    t('总得分  '..u:total(),320,187,gold,2,ink,true)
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
    if #u.items==0 then t(u.marble and '关中补给或过关后挑选道具' or '通过第一关即可挑选道具',337,224,mint) end
    local btn=UI.button('again',234,256,172,36)
    btn.page='end'
    local x,y=UI.face(a,btn,'red')
    t('再来一局',x,y,white,2,ink,true)
    t('查看最后一转  [B]',320,302,(a.hover=='receipt' or a.hover=='report') and gold or mint,1,ink)
end

local function receipt(a,sprites)
    local u=a.record or a.game
    local lines=u.result.lines
    local res=lines and lines[a.line] or u.result
    if u.marble then sprites=Orbs.faces(u.fusion) end
    frame(126,17,388,319,'77b7ab')
    t(u.marble and ('能量 '..Marbles.energy(u.batch)..'  ·  '..#u.batch..' 颗') or lines and ('本转 '..u.result.score..' 分') or '本转明细',320,39,gold,2,ink,true)
    if lines then
        for i,line in ipairs(lines) do
            local x,w=lineTab(lines,i)
            local on=a.line==i
            local color=u.result.doubled[line.row] and gold or mint
            b(on and color or a.hover=='line'..i and '416b83' or '102639',x,57,w,32,3)
            t(line.label,x+w/2,65,on and ink or color)
            t(tostring(line.score),x+w/2,80,on and ink or white,1,nil,true)
        end
    end
    if lines or u.marble then
        for i,id in ipairs(res.symbols) do P.blit(sprites[id],161+22*(i-1),lines and 105 or 68,0.48) end
    end
    b('ba3841',477,28,28,24,4)
    t('×',491,39,white,2,ink)
    local name=({pair='两枚相同',triple='三枚相同',miss='各不相同'})[res.kind]
    if res.fusionHit then name=Fusion.colors[res.match]..'色'..(res.kind=='pair' and '对子' or '三同') end
    t('第 '..u.spins..' 转    '..name..'    基础 '..res.base..(u.marble and ' 能量' or ' 分'),(lines or u.marble) and 347 or 320,lines and 105 or 68,white)
    local n=0
    local entries={unpack(res.entries)}
    for _,e in ipairs(u.result.redirects or {}) do
        entries[#entries+1]={id=e.id,op='reel',note='第 '..e.column..' 轮改停',value=Marbles.types[e.symbol].name}
    end
    -- A packed marble loadout can trigger eleven effects on one line.
    local top=lines and 119 or 82
    local pitch=math.min(lines and 21 or 25,math.floor((288-top)/math.max(1,#entries)))
    local height=math.min(23,pitch-1)
    for _,op in ipairs({'reel','wild','add','factor'}) do
        for _,entry in ipairs(entries) do
            if entry.op==op then
                local info=R.info[entry.id]
                local y=top+math.floor(height/2)+pitch*n
                b(n%2==0 and '12293c' or '1b3447',141,top+pitch*n,358,height,3)
                P.blit(icons[entry.id],158,y,(info.kind=='starter' and .5 or .87)*math.min(1,height/20))
                t(info.name,218,y,info.color,1,ink)
                local cls=info.kind=='starter' and '起始装备' or
                    (R.groups[info.group].name..(info.kind=='module' and '装备' or '道具'))
                t(entry.note or cls,332,y,entry.note and mint or dim)
                t(op=='reel' and entry.value or op=='wild' and '星星百搭' or (op=='add' and '+' or '×')..entry.value,
                    452,y,op=='factor' and gold or mint,1,ink)
                n=n+1
            end
        end
    end
    if n==0 then t(u.marble and '只有基础能量' or lines and '此线只有基础分' or '本转只有基础分',320,181,dim) end
    r('567686',152,288,336,1)
    local formula='('..res.base..' + '..res.bonus..') × '..res.factor..' = '..res.score..(u.marble and ' 能量' or ' 分')
    local help='先加后乘，最后向下取整   ·   按 B 返回'
    if lines then
        local row=res.row
        help=(u.result.doubled[row] and '本行四同 ×2' or u.core=='cross' and '本线合计' or '本行合计')..'  '..u.result.rowScores[row]..' 分    ·    ← → 切线    B 返回'
    end
    if u.marble then
        local sum,extra,counts,balls=0,0,{},{}
        for _,ball in ipairs(u.batch) do
            if ball.line==a.line then
                sum=sum+ball.charge
                counts[ball.symbol]=(counts[ball.symbol] or 0)+1
                if ball.copy then formula=formula..'  ·  双生弹仓 +'..ball.charge end
                if ball.child then extra=extra+ball.charge end
            end
        end
        if extra>0 then formula=formula..'  ·  分裂 +'..extra end
        for id,ball in ipairs(Marbles.types) do
            if counts[id] then balls[#balls+1]=ball.name..'×'..counts[id] end
        end
        local doubled=u.result.doubled and u.result.doubled[res.row]
        help=table.concat(balls,' ')..'  ·  '..(doubled and '四同翻倍 ' or '')..'能量 '..sum..(lines and '  ← → 换线' or '')..'  B 返回'
        if P.font:getWidth(help)>365 then help=help:gsub(' ','') end
    end
    if P.font:getWidth(formula)>355 then formula=formula:gsub(' ','') end
    t(formula,320,301,gold,1,ink,true)
    t(help,320,321,dim)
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
