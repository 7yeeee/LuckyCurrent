-- Starting mechanisms. Each sprite is rendered once on a transparent 40px grid.
local P = require('src.pixel')
local r,b,d,q,s = P.rect,P.box,P.disc,P.poly,P.spark
local ink,ivory,white = '14192e','fff3bb','fffef4'
local gold,amber,copper = 'ffd13b','fc8927','973e2d'
local steel,blue,ice = '334c75','75aaca','cbf8fe'
local red,wine,coral = 'fa2943','921734','ff7e54'
local mint = {'12445a','00857c','14dbaf','86ffdd'}
local violet = {'482259','7234af','ae65ff','efa7ff'}
local flame = {'762334','cd3536','fe6936','ffd477'}
local cobalt = {'283473','1761aa','29bce8','a2fff7'}
local rose = {'642047','b72c59','fa577a','ffbfa8'}
local draw = {}

local function seven(x,y)
    r(wine,x-2,y-3,5,2)
    r(wine,x-2,y-1,1,1)
    r(wine,x+1,y-1,2,2)
    r(wine,x,y,2,2)
    r(wine,x-1,y+1,2,2)
    r(red,x-2,y-3,5,1)
    r(red,x+1,y-2,1,2)
    r(red,x,y,1,1)
    r(red,x-1,y+1,1,1)
    r(coral,x-1,y-3,2,1)
end

local function gem(x,y)
    q('2252a5',x-4,y, x,y-4, x+4,y, x,y+4)
    q('069ed2',x-3,y, x,y-3, x+3,y, x,y+2)
    r('5ceef1',x-2,y-1,5,1)
    r(white,x-1,y-2,1,2)
end

local function cherry(x,y)
    q('2d814a',x-3,y+1, x,y-4, x+3,y+1, x+1,y+1, x,y-2)
    r('7cc649',x+1,y-3,2,1)
    for _,i in ipairs({x-2,x+1}) do
        d(wine,i,y+1,1)
        r(red,i-1,y,2,2)
        r('ffb98f',i-1,y,1,1)
    end
end

local function panel(x,y,w,h,c)
    b(ink,x,y,w,h,5)
    b(c[1],x+1,y+1,w-2,h-2,4)
    b(c[2],x+1,y+1,w-2,h-4,4)
    b(c[3],x+2,y+1,w-4,h-6,3)
    r(c[4],x+5,y+1,w-10,1)
    r(white,x+6,y+1,5,1)
    r(c[4],x+2,y+4,1,h-11)
    r(c[3],x+6,y+h-4,w-12,1)
end

local function axle(x,y,w)
    b(ink,x,y-5,w,11,2)
    b(copper,x+1,y-4,w-2,9,1)
    r(gold,x+1,y-3,w-2,5)
    r(ivory,x+1,y-2,w-2,2)
end

-- A shaded barrel with partial symbols just above and below the payline.
local function reel(x,y,w,mark,color)
    local l=x-math.floor(w/2)
    b(ink,l-1,y-11,w+2,23,3)
    b('696384',l,y-10,w,21,2)
    b('c59d74',l,y-9,w,18,2)
    b('e4c08c',l,y-8,w,15,1)
    r(ivory,l,y-6,w,12)
    r(white,l,y-4,w,9)
    r('e2c7a6',l+w-1,y-6,1,13)
    r('978096',l+1,y+8,w-2,1)
    r('ffdf8d',l+1,y-9,w-2,1)
    r(color,x-1,y-8,3,2)
    r(color,x-2,y-7,4,1)
    r('ac7c6a',x-2,y+6,4,1)
    r(color,x-1,y+6,3,2)
    mark(x,y)
end

local function lamp(x,y,c)
    d(ink,x,y,2)
    d(c,x,y,1)
    r(white,x-1,y-1,1,1)
end

