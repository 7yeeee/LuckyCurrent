-- The six arcade districts share a skyline. The sky follows the route into night.
local P=require('src.pixel')
local b,r,d,q=P.box,P.rect,P.disc,P.poly
local skies={
    {'2185c2','67d2e6','aef2ed','ffed9a','067995','16bec7'},
    {'1a8cb2','60e2de','a1fff0','fff493','136e96','26cacc'},
    {'4165ad','8da4df','ffd9b0','fff6d1','265f9a','23b7de'},
    {'bf4c62','ff8563','ffbf70','fff194','483261','bf546d'},
    {'3e3079','9859a9','ff98a1','ffe2bf','242550','855499'},
    {'161d53','2b3b81','588bc5','fff7cc','122849','176395'}
}

local ink,ivory,gold,red='192039','fff8cc','ffca41','f34a49'
local plum,blue='672541','314972'

local function street(i)
    local c=skies[i]
    r(c[1],0,0,84,56)
    r(c[2],0,16,84,17)
    r(c[3],0,27,84,15)
    local sun=({13,68,16,13,66,8})[i]
    if i>=5 then
        d(c[4],sun,9,6)
        d(c[1],sun+3,7,5)
        for x=3,83,9 do
            if math.abs(x-sun)>7 then P.spark(ivory,x,2+x*7%17,x%2) end
        end
    else
        d(c[4],sun,12,8)
        for _,x in ipairs({2,62}) do
            r(c[3],x,18,20,2)
            r(c[3],x+5,16,11,3)
            r(c[3],x+9,14,5,3)
        end
    end

    -- Distant rooftops, a raised curb and stripes on the road.
    for x=0,83,9 do
        local y=24+(x*5+i*3)%11
        r(c[5],x,y,10,45-y)
        r(c[5],x+2,y-2,5,3)
        for k=y+2,40,5 do r(c[6],x+2,k,5,2) end
    end
    r(ink,0,45,84,11)
    r(c[5],0,46,84,3)
    r(c[3],0,46,84,1)
    for x=3,83,14 do r(c[4],x,52,7,1) end
end

local function lamp(x)
    r(ink,x-1,32,3,14)
    b(ink,x-4,27,9,10,3)
    b(gold,x-3,28,7,7,2)
    d(ivory,x,31,2)
    r(ink,x-3,44,7,2)
end

local function door(x,y,tint)
    b(ink,x-8,y,17,46-y,2)
    r(tint,x-6,y+2,13,43-y)
    r(ink,x,y+2,1,43-y)
    r(ivory,x-5,y+3,2,5)
    r(ivory,x+2,y+3,2,5)
end

local function cherryStreet()
    for _,x in ipairs({0,59}) do
        r(blue,x,29,25,16)
        r(ink,x,28,25,2)
        for n=x+2,x+19,6 do r('87deec',n,33,4,7) end
    end
    b(ink,17,21,50,25,3)
    r('ffb460',19,23,46,21)
    door(42,31,'3994ac')
    for _,x in ipairs({21,53}) do
        r(plum,x,33,11,9)
        r('7de8ed',x+1,34,9,6)
        r(ivory,x+2,34,2,4)
        r('e7ffff',x+4,34,3,1)
        r('f87643',x,42,11,1)
    end
    b(ink,14,23,56,9,2)
    for j=0,8 do
        local x=15+j*6
        b(j%2==0 and red or ivory,x,24,6,7,1)
        r(j%2==0 and 'ff9071' or 'fffefe',x,25,6,2)
    end
    -- A pair of cherries crowns the striped arcade awning.
    q(ink,33,16, 43,4, 47,4, 52,16, 49,16, 44,8, 36,17)
    q('72bb45',35,16, 44,5, 46,5, 51,16, 45,7)
    q(ink,43,6, 51,2, 56,3, 60,10, 50,10)
    q('93e14c',46,6, 52,3, 56,5, 58,9, 53,7)
    for _,x in ipairs({35,49}) do
        d(ink,x,16,7)
        d('b82741',x,16,6)
        d('ff393b',x-1,15,5)
        r(ivory,x-3,12,3,2)
        r('ffac86',x-4,14,2,2)
    end
    lamp(7)
    lamp(76)
end

local function lemonGarden()
    r('65ba66',0,34,84,22)
    q('ffda84',38,34, 46,34, 66,56, 18,56)
    for j=0,2 do
        local y=40+j*6
        r('eaa957',35-5*j,y,14+10*j,1)
        r('ffeaaa',36-5*j,y+1,12+10*j,1)
    end
    for _,x in ipairs({2,17,67,82}) do
        r(ink,x-2,30,5,16)
        r('8b4339',x-1,31,2,15)
        d(ink,x,27,10,11)
        d('208453',x,27,9,10)
        d('71cd53',x-1,25,8,7)
        d('b4e658',x-2,22,5,3)
        for _,dx in ipairs({-5,1,5}) do d(gold,x+dx,24+(dx+4)%8,2) end
    end
    for _,x in ipairs({25,54}) do
        r(ink,x,21,6,24)
        r(ivory,x+1,22,4,21)
        b('216447',x-2,39,10,7,2)
        r('94da41',x-1,40,7,2)
    end
    b(ink,23,19,39,8,3)
    b('168b60',24,20,37,6,2)
    for x=26,58,4 do r(ivory,x,22,2,2) end
    -- Lemon and leaf on the garden gate.
    q(ink,29,21, 32,13, 41,7, 54,5, 56,8, 52,18, 42,24, 30,24)
    q('ee961b',31,22, 33,14, 42,8, 54,7, 51,17, 41,22)
    d('ffe32b',42,15,9,6)
    q(ivory,34,17, 37,13, 44,10, 39,14, 37,17)
    q(ink,43,9, 34,9, 29,3, 37,2)
    q('8dde48',41,8, 35,7, 32,4, 37,4)
    for _,x in ipairs({0,65}) do
        b('1e7552',x,43,19,10,4)
        b('90dd48',x,43,19,5,2)
        for n=x+3,x+16,5 do r(ivory,n,46,2,2) end
    end
