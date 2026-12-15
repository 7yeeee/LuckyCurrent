-- Ball-table relics, on the same 24-pixel grid as the reel relics.
local P=require('src.pixel')
local r,b,d,q,s=P.rect,P.box,P.disc,P.poly,P.spark
local ink,white,ice='191c33','fffef2','beffff'
local gold,cream,amber,copper='ffce4a','fff09c','ff902b','98422e'
local steel,sky='365877','8abdd6'
local draw={}

function draw.portal()
    -- Two tilted apertures, with the marble in transit between them.
    for _,side in ipairs({-1,1}) do
        local x=side<0 and 5 or 18
        for j=-10,10 do
            local y=12+j
            local mid=x+math.floor(side*j/6+0.5)
            local edge=math.floor(5.1*math.sqrt(1-(j/10.6)^2))
            local rim=side<0 and '9a9aff' or 'd483ff'
            r(ink,mid-edge,y,edge*2+1,1)
            if math.abs(j)<10 then
                r('5536b8',mid-edge+1,y,edge*2-1,1)
                r(rim,mid-edge+1,y,edge*2-2,1)
                if math.abs(j)<8 then
                    local w=edge-3
                    r('32205f',mid-w,y,w*2+1,1)
                    r('7042d3',mid-w,y,1,1)
                    r(side<0 and ice or 'ffe5ff',mid+side*(w+1),y,1,1)
                end
            end
        end
    end
    r('9a9aff',4,10,10,1)
    r(white,6,12,8,1)
    r('d483ff',6,14,5,1)
    d(ink,14,12,4)
    d('3977ca',14,12,3)
    d('56dfff',14,11,2)
    r(white,12,10,3,2)
    s(white,4,5,2)
    s(white,20,17,2)
    s('ffb2ff',13,3,1)
end

function draw.pump()
    -- A centrifugal pump with a flanged inlet and upward discharge.
    b(ink,3,19,17,4,1)
    r(steel,4,20,15,2)
    r(sky,5,20,12,1)
    b(ink,15,10,8,9,1)
    r('137693',16,11,6,7)
    r('58eeed',16,12,6,3)
    b(ink,19,9,5,11,1)
    r(copper,20,10,3,9)
    r(gold,20,11,3,5)
    r(cream,20,11,3,2)
    r(ink,2,7,9,9)
    r('15acae',3,7,7,8)
    r(ice,4,8,2,6)
    d(ink,11,14,8)
    d('13819a',11,14,7)
    d('58eeed',10,13,6)
    d(ink,11,14,5)
    d('176287',11,14,4)
    for _,p in ipairs({{9,11},{13,12},{12,16},{8,15}}) do
        r('58eeed',p[1],p[2],2,2)
    end
    d(copper,11,14,2)
    d(gold,11,14,1)
    r(white,10,13,2,1)
    q(ink,0,8, 6,0, 8,0, 14,8, 10,8, 10,12, 4,12, 4,8)
    q('0bb9bb',2,7, 7,1, 12,7, 9,7, 9,11, 5,11, 5,7)
    q('58ffdd',3,6, 7,1, 11,6, 8,6, 8,10, 5,10, 5,6)
    r(white,6,4,2,2)
    s(ice,18,5,2)
end

function draw.gild()
    -- A brass mallet, with a wrapped grip and a freshly gilded pin.
    q(ink,1,18, 12,7, 17,12, 6,23, 3,23, 1,21)
    q(copper,2,18, 12,8, 16,12, 6,22, 4,22, 2,20)
    q('f0713f',2,18, 12,8, 14,10, 4,20)
    for i=0,2 do
        local x,y=3+2*i,17-2*i
        q('6f3137',x,y, x+1,y-1, x+5,y+3, x+4,y+4)
        r(amber,x,y,2,1)
    end
    r(gold,3,19,2,2)
    q(ink,5,6, 10,1, 13,1, 23,11, 23,14, 18,19, 15,19, 5,9)
    q(copper,6,6, 10,2, 13,2, 22,11, 22,14, 18,18, 15,18, 6,9)
    q(amber,6,6, 10,2, 13,2, 22,11, 17,16, 14,16, 6,8)
    q(gold,7,6, 11,2, 13,2, 21,10, 16,15)
    q(cream,9,4, 11,2, 13,2, 21,10, 19,12)
    for _,i in ipairs({0,7}) do
        for j=0,6 do r(copper,8+i+j,10+i-j,1,1) end
    end
    d(copper,14,9,2)
    d(amber,14,9,1)
    r(white,13,8,2,1)
    d(ink,13,20,3)
    d(amber,13,20,2)
    d(gold,13,19,1)
    r(white,12,19,2,1)
    s(white,10,4,2)
    s(cream,4,11,2)
    s(gold,20,4,2)
