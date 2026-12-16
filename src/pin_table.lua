-- All peg and slot coordinates come from the fixed-step simulation.
local P=require('src.pixel')
local L=require('src.locale')
local Board=require('src.pegboard')
local FX=require('src.board_fx')
local M=require('src.marbles')
local T={x=170,y=108}
local t,r,b,d,q=P.text,P.rect,P.box,P.disc,P.poly
local ink,gold,mint,white='071828','ffdc52','63ffd4','fff9dc'
local floor=math.floor
local art,bed
local colours={peg='9adaff',lit='ffcb43',bumper='43ffcc'}
local bins={'266898','434973','bf3849','434973','266898'}

local function playfield()
    -- Enamel moulding, brass pins and a stepped glass lip.
    b(ink,0,2,334,260,12)
    b('6c2739',2,2,330,258,11)
    b('fd6937',2,0,330,257,11)
    b('ffcb4e',4,1,326,254,10)
    b('ab3832',6,3,322,250,9)
    b('471e37',12,9,310,238,5)
    b('ffaf3b',13,10,308,236,4)
    b(ink,14,11,306,234,3)
    for side=0,1 do
        for j=0,18 do
            local x=9+side*315
            local y=12+j*13
            d('64243a',x,y,3)
            d('f78234',x,y,2)
        end
    end
    for i=0,23 do
        for _,y in ipairs({6,249}) do
            local x=17+i*13
            d('802439',x,y,3)
            d('ffb835',x,y,2)
            r('fff1a8',x-1,y-1,2,2)
        end
    end
    love.graphics.push()
    love.graphics.translate(17,14)
    for j,c in ipairs({'18516b','164960','12415a','123751','112e4b','132845','14243e','131f39'}) do
        r(c,0,(j-1)*29,300,math.min(29,228-(j-1)*29))
    end
    for i=0,6 do
        local x=35+42*i
        for j=0,27 do
            r('55d5d9',x-j,2*j,9+i%3*4,2,0.1*(1-j/28))
        end
    end
    for i=1,90 do
        local x,y=5+((127*i)%291),3+((i*i*23)%198)
        if i%6==0 then
            d('75e4ed',x,y,2,nil,0.13)
            r('91f7e3',x-1,y-1,2,1,0.38)
        else r('90dce0',x,y,1,1,0.35) end
    end
    -- Five recessed panels with stepped lamp strips along the outer edges.
    for i=0,4 do
        local x=60*i
        b('163956',x+1,186,58,26,8)
        b('102b46',x+1,188,58,24,8)
        r('18516b',x+21,200,18,1)
    end
    for i=0,5 do
        local height=({9,7,4,6,3,2})[i+1]
        for j=1,height do
            local c=j==height and '20807a' or '166071'
            r(c,3+7*i,205-4*j,5,2)
            r(c,292-7*i,205-4*j,5,2)
        end
    end
    for _,p in ipairs(Board.pegs) do
        local col=colours[p.kind]
        if p.kind~='peg' then
            d(col,p.x,p.y,p.r+6,nil,0.08)
            d(col,p.x,p.y,p.r+3,nil,0.12)
        end
        d('031426',p.x+1,p.y+3,p.r+1,nil,0.65)
        P.blit(art[p.kind],p.x,p.y)
    end
    r(ink,0,205,300,23)
    for i=1,5 do
        local x=(i-1)*60
        b(bins[i],x+2,207,56,21,3)
        r(i==3 and 'ffbc40' or '75a1c4',x+4,207,52,2)
        if i<5 then
            r('d3ae83',x+59,206,3,22)
            r('ffefab',x+59,206,1,18)
            d('fff5c3',x+60,206,1)
        end
    end
    love.graphics.pop()
end

function T.build(sprites)
    local orbs=require('src.orb_art').build(sprites)
    art=require('src.pin_art').build(orbs)
    T.art=art
    bed=P.canvas(334,262,playfield)
end

function T.reset(a)
    -- Replacing the previous batch and its effects never resets the rail.
    local time=a.pin and a.pin.time or 0
    local x,dir=Board.track(time)
    a.pin={time=time,x=x,dir=dir,hits={},pockets={},labels={},trails={},cool={}}
end

