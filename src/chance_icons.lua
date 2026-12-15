-- Original 24px cabinet enamel badges. Lighting comes from the upper left.
local P=require('src.pixel')
local r,b,d,q,s=P.rect,P.box,P.disc,P.poly,P.spark
local ink,white='14152f','fffef3'
local wine,red,coral,pink='942040','f63148','ff7758','ff85cf'
local wood,orange,gold,cream='934529','fa8b30','ffcb3e','fff39d'
local navy,blue,aqua,ice='284579','2c83d7','53efff','c6ffff'
local plum,purple,lilac='513179','9854eb','d8aeff'
local pine,green,mint='14716d','32d578','a6ff9e'
local draw={}

local function bead(x,y,c)
    d(ink,x,y,2)
    d(c,x,y,1)
    r(white,x-1,y-1,1,1)
end

local function band(x,y,w)
    b(ink,x,y,w,5,1)
    r(orange,x+1,y+1,w-2,3)
    r(gold,x+1,y+1,w-3,2)
    r(cream,x+2,y+1,math.floor(w/2),1)
    r(white,x+3,y+1,2,1)
end

local function ears(x)
    b(ink,x,1,6,10,2)
    b(white,x+1,2,4,8,1)
    r(pink,x+2,3,2,6)
end

function draw.luckycat()
    -- Raised paw, red collar and a gold coin.
    b(ink,6,10,15,13,4)
    b(cream,7,11,13,11,3)
    b(white,8,11,10,10,2)
    b(ink,1,7,7,12,3)
    b(cream,2,8,5,10,2)
    r(white,2,10,4,5)
    r(red,2,12,5,2)
    q(ink,6,7,6,1,11,4,16,4,21,1,21,9)
    q(white,7,7,7,3,11,5,16,5,20,3,20,8)
    b(ink,5,5,17,10,3)
    b(white,6,5,15,9,3)
    r(coral,8,4,2,2)
    r(coral,17,4,2,2)
    for _,x in ipairs({8,16}) do
        r(ink,x,9,3,1)
        r(ink,x+1,8,1,1)
        r(pink,x,11,2,1)
    end
    r(red,13,10,1,1)
    r(ink,12,11,3,1)
    r(wine,8,14,11,2)
    r(red,9,14,9,1)
    d(wood,13,18,4)
    d(gold,13,18,3)
    r(cream,11,16,4,1)
    r(wood,12,17,2,3)
    s(cream,3,4,1)
end

function draw.scratch()
    b(ink,1,3,22,18,2)
    b(wine,2,4,20,16,1)
    b(red,2,4,19,14,1)
    r(coral,3,4,17,1)
    for x=4,20,3 do r(gold,x,6,2,1) end
    r(ink,3,8,18,9)
    r(cream,4,9,16,7)
    for x=5,15,5 do
        r(red,x,10,4,1)
        r(wine,x+2,11,2,2)
        r(red,x+1,13,2,2)
    end
    q(blue,13,9,20,9,20,16,10,16,14,13,12,13)
    q(ice,15,9,18,9,13,16,11,16)
    d(ink,18,17,5)
    d(orange,18,17,4)
    d(gold,17,16,3)
    r(cream,15,15,4,1)
    s(white,15,14,2)
end

function draw.bunny()
    ears(4)
    ears(14)
    b(ink,2,7,20,15,5)
    b(lilac,3,8,18,13,4)
    b(white,3,8,17,11,4)
    for _,x in ipairs({6,15}) do
        b(ink,x,11,3,5,1)
        r(ice,x,12,1,1)
        r(pink,x-1,16,4,1)
    end
    r(red,11,14,2,1)
    r(wine,11,15,2,1)
    r(wine,10,16,1,1)
    r(wine,13,16,1,1)
    b(ink,9,19,6,4,1)
    r(gold,10,20,4,2)
    r(cream,11,20,1,2)
    s(gold,21,5,2)
    s(white,2,8,1)
end

