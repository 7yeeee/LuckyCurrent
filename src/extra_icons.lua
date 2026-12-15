-- The second set of equipment portraits, rendered once at native resolution.
local P = require('src.pixel')
local r,b,d,q,s = P.rect,P.box,P.disc,P.poly,P.spark
local ink,white,cream = '191c33','fffef2','fff09c'
local gold,amber,copper = 'ffce39','f68d2c','98422e'
local steel,sky,ice = '3b5b78','7db7cb','c4f4ef'
local wine,red,coral = '92203e','f22f43','ff7258'
local draw = {}

function draw.lemon()
    d(ink,11,13,10)
    d(copper,11,13,9)
    d(amber,11,12,9)
    d('ffe929',10,12,8)
    d('fff9ca',11,12,8)
    d('ffac1e',11,12,7)
    d('ffdb2c',11,12,6)
    d('fff373',10,11,5)
    d('ffca1f',11,12,4)
    r(white,11,5,1,15)
    r(white,4,12,15,1)
    for i=-5,5 do
        r('fff9ca',11+i,12+i,1,1)
        r('fff9ca',11+i,12-i,1,1)
    end
    d(cream,11,12,2)
    r('ffd642',8,20,7,1)
    r(white,6,9,2,1)
    r(white,9,7,1,2)
    r(cream,13,14,1,2)
    q(ink,12,7, 14,3, 18,1, 23,1, 22,6, 19,9, 15,9)
    q('16745c',13,7, 16,3, 22,2, 21,6, 18,8, 15,8)
    q('76d742',13,7, 16,3, 22,2, 17,6)
    r('c9ff74',16,4,3,1)
    s(white,5,7,2)
end

function draw.stardust()
    b(ink,8,1,8,6,1)
    r(copper,9,2,6,3)
    r(amber,9,2,4,3)
    r(cream,10,2,3,1)
    b(ink,6,4,12,4,1)
    r(ink,8,6,8,5)
    d(ink,12,15,9,8)
    r(sky,9,6,6,5)
    r('52498f',11,6,3,5)
    r(ice,7,5,10,2)
    r(white,8,5,5,1)
    r(sky,13,6,4,1)
    d('605bd0',12,15,8,7)
    d('b8dfff',11,14,7,6)
    d('382665',12,15,7,6)
    q('8547ea',5,14, 10,15, 15,12, 19,12, 19,18, 15,21, 9,21, 6,18)
    q('ec7aff',6,16, 12,17, 18,14, 17,18, 13,20, 9,20)
    r('ffb2dc',10,19,5,1)
    r(ice,5,13,1,4)
    r(white,6,11,2,2)
    r(white,8,10,1,1)
    s(gold,13,14,3)
    s(white,13,14,1)
    s(cream,9,17,1)
    s(gold,19,5,2)
    s(white,4,8,1)
end

function draw.mirror()
    -- Gold hand mirror with a fluted handle and blue bevel.
    q(ink,10,15, 15,12, 22,19, 22,21, 20,23, 18,23)
    q(copper,12,15, 15,13, 21,19, 21,21, 19,22)
    q(gold,12,15, 15,13, 21,19, 19,21)
    q(cream,14,15, 15,14, 20,19, 19,20)
    d(ink,20,20,3)
    d(amber,20,20,2)
    d(cream,19,19,1)
    d(ink,10,10,9,10)
    d(copper,10,10,8,9)
    d(gold,10,9,8,8)
    d(cream,9,9,7,8)
    d('562e66',10,10,7,8)
    d('2a4cbd',10,10,6,7)
    d('198deb',10,9,6,6)
    d('51dcfc',9,9,5,6)
    q('a0f5ff',4,9, 9,4, 13,4, 5,13)
    q(ice,7,14, 14,6, 15,8, 9,15)
    r(white,6,7,3,1)
    r(white,8,5,2,2)
    d(copper,16,16,2)
    d(gold,16,16,1)
    s(white,12,10,2)
    s(cream,20,6,2)
    s(white,4,17,1)
end