function draw.quad()
    axle(0,20,40)
    panel(2,5,36,31,mint)
    -- Four copper bearings and a continuous connecting rod.
    b(ink,6,3,28,5,2)
    r(amber,7,4,26,3)
    r(ivory,7,4,26,1)
    b(ink,6,31,28,5,2)
    r(copper,7,32,26,3)
    r(gold,7,32,26,1)
    for i=0,3 do
        local x=8+i*8
        lamp(x,5,mint[3])
        lamp(x,33,gold)
        reel(x,20,7,seven,mint[2])
    end
    s(white,6,10,2)
    s('baffed',35,29,2)
end

function draw.standard()
    -- The familiar chrome lever distinguishes the standard three-reel unit.
    axle(0,20,39)
    b(ink,33,8,6,15,2)
    r(steel,34,8,4,14)
    r(ice,35,9,2,10)
    d(ink,35,8,4)
    d(wine,35,8,3)
    d(red,34,7,2)
    r(white,33,6,2,1)
    panel(2,5,31,30,cobalt)
    for i=0,2 do
        local x=8+i*9
        reel(x,20,8,seven,cobalt[2])
        lamp(x,7,gold)
    end
    r(gold,9,31,17,2)
    r(ivory,10,31,9,1)
    s(white,5,10,2)
end

function draw.grid()
    panel(2,1,36,38,violet)
    b(ink,5,4,30,31,3)
    local rows={{cherry,gem,cherry},{seven,seven,seven},{gem,cherry,gem}}
    local lines={'6bfde5','fff275','ff97d2'}
    for j,row in ipairs(rows) do
        local y=9+(j-1)*10
        local color=lines[j]
        for i,mark in ipairs(row) do
            local x=10+(i-1)*10
            b('8b67ad',x-4,y-4,9,9,1)
            b('f9dfff',x-4,y-4,9,8,1)
            r(white,x-4,y-3,8,6)
            mark(x,y)
        end
        -- Three separately lit horizontal scoring tracks and arrowheads.
        r(color,5,y+4,30,1)
        q(ink,0,y-4, 6,y, 0,y+4)
        q(color,1,y-3, 6,y, 1,y+3)
        q(ink,40,y-4, 34,y, 40,y+4)
        q(color,39,y-3, 34,y, 39,y+3)
    end
    s(white,7,4,2)
    r(violet[4],11,35,17,1)
end

function draw.lock()
    axle(0,17,37)
    panel(2,3,33,30,flame)
    for i=0,2 do
        local x=9+i*9
        reel(x,17,8,seven,flame[2])
        r(gold,x-2,29,5,2)
    end
    s(white,6,6,2)
    -- Hardened shackle and large brass padlock, with a dark keyway.
    b(ink,21,12,16,19,6)
    b(steel,22,13,14,17,5)
    b(blue,22,13,13,16,5)
    b(ice,23,13,11,14,4)
    b(ink,25,16,8,13,3)
    b('682c39',26,17,6,11,2)
    r(white,25,14,4,1)
    r(white,23,16,1,6)
    b(ink,18,21,22,18,4)
    b(copper,19,22,20,16,3)
    b(amber,19,22,20,14,3)
    b(gold,19,22,18,13,3)
    r(ivory,22,22,14,2)
    r(white,23,22,7,1)
    r(ivory,20,25,2,8)
    d(copper,29,29,4)
    d(ink,29,29,3)
    q(ink,28,29, 30,29, 32,35, 26,35)
    r('755076',28,27,2,1)
    r(amber,23,35,13,1)
    s(white,22,24,2)
end

