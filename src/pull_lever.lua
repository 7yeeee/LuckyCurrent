-- Dedicated lever for the marble cabinet. Use the same rectangles for input
-- and rendering, so the entire handle, including its shaft, starts a spin.
local P=require('src.pixel')
local L=require('src.locale')
local t,r,b,d,q,s=P.text,P.rect,P.box,P.disc,P.poly,P.spark
local ink,cream,gold,wine,teal='080f26','fffbd3','ffce43','6f102e','75efd8'
local floor=math.floor

local function knob(x,y,size)
    local function lens(c,u,v,w,h)
        d(c,x+floor(u*size+.5),y+floor(v*size+.5),floor(w*size+.5),floor((h or w)*size+.5))
    end
    d('360c25',x,y+3,size+1)
    d('ffbb37',x,y,size+1)
    lens('fff89f',0,-.05,1)
    lens(ink,0,0,.95)
    lens('971235',0,0,.88)
    lens('cc0e2d',0,-.03,.82,.79)
    lens('f8202f',-.04,-.11,.77,.69)
    lens('ff4237',-.09,-.22,.69,.57)
    lens('ff6c3e',-.13,-.36,.56,.39)
    lens('ffa356',-.24,-.39,.40,.27)
    lens('ffeb9d',-.30,-.41,.29,.18)
    lens('fffbe1',-.31,-.44,.21,.14)
    lens('fff9d1',-.58,-.24,.075)
    lens('ff943e',.38,.56,.12,.05)
    lens('ff8835',.55,.43,.065)
    lens('f76142',.18,.63,.10,.04)
    s('fffdd6',x-floor(size*.48),y-floor(size*.52),4)
end

local function arrow(x,y,col,dir)
    q(col,x,y-8,x+dir*6,y-8,x+dir*14,y,x+dir*6,y+8,x,y+8,x+dir*8,y)
end
local function down(x,y,col)
    q(col,x-9,y-4,x,y+1,x+9,y-4,x+9,y+1,x,y+6,x-9,y+1)
end


local Lever={}
local left,top,width,middle,bottom=493,96,141,563,313
local buttonTop=253
local function ready(a) return a.game.phase=='ready' and not a.game.spinning end
function Lever.hit(a,x,y)
    if ready(a) and x>=left and x<left+width and y>=top and y<bottom then
        return y<buttonTop and 'lever' or 'spin'
    end
end

local function panel()
    b(ink,0,0,141,174,10)
    b('853038',1,1,139,170,9)
    b('ef7f2c',2,1,137,167,8)
    b('ffe874',3,1,135,165,7)
    b('ac4329',5,3,131,162,6)
    b('54172f',6,4,129,162,6)
    b('992338',8,6,125,155,5)
    b('c54037',10,7,121,152,5)
    b('571532',14,7,113,153,6)
    b('f08831',15,8,111,152,6)
    b('401932',16,9,109,149,5)
    b('230f2a',17,10,107,147,4)
    b('4f2039',48,14,45,139,7)
    b('83303c',50,15,41,136,6)
    b(ink,52,16,37,133,6)
    for i=0,9 do
        local y=26+i*12
        r('41213c',55,y,31,2)
        r('160e24',55,y+2,31,1)
    end
    for _,x in ipairs({9,131}) do
        r('ffe798',x-5,12,1,130)
        for j=0,10 do
            d('531329',x,14+j*13,4)
            d('ea6024',x,14+j*13,3)
            d('ffac38',x,14+j*13,2)
        end
    end
end

local bed,ball
function Lever.build()
    bed=P.canvas(141,174,panel)
    ball=P.canvas(80,80,function() knob(40,40,36) end)
end

