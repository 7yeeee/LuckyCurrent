-- Original 24px pegboard badges. Lighting comes from the upper left.
local P=require('src.pixel')
local r,b,d,q,s=P.rect,P.box,P.disc,P.poly,P.spark
local ink,white='14152f','fffef3'
local wine,red,coral,pink='942040','f63148','ff7758','ff85cf'
local wood,orange,gold,cream='934529','fa8b30','ffcb3e','fff39d'
local navy,blue,aqua,ice='284579','2c83d7','53efff','c6ffff'
local plum,purple,lilac='513179','9854eb','d8aeff'
local pine,green,mint='14716d','32d578','a6ff9e'
local draw={}

function draw.potluck()
    -- Round cauldron with gold handles and a rolling heap of coins.
    r(ink,5,18,4,5)
    r(ink,15,18,4,5)
    r(wood,6,19,2,3)
    r(wood,16,19,2,3)
    for _,x in ipairs({0,17}) do
        b(ink,x,9,7,7,2)
        b(gold,x+1,10,5,5,1)
        r(ink,x+2,11,3,3)
    end
    d(ink,12,14,9,7)
    d(plum,12,14,8,6)
    d(purple,11,13,7,5)
    r(lilac,5,13,2,3)
    for _,v in ipairs({{7,6},{11,4},{16,6},{12,7}}) do
        d(wood,v[1],v[2],3)
        d(gold,v[1],v[2],2)
        r(cream,v[1]-1,v[2]-1,2,1)
    end
    b(ink,3,8,18,4,1)
    r(orange,4,9,16,2)
    r(cream,5,9,13,1)
    s(gold,12,15,3)
    s(white,12,15,1)
    s(white,19,4,2)
    s(cream,3,3,1)
end

function draw.bullseye()
    d(ink,10,13,10)
    d(wine,10,13,9)
    d(red,10,12,9)
    d(white,10,12,7)
    d(red,10,12,5)
    d(white,10,12,3)
    d(wine,10,12,2)
    q(ink,9,14,17,3,21,6)
    q(aqua,10,13,18,4,20,6)
    q(ink,15,7,15,4,20,0,20,4,24,4,20,9,16,9)
    q(blue,16,8,16,4,19,2,19,5,22,5,19,8)
    q(ice,15,8,18,3,19,4)
    r(aqua,18,6,2,1)
    s(cream,4,6,1)
    s(gold,21,15,2)
end

function draw.firefly()
    b(ink,4,4,16,19,4)
    b(blue,5,5,14,17,3)
    b(ice,5,5,13,16,3)
    b(pine,6,6,12,15,2)
    b(navy,7,8,10,11,2)
    for _,v in ipairs({{9,11},{14,9},{13,16},{9,18},{16,13}}) do
        local x,y=unpack(v)
        d(green,x,y,3,nil,.28)
        s(mint,x,y,1)
        r(cream,x,y,1,1)
    end
    b(ink,5,1,14,6,1)
    r(wood,6,2,12,4)
    r(orange,6,2,11,2)
    r(gold,7,2,6,1)
    for i=8,16,3 do r(gold,i,4,1,1) end
    r(white,6,9,1,5)
    r(aqua,10,20,4,1)
    s(mint,2,7,1)
    s(cream,21,16,2)
end

function draw.meteor()
    for _,v in ipairs({{4,10,blue,ice},{15,18,purple,lilac},{9,14,blue,aqua}}) do
        local x,y,c,e=unpack(v)
        q(ink,x-3,y-1,x+8,y-9,x+6,y-3,x+1,y+3)
        q(c,x-2,y-2,x+7,y-8,x+5,y-3,x+1,y+2)
        q(e,x-2,y,x+6,y-7,x+1,y+1)
        d(ink,x,y,4)
        d(c,x,y,3)
        d(e,x,y,2)
        s(white,x,y,1)
    end
    s(cream,3,19,2)
    s(ice,14,3,1)
    s(gold,20,5,2)
end

