-- 40px portraits for the starting equipment. Opaque pixels on a clear canvas.
local P = require('src.pixel')
local r,b,d,q,s = P.rect,P.box,P.disc,P.poly,P.spark
local ink,umber = '151a32','69253b'
local copper,orange,gold,lemon,ivory = 'bd4d2b','ff8830','ffc52e','fff087','fffce5'
local navy,sea,teal,aqua,foam = '16355b','1267a8','06b5cc','57f3e9','c6fffa'
local draw = {}

function draw.sail()
    -- Mast, windblown forked pennant and brass finial.
    b(ink,17,1,5,30,2)
    r('993123',18,4,3,24)
    r(orange,18,4,1,24)
    q(ink,5,2, 12,3, 16,1, 20,1, 20,8, 15,8, 10,10, 4,9, 8,6)
    q('b51e42',7,3, 12,4, 16,2, 19,2, 19,7, 15,7, 10,9, 6,8, 10,6)
    q('ff3f47',7,3, 12,4, 17,2, 18,5, 14,5, 11,7, 8,8, 10,6)
    r('ffad6a',14,3,4,1)
    r('ff7655',10,4,4,1)
    d(ink,20,2,2)
    d(gold,20,2,1)
    r(ivory,19,1,1,1)

    -- Curved aft sail, with a rolled hem and two seams.
    q(ink,18,7, 20,7, 18,15, 18,20, 20,27, 10,25, 2,26, 3,21, 6,16, 12,11)
    q('e56420',18,8, 17,14, 17,20, 19,26, 10,24, 3,25, 4,21, 7,16, 12,12)
    q('ffb120',18,8, 16,15, 16,20, 17,24, 10,23, 4,24, 6,18, 12,12)
    q('ffdf33',18,8, 13,15, 12,21, 14,23, 6,22, 6,19, 9,15)
    q(lemon,17,9, 12,15, 9,21, 5,23, 8,16)
    q(ivory,14,11, 10,16, 8,19, 6,19, 9,15)
    q(gold,7,17, 12,15, 17,15, 17,16, 12,16)
    r(lemon,5,23,8,1)
    r(ivory,6,23,4,1)

    -- Broad, forward-curving golden jib.
    q(ink,20,4, 23,5, 31,11, 35,17, 37,23, 31,23, 21,27)
    q('d85c22',21,5, 30,12, 34,17, 36,22, 31,22, 22,26)
    q('ffb81e',21,5, 30,12, 34,17, 35,21, 30,21, 22,25)
    q('ffdd34',22,6, 29,12, 33,18, 34,20, 29,20, 23,23, 24,15)
    q(lemon,22,6, 29,12, 33,18, 32,19, 29,19, 26,12)
    q(ivory,23,7, 30,13, 32,17, 30,16)
    q('f59623',22,10, 24,17, 24,22, 22,24)
    q(gold,22,16, 27,15, 32,15, 33,16, 27,16)
    q(lemon,23,23, 30,20, 34,20, 34,21, 30,21)
    s(ivory,27,17,2)

    -- Lacquered hull with a raised prow, rubbing strake and portholes.
    q(ink,1,24, 10,25, 17,27, 25,26, 39,22, 37,28, 30,35, 8,35, 3,30)
    q(umber,3,25, 17,28, 25,27, 37,24, 35,28, 29,34, 9,34, 4,30)
    q('d83c26',3,25, 17,28, 25,27, 37,24, 34,28, 27,31, 8,31)
    q(orange,4,26, 17,29, 25,28, 36,25, 34,27, 25,30, 16,30, 5,28)
    q(gold,3,25, 17,28, 25,27, 37,24, 36,25, 25,28, 17,29, 4,26)
    r(ivory,5,26,5,1)
    r(lemon,29,26,4,1)
    for x=10,28,6 do
        local y = (x==10 or x==28) and 30 or 31
        d(ink,x,y,1)
        r(gold,x,y-1,1,1)
    end

    -- Foam curling around the stern and the bow.
    q(ink,0,33, 5,30, 10,33, 15,32, 22,34, 29,31, 33,32, 37,29, 40,31, 37,35, 32,38, 22,37, 16,40, 9,37, 4,37)
    q(sea,1,33, 5,31, 10,34, 15,33, 22,35, 29,32, 33,33, 37,30, 39,31, 35,35, 32,37, 22,36, 16,39, 9,36, 4,36)
    q(teal,1,33, 6,31, 10,34, 15,33, 22,35, 28,32, 33,33, 38,30, 35,34, 31,35, 22,35, 16,38, 9,35, 4,35)
    q(aqua,1,33, 5,31, 10,34, 15,33, 22,35, 16,36, 10,35, 6,34)
    q(foam,23,35, 28,32, 33,33, 37,30, 39,31, 34,34, 29,34)
    r(ivory,3,32,4,1)
    r(foam,12,33,5,1)
    r(aqua,28,36,5,1)
    r(foam,2,29,2,1)
    r(foam,36,27,2,2)
end

-- Draw a hollow band without covering the spaces between the spokes.
local function ring(inner, outer, light, base, shade)
    local radius = math.floor(outer)
    for y=-radius,radius do
        for x=-radius,radius do
            local rr = x*x+y*y
            if rr>=inner*inner and rr<=outer*outer then
                local side = x+y
                r(side < -3 and light or side > 4 and shade or base,20+x,20+y,1,1)
            end
        end
    end
end

