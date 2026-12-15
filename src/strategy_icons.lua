-- Enamel pins on the same 24-pixel grid as other cabinet rewards.
local P=require('src.pixel')
local r,b,d,q,s=P.rect,P.box,P.disc,P.poly,P.spark
local ink,white,cream='14152f','fffef6','fff0ab'
local wine,red,coral,pink='8f2343','ef364b','ff7958','ffa2ca'
local wood,orange,gold='934529','f68c32','ffd253'
local navy,blue,aqua,ice='244479','367be0','57eaff','c6ffff'
local plum,purple,lilac='522c80','ac54e6','e3baff'
local pine,green,mint='137165','22cb90','afff99'
local draw={}

local function gem(x,y,c)
    d(ink,x,y,3)
    d(c,x,y,2)
    r(white,x-1,y-1,2,1)
end

function draw.palette()
    d(ink,11,12,11,10)
    d(wood,11,12,10,9)
    d(orange,11,11,10,8)
    d(cream,11,10,9,7)
    d(ink,15,14,3)
    d(wood,15,14,2)
    r(orange,14,15,3,1)
    gem(5,11,green)
    gem(10,6,red)
    gem(8,17,blue)
    gem(17,7,gold)
    q(ink,13,21,20,6,24,2,23,10,16,23)
    q(coral,14,21,21,7,23,5,22,10,16,22)
    q(wood,16,22,22,10,23,9,17,22)
    q(mint,19,10,21,7,23,4,22,9,21,11)
    r(white,20,9,2,1)
    s(cream,3,4,2)
end

function draw.waxseal()
    for i=1,10 do
        local a=i*math.pi/5
        d(ink,math.floor(12.5+math.cos(a)*7),math.floor(10.5+math.sin(a)*7),3)
    end
    q(ink,6,12,18,12,23,24,17,22,14,24,12,17,9,24,6,22,0,24)
    q(orange,6,14,12,14,9,23,6,20,2,22)
    q(gold,12,14,18,14,21,22,17,20,15,23)
    q(gold,7,15,9,16,4,21)
    q(cream,17,15,19,21,15,16)
    d(wine,12,10,9)
    d(red,12,9,8)
    d(coral,11,9,7)
    d(wine,12,10,6)
    d(red,12,10,5)
    q(wood,12,5,14,9,18,9,15,12,16,16,12,14,8,16,9,12,6,9,10,9)
    q(gold,12,4,14,8,18,8,15,11,16,15,12,13,8,15,9,11,6,8,10,8)
    q(cream,12,4,12,11,6,8,10,8)
    s(white,6,5,2)
end

function draw.film()
    b(ink,1,3,22,18,2)
    b(navy,2,4,20,16,1)
    r(ink,2,7,20,10)
    for x=3,20,4 do
        r(ice,x,5,2,1)
        r(aqua,x,18,2,1)
    end
    for i,c in ipairs({red,green,blue}) do
        local x=3+(i-1)*6
        r(c,x,8,5,8)
        q(({pink,mint,ice})[i],x,8,x+5,8,x+5,11,x,14)
        r(white,x,8,3,1)
    end
    s(white,19,6,2)
    s(gold,4,20,2)
end

function draw.macaron()
    b(ink,1,9,22,13,5)
    b(wine,2,12,20,9,4)
    b(red,3,13,18,7,3)
    b(pink,3,13,16,6,2)
    b(ink,1,9,22,7,3)
    b(pine,2,10,20,5,2)
    b(green,3,10,18,4,1)
    r(mint,4,12,14,1)
    b(ink,1,2,22,10,4)
    b(wine,2,3,20,8,3)
    b(red,2,3,19,7,3)
    b(pink,3,3,16,6,3)
    r(white,6,4,6,1)
    for x=4,19,3 do
        r(coral,x,10,1,1)
        r(cream,x,16,1,1)
    end
    s(white,16,5,2)
    r(cream,5,17,4,1)
end

function draw.sunmoon()
    q(ink,0,9,4,4,11,1,18,3,24,9,13,22,10,22)
    q(red,1,9,5,4,12,2,12,20)
    q(coral,4,6,8,4,12,20)
    q(blue,12,2,18,4,23,9,12,20)
    q(navy,15,4,20,6,12,20)
    d(wood,7,8,4)
    d(gold,7,8,3)
    d(cream,7,7,2)
    d(ice,17,8,4)
    d(navy,18,7,3)
    s(white,20,5,1)
    for _,x in ipairs({3,6,10,14,18,21}) do
        q(ink,x-1,12,x+1,12,13,20,11,20)
        q(orange,x,12,x+1,12,13,20,12,20)
    end
    gem(12,20,gold)
end

function draw.chain()
    for i,c in ipairs({gold,aqua}) do
        local x=10*(i-1)
        b(ink,x,5,14,14,5)
        b(i==1 and wood or navy,x+1,6,12,12,4)
        b(c,x+1,6,11,11,4)
        b(ink,x+4,9,6,6,2)
        r(white,x+4,6,5,1)
        r(white,x+2,8,2,1)
    end
    r(ink,9,9,5,6)
    r(wood,10,9,3,6)
    r(gold,10,9,2,5)
    r(cream,10,9,1,3)
    s(white,18,5,2)
    s(gold,5,18,2)
