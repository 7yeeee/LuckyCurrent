-- Payline markings shared by the direct-score and pin cabinets.
-- Each machine paints in its own reel coordinates, on the empty paper
-- between symbols. These guides never infer matches from the artwork.
local P=require('src.pixel')
local L=require('src.locale')
local r,b=P.rect,P.box
local floor=math.floor
local ink='15213a'
local G={colors={'56f1dc','ffcc4a','ff8bb0'}}

function G.active(result,row)
    if row==2 then return true end
    for _,line in ipairs(result and result.lines or {}) do
        if line.cells and line.cells[1].row==row then return true end
    end
    return false
end

-- Trace the route through the gap without covering either symbol.
local function strand(x,y,dx,dy,margin,c,phase)
    local span=dx-2*margin
    for step=0,10 do
        local px=x+margin+floor(span*step/10+.5)
        local py=y+floor(dy*(px-x)/dx+.5)
        local on=step==phase
        local size=on and 2 or 1
        b(ink,px-size-1,py-size-1,2*size+2,2*size+2,1)
        r(c,px-size,py-size,size*2,size*2)
        if on then r('fff8cd',px-1,py-1,2,2) end
    end
end

local function cross(x,y,dx,dy,compact,t)
    -- Both diagonals share the middle symbol. Only the two outer
    -- neighbours on the second reel cannot belong to a scoring line.
    local margin=compact and 19 or 29
    for side=-1,1,2 do
        r(ink,x+dx-floor(dx/2)+3,y+side*dy-dy/2+1,dx-6,dy-2,.42)
    end
    local tick=floor(t*16)%22
    for row,c in ipairs(G.colors) do
        local delta=(row-2)*dy
        strand(x,y+delta,dx,-delta,margin,c,tick)
        strand(x+dx,y,dx,-delta,margin,c,tick-11)
        local px=x-margin-8
        b(ink,px-6,y+delta-4,12,8,2)
        b(c,px-4,y+delta-2,8,4,1)
    end
end

local labels={'对子','主线','三同'}
local english={'Pair','Main','Triple'}
local function cascade(x,y,dx,dy,compact,t,result)
    for row,c in ipairs(G.colors) do
        local on=G.active(result,row)
        local cy=y+(row-2)*dy
        if on then
            local tick=floor(t*16)%22
            local margin=compact and 19 or 29
            strand(x,cy,dx,0,margin,c,tick)
            strand(x+dx,cy,dx,0,margin,c,tick-11)
        else
            for col=0,2 do
                r(ink,x+col*dx-floor(dx/2)+3,cy-dy/2+1,dx-6,dy-2,.41)
            end
        end
        local cx=x-floor(dx/2)+(compact and 20 or 22)
        b(ink,cx-15,cy-9,30,18,3)
        if on then b(c,cx-14,cy-8,28,16,3) end
        P.text(L(labels[row],english[row]),cx,cy,on and ink or 'a0b2c9',1,nil,on,25)
    end
end

-- Each tag names the three reels beginning at that column. A moving
-- return wire over the windows connects the fourth column to the first.
local windows={'123','234','341','412'}
local function orbit(x,y,dx,compact,t)
    local cy=y-(compact and 30 or 48)
    local left,right=x-28,x+3*dx+28
    local width=right-left
    b(ink,left,cy-8,width,11,4)
    b('48edd9',left+1,cy-7,width-2,9,3)
    b(ink,left+3,cy-5,width-6,5,2)
    local offset=floor(t*72)%width
    r('fff6b2',right-7-floor(offset*(width-12)/width),cy-7,4,2)
    for j,label in ipairs(windows) do
        local cx=x+(j-1)*dx
        b(ink,cx-15,cy-7,30,15,3)
        P.text(label,cx,cy,'fff3bd',1,nil,true)
        if j<4 then
            local tip=cx+floor(dx/2)
            for k=0,3 do
                r(ink,tip+k,cy-4+k,2,10-2*k)
                r('ffd34c',tip+k,cy-2+k,2,7-2*k)
            end
        end
    end
end

function G.draw(core,x,y,dx,dy,compact,t,result)
    if core=='cross' then cross(x,y,dx,dy,compact,t)
    elseif core=='cascade' then cascade(x,y,dx,dy,compact,t,result)
    elseif core=='orbit' then orbit(x,y,dx,compact,t) end
end
return G
