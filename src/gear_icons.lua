-- 40px portraits for the starting equipment. Opaque pixels on a clear canvas.
local P = require('src.pixel')
local r,b,d,q,s = P.rect,P.box,P.disc,P.poly,P.spark
local ink,umber = '151a32','69253b'
local copper,orange,gold,lemon,ivory = 'bd4d2b','ff8830','ffc52e','fff087','fffce5'
local navy,blue,teal,aqua,ice = '16355b','1267a8','06b5cc','57f3e9','c6fffa'
local ruby,red,coral = 'a8123d','ef243d','ff7655'
local draw = {}

function draw.sail()
    -- Two independently rimmed drums on a common brass axle.
    b(ink,0,13,40,14,2)
    b(copper,1,14,38,12,1)
    r(gold,1,15,38,7)
    r(ivory,1,16,38,2)
    for _,x in ipairs({2,20}) do
        b(ink,x,3,18,34,4)
        b(umber,x+1,4,16,32,3)
        b(copper,x+1,4,16,30,3)
        b(orange,x+1,4,16,28,3)
        b(gold,x+1,6,15,23,2)
        r(lemon,x+1,12,15,12)
        r(ivory,x+1,14,1,6)
        r(gold,x+4,4,10,2)
        r(lemon,x+5,4,7,1)
        r(gold,x+5,32,8,2)
        r(orange,x+5,34,8,1)

        -- The blue diamonds disappear around the upper and lower curves.
        b(umber,x+2,6,14,26,3)
        b('bd7050',x+3,7,12,24,2)
        r('e7a358',x+3,9,12,19)
        r('ffda78',x+3,11,12,15)
        r('fff4c6',x+3,13,12,12)
        r(ivory,x+3,14,12,8)
        r(lemon,x+3,12,1,12)
        r('f6b455',x+14,12,1,14)
        q(navy,x+5,7, x+13,7, x+9,11)
        q(teal,x+6,7, x+12,7, x+9,10)
        q(navy,x+5,30, x+9,27, x+13,30)
        q(blue,x+6,30, x+9,28, x+12,30)

        -- Matching lacquered sevens, with a dark lower lip.
        q(ruby,x+4,13, x+14,13, x+14,17, x+10,23, x+10,25,
            x+6,25, x+6,22, x+10,17, x+7,17, x+7,18, x+4,18)
        q(red,x+4,13, x+13,13, x+13,16, x+9,22, x+9,24,
            x+6,24, x+7,21, x+11,16, x+6,16, x+6,17, x+4,17)
        r(coral,x+5,13,7,1)
        r('ffb988',x+5,13,3,1)
        r(coral,x+7,21,1,2)
    end
    s(ivory,6,6,3)
    s(lemon,34,33,3)
    s(ivory,34,33,1)
end

function draw.helm()
    -- A thick cyan case with a recessed ring of twelve adjustable stops.
    d(ink,20,20,19)
    d(navy,20,20,18)
    d(blue,20,19,17)
    d(teal,20,18,16)
    d(aqua,19,18,16)
    d(ice,18,17,15)
    d(navy,20,19,15)
    d(ink,20,19,14)
    for i=0,11 do
        local a=i*math.pi/6
        local dx,dy=math.sin(a),-math.cos(a)
        local function stop(color,inner,outer)
            local function corner(radius,w)
                return 20+radius*dx-w*dy,19+radius*dy+w*dx
            end
            local x1,y1=corner(inner,-2)
            local x2,y2=corner(outer,-3)
            local x3,y3=corner(outer,3)
            q(color,x1,y1,x2,y2,x3,y3,corner(inner,2))
        end
        stop(i==1 and orange or blue,9,14)
        stop(i==1 and gold or i%3==0 and aqua or teal,10,14)
        stop(i==1 and lemon or i%3==0 and ice or aqua,13,14)
    end
    d(navy,20,19,9)
    d(blue,20,19,8)
    d('0c3c6b',20,20,7)
    -- Needle aligned with the gold stop, mounted on a slotted brass pin.
    q(ink,15,17, 27,6, 25,22)
    q(ruby,16,17, 27,6, 24,21)
    q(red,16,17, 26,8, 23,19)
    q(coral,17,17, 26,8, 20,17)
    d(ink,20,19,5)
    d(copper,20,19,4)
    d(gold,20,18,3)
    r(lemon,18,16,4,1)
    r(umber,18,18,5,2)
    r(orange,18,19,5,1)
    r(ice,16,2,7,1)
    -- A brass thumb slider sets the active stop.
    b(ink,8,29,24,10,3)
    b(blue,9,30,22,8,2)
    b(teal,9,30,21,6,2)
    r(aqua,11,30,17,1)
    r(ice,12,30,7,1)
    b(ink,11,32,18,3,1)
    r(navy,12,33,14,1)
    for x=12,28,3 do r(ice,x,35,1,1) end
    b(ink,19,28,8,10,2)
    b(copper,20,29,6,8,1)
    b(gold,20,29,6,6,1)
    r(ivory,21,29,4,1)
    for x=21,24,3 do r(orange,x,31,1,3) end
    s(ivory,8,7,3)
    s(ice,33,30,2)
end

function draw.diver()
    -- Violet cut-glass casing with a stepped hexagonal lip.
    local plum,violet,lilac='462367','8741d5','d289ff'
    q(ink,1,11, 18,0, 35,10, 39,15, 39,31, 23,40, 17,39, 1,29)
    q(plum,2,11, 18,1, 34,11, 38,15, 38,30, 23,39, 17,38, 2,29)
    q(violet,20,34, 35,25, 38,29, 23,38)
    q(lilac,25,34, 35,28, 36,29, 26,35)
    q(violet,34,11, 37,15, 37,26, 34,23)
    r(lilac,36,15,1,6)
    q(ink,1,10, 18,0, 35,10, 35,28, 18,38, 1,28)
    q(violet,2,11, 18,1, 34,11, 34,27, 18,37, 2,27)
    q(lilac,2,11, 18,1, 34,11, 18,19, 2,27)
    q('ffe2ff',2,11, 18,1, 18,3, 3,13)
    q(plum,4,12, 18,4, 32,12, 32,26, 18,34, 4,26)

    -- Each pair of opposing facets reflects the same color.
    local glass={{'c32672','ff6990','ffbbc8'},{copper,gold,lemon},{blue,aqua,ice}}
    for i=0,5 do
        local a=i*math.pi/3
        local dx,dy=math.sin(a),-math.cos(a)
        local function facet(color,x1,y1,x2,y2,x3,y3)
            q(color,18+x1*dx-y1*dy,19+x1*dy+y1*dx,
                18+x2*dx-y2*dy,19+x2*dy+y2*dx,
                18+x3*dx-y3*dy,19+x3*dy+y3*dx)
        end
        local c=glass[i%3+1]
        facet(lilac,13,2, 12,7, 8,5)
        facet(violet,12,7, 8,5, 8,10)
        facet(c[1],14,0, 8,-4, 8,4)
        facet(c[2],1,0, 8,-4, 8,4)
        facet(c[3],1,0, 8,-4, 14,0)
    end
    d(plum,18,19,3)
    d(lilac,18,19,2)
    s(ivory,18,19,2)
    s(ivory,7,8,3)
    s('f6ccff',32,26,2)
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

