-- Arcade relics. One native 24 x 24 sprite per item.
local P = require('src.pixel')
local r,b,d,q,s = P.rect,P.box,P.disc,P.poly,P.spark
local ink,white,ice = '191c33','fffef2','beffff'
local steel,sky,blue,cyan = '365877','8abdd6','2376bd','38dfff'
local copper,amber,gold,cream = '98422e','ff902b','ffce4a','fff09c'
local wine,red,coral = '92203e','f22f43','ff7258'
local plum,violet,pink = '503381','915cfa','ff66bd'
local draw = {}

function draw.joystick()
    b(ink,1,13,22,10,2)
    b(steel,2,14,20,8,1)
    r(sky,3,19,16,1)
    r(ink,15,20,5,1)
    r(cyan,4,20,2,1)
    q(ink,4,11,20,11,23,17,22,19,2,19,1,17)
    q(sky,5,12,19,12,22,18,2,18)
    r(ice,3,17,17,1)
    d(ink,9,15,4,1)
    r(ink,7,6,4,9)
    r(sky,8,7,2,8)
    r(white,8,10,1,4)
    d(ink,8,5,5,5)
    d(wine,8,5,4,4)
    d(red,8,4,4,3)
    d(coral,7,3,3,2)
    r(white,6,2,3,1)
    r(white,5,3,2,1)
    d(ink,17,14,3,2)
    d(copper,17,14,2,1)
    d(gold,17,13,2,1)
    r(cream,16,12,2,1)
    s(cream,19,5,2)
end

function draw.ticket()
    -- Tilt both the perforations and the notched ends with the ticket.
    for x=1,22 do
        local y=7-math.floor(x/4)
        local edge=math.min(x-1,22-x)
        local cut=math.max(2-edge,0)
        if edge<2 then
            local h=3+edge*2
            r(ink,x,y+cut,1,h)
            r(ink,x,y+14-cut-h,1,h)
            if edge==1 then
                r(cream,x,y+cut+1,1,h-2)
                r(copper,x,y+15-cut-h,1,h-2)
            end
        else
            r(ink,x,y,1,14)
            r(copper,x,y+1,1,12)
            r(amber,x,y+1,1,11)
            r(cream,x,y+1,1,1)
        end
        if edge>1 then
            r(gold,x,y+2,1,9)
            r(cream,x,y+3,1,1)
            r(copper,x,y+10,1,1)
        end
        if x==16 then
            for j=1,11,3 do r(copper,x,y+j,1,2) end
        elseif x==18 or x==19 then
            r(copper,x,y+5,1,4)
        end
    end
    q(wine,9,6,11,10,15,10,12,13,13,16,9,15,6,17,6,13,3,11,7,10)
    q(white,9,7,10,10,14,10,11,12,12,15,9,13,7,15,7,12,5,11,8,10)
    s(white,18,3,2)
    s(cream,5,20,2)
end

function draw.soda()
    b(ink,4,4,15,19,3)
    b(steel,5,5,13,17,2)
    r(sky,7,6,8,16)
    r(ice,8,21,5,1)
    b('104893',5,6,13,15,1)
    b(blue,5,6,11,14,1)
    r(cyan,6,7,3,12)
    r(ice,6,8,1,6)
    q(wine,5,16,18,8,18,13,5,20)
    q(red,5,15,18,7,18,12,5,19)
    q(gold,11,8,15,8,12,12,16,12,8,19,10,14,7,14)
    q(cream,11,8,14,8,11,12,13,12,10,16,11,13,8,13)
    b(ink,5,3,13,3,1)
    r(sky,6,4,11,1)
    r(white,7,4,5,1)
    r(ink,8,2,5,2)
    r(ice,9,2,3,1)
    d(blue,20,4,2)
    d(cyan,20,4,1)
    r(white,19,3,1,1)
    s(ice,2,8,1)
    d(cyan,21,14,1)
    r(white,21,13,1,1)
end

function draw.headset()
    for i=0,11 do
        local rise=({10,6,4,3,2,2,1,1,0,0,0,0})[i+1]
        local height=i<4 and 14-rise or 5
        for _,x in ipairs({i,23-i}) do
            r(ink,x,1+rise,1,height)
            if i>0 then
                r(plum,x,2+rise,1,height-2)
                r(violet,x,2+rise,1,2)
                r(i<6 and pink or ice,x,2+rise,1,1)
            end
        end
    end
    for _,x in ipairs({1,14}) do
        local pad=x==1 and 5 or 14
        local cup=x==1 and 2 or 18
        b(ink,x,11,9,10,2)
        b(plum,x+1,12,7,8,1)
        b(ink,pad,10,5,13,1)
        b(violet,pad+1,11,3,11,1)
        r(pink,pad+1,12,2,8)
        r(white,pad+1,12,1,3)
        b(blue,cup,12,4,8,1)
        r(cyan,cup+1,12,2,7)
        r(ice,cup+1,13,1,4)
    end
    r(pink,12,7,1,7)
    r(pink,13,8,2,2)
    d(pink,11,13,1)
    r(white,10,13,1,1)
