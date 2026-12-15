-- Original, opaque pixel art for the pin table. Each part has a centred pivot.
local P = require('src.pixel')
local r,b,d = P.rect,P.box,P.disc
local ink,white = '101a34','fffef1'

local function peg()
    d(ink,3,3,3)
    d('426486',3,3,2)
    b('96bdd1',1,1,5,4,1)
    r('d8fcff',2,1,3,2)
    r('ffffff',2,1,2,1)
    r('b3ddfa',4,4,1,1)
end

local function lit()
    d('572b31',4,4,4)
    d('df6d23',4,4,3)
    b('ffbb13',1,1,7,5,2)
    d('ffec4b',4,3,2)
    r('fff5a3',3,1,3,1)
    r(white,2,3,5,1)
    r(white,4,1,1,5)
    r('ffef7b',5,6,2,1)
    r('ffcb3b',3,7,2,1)
end

local function bumper()
    -- Enamel ring, illuminated inner lip and a raised rebound chevron.
    d(ink,9,9,9)
    d('176083',9,9,8)
    d('13afab',9,9,8)
    r('176083',5,15,9,1)
    r('176083',7,16,5,1)
    d('5affdb',9,9,7)
    d('166487',9,9,6)
    d('112946',9,9,5)
    d('17536a',9,8,4)
    r('e9fff0',6,1,6,1)
    r('b1fff2',3,3,3,1)
    r(white,3,4,2,1)
    r('94ffe2',2,6,1,4)
    r('60fed1',7,16,5,1)
    r('59f2db',14,13,2,1)
    for i=0,3 do
        r('056d83',9-i,8+i,1,3)
        r('056d83',9+i,8+i,1,3)
        r('4af8d1',9-i,6+i,1,3)
        r('4af8d1',9+i,6+i,1,3)
        r(white,9-i,6+i,1,1)
        r(white,9+i,6+i,1,1)
    end
end

local M = {}
function M.build(orbs)
    local art = {balls=orbs.small,orbs=orbs}
    art.peg = P.canvas(7,7,peg)
    art.lit = P.canvas(9,9,lit)
    art.bumper = P.canvas(19,19,bumper)
    return art
end
return M

