-- Celestial and seaside equipment, painted directly on the 24px grid.
local P = require('src.pixel')
local r,b,d,q,s = P.rect,P.box,P.disc,P.poly,P.spark
local ink,white,cream = '191c33','fffef2','fff09c'
local gold,amber,copper = 'ffce39','f68d2c','98422e'
local steel,sky,ice = '3b5b78','7db7cb','c4f4ef'
local wine,red,peach = '92203e','f22f43','ff7958'
local blue,aqua,frost = '23479f','2ad5fb','b6feff'
local draw = {}

function draw.nebula()
    -- Two spiralling arms around a bright core.
    local bands = {ink,'59319b','9e54ed','ed8deb','ffcee7','a166ed','5538b9',ink}
    for y=1,22 do
        for x=1,22 do
            local u,v = x-11.5,y-11.5
            local radius = math.sqrt(u*u+v*v)
            local phase = math.atan2(v,u) + radius*0.41
            local offset = math.sin(phase)*radius
            local t = offset / (3.2 + radius*0.38)
            if radius <= 10.5 and math.abs(t) <= 1 then
                local i = math.min(8, math.floor((t+1)*4)+1)
                r(radius > 9.8 and ink or bands[i],x,y,1,1)
            end
        end
    end
    d('6439a3',12,12,5,4)
    d('b45aea',12,12,4,3)
    d('ffd1ed',12,12,3,2)
    s(cream,12,12,4)
    s(white,12,12,2)
    s(aqua,5,5,2)
    s(white,5,5,1)
    s(gold,19,18,2)
    r(white,17,9,1,1)
    r(white,6,12,1,1)
    r('ff88de',4,19,1,1)
end

function draw.comet()
    q(ink,2,12, 15,1, 14,6, 23,1, 19,10, 23,9, 12,22, 5,22, 2,19)
    q('3b3baf',3,13, 14,3, 12,8, 21,3, 17,12, 21,11, 11,21, 6,21)
    q('177bec',3,14, 13,5, 11,9, 21,3, 15,14, 19,12, 10,21)
    q(aqua,4,14, 11,8, 10,11, 19,6, 12,17, 9,20)
    q(frost,6,15, 16,9, 11,16, 8,19)
    d(ink,8,16,6)
    d(copper,8,16,5)
    d(amber,8,15,4)
    d(gold,7,15,3)
    q(cream,8,10, 9,14, 14,14, 10,17, 11,21, 8,18, 4,20, 6,16, 3,13, 7,14)
    s(white,8,15,2)
    s(cream,5,5,2)
    s(aqua,19,19,1)
    r(white,16,2,1,1)
end

function draw.tiara()
    -- Silver filigree with three sapphire drops.
    for _,x in ipairs({6,17}) do
        d(ink,x,12,5)
        d(sky,x,12,4)
        d(ice,x,11,3)
        d(steel,x,12,3)
        d(ink,x,12,2)
        d(aqua,x,12,1)
        r(white,x,11,1,1)
    end
    q(ink,1,11, 8,16, 16,16, 23,11, 21,19, 17,21, 7,21, 3,19)
    q(steel,2,13, 8,17, 16,17, 22,13, 20,18, 16,20, 8,20, 4,18)
    q(sky,2,13, 8,17, 16,17, 22,13, 20,17, 16,19, 8,19, 4,17)
    q(ice,2,13, 8,16, 16,16, 22,13, 19,16, 16,18, 8,18, 5,16)
    q(ink,12,1, 19,10, 12,19, 5,10)
    q(sky,12,2, 18,10, 12,18, 6,10)
    q(white,12,2, 12,17, 6,10)
    q(blue,12,4, 17,10, 12,16, 7,10)
    q('0e8cf0',12,5, 17,10, 12,14, 8,10)
    q(aqua,12,5, 16,10, 8,10)
    q(frost,12,5, 12,10, 8,10)
    q(aqua,12,10, 14,10, 12,15)
    for _,x in ipairs({4,19}) do
        d(ink,x,8,2)
        d(ice,x,8,1)
        r(white,x,7,1,1)
    end
    r(white,8,18,8,1)
    s(white,10,8,2)
    s(white,19,15,1)
