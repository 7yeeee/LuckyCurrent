-- A self-contained display cabinet. Its reels and demonstration marbles
-- have a private clock and never consume the player's random stream.
local P=require('src.pixel')
local L=require('src.locale')
local Sign=require('src.marquee')
local g=love.graphics
local r,b,q,d,s,t=P.rect,P.box,P.poly,P.disc,P.spark,P.text
local floor,sin,cos,pi=math.floor,math.sin,math.cos,math.pi
local ink,cream,gold,cyan='100e28','fffadc','ffd048','67fff1'
local A={}
local Demo=require('src.arcade_demo')
local Marbles=require('src.marbles')
local Lever=require('src.pull_lever')
local backdrop,cabinet,shade,sprites,surround
local demo,art,bank,bulbs

local function glow(c,x,y,radius,power)
    for i=3,1,-1 do d(c,x,y,floor(radius*i/3),nil,power*(4-i)/6) end
end

local function scenery()
    r('0c0923',0,0,640,360)
    local rng=love.math.newRandomGenerator(490153)
    -- Staggered rays and clusters of tiny screen-printed halftone dots.
    for i=0,33 do
        local a=i*2*pi/34
        q(i%2==1 and '221043' or '1b1142',320,186,
            320+440*cos(a),186+440*sin(a),320+440*cos(a+0.105),186+440*sin(a+0.105))
    end
    for side=0,1 do
        local c=side==0 and 'eb157a' or '126deb'
        for i=1,13 do d(c,side*640,110,235-i*15,nil,0.028) end
        for i=0,32 do
            local x=side*640+(1-side*2)*(i*7)
            for j=0,50 do
                if (i+j)%2==0 then
                    r(c,x,j*7,2,2,0.25)
                end
            end
        end
    end
    for i=1,194 do
        local x=rng:random(0,639)
        local y=rng:random(0,359)
        r(i%3==0 and 'ff5fa2' or '988dfa',x,y,1+i%2,1+i%2,0.48)
    end
    for i=0,7 do
        r('43206d',0,282+i*i*2,640,1)
    end
    for i=-12,12 do
        q('462472',319+i*33,281,321+i*33,281,322+i*54,360,318+i*54,360)
    end
end

local function rivet(x,y)
    d(ink,x,y,4)
    d('70446b',x,y,3)
    d('bd96b3',x,y-1,2)
    r('54314e',x-2,y-1,5,1)
    r('fff1bc',x-1,y-3,2,1)
end

