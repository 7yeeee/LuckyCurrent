-- Relic portraits, drawn at equipment-slot resolution.
local P = require('src.pixel')
local r,b,d,q,s = P.rect,P.box,P.disc,P.poly,P.spark
local ink,white,cream = '191c33','fffef2','fff09c'
local gold,amber,copper = 'ffce39','f68d2c','98422e'
local steel,sky,ice = '3b5b78','7db7cb','c4f4ef'
local wine,red,coral = '92203e','f22f43','ff7258'
local draw = {}

function draw.cherry()
    b(ink,4,5,16,18,3)
    b(wine,5,6,14,16,2)
    b(red,5,7,12,14,2)
    r(coral,6,8,9,2)
    r('ffae87',6,18,2,2)
    r(coral,8,20,6,1)
    r('dd3155',17,10,1,9)
    b('d18345',5,10,13,9,2)
    b('ffe7a3',5,10,12,8,1)
    r(white,6,10,10,1)
    q('246349',7,15, 11,10, 14,15, 11,12)
    r('49a63d',12,11,3,1)
    for _,x in ipairs({9,13}) do
        d(wine,x,15,2)
        b(red,x-1,13,3,3,1)
        r(white,x-1,14,1,1)
    end
    b(ink,3,2,18,6,2)
    b(coral,4,3,16,4,1)
    for x=6,16,4 do
        r('ffe3b0',x,3,2,4)
        r(red,x,5,2,1)
    end
    r(white,6,3,8,1)
    r(copper,5,7,14,1)
    r(gold,6,7,10,1)
    s(white,6,9,1)
end

function draw.citrus()
    -- Bent paper straw, soda can and a sliced lemon.
    q(ink,11,7, 13,1, 20,1, 20,4, 15,4, 14,7)
    q(white,12,7, 14,2, 19,2, 19,3, 15,3, 13,7)
    r(red,16,2,1,1)
    b(ink,4,5,15,18,3)
    b('16546d',5,6,13,16,2)
    b('10a9b1',5,7,11,14,1)
    r('34ede0',6,8,3,12)
    q('15839a',5,17, 16,11, 16,16, 7,20, 5,20)
    r(ink,5,5,13,3)
    r(ice,6,6,11,1)
    r(white,7,6,4,1)
    r(sky,6,20,11,1)
    r(white,7,20,5,1)
    d('925226',12,14,5)
    d('fff094',12,13,5)
    d(amber,12,13,4)
    d(gold,12,13,3)
    r(white,12,9,1,8)
    r(cream,8,13,9,1)
    for i=-2,2 do r(cream,12+i,13+i,1,1) end
    r('61c549',13,9,3,1)
    r('236a49',14,8,3,1)
    s(white,7,10,1)
    d(ink,20,6,1)
    r(ice,20,5,1,1)
    d('15a8b7',6,3,1)
    r(white,6,3,1,1)
end

function draw.bell()
    d(ink,12,19,3)
    d(copper,12,19,2)
    d(gold,11,19,1)
    d(ink,12,4,3)
    d(amber,12,4,2)
    d(ink,12,4,1)
    r(cream,11,2,2,1)
    b(ink,5,5,15,13,5)
    b(copper,6,6,13,11,4)
    b(amber,6,6,11,10,4)
    b(gold,7,6,8,10,3)
    r(cream,9,8,2,6)
    r(white,10,8,2,2)
    r(white,8,10,2,2)
    r('ffb34a',17,10,1,3)
    r(copper,6,13,13,1)
    r('ffe980',7,14,9,1)
    b(ink,2,15,20,5,2)
    b(amber,3,16,18,3,1)
    r(copper,5,18,14,1)
    r(gold,5,16,12,2)
    r(white,6,16,5,1)
    s(cream,18,7,2)
end

function draw.prism()
    q(ink,11,1, 13,1, 22,11, 22,13, 13,23, 11,23, 2,13, 2,11)
    q('3349a2',12,2, 21,12, 12,22, 3,12)
    q('018bdb',12,2, 21,12, 3,12)
    q('51dffc',12,2, 9,12, 3,12)
    q('198de3',3,12, 9,12, 12,22)
    q('26cef3',15,12, 21,12, 12,22)
    q('aafdfc',12,2, 15,12, 9,12)
    q('37ecff',9,12, 15,12, 12,21)
    q('eaffff',12,3, 12,12, 9,12)
    q('6788f9',12,13, 15,12, 12,21)
    q('c4fcff',4,12, 9,6, 7,12)
    q('77fcff',15,6, 20,12, 17,12)
    r(ice,4,12,16,1)
    s(white,9,10,2)
    s(white,16,14,1)
    s(gold,19,4,1)
    s(cream,4,18,1)