function draw.crown()
    q(ink,1,6, 8,10, 12,2, 16,10, 23,6, 20,20, 4,20)
    q(copper,2,7, 8,12, 12,4, 16,12, 22,7, 19,19, 5,19)
    q(amber,2,7, 8,12, 12,4, 16,12, 22,7, 19,16, 5,16)
    q(gold,2,7, 8,12, 12,4, 16,12, 22,7, 18,14, 6,14)
    q(cream,3,8, 7,11, 8,15, 5,14)
    q(cream,8,12, 12,4, 12,12)
    for _,pt in ipairs({{3,7},{12,4},{20,7}}) do
        local x,y=pt[1],pt[2]
        d(ink,x,y,2)
        d(gold,x,y,1)
        r(white,x,y-1,1,1)
    end
    b(ink,3,15,18,6,1)
    r(copper,4,16,16,4)
    r(gold,4,16,16,2)
    r(cream,5,16,11,1)
    r(amber,5,19,14,1)
    for _,x in ipairs({7,17}) do
        d(wine,x,17,1)
        r(coral,x,16,1,1)
    end
    q(copper,8,14, 12,9, 16,14, 12,19)
    q('074696',9,14, 12,10, 15,14, 12,18)
    q('34e5ff',9,14, 12,10, 15,14, 12,15)
    r(white,11,13,2,1)
    s(white,5,15,2)
end

function draw.rainbow()
    -- Open arch with a genuinely transparent centre.
    local bands = {ink,red,amber,gold,'6ee468','25d9de','418cff','9860ed',ink}
    for y=3,15 do
        for x=0,23 do
            local dist = math.sqrt((x-11.5)^2+(y-15)^2)
            local color = bands[13-math.ceil(dist)]
            if color then r(color,x,y,1,1) end
        end
    end
    for _,x in ipairs({5,18}) do
        d(ink,x,16,4)
        b(ink,x-5,15,11,6,2)
        d(sky,x,16,3)
        b(sky,x-4,16,9,4,1)
        b(ice,x-4,16,9,3,1)
        d(white,x-1,16,2)
        r(white,x-3,16,6,2)
        r('8ab0fc',x,19,3,1)
    end
    s(white,6,7,2)
    s(cream,18,4,1)
    s(white,12,19,1)
end

function draw.clock()
    d(ink,12,4,4)
    d(gold,12,4,3)
    d(ink,12,4,2)
    r(cream,11,1,3,1)
    b(ink,8,4,8,5,1)
    r(amber,9,5,6,2)
    r(cream,10,5,3,2)
    b(ink,17,5,5,5,1)
    r(gold,18,6,3,2)
    d(ink,12,13,10)
    d(copper,12,13,9)
    d(gold,12,12,8)
    d('623542',12,13,8)
    d('e6be84',12,13,7)
    d('fff1c3',12,12,6)
    r(ink,12,6,1,3)
    r(ink,5,13,3,1)
    r(ink,17,13,3,1)
    r(ink,12,18,1,3)
    for _,x in ipairs({8,16}) do
        for _,y in ipairs({9,17}) do r(copper,x,y,1,1) end
    end
    q(ink,8,11, 9,10, 12,12, 15,8, 16,9, 13,14, 11,14)
    r(ink,9,11,3,1)
    d(wine,12,13,1)
    r(red,12,12,1,2)
    r(red,13,14,1,1)
    r(red,14,15,1,1)
    r(red,15,16,1,1)
    s(white,5,7,2)
end

function draw.battery()
    b(ink,8,1,8,5,1)
    r(steel,9,2,6,3)
    r(ice,9,2,4,2)
    b(ink,4,4,16,19,3)
    b(steel,5,5,14,17,2)
    b(sky,5,5,13,16,2)
    r(white,7,5,8,1)
    r(ice,5,7,2,12)
    b(ink,6,7,12,13,1)
    for y=8,16,4 do
        r('13755d',7,y,10,3)
        r('30cf76',7,y,8,3)
        r('b0ff6d',7,y,7,1)
    end
    r(ice,7,20,9,1)
    q(ink,13,5, 17,5, 14,11, 19,11, 10,21, 8,21, 10,14, 5,14)
    q(amber,14,6, 16,6, 13,12, 17,12, 9,20, 11,13, 7,13)
    q(gold,14,6, 15,6, 12,12, 16,12, 10,18, 12,13, 7,13)
    q(cream,14,6, 12,11, 9,12)
    s(white,6,6,2)
    s(gold,21,15,1)
end

function draw.moon()
    -- Subtract a second disc and shade both edges of the crescent.
    for y=0,23 do
        for x=0,23 do
            local outer = math.sqrt((x-12)^2+(y-12)^2)
            local inner = math.sqrt((x-17)^2+(y-8)^2)
            if outer <= 10.7 and inner >= 8.3 then
                local color = gold
                if outer >= 9.7 or inner <= 9.3 then color = ink
                elseif inner < 10.4 then color = copper
                elseif inner < 11.9 or y > 18 then color = amber
                elseif outer > 8.3 and x < 10 then color = cream end
                r(color,x,y,1,1)
            end
        end
    end
    d('ea8b23',6,12,1)
    r('fff677',6,13,1,1)
    r(amber,8,16,2,2)
    r(cream,9,17,1,1)
    r('ffb222',13,19,2,1)
    s('65414a',16,8,4)
    s(gold,16,8,3)
    s(white,16,8,1)
    s(cream,21,4,1)
    s(white,13,13,1)
    s(white,5,7,2)
