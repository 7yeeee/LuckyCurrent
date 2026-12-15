-- Dock equipment and extra reel symbols, painted on the same grid as relics.
local P = require('src.pixel')
local r,b,d,q,s = P.rect,P.box,P.disc,P.poly,P.spark
local ink,white,cream = '191c33','fffef2','fff09c'
local gold,amber,copper = 'ffce39','f68d2c','98422e'
local steel,sky,ice = '3b5b78','7db7cb','c4f4ef'
local wine,red,coral = '92203e','f22f43','ff7258'
local draw = {}

function draw.hourglass()
    q(ink,5,4, 19,4, 19,8, 15,12, 19,16, 19,20, 5,20, 5,16, 9,12, 5,8)
    q(steel,6,5, 18,5, 18,8, 14,12, 18,16, 18,19, 6,19, 6,16, 10,12, 6,8)
    q(sky,7,5, 16,5, 16,8, 13,11, 13,13, 17,17, 17,19, 7,19, 7,16, 11,12, 7,8)
    q(ice,7,5, 12,5, 12,14, 8,18, 7,16, 11,12, 7,8)
    q(copper,7,7, 17,7, 13,11, 13,13, 11,13, 11,11)
    q(gold,7,7, 16,7, 12,12)
    r(cream,8,7,5,1)
    q(amber,6,19, 12,14, 18,19)
    q(gold,7,18, 12,14, 15,18)
    r(cream,10,16,3,1)
    r(gold,11,12,1,2)
    r(white,7,8,1,2)
    r(white,8,15,1,2)
    for _,y in ipairs({1,18}) do
        b(ink,3,y,18,5,2)
        b(copper,4,y+1,16,3,1)
        r(amber,5,y+1,14,2)
        r(gold,6,y+1,10,2)
        r(cream,6,y+1,7,1)
    end
    s(white,17,6,2)
end

function draw.lens()
    q(ink,11,15, 15,11, 23,19, 23,21, 21,23, 19,23)
    q(copper,12,15, 15,12, 22,19, 22,21, 20,22)
    q('e66a32',14,14, 15,13, 21,19, 19,20)
    q(gold,13,16, 16,13, 18,15, 15,18)
    r(cream,16,14,1,2)
    r(gold,17,16,2,2)
    d(ink,10,10,9)
    d(copper,10,10,8)
    d(amber,10,9,7)
    d(gold,9,9,7)
    d(ink,10,10,6)
    d('184b9b',10,10,5)
    d('1296d7',9,9,4)
    q('3de4f4',5,10, 9,6, 13,6, 7,13)
    q(ice,5,10, 9,6, 11,6, 6,12)
    q('51cbe8',10,15, 15,10, 14,13)
    r(white,7,8,2,1)
    r(ice,12,12,1,1)
    s(white,5,5,2)
    r(cream,9,2,4,1)
end

function draw.coil()
    -- Porcelain terminal, copper winding and two branching arcs.
    b(ink,4,17,16,6,2)
    b(steel,5,18,14,4,1)
    r(sky,6,19,12,1)
    r(gold,8,20,3,1)
    r(ice,14,20,2,1)
    b(ink,7,4,10,15,2)
    r('442875',8,5,8,13)
    r('7646ca',10,5,3,13)
    for y=7,16,3 do
        b(ink,5,y-1,14,4,1)
        r('b357ff',6,y,12,2)
        r('f4afff',7,y,8,1)
        r('693cb6',15,y+1,3,1)
        r(white,8,y,2,1)
    end
    b(ink,6,1,12,6,3)
    b('733bbb',7,2,10,4,2)
    b('d192ff',8,2,7,3,1)
    r(white,9,2,4,1)
    q('bc69f7',6,2, 0,11, 3,11, 1,17, 7,8, 4,8)
    q('85fbff',6,3, 1,10, 4,10, 2,15, 5,9, 3,9)
    q('c679ff',20,4, 17,12, 20,12, 18,19, 24,9, 21,9, 23,4)
    q(ice,22,4, 18,11, 21,11, 19,17, 23,10, 20,10)
    s(white,17,4,2)
