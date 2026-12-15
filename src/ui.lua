local P = require('src.pixel')
local Game = require('src.game')
local Relics=require('src.relics')
local Cores=require('src.cores')
local g=love.graphics
local t,r,b,d=P.text,P.rect,P.box,P.disc
local ink,white,gold,mint='0d192c','fff9df','ffda48','94eddf'
local UI={}
local colors={
    blue={'173869','2269a3','2e94d5','69ccf2'},
    red={'73223a','b32536','eb403a','ff8060'},
    slate={'0e2237','233e51','37596a','5c8390'},
    dark={'091520','152737','243f51','38596b'},
    green={'123b48','12776e','189d88','3dc8a1'}
}
local function button(id,x,y,w,h)
    return {id=id,x=x,y=y,w=w,h=h}
end
local layout={
    main={
        button('table',14,14,79,27),button('sound',562,14,28,27),button('settings',597,14,29,27),
        button('minus',244,265,34,31),button('plus',338,265,34,31),button('spin',382,255,122,44),
        button('lever',529,91,45,53)
    },
    table={button('close',436,45,24,23)},
    settings={button('close',433,27,24,23),button('sound',342,126,98,25),
        button('crt',342,157,98,25),button('full',342,188,98,25),
        button('reset',199,231,116,28),button('mode',322,231,118,28),
        button('rules',199,264,241,25),button('home',199,295,241,28)},
    options={button('close',433,49,24,23),button('sound',342,153,98,26),
        button('crt',342,186,98,26),button('full',342,219,98,26),
        button('back',213,264,214,30)},
    leave={button('cancel',208,194,104,30),button('exit',328,194,104,30)},
    confirm={button('cancel',208,194,104,30),button('fresh',328,194,104,30)}
}