end

local function bellTower()
    for _,x in ipairs({8,56}) do
        r(ink,x,32,21,13)
        r('ffd08a',x+1,33,19,11)
        q(plum,x-3,34, x+10,25, x+24,34)
        q(red,x,33, x+10,27, x+19,33)
        for j=x+3,x+16,6 do r(blue,j,36,3,7) end
    end
    r(ink,26,12,32,34)
    r('ffb557',28,13,28,31)
    r(ink,31,12,22,18)
    r(ivory,28,15,1,13)
    r(ivory,53,15,1,13)
    q(ink,23,14, 42,1, 61,14)
    q(red,27,13, 42,3, 57,13)
    q('ff9b55',27,13, 42,3, 36,13)
    r(gold,29,13,26,1)
    d(gold,42,2,2)
    r(plum,24,30,36,3)
    r(ivory,25,30,34,1)
    door(42,33,blue)
    d('e99527',42,27,2)
    d(gold,42,16,2)
    b('f49c1b',35,16,15,10,4)
    b('ffde33',36,16,10,10,4)
    r(ivory,38,18,3,4)
    r('d46c1e',35,23,15,1)
    q(gold,33,27, 35,24, 50,24, 52,27)
    r(ivory,34,25,12,1)
    lamp(5)
    lamp(78)
end

local function diamondCity()
    for j,x in ipairs({0,15,53,68}) do
        local y=({24,16,21,12})[j]
        r(ink,x+7,y-6,2,7)
        r(ink,x+3,y-3,10,5)
        r(ink,x,y,16,46-y)
        r(blue,x+2,y+2,12,43-y)
        r('6ea4cc',x+2,y+2,2,43-y)
        for k=y+4,42,5 do
            r('59cbe3',x+6,k,6,2)
        end
    end
    r(ink,28,29,28,17)
    r(ink,32,24,20,6)
    for x=31,52,5 do r('417ab6',x,30,3,14) end
    r('7ceaff',33,26,18,2)
    door(42,34,'34bdd2')
    q(ink,24,14, 32,5, 52,5, 60,14, 42,31)
    q('2c72c4',26,14, 33,7, 51,7, 58,14, 42,29)
    q('65f3ff',26,14, 33,7, 51,7, 58,14)
    q('2299da',33,7, 42,7, 35,14)
    q('2299da',42,7, 51,7, 49,14)
    q('29dcf9',35,14, 49,14, 42,28)
    q('ccffff',26,14, 35,14, 42,28)
    q(ivory,35,14, 42,7, 39,14)
    r('e5fffd',27,13,30,1)
    P.spark('ffffff',34,13,3)
end

local function starHall()
    q('c986ba',8,34, 1,3, 16,8, 19,34)
    q('c986ba',65,34, 77,8, 84,3, 74,34)
    b(ink,13,25,58,21,4)
    r('9a4073',16,27,52,17)
    for _,x in ipairs({19,59}) do
        r(plum,x,32,6,12)
        r('ff7564',x,32,3,12)
    end
    door(42,33,'c4375d')
    b(ink,9,20,66,14,5)
    b('ed4d83',11,22,62,10,3)
    b('692b65',13,24,58,6,2)
    for x=15,69,6 do d(ivory,x,27,1) end
    q(ink,42,1, 47,11, 59,13, 50,21, 52,32, 42,27, 32,32, 34,21, 25,13, 37,11)
    q(gold,42,4, 46,13, 55,14, 48,20, 50,29, 42,25, 34,29, 36,20, 29,14, 38,13)
    q('fff68b',42,4, 42,18, 29,14, 38,13)
    q('fff68b',34,29, 36,20, 42,18)
    q('ff9130',42,18, 55,14, 48,20, 50,29)
    P.spark(ivory,39,14,2)
end

local function redPalace()
    for _,x in ipairs({16,68}) do
        r(ink,x-9,23,19,23)
        r(plum,x-7,24,15,20)
        r(red,x-7,24,3,20)
        r(gold,x-10,24,21,2)
        b(ink,x-10,13,21,12,6)
        b('af2643',x-8,14,17,10,5)
        b(red,x-7,14,11,10,4)
        r(gold,x-1,10,3,6)
        d(ivory,x,10,1)
        b(ink,x-3,30,7,11,3)
        b(gold,x-2,31,5,8,2)
    end
    b(ink,22,18,40,28,5)
    r('b32945',24,23,36,21)
    r(gold,22,24,40,3)
    for _,x in ipairs({26,55}) do r(gold,x,29,3,15) end
    door(42,30,plum)
    b(gold,27,3,30,25,5)
    b(ink,29,5,26,21,4)
    q('ff2d43',33,8, 52,8, 52,12, 47,18, 46,24, 38,24, 40,18, 45,12, 37,12, 36,15, 33,15)
    r('ff9077',34,8,16,2)
    r(ivory,34,8,3,2)
    q('bc2948',34,45, 50,45, 64,56, 20,56)
    for y=47,55,3 do r('fa6b4c',79-y,y,2*y-74,1) end
end

local scenes={cherryStreet,lemonGarden,bellTower,diamondCity,starHall,redPalace}
local M={}
function M.build()
    local out={}
    for i,scene in ipairs(scenes) do
        out[i]=P.canvas(84,56,function() street(i) scene() end)
    end
    return out
end
return M