end

function draw.tide()
    -- Four inward-facing fins around a suspended blue pearl.
    d(ink,12,12,10)
    d('294e96',12,12,9)
    d('4287d9',12,11,8)
    d('152f60',12,12,7)
    for _,side in ipairs({-1,1}) do
        local tip=12+side*5
        local mid=12+side*10
        local tail=side<0 and 0 or 24
        q(ink,tip-side,12, mid,5, mid,10, tail,10, tail,14, mid,14, mid,19)
        q(ink,12,tip-side, 5,mid, 10,mid, 10,tail, 14,tail, 14,mid, 19,mid)
        local start=side<0 and 1 or 20
        r('70caff',start,11,3,2)
        r('70caff',11,start,2,3)
        q('70caff',tip,12, mid-side,7, mid-side,17)
        q('70caff',12,tip, 7,mid-side, 17,mid-side)
        r(ice,start,11,3,1)
        r(ice,11,start,1,3)
        r(ice,12+side*7,11,1,2)
        r(ice,11,12+side*7,2,1)
    end
    d(ink,12,12,4)
    d('1a84dc',12,12,3)
    d('3befff',12,11,2)
    r(white,10,10,3,2)
    r(ice,13,13,1,1)
    s(white,5,5,2)
    s(ice,19,18,1)
end

function draw.arc()
    -- Twin terminals joined by a jagged spark, distinct from the single coil.
    b(ink,1,17,22,6,2)
    b(steel,2,18,20,4,1)
    r(sky,3,18,18,1)
    for _,x in ipairs({5,18}) do
        r(ink,x-3,7,7,12)
        for y=10,16,3 do
            b(ink,x-4,y-1,9,4,1)
            r('7842d0',x-3,y,7,2)
            r('e6a0ff',x-3,y,6,1)
            r(white,x-2,y,2,1)
        end
        d(ink,x,6,4)
        d(copper,x,6,3)
        d(amber,x,5,2)
        r(cream,x-2,4,4,2)
        r(white,x-1,4,2,1)
        r(gold,x-1,20,3,1)
    end
    q('572399',4,7, 11,0, 16,0, 13,6, 21,4, 9,21, 7,21, 11,10)
    q('dc70ff',4,7, 12,0, 15,0, 12,7, 20,5, 8,20, 12,9)
    q(white,4,7, 14,1, 11,7, 19,5, 10,17, 14,8, 8,9, 10,6)
    s('e6a0ff',13,19,1)
    s(white,18,5,2)
end

function draw.relay()
    -- Red channel buoy with a flashing beacon and white-capped wake.
    for _,side in ipairs({-1,1}) do
        for i=0,1 do
            local x=12+side*(6+3*i)
            r(amber,x,4-i,1,3+2*i)
            r(gold,x-side,3-i,1,2)
            r(gold,x-side,7+i,1,1)
        end
    end
    b(ink,8,1,9,9,3)
    b('fc5738',9,2,7,7,2)
    b(gold,10,2,5,6,2)
    r(cream,10,4,4,3)
    r(white,11,3,2,3)
    b(ink,7,8,11,4,1)
    r(steel,8,9,9,2)
    r(sky,9,9,6,1)
    q(ink,8,10, 17,10, 21,19, 4,19)
    q('d02a38',9,11, 16,11, 20,19, 5,19)
    q('ff613e',9,11, 14,11, 15,19, 6,19)
    q(sky,8,13, 17,13, 18,16, 7,16)
    q(white,8,13, 14,13, 15,16, 7,16)
    r('ffb984',10,11,2,2)
    b(ink,2,16,21,6,2)
    b('a32847',3,17,19,4,1)
    r('ff5534',4,17,16,2)
    r('ff9274',5,17,10,1)
    r(cream,6,17,4,1)
    for x=0,23 do
        local y=({19,19,20,20,21,21,20,20})[x%8+1]
        r(ink,x,y,1,3)
        r('37bfe6',x,y,1,2)
        if x%8<4 then r(ice,x,y,1,1) end
    end
end

local M={}
function M.build()
    local textures={}
    for id,paint in pairs(draw) do textures[id]=P.canvas(24,24,paint) end
    return textures
end
return M