end

function draw.cartridge()
    b(ink,2,2,20,19,2)
    b(steel,3,3,18,17,1)
    b(sky,3,3,16,16,1)
    r(ice,4,3,14,1)
    r(ink,6,3,12,12)
    r(plum,7,4,10,10)
    r(violet,7,7,10,5)
    d(amber,12,9,3)
    d(gold,12,8,2)
    r(pink,7,10,10,1)
    q(ink,7,13,7,9,11,13,15,9,17,11,17,14,7,14)
    s(white,9,6,1)
    for i=6,12,2 do
        r(steel,3,i,3,1)
        r(ink,18,i,3,1)
    end
    b(ink,4,17,16,6,1)
    r(steel,5,18,14,4)
    for x=6,18,2 do
        r(amber,x,19,1,3)
        r(cream,x,19,1,2)
    end
    q(steel,10,15,14,15,12,17)
end

function draw.ufo()
    q('178b8d',10,14,14,14,19,23,5,23)
    q('42efbf',10,15,14,15,17,23,7,23)
    q(cream,12,15,14,23,10,23)
    d(ink,12,13,9,4)
    d(plum,12,13,8,3)
    d(pink,12,14,5,1)
    d(ink,12,11,11,4)
    d(steel,12,11,10,3)
    d(sky,12,10,9,2)
    d(ink,12,8,7,6)
    d(blue,12,8,6,5)
    d(cyan,11,7,5,4)
    r(ice,9,4,4,1)
    r(white,8,5,2,2)
    d(ink,12,9,3)
    d('71f293',12,9,2)
    r(ink,11,8,1,2)
    r(ink,13,8,1,2)
    r(sky,5,10,15,1)
    r(ice,7,11,9,1)
    for x=4,20,4 do
        local y=(x==4 or x==20) and 12 or 13
        r(ink,x-1,y-1,3,3)
        r(gold,x-1,y,2,1)
        r(cream,x,y-1,1,1)
    end
    s(white,3,4,2)
    s(cream,20,19,1)
end

function draw.split()
    b(ink,1,5,22,15,3)
    b(steel,2,6,20,13,2)
    b(ink,3,7,18,8,1)
    for _,x in ipairs({6,17}) do
        b(ink,x-4,13,9,10,1)
        b(steel,x-3,14,7,8,1)
        r(sky,x-2,15,2,6)
        r(ink,x-2,17,5,3)
        r(x==6 and cyan or coral,x-1,18,3,1)
        r(ice,x-2,21,4,1)
        d(ink,x,9,6,7)
        d(x==6 and blue or wine,x,9,5,6)
        d(x==6 and cyan or red,x,8,4,5)
        d(x==6 and ice or coral,x-1,7,3)
        r(white,x-3,6,3,2)
        r(white,x-2,5,2,1)
        r(x==6 and ice or gold,x+2,11,2,1)
        r(sky,x-3,14,7,1)
        r(ice,x-2,14,3,1)
    end
    b(ink,0,13,24,4,1)
    r(steel,1,14,22,2)
    r(sky,1,14,22,1)
    r(ice,2,14,4,1)
    b(ink,9,12,6,6,1)
    s(gold,12,15,1)
end

function draw.spring()
    for i=0,1 do
        local y=14+i*3
        q(ink,6,y,17,y+1,17,y+4,6,y+3)
        q(steel,7,y,16,y+1,16,y+3,7,y+2)
        q(ink,5,y+2,18,y,18,y+3,5,y+5)
        q(sky,6,y+2,17,y,17,y+2,6,y+4)
        r(white,8,y+2,4,1)
    end
    b(ink,3,20,17,4,1)
    r(copper,4,21,15,2)
    r(gold,4,21,14,1)
    q(ink,3,2,14,2,15,7,20,8,22,10,22,15,3,15)
    q(wine,4,3,13,3,14,8,20,9,21,11,21,14,4,14)
    q(red,5,3,12,3,13,8,19,9,20,12,5,12)
    r(coral,5,4,2,6)
    b(ink,2,1,13,5,1)
    r(gold,3,2,11,3)
    r(cream,4,2,7,1)
    r(amber,3,4,11,1)
    r(white,10,7,4,1)
    r(cream,11,9,4,1)
    b(ice,16,9,5,5,1)
    r(white,17,9,2,2)
    r(ink,4,12,17,1)
    r(cream,4,13,17,1)
    r(gold,5,14,15,1)
