-- Reel renderers reuse their textures by sprite table identity. Keep each
-- actual colour map stable while a reel or an old receipt is using it.
local P=require('src.pixel')
local L=require('src.locale')
local F=require('src.fusion')
local M=require('src.marbles')
local Orbs={}
local b,t,d,r=P.box,P.text,P.disc,P.rect
local ink,gold,white='10162c','ffda5a','fff5d9'
local sets,art
function Orbs.build(images)
    art=images
    sets=setmetatable({},{__mode='v'})
end

function Orbs.faces(map)
    if not map then return art.large end
    local key=0
    for i=1,6 do key=key*7+(map[i] or 0) end
    if key==0 then return art.large end
    if not sets[key] then
        local faces={}
        for i=1,6 do faces[i]=art.fusedLarge[i][map[i]] or art.large[i] end
        sets[key]=faces
    end
    return sets[key]
end

function Orbs.small(ball)
    return art.fusedSmall[ball.symbol][ball.alias] or art.small[ball.symbol]
end

local function arrow(x,y)
    -- Chunky directional arrow with a dark keyline and an amber bevel.
    b(ink,x-11,y-4,18,10,2)
    P.poly(ink,x-2,y-10,x+11,y,x-2,y+11)
    r('c65d24',x-9,y-1,10,6)
    P.poly('c65d24',x,y-6,x+9,y+1,x,y+9)
    r(gold,x-9,y-2,11,5)
    P.poly(gold,x,y-7,x+9,y,x,y+7)
    r(white,x-8,y-2,9,1)
    P.spark(white,x+2,y-2,1)
end

local function preview(from,to,x,y,time,hot)
    local phase=time*1.7+from+to*.5
    b('0e1b36',x-71,y-45,142,90,4)
    for sign=-1,1,2 do
        local id=sign==-1 and from or to
        local color=M.types[id].color
        local cx=x+36*sign
        d(color,cx,y-6,33,36,.1)
        d(color,cx,y-6,27,30,.15)
        for k=0,14 do
            local a=phase-k*.115
            local px=cx+sign*math.floor(29*math.cos(a)+.5)
            local py=y-6+sign*math.floor(33*math.sin(a)+.5)
            if k==0 then
                P.spark(color,px,py,hot and 5 or 4)
                P.spark(white,px,py,2)
            else
                local size=k<5 and 3 or 2
                b(color,px-1,py-1,size,size,1,(15-k)*.055)
            end
        end
        local lift=sign*math.floor(2*math.sin(phase)+.5)
        P.blit(art.large[id],cx,y-7+lift,(hot and 52 or 48)/44)
        P.spark(white,cx+sign*22,y-30,2)
        t(L(M.types[id].name..'球',L.ball(id)),cx,y+31,color,1,ink,true)
    end
    arrow(x+math.floor(1.5*math.sin(time*4)+.5),y-7)
end

function Orbs.option(link,x,y,time,hot,u)
    local from,to=link.from,link.to
    local src,dst=M.types[from],M.types[to]
    local mid=x+77
    preview(from,to,mid,y+51,time,hot)
    t(L(F.colors[from]..'色',L.color(from)),mid-42,y+115,src.color,2,ink,true,54)
    t(L('也算','as'),mid,y+116,white,1,ink,true)
    t(L(F.colors[to]..'色',L.color(to)),mid+42,y+115,dst.color,2,ink,true,54)
    t(L('可凑'..dst.name..'对子和三同',L.ball(to)..' Pairs & Triples'),mid,y+139,white,1,nil,nil,142)
    -- Actual occupied stops, including previous aliases. This is a count,
    -- not a probability (the reels may have different lengths or be held).
    local before,extra=0,0
    for _,strip in ipairs(u.strips) do
        for _,id in ipairs(strip) do
            if F.has(u.fusion,id,to) then before=before+1
            elseif id==from then extra=extra+1 end
        end
    end
    t(L('转轮'..F.colors[to]..'色格  ',L.color(to)..' stops  ')..before..' → '..(before+extra),mid,y+154,dst.color,1,ink)
    b(ink,x+8,y+165,138,41,4)
    P.blit(art.fusedLarge[from][to],x+26,y+185,.67)
    t(L('额外获得','Extra skill'),x+93,y+176,'b7cbd8')
    t(L.rule(to),x+93,y+193,dst.color,1,ink,nil,98)
end

-- The two slots flank the reward title, so a choice never hides the
-- colours already committed to this build.
function Orbs.links(map)
    local links={}
    for from,to in ipairs(map) do
        if to~=0 then links[#links+1]={from,to} end
    end
    for index,x in ipairs({123,517}) do
        local link=links[index]
        b(link and '4e8296' or '354759',x-50,37,100,29,5)
        b(ink,x-49,38,98,27,4)
        if link then
            local from,to=unpack(link)
            P.blit(art.fusedLarge[from][to],x-34,51,.52)
            t(L.color(from),x-9,51,M.types[from].color,1,ink,true,25)
            t('→',x+11,51,gold,1,ink,true)
            t(L.color(to),x+31,51,M.types[to].color,1,ink,true,26)
        else
            t(L('融合空位 ','Fusion slot ')..index,x,51,'89a7b8',1,ink)
        end
    end
end

local function rowBox(i) return 11+(i-1)*22,320,20,31 end
function Orbs.hit(x,y)
    for i=1,6 do
        local l,u,w,h=rowBox(i)
        if x>=l and x<l+w and y>=u and y<u+h then return 'bond'..i end
    end
end

function Orbs.tray(a)
    local map=a.game.fusion
    local faces=Orbs.faces(map)
    for i=1,6 do
        local x,y,w,h=rowBox(i)
        local to=map[i]
        local fresh=a.fused and a.fused.from==i
        local color=to>0 and M.types[to].color
        local hot=a.hover=='bond'..i or fresh
        b(hot and white or color or '39596f',x,y,w,h,3)
        b(color and '242040' or ink,x+1,y+1,w-2,h-2,3)
        P.blit(faces[i],x+10,y+12,18/44)
        if color then
            b(M.types[i].color,x+3,y+24,6,3,1)
            b(color,x+11,y+24,6,3,1)
        else
            b('425367',x+5,y+24,10,3,1)
        end
        if fresh then P.spark(white,x+16,y+5,3+math.floor(math.sin(a.time*7)*2)) end
    end
end

function Orbs.tooltip(a,x,y,frame)
    local ref=a.hover or ''
    local id=tonumber(ref:match('^orb(%d)$') or ref:match('^bond(%d)$'))
    if not id then return end
    local map=a.game.fusion
    local to=map[id]
    local src,dst=M.types[id],M.types[to]
    frame(x-111,y-41,222,82,dst and gold or src.color)
    P.blit(Orbs.faces(map)[id],x-81,y,.95)
    t(L(src.name..'球  ·  '..F.colors[id]..'色',L.ball(id)..'  ·  '..L.color(id)),x+22,y-26,src.color,1,ink,true)
    t(L.rule(id),x+22,y-9,white)
    if dst then
        t(L('也算'..F.colors[to]..'色'..dst.name..'球','Also '..L.ball(to)..'  ·  '..L.color(to)),x+22,y+9,dst.color,1,ink,true,153)
        t(L.rule(to),x+22,y+26,white)
    else
        t(F.full(map) and L('单色  ·  融合已满','Unfused  ·  Slots full') or L('尚未融合','Unfused'),x+22,y+9,'95cddc')
        t(L('点击查看弹珠玩法','Click for Pinball rules'),x+22,y+26,'95cddc')
    end
    return true
end
return Orbs
