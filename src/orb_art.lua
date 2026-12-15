-- The reel and board marbles share a glass palette and a two-colour seam.
-- Tiny board emblems are drawn separately to survive at eleven pixels.
local P=require('src.pixel')
local r,b,d=P.rect,P.box,P.disc
local ink,white='101a34','fffef1'
-- Deep edge, reflected shadow, saturated body, light, caustic, specular.
local glass={
    {'084451','017266','00b978','43ea97','9fffbc','e1fff4'},
    {'87511b','cd8610','f8c806','ffe42e','fff69a','fffede'},
    {'842537','b13d1d','f67415','ff9b28','ffca60','fff1b3'},
    {'182974','1a56b2','0c9be4','36dcff','88f9ff','c7ffff'},
    {'3d1768','6922ae','9438f6','c16cff','e1a7ff','fce0ff'},
    {'630c35','a10936','ed1437','ff4450','ff8e7d','ffdbc2'}
}

-- Integer contour bands, a bright upper dome and a pool of transmitted
-- light at the bottom of the sphere. Opaque art keeps the rim readable
-- against both the cream reel paper and the dark pin table.
local function surface(id,alias,x,y)
    local dist=x*x+y*y
    if dist>480 then return end
    if dist>408 then return ink end
    local seam=x+y*.68-3
    local c=glass[seam>0 and alias or id]
    if alias and dist>356 then
        return y<-8 and 'fff5a3' or y>8 and 'ffab32' or 'ffe051'
    end
    if alias and dist>327 then return c[1] end
    if dist>361 then return y<0 and c[5] or c[2] end
    if dist>324 then return y<0 and c[3] or c[1] end
    if alias and math.abs(seam)<.82 then return 'fff0a3' end
    if y>10 and (x-3)^2+(y-7)^2<112 then return c[4] end
    if (x+3)^2+(y+6)^2<140 then return c[5] end
    if (x+2)^2+(y+5)^2<218 then return c[4] end
    if (x+1)^2+(y+3)^2<285 then return c[3] end
    return c[2]
end

local function large(id,stamp,alias)
    for y=0,43 do
        local start,color=0,nil
        for x=0,44 do
            local nextColor=surface(id,alias,x-21.5,y-21.5)
            if color~=nextColor then
                if color then r(color,start,y,x-start,1) end
                start,color=x,nextColor
            end
        end
    end
    local c=glass[alias or id]
    -- Refraction on the lower-right inner wall.
    r(c[5],20,37,8,2)
    r(c[5],26,36,5,2)
    r(c[6],27,36,3,1)
    r(c[4],31,33,3,3)
    r(c[4],33,31,3,3)
    r(c[5],35,28,2,3)
    r(c[6],36,27,2,2)
    r(c[6],37,23,2,3)
    r(glass[id][5],5,19,2,7)
    r(glass[id][4],6,26,2,3)
    -- Each inlay is slightly submerged, with the shine painted above it.
    local scale=id==1 and .56 or .59
    P.blit(stamp,22,24,scale,0,ink,.28)
    P.blit(stamp,22,22,scale)
    r('ffffff',15,5,7,2)
    r('ffffff',12,6,6,3)
    r('ffffff',10,8,5,3)
    r('ffffff',8,10,4,4)
    r('ffffff',8,13,2,2)
    r('ffffff',7,16,2,2)
    r('ffffff',24,5,3,1)
    if alias then
        P.spark('fe8e17',35,34,5)
        P.spark('ffef64',35,33,5)
        P.spark('fffed7',35,33,3)
        P.spark('ffed5e',39,12,2)
        P.spark('ffffff',39,12,1)
    end
end

local marks = {
    function()
        r('61213d',4,4,1,2)
        r('61213d',6,4,1,2)
        r('27634a',5,3,3,1)
        r('a5ee39',6,2,2,1)
        for x=4,7,3 do
            d('901435',x,6,1)
            r('ff2331',x-1,5,2,2)
            r('ffcd9e',x-1,5,1,1)
        end
    end,
    function()
        b('e88416',3,4,6,4,2)
        b('ffff91',3,3,5,4,2)
        r('ffec32',5,5,3,1)
        r('639129',6,3,2,1)
        r('a9e333',7,2,1,1)
        r('fffebb',2,6,2,1)
    end,
    function()
        b('9d4423',3,3,5,5,2)
        b('ffe239',4,3,3,4,1)
        r('ffffaf',4,4,1,2)
        r('fff883',3,6,5,1)
        r('ffe950',5,8,1,1)
    end,
    function()
        r('1b75cf',3,4,5,2)
        r('c6fffa',4,3,3,1)
        r('eeffff',3,4,5,1)
        r('4cecff',4,5,3,2)
        r('1d96df',4,6,3,1)
        r('e2ffff',5,5,1,3)
    end,
    function()
        r('fffbaa',5,2,1,2)
        r('fff582',2,4,7,1)
        r('ffcf24',3,5,5,1)
        r('ffed95',4,4,3,3)
        r('ffcb4b',3,6,1,2)
        r('ffcb4b',7,6,1,2)
    end,
    function()
        r('7d132b',3,4,5,2)
        r('7d132b',5,5,2,3)
        r('fff9c1',3,3,5,1)
        r('fff1bd',3,4,1,1)
        r('fff9c1',6,4,1,2)
        r('ffe584',5,5,1,3)
        r('fff7c2',4,7,1,1)
    end,
}

local function small(i,alias)
    local c=glass[i]
    local edge=glass[alias or i]
    d(ink,5,5,5)
    d(c[3],5,5,4)
    d(c[4],4,4,3)
    r(c[5],4,1,3,1)
    r(c[5],1,4,1,2)
    r(edge[2],2,7,7,1)
    r(edge[2],3,8,5,1)
    r(edge[3],4,9,3,1)
    r(edge[4],5,8,3,1)
    r(edge[5],7,7,2,1)
    if alias then
        r(edge[3],7,3,2,4)
        r(edge[4],8,4,2,3)
        r('ffce39',3,0,4,1)
        r('ffce39',5,10,3,1)
        P.spark('fff179',8,8,1)
    end
    marks[i]()
    r(white,2,3,1,2)
    r(white,3,2,2,1)
    r(white,8,6,1,1)
end

local M={}
function M.build(sprites)
    local out={large={},small={},fusedLarge={},fusedSmall={}}
    for i=1,#glass do
        out.large[i]=P.canvas(44,44,function() large(i,sprites[i]) end)
        out.small[i]=P.canvas(11,11,function() small(i) end)
        -- Only the source ball gains a second tint. Its emblem stays intact.
        out.fusedLarge[i],out.fusedSmall[i]={},{}
        for other=1,#glass do
            if other~=i then
                out.fusedLarge[i][other]=P.canvas(44,44,function() large(i,sprites[i],other) end)
                out.fusedSmall[i][other]=P.canvas(11,11,function() small(i,other) end)
            end
        end
    end
    return out
end
return M
