-- Three independent pegboard devices in the same 24px icon grid.
local P=require('src.pixel')
local r,q,d,s=P.rect,P.poly,P.disc,P.spark
local ink,white,cream='14152f','fffffc','ffefaa'
local gold,orange,wood='ffca43','ed7f2c','8c3938'
local blue,aqua,ice='2968c7','61eaff','bdffff'
local pine,leaf,mint='166a58','43dc79','bcff90'
local draw={}

function draw.fork()
    -- Cracking kernel, two mirrored shoots and bright veins.
    for _,dir in ipairs({-1,1}) do
        local function shoot(col,...)
            local pts={...}
            for i=1,#pts,2 do pts[i]=12+pts[i]*dir end
            q(col,unpack(pts))
        end
        shoot(ink,0,15,0,8,4,4,12,3,11,10,7,13,4,13,2,16)
        shoot(pine,1,14,1,8,4,5,11,4,10,9,7,12,3,12)
        shoot(leaf,1,11,2,7,5,5,11,4,8,8,5,10)
        shoot(mint,2,9,3,6,10,5,6,7)
        shoot(mint,1,14,2,11,7,8,4,11)
        shoot(ink,0,22,0,15,4,12,9,14,8,19,4,22)
        shoot(wood,1,21,1,16,4,13,8,15,7,18,4,21)
        shoot(orange,1,20,1,16,4,13,8,15,5,19)
        shoot(gold,2,18,2,15,4,13,7,15,5,17)
        shoot(cream,3,16,4,14,6,15)
    end
    r(mint,11,10,2,4)
    s(cream,12,4,2)
    s(white,11,12,1)
    s(gold,2,19,1)
    s(mint,20,21,1)
end

function draw.nova()
    -- A hot core inside a broken corona with four long primary rays.
    d(ink,12,12,10)
    d('d6444b',12,12,9)
    d(orange,12,12,8)
    d('631c60',12,12,7)
    q(ink,12,0,16,6,22,2,19,9,24,12,19,15,22,22,15,19,
        12,24,9,19,2,22,5,15,0,12,5,9,2,2,9,5)
    q('ff6441',12,1,15,7,20,4,17,10,23,12,17,14,20,20,14,17,
        12,23,10,17,4,20,7,14,1,12,7,10,4,4,10,7)
    q(gold,12,1,14,8,19,5,16,10,23,12,16,14,19,19,14,16,
        12,23,10,16,5,19,8,14,1,12,8,10,5,5,10,8)
    q(cream,12,4,14,10,20,12,14,14,12,20,10,14,4,12,10,10)
    d(white,12,12,3)
    r('fff386',2,1,2,2)
    s(white,21,2,2)
    s(gold,2,20,1)
    r('ff89ac',21,19,2,2)
end

function draw.mirrorboard()
    -- A pair of mirrored blue and violet glass facets sharing one rim.
    q(ink,0,12,6,3,18,3,24,12,17,22,7,22)
    q(blue,1,12,7,4,17,4,23,12,16,21,8,21)
    q(ice,1,12,7,4,17,4,23,12)
    q(ink,2,12,7,5,17,5,22,12,16,20,8,20)
    q('5635b7',3,12,8,6,16,6,21,12,16,19,8,19)
    q('c48bff',12,6,16,6,21,12,12,12)
    q('9272fb',12,12,21,12,16,16,12,18)
    q(blue,3,12,8,6,12,6,12,19,8,19)
    q(aqua,3,12,8,6,12,6,12,12)
    q(ice,6,12,9,6,12,6,9,12)
    q(white,12,6,15,6,18,12,15,12)
    r(ice,3,12,18,1)
    q(gold,12,3,14,12,12,21,10,12)
    r(white,11,9,2,7)
    s(cream,12,12,3)
    s(white,12,12,1)
    s(white,4,5,2)
    s(aqua,20,18,2)
end

local M={}
function M.build()
    local icons={}
    for id,paint in pairs(draw) do icons[id]=P.canvas(24,24,paint) end
    return icons
end
return M