function draw.gumball()
    d(ink,12,10,9)
    d(blue,12,10,8)
    d(ice,12,9,7)
    for _,v in ipairs({{12,7,purple},{16,9,aqua},{7,12,green},{9,9,red},
        {13,11,gold},{17,13,pink},{10,14,blue},{14,15,red}}) do
        local x,y,c=unpack(v)
        d(navy,x,y,2)
        b(c,x-2,y-2,4,4,1)
        r(white,x-1,y-2,2,1)
    end
    b(ink,7,1,11,4,1)
    r(red,8,2,9,2)
    r(coral,9,2,4,1)
    b(ink,4,15,17,8,2)
    b(wine,5,16,15,6,1)
    r(red,6,16,12,5)
    r(coral,7,17,2,4)
    r(ink,10,19,6,3)
    r(ice,9,16,8,2)
    r(blue,12,16,2,2)
    s(white,7,7,2)
end

function draw.wheel()
    d(ink,12,12,11)
    d(wood,12,12,10)
    d(gold,12,11,9)
    d(cream,12,11,8)
    local slices={red,blue,gold,purple,green,orange,aqua,pink}
    for i,c in ipairs(slices) do
        local a=i*math.pi/4
        q(c,12,12,12+8*math.cos(a),12+8*math.sin(a),12+8*math.cos(a+.79),12+8*math.sin(a+.79))
        local x=math.floor(12+9*math.cos(a))
        local y=math.floor(12+9*math.sin(a))
        r(white,x,y,1,1)
    end
    d(ink,12,12,3)
    bead(12,12,gold)
    q(ink,8,0,16,0,12,8)
    q(red,10,1,14,1,12,6)
    s(white,5,5,2)
end

function draw.jackbox()
    b(ink,3,9,18,13,2)
    b(plum,4,10,16,11,1)
    r(purple,5,11,12,9)
    r(lilac,5,12,2,7)
    r(orange,9,10,6,11)
    r(gold,10,10,3,10)
    for _,x in ipairs({5,13}) do
        b(ink,x,1,7,8,2)
        b(gold,x+1,2,5,6,1)
        r(wood,x+2,4,3,2)
    end
    b(ink,1,7,22,6,1)
    r(wine,2,8,20,4)
    r(red,2,8,18,3)
    r(coral,3,8,14,1)
    band(8,7,8)
    s(white,19,5,2)
    s(cream,5,16,1)
    s(cream,17,16,1)
end

function draw.pepper()
    q(ink,1,21,8,17,10,8,14,4,19,4,22,8,19,16,15,20,8,22,1,22)
    q(wine,3,21,9,17,11,8,15,5,19,5,21,9,18,16,14,19,8,21)
    q(red,4,21,10,17,11,9,15,6,19,6,18,13,15,17,11,19)
    q(coral,9,18,12,9,16,7,14,12,13,15)
    r(white,13,10,2,3)
    q(ink,10,7,14,3,17,3,20,0,23,1,20,5,22,10,17,8,15,10,14,7)
    q(pine,12,6,15,4,18,4,21,1,22,1,19,5,21,9,17,7,15,9,14,6)
    q(green,13,6,19,3,18,6,15,8,15,6)
    r(mint,15,5,2,1)
    s(gold,5,11,2)
    s(cream,7,5,1)
    s(coral,19,19,1)
end

function draw.bubble()
    d(ink,10,13,10)
    d(plum,10,13,9)
    d(purple,10,12,8)
    d(pink,10,11,7)
    d('ffd0ec',9,10,5)
    d(pink,11,12,5)
    r(white,6,8,3,2)
    r(white,5,10,2,1)
    r(lilac,11,18,3,1)
    d(ink,18,6,5)
    d(purple,18,6,4)
    d(pink,17,5,3)
    s(white,16,4,1)
    bead(20,18,pink)
    s(ice,3,4,2)
end

function draw.mint()
    for _,x in ipairs({1,16}) do
        b(ink,x,7,7,11,1)
        r(blue,x+1,8,5,9)
        r(aqua,x+1,9,5,3)
        r(ice,x+1,9,4,1)
        r(aqua,x+1,14,5,1)
    end
    d(ink,12,12,9)
    d(pine,12,12,8)
    d(white,12,11,7)
    for x=-7,7 do
        for y=-7,7 do
            local delta=math.sqrt(x*x+y*y)
            if delta<=7 then
                local phase=(math.atan2(y,x)-delta*.17)%(math.pi/2)
                if phase<.83 then
                    r(phase<.18 and mint or green,12+x,11+y,1,1)
                end
            end
        end
    end
    d(mint,12,11,1)
    s(white,7,6,2)
