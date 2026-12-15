-- 24px table device badges. Flat enamel shades keep the silhouettes
-- distinct at the inventory and score sheet scales.
local P=require('src.pixel')
local r,b,d,q,s=P.rect,P.box,P.disc,P.poly,P.spark
local ink,white='141932','fffde5'
local wood,orange,gold,cream='933f24','fc7f24','ffcb3d','fff18b'
local wine,red,coral='8e2248','f73b54','ff8a69'
local plum,purple,pink='572168','ae4fe1','ff8edf'
local navy,blue,aqua,ice='254887','218cd7','4ee6ff','bffeff'
local pine,teal,lime='166664','34d9ad','bfff72'
local paint={}

function paint.amber()
    -- The black inclusion sits below the glossy faceted surface.
    q(ink,1,11,6,3,15,1,22,7,23,15,17,22,8,23,2,18)
    q(wood,2,11,7,4,15,2,21,7,22,15,16,21,8,22,3,17)
    q(orange,2,11,7,4,15,2,21,7,20,14,15,19,7,20,3,16)
    q(gold,3,11,8,5,16,4,19,9,16,16,10,18,5,15)
    q(cream,2,11,7,4,15,2,13,5,8,7,4,13)
    q(cream,5,16,10,18,16,16,13,19,8,20)
    q(wood,17,16,19,9,21,7,20,14)
    d(wood,11,12,3,2)
    r(wood,10,9,2,7)
    r(ink,10,10,2,4)
    r(wood,7,9,2,2)
    r(wood,13,8,2,2)
    r(white,7,5,3,2)
    s(white,18,5,3)
    s(cream,4,19,2)
end

function paint.windchime()
    -- The two glass halves share a clapper and a fluttering paper tag.
    r(ink,10,0,4,5)
    r(gold,11,1,2,4)
    d(ink,12,10,10,8)
    d(plum,12,10,9,7)
    d(purple,12,9,8,6)
    q(pink,3,12,4,7,8,4,13,4,11,7,10,13)
    q(blue,13,3,18,5,21,9,21,13,11,13)
    q(aqua,13,3,17,5,19,10,16,10,12,8)
    d(ink,12,14,9,3)
    d(plum,12,14,7,2)
    r(cream,11,11,2,8)
    d(gold,12,15,2)
    q(ink,10,17,15,17,19,22,13,24,10,22)
    q(red,11,18,14,18,17,22,13,23)
    r(coral,12,18,2,3)
    r(white,7,5,3,2)
    s(white,6,8,2)
    s(ice,20,3,2)
end

function paint.paddle()
    -- Opposing blades and a pair of foaming wakes.
    for _,flip in ipairs({false,true}) do
        local function blade(c,...)
            local v={...}
            if flip then for i=1,#v,2 do v[i]=24-v[i] end end
            q(c,unpack(v))
        end
        blade(ink,0,17,7,10,10,9,17,2,17,1,20,0,24,4,21,7,20,6,13,13,12,16,6,23)
        blade(wood,2,17,8,11,10,10,19,1,22,4,12,13,11,16,6,21)
        blade(gold,2,17,9,10,10,10,19,1,21,3,11,13,6,20)
        blade(pine,2,17,8,11,12,14,6,21)
        blade(teal,2,17,8,11,10,13,4,19)
        blade(ice,2,17,8,11,9,12,3,18)
        blade(cream,18,2,19,1,22,4,21,5)
    end
    for _,x in ipairs({0,12}) do
        r(navy,x,21,12,3)
        r(aqua,x+1,20,10,2)
        r(ice,x+3,19,6,2)
    end
    s(white,12,5,2)
end

function paint.sluice()
    -- Iron gate with a red handwheel. The two streams pass at the sides.
    b(ink,1,5,22,7,2)
    r(navy,2,7,20,3)
    r(ice,3,6,18,1)
    b(ink,6,8,12,11,2)
    r(navy,7,10,10,7)
    for x=8,16,4 do r(blue,x,10,2,6) end
    for _,x in ipairs({2,18}) do
        b(ink,x,8,5,13,1)
        r(blue,x+1,9,3,9)
        r(ice,x+1,9,1,9)
    end
    d(ink,12,6,6)
    d(wine,12,6,5)
    d(red,12,5,4)
    d(ink,12,6,3)
    r(coral,8,5,9,2)
    r(red,11,2,2,9)
    d(gold,12,6,1)
    r(white,9,2,3,1)
    r(ink,0,19,24,5)
    r(blue,1,19,22,4)
    for _,x in ipairs({1,14}) do
        q(aqua,x,21,x+1,17,x+5,15,x+8,16,x+9,21)
        r(ice,x+3,16,4,2)
        r(white,x+2,17,2,2)
    end
    r(ice,8,21,7,1)
end

function paint.mooring()
    -- Twisted coral rope around a brass-capped mooring bollard.
    b(ink,2,16,20,7,2)
    b(navy,3,17,18,5,1)
    r(blue,5,17,14,3)
    r(ink,6,5,12,14)
    r(navy,7,5,10,13)
    r(ice,8,6,2,12)
    b(ink,3,2,18,8,3)
    b(wood,4,3,16,6,2)
    b(gold,4,3,16,4,2)
    r(cream,6,3,10,2)
    for _,y in ipairs({9,13}) do
        b(ink,3,y,18,6,2)
        b(wine,4,y+1,16,4,1)
        r(red,5,y+1,14,2)
        for x=5,17,4 do
            q(coral,x,y+4,x+1,y+1,x+3,y+1,x+2,y+4)
        end
    end
    q(ink,12,18,16,15,24,19,24,24,21,24)
    q(red,14,18,16,16,23,20,23,23)
    r(coral,18,18,2,3)
    s(white,6,4,2)
end

function paint.net()
    -- Knotted mesh, a bright captured ball and a wooden handle.
    q(ink,13,15,17,12,24,19,24,22,21,24,19,24)
    q(wood,14,15,17,13,23,19,23,22,20,23)
    q(gold,15,14,17,13,23,19,21,21)
    b(ink,1,4,19,18,6)
    b(pine,2,5,17,16,6)
    d(ink,10,9,7)
    d(blue,10,9,6)
    d(aqua,9,8,5)
    r(white,7,5,4,2)
    for x=4,16,4 do
        for j=0,5 do
            local y=13+j
            local dx=j%4
            if dx>2 then dx=4-dx end
            r(teal,x+dx,y,1,1)
            r(lime,x-dx,y,1,1)
        end
    end
    b(ink,0,10,21,5,2)
    b(teal,1,11,19,3,1)
    r(lime,2,11,17,1)
    r(cream,8,19,5,1)
    s(white,18,5,2)
end

local M={}
function M.build()
    local icons={}
    for id,draw in pairs(paint) do icons[id]=P.canvas(24,24,draw) end
    return icons
end
return M
