local P = require('src.pixel')
local g = love.graphics
local q,r,d,s = P.poly,P.rect,P.disc,P.spark
local ink = '111c33'
local M = {}

-- The upper sign is drawn from chunky hand-lettered glyphs.
local letters = {
    L={"110000","110000","110000","110000","110000","110000","110000","111111","111111"},
    R={"111110","111111","110011","110011","111110","111100","110110","110011","110011"},
    O={"011110","111111","110011","110011","110011","110011","110011","111111","011110"},
    ['&']={"0011100","0110110","0110110","0011100","0111001","1101111","1100110","1111111","0111001"},
    E={"111111","111111","110000","110000","111110","110000","110000","111111","111111"}
}
local function sign()
    local layout = {}
    local x = 8
    for i=1,9 do
        local ch = ('RELL&ROLL'):sub(i,i)
        local rows = letters[ch]
        if i==5 or i==6 then x=x+3 end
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
        local c = v[4]==5 and (h<=3 and 'bcfff6' or h<=6 and '66f9e6' or '16cfe2')
            or gold and (h<=3 and 'fff080' or h<=5 and 'ffdb38' or h<=8 and 'ffb523' or 'ff9623')
            or (h<=4 and 'ffffed' or h<=6 and 'fff1bc' or 'ffdd83')
        r(c,xx,yy,4,4)
        if v[5] then r('ffffff',xx,yy,4,1) end
        if v[6] then r(v[4]==5 and '0b99c9' or gold and 'fa721e' or 'ffb54e',xx,yy+3,4,1) end
    end
end

-- A glass marble in a small brass launch rail. Mirrored on the wide
-- cabinet only, leaving the portrait title artwork unchanged.
local function marble()
    q(ink,1,50,14,37,35,37,54,43,73,43,81,52,1,52)
    q('a54828',3,49,14,39,37,39,50,45,76,45,79,50)
    q('ffcc56',4,48,14,39,38,39,49,44,74,44,77,47,18,46)
    r('fff7b0',13,45,34,1)
    d(ink,27,26,20)
    d('0d527d',27,26,18)
    d('4bd3f0',26,25,17)
    d('1285c2',27,25,16)
    d('123975',28,28,14)
    d('1470ad',25,24,13)
    d('25c3d3',23,21,11)
    d('7ef1f1',22,18,9,7)
    d('fffbea',20,16,5,3)
    r('ffffff',19,13,6,3)
    d('c7ffff',14,21,2)
    q('119ba9',18,35,25,37,34,35,39,30,36,36,30,39,23,39)
    r('8efff0',23,39,6,1)
    s('fffbc6',33,18,3)
    s('ffffff',12,32,2)
end

function M.build()
    M.sign=P.canvas(282,64,sign)
    M.marble=P.canvas(82,52,marble)
end

function M.draw(t)
    local bob=math.floor(math.sin(2.4*t)+0.5)
    for _,side in ipairs({-1,1}) do
        g.push()
        g.translate(320,0)
        g.scale(-side,1)
        P.blit(M.marble,-153,48+bob)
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
