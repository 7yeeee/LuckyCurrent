-- Top drums and lower pegboard share the same centreline. Each side rail
-- owns both its painted controls and its pointer hit boxes.
local P=require('src.pixel')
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
    t('第 '..u.stage..' 关',109,19,dim,1,ink)
    t(u.islands[u.stage],109,34,gold,1,ink,true)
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
        t((i-1)*2 ..'关',x,y,'d4b787',1,ink)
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
    t(core.name,92,118,color,1,ink,true)
    heading('装备',147,#u.modules+1,3,gold)
    heading('道具',208,#u.items,u.slots,mint)
    for i,slot in ipairs(slots) do socket(a,icons,i,slot) end
    if u.trial then
        local active=u.drop and u.drop.triggers[u.trial]
        b(a.hover=='trialInfo' and white or active and gold or mint,46,198,52,20,3)
        b(ink,47,199,50,18,3)
        t('试用',61,208,mint,1,ink,true)
        P.blit(icons[u.trial],85,208,.76)
    end
    local used=F.count(u.fusion)
    b(ink,32,301,89,16,3)
    t('融合  '..used..' / '..F.limit,76,309,used==F.limit and gold or mint,1,ink,true)
    frame(6,317,141,36,'496e81')
    Orbs.tray(a)
end

function V.tooltip(a)
    local u=a.game
    if Orbs.tooltip(a,320,(a.hover or ''):match('^bond') and 289 or 148,frame) then return end
    local info,name,y,empty
    if a.hover=='trialInfo' and u.trial then
        info,name,y=R.info[u.trial],'本关试用',208
    elseif a.hover=='coreInfo' then
        info,name,y=Cores.info[u.core],'本局机芯',119
    else
        for i,slot in ipairs(slots) do
            if a.hover==slot.id then
                info=R.info[owned(u,i)]
                name=i==1 and '起始装备' or i<=3 and '船坞装备' or info and '图案道具' or '道具'
                if info and info.kind=='board' then name='弹珠道具' end
                empty=i<=3 and '第 '..(i-1)*2 ..' 关后挑选装备' or '关中补给或过关时任选一件'
                y=slot.y
                break
            end
        end
    end
    if not y then return end
    local color=info and info.color or gold
    local x=244
    local extra=info and u.modNotes and u.modNotes[info.id]
    if info and info.id=='sextant' and u.result then
        local line=u.result.lines and u.result.lines[1] or u.result
        extra=line.targetNote
    end
    frame(x-94,y-36,188,extra and 90 or 72,color)
    q(color,x-94,y-6,x-102,y,x-94,y+6)
    t(name..(info and '  ·  '..info.name or '槽'),x,y-21,color,1,ink,true)
    t(info and M.description(u,info,1) or empty,x,y+1,white)
    t(info and M.description(u,info,2) or '点击查看图鉴',x,y+19,dim)
    if extra then t((info.id=='sextant' and '本转 ' or '本关 ')..extra,x,y+37,mint) end
end

local function readout(a)
    for _,btn in ipairs(buttons) do
        local x,y=UI.face(a,btn,'slate')
        if btn.id=='sound' then UI.speaker(x,y,a.audio.muted)
        elseif btn.id=='settings' then UI.gear(x,y)
        else t(btn.id=='table' and '玩法' or '图鉴',x,y,white,1,ink,true) end
    end
    local u=a.game
    frame(493,37,141,53,'678d98')
    b(ink,497,41,133,45,4)
    local upcoming=u.supply and u.phase=='ready' and u.spins==1
    t(upcoming and '下转补给' or '剩余转数',530,52,upcoming and mint or dim,1,ink)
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
    if u.spinning then
        t('停轮自动出球',563,76,gold,1,ink,true)
    elseif u.supply and u.phase=='ready' and not u.result and not a.previous then
        local kind=u.supply=='reward' and '道具' or u.supply=='trial' and '试用' or '融合'
        t('关中补给 · '..kind,563,76,mint,1,ink)
    elseif u.batch and u.result then
        local seen,n={},0
        for _,ball in ipairs(u.batch) do
            if not seen[ball.symbol] then
                P.blit(Orbs.small(ball),506+8*n,76,1)
                seen[ball.symbol],n=true,n+1
            end
        end
        local countX=math.max(541,514+n*8)
        local energy=M.energy(u.batch)
        t('×'..#u.batch,countX,76,mint,1,ink,true)
        t('能量'..(energy>=1000 and '' or ' ')..energy,math.max(591,countX+40),76,a.hover=='receipt' and white or gold,1,ink,true)
    elseif a.previous and u.autoNote then
        t(u.autoNote,563,76,mint,1,ink)
    else
        local count=u.core=='cascade' and '1~3' or u.core=='orbit' and 4 or (u.layout.cols-2)*u.layout.rows
        t(u.layout.cols..' 列转轮  ·  '..count..' 线',563,76,mint,1,ink)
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
                t(F.colors[from]..'色也算'..F.colors[to]..'色',563,328,M.types[to].color,1,ink,true)
                t(M.types[from].name..' → '..M.types[to].name,563,342,white)
            elseif a.prize then
                local info=R.info[a.prize.id]
                t(u.trial==info.id and '本关试用' or '已装入',563,328,mint,1,ink)
                t(info.name,563,342,info.color,1,ink,true)
            else
                t('自动改造'..(#u.changes>1 and ' · 共 '..#u.changes..' 处' or ''),563,328,dim)
                t(u.autoNote,563,342,mint,1,ink,true)
            end
        else
            P.blit(Sign.sign,563,337,0.49)
        end
        return
    end
    frame(493,317,141,36,hot and white or '608993')
    b(hot and '234357' or ink,497,321,133,28,3)
    if u.phase=='drop' then
        local message=a.hittime<1.25 and R.notice(u.result)
        if message and P.font:getWidth(message)>129 then message=message:gsub(' ','') end
        t(message or '碰撞 '..u.drop.hits..' 次',563,328,mint,1,ink)
        t('+'..u.drop.total..' 分',563,342,gold,1,ink,true)
    else
        t(u.drop and '本转得分' or '上关末转',530,328,dim)
        t('明细 [B]',597,328,hot and white or mint)
        t('+'..last.total..' 分',563,342,gold,1,ink,true)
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

function V.rules(u)
    r('051322',0,0,640,360,0.9)
    frame(21,10,598,335,'efbd65')
    local faces=Orbs.faces()
    t('弹珠出球规则',180,36,gold,2,ink,true)
    local rules={
        quad='左右各算三枚  ·  四同让本行能量翻倍',grid='上中下三行分别出球',
        lock='中排对子自动保留，下一转只换其余列',cross='两条斜线和中行分别出球，中心格共用',
        cascade='中行对子追加上行，三同追加上下行',orbit='四轮首尾相连，各出一组球，四同不翻倍'
    }
    t(rules[u.core] or '每条线单独出球',180,60,white)
    local demos={{1,4,5},{3,2,3},{6,6,6}}
    for i,row in ipairs(demos) do
        local y=87+(i-1)*38
        b(ink,34,y-18,292,35,4)
        for j,id in ipairs(row) do
            P.blit(faces[id],30+j*28,y,0.61)
        end
        t(({'取中间','取对子','出三颗'})[i],166,y,white)
        t('→',206,y,mint,1,ink,true)
        local id=i==1 and row[2] or row[1]
        for k=1,i do P.blit(faces[id],266+(k-(i+1)/2)*24,y,.50) end
    end
    t('能量均分给本线弹珠  ·  每颗独立结算',180,198,white)
    for i,key in ipairs({'peg','lit','bumper'}) do
        local x=85+(i-1)*94
        P.blit(Table.art[key],x-34,220,key=='bumper' and 1 or 1.75)
        t(({'银钉','金钉','弹力鼓'})[i]..' +'..(M.pins[key]*10)..'%',x+9,220,gold,1,ink,true)
    end
    b(ink,33,239,294,26,3)
    t('能量 × (100% + 碰撞增幅) × 落槽倍率',180,252,mint,1,ink,true)
    t('空格拉杆  ·  停轮后从移动出口自动发射',180,284,white)
    t('能量明细 [V]    落袋明细 [B]',180,304,dim)
    t('点击任意位置或按 Esc 返回',180,325,gold,1,ink)
    r('547789',337,24,1,304)
    t('本局融合  '..F.count(u.fusion)..' / '..F.limit,478,36,gold,2,ink,true)
    t('每局限 '..F.limit..' 次，选定后不可更换',478,60,white)
    local fused=Orbs.faces(u.fusion)
    for id,info in ipairs(M.types) do
        local y=84+(id-1)*31
        local to=F.alias(u.fusion,id)
        local other=M.types[to]
        b(ink,348,y-14,259,29,4)
        P.blit(fused[id],365,y,.56)
        t(info.name,400,y,info.color,1,ink,true)
        if other then
            t('→',427,y,gold,1,ink)
            P.blit(faces[to],447,y,.51)
            t(other.name,479,y,other.color,1,ink,true)
            t(other.rule,551,y,white)
        else
            t(F.full(u.fusion) and '单色' or '待融合',462,y,dim)
            t(info.rule,551,y,dim)
        end
    end
    t('融合后可配对、触发道具并获得球技',478,265,mint)
    t('单向生效，颜色不会继续传递',478,282,dim)
    t('进度过半或满 2 转，未过关领补给',478,305,gold)
    t('奇数关选道具  ·  偶数关融合或试用',478,323,white)
end

function V.report(u,icons)
    r('051322',0,0,640,360,0.88)
    frame(38,18,564,320,'efbd65')
    t('落袋明细   +'..u.drop.total,320,45,gold,2,ink,true)
    local devices=u.drop.sim.rules
    local size=#u.drop.records
    local mirror=u.drop.triggers.mirror
    if next(devices) then t('底栏显示触发次数',523,45,dim) end
    for col=0,1 do
        local xx=51+col*275
        if col==0 or size>9 then
            t('能量',xx+51,74,mint)
            t('撞后倍率',xx+111,74,mint)
            t('落槽倍率',xx+171,74,mint)
            t(mirror and '得分+镜像' or '得分',xx+232,74,mint)
        end
    end
    local perColumn=size>9 and math.ceil(size/2) or 9
    for i,rec in ipairs(u.drop.records) do
        local x=51+floor((i-1)/perColumn)*275
        local y=95+(i-1)%perColumn*23
        b(i%2==0 and '1b3549' or ink,x,y-10,263,21,2)
        P.blit(Orbs.small(rec),x+15,y,1.45)
        if rec.child then t('分',x+30,y,mint)
        elseif rec.copy then t('+',x+30,y,mint,1,ink,true) end
        t(tostring(rec.charge),x+51,y,white)
        t(('×%.1f'):format(rec.boost/10),x+113,y,mint)
        t('×'..rec.multiplier,x+171,y,white)
        local text=rec.mirrorPoints and (rec.points-rec.mirrorPoints)..'+'..rec.mirrorPoints or '+'..rec.points
        t(text,x+230,y,gold,1,ink,true)
    end
    local specials={}
    local mirrors=0
    for _,rec in ipairs(u.drop.records) do mirrors=mirrors+(rec.mirrorPoints or 0) end
    for i,event in ipairs({'fork','nova','mirror'}) do
        local n=u.drop.triggers[event]
        if n then specials[#specials+1]=i==3 and '镜像 +'..mirrors or (i==1 and '分裂 ' or '星爆 ')..n..' 次' end
    end
    if size<=9 then
        b('142c40',331,85,251,203,5)
        t('碰撞记录',456,111,mint,1,ink,true)
        for i,key in ipairs({'peg','lit','bumper'}) do
            P.blit(Table.art[key],398,121+i*27,key=='bumper' and 1 or 1.75)
            t(({'银钉','金钉','弹力鼓'})[i]..'   '..u.drop.hitsByKind[key]..' 次',470,121+i*27,white)
        end
        t('总能量  '..M.energy(u.batch),456,241,gold,1,ink)
        t(#specials>0 and table.concat(specials,' · ') or '逐球取整后相加',456,263,dim)
    elseif perColumn<9 then
        local h=203-23*perColumn
        local y=290-floor(h/2)
        b('142c40',51,290-h,538,h,4)
        t('总能量  '..M.energy(u.batch),121,y,gold,1,ink)
        if #specials>0 then
            t(table.concat(specials,'   ·   '),390,y,mint)
        else
            for i,key in ipairs({'peg','lit','bumper'}) do
                local x=121+i*132
                P.blit(Table.art[key],x-45,y,key=='bumper' and 1 or 1.75)
                t(({'银钉','金钉','弹力鼓'})[i]..' '..u.drop.hitsByKind[key]..' 次',x+7,y,white)
            end
        end
    end
    local equipped={}
    for _,id in ipairs(u.items or R.board) do
        if devices[id] then equipped[#equipped+1]=id end
    end
    if u.trial and devices[u.trial] then equipped[#equipped+1]=u.trial end
    local step=#equipped<=5 and 91 or math.floor(540/#equipped)
    for index,id in ipairs(equipped) do
        local info=R.info[id]
        local x=50+(index-1)*step
        local n=u.drop.triggers[id] or 0
        if id==u.trial then b(mint,x-1,300,step,27,3) end
        b(ink,x,301,step-2,25,3)
        P.blit(icons[id],x+11,313,0.76)
        local label=step<90 and '× '..n or info.name..' '..n
        t(label,x+step/2+9,313,n>0 and info.color or dim)
    end
    if #equipped==0 then t('点击或按 Esc 返回',320,314,dim)
    elseif #equipped<=5 then t('[Esc] 返回',551,313,dim) end
end

return V