-- Replace nearby hit labels and combine overlapping payouts in one bin.
-- Each impact still lights its own peg, even in a dense release.
local function float(v,label)
    for i=#v.labels,1,-1 do
        local other=v.labels[i]
        if math.abs(other.x-label.x)<35 and math.abs(other.y-label.y)<16 then
            if other.special and not label.score and not label.special then return end
            if other.score then
                if not label.score then return end
                label.score=label.score+other.score
                label.text='+'..label.score
            end
            table.remove(v.labels,i)
        end
    end
    v.labels[#v.labels+1]=label
end

-- Effects may outlive a trip to Settings. Resolve their text at draw time.
local function caption(zh,en,bonus)
    return {zh=zh,en=en,bonus=bonus or ''}
end

local function event(a,kind,ball,i,rec)
    local v=a.pin
    FX.event(a,kind,ball,i,rec)
    if kind=='tide' or kind=='paddle' then return end
    local sound='launch'
    if rec.potluck and (kind=='spawn' or kind=='fork') then
        local dx=ball.x<150 and 42 or -42
        float(v,{x=ball.x+dx,y=math.max(10,math.min(192,ball.y+7)),life=.4,
            text=caption('幸运 +','Luck +',(rec.potluck*10)..'%'),col=gold,special=true})
    end
    if kind=='spawn' then
        v.kick=0.15
        v.link={data=ball.data,x=T.x+ball.x,life=.20}
        v.flash=M.types[ball.data.symbol].color
        if rec.copy then
            local side=ball.x<150 and 1 or -1
            float(v,{x=ball.x+side*38,y=rec.potluck and 32 or 14,life=0.43,text=caption('双生 +1','Twin +1'),col=mint,special=true})
        end
    elseif kind=='hit' then
        local peg=Board.pegs[i]
        sound=({peg='ping',lit='chime',bumper='bounce'})[rec.pin]
        v.hits[i]=0.22
        if rec.pin~='peg' or not a.game.batch or #a.game.batch<=2 then
            float(v,{x=peg.x,y=peg.y-9,life=0.39,text='+'..(rec.gain*10)..'%',col=colours[rec.pin]})
        end
    elseif kind=='spring' or kind=='flare' then
        local flare=kind=='flare'
        sound=flare and 'chime' or 'bounce'
        float(v,{x=math.max(36,math.min(264,ball.x)),y=math.max(10,ball.y-17),life=0.44,
            special=true,text=flare and caption('烟花 +100%','Firework +100%') or caption('强力反弹','Power Bounce'),col=flare and 'ffb27e' or mint})
    elseif kind=='fork' or kind=='nova' or kind=='mirror' then
        local label,col
        if kind=='fork' then
            sound,label,col='launch',caption('分裂 +1','Split +1'),'82ffbd'
        elseif kind=='nova' then
            sound,label,col='chime',caption('星爆 +','Starburst +',(rec.novaGain*10)..'%'),'ffde6c'
            for _,idx in ipairs(rec.novaPins) do v.hits[idx]=0.22 end
        else
            sound,label,col='pocket',caption('镜像 +','Mirror +',rec.mirrorPoints),'97eaff'
        end
        local x=kind=='mirror' and rec.mirrorSlot*60-30 or ball.x
        local y=kind=='mirror' and 175 or math.max(14,ball.y-16)
        float(v,{x=math.max(42,math.min(258,x)),y=y,life=0.49,special=true,text=label,col=col})
    elseif kind=='meteor' or kind=='sonar' then
        local meteor=kind=='meteor'
        sound=meteor and 'chime' or 'arc'
        for _,idx in ipairs(rec.extraPins) do v.hits[idx]=.22 end
        float(v,{x=math.max(44,math.min(256,ball.x)),y=math.max(11,ball.y-17),life=.48,
            text=caption(meteor and '流星 +' or '脉冲 +',meteor and 'Meteor +' or 'Pulse +',(rec.extraGain*10)..'%'),
            col=meteor and '9ddfff' or mint,special=true})
    elseif kind=='pinata' or kind=='balloon' or kind=='glider' or kind=='clover' then
        local label,color
        if kind=='pinata' then
            label,color,sound=caption('彩纸 +150%','Confetti +150%'),'ff9ede','chime'
        elseif kind=='balloon' then
            label,color,sound=caption('气球升空','Lift Off'),'ffcc73','bounce'
        elseif kind=='glider' then
            label,color,sound=ball.vx<0 and caption('← 滑翔','← Glide') or caption('滑翔 →','Glide →'),'83dfff','launch'
        else
            label,color,sound=caption('幸运倍率 +3','Clover +3x'),'81ffa1','chime'
        end
        float(v,{x=math.max(42,math.min(258,ball.x)),y=math.min(180,math.max(11,ball.y-17)),
            life=.48,special=true,text=label,col=color})
    elseif kind=='amber' then
        sound='chime'
        float(v,{x=math.max(44,math.min(256,ball.x)),y=math.max(14,ball.y-17),
            life=.46,special=true,text=caption('琥珀 +100%','Amber +100%'),col='ffbf56'})
    elseif kind=='mooring' or kind=='net' then
        sound='chime'
        local tie=kind=='mooring'
        float(v,{x=math.max(42,math.min(258,i*60-30)),y=tie and 155 or 135,
            life=.5,special=true,text=tie and caption('连击 +2','Combo +2') or caption('兜底 +1.5','Net +1.5'),col=tie and 'ff9779' or 'b6ff72'})
    elseif kind=='arc' or kind=='windchime' then
        sound='arc'
        for j,p in ipairs(Board.pegs) do
            if p.kind=='bumper' then v.hits[j]=0.22 end
        end
        local chime=kind=='windchime'
        float(v,{x=150,y=chime and 37 or 17,life=0.49,special=true,
            text=caption(chime and '风铃 +' or '电弧 +',chime and 'Chime +' or 'Arc +',
                (rec[kind..'Gain']*10)..'%'),col=chime and 'ff90bd' or 'f8c5ff'})
    elseif kind=='pump' or kind=='portal' or kind=='lifering' then
        sound=kind=='lifering' and 'pump' or kind
        local label=kind=='lifering' and caption('回弹垫','Pad') or kind=='pump' and caption('回送','Pump') or caption('折跃','Warp')
        float(v,{x=ball.x,y=19,life=0.48,text=label,col=kind=='lifering' and 'ffb05e' or kind=='pump' and mint or 'e1c3ff'})
    elseif kind=='land' then
        sound='pocket'
        v.pockets[i]=0.34
        v.trails[ball.id]=nil
        float(v,{x=i*60-30,y=202,life=0.74,text='+'..rec.points,col=gold,score=rec.points})
    end
    if not v.cool[sound] then
        a.audio:play(sound)
        v.cool[sound]=sound=='ping' and 0.07 or 0.055
    end
end

-- Return the extra time the rail travels during accelerated playback.
-- The simulator still steps at 240 Hz and releases every ball on its own tick.
local function playBatch(a,seconds)
    local u,v,speed=a.game,a.pin,a.speed or 1
    local sim=u.drop.sim
    local trailLength=math.ceil(7/speed)
    for _,ball in ipairs(sim.active) do
        local trail=v.trails[ball.id] or {}
        v.trails[ball.id]=trail
        table.insert(trail,1,{floor(ball.x),floor(ball.y)})
        while #trail>trailLength do table.remove(trail) end
    end
    local done=u:updateDrop(seconds*speed,function(...) event(a,...) end)
    if done then
        -- Anything left after the last landing belongs to the idle rail.
        seconds=seconds-math.max(0,sim.accumulator)/speed
        a.hittime=0
        a.audio:play(u.phase=='lost' and 'lose' or u.score>=u.target and 'jackpot' or 'win')
        a.pressed=nil
    end
    return seconds*(speed-1)
end

function T.update(a,dt,remaining)
    local u,v=a.game,a.pin
    if not v or dt<=0 then return end
    -- Let labels and sound cooldowns remain readable at every speed.
    FX.update(a,dt)
    if v.kick then v.kick=v.kick>dt and v.kick-dt or nil end
    if v.link then
        v.link.life=v.link.life-dt
        if v.link.life<=0 then v.link=nil end
    end
    for _,map in ipairs({v.hits,v.pockets,v.cool}) do
        for id,time in pairs(map) do map[id]=time>dt and time-dt or nil end
    end
    for i=#v.labels,1,-1 do
        local p=v.labels[i]
        p.life,p.y=p.life-dt,p.y-(p.special and 0 or dt*29)
        if p.life<=0 then table.remove(v.labels,i) end
    end
    -- Only the part of the first frame after the final reel stop is sped up.
    local extra=0
    if u.phase=='drop' and u.drop then extra=playBatch(a,remaining or dt) end
    v.time=v.time+dt+extra
    v.x,v.dir=Board.track(v.time)
end

-- Only a settled, unspent batch belongs to the current launch. The previous
-- batch stays on the run for the score sheet after returning to ready.
local function currentBatch(u)
    if u.phase=='drop' then
        return u.batch
    end
end

local function launcher(a)
    local phase,v=a.game.phase,a.pin
    local x=floor(v.x+0.5)
    local kick=phase=='drop' and (v.kick or 0)/0.15 or 0
    local extension=floor(5*kick+0.5)
    -- Keep the rail and travel indicator visible even during a long volley.
    r(ink,24,-7,252,5)
    r('438ca0',25,-6,250,2)
    for stop=25,275,250 do
        b(ink,stop-3,-10,7,11,2)
        r(gold,stop-1,-8,3,7)
    end
    local dx=v.dir
    local lead=x+dx*17
    q(ink,lead,-12,lead,1,lead+dx*8,-5)
    q(gold,lead+dx,-10,lead+dx,-1,lead+dx*6,-5)
    r(mint,x-(dx==1 and 24 or -16),-6,9,2)
    b(ink,x-15,-12,30,13+extension,3)
    b('51ded7',x-13,-11,26,11+extension,2)
    b('216581',x-11,-9,22,9+extension,2)
    r('aaffed',x-9,-11,18,1)
    q(kick>0 and white or 'fff789',x-8,-5+extension,x+9,-5+extension,x,5+extension)

    if kick>0 then
        local spread=floor(14*(1-kick))
        d(v.flash,x,6,8+floor(spread*0.8),nil,0.42*kick)
        for dir=-1,1,2 do
            P.spark(white,x+dir*(8+spread),6+floor(spread/2),2,kick)
            P.spark(v.flash,x+dir*(5+floor(spread/2)),11+spread,1,kick)
        end
    end
end

local function slots(v,batch,drop,rules)
    for i=1,5 do
        local x=i*60-30
        local life=v.pockets[i]
        if life then
            local strength=life/0.34
            local lift=floor((1-strength)*17)
            b(gold,x-28,207,56,21,3,0.65*strength)
            r(white,x-26,207,52,2,strength)
            for dir=-1,1,2 do
                P.spark(gold,x+dir*(15+floor(lift/2)),205-lift,2,strength)
                P.spark(white,x+dir*24,206-floor(lift/2),1,strength)
            end
        end
        -- A mixed volley can still share a pocket bonus (e.g. red → blue
        -- and a natural blue). Display it only where it applies to every ball.
        local base=M.pockets[i]
        if batch then
            for j,ball in ipairs(batch) do
                local factor=M.multiplier(ball.symbol,i,ball.alias)
                if j>1 and factor~=base then base=M.pockets[i] break end
                base=factor
            end
        end
        local val=base+(drop and M.pocketBonus(drop,i) or M.railBonus(rules,i))
        local color=val<base and 'ff987a' or (val~=M.pockets[i] or i==3) and gold or white
        t('×'..val,x,217,color,1,ink,true)
    end
end

function T.draw(a)
    if not a.pin then T.reset(a) end
    local g=love.graphics
    local u,v=a.game,a.pin
    local batch=currentBatch(u)
    P.blit(bed,T.x+150,T.y+117)
    g.push('all')
    g.translate(T.x,T.y)
    for i=0,18 do
        for side=0,1 do
            local x,y=-8+side*315,-2+i*13
            if (i+floor(a.time*6))%4<2 then
                d('ffbc4a',x,y,3)
                d('fff6a2',x,y-1,2)
                r(white,x-1,y-2,2,2)
            end
        end
    end
    launcher(a)
    g.setScissor(T.x,T.y,Board.width,Board.height)
    FX.draw(a,art)
    for index,life in pairs(v.hits) do
        local peg=Board.pegs[index]
        local kind=u.phase=='drop' and u.drop.sim:material(index) or u.gilded[index] and 'lit' or peg.kind
        local c=colours[kind]
        local size=peg.r+floor(13*(1-life/0.22))
        d(c,peg.x,peg.y,peg.r+4,nil,life*1.4)
        P.blit(art[kind],peg.x,peg.y,1+life*1.8)
        for i=1,7 do
            local theta=i*math.pi*2/7
            P.spark(c,peg.x+floor(math.cos(theta)*size),peg.y+floor(math.sin(theta)*size),1,life*4)
        end
    end
    slots(v,batch,u.phase=='drop' and u.drop,u.plan.board)
    if u.phase=='drop' and u.drop then
        for _,ball in ipairs(u.drop.sim.active) do
            local id=ball.data.symbol
            local x,y=floor(ball.x+0.5),floor(ball.y+0.5)
            local color=M.types[id].color
            for i,p in ipairs(v.trails[ball.id] or {}) do
                d(color,p[1],p[2],4-floor(i/2),nil,0.6-0.07*i)
            end
            d(color,x,y,8,nil,0.22)
            d(ball.data.bonus and gold or white,x,y,6,nil,0.78)
            local alias=ball.data.alias or 0
            if alias>0 then
                d('ffe86f',x,y,7,nil,0.35)
                P.spark('ffed7c',x+5,y-4,2)
            end
            local sprite=alias>0 and art.orbs.fusedSmall[id][alias] or art.balls[id]
            P.blit(sprite,x,y,ball.data.child and 0.86 or 1)
        end
    end
    for _,p in ipairs(v.labels) do
        local text=p.text
        if type(text)=='table' then text=L(text.zh,text.en)..text.bonus end
        local x=p.x
        if p.score or p.special then
            local w=math.max(p.special and 70 or 44,P.font:getWidth(text)+8)
            x=math.max(w/2,math.min(Board.width-w/2,x))
            b(ink,x-w/2,floor(p.y)-8,w,16,3,0.86)
        end
        t(text,x,p.y,p.col,1,ink,p.score~=nil)
    end
    g.pop()
end
return T
