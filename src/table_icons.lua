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
    -- A center ball, two hinged deflectors and outward arrows.
    for _,flip in ipairs({false,true}) do
        local function face(c,...)
            local v={...}
            if flip then for i=1,#v,2 do v[i]=24-v[i] end end
            q(c,unpack(v))
        end
        face(ink,0,17,8,10,12,10,12,16,6,23,2,23,0,21)
        face(pine,1,17,9,11,11,11,11,15,5,22,2,22,1,21)
        face(teal,1,17,9,11,11,11,11,13,4,21,1,20)
        face(ice,1,17,9,11,11,11,2,19)
        face(ink,0,6,5,1,5,4,8,4,8,9,5,9,5,12,0,7)
        local edge=flip and 23 or 0
        local step=flip and -1 or 1
        for i=0,3 do
            r(gold,edge+step*i,6-i,1,1+i*2)
            r(cream,edge+step*i,6-i,1,1)
        end
        r(gold,flip and 17 or 4,6,3,2)
        local x=flip and 19 or 4
        d(ink,x,19,3)
        d(wood,x,19,2)
        d(gold,x,19,1)
        r(white,x-1,18,2,1)
    end
    b(ink,7,0,10,10,3)
    b(navy,8,1,8,8,2)
    b(aqua,8,1,7,7,2)
    r(white,10,2,3,2)
    s(cream,12,19,2)
end

function paint.sluice()
    -- Three scoring gates. The outer two go up, the center goes down.
    b(ink,1,5,22,7,2)
    r(navy,2,7,20,3)
    r(ice,3,6,18,1)
    for _,x in ipairs({1,19}) do
        b(ink,x,8,4,15,1)
        r(blue,x+1,9,2,12)
        r(ice,x+1,9,1,9)
        r(aqua,x+1,20,2,1)
    end
    d(ink,12,6,6)
    d(wine,12,6,5)
    d(red,12,5,4)
    r(coral,9,2,5,1)
    for i=-2,2 do
        r(cream,12+i,6+i,1,1)
        r(cream,12+i,6-i,1,1)
    end
    s(white,8,3,1)
    b(ink,0,11,24,10,2)
    b(navy,1,12,22,8,1)
    for _,x in ipairs({5,12,19}) do
        b(ink,x-3,13,6,6,1)
        if x==12 then
            r(coral,x-2,15,4,2)
        else
            r(aqua,x-2,15,4,2)
            r(aqua,x-1,14,2,4)
            r(white,x-1,15,2,1)
        end
    end
end

function paint.mooring()
    -- Linked red and gold clips with a bright steel joining pin.
    local function link(flip,shade,body,light)
        local function face(c,...)
            local v={...}
            if flip then for i=1,#v do v[i]=24-v[i] end end
            q(c,unpack(v))
        end
        face(ink,0,15,7,8,11,8,16,13,16,17,9,24,5,24,0,19)
        face(shade,1,15,7,9,11,9,15,13,15,17,9,23,5,23,1,19)
        face(body,1,15,7,9,11,9,15,13,15,16,9,22,5,22,1,18)
        face(light,1,15,7,9,10,9,2,17)
        face(ink,4,16,9,11,13,15,8,20,6,20,4,18)
    end
    link(true,wood,gold,cream)
    link(false,wine,red,coral)
    q(ink,5,16, 15,6, 18,6, 18,9, 8,19, 5,19)
    q(blue,6,16, 15,7, 17,7, 17,9, 8,18, 6,18)
    q(ice,6,16, 15,7, 17,7, 6,18)
    q(wood,9,10,11,9,15,13,14,15)
    q(orange,9,10,11,9,15,13,14,14)
    q(gold,9,10,10,9,14,13,13,14)
    r(white,14,8,2,1)
    r(white,14,2,4,1)
    r(white,2,15,2,2)
    s(cream,5,5,2)
    s(white,19,18,2)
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