end

function draw.mask()
    q(ink,11,1, 13,1, 16,7, 23,8, 23,10, 18,15, 19,22, 17,22, 12,19, 7,22, 5,22, 6,15, 1,10, 1,8, 8,7)
    q('5f2e92',12,2, 15,8, 22,9, 17,15, 18,21, 12,18, 6,21, 7,15, 2,9, 9,8)
    q('b96bff',12,2, 15,8, 22,9, 12,14, 2,9, 9,8)
    q('edb4ff',12,3, 12,11, 9,8)
    q('8235d8',12,10, 21,9, 16,15, 12,18, 7,15, 3,9)
    q('d089ff',7,15, 12,17, 6,20)
    q('af54eb',12,17, 17,15, 18,20)
    q(ink,4,10, 9,11, 12,14, 10,16, 7,15)
    q(ink,20,10, 15,11, 12,14, 14,16, 17,15)
    q(gold,6,11, 10,13, 10,14, 8,14)
    q(gold,18,11, 14,13, 14,14, 16,14)
    s(cream,12,8,2)
    r(white,4,9,4,1)
    r('f094d6',14,16,2,1)
end

function draw.seven()
    d(ink,12,12,11)
    d(wine,12,12,10)
    d(red,12,11,9)
    d(coral,11,10,8)
    for _,x in ipairs({5,16}) do
        for _,y in ipairs({5,16}) do b(cream,x,y,3,3,1) end
    end
    r(cream,10,2,5,3)
    r('e9b67b',10,19,5,3)
    r(cream,2,10,3,4)
    r('e9b67b',19,10,3,4)
    d(wine,12,12,8)
    d(gold,12,12,7)
    d('fff2bd',12,11,6)
    q(wine,8,8, 17,8, 17,10, 14,14, 13,17, 9,17, 10,14, 14,10, 10,10, 10,12, 8,12)
    q(red,8,8, 17,8, 14,12, 12,16, 10,16, 11,14, 15,9, 8,9)
    r('ff9a59',9,8,5,1)
    s(white,6,6,2)
end

function draw.scrap()
    q(ink,3,7, 21,7, 19,22, 5,22)
    q('176852',4,8, 20,8, 18,21, 6,21)
    q('21a56a',4,9, 17,9, 16,20, 6,20)
    q('73dd76',5,9, 8,9, 8,20, 6,20)
    r('0f6859',17,10,1,7)
    b(ink,8,2,8,5,2)
    r('79ca78',10,3,4,1)
    b(ink,2,4,20,5,2)
    b('27966c',3,5,18,3,1)
    r('86ea93',5,5,13,1)
    r(white,6,5,5,1)
    r('1c6a61',5,8,14,1)
    -- Two bent arrows around the centre of the bin.
    q('12534d',7,15, 10,10, 14,10, 17,15, 15,19, 9,19)
    q(cream,7,14, 10,10, 13,10, 14,11, 16,10, 15,14, 11,13, 12,12, 11,12, 9,15)
    q(cream,17,15, 15,18, 11,18, 9,19, 9,15, 13,15, 12,16, 14,16, 15,15)
    r('cef8b8',6,10,1,4)
end

function draw.engine()
    q(ink,5,13, 19,13, 19,20, 16,19, 12,23, 8,19, 5,21)
    q(red,6,14, 18,14, 18,19, 15,17, 12,22, 9,18, 6,19)
    q(amber,7,14, 17,14, 16,17, 15,16, 12,21, 9,16, 8,18)
    q(cream,10,15, 14,15, 12,19)
    b(ink,2,4,20,9,2)
    for _,x in ipairs({3,17}) do
        b(steel,x,5,4,7,1)
        for y=5,11,2 do
            r(sky,x,y,4,1)
            r(ice,x, y,1,1)
        end
    end
    b(ink,5,1,14,15,3)
    b(wine,6,2,12,12,2)
    b(red,6,2,10,11,2)
    r(coral,8,2,7,1)
    b(ink,7,11,10,5,1)
    r(steel,8,12,8,3)
    r(sky,8,13,8,1)
    r(cream,8,15,8,1)
    d(ink,12,7,5)
    d(amber,12,7,4)
    d(gold,12,6,3)
    d(ink,12,7,3)
    d('47e4ef',12,7,2)
    r(white,11,6,2,1)
    r(cream,7,4,1,3)
end