end

function draw.flare()
    for _,a in ipairs({{2,8},{7,3},{16,3},{21,8}}) do
        local x,y=a[1],a[2]
        s(y==3 and gold or pink,x,y,2)
        r(white,x,y,1,1)
        for i=1,3 do
            local t=i/4
            r(i==3 and red or amber,math.floor(x+(12-x)*t),math.floor(y+(11-y)*t),1,2)
        end
    end
    s(coral,12,6,4)
    s(gold,12,6,3)
    s(white,12,6,1)
    b(ink,5,19,14,4,1)
    r(copper,6,20,12,2)
    r(gold,6,20,12,1)
    r(ink,6,11,12,9)
    r(wine,7,12,10,8)
    r(red,7,12,8,8)
    r(coral,8,12,2,8)
    for x=7,16 do
        local y=14+(16-x)%5
        r(cream,x,y,1,1)
        r(gold,x,y+1,1,1)
    end
    b(ink,5,9,14,5,1)
    r(gold,6,10,12,3)
    r(cream,7,10,8,1)
    r(amber,6,12,12,1)
    r(ink,8,10,8,1)
    s(white,12,10,1)
end

function draw.lantern()
    for _,x in ipairs({1,20}) do
        r(gold,x,11,3,2)
        r(cream,x,11,2,1)
        for i=0,2 do
            local u=x==1 and x+i or x+1-i
            r(amber,u,4+i,2,2)
            r(cream,u,4+i,1,1)
        end
    end
    r(gold,11,0,2,3)
    r(white,11,0,1,2)
    b(ink,4,4,16,16,5)
    b(wine,5,5,14,14,4)
    b(red,6,5,12,13,4)
    b(coral,7,6,9,10,3)
    r(white,9,6,4,1)
    r(cream,7,8,1,4)
    s(gold,12,12,4)
    s(cream,12,12,3)
    s(white,12,12,2)
    b(ink,2,16,20,7,2)
    b(steel,3,17,18,5,1)
    r(sky,4,17,14,1)
    r(ice,5,17,6,1)
    r(ink,5,19,14,2)
    for x=6,16,5 do
        r(amber,x,19,3,2)
        r(cream,x,19,2,1)
    end
end

function draw.rainbowrail()
    -- Seven concentric bands between the two metal rails.
    local bands={ink,ice,red,amber,gold,'77e481',cyan,blue,violet,steel,ink}
    for x=0,23 do
        local dx=x-11.5
        for y=2,16 do
            local dy=(18-y)*0.85
            local radius=math.sqrt(dx*dx+dy*dy)
            local color=bands[1+math.floor(13.9-radius)]
            if color then r(color,x,y,1,1) end
        end
    end
    for _,x in ipairs({5,18}) do
        b(ink,x-5,16,11,6,2)
        b(sky,x-4,17,9,4,1)
        d(ink,x,16,3)
        d(ice,x,16,2)
        b(ice,x-4,17,9,3,1)
        r(white,x-1,14,2,1)
        r(white,x-3,17,2,1)
    end
    s(white,7,5,2)
    s(cream,20,3,1)
    s(ice,15,10,1)
end

function draw.frost()
    -- Six branches surround the faceted head of the peg.
    local function branch(c,size)
        for k=0,5 do
            local theta=k*math.pi/3
            local dx,dy=math.sin(theta),-math.cos(theta)
            local function point(u,v)
                local x=math.floor(12.5+u*dx-v*dy)
                local y=math.floor(12.5+u*dy+v*dx)
                r(c,x-size,y-size,size*2+1,size*2+1)
            end
            for t=3,10,0.5 do point(t,0) end
            for t=0.5,3,0.5 do
                point(5+t,t)
                point(5+t,-t)
            end
        end
    end
    branch(blue,1)
    branch(cyan,0)
    r(ice,12,2,1,21)
    d(ink,12,12,6)
    d(blue,12,12,5)
    q(cyan,12,7,17,12,12,17,7,12)
    q(ice,12,7,17,12,7,12)
    q(white,12,7,12,12,7,12)
    q(blue,12,12,17,12,12,17)
    s(white,12,12,2)
    s(ice,3,3,1)
    s(white,20,20,2)
end

local M = {}
function M.build()
    local textures = {}
    for id,paint in pairs(draw) do textures[id]=P.canvas(24,24,paint) end
    return textures
end
return M
