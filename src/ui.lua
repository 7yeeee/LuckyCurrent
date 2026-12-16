local P = require('src.pixel')
local L = require('src.locale')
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
    settings={button('close',433,23,24,23),button('sound',342,135,98,22),
        button('crt',342,162,98,22),button('full',342,189,98,22),
        button('reset',199,231,116,28),button('mode',322,231,118,28),
        button('rules',199,264,241,25),button('home',199,295,241,28),
        button('language',342,108,98,22)},
    options={button('close',433,26,24,23),button('sound',342,153,98,26),
        button('crt',342,186,98,26),button('full',342,219,98,26),
        button('back',213,272,214,30),button('language',342,56,98,26)},
    leave={button('cancel',208,194,104,30),button('exit',328,194,104,30)},
    confirm={button('cancel',208,194,104,30),button('fresh',328,194,104,30)}
}

for i,rate in ipairs({1,2,4}) do
    for _,page in ipairs({'options','settings'}) do
        local buttons=layout[page]
        buttons[#buttons+1]=button('rate'..rate,273+(i-1)*58,page=='options' and 93 or 51,53,30)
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
    t(label,x,y-1,'e0f4e3',1,nil,false,w-3)
end

function UI.top(a)
    local controls=layout.main
    local x,y,c=face(a,controls[1],'slate')
    book(x-23,y)
    t(a.game.marble and L('玩法','Rules') or a.game.voyage and L('计分表','Scoring') or L('奖励表','Payouts'),x+10,y,white,1,ink)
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
    t(L('余额','Balance'),186,264,'adcece')
    local value=tostring(math.floor(a.display+0.5))
    local scale=#value<=5 and 2 or 1
    local shift=math.floor(P.font:getWidth(value)*scale/2)
    UI.coin(181-shift,284)
    t(value,199,283,gold,scale,'8a3d27',true)

    well(281,254,54,44)
    t(L('投注','Bet'),308,264,'adcece')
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
        t(L('转动中','Spinning'),x,y,c,2,ink,false,110)
    elseif game.balance==0 then
        t(L('再来一局','Retry'),x,y,white,2,'9a2534',true)
    else
        P.poly('9c2334',x-37,y-7,x-23,y+2,x-37,y+11)
        P.poly('ffdf56',x-37,y-10,x-23,y-1,x-37,y+8)
        P.poly('fff4af',x-37,y-10,x-23,y-1,x-35,y-5)
        t(L('旋转','Spin'),x+11,y-1,white,2,'9a2534',true)
    end
    if game.round==0 then
        keycap(239,341,36,L('空格','Space'))
        t(L('旋转','Spin'),277,341,'e2f7e8',1,ink)
        keycap(321,341,20,'←')
        keycap(345,341,20,'→')
        t(L('调整投注','Bet'),388,341,'e2f7e8',1,ink)
    else
        local status = L('第 ','Spin ')..game.round..L(' 轮    ','    ')
        if game.spinning then status=status..L('转动中...','Spinning...')
        elseif game.lastWin>0 then
            status=status..(game.lastMultiplier==Game.pairPayout and L('两枚相同','Pair') or L('三枚相同','Triple'))..
                '   '..game.lastBet..' × '..game.lastMultiplier..' = '..game.lastWin
        elseif game.balance==0 then status=status..L('余额用完了，按空格重新开始','Out of coins. Press Space to restart.')
        else status=status..L('本轮未中奖','No win') end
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
    t(label,x,y,c,1,ink,false,btn.w-8)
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
    t(L('已装入','Equipped'),x+12,y-8,mint,1,ink)
    t(L.name(info),x+12,y+8,white,1,ink,true,100)
    P.spark(gold,x+69,y,3)
end

function UI.popup(a,sprites)
    local page=a.page
    if page=='main' then return end
    if page=='table' then
        local run=a.game.voyage
        panel(34,289,run and L('计分表','Scoring') or L('奖励表','Payouts'))
        option(a,1,'red','×')
        local layout=run and a.game.layout
        local label=run and L('每线三枚，各不相同得 4 分','3 per line. All different = 4 points.') or L('只看中间一行，图案顺序不限','Middle row only, in any order.')
        if run and a.game.selected then label=Cores.board(a.game.core)..L('   ·   三异 4 分','   ·   All different = 4') end
        t(label,320,82,white)
        b('152639',187,95,266,32,4)
        t(L('任意两枚相同','Any pair'),260,111,mint)
        t(run and tostring(Relics.pair) or '×'..Game.pairPayout,384,111,gold,2,ink,true)
        t(L('三枚相同','Triple'),320,143,white)
        for i=1,6 do
            local x=187+((i-1)%2)*135
            local y=156+math.floor((i-1)/2)*38
            b('0e2033',x,y,131,35,3)
            local id=7-i
            for n=0,2 do P.blit(sprites[id],x+16+n*25,y+17,0.60) end
            t(run and tostring(Relics.triples[id]) or '×'..Game.payouts[id],x+102,y+17,gold,2,ink,true)
        end
        local rule=L('每轮只结算最高一项','Only the highest win pays per spin.')
        if run then
            if a.game.core=='cross' then rule=L('左上至右下、中行、左下至右上各算一线','Both diagonals and the middle row score.')
            elseif a.game.core=='cascade' then rule=L('中行对子加上行，三同加上下两行','Mid pair adds top. Triple adds both.')
            elseif a.game.core=='orbit' then rule=L('123、234、341、412 各计一次，四同不翻倍','123, 234, 341, 412. No four-match bonus.')
            elseif layout.cols==4 then rule=L('每行 123 和 234 相加，四枚相同行分翻倍','Add 123 and 234. Four alike double it.')
            elseif layout.rows==3 then rule=L('上下行取相邻格，三行计分后相加','Score all three adjacent rows.')
            elseif layout.lock then rule=L('中排对子自动保留两列，下一转只转其余列','A pair holds two reels for the next spin.')
            else rule=L('每关自动增删转轮图案，改造保留整局','Reel edits last the whole run.') end
        end
        t(run and L('每线得分 = (基础分 + 加分) × 倍率','Line = (Base + Bonus) × Multiplier') or L('返还 = 投注 × 倍率，已含本轮投注','Return = Bet × Multiplier, bet included'),320,282,mint)
        t(rule,320,301,'93b3bf',1,nil,false,264)
    elseif page=='options' or page=='settings' then
        local title=page=='options'
        panel(title and 16 or 10,title and 307 or 333,title and L('游戏设置','Settings') or L('游戏暂停','Paused'))
        option(a,1,'red','×')
        local y=title and 93 or 51
        t(L('游戏速度','Speed'),226,y+13,gold,1,ink,true)
        local rows=layout[page]
        for i,rate in ipairs({1,2,4}) do
            local btn=rows[#rows-3+i]
            local active=rate==a.speed
            if active then b('ffdc64',btn.x-2,y-2,btn.w+4,34,5) end
            option(a,#rows-3+i,active and 'green' or 'slate',rate..'×')
        end
        local failed=a.unsaved or a.langUnsaved
        t(failed and L('未能保存，本次设置仍然有效','Save failed. Settings apply this session.')
            or L('仅加快停轮后的弹珠，计分规则不变','Ball speed only. Scoring stays the same.'),
            320,y+43,failed and 'ff9574' or mint,1,nil,false,258)
        local lang=title and 6 or 9
        t(L('语言  [L]','Language  [L]'),234,rows[lang].y+11,white)
        option(a,lang,'blue',L('English','中文'))
        local toggles={not a.audio.muted,a.crt,(love.window.getFullscreen())}
        for i,label in ipairs({L('音效','Sound'),L('屏幕扫描线','Scanlines'),L('全屏显示','Fullscreen')}) do
            local on=toggles[i]
            t(label,234,rows[i+1].y+11,white)
            option(a,i+1,on and 'green' or 'slate',on and L('开','On') or L('关','Off'))
        end
        if title then
            option(a,5,'blue',L('返回主菜单','Main Menu'))
        else
            r('365672',199,220,241,1)
            option(a,5,'red',L('重新开始','Restart'))
            option(a,6,'blue',a.game.voyage and L('切换经典模式','Classic Mode') or L('切换闯关模式','Challenge'))
            if a.game.voyage then option(a,7,'slate',a.marble and L('切换直计模式  [T]','Direct Scoring  [T]') or L('切换弹珠模式  [T]','Pinball Mode  [T]')) end
            option(a,8,'green',L('返回主菜单','Main Menu'))
        end
    elseif page=='leave' then
        panel(111,138,L('退出游戏','Quit Game'))
        t(L('退出后，本局进度将不会保留。','Quitting ends this run.'),320,167,white)
        option(a,1,'slate',L('取消','Cancel'))
        option(a,2,'red',L('确认退出','Quit'))
    elseif page=='confirm' then
        local changing=a.switch or a.changeRules
        panel(111,138,changing and L('切换模式','Switch Mode') or L('重新开始','Restart'))
        local label=a.game.voyage and L('从第一关重新开始','start at Stage 1') or L('恢复 100 枚金币','reset to 100 coins')
        if a.switch then label=a.game.voyage and L('进入经典金币模式','play Classic Mode') or L('进入六关挑战模式','play Challenge') end
        if a.changeRules then label=a.marble and L('切换到直计模式','use Direct Scoring') or L('切换到弹珠模式','play Pinball Mode') end
        t(L('将清空本局进度，','End this run and ')..label..L('。','?'),320,167,white)
        option(a,1,'slate',L('取消','Cancel'))
        option(a,2,'red',changing and L('确认切换','Switch') or L('确认重开','Restart'))
    end
end

UI.well,UI.face,UI.button,UI.spinButton=well,face,button,layout.main[6]

UI.speaker,UI.gear=speaker,gear
return UI