function draw.magnet()
    q(ink,2,3, 10,3, 10,13, 11,15, 13,15, 14,13, 14,3, 22,3, 22,15, 20,19, 16,22, 8,22, 4,19, 2,15)
    q(wine,3,4, 9,4, 9,14, 11,16, 13,16, 15,14, 15,4, 21,4, 21,15, 19,18, 15,21, 9,21, 5,18, 3,15)
    q(red,3,5, 8,5, 8,15, 10,17, 14,17, 15,14, 15,5, 20,5, 20,14, 18,17, 15,19, 9,19, 5,17, 3,14)
    for _,x in ipairs({3,15}) do
        r(ink,x,4,6,6)
        r(steel,x,4,6,5)
        r(sky,x,4,5,4)
        r(ice,x,4,4,3)
        r(white,x+1,4,2,4)
        r(coral,x+1,10,2,5)
    end
    r('ffb28a',5,15,2,2)
    r(coral,8,18,4,1)
    q(gold,12,1, 14,1, 12,5, 14,5, 10,10, 11,6, 10,6)
end

function draw.compass()
    d(ink,12,4,4)
    d(amber,12,4,3)
    d(ink,12,4,2)
    r(cream,11,1,2,1)
    d(ink,12,13,10)
    d(copper,12,13,9)
    d(gold,12,12,8)
    d(ink,12,13,7)
    d('174966',12,13,6)
    r(steel,12,7,1,12)
    r(steel,6,13,13,1)
    r(white,12,6,1,3)
    r(cream,12,18,1,2)
    r(white,5,13,3,1)
    r(cream,17,13,3,1)
    q(ink,7,19, 9,11, 18,7, 15,16)
    q(ice,7,19, 10,11, 15,15)
    q(sky,7,19, 12,13, 15,15)
    q(coral,10,11, 18,7, 15,15)
    q(red,12,13, 18,7, 15,15)
    d(ink,12,13,2)
    d(gold,12,13,1)
    r(white,12,12,1,1)
    s(white,6,7,2)
end

function draw.anchor()
    -- Two identical glass balls held between sliding steel jaws.
    b(ink,1,3,22,6,2)
    b(steel,2,4,20,4,1)
    r(ice,3,4,18,1)
    r(sky,3,5,18,1)
    for x=6,18,3 do r(ink,x,6,1,2) end
    b(ink,8,1,8,8,2)
    b(copper,9,2,6,6,1)
    b(gold,9,2,6,4,1)
    r(cream,10,2,4,1)
    r(ink,10,4,4,1)
    for _,x in ipairs({0,19}) do
        local inner=x==0 and 3 or 17
        b(ink,x,5,5,15,1)
        r(steel,x+1,6,3,13)
        r(sky,x+1,6,2,11)
        r(ice,x==0 and 1 or 22,9,1,7)
        for _,y in ipairs({7,18}) do
            b(ink,inner-1,y-1,6,5,1)
            r(steel,inner,y,4,3)
            r(sky,inner,y,4,2)
            r(ice,inner,y,4,1)
        end
        d(ink,x+2,7,2)
        d(gold,x+2,7,1)
        r(white,x+1,6,1,1)
    end
    for _,x in ipairs({7,16}) do
        d(ink,x,14,5)
        d(wine,x,14,4)
        d(red,x,13,3)
        d(coral,x-1,12,2)
        r(white,x-2,11,2,2)
        r('ff9882',x+1,16,2,1)
    end
end

function draw.pearl()
    -- Scalloped upper shell and a lavender nacre lip.
    for i=-2,2 do
        d(ink,12+i*4,6+i*i,3,4)
    end
    q(ink,1,10, 23,10, 22,17, 17,22, 7,22, 2,17)
    for i=-2,2 do
        local x,y = 12+i*4,6+i*i
        d('ec6f9b',x,y,2,3)
        d('ffb998',x,y-1,2,2)
        q('e36692',x-2,y, x+2,y, 13,18, 11,18)
        q('f899b3',x-2,y, x,y, 12,17)
        r(cream,x-1,y-2,2,1)
    end
    d('9c417a',12,15,9,4)
    d('572e68',12,15,7,3)
    d('64386e',12,13,6)
    d('8ab1e6',12,13,5)
    d('d6f3ff',11,12,4)
    d('fffefa',11,11,3)
    r('f6c0ef',14,14,2,2)
    r(white,10,9,2,2)
    q('bf508e',2,14, 8,17, 16,17, 22,14, 21,17, 16,21, 8,21, 3,17)
    q('ffa49c',2,14, 8,17, 16,17, 22,14, 20,17, 16,19, 8,19, 4,17)
    r('ffd8ab',8,17,8,1)
    r('ea749f',9,19,6,1)
    s(white,7,10,2)
    s(cream,18,5,1)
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