function draw.helm()
    -- Eight turned wooden spokes with separate brass ferrules.
    for i=0,7 do
        local dx,dy = math.cos(i*math.pi/4),math.sin(i*math.pi/4)
        local function point(t)
            return 20+math.floor(t*dx+0.5),20+math.floor(t*dy+0.5)
        end
        for _,layer in ipairs({{ink,2},{'b5542c',1},{'ffce61',0}}) do
            for t=3,16 do
                local x,y = point(t)
                d(layer[1],x,y,layer[2])
            end
        end
        local x,y = point(16.45)
        d(ink,x,y,3)
        d(copper,x,y,2)
        d(gold,x,y-1,1)
        r(orange,x-2,y,3,1)
        r(ivory,x-1,y-1,1,1)
        x,y = point(14)
        d(ink,x,y,2)
        d(gold,x,y,1)
        r(ivory,x,y-1,1,1)
    end

    ring(9.4,14.2,ink,ink,ink)
    ring(10.2,13.5,lemon,gold,copper)
    ring(10.5,12.8,'12728d',navy,'453458')
    ring(10.7,12.5,aqua,'0abfbf','087f91')
    ring(11.2,12.1,'47ddd5','0aa4b1','07617b')
    for _,xy in ipairs({{8,20},{12,12},{20,8},{28,12},{32,20},{28,28},{20,32},{12,28}}) do
        local x,y=xy[1],xy[2]
        d(navy,x,y,2)
        d(gold,x,y,1)
        r(ivory,x-1,y-1,2,1)
        r(orange,x,y+1,1,1)
    end

    -- Faceted sapphire, bezel and glints.
    d(ink,20,20,6)
    d(orange,20,20,5)
    d(gold,20,19,5)
    r(lemon,17,15,6,1)
    d(navy,20,20,4)
    d('214299',20,20,3)
    q('0ea8ee',16,19, 19,16, 22,16, 24,19, 22,24, 18,23)
    q(aqua,16,19, 19,16, 22,16, 24,19)
    q('2163ba',16,19, 24,19, 20,24)
    q('16e0ec',18,19, 22,19, 20,24)
    r(foam,17,18,4,1)
    s(ivory,18,18,2)
    s(ivory,11,10,2)
    s(aqua,30,29,2)
end

local function bubble(x,y,radius)
    d(navy,x,y,radius)
    d(aqua,x,y,radius-1)
    if radius>2 then d(sea,x,y,radius-2) end
    r(foam,x-1,y-1,2,1)
    r(ivory,x-1,y,1,1)
end

function draw.diver()
    -- Brass collar, shoulder plate and side valve.
    b(ink,5,26,31,13,4)
    b(umber,6,28,29,10,3)
    b(copper,7,27,27,9,2)
    b(orange,8,27,24,8,2)
    r(gold,10,34,18,1)
    for _,x in ipairs({10,17,24,31}) do
        d(umber,x,35,2)
        d(gold,x,35,1)
        r(ivory,x-1,34,2,1)
    end
    b(ink,1,15,11,12,3)
    b(copper,2,16,8,10,2)
    r(orange,3,17,3,8)
    for y=17,23,3 do
        r(umber,2,y+1,5,1)
        r(lemon,2,y,3,1)
    end

    -- Domed copper shell and crown.
    b(ink,12,1,15,7,2)
    b(copper,13,2,13,5,1)
    r(gold,14,2,10,1)
    d(ink,20,18,16)
    d(umber,20,18,15)
    d('d55225',20,17,14)
    d(orange,19,16,13)
    d('ffac31',18,15,12)
    q(gold,6,16, 8,10, 13,6, 19,4, 25,5, 28,7, 20,6, 13,10, 10,16)
    r(lemon,13,6,6,2)
    r(lemon,10,8,4,2)
    r(ivory,11,8,3,1)
    r('ff8251',28,9,3,2)
    r('fa632f',29,11,2,4)

    -- Starboard earpiece with a small grille.
    b(ink,29,13,10,15,4)
    b(copper,30,14,8,13,3)
    b(gold,31,14,6,12,2)
    b(umber,32,16,5,9,2)
    for y=17,23,2 do
        r(orange,32,y,5,1)
        r(lemon,32,y,2,1)
    end
    r(ivory,32,14,3,1)

    -- Bolted porthole, inner gasket and violet glass.
    d(ink,18,20,13)
    d(umber,18,20,12)
    d(copper,18,19,11)
    d(orange,18,19,10)
    q(gold,7,19, 9,14, 13,10, 17,8, 22,9, 26,12, 22,12, 13,16, 10,23)
    d(ink,18,20,9)
    d('3f236b',18,20,8)
    d('6332af',18,19,7)
    d('8746dc',18,18,6)
    q('ae62f0',11,18, 15,13, 20,13, 24,16, 20,16, 13,22)
    q('6938cc',13,24, 22,15, 25,18, 25,22, 21,26, 16,26)
    q('492282',15,25, 22,18, 25,17, 25,22, 21,26, 18,27)
    q('aa57ef',20,26, 25,21, 25,23, 22,26)
    q('edadff',11,19, 15,14, 19,13, 12,22)
    r('ffe2ff',14,15,3,2)
    r('a3c7ff',18,14,3,1)
    r('eea4ff',22,24,2,1)
    r('af79fc',15,24,2,1)
    for _,xy in ipairs({{18,9},{25,12},{29,20},{25,28},{18,31},{11,28},{7,20},{11,12}}) do
        local x,y=xy[1],xy[2]
        d(umber,x,y,1)
        r(gold,x-1,y-1,2,2)
        r(ivory,x-1,y-1,1,1)
    end
    s(ivory,14,17,2)
    s('e6acff',22,21,1)
    bubble(35,5,3)
    bubble(31,10,2)
    bubble(5,8,2)
    r(foam,8,3,1,2)
    r(aqua,37,10,2,2)
end

local M = {}
function M.build()
    local textures = {}
    for id,paint in pairs(draw) do
        textures[id] = P.canvas(40,40,paint)
    end
    return textures
end
return M