-- Three luminous tracks pass through a single ruby in the central socket.
function draw.cross()
    panel(2,1,36,38,rose)
    b(ink,5,4,30,30,3)
    b('442145',6,5,28,28,3)
    for _,y in ipairs({9,29}) do
        b(ink,16,y-4,9,9,2)
        b('764062',17,y-3,7,7,2)
        r('bc6583',18,y-2,5,1)
    end
    for i=-13,13 do
        local x=20+i
        for _,y in ipairs({19+i,19-i}) do
            r(ink,x,y-4,1,9)
            r('ec3256',x,y-3,1,7)
            r('ff8196',x,y-2,1,4)
            r(ivory,x,y-1,1,2)
        end
    end
    b(ink,0,16,40,7,2)
    r(amber,1,17,38,5)
    r(gold,1,17,38,4)
    r(white,1,18,38,1)
    for _,x in ipairs({7,33}) do
        for _,y in ipairs({6,32}) do
            d(ink,x,y,5)
            d(rose[4],x,y,4)
            gem(x,y)
        end
        lamp(x,19,flame[3])
    end
    d(ink,20,19,7)
    d(amber,20,19,6)
    d(gold,20,18,5)
    d(white,20,18,4)
    seven(20,19)
    s(white,15,14,2)
    s(ivory,34,32,2)
end

-- Tiered rows rise and fall away from the red starting line.
function draw.cascade()
    panel(5,1,30,38,cobalt)
    b(ink,8,4,24,30,3)
    for _,y in ipairs({9,29}) do
        for i=0,2 do
            local x=12+i*8
            b('238ac1',x-3,y-4,7,9,1)
            b(ice,x-3,y-4,7,7,1)
            gem(x,y)
        end
    end
    axle(0,19,40)
    b(ink,2,11,36,16,3)
    b(amber,3,12,34,14,2)
    b(gold,3,12,34,12,2)
    r(ivory,5,12,30,1)
    for _,x in ipairs({10,20,30}) do
        b(ink,x-5,13,11,12,2)
        b('f5b586',x-4,14,9,10,1)
        b(white,x-4,14,9,8,1)
        seven(x,19)
    end
    for _,v in ipairs({{5,13,-1},{34,26,1}}) do
        local x,y,k=unpack(v)
        q(ink,x-3,y,x-3,y+k*5,x-5,y+k*5,x,y+k*13,
            x+5,y+k*5,x+3,y+k*5,x+3,y)
        q('2af4fb',x-2,y,x-2,y+k*6,x-4,y+k*6,x,y+k*11,
            x+4,y+k*6,x+2,y+k*6,x+2,y)
        r(white,x-1,y+(k<0 and -8 or 1),1,7)
    end
    s(white,31,8,2)
    s('64deff',7,28,2)
end

-- Four ceramic reel stations alternate with arrows tangent to the rail.
function draw.orbit()
    d(ink,20,20,19)
    d(copper,20,20,18)
    d(amber,20,19,17)
    d('ffe064',20,18,16)
    d(ivory,20,18,14)
    d(ink,20,19,14)
    d('643550',20,19,12)
    d('2b1d3c',20,20,11)
    for i,v in ipairs({{1,0},{0,1},{-1,0},{0,-1}}) do
        local dx,dy=unpack(v)
        local x,y=20+11*dx-11*dy,19+11*dy+11*dx
        local tx,ty=dx+dy,dy-dx
        q(ink,x+4*tx,y+4*ty,x+4*ty-2*tx,y-4*tx-2*ty,
            x-4*ty-2*tx,y+4*tx-2*ty)
        q(gold,x+3*tx,y+3*ty,x+3*ty-tx,y-3*tx-ty,
            x-3*ty-tx,y+3*tx-ty)
        r(ivory,x+tx-1,y+ty-1,2,2)
        x,y=20+13*dx,19+13*dy
        b(ink,x-6,y-6,13,13,4)
        b(amber,x-5,y-5,11,11,3)
        b(ivory,x-5,y-5,11,9,3)
        b(white,x-4,y-5,9,8,2)
        if i==2 then gem(x,y)
        elseif i==3 then cherry(x,y)
        else seven(x,y) end
    end
    d(ink,20,19,6)
    d(amber,20,19,5)
    d(gold,20,18,4)
    d(wine,20,19,3)
    d(red,20,18,2)
    r(white,19,17,2,1)
    s(white,15,4,2)
    s(ivory,25,33,2)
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