end

function draw.gloves()
    -- Padded red boxing glove with a laced cuff.
    b(ink,6,1,15,16,5)
    b(wine,7,2,13,14,4)
    b(red,7,2,12,12,4)
    b(coral,8,3,9,6,2)
    b(red,9,6,9,4,1)
    r('ffd2a0',10,3,5,1)
    r('ffae91',8,5,3,2)
    r(wine,17,8,1,4)
    r(wine,15,10,2,1)
    r('c5224a',12,11,4,1)
    b(ink,2,8,8,8,3)
    q(ink,2,12, 10,10, 16,14, 18,18, 7,18)
    q(wine,3,12, 9,10, 14,13, 18,15, 16,17, 8,17)
    b(coral,3,9,6,6,2)
    q(red,3,12, 5,10, 8,12, 11,13, 15,16, 8,16)
    r('ffce9c',5,9,2,1)
    r(coral,6,14,3,1)
    r(red,12,12,5,2)
    b(ink,6,16,13,7,2)
    b(wine,7,17,11,5,1)
    r(red,8,17,8,4)
    r(coral,8,17,2,4)
    r(cream,10,17,5,4)
    r(white,10,17,4,2)
    r(wine,11,18,3,1)
    r(wine,11,20,3,1)
    s(white,9,5,1)
end

function draw.wrench()
    -- Open jaws at upper right, ring end at lower left.
    q(ink,1,18, 10,9, 10,5, 13,2, 17,1, 18,2, 14,6, 18,10, 22,6, 23,7, 22,11, 19,14, 15,14, 6,23, 3,23, 1,21)
    q(steel,2,18, 11,9, 11,5, 14,2, 16,2, 13,6, 18,11, 22,7, 21,11, 18,13, 15,13, 6,22, 3,22, 2,21)
    q(sky,2,18, 11,9, 11,5, 14,2, 16,2, 13,6, 18,11, 21,8, 20,11, 17,12, 14,12, 5,21, 2,20)
    q(ice,2,18, 11,9, 11,5, 14,2, 16,2, 13,6, 15,8, 4,19)
    q(white,4,16, 11,9, 12,9, 5,16)
    q(steel,6,17, 13,10, 14,11, 7,18)
    d(ink,5,19,2)
    d('2e4b63',5,19,1)
    r(white,4,17,2,1)
    r(sky,16,10,2,1)
    s(white,12,6,2)
    s(cream,7,5,1)
    s(gold,18,18,2)
end

function draw.chest()
    b(ink,1,4,22,17,3)
    b(copper,2,5,20,15,2)
    b('c65b2c',3,5,18,6,2)
    r(amber,5,5,14,1)
    r('e07835',3,7,18,2)
    r('54243b',2,10,20,3)
    r('7b3136',3,14,18,5)
    r('b44829',3,14,18,2)
    r('c96632',3,17,18,1)
    for _,x in ipairs({4,17}) do
        r('552733',x-1,6,5,13)
        r(amber,x,5,3,14)
        r(gold,x,6,2,11)
        r(cream,x,6,2,2)
        r(copper,x+1,9,1,1)
        r(copper,x+1,16,1,1)
    end
    r(ink,2,10,20,4)
    r(amber,2,11,20,2)
    r(cream,3,11,18,1)
    r(gold,4,18,16,1)
    b(ink,8,9,8,8,1)
    b(amber,9,10,6,6,1)
    b(gold,9,10,5,5,1)
    r(cream,10,10,4,1)
    r(ink,11,12,2,3)
    r(ink,10,12,4,1)
    s(white,5,6,2)
    s(gold,17,3,2)
    s(white,20,12,1)
end

function draw.dice()
    q(ink,1,6, 11,1, 13,1, 23,6, 23,17, 13,23, 11,23, 1,17)
    q('7194c3',2,7, 12,2, 22,7, 22,16, 12,22, 2,16)
    q('d9e8fa',2,7, 12,11, 12,21, 2,16)
    q('acbde2',12,11, 22,7, 22,15, 12,21)
    q(white,2,7, 12,2, 22,7, 12,12)
    q('f5f1ee',2,8, 11,12, 11,20, 2,15)
    r('8a94c9',12,12,1,9)
    d(wine,12,7,4,2)
    d(red,12,6,3,1)
    r(coral,10,6,2,1)
    for _,pt in ipairs({{4,11},{9,13},{4,15},{9,17},{15,13},{20,15}}) do
        d(ink,pt[1],pt[2],1)
    end
    s(white,4,7,2)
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