end

function draw.chart()
    -- Rolled parchment ends flanking a map of the islands.
    b(ink,1,3,22,18,3)
    r('198783',3,5,18,14)
    r('57d8bd',3,5,17,12)
    r('99f1c0',5,5,13,2)
    q('238761',4,7, 9,6, 11,9, 8,13, 4,12)
    q(cream,4,7, 9,6, 10,8, 8,11, 4,10)
    q('267562',10,18, 11,14, 16,12, 20,14, 20,18)
    q('ffe289',10,17, 12,14, 17,12, 20,14, 20,17)
    for _,x in ipairs({2,18}) do
        b(ink,x-1,2,6,20,2)
        b(copper,x,3,4,18,1)
        r(amber,x,4,3,15)
        r(cream,x,4,2,13)
        r(white,x,5,1,5)
        r(gold,x,18,3,2)
        r(copper,x+1,19,2,1)
    end
    r(steel,6,14,2,1)
    r(steel,9,13,1,2)
    r(steel,10,11,2,1)
    for i=0,5 do
        r(wine,11+i,8+i,2,2)
        r(wine,16-i,8+i,2,2)
    end
    for i=0,5 do
        r(red,11+i,7+i,2,2)
        r(red,16-i,7+i,2,2)
    end
    r('ffc28f',12,7,1,1)
    r(ink,8,9,1,1)
    r(ink,9,8,1,3)
end

function draw.forge()
    b(ink,6,1,12,10,2)
    r('7f3740',7,2,10,7)
    r(copper,8,2,6,6)
    r('e87639',8,2,8,1)
    r(ink,7,4,10,1)
    r(ink,11,2,1,2)
    b(ink,2,6,20,16,4)
    b('73303d',3,7,18,14,3)
    b(copper,3,7,16,13,3)
    r('e47541',5,8,13,2)
    r(ink,3,11,18,1)
    r(ink,3,15,18,1)
    r(ink,6,12,1,3)
    r(ink,17,12,1,3)
    b(ink,5,9,14,14,5)
    b('871e39',6,10,12,12,4)
    q(red,6,16, 8,12, 9,15, 11,12, 11,8, 15,12, 15,15, 17,13, 18,17, 15,20, 9,20)
    q(amber,7,16, 9,14, 9,16, 12,13, 12,10, 14,13, 14,17, 17,15, 16,19, 9,20)
    q(gold,9,18, 12,14, 13,16, 15,15, 15,20, 10,20)
    q(cream,10,19, 12,16, 14,19)
    b(ink,1,18,22,5,1)
    r(steel,2,20,20,2)
    r(amber,4,19,16,1)
    r(cream,9,19,6,1)
    for x=5,17,3 do r(ink,x,20,2,2) end
end

local function gear(x,y,large,shadow,mid,light)
    local radius = large and 6 or 5
    for i=0,7 do
        local angle = math.pi*(i+(large and 0 or 0.5))/4
        local tx = x + math.floor(radius*math.cos(angle)+0.5)
        local ty = y + math.floor(radius*math.sin(angle)+0.5)
        b(ink,tx-2,ty-2,5,5,1)
        b(shadow,tx-1,ty-1,3,3,1)
        r(mid,tx-1,ty-1,3,2)
        r(light,tx-1,ty-1,2,1)
    end
    d(shadow,x,y,radius-1)
    d(mid,x,y-1,radius-2)
    d(light,x-1,y-1,radius-3)
    d(mid,x,y,radius-2)
    r(light,x-2,y-radius+2,4,1)
    d(ink,x,y,radius-3)
    d(shadow,x,y,radius-4)
    d(ink,x,y,radius-5)
    r(white,x-3,y-3,2,1)
