-- Miniature logbook illustrations. The sky follows the route into night.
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

local function draw(index)
    local c=skies[index]
    r(c[1],0,0,84,56)
    r(c[2],0,16,84,17)
    r(c[3],0,27,84,8)
    local sun=15+5*index
    d(c[4],sun,13,8)
    if index>=5 then
        d(c[1],sun+3,10,6)
        for i=1,9 do P.spark('fffce2',(i*29)%82,2+(i*13)%19,i%2) end
    end
    r(c[3],2,18,20,2)
    r(c[3],8,16,11,3)
    r(c[3],12,14,5,3)
    r(c[3],65,11,18,2)
    r(c[3],70,9,8,2)
    q(c[1],0,30, 10,26, 15,26, 28,34, 0,34)
    r(c[5],0,33,84,23)
    r(c[6],0,33,84,2)
    for i=1,26 do
        r(c[6],i*31%82,36+(i*17)%20,2+i%7,1)
    end
    for i=0,6 do r(c[4],sun-7+i*7%9,34+3*i,11-i,1) end
    -- A cape with a striped lighthouse.
    q('16273c',36,40, 44,33, 53,32, 57,26, 69,26, 79,34, 82,39)
    q('1e6865',40,38, 46,32, 54,32, 58,26, 68,26, 76,36)
    q('62c46f',42,35, 48,31, 54,30, 57,26, 70,26, 63,29, 53,34)
    r('eaeea4',52,26,16,2)
    r('172640',56,12,10,15)
    r('fff5c5',57,13,8,13)
    r('e8543b',57,16,8,4)
    r('e8543b',57,23,8,3)
    r('263149',60,21,2,5)
    b('172640',54,7,14,7,2)
    r('ffd743',57,8,8,4)
    r('fffbe7',57,8,4,4)
    q('e44542',54,7, 61,1, 68,7)
    r('fff3b5',60,2,2,2)
    q('fff3a6',55,9, 34,6, 34,14, 55,11)
    r('aaffdf',35,40,46,1)
    r('aaffdf',42,42,14,1)
    if index<5 then
        for i=1,2 do
            local x=27+i*7
            r('1e3451',x,14+i*3,2,1)
            r('1e3451',x+2,15+i*3,1,1)
            r('1e3451',x+3,14+i*3,2,1)
        end
    end
    -- Sailing dinghy.
    q('12243a',8,45, 31,45, 26,51, 13,51)
    r('ff9143',12,46,15,2)
    r('151d39',19,26,2,20)
    q('fffedd',18,28, 18,44, 7,44)
    q('ffd154',22,33, 29,44, 22,44)
    r('f44a3e',20,26,6,3)
    r('fffeda',10,51,18,1)
end

local M={}
function M.build()
    local out={}
    for i=1,6 do out[i]=P.canvas(84,56,function() draw(i) end) end
    return out
end
return M