function draw.clover()
    q(ink,10,10,14,11,16,18,21,21,17,23,13,20)
    q(green,11,11,13,11,15,18,19,21,17,22,14,20)
    for i=0,3 do
        love.graphics.push()
        love.graphics.translate(11,11)
        love.graphics.rotate(i*math.pi/2)
        -- Heart lobes rise on alternate sides of the vein.
        d(ink,-6,-3,4)
        d(ink,-3,-6,4)
        q(ink,-6,-6,1,-5,1,1,-5,1)
        d(pine,-6,-3,3)
        d(green,-3,-6,3)
        q(green,-6,-5,0,-5,0,0,-5,-2)
        q(pine,-6,-4,0,0,-5,0)
        r(mint,-4,-8,3,1)
        r(mint,-8,-4,1,2)
        love.graphics.pop()
    end
    d(pine,11,11,2)
    s(cream,11,11,1)
    s(white,4,6,2)
    s(gold,20,3,1)
end

function draw.pinata()
    -- A paper donkey with fringed boots, a rainbow mane and a dark muzzle.
    q(ink,5,10,2,8,1,13,3,17,4,14,8,13)
    r(pink,2,10,2,4)
    for _,x in ipairs({5,14}) do
        r(ink,x,14,5,9)
        r(purple,x+1,16,3,5)
        r(aqua,x+1,18,3,2)
        r(pink,x+1,20,3,2)
    end
    b(ink,4,9,15,10,2)
    r(pink,5,10,13,3)
    r(gold,5,12,13,2)
    r(green,5,14,13,2)
    r(aqua,6,16,11,2)
    for x=6,16,3 do
        r(red,x,12,1,1)
        r(orange,x+1,14,1,1)
        r(pine,x,16,1,1)
    end
    q(ink,11,12,13,6,10,2,12,1,16,4,18,0,20,1,19,6,23,8,23,12,18,12,16,14)
    q(purple,12,11,14,6,12,3,16,5,19,2,18,6,22,9,22,11,17,11,16,13)
    r(pink,14,6,4,5)
    r(ink,16,7,2,2)
    r(white,16,7,1,1)
    r(cream,19,9,3,2)
    r(aqua,11,7,3,2)
    r(gold,12,5,2,2)
    s(cream,5,4,2)
end

function draw.glider()
    q(ink,0,20,9,3,24,1,15,20,11,15)
    q(blue,2,18,10,4,22,2,15,18,11,14)
    q(ice,2,18,10,4,22,2)
    q(aqua,2,18,11,8,22,2)
    q(ink,9,13,22,2,13,15,9,21)
    q(gold,10,13,20,5,12,14,10,18)
    q(white,12,14,22,2,15,17)
    q(red,7,10,9,6,12,5,10,8)
    q(orange,15,17,16,13,19,10,17,15)
    r(aqua,1,21,6,1)
    r(ice,5,19,3,1)
    s(white,6,5,2)
    s(ice,20,18,1)
end

function draw.lifering()
    -- Compression springs under a padded platform and a rebounding ball.
    b(ink,2,19,20,5,2)
    b(navy,3,20,18,3,1)
    r(aqua,4,20,16,1)
    r(ice,5,20,7,1)
    for _,x in ipairs({4,13}) do
        b(ink,x,13,7,8,1)
        r(navy,x+1,15,5,5)
        for y=15,19,2 do
            r(aqua,x+1,y,5,1)
            r(ice,x+1,y,2,1)
        end
    end
    b(ink,0,9,24,7,3)
    b(wine,1,10,22,5,2)
    b(orange,1,10,22,4,2)
    r(gold,3,10,18,2)
    r(cream,4,10,9,1)
    for _,x in ipairs({4,17}) do
        r(red,x,10,3,4)
        r(coral,x,10,3,2)
    end
    d(ink,12,4,4)
    d(blue,12,4,3)
    d(aqua,11,3,2)
    r(white,10,2,2,2)
    for _,x in ipairs({5,18}) do
        r(cream,x,4,1,4)
        r(orange,x,6,1,2)
    end
    s(white,2,5,1)
    s(gold,21,3,2)
