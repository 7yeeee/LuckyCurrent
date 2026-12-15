-- Three 40 px portraits for the opening hand, on transparent backgrounds.
local P=require('src.pixel')
local r,b,d,q,s=P.rect,P.box,P.disc,P.poly,P.spark
local ink,umber,copper,orange,gold,lemon,ivory='151a32','69253b','bd4d2b','ff8830','ffc52e','fff087','fffce5'
local navy,sea,teal,aqua,foam='16355b','1267a8','06b5cc','57f3e9','c6fffa'
local ruby,red,coral='a8123d','ef243d','ff6343'
local draw={}

function draw.dicecup()
    -- Foot and tapered, fluted gold shell.
    d(ink,16,34,11,4)
    d(umber,16,34,10,3)
    d(orange,16,33,10,3)
    d(gold,16,33,9,2)
    r(lemon,11,35,7,1)
    r(ivory,10,34,4,1)
    q(ink,1,11,32,11,26,34,19,36,11,35,6,33)
    q(copper,2,11,31,11,25,33,18,35,12,34,7,32)
    q(orange,3,11,27,11,23,32,17,34,8,32)
    q(gold,4,13,22,13,20,32,16,33,8,31)
    q(lemon,5,14,11,15,13,32,9,31)
    q(ivory,6,17,8,17,10,29,9,29)
    q(umber,26,16,29,14,25,30,22,32)
    q(lemon,27,15,28,16,25,26)
    -- Velvet opening, with a die suspended in the lip.
    d(ink,16,11,15,7)
    d(copper,16,11,14,6)
    d(gold,16,10,14,5)
    d(lemon,16,10,13,4)
    d(umber,16,10,12,3)
    d('3a1939',16,11,11,2)
    q(ink,8,3,19,0,25,4,23,13,14,15,8,12)
    q('ff9a71',9,4,19,1,24,4,15,7)
    q(ruby,9,4,15,7,15,14,9,11)
    q(red,15,7,24,4,22,12,15,14)
    q(coral,15,7,24,4,23,6,15,8)
    for _,p in ipairs({{11,6},{12,10},{16,8},{20,6},{19,10},{14,3},{18,2}}) do
        r(ivory,p[1],p[2],2,2)
    end
    q(umber,2,11,8,13,17,14,25,13,31,10,30,15,23,18,12,18,4,16)
    q(orange,2,11,8,13,17,14,25,13,31,10,30,14,23,17,12,17,4,15)
    q(gold,2,11,8,13,17,14,25,13,30,11,27,14,20,16,10,16,4,14)
    r(lemon,7,13,7,1)
    r(ivory,10,14,8,1)
    -- Nautical badge.
    d(umber,16,25,7)
    d(gold,16,24,6)
    d(navy,16,24,5)
    d(sea,16,24,4)
    r(gold,15,21,2,7)
    r(lemon,13,23,6,1)
    r(ivory,15,21,2,1)
    for _,x in ipairs({12,18}) do
        r(lemon,x,25,2,2)
        r(gold,x==12 and 13 or 17,27,2,1)
    end
    -- Ivory die with ruby pips, rolled against the base.
    q(ink,21,23,28,19,39,22,39,34,33,39,21,36)
    q(ivory,22,24,28,20,38,23,33,27)
    q('f4d491',22,24,33,27,33,38,22,35)
    q('b87858',33,27,38,23,38,34,33,38)
    q(ivory,22,24,32,27,32,36,22,34)
    q('ffefcc',29,27,32,27,32,36,27,35)
    q('dbab74',34,27,38,23,38,28,34,34)
    r(ruby,28,22,4,2)
    r(red,29,22,2,1)
    for _,p in ipairs({{23,26},{29,28},{26,30},{23,32},{29,33},{34,28},{36,32}}) do
        r(ruby,p[1],p[2],2,2)
        r(red,p[1],p[2],2,1)
    end
    s(ivory,5,15,2)
    s(gold,34,9,3)
    s(ivory,34,9,1)
    s(lemon,3,29,1)
end

