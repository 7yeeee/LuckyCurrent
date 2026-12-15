-- All coordinates are local to the board. Effects have no simulation state
-- and never consume random numbers, even when several balls enter at once.
local P=require('src.pixel')
local pegs=require('src.pegboard').pegs
local r,d=P.rect,P.disc
local floor,sin=math.floor,math.sin
local violet,cyan,amber='bd91ff','65ffef','ff9753'
local drums={}
for _,p in ipairs(pegs) do
    if p.kind=='bumper' then drums[#drums+1]=p end
end
local FX={}

function FX.event(a,kind,ball,index,rec)
    local v=a.pin
    local e
    if kind=='portal' or kind=='pump' or kind=='lifering' then
        v.trails[ball.id]=nil
        e={x=ball.x,y=ball.y,fromY=rec.fromY}
    elseif kind=='fork' or kind=='glider' or kind=='balloon' then
        e={x=ball.x,y=ball.y,dir=ball.vx<0 and -1 or 1}
    elseif kind=='meteor' or kind=='sonar' then
        e={pins=rec.extraPins}
    elseif kind=='nova' then
        e={pins=rec.novaPins}
    elseif kind=='mirror' then
        e={slot=rec.mirrorSlot}
    elseif kind=='windchime' or kind=='amber' or kind=='mooring' or kind=='net'
        or kind=='arc' or kind=='spring' or kind=='flare' or kind=='pinata' or kind=='clover' then
        e={}
    elseif kind=='land' and a.game.plan.board.relay then
        e={}
    else return end
    e.kind,e.index,e.age=kind,index,0
    v.fx=v.fx or {}
    v.fx[#v.fx+1]=e
end

function FX.update(a,dt)
    local list=a.pin.fx
    if not list then return end
    for i=#list,1,-1 do
        local e=list[i]
        e.age=e.age+dt
        if e.age>=0.36 then table.remove(list,i) end
    end
end

local function walls(time)
    for dir=-1,1,2 do
        local x=dir==1 and 2 or 297
        r('8149e5',x-2,5,5,196,0.48)
        r(violet,x,5,1,196,0.9)
        for i=0,11 do
            local y=6+16*i
            r('644acc',x-dir,y,2,8)
            r(violet,x+dir,y,1,8)
            local rise=(time*1.7+i*0.27)%1
            P.spark('f2ceff',x+3*dir,y+13-floor(13*rise),1,sin(rise*math.pi))
        end
        for y=6,199,193 do
            d('563486',x,y,3)
            d('f1afff',x,y,2)
        end
    end
end

-- Thin bands halfway between the pin rows keep the centre lane readable.
local function current(time,outward)
    local trail,head=outward and '23ceb4' or '38acff',outward and '98ffbe' or '76dfff'
    for dir=-1,1,2 do
        for row=0,3 do
            local y=129+22*row
            for i=0,2 do
                local u=(i+row*0.57+time*0.95)%3
                local x=150+dir*floor(46*u+(outward and 5 or -143))
                local alpha=0.48*sin(u*math.pi/3)
                r(trail,x-(dir==1 and 17 or 0),y,18,1,alpha)
                for j=-3,3 do
                    r(head,x-dir*math.abs(j),y+j,2,1,alpha)
                end
            end
        end
    end
end

local spectrum={'ff6f8a','ffc653','fff872','7df8a4','67dcff','cb9aff'}
local function pockets(u,time)
    local rules=u.plan.board
    local drop=u.phase=='drop' and u.drop
    local bonus=rules.relay and drop and drop.bonus
    for i=1,5 do
        local x=i*60-30
        if rules.sluice and i>=2 and i<=4 then
            local dy=i==3 and 1 or -1
            for side=-1,1,2 do
                for j=-3,3 do
                    r(i==3 and 'ff9572' or '87efff',x+side*23+j,217-dy*math.abs(j),1,2)
                end
            end
        end
        if rules.mooring and drop and drop.last and drop.last.slot==i then
            r('ff9862',x-25,225,50,2)
            for j=-20,20,10 do r('ffefa2',x+j,225,4,1) end
        end
        if bonus and (bonus[i] or 0)>0 then
            r('ee553b',x-25,210,50,16,0.27)
            for k=0,11 do
                local y=224+floor(1.25*sin(k*0.86-time*5))
                r(amber,x-24+4*k,y,4,227-y,0.62)
                r('ffdf9a',x-24+4*k,y,4,1)
            end
        end
        if drop and drop.lamp==i then
            local pulse=0.7+0.3*sin(9*time)
            d('fff180',x,201,10,nil,0.21*pulse)
            P.poly('983236',x-7,196,x+7,196,x,205)
            P.poly('ffed67',x-5,197,x+5,197,x,203)
            for dx=-20,20,10 do
                d('ffcf46',x+dx,208,2,nil,pulse)
                r('ffffbd',x+dx-1,207,2,2)
            end
        end
        if drop and (drop.bullseye==i or drop.beacon==i) then
            local c=drop.bullseye==i and 'ff7880' or 'ffed70'
            local pulse=.68+.32*sin(12*time)
            r(c,x-26,207,52,2)
            for side=-1,1,2 do
                local xx=x+side*17
                d(c,xx,202,6,nil,.3*pulse)
                if drop.bullseye==i then
                    d('ff5560',xx,202,4)
                    d('fff7bc',xx,202,3)
                    d('ef3d54',xx,202,1)
                end
                if drop.beacon==i then P.spark('ffff85',xx,200,5,pulse) end
            end
        end
        if drop and drop.seenSlots[i] then
            for j,c in ipairs(spectrum) do
                r(c,x-36+j*9,225,9,2)
            end
        end
        if rules.lifering and (i==2 or i==4) then
            for side=-1,1,2 do
                d('ff9653',x+side*20,209,3)
                d('fff1c0',x+side*20,209,2)
                d('8d3e32',x+side*20,209,1)
            end
        end
        if rules.pump and (i==2 or i==4) then
            for side=-1,1,2 do
                local xx=x+21*side
                for k=0,1 do
                    local y=213+5*k
                    local alpha=0.72+0.26*sin(time*6+k*math.pi)
                    for j=-3,3 do r(cyan,xx+j,y+math.abs(j),1,2,alpha) end
                end
            end
        end
    end
end

local function ripple(x,y,color,f)
    local radius=floor(4+f*12)
    d(color,x,y,radius,nil,0.35*(1-f))
    for k=0,7 do
        local angle=k*math.pi/4+f*0.7
        P.spark(color,floor(x+math.cos(angle)*radius),floor(y+sin(angle)*radius),2,1-f)
    end
end

local function arc(origin,age)
    local g=love.graphics
    local fade=1-age/0.24
    if fade<=0 then return end
    g.push('all')
    for _,p in ipairs(drums) do
        local line={origin.x+0.5,origin.y+0.5}
        local dx,dy=p.x-origin.x,p.y-origin.y
        local count=math.ceil(math.sqrt(dx*dx+dy*dy)/10)
        for j=1,count-1 do
            local phase=j*9.6+floor(age*18)+p.x
            line[#line+1]=floor(origin.x+dx*j/count+4*sin(phase))+0.5
            line[#line+1]=floor(origin.y+dy*j/count+4*sin(phase+1.6))+0.5
        end
        line[#line+1],line[#line+2]=p.x+0.5,p.y+0.5
        g.setLineWidth(4)
        P.color('b75bff',0.44*fade)
        g.line(line)
        g.setLineWidth(1)
        P.color('ffddff',fade)
        g.line(line)
        P.spark('faccff',p.x,p.y,6,fade)
    end
    g.pop()
end

local function firework(p,f)
    d('ffb56a',p.x,p.y,13,nil,0.4*(1-f))
    for n=1,12 do
        local angle=n*math.pi/6
        local distance=(n%2==0 and 34 or 22)*math.sqrt(f)
        local x=p.x+floor(distance*math.cos(angle))
        local y=p.y+floor(distance*sin(angle)+8*f*f)
        local c=spectrum[(n-1)%#spectrum+1]
        P.spark(c,x,y,3,1-f)
        r('fffde5',x,y,1,1,1-f)
    end
end

function FX.draw(a,art)
    local u,v=a.game,a.pin
    local rules=u.plan.board
    local sim=u.phase=='drop' and u.drop.sim
    if sim and sim.wind then
        for j=0,8 do
            local x=floor((v.time*sim.wind*85+j*107)%310)
            local y=19+j%4*22
            r('d3ddff',x-6,y,14,1,.45)
            for k=-2,2 do
                r('e4eeff',x+sim.wind*(7-math.abs(k)),y+k,1,1,.8)
            end
        end
    end
    if sim and sim.fireflies then
        for index in pairs(sim.fireflies) do
            local p=pegs[index]
            local alpha=.7+.3*sin(v.time*5+index)
            d('caff54',p.x,p.y,9,nil,.25*alpha)
            P.blit(art.lit,p.x,p.y)
            P.spark('deff91',p.x+4,p.y-4,2,alpha)
        end
    end
    if (rules.tide or rules.paddle) and not (rules.tide and rules.paddle) then current(v.time,rules.paddle) end
    if rules.portal then walls(v.time) end
    if rules.gild then
        for i in pairs(u.gilded) do
            local p=pegs[i]
            d('ffcb43',p.x,p.y,7,nil,0.17)
            P.blit(art.lit,p.x,p.y)
        end
    end
    if rules.frost then
        for i,p in ipairs(pegs) do
            if p.kind=='peg' and not u.gilded[i] and not (sim and sim.fireflies and sim.fireflies[i]) then
                d('77dfff',p.x,p.y,6,nil,0.2)
                P.spark('efffff',p.x-2,p.y-2,2,0.7+0.3*sin(v.time*4+i))
            end
        end
    end
    if rules.pump or rules.relay or rules.lantern or rules.rainbowrail or rules.mooring or rules.sluice
        or rules.beacon or rules.bullseye or rules.lifering then pockets(u,v.time) end
    if not v.fx then return end
    for _,e in ipairs(v.fx) do
        local f,i=e.age/0.36,e.index
        if e.kind=='fork' then
            for side=-1,1,2 do
                local x=e.x+side*math.floor(22*f)
                local y=e.y-math.floor(12*math.sin(math.pi*f))
                ripple(x,y,side==1 and '82ffb1' or 'fff27e',f)
            end
        elseif e.kind=='nova' then
            local origin=pegs[i]
            for _,index in ipairs(e.pins) do
                local p=pegs[index]
                for j=1,9 do
                    local v=math.min(1,f*2.4)*j/9
                    local x=floor(origin.x+(p.x-origin.x)*v)
                    local y=floor(origin.y+(p.y-origin.y)*v)
                    d('ff9e46',x,y,3,nil,.38*(1-f))
                    d('ffff9a',x,y,1,nil,1-f)
                end
                P.spark('fff6bd',p.x,p.y,6,1-f)
            end
        elseif e.kind=='meteor' then
            for _,index in ipairs(e.pins) do
                local p=pegs[index]
                for j=0,9 do
                    local h=math.max(0,45-floor(95*f)+j*3)
                    local x,y=p.x+floor(h*.6),p.y-h
                    d('78ccff',x,y,2,nil,(1-j/10)*(1-f))
                    if j==0 then P.spark('dfffff',x,y,4,1-f) end
                end
            end
        elseif e.kind=='sonar' then
            local origin=pegs[i]
            for j=0,31 do
                local a=j*math.pi/16
                d(cyan,origin.x+floor(47*f*math.cos(a)),origin.y+floor(47*f*sin(a)),1,nil,1-f)
            end
            for _,index in ipairs(e.pins) do
                local p=pegs[index]
                P.spark('9ffff5',p.x,p.y,5,1-f)
            end
        elseif e.kind=='glider' or e.kind=='balloon' then
            local fly=e.kind=='glider'
            local x,y=floor(e.x),floor(e.y)
            for j=1,4 do
                local h=floor(37*f)+5*j
                P.spark(fly and '90eaff' or 'ffe1a3',x+(fly and h*e.dir or j%2*8-4),
                    y-(fly and 2*j or h),2,1-f)
            end
        elseif e.kind=='windchime' then
            for _,p in ipairs(drums) do
                ripple(p.x,p.y,'fa9aff',f)
                P.spark('95faff',p.x+5,p.y-8-floor(f*12),3,1-f)
            end
        elseif e.kind=='amber' then
            local p=pegs[i]
            ripple(p.x,p.y,'ffbb36',f)
            P.spark('fff5a4',p.x,p.y,6,1-f)
        elseif e.kind=='mooring' or e.kind=='net' then
            ripple(i*60-30,202,e.kind=='mooring' and 'ff9266' or 'b4fb75',f)
        elseif e.kind=='clover' then
            ripple(i*60-30,202,'85f7a3',f)
        elseif e.kind=='mirror' then
            local x0,x1=i*60-30,e.slot*60-30
            for j=0,12 do
                local v=math.max(0,math.min(1,1.7*f-j*.036))
                local x=floor(x0+(x1-x0)*v)
                local y=204-floor(math.sin(v*math.pi)*32)
                P.spark(j==0 and 'fffbd6' or '80dfff',x,y,j==0 and 4 or 1,1-f)
            end
            ripple(x1,207,'87e4ff',f)
        elseif e.kind=='arc' then
            arc(pegs[i],e.age)
        elseif e.kind=='flare' or e.kind=='pinata' then
            firework(pegs[i],f)
        elseif e.kind=='spring' then
            local p=pegs[i]
            ripple(p.x,p.y,'8aff97',f)
            for j=-6,6 do
                r('acff99',p.x+j,p.y-floor(10+23*f)+math.abs(j),1,3,1-f)
            end
        elseif e.kind=='portal' then
            ripple(i==1 and 4 or 295,e.fromY,violet,f)
            ripple(e.x,e.y,violet,f)
        elseif e.kind=='pump' or e.kind=='lifering' then
            local c=e.kind=='pump' and cyan or amber
            ripple(i*60-30,205,c,f)
            ripple(e.x,e.y,c,f)
        elseif e.kind=='land' then
            for side=-1,1,2 do
                if i+side>=1 and i+side<=5 then
                    local x=i*60-30+side*floor(22+38*f)
                    P.spark(amber,x,208-floor(sin(f*math.pi)*7),4,1-f)
                end
            end
        end
    end
end
return FX