end

function draw.balloon()
    for _,x in ipairs({8,15}) do
        r(ink,x-1,12,3,8)
        r(cream,x,13,1,6)
    end
    d(ink,12,8,9,8)
    d(wine,12,8,8,7)
    d(red,11,7,7,6)
    d(cream,12,8,5,7)
    d(orange,12,8,3,7)
    d(gold,11,7,2,6)
    r(ink,9,15,6,2)
    r(red,10,14,4,2)
    r(white,7,4,3,1)
    r(white,6,5,2,2)
    b(ink,8,18,8,5,1)
    r(wood,9,19,6,3)
    r(gold,9,19,6,1)
    r(orange,10,20,2,2)
    s(ice,3,16,2)
    s(cream,21,12,1)
end

function draw.compassrose()
    -- Brass weather vane carrying a bright red pennant.
    b(ink,4,19,16,4,1)
    r(wood,5,20,14,2)
    r(gold,6,20,12,1)
    r(ink,10,3,4,17)
    r(orange,11,3,2,17)
    r(cream,11,3,1,17)
    q(ink,1,5,8,8,16,8,15,4,24,10,15,16,16,12,8,12,1,15,3,10)
    q(red,2,7,8,9,18,9,17,7,22,10,17,13,18,11,8,11,2,13,4,10)
    r(coral,4,9,5,1)
    r(white,8,9,10,1)
    d(ink,12,10,3)
    d(gold,12,10,2)
    r(white,11,9,1,1)
    d(wood,12,3,2)
    d(gold,12,2,1)
    r(aqua,1,17,6,1)
    r(ice,4,15,5,1)
    s(cream,20,4,2)
end

function draw.sonar()
    -- A short, sharp pulse on a round glass display.
    d(ink,12,12,11)
    d(navy,12,12,10)
    d(aqua,12,11,10)
    d(ink,12,11,9)
    for x=8,16,4 do
        r(pine,x,5,1,13)
        r(pine,6,x,13,1)
    end
    q(green,4,11,7,11,9,4,10,4,13,15,15,8,16,8,18,11,21,11,21,13,17,13,16,11,14,18,12,18,10,9,9,13,4,13)
    r(mint,4,11,4,1)
    r(mint,8,7,1,5)
    r(mint,10,6,1,4)
    r(mint,11,10,1,4)
    r(mint,12,14,1,3)
    r(mint,14,12,1,3)
    r(mint,15,9,1,3)
    r(mint,17,11,4,1)
    d(white,9,5,1)
    r(ice,7,3,4,1)
    s(white,19,5,2)
end

function draw.beacon()
    -- A tilted red stage light on a pivoting yoke.
    q(gold,7,8,18,0,24,0,24,9,14,13)
    q(cream,8,8,20,0,24,0,24,6,13,12)
    q(white,10,10,23,0,24,0,24,2,13,12)
    b(ink,2,19,17,5,2)
    b(navy,3,20,15,3,1)
    r(blue,4,20,13,1)
    r(ice,5,20,6,1)
    r(ink,8,14,5,7)
    r(blue,9,15,3,5)
    r(ice,9,17,1,3)
    q(ink,0,12,9,3,19,13,11,21,6,21,0,15)
    q(wine,1,12,9,5,17,13,10,20,6,20,1,15)
    q(red,1,12,9,5,15,11,6,19,1,14)
    q(coral,1,12,9,5,11,7,2,14)
    q(ink,5,5,9,2,20,13,17,17)
    q(orange,7,5,9,3,19,13,17,15)
    q(white,8,4,9,3,19,13,18,14)
    d(ink,10,15,4)
    d(navy,10,15,3)
    d(gold,10,15,2)
    r(white,9,14,2,1)
    s(cream,3,4,2)
    s(white,21,10,2)
    s(gold,21,17,1)
end

local M={}
function M.build()
    local icons={}
    for id,paint in pairs(draw) do icons[id]=P.canvas(24,24,paint) end
    return icons
end
return M