end

function draw.puzzle()
    local function tile(x,y,c,e)
        b(ink,x,y,11,11,2)
        b(c,x+1,y+1,9,9,1)
        r(e,x+2,y+1,7,1)
        r(e,x+1,y+2,1,4)
    end
    tile(2,2,red,coral)
    tile(12,2,gold,cream)
    tile(2,12,green,mint)
    tile(12,12,blue,aqua)
    for _,v in ipairs({{13,7,red},{7,11,green},{17,13,gold},{11,17,blue}}) do
        d(ink,v[1],v[2],3)
        d(v[3],v[1],v[2],2)
    end
    s(white,19,5,1)
end

function draw.rocket()
    q(ink,1,23,4,14,11,12,10,20)
    q(red,2,22,5,15,10,13,9,19)
    q(gold,3,21,6,15,10,14,8,18)
    q(ink,1,13,3,9,14,5,19,10,15,21,11,23,11,17,7,13)
    q(red,3,12,4,9,14,6,18,10,14,20,12,21,12,16,7,12)
    q(ink,5,12,12,4,19,1,23,1,23,6,19,13,12,19)
    q(blue,6,12,13,5,19,2,22,2,22,6,18,13,12,18)
    q(white,6,12,13,5,19,2,21,4,17,11,10,16)
    q(red,14,5,19,2,22,2,22,6,19,10)
    r(coral,18,3,3,1)
    bead(13,10,aqua)
    s(cream,5,5,2)
end

function draw.kaleido()
    q(ink,2,15,16,1,23,8,9,22)
    q(purple,3,15,16,2,22,8,9,21)
    q(lilac,4,14,16,2,18,4,6,16)
    q(plum,8,18,20,6,22,8,10,20)
    for i=0,2 do
        local x,y=6+i*4,12-i*4
        q(gold,x,y,x+2,y-2,x+8,y+4,x+6,y+6)
        r(white,x+1,y,2,1)
    end
    d(ink,7,17,6)
    d(gold,7,17,5)
    d(navy,7,17,4)
    q(aqua,7,13,11,17,7,21,3,17)
    s(pink,7,17,2)
    r(white,7,17,1,1)
    s(cream,4,5,2)
    s(aqua,19,18,1)
end

function draw.barrel()
    d(ink,12,19,10,4)
    d(blue,12,19,9,3)
    b(ink,3,3,18,18,4)
    b(wood,4,4,16,16,3)
    b(orange,5,5,12,14,3)
    r(gold,6,7,3,10)
    for _,x in ipairs({5,9,14,18}) do r(wood,x,6,1,13) end
    for _,y in ipairs({7,15}) do
        r(ink,3,y,18,4)
        r(navy,4,y+1,16,2)
        r(ice,5,y+1,11,1)
        r(aqua,7,y+2,2,1)
        r(gold,16,y+1,1,1)
    end
    d(ink,12,4,8,3)
    d(gold,12,4,7,2)
    d(wood,12,4,5,1)
    r(cream,8,3,5,1)
    r(aqua,3,19,4,1)
    r(ice,6,20,5,1)
    r(ice,14,21,5,1)
    r(aqua,17,20,4,1)
    s(ice,2,16,1)
end

function draw.spyglass()
    -- Three expanding brass draw tubes and a sky-blue objective.
    for i=0,2 do
        local x,y=1+4*i,16-4*i
        local w=5+2*i
        q(ink,x,y,x+6,y-6,x+6+w,y-6+w,x+w,y+w)
        q(wood,x+1,y,x+6,y-5,x+5+w,y-6+w,x+w,y+w-1)
        q(orange,x+1,y,x+6,y-5,x+3+w,y-8+w,x+w-2,y+w-3)
        q(gold,x+1,y,x+5,y-4,x+7,y-2,x+3,y+2)
        r(cream,x+3,y-1,2,1)
    end
    q(ink,0,16,2,14,9,21,7,23)
    q(blue,1,16,2,15,8,21,7,22)
    d(ink,17,7,6)
    d(orange,17,7,5)
    d(cream,17,6,4)
    d(navy,17,7,4)
    d(blue,17,7,3)
    d(aqua,16,6,2)
    s(white,16,5,1)
    s(gold,5,6,2)
    s(ice,20,18,1)