end

function draw.gearbox()
    gear(9,9,true,copper,gold,cream)
    gear(16,16,false,steel,sky,ice)
end

function draw.ruby()
    q(ink,7,2, 17,2, 23,8, 23,15, 16,22, 8,22, 1,15, 1,8)
    q(wine,7,3, 17,3, 22,8, 22,14, 16,21, 8,21, 2,14, 2,8)
    q('ee1038',2,8, 8,3, 16,3, 22,8, 20,14, 16,20, 8,20, 3,14)
    q('ff7991',2,8, 8,3, 16,3, 19,8)
    q('ffb5a6',8,3, 16,3, 14,7, 10,7)
    q('cc1448',2,8, 8,10, 8,15, 2,14)
    q('ff5763',2,8, 10,7, 8,15, 6,10)
    q('aa1946',16,3, 22,8, 16,10)
    q('760e43',16,10, 22,8, 22,14, 16,20, 14,15)
    q('e12b66',17,13, 22,8, 22,14)
    q('ff7b7f',2,14, 8,15, 8,20)
    q('ff4155',8,20, 12,15, 17,20)
    b('ff3240',7,7,10,9,3)
    q('ed153b',8,13, 15,7, 17,10, 16,14, 14,16, 10,16)
    r('ff887e',10,7,5,1)
    s(white,7,7,2)
    s('ffba92',17,15,1)
end

function draw.lime()
    d(ink,12,13,10)
    d('197552',12,13,9)
    d('68c938',12,12,8)
    d('efff9b',12,12,7)
    d('92d832',12,12,6)
    d('b6ed3d',11,11,5)
    for i=0,7 do
        local angle = math.pi*i/4
        for t=0,6 do
            local x = 12+math.floor(t*math.cos(angle)+0.5)
            local y = 12+math.floor(t*math.sin(angle)+0.5)
            r('fffed0',x,y,1,1)
        end
    end
    d(cream,12,12,1)
    r(white,8,10,2,1)
    r('efff9b',14,15,1,2)
    r('83dd38',10,20,5,1)
    q(ink,11,5, 15,1, 22,1, 21,6, 17,8, 13,7)
    q('22824c',12,5, 16,2, 21,2, 20,5, 16,7)
    q('8ee444',12,5, 16,2, 21,2, 16,4)
    s(white,6,7,1)
end

function draw.cone()
    q(ink,4,10, 20,10, 14,23, 10,23)
    q(copper,5,11, 19,11, 13,22, 11,22)
    q(amber,5,11, 17,11, 12,22)
    q(gold,6,12, 13,12, 11,19)
    for y=14,17,3 do
        r(copper,10,y,1,1)
        r(copper,12,y+1,1,1)
        r(copper,14,y,1,1)
        r(cream,11,y+2,1,1)
    end
    b(ink,4,3,16,11,5)
    b('e65980',5,4,14,9,4)
    b('ff99a8',5,4,12,8,4)
    b('ffd6a9',6,5,9,6,3)
    for _,x in ipairs({6,10,14,18}) do
        d(ink,x,11,3)
        d('df4874',x,11,2)
        d('ff929d',x,10,2)
    end
    b('ff9fad',5,7,14,5,2)
    b('ffd6a9',6,6,9,5,2)
    r(white,7,7,4,1)
    r('c53859',13,9,2,1)
    r('935a97',9,10,1,2)
    r(gold,16,8,1,2)
    d(ink,13,4,3)
    d(wine,13,4,2)
    d(red,12,4,1)
    r(white,12,3,1,1)
    r('45983e',14,1,3,1)
end