for i,rate in ipairs({1,2,4}) do
    for _,page in ipairs({'options','settings'}) do
        local buttons=layout[page]
        buttons[#buttons+1]=button('rate'..rate,273+(i-1)*58,page=='options' and 93 or 68,53,30)
    end
end

local function enabled(a,id)
    local game=a.game
    if game.voyage and (id=='plus' or id=='minus') then return false end
    if id=='spin' or id=='lever' then return not game.spinning end
    if id=='rules' then return game.voyage and not game.spinning end
    if id=='minus' then return not game.spinning and game.balance>0 and game.bet>Game.bets[1] end
    if id=='plus' then
        if game.spinning then return false end
        for _,v in ipairs(Game.bets) do
            if v>game.bet and v<=game.balance then return true end
        end
        return false
    end
    return not ((id=='reset' or id=='mode') and game.spinning)
end

function UI.hit(a,x,y)
    for _,btn in ipairs(layout[a.page]) do
        if x>=btn.x and y>=btn.y and x<btn.x+btn.w and y<btn.y+btn.h and enabled(a,btn.id) then
            return btn.id
        end
    end
    if a.page~='main' and (x<169 or x>471 or y<16 or y>344) then return 'outside' end
end

local function face(a,btn,tone)
    local x,y,w,h=btn.x,btn.y,btn.w,btn.h
    local hot=a.page==(btn.page or 'main') and (a.focus or a.hover)==btn.id
    local down=hot and a.pressed==btn.id or (a.blink==btn.id and a.blinkTime>0)
    local disabled=not enabled(a,btn.id)
    local pal=colors[disabled and 'dark' or tone]
    local shift=down and 3 or (hot and -1 or 0)
    b(ink,x-1,y+1,w+2,h+1,4)
    b(pal[1],x,y+shift,w,h-shift,4)
    b(pal[2],x,y+shift,w,h-3,4)
    b(pal[3],x+1,y+shift,w-2,h-6,3)
    r(pal[4],x+4,y+shift,w-8,2)
    r(pal[4],x+2,y+shift+2,2,3)
    if hot then b('fffdcf',x+1,y+shift,w-2,h-6,3,0.14) end
    return math.floor(x+w/2),math.floor(y+h/2+shift-2),disabled and '7696a0' or white
end

function UI.coin(x,y)
    d('6d3329',x,y+1,9)
    d('e28222',x,y,9)
    d('ffda3b',x,y-1,8)
    d('fff18b',x,y-1,7)
    d('d97321',x,y-1,6)
    d('ffa51b',x,y,5)
    r('ffed69',x-1,y-5,2,9)
    r('fff0a0',x-2,y-4,4,2)
    r('ffea74',x-2,y+2,4,2)
    r('fffcee',x-6,y-7,4,2)
end

local function book(x,y)
    b(ink,x-9,y-5,18,13,1)
    r('ffaf39',x-8,y-6,16,12)
    r('fff2ad',x-7,y-7,6,11)
    r('fff2ad',x+1,y-7,6,11)
    for i=-4,0,3 do
        r('cb702d',x-6,y+i,4,1)
        r('cb702d',x+2,y+i,4,1)
    end
end

local function speaker(x,y,muted)
    r(white,x-8,y-3,5,7)
    P.poly(white,x-5,y-2,x,y-7,x,y+8,x-5,y+3)
    if muted then
        for i=-2,2 do
            r('ff8c68',x+5+i,y+i,2,2)
            r('ff8c68',x+5-i,y+i,2,2)
        end
    else
        r(white,x+3,y-2,2,5)
        r(white,x+7,y-3,2,7)
        r(white,x+5,y-5,2,2)
        r(white,x+5,y+4,2,2)
    end
end

local function gear(x,y)
    d(white,x,y,6)
    for i=0,7 do
        r(white,x-1+math.floor(6.6*math.sin(i*math.pi/4)+0.5),y-1+math.floor(6.6*math.cos(i*math.pi/4)+0.5),3,3)
    end
    d('254659',x,y,3)
end

local function well(x,y,w,h)
    b('59788a',x,y+1,w,h,4)
    b('0c1729',x,y,w,h,4)
    b('16273a',x+2,y+3,w-4,h-5,3)
end

local function keycap(x,y,w,label)
    b('091a29',x-w/2-1,y-9,w+2,20,3)
    b('729798',x-w/2,y-9,w,17,2)
    b('1a3844',x-w/2+1,y-8,w-2,15,2)
    t(label,x,y-1,'e0f4e3')
end

function UI.top(a)
    local controls=layout.main
    local x,y,c=face(a,controls[1],'slate')
    book(x-23,y)
    t(a.game.marble and '玩法' or a.game.voyage and '计分表' or '奖励表',x+10,y,white,1,ink)
    x,y=face(a,controls[2],'slate')
    speaker(x,y,a.audio.muted)
    x,y=face(a,controls[3],'slate')
    gear(x,y)
end

function UI.deck(a)
    local game=a.game
    local controls=layout.main
    local x,y,c
    UI.top(a)
    well(137,255,97,43)
    t('余额',186,264,'adcece')
    local value=tostring(math.floor(a.display+0.5))
    local scale=#value<=5 and 2 or 1
    local shift=math.floor(P.font:getWidth(value)*scale/2)
    UI.coin(181-shift,284)
    t(value,199,283,gold,scale,'8a3d27',true)

    well(281,254,54,44)
    t('投注',308,264,'adcece')
    t(tostring(game.bet),308,283,white,2,'385779',true)
    for i=4,5 do
        x,y,c=face(a,controls[i],'blue')
        r('204265',x-8,y,16,4)
        r(c,x-8,y-2,16,4)
        if i==5 then
            r('204265',x-2,y+2,4,8)
            r(c,x-2,y-8,4,16)
        end
    end

    x,y,c=face(a,controls[6],'red')
    if game.spinning then
        t('转动中',x,y,c,2,ink)
    elseif game.balance==0 then
        t('再来一局',x,y,white,2,'9a2534',true)
    else
        P.poly('9c2334',x-37,y-7,x-23,y+2,x-37,y+11)
        P.poly('ffdf56',x-37,y-10,x-23,y-1,x-37,y+8)
        P.poly('fff4af',x-37,y-10,x-23,y-1,x-35,y-5)
        t('旋转',x+11,y-1,white,2,'9a2534',true)
    end
    if game.round==0 then
        keycap(239,341,36,'空格')
        t('旋转',277,341,'e2f7e8',1,ink)
        keycap(321,341,20,'←')
        keycap(345,341,20,'→')
        t('调整投注',388,341,'e2f7e8',1,ink)
    else
        local status = '第 '..game.round..' 轮    '
        if game.spinning then status=status..'转动中...'
        elseif game.lastWin>0 then
            status=status..(game.lastMultiplier==Game.pairPayout and '两枚相同' or '三枚相同')..
                '   '..game.lastBet..' × '..game.lastMultiplier..' = '..game.lastWin
        elseif game.balance==0 then status=status..'余额用完了，按空格重新开始'
        else status=status..'本轮未中奖' end
        local w=P.font:getWidth(status)+36
        b(ink,math.floor(320-w/2),330,w,22,6,0.82)
        t(status,320,341,game.lastWin>0 and gold or white,1,ink)
    end
end

local function panel(y,h,title)
    local w,ht=g.getCanvas():getDimensions()
    r('061222',320-w/2,180-ht/2,w,ht,0.75)
    b(ink,167,y,306,h+6,10)
    b('bb602b',170,y+2,300,h,8)
    b('ffdf76',170,y,300,h-3,8)
    b(ink,173,y+3,294,h-9,6)
    b('304d60',175,y+5,290,h-13,5)
    b('1c3447',177,y+8,286,h-17,4)
    t(title,320,y+22,gold,2,'9d4124',true)
end
local function option(a,i,tone,label)
    local btn=layout[a.page][i]
    btn.page=a.page
    local x,y,c=face(a,btn,tone)
    t(label,x,y,c,1,ink)
end

-- A small, non-interactive notice for the equipment picked up en route.
function UI.notice(a,icons)
    local id=a.prize.id
    local info=Cores.info[id] or Relics.info[id]
    local x=320
    local y=89-math.floor(8*math.max(0,1-a.prize.time*4))
    b(ink,x-95,y-23,190,50,6)
    b(info.color,x-93,y-21,186,44,5)
    b('15364d',x-91,y-19,182,40,4)
    P.blit(icons[id],x-64,y+1,Cores.info[id] and 0.88 or 1.4)
    t('已装入',x+12,y-8,mint,1,ink)
    t(info.name,x+12,y+8,white,1,ink,true)
    P.spark(gold,x+69,y,3)
end

function UI.popup(a,sprites)
    local page=a.page
    if page=='main' then return end
    if page=='table' then
        local run=a.game.voyage
        panel(34,289,run and '计分表' or '奖励表')
        option(a,1,'red','×')
        local layout=run and a.game.layout
        local label=run and '每线三枚，各不相同得 4 分' or '只看中间一行，图案顺序不限'
        if run and a.game.selected then label=Cores.board(a.game.core)..'   ·   三异 4 分' end
        t(label,320,82,white)
        b('152639',187,95,266,32,4)
        t('任意两枚相同',260,111,mint)
        t(run and tostring(Relics.pair) or '×'..Game.pairPayout,384,111,gold,2,ink,true)
        t('三枚相同',320,143,white)
        for i=1,6 do
            local x=187+((i-1)%2)*135
            local y=156+math.floor((i-1)/2)*38
            b('0e2033',x,y,131,35,3)
            local id=7-i
            for n=0,2 do P.blit(sprites[id],x+16+n*25,y+17,0.60) end
            t(run and tostring(Relics.triples[id]) or '×'..Game.payouts[id],x+102,y+17,gold,2,ink,true)
        end
        local rule='每轮只结算最高一项'
        if run then
            if a.game.core=='cross' then rule='左上至右下、中行、左下至右上各算一线'
            elseif a.game.core=='cascade' then rule='中行对子加上行，三同加上下两行'
            elseif a.game.core=='orbit' then rule='123、234、341、412 各计一次，四同不翻倍'
            elseif layout.cols==4 then rule='每行 123 和 234 相加，四枚相同行分翻倍'
            elseif layout.rows==3 then rule='上下行取相邻格，三行计分后相加'
            elseif layout.lock then rule='中排对子自动保留两列，下一转只转其余列'
            else rule='每关自动增删转轮图案，改造保留整局' end
        end
        t(run and '每线得分 = (基础分 + 加分) × 倍率' or '返还 = 投注 × 倍率，已含本轮投注',320,282,mint)
        t(rule,320,301,'93b3bf')
    elseif page=='options' or page=='settings' then
        local title=page=='options'
        panel(title and 38 or 16,title and 278 or 327,title and '游戏设置' or '游戏暂停')
        option(a,1,'red','×')
        local y=title and 93 or 68
        t('游戏速度',226,y+13,gold,1,ink,true)
        local rows=layout[page]
        for i,rate in ipairs({1,2,4}) do
            local btn=rows[#rows-3+i]
            local active=rate==a.speed
            if active then b('ffdc64',btn.x-2,y-2,btn.w+4,34,5) end
            option(a,#rows-3+i,active and 'green' or 'slate',rate..'×')
        end
        t(a.unsaved and '未能保存，本次设置仍然有效' or '仅加快停轮后的弹珠，计分规则不变',320,y+43,a.unsaved and 'ff9574' or mint)
        local toggles={not a.audio.muted,a.crt,(love.window.getFullscreen())}
        for i,label in ipairs({'音效','屏幕扫描线','全屏显示'}) do
            local on=toggles[i]
            t(label,234,rows[i+1].y+11,white)
            option(a,i+1,on and 'green' or 'slate',on and '开' or '关')
        end
        if title then
            option(a,5,'blue','返回主菜单')
        else
            r('365672',199,220,241,1)
            option(a,5,'red','重新开始')
            option(a,6,'blue',a.game.voyage and '切换经典模式' or '切换闯关模式')
            if a.game.voyage then option(a,7,'slate',a.marble and '切换直计模式  [T]' or '切换弹珠模式  [T]') end
            option(a,8,'green','返回主菜单')
        end
    elseif page=='leave' then
        panel(111,138,'退出游戏')
        t('退出后，本局进度将不会保留。',320,167,white)
        option(a,1,'slate','取消')
        option(a,2,'red','确认退出')
    elseif page=='confirm' then
        local changing=a.switch or a.changeRules
        panel(111,138,changing and '切换模式' or '重新开始')
        local label=a.game.voyage and '从第一关重新出发' or '恢复 100 枚金币'
        if a.switch then label=a.game.voyage and '进入经典金币模式' or '进入六关挑战模式' end
        if a.changeRules then label=a.marble and '切换到直计模式' or '切换到弹珠模式' end
        t('将清空本局进度，'..label..'。',320,167,white)
        option(a,1,'slate','取消')
        option(a,2,'red',changing and '确认切换' or '确认重开')
    end
end

UI.well,UI.face,UI.button,UI.spinButton=well,face,button,layout.main[6]

UI.speaker,UI.gear=speaker,gear
return UI