local function lamp(x,y)
    bulbs[#bulbs+1]={x=x,y=y}
    d('59213c',x,y+1,5)
    d('ff7e28',x,y,4)
    d('ffb533',x,y,3)
    r('ffdf66',x-1,y-2,3,2)
end

local function frame(x,y,w,h,metal,edge)
    b(ink,x-3,y-3,w+6,h+8,10)
    b(metal,x-1,y-1,w+2,h+3,8)
    b(edge,x,y,w,h,7)
    b(metal,x+2,y+2,w-4,h-4,5)
    b(ink,x+4,y+4,w-8,h-8,4)
end

-- Wide displays reveal the rest of the arcade wall, without stretching
-- the upright machine or changing its controls.
local function wall()
    local rng=love.math.newRandomGenerator(490153)
    r('100d2b',0,0,1280,480)
    for i=0,39 do
        local a=i*2*pi/40
        q(i%2==1 and '211342' or '19133f',640,219,
            640+740*cos(a),219+740*sin(a),640+740*cos(a+.08),219+740*sin(a+.08))
    end
    for side=-1,1,2 do
        local c=side<0 and 'ff1971' or '146eff'
        for i=1,14 do d(c,640+side*181,138,297-i*19,nil,.026) end
        for i=0,61 do
            for j=0,56 do
                if (i+j)%2==0 then r(c,640+side*(100+i*7),j*7,2,2,.25) end
            end
        end
    end
    for i=1,370 do
        local x,y=rng:random(0,1279),rng:random(0,394)
        r(i%3==0 and 'ffa5bd' or 'aba3ff',x,y,1+i%2,1+i%2,.57)
    end
    for i=0,7 do r('462376',0,400+i*i*2,1280,1) end
    for i=-20,20 do
        q('462472',639+i*33,400,641+i*33,400,642+i*54,480,638+i*54,480)
    end
    d('090a22',640,463,217,15,.67)
    -- Horizontal marquee strips run behind the front casting.
    for side=-1,1,2 do
        g.push()
        g.translate(640,0)
        g.scale(side,1)
        for j=0,2 do
            local x,y=306-j*21,25+j*13
            q(ink,118,y-4,x+7,y-4,x-8,y+11,118,y+11)
            q(side<0 and '90304c' or '265db6',118,y-1,x+2,y-1,x-8,y+9,118,y+9)
            q(side<0 and 'fb3475' or '21d9ff',119,y,x,y,x-6,y+6,119,y+6)
            r(side<0 and 'ffb2c0' or '94fffa',120,y,x-121,2)
        end
        g.pop()
    end
end

local function marquee()
    b(ink,24,6,312,76,18)
    b('aa333d',27,6,306,74,16)
    b('f9ae37',28,6,304,72,14)
    b('fff9a2',31,7,298,68,12)
    b('711d42',32,9,296,67,11)
    b('1c1034',34,11,292,63,10)
    P.blit(Sign.sign,180,38)
    r('f9ae37',48,6,264,1)
    r('fff9a2',48,7,264,2)
    for _,x in ipairs({21,339}) do
        d(ink,x,43,19)
        d('a53342',x,43,17)
        d('ffa434',x,42,16)
        d('fff39a',x,42,15)
        d('571741',x,42,14)
        d('231432',x,42,12)
        P.blit(sprites[5],x,42,.52)
    end
    b(ink,108,64,144,27,8)
    b('e48831',110,65,140,24,7)
    b('ffea87',111,65,138,22,6)
    b('331744',113,67,134,18,5)
    for i=-1,1 do
        local x=180+i*22
        b('9f3c36',x-9,68,18,16,3)
        b('fff3bf',x-9,68,18,14,3)
        t('7',x,75,'dd3335',1,nil,true)
    end
    for side=-1,1,2 do
        s(gold,180+side*48,76,3)
        r('c9784b',side<0 and 119 or 234,75,7,2)
    end
end

local function body()
    b(ink,11,65,338,311,20)
    b('491638',14,66,332,306,18)
    b('eb364b',14,65,332,298,17)
    b('ff8130',16,65,328,293,15)
    b('ffe475',18,65,324,289,13)
    b('b12c40',20,68,320,284,11)
    b('701533',23,72,314,278,10)
    b('1a1132',32,88,296,248,8)
    b('43224c',34,90,292,244,7)
    for i=0,14 do
        lamp(26,99+i*16)
        lamp(334,323-i*16)
    end
    for i=0,18 do lamp(45+i*15,342) end
    for _,x in ipairs({27,333}) do rivet(x,341) end
    marquee()
    for i=0,4 do
        lamp(39+i*14,83)
        lamp(321-i*14,83)
    end

    -- The red handle and all three buttons share the lower control deck.
    q(ink,14,348,346,348,357,378,357,455,340,473,20,473,3,455,3,378)
    b('511639',6,383,348,86,13)
    b('c53243',6,375,348,89,13)
    b('ff7641',10,375,340,87,12)
    b('6d163e',12,375,336,85,11)
    q('f9983b',16,350,344,350,354,378,354,451,6,451,6,378)
    q('ffdf74',17,350,343,350,351,377,351,449,9,449,9,377)
    q('2c1b40',18,352,342,352,349,377,349,452,342,459,18,459,11,452,11,377)
    q('60325a',20,354,340,354,346,378,346,409,14,409,14,378)
    b('3f234d',14,402,332,54,5)
    r('7d4061',14,402,332,1)
    r('251733',14,404,332,1)
    b('150e2b',245,354,94,107,7)
    for _,x in ipairs({19,341}) do
        for j=0,6 do r(ink,x-2,414+j*5,5,2) end
    end
end

local function slots()
    frame(37,94,286,72,'b4313d','ffcb4a')
    for i=1,3 do
        local x=42+68*i
        r('994125',x,99,4,62)
        r('ffb237',x+1,100,2,60)
        r('fff494',x+1,104,1,52)
    end
    b('0b142f',36,165,288,26,4)
    for _,x in ipairs({43,317}) do rivet(x,177) end
end

local function glass()
    for k=0,11 do
        local alpha=.64*(1-k/12)^2
        r('592636',0,k,64,1,alpha)
        r('361a38',0,61-k,64,1,alpha)
    end
    r('985635',0,0,2,62,.31)
    r('fffffa',3,1,2,60,.72)
    r('985635',62,0,2,62,.31)
    r('ffc65e',60,1,1,60,.65)
end

local function drums()
    local spinning=demo.reels.spinning
    local elapsed=demo.time-demo.lastStop
    for i=1,4 do
        local x=46+68*(i-1)
        demo.reels:drawPinDrum(i,art.orbs.large,bank,x,99,64,62)
        g.setBlendMode('alpha','premultiplied')
        P.blit(shade,x+32,130)
        g.setBlendMode('alpha')
        if not spinning and demo.result.mask[i] then
            local c=sin(demo.time*9)>0 and 'ffac19' or 'ffcf36'
            r(c,x,99,64,2)
            r(c,x,159,64,2)
            r(c,x,101,1,58)
            r(c,x+63,101,1,58)
            local lit=.5+.5*sin(demo.time*6+i)
            s('ffffff',x+10,112,2+floor(3*lit))
            s('ffffdd',x+54,148,2+floor(3*(1-lit)))
        end
    end
    if not spinning and elapsed<.14 then
        r('fffbc1',46,99,268,62,.32*(1-elapsed/.14))
    end
    for _,x in ipairs({37,323}) do
        local dx=x==37 and 1 or -1
        q(ink,x-2*dx,120,x+12*dx,130,x-2*dx,140)
        q('ffce42',x-1*dx,122,x+10*dx,130,x-1*dx,138)
        q('e23b30',x,126,x+6*dx,130,x,134)
    end
end

-- The rail and pockets are measured from the demo's physical field.
local function px(x) return 45+floor(x*.9+.5) end
local function py(y) return 195+floor(y*.9+.5) end
local pocketY=py(Demo.field.dividerY)
local pockets={'246798','4c497f','c7304d','4c497f','246798'}
local function board()
    frame(37,189,286,142,'ad3434','ffb943')
    for i,c in ipairs({'18536d','15455e','123951','122f4a','122642','121f3c'}) do
        r(c,42,194+19*(i-1),276,19)
    end
    for i=0,5 do
        for j=0,57 do
            r('73ebf1',74+i*44-floor(j*.56),195+j,11+i%3*3,1,.105*(1-j/58))
        end
    end
    for i=1,87 do
        r('a5e7fa',46+i*109%267,198+i*13%106,1,1,.46)
    end
    for i=0,269 do
        local y=floor(298+3*sin(i*.07)+2*cos(i*.17))
        r('163956',45+i,y,1,307-y)
        r('102b46',45+i,y+4,1,303-y)
    end
    for _,pin in ipairs(demo.field.pegs) do
        local x,y=px(pin.x),py(pin.y)
        if pin.kind=='bumper' then glow(cyan,x,y,17,.37)
        elseif pin.kind=='lit' then glow('ffae29',x,y,10,.43) end
        d('071730',x,y+2,pin.r+1)
        P.blit(art[pin.kind],x,y)
    end
    r('09132c',42,pocketY-1,276,20)
    for i,c in ipairs(pockets) do
        local x=px((i-1)*60)
        b(c,x+2,pocketY,50,19,2)
        r(i==3 and gold or '78b5db',x+4,pocketY,46,2)
        if i>1 then
            r('e6b576',x-1,pocketY-1,3,20)
            r('fff8b6',x-1,pocketY-1,1,16)
            d(cream,x,pocketY-1,1)
        end
    end
    r(ink,64,189,232,6)
    r('47899d',67,191,226,2)
    for _,x in ipairs({67,293}) do
        b(ink,x-3,188,7,8,2)
        r(gold,x-1,189,3,6)
    end
end

local function counter()
    if demo.reels.spinning then
        t(L('转动中','Spinning'),180,177,cream,1,ink,true)
    else
        -- Read the queue in release order, with a plus between the four
        -- stops and any extra balls won by either three-reel window.
        local count,base=#demo.batch,#demo.reels.list
        local x=180-8*count-(count>base and 6 or 0)-4
        for i,ball in ipairs(demo.batch) do
            if i==base+1 then
                s(gold,x-2,176,4)
                x=x+12
            end
            if i==demo.released and demo.time-demo.link.time<.13 then
                d(cream,x,176,8)
            end
            P.blit(art.orbs.large[ball.symbol],x,176,16/44)
            x=x+16
        end
        t('= '..count,x+4,176,gold,1,ink,true)
    end
    for side=-1,1,2 do
        for i=0,2 do
            local x=180+side*(118-11*i)
            local c=(floor(demo.time*6)-i)%3==0 and 'ffea78' or 'c34d34'
            q(c,x,172,x-side*4,172,x-side*9,177,x-side*4,182,x,182,x-side*5,177)
        end
    end
end

local function chute()
    local x,dx=px(demo.x),demo.dir
    local link=demo.link
    local f=link and (demo.time-link.time)/.18 or 1
    local kick=f<1 and floor((1-f)*3) or 0
    if f<1 then
        local col=Marbles.types[link.id].color
        local source=78+(link.col-1)*68
        for i=0,22 do
            local u=i/22
            local xx=floor(source+(px(link.x)-source)*u*u*(3-2*u))
            local y=floor(152+39*u)
            d(col,xx,y,1,nil,(1-f)*.76)
        end
        s(cream,source,152,4,1-f)
        d(col,px(link.x),201,10,nil,.3*(1-f))
    end
    counter()
    local lead=x+dx*15
    q(ink,lead,186,lead,196,lead+dx*6,191)
    q(gold,lead+dx,188,lead+dx,194,lead+dx*5,191)
    b(ink,x-13,185,27,12+kick,3)
    b('55e0de',x-11,186,23,10+kick,2)
    b('226488',x-9,188,19,8+kick,1)
    r('afffe9',x-8,186,17,1)
    q(kick>0 and cream or gold,x-7,191+kick,x+8,191+kick,x,199+kick)
end

local function liveBoard()
    chute()
    for i=1,5 do
        local x=px(60*i-30)
        local f=demo.time-(demo.pockets[i] or -10)
        if f<.3 then
            b(gold,x-25,pocketY,50,19,2,.8*(1-f/.3))
            for _,dx in ipairs({-16,16}) do s(cream,x+dx,pocketY-1-floor(23*f),3,1-f/.3) end
        end
        local val=Marbles.multiplier(not demo.reels.spinning and demo.only or nil,i)
        t('×'..val,x,pocketY+9,(i==3 or val~=Marbles.pockets[i]) and gold or cream,1,ink,true)
    end
    for i,time in pairs(demo.hits) do
        local f=(demo.time-time)/.19
        if f<1 then
            local pin=demo.field.pegs[i]
            local x,y=px(pin.x),py(pin.y)
            d(pin.kind=='bumper' and cyan or gold,x,y,pin.r+4,nil,(1-f)*.6)
            s(cream,x,y,2+floor(4*f),1-f)
        end
    end
    local left,top=g.transformPoint(42,195)
    g.setScissor(left,top,276,pocketY-195)
    for _,ball in ipairs(demo.sim.active) do
        local x,y=px(ball.x),py(ball.y)
        local id=ball.data.symbol
        local color=Marbles.types[id].color
        for j=#ball.trail,1,-1 do
            local v=ball.trail[j]
            d(color,px(v[1]),py(v[2]),6-j,nil,.52-j*.085)
        end
        d(color,x,y,10,nil,.2)
        P.blit(art.orbs.large[id],x,y,15/44)
    end
    g.setScissor()
end

function A.build(images)
    sprites=images
    art=require('src.pin_table').art
    bulbs={}
    demo=Demo.new()
    bank={columns={},pitch=56,scale=52/44,shadow=1}
    backdrop=P.canvas(640,360,scenery)
    surround=P.canvas(1280,480,wall)
    cabinet=P.canvas(360,480,function()
        body()
        slots()
        board()
    end)
    shade=P.canvas(64,62,glass)
end

function A.update(dt)
    demo:update(dt)
end

function A.onHandle(x,y)
    return x>=248 and x<336 and y>=355 and y<462
end

function A.draw(menu,hot)
    local clock=demo.time
    if menu then P.blit(surround,180,240)
    else P.blit(backdrop,320,180) end
    for i=1,menu and 54 or 24 do
        local x=menu and (i*149)%1120-380 or 7+(i*149)%627
        local y=10+(i*41)%(menu and 450 or 330)
        local power=.5+sin(i*33+clock*2)*.5
        s(i%2==1 and cyan or gold,x,y,floor(5*power),power)
    end
    if not menu then return end
    P.blit(cabinet,180,240)
    for i,v in ipairs(bulbs) do
        if (floor(clock*6)-i)%4<2 then
            d('fff271',v.x,v.y,6,nil,.18)
            d('fff790',v.x,v.y,3)
            d('fffff3',v.x,v.y-1,2)
        end
    end
    if not demo.reels.spinning then
        s(cream,64,23,floor(3+sin(clock*8)*2))
        s(cream,283,38,floor(3+cos(clock*8)*2))
    end
    drums()
    liveBoard()
    Lever.preview(248,355,.625,demo.time,demo.pull,hot)
end

return A