end

function draw.windmill()
    q(ink,8,9,16,9,20,23,4,23)
    q(orange,9,10,15,10,19,22,5,22)
    q(cream,9,10,13,10,15,22,5,22)
    b(wood,10,17,5,5,1)
    r(ink,11,18,3,4)
    r(gold,11,19,1,1)
    for i=0,3 do
        love.graphics.push()
        love.graphics.translate(12,11)
        love.graphics.rotate(i*math.pi/2)
        q(ink,-1,1,-9,-5,-6,-10,2,-1)
        q(i%2==0 and red or aqua,0,0,-8,-5,-6,-9,1,-1)
        q(white,-1,-1,-7,-5,-6,-7,1,-1)
        love.graphics.pop()
    end
    d(ink,12,11,3)
    d(gold,12,11,2)
    r(white,11,10,2,1)
end

function draw.shuffler()
    -- A pair of miniature cards feeding the teeth of the machine.
    q(ink,1,5,10,1,16,14,7,17)
    q(cream,2,5,10,2,15,13,7,16)
    d(red,6,8,1)
    d(red,9,7,1)
    q(red,5,8,10,7,10,11)
    q(ink,12,0,23,4,18,17,8,14)
    q(white,13,1,22,5,18,16,9,14)
    q(blue,17,4,19,8,15,11,13,7)
    b(ink,1,11,22,11,2)
    b(navy,2,12,20,9,1)
    r(blue,2,12,18,7)
    r(aqua,3,12,17,1)
    b(ink,4,14,16,5,1)
    for i=0,3 do
        r(aqua,6+i*3,15,2,3)
        r(ice,6+i*3,15,2,1)
    end
    r(coral,5,20,4,1)
    r(mint,16,20,3,1)
end

function draw.stamp()
    b(ink,2,14,20,8,2)
    b(wine,3,15,18,6,1)
    r(red,4,19,16,1)
    r(cream,3,17,18,1)
    b(ink,4,12,16,6,2)
    b(wood,5,13,14,4,1)
    r(orange,6,14,10,2)
    r(gold,7,14,4,1)
    b(ink,8,6,8,9,1)
    r(wine,9,7,6,7)
    r(red,10,9,3,4)
    d(ink,12,6,6,5)
    d(wine,12,6,5,4)
    d(red,11,5,4,3)
    d(coral,10,4,2,1)
    r(white,9,4,2,1)
    band(7,10,10)
    s(cream,20,8,2)
    s(white,4,6,1)
end

function draw.horseshoe()
    for i=0,2 do
        local c=({ink,orange,gold})[i+1]
        local y=i==2 and 11 or 12
        for x=1,22 do
            for j=4,22 do
                local dx,dy=x-11.5,math.max(j-y,0)
                local distance=math.sqrt(dx*dx+dy*dy)
                if distance<11-i and distance>3+i then r(c,x,j,1,1) end
            end
        end
    end
    for _,x in ipairs({1,14}) do band(x,2,9) end
    r(cream,3,7,2,6)
    r(cream,17,8,1,4)
    for _,v in ipairs({{5,9},{5,14},{9,18},{14,18},{18,14},{18,9}}) do
        r(cream,v[1]-1,v[2],2,2)
        r(wood,v[1]-1,v[2]-1,2,2)
    end
    s(white,6,17,2)
    s(gold,12,9,2)
end

function draw.cannon()
    -- A striped party popper, bursting with confetti.
    q(ink,0,23,6,6,18,18)
    q(wood,2,22,7,7,17,17)
    q(gold,2,22,7,8,15,16)
    q(red,4,15,8,10,11,13,4,18)
    q(red,9,19,15,14,17,16,12,19)
    q(cream,3,20,7,8,8,9,4,20)
    q(ink,4,8,8,4,20,16,16,20)
    q(purple,5,8,8,5,19,16,16,19)
    q(lilac,6,8,7,7,18,18,16,18)
    q(ink,7,6,9,5,20,16,18,17)
    for _,v in ipairs({{11,3,pink},{20,8,aqua},{16,5,mint},{21,13,coral},{7,1,red},{15,1,aqua}}) do
        r(v[3],v[1],v[2],2,2)
    end
    s(gold,15,8,3)
    s(white,15,8,1)
    s(cream,21,3,2)
