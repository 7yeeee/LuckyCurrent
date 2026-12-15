local P = require('src.pixel')
local g = love.graphics
local q,r,d,s = P.poly,P.rect,P.disc,P.spark
local ink = '111c33'
local M = {}

-- The upper sign is drawn from chunky hand-lettered glyphs.
local letters = {
    L={"110000","110000","110000","110000","110000","110000","110000","111111","111111"},
    U={"110011","110011","110011","110011","110011","110011","110011","111111","011110"},
    C={"011110","111111","110011","110000","110000","110000","110011","111111","011110"},
    K={"110011","110011","110011","110110","111100","110110","110011","110011","110011"},
    Y={"110011","110011","110011","110011","011110","001100","001100","001100","001100"},
    T={"111111","111111","001100","001100","001100","001100","001100","001100","001100"},
    I={"1111","1111","0110","0110","0110","0110","0110","1111","1111"},
    D={"111110","111111","110011","110011","110011","110011","110011","111111","111110"},
    E={"111111","111111","110000","110000","111110","110000","110000","111111","111111"}
}
local function sign()
    local layout = {}
    local x = 12
    for i=1,9 do
        local ch = ('LUCKYTIDE'):sub(i,i)
        local rows = letters[ch]
        if i==6 then x=x+11 end
        local y = math.floor(6+0.53*(i-5)^2)
        for j,row in ipairs(rows) do
            for k=1,#row do
                if row:sub(k,k)=='1' then
                    layout[#layout+1] = {x+(k-1)*4,y+(j-1)*4,j,i,
                        j==1 or rows[j-1]:sub(k,k)=='0',j==9 or rows[j+1]:sub(k,k)=='0'}
                end
            end
        end
        x=x+#rows[1]*4+5
    end
    local function pass(c,dx,dy,pad)
        for _,v in ipairs(layout) do
            r(c,v[1]+dx-pad,v[2]+dy-pad,4+pad*2,4+pad*2)
        end
    end
    pass(ink,0,6,5)
    pass(ink,0,0,5)
    pass('75223a',0,5,3)
    pass('ce3530',0,3,3)
    pass('ff6840',0,1,3)
    pass('842839',0,0,1)
    for _,v in ipairs(layout) do
        local xx,yy,h = v[1],v[2],v[3]
        local gold = v[4]>5
        local c = gold and (h<=3 and 'fff080' or h<=5 and 'ffdb38' or h<=8 and 'ffb523' or 'ff9623')
            or (h<=4 and 'ffffed' or h<=6 and 'fff1bc' or 'ffdd83')
        r(c,xx,yy,4,4)
        if v[5] then r('ffffff',xx,yy,4,1) end
        if v[6] then r(gold and 'fa721e' or 'ffb54e',xx,yy+3,4,1) end
    end
end

-- Foam crest, mirrored on either side of the marquee.
local function wave()
    q(ink,0,52, 4,42, 15,33, 15,26, 19,17, 26,14, 28,9, 38,4, 46,6, 49,10,
        57,9, 63,14, 66,24, 62,29, 54,26, 48,28, 50,34, 75,42, 81,52)
    q('127fb2',3,50, 7,42, 18,34, 18,26, 25,18, 34,12, 48,12, 55,22, 46,29,
        48,35, 74,44, 79,50)
    q('0b507a',8,50, 22,42, 30,32, 38,29, 32,38, 35,45, 45,47, 39,38, 39,31,
        45,22, 44,31, 51,39, 78,48, 78,51)
    q('20c4d3',5,48, 18,35, 19,26, 32,14, 43,13, 42,23, 31,26, 25,34, 14,43)
    q('4af0e4',16,39, 21,28, 37,15, 40,19, 28,26, 24,34)
    q('82e6e9',17,30, 18,22, 23,18, 28,17, 31,11, 38,7, 45,9, 47,13, 56,12,
        61,16, 63,22, 61,26, 55,23, 48,25, 44,22, 36,21, 31,25, 26,24, 22,31)
    q('fffbea',17,30, 18,21, 23,17, 29,15, 32,10, 38,7, 45,9, 47,13, 56,12,
        61,16, 63,23, 58,19, 52,20, 49,18, 41,19, 37,16, 32,21, 25,20, 20,24)
    d('fffbea',31,20,3)
    d('fffbea',43,17,3)
    d('fffbea',55,22,2)
    d('fffbea',19,30,2)
    d('b0eeea',11,35,3)
    d('fffbea',10,34,2)
    d('fffbea',8,39,1)
    r('91eddf',23,39,3,2)
    r('34bdce',39,45,5,1)
    r('fffbea',31,29,2,2)
    s('ddffff',11,21,3)
end

function M.build()
    M.sign=P.canvas(282,64,sign)
    M.surf=P.canvas(82,52,wave)
end

function M.draw(t)
    local bob=math.floor(math.sin(2.4*t)+0.5)
    for _,side in ipairs({-1,1}) do
        g.push()
        g.translate(320,0)
        g.scale(-side,1)
        P.blit(M.surf,-153,48+bob)
        d(ink,-144,19-bob,4)
        d('34bad7',-144,19-bob,2)
        r('e1ffff',-146,17-bob,2,2)
        d('e1ffff',-152,14-bob,1)
        s('ffd042',-112,17+bob,4)
        s('fffbda',-112,17+bob,2)
        s('ffe771',-196,58-bob,3)
        g.pop()
    end
    P.blit(M.sign,320,43+bob)
    local phase = math.sin(t*3.2)
    if phase>0 then s('ffffff',231,24+bob,math.floor(phase*5)) end
    if phase<0 then s('ffffff',398,38+bob,math.floor(-phase*5)) end
end
return M