local function handle(time,pull,hot,enabled,spinning)
    local x=middle+floor(math.sin(math.pi*pull)*5+.5)
    local base=219
    local y=143+floor(pull*68+.5)
    local running=enabled or spinning
    P.blit(bed,middle+.5,top+87)
    local step=floor(time*(hot and 12 or 6))
    for side=-1,1,2 do
        local rail=middle+61*side
        for i=0,10 do
            local yy=top+14+i*13
            local on=(step-i)%4<2 and running
            if on then
                d('ffb427',rail,yy,6,nil,.22)
                d('ffe841',rail,yy,3)
                d('fff9c6',rail,yy-1,2)
            else r('ffe780',rail-1,yy-1,2,1) end
        end
        for i=0,2 do
            local light=(floor(time*3)-i)%3
            down(middle+side*36,193+16*i,running and
                (light==0 and 'ffef83' or light==1 and 'df582c' or 'ffab2f') or '894039')
        end
    end
    -- Circular brass socket and polished shaft. The ball passes over the
    -- pivot on its downstroke, hiding the foreshortened shaft.
    d(ink,middle,base+3,23)
    d('a54523',middle,base,22)
    d('ffac31',middle,base-1,21)
    d('ffef9c',middle,base-3,19)
    d('c8642b',middle,base,18)
    d('4f2c3d',middle,base,16)
    d('152039',middle,base,14)
    d('090d20',middle,base,12)
    if base-y>36 then
        local function stripe(c,l,h)
            q(c,x+l,y,x+h,y,middle+h,base,middle+l,base)
        end
        stripe(ink,-12,13)
        stripe('506380',-10,11)
        stripe('86a8bd',-9,9)
        stripe('d9f7ee',-8,4)
        stripe('fffde7',-6,-2)
        stripe('afcfd0',0,4)
        stripe('69829d',5,8)
        stripe('fbffe8',8,9)
        b(ink,x-15,y+30,31,17,4)
        b('b24926',x-13,y+32,27,13,2)
        r('ffae23',x-12,y+34,25,8)
        r('fff093',x-9,y+34,7,8)
        r('ffffce',x-7,y+34,3,8)
        r('f37f24',x+5,y+34,4,8)
        r('ffed9d',x-12,y+35,25,1)
    end
    local pulse=.5+.5*math.sin(time*4)
    if enabled then
        d('ff6f33',x,y,42,nil,hot and .34 or .14+.1*pulse)
        d('ffdf56',x,y,39,nil,.10+.12*pulse)
    end
    P.blit(ball,x,y,hot and 1.05 or 1,0,running and 'ffffff' or 'bd98a3')
    if enabled then
        s('fffdea',x-18,y-19,hot and 7 or 3+floor(pulse*3))
        s('fff6a6',x+29,y+14,hot and 4 or 2,pulse)
    end
end

function Lever.preview(x,y,scale,time,pull,hot)
    local g=love.graphics
    g.push('all')
    g.translate(x,y)
    g.scale(scale)
    g.translate(-left,-top)
    handle(time,pull,hot,true)
    g.pop()
end

local function keycap(x,y,w,h,pull)
    b(ink,x-1,y-1,w+2,h+3,8)
    b('7e2a31',x,y+3,w,h-3,8)
    b('ff962f',x,y,w,h-3,7)
    b('fff281',x+1,y,w-2,h-5,7)
    b('cb602a',x+2,y+2,w-4,h-7,6)
    b('401127',x+3,y+2,w-6,h-8,6)
    local lift=floor(4*pull+.5)
    local yy=y+4+lift
    local hh=h-12-lift
    b('951533',x+5,yy,w-10,hh,4)
    b('cf152c',x+5,yy,w-10,hh-4+lift,4)
    b('f82e28',x+6,yy,w-12,hh-7+lift,4)
    b('ff5134',x+7,yy,w-14,10,4)
    r('ff7641',x+9,yy+1,w-18,4)
    r('ffab53',x+10,yy,w-20,2)
    r('fff2bc',x+14,yy,math.floor(w*.21),1)
    r('ff6537',x+11,yy+hh-6+lift,w-22,1)
    return y+floor(h*.5)-4+lift
end


function Lever.draw(a,pull)
    local hot=ready(a) and a.page=='main' and (a.hover=='lever' or a.hover=='spin')
    handle(a.time,pull,hot,ready(a),a.game.spinning)
    local u=a.game
    if ready(a) or u.spinning then
        local pressed=hot and a.pressed=='spin'
        local y=keycap(left,buttonTop,width,bottom-buttonTop,pressed and 1 or pull)
        if hot then b('fff385',left+5,buttonTop+4,width-10,44,5,0.16) end
        if u.spinning then
            t(L('转动中','Spinning'),middle,y,cream,2,wine,true,width-20)
        else
            local offset=hot and 3 or floor(1+1.5*math.sin(a.time*5))
            for i=0,1 do
                local c=i==0 and 'ffbc37' or 'fff8bb'
                arrow(left+12+i*9+offset,y,c,1)
                arrow(left+width-13-i*9-offset,y,c,-1)
            end
            t(L('拉杆','Spin'),middle,y-8,cream,2,'901227',true)
            b('a6112b',middle-21,y+6,43,16,3)
            t(L('空格','Space'),middle,y+14,cream,1,'76132c',true)
        end
        return
    end
    -- The same footprint becomes a progress display while the balls are out.
    b(ink,left,buttonTop,width,60,7)
    b('477886',left+2,buttonTop+1,width-4,56,6)
    b('122b42',left+4,buttonTop+3,width-8,52,5)
    if u.phase=='drop' then
        local count,total=u.drop.landed,#u.batch
        t(L('落球中 ','Dropping ')..(a.speed or 1)..'×',middle,buttonTop+14,teal,1,ink,true)
        t(L('落袋 ','Landed ')..count..' / '..total,middle,buttonTop+31,cream,1,ink)
        b(ink,middle-56,buttonTop+42,112,8,2)
        if count>0 then r(teal,middle-54,buttonTop+44,floor(108*count/total),4) end
    else
        t(L('结算中','Scoring'),middle,buttonTop+28,gold,1,ink,true)
    end
end

return Lever