local function star(x,y)
    q(ink,x,y-6,x+2,y-2,x+6,y,x+2,y+2,x,y+6,x-2,y+2,x-6,y,x-2,y-2)
    q(gold,x,y-5,x+1,y-1,x+5,y,x+1,y+1,x,y+5,x-1,y+1,x-5,y,x-1,y-1)
    s(lemon,x,y,3)
    s(ivory,x,y,1)
end

function draw.sextant()
    -- Radial brass frame with azure enamel.
    q(ink,1,30,12,4,18,4,37,25,32,31,16,12,7,34)
    q(copper,2,30,13,5,17,5,36,25,33,29,16,10,6,33)
    q(gold,2,29,13,5,17,5,36,25,33,28,16,9,5,31)
    q(lemon,3,28,13,5,16,5,34,24,16,7,5,30)
    q(ink,6,21,13,24,21,23,28,18,32,22,23,28,13,29,5,26)
    q(copper,7,22,13,25,21,24,28,19,31,22,23,27,13,28,6,26)
    q(gold,7,22,13,25,21,24,28,19,30,22,22,26,13,27,6,25)
    -- Engraved limb. The tick marks and the swinging arm share the pivot.
    for y=21,38 do
        for x=0,39 do
            local u,v=x-15,y-5
            local rad=math.sqrt(u*u+v*v)
            if rad>=25 and rad<33 and u>=-.5*v-1 and u<=.96*v+1 then
                local edge=u<-.5*v or u>.96*v
                local tick=math.floor(0.5+math.atan(u/v)*30)
                local c
                if edge or rad<26 or rad>32 then c=ink
                elseif rad<27 then c=lemon
                elseif rad<28 then c=gold
                elseif rad<31 then c=tick%4==0 and ivory or tick%2==0 and rad<30 and aqua or sea
                else c=u<0 and gold or orange end
                r(c,x,y,1,1)
            end
        end
    end
    q(ink,13,6,18,4,24,36,18,37)
    q(copper,14,6,17,5,23,36,19,36)
    q(gold,14,6,16,5,22,35,19,35)
    q(ivory,14,6,15,6,20,33)
    b(ink,16,31,10,7,2)
    b(orange,17,32,8,5,1)
    b(gold,17,32,7,4,1)
    d(umber,21,34,2)
    d(lemon,21,34,1)
    r(ivory,20,33,1,1)
    -- Index mirror and pivot screw.
    b(ink,10,1,11,9,2)
    b(orange,11,2,9,7,1)
    b(gold,11,2,8,6,1)
    d(ink,15,5,3)
    d(teal,15,5,2)
    r(foam,14,4,2,1)
    -- Sighting scope and its two brass collars.
    q(ink,6,9,10,7,39,16,37,22,6,15)
    q(sea,8,9,10,8,38,17,36,21,7,14)
    q(teal,7,10,10,8,36,16,36,19,7,13)
    q(aqua,8,9,10,8,36,16,35,17)
    q(ink,12,8,17,9,15,18,10,16)
    q(orange,13,9,16,10,14,17,11,16)
    q(gold,13,9,16,10,14,15,11,14)
    r(ivory,13,10,2,2)
    q(ink,29,13,34,14,32,22,27,20)
    q(orange,30,14,33,15,31,21,28,20)
    q(lemon,30,14,33,15,32,17,29,16)
    -- Glass objective and graduation knobs.
    d(ink,7,11,6)
    d(copper,7,11,5)
    d(gold,7,10,5,4)
    d(navy,7,11,4)
    d(sea,7,11,3)
    d(teal,6,10,2)
    r(foam,5,9,3,1)
    r(aqua,8,13,2,1)
    for _,p in ipairs({{5,29},{35,25}}) do
        d(ink,p[1],p[2],3)
        d(orange,p[1],p[2],2)
        d(lemon,p[1],p[2]-1,1)
    end
    star(30,6)
    s(foam,5,9,2)
    s(aqua,31,35,2)
    s(ivory,37,10,1)
end