end

function draw.sundial()
    d(ink,12,15,11,7)
    d(wood,12,15,10,6)
    d(orange,12,14,10,5)
    d(gold,12,13,10,5)
    d(cream,12,13,9,4)
    d(blue,12,13,7,3)
    d(aqua,12,12,6,2)
    for i=0,15 do
        local a=i*math.pi/8
        r(i%2==0 and wood or orange,math.floor(12+8*math.cos(a)),math.floor(13+4*math.sin(a)),1,1)
    end
    q(navy,6,11,14,14,19,15,8,12)
    q(ink,6,12,15,1,15,15)
    q(orange,8,12,14,4,14,14)
    q(gold,8,12,14,4,12,12)
    r(cream,11,9,1,2)
    s(gold,5,5,3)
    s(white,5,5,1)
end

function draw.cometgear()
    for _,v in ipairs({{1,14,7,5,red},{1,18,10,7,orange},{3,22,13,11,gold},{8,23,16,16,pink}}) do
        q(v[5],v[1],v[2],v[3],v[4],v[3]+4,v[4]+3)
    end
    b(ink,11,0,8,4,1)
    r(gold,12,1,6,2)
    d(ink,14,11,9)
    d(wood,14,11,8)
    d(gold,14,10,7)
    d(cream,14,10,6)
    d(plum,14,11,6)
    d(purple,14,11,5)
    for _,v in ipairs({{14,6},{19,11},{14,16},{9,11}}) do r(white,v[1],v[2],1,1) end
    r(white,13,7,1,5)
    q(aqua,14,11,18,8,15,12,13,12)
    r(gold,13,10,2,2)
    s(white,8,6,2)
    s(cream,4,18,1)
end

function draw.jester()
    b(ink,5,10,14,13,3)
    b(plum,6,11,12,11,2)
    r(purple,7,12,4,9)
    r(lilac,8,13,1,7)
    r(wine,6,14,12,4)
    r(red,7,14,10,3)
    r(gold,12,14,3,3)
    d(ink,12,11,11,4)
    d(purple,12,11,10,3)
    d(lilac,12,10,9,2)
    d(ink,12,10,7,2)
    for _,x in ipairs({8,13}) do
        b(white,x,1,4,10,1)
        r(pink,x+1,3,2,6)
    end
    r(plum,5,11,14,1)
    s(gold,4,5,2)
    s(cream,20,4,2)
    s(white,20,18,1)
end

function draw.token()
    d(ink,12,12,11)
    d(wood,12,12,10)
    d(orange,12,11,10)
    d(gold,12,11,9)
    d(cream,12,10,8)
    d(wine,12,11,8)
    d(red,12,11,7)
    -- Opposite crescents with a bright metallic seam.
    for y=-7,7 do
        local half=math.floor(math.sqrt(56-y*y))
        local cut=math.floor(2*math.sin(y*.39))
        r(blue,12+cut,11+y,half-cut+1,1)
        r(ice,12+cut,11+y,1,1)
    end
    s(gold,8,8,2)
    s(white,8,8,1)
    s(aqua,16,14,2)
    s(white,16,14,1)
    s(white,6,4,2)
end

function draw.roulette()
    d(ink,10,10,9)
    d(wood,10,10,8)
    d(gold,10,9,8)
    d(ink,10,9,7)
    for i=0,7 do
        local a=i*math.pi/4
        q(i==0 and green or red,10,9,10+7*math.cos(a),9+7*math.sin(a),10+7*math.cos(a+.41),9+7*math.sin(a+.41))
    end
    d(wood,10,9,4)
    s(gold,10,9,3)
    s(white,10,9,1)
    d(white,6,5,1)
    d(ink,16,16,7)
    d(wine,16,16,6)
    d(red,16,15,5)
    for i=0,7 do
        local a=i*math.pi/4
        r(cream,math.floor(15.5+5*math.cos(a)),math.floor(15.5+5*math.sin(a)),2,2)
    end
    d(ink,16,16,4)
    d(cream,16,16,3)
    q(red,16,13,19,16,16,19,13,16)
end

local M={}
function M.build()
    local icons={}
    for id,paint in pairs(draw) do icons[id]=P.canvas(24,24,paint) end
    return icons
end
return M
