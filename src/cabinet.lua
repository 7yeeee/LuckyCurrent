local P = require('src.pixel')
local g = love.graphics
local r,b,d,q,s = P.rect,P.box,P.disc,P.poly,P.spark
local ink,edge,light = '10182b','60213a','fff3ae'
local function bolt(x,y)
    d('0d1928',x,y,3)
    d('4a6974',x,y,2)
    r('b3d6c9',x-1,y-2,3,1)
    r('203449',x-1,y,3,1)
end

local function case()
    -- Dark feet and a die-cast red housing.
    for _,x in ipairs({143,436}) do
        b(ink,x,299,61,24,5)
        b('2b3c50',x+5,312,51,7,2)
    end
    b(ink,115,70,410,249,13)
    b('7e273a',118,73,404,241,11)
    b('df3941',118,72,404,236,11)
    b('ff7552',120,72,400,227,10)
    b('ffc152',123,71,394,222,8)
    b(light,126,71,388,215,7)
    b('c4672a',124,75,392,221,9)
    b('ffac33',122,77,396,209,7)
    b('89243b',125,76,390,216,6)
    b('f04b3b',128,78,384,205,5)
    b('a72338',131,80,378,200,4)
    b('da3539',132,81,376,197,3)
    r('ffb489',119,88,2,84)
    r('f58b59',119,176,2,56)
    r('f68a5f',519,89,2,144)
    r('ffda66',122,92,2,62)
    r('db632d',516,113,2,122)
    r('ffffc5',162,72,65,1)
    r('ffffc5',404,72,54,1)
    -- Gilded bezel around all three reels.
    b(edge,134,87,372,157,9)
    b('ec8323',136,87,368,155,8)
    b('ffe082',136,87,368,152,8)
    b('fff4bf',139,88,362,148,6)
    b('b3642a',138,91,364,148,6)
    b(ink,140,91,360,146,6)
    b('365260',142,93,356,142,4)
    b('0d1624',143,94,354,140,3)
    for x=259,376,117 do
        r('47313d',x,98,5,133)
        r('a97646',x+1,98,3,132)
        r('fdd276',x+1,106,1,108)
        r('fff0ad',x+1,143,1,38)
    end
    -- Recessed control deck and brass lip.
    b(edge,117,243,406,70,10)
    b('ffc344',118,244,404,67,9)
    b('ae4f2b',118,249,404,62,8)
    b('ffeb91',119,244,402,21,6)
    b(ink,121,246,398,62,6)
    b('416477',124,248,392,55,5)
    b('24394e',125,251,390,51,4)
    b('17253b',128,253,384,47,3)
    b('2a4155',129,254,382,44,3)
    for _,x in ipairs({128,512}) do
        bolt(x,254)
        bolt(x,299)
    end
    r('ffb548',141,309,358,1)
    r('ff7950',143,312,354,1)
end

local function knob()
    d(ink,23,23,22)
    d('88233d',23,23,19)
    d('d52b3e',22,21,18)
    d('ff533f',20,19,15)
    d('ff7950',18,15,11,9)
    d('ffb782',16,14,7,6)
    d('fff6d0',15,13,5,4)
    r('fffde1',9,17,4,4)
    r('ffe5ab',21,9,4,2)
    r('ff9e60',31,30,4,3)
    r('ff7151',26,34,5,2)
end

local function leverBase()
    b(ink,515,166,25,59,5)
    b('7c462f',521,169,16,53,3)
    r('f4942d',523,172,11,39)
    r('ffe489',523,175,12,14)
    r('fff3bc',524,177,10,5)
    b(ink,534,173,20,45,4)
    b('985036',537,176,14,39,3)
    r('ffbc38',538,178,11,31)
    r('ffe98e',539,179,10,10)
    d(ink,551,195,19)
    d('d07332',551,195,16)
    d('ffbf39',551,193,14)
    d('ffea88',551,191,12)
    d('463242',551,195,11)
    d('142034',551,195,9)
end

local function pointer()
    q(ink,0,1, 8,1, 25,11, 25,13, 8,23, 0,23)
    q('d36525',2,3, 7,3, 23,12, 7,21, 2,21)
    q('ffcd38',2,3, 7,3, 22,12, 7,18, 2,18)
    q('fff7a9',2,3, 7,3, 22,12, 4,7)
    q('e63134',5,8, 14,12, 5,16)
end

local function bulb(lit)
    d('81223b',5,5,5)
    d('fb8436',5,5,4)
    d(lit and 'ffea5b' or 'fe9b33',5,5,3)
    d(lit and 'ffffd0' or 'ffd252',5,5,2)
    r('ffffda',3,3,2,2)
end

local function reelShadow()
    for y=0,133 do
        local k=math.abs(y-66.5)/66.5
        local shade = k^3.4
        r('8f533b',0,y,112,1,shade*0.45)
        r('241c35',0,y,112,1,shade*shade*0.59)
    end
    r('723b31',0,0,3,134,0.12)
    r('461e2f',109,0,3,134,0.14)
    r('461e2f',111,0,1,134,0.21)
    r('ffffff',4,9,2,114,0.23)
end

local C={}
function C.build()
    C.base=P.canvas(640,360,case)
    C.knob=P.canvas(46,46,knob)
    C.arm=P.canvas(640,360,leverBase)
    C.arrow=P.canvas(26,24,pointer)
    C.light=P.canvas(11,11,function() bulb(true) end)
    C.dim=P.canvas(11,11,function() bulb(false) end)
    C.shading=P.canvas(112,134,reelShadow)
end

function C.draw(t,pull,hover,win)
    b('071424',113,78,418,249,16,0.46)
    b('071424',110,83,424,245,20,0.21)
    P.blit(C.arm,320,180)
    local xx=551+math.floor(20*math.sin(pull*math.pi)+0.5)
    local yy=115+math.floor(pull*137+0.5)
    g.push()
    g.translate(551,195)
    g.rotate(math.atan2(xx-551,195-yy))
    local len = math.floor(math.sqrt((xx-551)^2+(195-yy)^2)+0.5)
    b(ink,-9,-len,18,len+7,3)
    r('536177',-6,-len,12,len+4)
    r('a4baba',-5,-len,8,len+4)
    r('e6f2de',-4,-len,3,len+4)
    r('ebfaeb',1,-len,1,len+4)
    b(ink,-12,-len+13,24,15,3)
    b('b95b26',-10,-len+15,20,11,2)
    r('ffc53c',-9,-len+19,18,5)
    r('fffab4',-5,-len+19,5,5)
    g.pop()
    P.blit(C.knob,xx,yy,hover and 1.12 or 1)
    if hover then s('ffffe1',xx-13,yy-13,4) end
    P.blit(C.base,320,180)
    local step = math.floor(t*(win and 12 or 6))
    local function lamp(x,y,i)
        local active=(i+step)%4<2 or win
        P.blit(active and C.light or C.dim,x,y)
        if active then d('fff06a',x,y,7,nil,0.09) end
    end
    for i=0,20 do lamp(140+i*18,82,i) end
    for _,x in ipairs({130,510}) do
        for i=0,7 do
            lamp(x,95+15*i+(i>=4 and 34 or 0),x==130 and -i or i)
        end
    end
end

function C.pointers(t,win)
    local dx=math.floor(math.sin(t*4)*(win and 3 or 1)+0.5)
    P.blit(C.arrow,139+dx,164)
    P.blit(C.arrow,501-dx,164,-1,0,nil,1,1)
end

return C