end

function draw.solo()
    -- Trumpet with looped tubing and a flared brass bell.
    b(ink,4,11,14,10,4)
    b(orange,5,12,12,8,3)
    b(gold,5,12,11,7,3)
    b(ink,7,13,8,5,2)
    r(ink,0,8,4,7)
    r(ice,1,9,2,5)
    for x=6,12,3 do
        r(ink,x,6,2,10)
        r(ink,x-1,5,4,3)
        r(gold,x,6,2,1)
        r(orange,x,8,1,7)
    end
    q(ink,3,9,14,9,20,4,23,4,23,20,20,20,15,14,3,14)
    q(wood,3,10,15,10,21,5,22,5,22,19,20,18,15,13,3,13)
    q(gold,3,10,15,10,21,5,21,17,15,12,3,12)
    q(cream,3,10,15,10,21,5,19,9,15,11,3,11)
    r(orange,20,6,2,12)
    r(cream,20,6,1,9)
    s(white,19,7,2)
    s(gold,4,3,1)
end

function draw.coupler()
    -- Parallel red and blue circuits with a shared discharge.
    b(ink,2,3,20,18,4)
    b(navy,3,4,18,16,3)
    b(ink,5,6,14,12,1)
    r(red,4,5,16,3)
    r(pink,4,5,16,1)
    r(blue,4,16,16,3)
    r(aqua,4,16,16,1)
    for x=1,17,16 do
        b(ink,x,7,6,10,1)
        r(orange,x+1,8,4,8)
        r(gold,x+1,8,3,7)
        r(white,x+1,8,2,1)
        r(wood,x+1,10,4,1)
        r(wood,x+1,13,4,1)
    end
    q(ink,12,1,19,1,14,10,19,10,7,23,10,14,5,14)
    q(gold,13,2,17,2,12,11,17,11,9,20,12,13,7,13)
    q(cream,13,2,15,2,10,11,14,11,9,18,11,13,7,13)
    s(white,13,5,2)
end

function draw.safety()
    b(ink,6,1,12,9,2)
    b(gold,7,2,10,7,1)
    r(ink,9,4,6,2)
    b(ink,1,5,22,17,3)
    b(wine,2,6,20,15,2)
    b(red,2,6,20,13,2)
    r(coral,4,6,16,2)
    r(white,4,6,5,1)
    for x=3,19,16 do
        r(wine,x,8,2,12)
        r(gold,x,10,2,4)
        r(cream,x,10,2,1)
    end
    d(wine,12,14,6)
    d(white,12,13,6)
    r(red,10,9,4,8)
    r(red,8,11,8,4)
    r(coral,10,9,3,1)
end

function draw.boost()
    d(ink,12,12,11)
    d(navy,12,12,10)
    d(aqua,12,11,9)
    d(ink,12,12,8)
    d(navy,12,12,7)
    for i=0,8 do
        local a=math.pi*(1+i/8)
        local x,y=math.floor(12.5+math.cos(a)*6),math.floor(13.5+math.sin(a)*6)
        r(i<4 and mint or i<6 and gold or red,x-1,y-1,2,2)
    end
    q(ink,8,14,19,5,14,17)
    q(red,9,14,18,6,14,16)
    q(pink,10,14,18,6,12,14)
    gem(11,14,gold)
    r(ice,10,3,4,1)
    s(white,5,6,2)
end

function draw.duet()
    q(ink,6,6,22,1,22,17,17,17,17,8,11,10,11,19,6,19)
    q(purple,7,7,21,2,21,16,18,16,18,7,10,10,10,18,7,18)
    q(lilac,7,7,21,2,21,4,8,8,8,16,7,16)
    r(pink,18,6,1,9)
    for i,c in ipairs({aqua,pink}) do
        local x,y=6+(i-1)*11,18-(i-1)*3
        d(ink,x,y,5,4)
        d(i==1 and blue or plum,x,y,4,3)
        d(c,x-1,y-1,3,2)
        r(white,x-2,y-2,3,1)
    end
    s(white,4,7,2)
    s(gold,14,20,2)
end

function draw.pilot()
    d(ink,12,5,5)
    d(gold,12,5,4)
    d(ink,12,5,3)
    b(ink,4,5,16,16,3)
    b(wood,5,6,14,14,2)
    b(orange,6,7,12,12,2)
    b(gold,7,8,10,10,2)
    q(red,7,15,12,7,13,12,16,10,17,15,13,19)
    q(cream,9,14,12,10,12,14,15,12,16,15,13,18,10,17)
    s(white,12,14,2)
    for y=5,18,13 do
        b(ink,3,y,18,5,2)
        b(orange,4,y+1,16,3,1)
        r(gold,5,y+1,14,2)
        r(cream,6,y+1,7,1)
    end
    for x=2,21,19 do s(gold,x,12,2) end
    s(white,6,6,2)
end

local M={}
function M.build()
    local icons={}
    for id,paint in pairs(draw) do icons[id]=P.canvas(24,24,paint) end
    return icons
end
return M
