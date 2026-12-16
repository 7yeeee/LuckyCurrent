-- Top drums and lower pegboard share the same centreline. Each side rail
-- owns both its painted controls and its pointer hit boxes.
local P=require('src.pixel')
local L=require('src.locale')
local UI=require('src.ui')
local M=require('src.marbles')
local R=require('src.relics')
local Cores=require('src.cores')
local Table=require('src.pin_table')
local Sign=require('src.marquee')
local Slot=require('src.compact_slot')
local Lever=require('src.pull_lever')
local Orbs=require('src.orb_ui')
local F=require('src.fusion')
local V={reset=Table.reset,update=Table.update}
function V.build(sprites)
    Table.build(sprites)
    Orbs.build(Table.art.orbs)
    Slot.build()
    Lever.build()
end
local t,r,b,d,q=P.text,P.rect,P.box,P.disc,P.poly
local ink,white,gold,mint,dim='0c1b2e','fff8da','ffdc50','79efd2','acd3dd'
local floor=math.floor
local function frame(x,y,w,h,c)
    b(ink,x-1,y-1,w+2,h+5,7)
    b('192d40',x,y+3,w,h,6)
    b(c,x,y,w,h,6)
    b(ink,x+2,y+2,w-4,h-4,5)
    b('233f53',x+3,y+3,w-6,h-6,4)
end