end

function draw.ring()
    -- The band is hollow all the way through to the card face.
    for y=5,22 do
        for x=2,21 do
            local dist = math.sqrt((x-11.5)^2+(y-14)^2)
            if dist <= 8.9 and dist >= 3.9 then
                local c = gold
                if dist < 5 or dist > 7.9 then c = ink
                elseif dist < 6 then c = copper
                elseif y > 18 or x > 15 then c = amber
                elseif x < 8 then c = cream end
                r(c,x,y,1,1)
            end
        end
    end
    b(ink,7,8,10,5,1)
    r(amber,8,9,8,3)
    r(cream,9,11,5,1)
    q(ink,3,6, 7,1, 17,1, 21,6, 13,12, 11,12)
    q(blue,4,6, 8,2, 16,2, 20,6, 12,11)
    q(aqua,4,6, 8,2, 16,2, 20,6)
    q(ice,4,6, 8,2, 9,6)
    q(white,8,2, 11,2, 9,6)
    q(frost,9,6, 12,2, 15,6)
    q('3d8dfa',15,6, 16,2, 20,6)
    q('458df2',4,6, 9,6, 12,11)
    q(aqua,9,6, 15,6, 12,11)
    q(white,9,6, 12,6, 12,10)
    r(ice,5,5,14,1)
    s(white,7,4,2)
    s(white,17,18,2)
end

function draw.twin()
    -- Two little brass bells tied with a silk bow.
    for _,x in ipairs({6,17}) do
        d(ink,x,19,2)
        d(gold,x,19,1)
        b(ink,x-5,7,11,12,4)
        b(copper,x-4,8,9,10,3)
        b(amber,x-4,8,8,9,3)
        b(gold,x-3,8,5,8,2)
        r(cream,x-2,10,2,5)
        r(white,x-2,10,2,2)
        r(copper,x-4,14,9,1)
        b(ink,x-6,15,13,4,1)
        r(amber,x-5,16,11,2)
        r(gold,x-5,16,9,1)
        r(white,x-4,16,4,1)
    end
    q(ink,3,2, 6,2, 12,5, 18,2, 21,2, 20,9, 12,7, 4,9)
    q(wine,4,3, 6,3, 12,6, 18,3, 20,3, 19,8, 12,6, 5,8)
    q(red,4,3, 7,3, 12,6, 18,3, 20,3, 19,6, 12,6, 5,7)
    r(peach,5,3,2,1)
    r(peach,17,4,2,1)
    b(ink,9,4,6,5,1)
    b(red,10,5,4,3,1)
    r(peach,11,5,2,1)
    s(white,15,11,1)
end

function draw.jackpot()
    b(ink,0,4,24,17,3)
    b(copper,1,5,22,15,2)
    b(gold,1,5,22,14,2)
    b(ink,2,7,20,11,1)
    b(wine,3,8,18,9,1)
    r(red,4,8,16,6)
    for x=4,16,6 do
        r(wine,x,10,5,2)
        r(cream,x,9,5,2)
        r(white,x,9,4,1)
        r(gold,x,11,1,1)
        for i=0,3 do
            r(gold,x+3-math.floor((i+1)/2),11+i,2,2)
            r(cream,x+3-math.floor((i+1)/2),11+i,1,1)
        end
    end
    for x=4,20,4 do
        r(white,x-1,5,2,1)
        r(cream,x-1,18,2,1)
    end
    r(cream,1,10,1,4)
    r(cream,22,10,1,4)
    s(white,4,5,2)
    s(white,19,18,1)
    s(gold,12,3,2)
end