function draw.pie()
    q(ink,1,10, 23,10, 20,20, 17,22, 7,22, 4,20)
    q(copper,3,11, 21,11, 19,20, 5,20)
    q(amber,3,11, 19,11, 17,19, 5,19)
    for x=6,15,3 do r(copper,x,14,1,5) end
    d(ink,12,11,11,6)
    d(amber,12,11,10,5)
    d(wine,12,10,8,4)
    d(red,11,10,7,3)
    for i=-2,2 do
        local h=3-math.abs(i)
        for j=-h,h do
            r(gold,11+i*3+j,10+j,2,1)
            r(gold,11+i*3-j,10+j,2,1)
        end
    end
    for x=4,20,4 do
        local y=15-math.floor(math.abs(x-12)/4)
        d(copper,x,y,2,1)
        r(gold,x-1,y-1,3,1)
        r(cream,x-1,y-1,1,1)
    end
    d(ink,10,5,3)
    d(wine,10,5,2)
    d(red,9,5,1)
    d(ink,15,6,3)
    d(wine,15,6,2)
    d(red,14,6,1)
    r(white,9,4,1,1)
    r(white,14,5,1,1)
    q('3c8537',10,4, 12,0, 13,0, 16,5, 13,3, 12,2)
end

function draw.juice()
    q(ink,3,6, 21,6, 18,23, 6,23)
    q(steel,4,7, 20,7, 17,22, 7,22)
    q(ice,4,7, 19,7, 16,21, 7,21)
    q(red,5,10, 19,10, 16,20, 8,20)
    q(coral,5,10, 17,10, 15,19, 8,19)
    q(amber,5,10, 18,9, 17,14, 7,16)
    q(gold,6,10, 17,9, 16,12, 7,14)
    q(ink,10,12, 14,1, 22,1, 22,4, 16,4, 13,12)
    q(red,11,12, 15,2, 21,2, 21,3, 15,3, 12,12)
    r(red,15,2,6,1)
    r(white,17,2,2,1)
    r(white,13,6,2,1)
    r(coral,13,7,1,2)
    r(red,12,9,1,2)
    r(white,8,13,1,4)
    r(cream,11,11,1,2)
    r('ffb785',13,15,2,1)
    r(white,9,20,6,1)
    d(ink,6,6,5)
    d(amber,6,6,4)
    d('ffef82',6,6,3)
    d(gold,6,6,2)
    r(white,3,6,7,1)
    r(white,6,3,1,7)
    r('63b946',7,2,4,1)
    r('408548',9,1,3,1)
end

function draw.cookie()
    -- A bite taken from the upper right, with a few stray crumbs.
    q(ink,6,3, 11,1, 15,2, 15,6, 19,7, 19,10, 23,11, 22,17, 18,21, 12,23, 5,21, 1,16, 1,9)
    q(copper,6,4, 11,2, 14,3, 14,7, 18,8, 18,11, 22,12, 21,17, 17,20, 12,22, 6,20, 2,16, 2,9)
    q(amber,6,4, 11,2, 14,3, 14,7, 18,8, 18,11, 22,12, 20,16, 15,19, 8,19, 3,15, 2,9)
    d('ffb94b',10,11,8)
    d('ffce72',9,10,6)
    r(cream,6,5,4,1)
    r(cream,4,7,2,2)
    r('ffc657',8,19,6,1)
    for _,xy in ipairs({{10,6},{6,11},{14,10},{10,16},{17,15}}) do
        local x,y=xy[1],xy[2]
        b(copper,x-2,y-1,4,4,1)
        b('542535',x-2,y-1,4,3,1)
        r('9a4834',x-1,y-1,2,1)
    end
    r(copper,12,13,1,1)
    r(copper,5,15,1,1)
    r(cream,8,8,1,1)
    b(ink,18,1,4,4,1)
    r(gold,19,2,2,2)
    r(copper,20,7,2,2)
    r(amber,21,7,1,1)
end

local M = {}
function M.build()
    local textures = {}
    for id,paint in pairs(draw) do
        textures[id] = P.canvas(24,24,paint)
    end
    return textures
end
return M