local buttons={
    UI.button('table',493,5,39,27),UI.button('collection',535,5,39,27),
    UI.button('sound',577,5,27,27),UI.button('settings',607,5,27,27)
}
local slots={
    {id='gear',x=34,y=176},{id='module1',x=76,y=176},{id='module2',x=118,y=176},
}
for i=1,8 do
    slots[#slots+1]={id='item'..i,x=28+((i-1)%4)*32,y=i<=4 and 238 or 278}
end
local function inside(x,y,l,u,w,h) return x>=l and y>=u and x<l+w and y<u+h end
local function owned(u,i)
    if i==1 then return u.gear end
    if i<=3 then return u.modules[i-1] end
    return u.items[i-3]
end

local function reportDrop(a)
    local u=a.game
    if u.spinning or u.phase=='drop' then return end
    return u.drop or (a.previous and a.previous.drop)
end

function V.hit(a,x,y)
    local u=a.game
    for _,btn in ipairs(buttons) do
        if inside(x,y,btn.x,btn.y,btn.w,btn.h) then return btn.id end
    end
    local pull=Lever.hit(a,x,y) or Slot.hit(a,x,y) or Orbs.hit(x,y)
    if pull then return pull end
    if u.result and not u.spinning and inside(x,y,493,64,141,27) then return 'receipt' end
    if reportDrop(a) and inside(x,y,493,318,141,37) then return 'report' end
    if inside(x,y,10,100,132,37) then return 'coreInfo' end
    if u.trial and inside(x,y,46,197,52,22) then return 'trialInfo' end
    for i,slot in ipairs(slots) do
        local half=i<=3 and 19 or 15
        if inside(x,y,slot.x-half,slot.y-half,half*2,half*2) then return slot.id end
    end
end

local function island(u,islands)
    local score=u.banked+(u.drop and u.drop.total or 0)
    frame(6,5,141,85,'75acb8')
    b(ink,10,9,132,46,4)
    P.blit(islands[u.stage],45,32,.76)
    t(L('第 '..u.stage..' 关','Stage '..u.stage),109,19,dim,1,ink)
    t(L.island(u.stage),109,34,gold,1,ink,true,60)
    for i=1,6 do
        local x=84+i*7
        d(i==u.stage and gold or i<u.stage and mint or '44607a',x,47,2)
        if i==u.stage then r(white,x-1,46,2,1) end
    end
    local label=score..' / '..u.target
    if P.font:getWidth(label)*2>128 then label=score..'/'..u.target end
    local scale=P.font:getWidth(label)*2<=128 and 2 or 1
    t(label,76,67,score>=u.target and gold or white,scale,ink,true)
    b(ink,13,80,127,6,2)
    local w=floor(123*math.min(1,score/u.target))
    if w>0 then
        r(mint,15,81,w,3)
        r('c7ffea',15,81,w,1)
    end
    if u.supply and u.score<u.target then
        r(gold,75,79,3,7)
        P.spark('fff7ba',76,82,3)
    end
end

local function heading(label,y,n,limit,col)
    r('486878',49,y,45,1)
    r('152f44',49,y+1,45,1)
    t(label,31,y,col,1,ink,true)
    t(n..' / '..limit,117,y,dim,1,ink)
end

local function socket(a,icons,i,slot)
    local u,x,y=a.game,slot.x,slot.y
    local id=owned(u,i)
    local hot=a.hover==slot.id
    local new=id and a.prize and a.prize.id==id
    local on=id and (new or (u.result and u.result.active[id] and not u.spinning)
        or (u.drop and u.drop.triggers[id]))
    local rim=hot and white or on and gold or id and R.info[id].color or i<=3 and '936341' or '496b80'
    local size=i<=3 and 19 or 15
    b('091627',x-size-1,y-size,2*size+2,2*size+2,5)
    b(rim,x-size,y-size,2*size,2*size,4)
    b(on and '643228' or ink,x-size+2,y-size+2,2*size-4,2*size-4,3)
    b(on and '86462a' or hot and '2b485c' or '192d43',x-size+4,y-size+4,2*size-8,2*size-8,3)
    if id then
        P.blit(icons[id],x,y,i==1 and .8 or i<=3 and 1.31 or 1.08)
        if on then P.spark(white,x+12,y-13,3+floor(1.3*math.sin(a.time*5))) end
    elseif i<=3 then
        t(L((i-1)*2 ..'关','St. '..(i-1)*2),x,y,'d4b787',1,ink)
    else
        q('426177',x,y-6,x+6,y,x,y+6,x-6,y)
        q('192d43',x,y-3,x+3,y,x,y+3,x-3,y)
    end
end

local function inventory(a,icons)
    local u=a.game
    frame(6,97,141,212,'567d91')
    local core=Cores.info[u.core]
    local color=a.hover=='coreInfo' and white or core.color
    b(color,11,102,131,34,4)
    b('221c3a',12,103,129,32,4)
    P.blit(icons[u.core],32,119,.76)
    if u.core=='standard' and u.unlocked==0 then
        t(L.name(core),93,112,color,1,ink,true,84)
        t(L('首通解锁四轴','Win for Quad'),93,126,gold,1,ink,nil,84)
    else
        t(L.name(core)..L('',' Core'),92,118,color,1,ink,true,82)
    end
    heading(L('装备','Gear'),147,#u.modules+1,3,gold)
    heading(L('道具','Items'),208,#u.items,u.slots,mint)
    for i,slot in ipairs(slots) do socket(a,icons,i,slot) end
    if u.trial then
        local active=u.drop and u.drop.triggers[u.trial]
        b(a.hover=='trialInfo' and white or active and gold or mint,46,198,52,20,3)
        b(ink,47,199,50,18,3)
        t(L('试用','Trial'),61,208,mint,1,ink,true,26)
        P.blit(icons[u.trial],85,208,.76)
    end
    local used=F.count(u.fusion)
    b(ink,32,301,89,16,3)
    t(L('融合  ','Fusion  ')..used..' / '..F.limit,76,309,used==F.limit and gold or mint,1,ink,true)
    frame(6,317,141,36,'496e81')
    Orbs.tray(a)
end

function V.tooltip(a)
    local u=a.game
    if Orbs.tooltip(a,320,(a.hover or ''):match('^bond') and 289 or 148,frame) then return end
    local info,name,y,empty
    if a.hover=='trialInfo' and u.trial then
        info,name,y=R.info[u.trial],L('本关试用','Trial'),208
    elseif a.hover=='coreInfo' then
        info,name,y=Cores.info[u.core],L('本局机芯','Core'),119
    else
        for i,slot in ipairs(slots) do
            if a.hover==slot.id then
                info=R.info[owned(u,i)]
                name=i==1 and L('起始装备','Starter Gear') or i<=3 and L('进阶装备','Pro Gear')
                    or info and L('图案道具','Reel Item') or L('道具','Item')
                if info and info.kind=='board' then name=L('弹珠道具','Pinball Item') end
                empty=i<=3 and L('第 '..(i-1)*2 ..' 关后挑选装备','Pick Gear after Stage '..(i-1)*2)
                    or L('关中补给或过关时任选一件','Pick mid-Stage or on clear')
                y=slot.y
                break
            end
        end
    end
    if not y then return end
    local color=info and info.color or gold
    local x=244
    local extra=info and u.modNotes and L.modNote(u,info.id)
    if a.hover=='coreInfo' and u.core=='standard' and u.unlocked==0 then
        extra=L('首次打通六关解锁四轴机芯','Clear 6 stages for Quad')
    elseif info and info.id=='sextant' and u.result then
        local line=u.result.lines and u.result.lines[1] or u.result
        extra=line.targetNote and L('本转 ','This Spin  ')..L.note(line.targetNote)
    elseif extra then
        extra=L('本关 ','This Stage  ')..extra
    end
    frame(x-94,y-36,188,extra and 90 or 72,color)
    q(color,x-94,y-6,x-102,y,x-94,y+6)
    t(name..(info and L('  ·  ',' · ')..L.name(info) or L('槽',' Slot')),x,y-21,color,1,ink,true,176)
    t(info and M.description(u,info,1) or empty,x,y+1,white,1,nil,nil,176)
    t(info and M.description(u,info,2) or L('点击查看图鉴','Click to open the guide'),x,y+19,dim,1,nil,nil,176)
    if extra then t(extra,x,y+37,mint,1,nil,nil,176) end
end

local function readout(a)
    for _,btn in ipairs(buttons) do
        local x,y=UI.face(a,btn,'slate')
        if btn.id=='sound' then UI.speaker(x,y,a.audio.muted)
        elseif btn.id=='settings' then UI.gear(x,y)
        else t(btn.id=='table' and L('玩法','Rules') or L('图鉴','Guide'),x,y,white,1,ink,true) end
    end
    local u=a.game
    frame(493,37,141,53,'678d98')
    b(ink,497,41,133,45,4)
    local upcoming=u.supply and u.phase=='ready' and u.spins==1
    t(upcoming and L('下转补给','Loot next') or L('剩余转数','Spins left'),530,52,upcoming and mint or dim,1,ink)
    t((u.maxSpins-u.spins)..' / '..u.maxSpins,598,52,gold,1,ink,true)
    for i=1,u.maxSpins do
        local x=501+floor(127*(i-1)/u.maxSpins)
        local w=floor(127/u.maxSpins)-3
        local on=i<=u.maxSpins-u.spins
        b(on and 'ff9334' or '284154',x,61,w,5,1)
        if on then
            r('ffd74b',x+1,62,w-2,2)
            r('fffaa8',x+1,61,w-2,1)
        end
    end
    local base=u.layout.cols*u.layout.rows
    if u.spinning then
        t(L('每格一球  ·  同色加球','One each + matches'),563,76,gold,1,ink,true)
    elseif u.supply and u.phase=='ready' and not u.result and not a.previous then
        local kind=u.supply=='reward' and L('道具','Item') or u.supply=='trial' and L('试用','Trial') or L('融合','Fusion')
        t(L('关中补给 · ','Supply · ')..kind,563,76,mint,1,ink)
    elseif u.batch and u.result then
        -- The queue grows on a fork. All extras, including copies and
        -- children, must agree with the live count on the lever panel.
        local total=#u.batch
        local count=total>base and base..'+'..(total-base)..'='..total or tostring(base)
        count=count..L(' 颗',' balls')
        local w=math.max(62,P.font:getWidth(count))
        t(count,501+w/2,76,mint,1,ink,true)
        local energy=M.energy(u.batch)
        local label=L('能量 ','Energy ')..energy
        local space=122-w
        if P.font:getWidth(label)>space then label=L('能量','E ')..energy end
        t(label,627-space/2,76,a.hover=='receipt' and white or gold,1,ink,true,space)
    elseif a.previous and u.autoNote then
        t(L.autoNote(u),563,76,mint,1,ink,nil,126)
    else
        t(L('基础 '..base..' 颗  ·  同色加球',base..' base + match bonus'),563,76,mint,1,ink)
    end
end

local function status(a)
    local u=a.game
    local last=reportDrop(a)
    local hot=a.hover=='report'
    if (a.fused or a.prize or not last) and u.phase~='drop' then
        if a.fused or a.prize or (not u.spinning and u.changes and u.changes[1]) then
            frame(493,317,141,36,'496e81')
            b(ink,497,321,133,28,3)
            if a.fused then
                local from,to=a.fused.from,a.fused.to
                t(L(F.colors[from]..'色也算'..F.colors[to]..'色',L.color(from)..' counts as '..L.color(to)),
                    563,328,M.types[to].color,1,ink,true,126)
                t(L.ball(from)..' → '..L.ball(to),563,342,white)
            elseif a.prize then
                local info=R.info[a.prize.id]
                t(u.trial==info.id and L('本关试用','Trial this Stage') or L('已装入','Equipped'),563,328,mint,1,ink)
                t(L.name(info),563,342,info.color,1,ink,true)
            else
                t(L('自动改造','Auto-upgrade')..(#u.changes>1 and L(' · 共 '..#u.changes..' 处',' ×'..#u.changes) or ''),563,328,dim)
                t(L.autoNote(u),563,342,mint,1,ink,true,126)
            end
        else
            P.blit(Sign.sign,563,337,0.49)
        end
        return
    end
    frame(493,317,141,36,hot and white or '608993')
    b(hot and '234357' or ink,497,321,133,28,3)
    if u.phase=='drop' then
        local message=a.hittime<1.25 and L.notice(u.result)
        if message and not L.en() and P.font:getWidth(message)>129 then message=message:gsub(' ','') end
        t(message or L('碰撞 '..u.drop.hits..' 次','Hits  '..u.drop.hits),563,328,mint,1,ink,nil,126)
        t('+'..u.drop.total..L(' 分',' pts'),563,342,gold,1,ink,true)
    else
        t(u.drop and L('本转得分','This Spin') or L('上关末转','Last Spin'),530,328,dim)
        t(L('明细 [B]','Stats [B]'),597,328,hot and white or mint)
        t('+'..last.total..L(' 分',' pts'),563,342,gold,1,ink,true)
    end
end

function V.draw(a,sprites,pull,icons,islands)
    Slot.draw(a,Orbs.faces(a.game.fusion))
    Table.draw(a)
    Slot.feed(a)
    island(a.game,islands)
    inventory(a,icons)
    readout(a)
    Lever.draw(a,pull)
    status(a)
end

local pins={'银钉','金钉','弹力鼓'}
local pinsEn={'Silver Peg','Gold Peg','Bumper'}
local function pinName(i) return L(pins[i],pinsEn[i]) end

function V.rules(u)
    r('051322',0,0,640,360,0.9)
    frame(21,10,598,335,'efbd65')
    local faces=Orbs.faces()
    t(L('弹珠出球规则','How balls drop'),180,32,gold,2,ink,true)
    local base=u.layout.cols*u.layout.rows
    t(L('每格一球，基础 '..base..' 颗  ·  每条线单独加球',
        base..' balls, one per cell. Each line can add more.'),180,54,white,1,nil,nil,290)
    local demos={{1,4,5},{3,2,3},{6,6,6}}
    local labels=L({'三异','对子 +1','三同 +2'},{'No match','Pair +1','Triple +2'})
    for i,row in ipairs(demos) do
        local y=80+(i-1)*37
        b(ink,34,y-17,292,34,4)
        for j,id in ipairs(row) do
            P.blit(faces[id],50+(j-1)*22,y,.47)
            P.blit(faces[id],190+(j-1)*21,y,.45)
        end
        t(labels[i],136,y,i==1 and white or gold,1,nil,nil,54)
        t('→',171,y,mint,1,ink,true)
        if i>1 then
            local w=(i-1)*21+3
            b(gold,243,y-12,w,25,4)
            b('583637',244,y-11,w-2,23,3)
            for j=1,i-1 do P.blit(faces[row[1]],255+(j-1)*21,y,.45) end
        end
        t('×'..(i+2),306,y,mint,1,ink,true)
    end
    local rules={
        standard=L('中排三颗算一线，停轮后全部发射','All three middle balls drop when reels stop.'),
        quad=L('算 123、234 两线，四同能量翻倍','Lines 123 and 234. Match 4 for double Energy.'),
        grid=L('上中下三行各算一线，分别加球','Each row awards its own bonus balls.'),
        lock=L('对子会自动锁定两列，保留到下一转','A pair locks both reels for the next spin.'),
        cross=L('中行与两条斜线加球，线外每球 4 能量','Mid row + diagonals. Other cells get 4 Energy.'),
        cascade=L('中排对子加算上行，三同加算上下行，其余球 4 能量','Pair adds top, triple both. Other cells get 4.'),
        orbit=L('四轮首尾相接算四线，四同不翻倍','4 looping lines. Matching 4 gives no doubling.')
    }
    t(rules[u.core],180,184,white,1,nil,nil,290)
    t(L('每球获得整条线的能量，共用格取最高值',
        'Full Energy per ball. Shared cells use the max.'),180,202,mint,1,nil,nil,290)
    for i,key in ipairs({'peg','lit','bumper'}) do
        local x=85+(i-1)*94
        P.blit(Table.art[key],x-34,220,key=='bumper' and 1 or 1.75)
        local label=L(pins[i],({'Silver','Gold','Bumper'})[i])
        t(label..' +'..(M.pins[key]*10)..'%',x+9,220,gold,1,ink,true,68)
    end
    b(ink,33,239,294,26,3)
    t(L('能量 × (100% + 碰撞增幅) × 落槽倍率','Energy × (100% + hit bonus) × Bin multiplier'),180,252,mint,1,ink,true)
    t(L('空格拉杆  ·  停轮后从移动出口自动发射','Space to Spin. Balls drop when reels stop.'),180,284,white)
    t(L('能量明细 [V]    落袋明细 [B]','Energy details [V]    Ball stats [B]'),180,304,dim)
    t(L('点击任意位置或按 Esc 返回','Click anywhere or press Esc to return'),180,325,gold,1,ink)
    r('547789',337,24,1,304)
    t(L('本局融合  ','Fusions  ')..F.count(u.fusion)..' / '..F.limit,478,36,gold,2,ink,true)
    t(L('每局限 '..F.limit..' 次，选定后不可更换','Limit '..F.limit..' per run. Choices are final.'),478,60,white)
    local fused=Orbs.faces(u.fusion)
    for id,info in ipairs(M.types) do
        local y=84+(id-1)*31
        local to=F.alias(u.fusion,id)
        local other=M.types[to]
        b(ink,348,y-14,259,29,4)
        P.blit(fused[id],365,y,.56)
        t(L.ball(id),400,y,info.color,1,ink,true,42)
        if other then
            t('→',427,y,gold,1,ink)
            P.blit(faces[to],447,y,.51)
            t(L.ball(to),479,y,other.color,1,ink,true,38)
            t(L.rule(to),551,y,white,1,nil,nil,96)
        else
            t(F.full(u.fusion) and L('单色','Single') or L('待融合','Unfused'),462,y,dim)
            t(L.rule(id),551,y,dim,1,nil,nil,96)
        end
    end
    t(L('融合后可配对、触发道具并获得球技','Match, trigger Items and use both skills.'),478,265,mint)
    t(L('单向生效，颜色不会继续传递','Fusion is one-way. Colors never chain.'),478,282,dim)
    t(L('进度过半或满 2 转，未过关领补给','Supply at 50% or 2 Spins if still playing.'),478,305,gold)
    t(L('奇数关选道具  ·  偶数关融合或试用','Odd Stages · Item   Even · Fusion/Trial'),478,323,white)
end

function V.report(u,icons)
    r('051322',0,0,640,360,0.88)
    frame(38,18,564,320,'efbd65')
    t(L('落袋明细   +','Ball stats   +')..u.drop.total,320,45,gold,2,ink,true,265)
    local devices=u.drop.sim.rules
    local size=#u.drop.records
    local mirror=u.drop.triggers.mirror
    local bonus,items=0,0
    for _,rec in ipairs(u.drop.records) do
        if rec.bonus then bonus=bonus+1
        elseif rec.child or rec.copy then items=items+1 end
    end
    local base=size-bonus-items
    t(L('转轮 '..base..'  ·  同色 +'..bonus,base..' base · +'..bonus..' match'),116,36,mint,1,nil,nil,130)
    t(L('道具 +'..items..'  ·  共 '..size..' 颗','Items +'..items..' · '..size..' balls'),116,53,white,1,nil,nil,130)
    if size>16 then t(L('总能量 ','Energy ')..M.energy(u.batch),523,36,gold,1,nil,nil,130) end
    if next(devices) then t(L('底栏显示触发次数','Trigger counts below'),523,size>16 and 53 or 45,dim) end
    for col=0,1 do
        local xx=51+col*275
        if col==0 or size>9 then
            t(L('能量','Energy'),xx+51,74,mint)
            t(L('撞后倍率','Hits'),xx+111,74,mint)
            t(L('落槽倍率','Bin'),xx+171,74,mint)
            t(mirror and L('得分+镜像','Pts+Mirror') or L('得分','Score'),xx+232,74,mint)
        end
    end
    local perColumn=size>9 and math.ceil(size/2) or 9
    for i,rec in ipairs(u.drop.records) do
        local x=51+floor((i-1)/perColumn)*275
        local y=95+(i-1)%perColumn*23
        b(i%2==0 and '1b3549' or ink,x,y-10,263,21,2)
        P.blit(Orbs.small(rec),x+15,y,1.45)
        if rec.child then t(L('分','S'),x+30,y,mint)
        elseif rec.copy then t(L('双','T'),x+30,y,mint)
        elseif rec.bonus then t('+',x+30,y,gold,1,ink,true) end
        t(tostring(rec.charge),x+53,y,white,1,nil,nil,32)
        t(('×%.1f'):format(rec.boost/10),x+113,y,mint)
        t('×'..rec.multiplier,x+171,y,white)
        local text=rec.mirrorPoints and (rec.points-rec.mirrorPoints)..'+'..rec.mirrorPoints or '+'..rec.points
        t(text,x+230,y,gold,1,ink,true,64)
    end
    local specials={}
    local mirrors=0
    for _,rec in ipairs(u.drop.records) do mirrors=mirrors+(rec.mirrorPoints or 0) end
    for i,event in ipairs({'fork','nova','mirror'}) do
        local n=u.drop.triggers[event]
        if n then
            specials[#specials+1]=i==3 and L('镜像 +','Mirror +')..mirrors
                or (i==1 and L('分裂 ','Split ') or L('星爆 ','Starburst '))..n..L(' 次','')
        end
    end
    if size<=9 then
        b('142c40',331,85,251,203,5)
        t(L('碰撞记录','Hit totals'),456,111,mint,1,ink,true)
        for i,key in ipairs({'peg','lit','bumper'}) do
            P.blit(Table.art[key],398,121+i*27,key=='bumper' and 1 or 1.75)
            t(pinName(i)..'   '..u.drop.hitsByKind[key]..L(' 次',''),470,121+i*27,white)
        end
        t(L('总能量  ','Total Energy  ')..M.energy(u.batch),456,241,gold,1,ink)
        t(#specials>0 and table.concat(specials,' · ') or L('逐球取整后相加','Each ball is rounded before adding.'),456,263,dim,1,nil,nil,242)
    elseif perColumn<9 then
        local h=203-23*perColumn
        local y=290-floor(h/2)
        b('142c40',51,290-h,538,h,4)
        t(L('总能量  ','Total Energy  ')..M.energy(u.batch),121,y,gold,1,ink)
        if #specials>0 then
            t(table.concat(specials,'   ·   '),390,y,mint)
        else
            for i,key in ipairs({'peg','lit','bumper'}) do
                local x=121+i*132
                P.blit(Table.art[key],x-45,y,key=='bumper' and 1 or 1.75)
                t(pinName(i)..' '..u.drop.hitsByKind[key]..L(' 次',''),x+7,y,white)
            end
        end
    end
    local equipped={}
    for _,id in ipairs(u.items or R.board) do
        if devices[id] then equipped[#equipped+1]=id end
    end
    if u.trial and devices[u.trial] then equipped[#equipped+1]=u.trial end
    local step=#equipped<=5 and floor(455/math.max(3,#equipped)) or floor(540/#equipped)
    for index,id in ipairs(equipped) do
        local info=R.info[id]
        local x=50+(index-1)*step
        local n=u.drop.triggers[id] or 0
        if id==u.trial then b(mint,x-1,300,step,27,3) end
        b(ink,x,301,step-2,25,3)
        P.blit(icons[id],x+11,313,0.76)
        local label=step<90 and '× '..n or L.name(info)..' '..n
        t(label,x+step/2+9,313,n>0 and info.color or dim,1,nil,nil,step-25)
    end
    if #equipped==0 then t(L('点击或按 Esc 返回','Click or press Esc to return'),320,314,dim)
    elseif #equipped<=5 then t(L('[Esc] 返回','Back [Esc]'),551,313,dim) end
end

return V