function draw.buoy()
    -- Alternating panels follow both shaded edges of the life ring.
    for y=1,22 do
        for x=1,22 do
            local u,v = x-11.5,y-11.5
            local dist = math.sqrt(u*u+v*v)
            local a,big = math.min(math.abs(u),math.abs(v)),math.max(math.abs(u),math.abs(v))
            if dist <= 10.9 and dist >= 3.7 then
                local stripe = a < 0.45*big
                local c = stripe and red or ice
                if dist < 4.9 or dist > 9.9 then c = ink
                elseif dist < 5.9 or (dist > 8.9 and v > 0) then
                    c = stripe and wine or steel
                elseif dist > 8.4 and v < 0 then c = stripe and peach or white
                elseif v > 5 then c = stripe and 'ce2546' or sky end
                r(c,x,y,1,1)
            end
        end
    end
    r(cream,10,3,4,1)
    r(peach,3,10,1,4)
    s(white,6,6,2)
    s(white,18,16,1)
end

function draw.flag()
    -- A swallowtail signal pennant on a brass-tipped mast.
    q(ink,5,4, 12,2, 17,4, 23,3, 20,9, 23,15, 17,16, 12,14, 5,16)
    q(wine,5,5, 12,3, 17,5, 22,4, 19,9, 22,14, 17,15, 12,13, 5,15)
    q(red,6,5, 12,3, 17,5, 21,4, 18,9, 21,13, 17,14, 12,12, 6,14)
    q(peach,6,5, 12,3, 12,5, 6,7)
    q('ba2542',12,3, 16,5, 16,14, 12,12)
    q(white,6,10, 12,6, 12,9, 6,13)
    q(ice,12,6, 16,8, 16,11, 12,9)
    q(white,16,8, 20,5, 18,9, 16,11)
    b(ink,3,3,4,20,1)
    r(copper,4,4,2,18)
    r(gold,4,4,1,17)
    r(cream,4,5,1,6)
    d(ink,5,4,3)
    d(amber,5,4,2)
    d(gold,4,3,1)
    r(white,4,3,1,1)
    s(cream,18,19,1)
end

function draw.crab()
    -- Mirror the claws and walking legs about the middle of the shell.
    for _,side in ipairs({1,-1}) do
        local function limb(c,...)
            local pts={...}
            if side < 0 then
                for i=1,#pts,2 do pts[i]=24-pts[i] end
            end
            q(c,unpack(pts))
        end
        for j=0,2 do
            local x,y=1+j*2,12+j*2
            limb(ink,9,y, x+1,y, x,y+1, x,y+5, x+3,y+2, 9,y+3)
            limb(red,9,y+1, x+1,y+1, x+1,y+3, x+3,y+2, 9,y+2)
        end
        limb(ink,0,7, 3,2, 4,6, 7,3, 8,8, 6,10, 9,13, 6,15, 3,11, 1,10)
        limb(wine,1,7, 3,4, 4,7, 7,5, 7,8, 5,10, 8,13, 6,14, 2,10)
        limb(red,1,7, 3,4, 4,8, 7,5, 6,9, 3,10)
        local x=side==1 and 3 or 20
        r(peach,x-1,7,2,2)
        r(cream,x,6,1,1)
    end
    b(ink,5,9,14,10,4)
    b(wine,6,10,12,8,3)
    b(red,6,10,12,7,3)
    r(peach,8,11,8,2)
    for _,x in ipairs({9,14}) do
        d(ink,x,9,2)
        r(white,x-1,8,2,2)
        r(ink,x,9,1,1)
    end
    r(wine,10,14,4,1)
    r(cream,10,16,4,1)
    r(cream,7,12,2,1)
end