function draw.parrot()
    -- A sweep of long tail feathers behind the folded wing.
    q(ink,13,21,26,24,14,37,9,39,10,35,1,39,4,31)
    q(sea,15,22,24,25,14,36,11,37,15,31,3,37,5,31)
    q(teal,12,25,18,26,8,34,4,36)
    q(aqua,6,31,12,25,15,25,4,35)
    q('75ef4e',13,26,18,27,10,33)
    q(red,16,26,21,26,14,34,11,36)
    -- Scarlet breast and cheek.
    d(ink,19,23,10,11)
    d(ruby,19,23,9,10)
    d(red,20,22,8,9)
    d(coral,24,23,4,5)
    r('ffa051',26,22,2,3)
    d(ink,22,15,11,10)
    d(ruby,22,15,10,9)
    d(red,23,15,9,8)
    d(coral,24,14,8,7)
    d('ffe3ab',25,16,7,6)
    d(ivory,25,15,6,5)
    d(orange,25,16,3)
    d(ink,25,15,3)
    r(ivory,25,13,2,2)
    r(aqua,24,17,2,1)
    r('f4946b',20,18,2,1)
    r('f4946b',22,20,2,1)
    -- Hooked beak with a darker bottom mandible.
    q(ink,29,12,34,13,38,16,39,21,36,25,35,21,33,20,31,24,27,22)
    q(copper,29,18,34,19,30,23,28,21)
    q(gold,30,13,34,14,37,16,38,20,36,23,35,20,29,18)
    q(orange,29,17,35,18,37,21,36,23,35,20,29,18)
    q(lemon,30,13,34,14,37,16,37,18,33,16,30,16)
    r(ivory,31,14,3,1)
    r(umber,30,16,2,1)
    -- Folded emerald wing edged by bright turquoise flight feathers.
    q(ink,3,32,7,22,11,17,16,16,21,19,22,25,16,30,10,32)
    q('08606e',4,31,8,22,11,18,16,17,20,19,21,24,16,29,10,31)
    q(teal,4,31,11,21,18,20,20,25,17,27,17,24,11,30,12,27)
    q(aqua,5,30,12,21,14,24)
    d('07835c',14,22,6,5)
    d('27c949',14,21,5,4)
    q('9cf243',9,22,11,18,16,17,19,19,14,19)
    q('8ef349',10,25,14,20,17,20,15,23)
    r('ecff92',12,18,3,1)
    -- Captain's tricorn with a tiny ivory skull insignia.
    q(ink,6,8,11,8,16,2,19,1,27,1,31,6,36,6,33,13,24,12,12,15)
    q('303057',7,9,12,9,17,3,22,2,27,2,31,7,35,7,32,12,24,11,13,14)
    q('52508a',13,9,17,3,22,2,26,2,29,5,23,4,17,6)
    q('242246',9,10,16,10,22,8,33,8,32,11,23,10,13,13)
    q(orange,7,8,12,12,23,9,31,10,35,6,32,12,23,11,12,14)
    q(lemon,7,8,12,11,22,9,32,10,35,6,32,11,23,10,12,13)
    b(ivory,19,3,7,5,1)
    r(foam,20,8,5,1)
    r(ink,20,5,2,2)
    r(ink,23,5,2,2)
    -- Perch, claws and a gold doubloon.
    b(ink,12,32,21,5,2)
    b(copper,13,33,18,3,1)
    r(orange,14,33,14,1)
    for x=16,22,3 do
        b(ink,x,30,4,6,1)
        r(gold,x+1,31,2,4)
        r(ivory,x+1,31,1,2)
    end
    d(ink,31,31,8)
    d(copper,31,31,7)
    d(gold,31,30,7,6)
    d(lemon,30,30,6)
    d(copper,31,31,5)
    d(orange,31,31,4)
    q(gold,31,26,33,29,36,30,33,32,34,35,31,33,28,35,29,32,26,30,30,29)
    r(ivory,30,29,2,2)
    s(ivory,27,26,2)
    s(gold,4,16,2)
    s(foam,36,2,1)
end

local M={}
function M.build()
    local icons={}
    for id,paint in pairs(draw) do icons[id]=P.canvas(40,40,paint) end
    return icons
end
return M