function draw.shell()
    -- A stepped spire and violet nacre around the spiral aperture.
    q(ink,1,17, 5,10, 7,10, 8,6, 11,6, 13,3, 15,4, 21,1, 20,8, 22,12, 20,19, 14,23, 7,20)
    q('6c3d97',2,17, 6,11, 8,11, 9,7, 12,7, 14,4, 16,5, 20,3, 19,9, 21,13, 19,18, 14,22, 8,19)
    q('e994eb',14,5, 20,3, 19,8)
    q('c871ed',9,8, 13,6, 18,9, 12,11)
    q('ffbee6',9,8, 13,6, 15,7, 10,9)
    q('c781f6',2,17, 6,11, 13,12, 11,20)
    q('fbaae8',3,17, 6,12, 9,13, 7,18)
    d(ink,14,15,7)
    d('bf70de',14,15,6)
    d('f9b9f6',14,14,5)
    d('7843a1',14,15,4)
    d('b675de',14,15,3)
    d('ffe2f6',14,14,2)
    r('854195',14,14,2,2)
    r('eea8f9',16,13,2,2)
    r('fcceef',10,17,4,2)
    r('fff4df',11,18,5,1)
    r(white,11,10,3,1)
    s(white,6,13,2)
    s(cream,17,6,1)
end

function draw.coral()
    -- Rounded branching reef coral, growing from a tiny patch of seafloor.
    local branches = {
        {11,19, 11,13, 12,9, 11,5, 11,3},
        {11,14, 7,13, 4,10, 4,6},
        {7,13, 7,9}, {11,8, 8,6},
        {11,17, 16,15, 19,11, 19,7},
        {16,15, 15,11}, {19,10, 16,8, 16,5}
    }
    local function reef(color,size,offset)
        for _,branch in ipairs(branches) do
            for i=3,#branch,2 do
                local x,y = branch[i-2],branch[i-1]
                local dx,dy = branch[i]-x,branch[i+1]-y
                local n = math.max(math.abs(dx),math.abs(dy))
                for j=0,n do
                    local u,v = math.floor(x+dx*j/n+0.5),math.floor(y+dy*j/n+0.5)
                    d(color,u+offset,v,size)
                end
            end
        end
    end
    reef(ink,2,0)
    reef(red,1,0)
    reef(peach,0,-1)
    for _,tip in ipairs({{11,3},{4,6},{7,9},{8,6},{16,5},{19,7},{15,11}}) do
        r('ffcc91',tip[1]-1,tip[2]-1,2,1)
    end
    b(ink,4,18,16,5,2)
    b(steel,5,19,14,3,1)
    b(sky,6,19,8,2,1)
    d(ink,15,19,2)
    d(aqua,15,19,1)
    r(ice,8,19,3,1)
    r(white,15,18,1,1)
end

function draw.fish()
    -- A goldfish with a double tail, dorsal fin and white belly.
    q(ink,12,12, 18,6, 23,4, 23,9, 20,13, 23,17, 23,22, 18,20, 12,15)
    q(wine,13,12, 19,7, 22,5, 22,9, 19,13, 22,17, 22,21, 18,19, 13,15)
    q(amber,14,12, 21,6, 20,10, 17,13, 21,19, 17,17, 14,14)
    q(gold,14,13, 21,8, 17,13, 21,18)
    q(ink,5,8, 10,3, 16,2, 15,10, 13,16, 15,22, 9,19)
    q(peach,6,8, 10,4, 15,3, 14,10, 12,16, 14,21, 10,18)
    q(amber,7,8, 12,4, 13,9)
    d(ink,9,13,8,7)
    d(copper,9,13,7,6)
    d(amber,9,12,7,5)
    d(gold,8,12,6,5)
    d(cream,7,14,5,4)
    d(amber,7,12,5,4)
    d(gold,7,11,4,3)
    d(ink,6,12,2)
    r(white,5,11,2,1)
    r(copper,2,14,2,1)
    r(peach,7,15,2,1)
    q(copper,9,14, 15,12, 13,17, 10,17)
    q(peach,9,14, 14,13, 12,16)
    r(cream,11,10,2,1)
    r(gold,13,11,2,1)
    s(white,9,8,1)
    d(sky,3,4,2)
    d(ice,3,4,1)
    r(white,2,3,1,1)
end

local M = {}
function M.build()
    local textures = {}
    for id,paint in pairs(draw) do
        textures[id] = P.canvas(24,24,paint)
    end
    return textures
end
return M
