-- Upper half of the pin cabinet. Paper windows stay in native pixel
-- coordinates so the three scoring rows and the four-reel layout both fit.
local P=require('src.pixel')
local g=love.graphics
local Marbles=require('src.marbles')
local Orbs=require('src.orb_ui')
local Guides=require('src.reel_guides')
local r,b,d,q=P.rect,P.box,P.disc,P.poly
local ink,cream='10182b','fff4b5'
local Slot={}
local housing,banks
local left,top,height=166,11,78

local function case()
    -- Red lacquer, brass trim and dark recessed drum bed.
    b(ink,0,0,334,93,10)
    b('88243b',2,1,330,91,9)
    b('fa5435',2,0,330,90,9)
    b('ffac43',3,1,328,87,8)
    b('ffe577',4,1,326,85,7)
    b('aa2532',5,2,324,86,7)
    b('dc3237',6,3,322,84,6)
    r('ff6545',16,3,302,1)
    r('fff7be',33,1,52,1)
    r('fff7be',254,1,32,1)
    r('ff7d47',14,88,306,1)
    b('70203c',9,4,316,85,4)
    b('ffb636',10,4,314,84,3)
    b(cream,10,4,314,82,3)
    b('964532',11,5,312,82,2)
    b(ink,12,6,310,80,1)
    for _,x in ipairs({7,326}) do
        for y=10,82,12 do d('7c2031',x,y,3) end
    end
end

local function paper(width,pitch,size)
    local grid=pitch==26
    local shade=P.canvas(width,height,function()
        local depth=grid and 5 or 14
        for k=0,depth-1 do
            local alpha=(1-k/depth)^2*(grid and 0.25 or 0.67)
            r('5c3436',0,k,width,1,alpha)
            r('352034',0,height-1-k,width,1,alpha)
        end
        r('895035',0,0,2,height,0.28)
        r('fffdfa',3,2,2,height-4,0.6)
        r('592732',width-2,0,2,height,0.24)
        r('ffd99a',width-4,2,1,height-4,0.52)
    end)
    return {columns={},width=width,pitch=pitch,scale=size/44,shadow=grid and 1 or 2,shade=shade}
end

function Slot.build()
    housing=P.canvas(334,94,case)
    banks={
        standard=paper(100,62,58),
        quad=paper(74,62,58),
        orbit=paper(74,62,42),
        grid=paper(100,26,24)
    }
    banks.cross,banks.cascade=banks.grid,banks.grid
end

local function divider(x)
    r('512232',x,top,4,height)
    r('bf6f32',x+1,top,2,height)
    r('ffba39',x+1,top+5,2,height-10)
    r('ffe57a',x+1,top+11,1,height-22)
    r('fff1b0',x+1,top+30,1,18)
end

-- Draw the frame on the matched row, leaving the moving artwork untouched.
local function winningCell(x,y,w,h,time)
    local col=math.sin(time*9)>0 and 'ffac19' or 'ffca23'
    r('ffca29',x,y,w,h,0.15)
    r(col,x,y,w,2)
    r(col,x,y+h-2,w,2)
    r(col,x,y,2,h)
    r(col,x+w-2,y,2,h)
    local inset=h==26 and 23 or 8
    local size=math.floor(3.3+math.sin(time*11))
    P.spark('ffffff',x+inset,y+6,size)
    P.spark('ffffdf',x+w-inset-1,y+h-7,size)
end

local function lock(x)
    b(ink,x-7,39,15,22,3)
    b('ffbd39',x-4,41,9,10,2)
    r('fff58e',x-2,41,5,1)
    r(ink,x-2,43,5,6)
    b('ffdc48',x-5,48,11,11,2)
    r('fff9a6',x-4,49,9,1)
    r(ink,x-1,52,3,3)
    r(ink,x,55,1,2)
end

local function pointer(x,side,y,grid)
    local h=grid and 5 or 8
    q(ink,x,y-h,x+6*side,y-h,x+(7+h)*side,y,x+6*side,y+h,x,y+h)
    q('ffad30',x+side,y-h+1,x+6*side,y-h+1,x+(5+h)*side,y,x+6*side,y+h-1,x+side,y+h-1)
    r(cream,x+(side<0 and -6 or 1),y-h+1,6,2)
    q('c42736',x+3*side,y-2,x+8*side,y,x+3*side,y+3)
end

-- Read the actual physical stop, including both neighbours of a grid stop.
function Slot.hit(a,x,y)
    local u=a.game
    if u.phase~='ready' or not a.reels or x<left or y<top or y>=top+height then return end
    local bank=banks[u.core] or banks.standard
    local i=math.floor((x-left)/(bank.width+4))+1
    local reel=a.reels.list[i]
    if not reel or (x-left)%(bank.width+4)>=bank.width then return end
    local delta=bank==banks.grid and 1-math.floor((y-top)/bank.pitch) or 0
    local id=reel.strip[(math.floor(reel.pos+.5)-1+delta)%#reel.strip+1]
    return 'orb'..id
end

local function centre(bank,column)
    return left+(column-1)*(bank.width+4)+bank.width/2
end

local function source(u,line,j,origin)
    local column,count,id=Marbles.source(line,u.symbols,u.core,j)
    if origin then column=origin+(u.core=='quad' and j-1 or 0) end
    -- A launch stores its local position in the scoring trio. For crossed
    -- or wrapping windows both physical coordinates can differ from it.
    local cell=line.cells and line.cells[column]
    local bank=banks[u.core] or banks.standard
    local x=centre(bank,cell and cell.col or column)
    local y=bank==banks.grid and 50+((cell and cell.row or j)-2)*bank.pitch or 50
    return x,y,count,id
end

function Slot.feed(a)
    local u,v=a.game,a.pin
    if u.spinning or not u.result or not u.batch then return end
    local lines=u.result.lines or {u.result}
    local grid=banks[u.core]==banks.grid
    local misses={}
    for j,line in ipairs(lines) do
        local x,y,base,id=source(u,line,j)
        local col=Marbles.types[id].color
        -- A matched line may now release several physical colours. Read the
        -- snapshot, including copies and children, even after a mid-stage pick.
        local count,heads,seen=0,{},{}
        for _,ball in ipairs(u.batch) do
            if ball.line==j then
                count=count+1
                if not seen[ball.symbol] then
                    heads[#heads+1]=Orbs.small(ball)
                    seen[ball.symbol]=true
                end
            end
        end
        local compact=grid and #heads>1
        local rightRail=u.core=='cross' or u.core=='cascade'
        local spacing=compact and (rightRail and 5 or 7) or 10
        local half=15+math.ceil((#heads-1)*spacing/2)
        local bx=x+47-half
        local by=grid and y or y+27
        local border
        if u.core=='quad' then
            -- Both windows can borrow the same physical column or cross.
            -- Keep their summaries on opposite sides of the centre seam.
            bx=j==1 and math.min(317-half,x-half-3) or math.max(323+half,x+half+3)
            bx=math.max(left+half+2,math.min(left+306-half,bx))
        elseif u.core=='orbit' then
            -- One summary below the starting reel of each circular window.
            bx,by=centre(banks.orbit,line.cells[1].col),80
        elseif rightRail then
            -- Diagonals can all source the same centre ball. Give each
            -- line a reserved summary at its physical right endpoint.
            bx,by,half=455,50+(line.cells[3].row-2)*26,17
            border=Guides.colors[line.cells[1].row]
        end
        local key=x+640*y
        if line.kind=='miss' and not misses[key] then
            misses[key]=true
            local radius=grid and 11 or u.core=='orbit' and 20 or 26
            b(col,x-radius-2,y-radius-1,radius*2+4,radius*2+2,5,.18)
            P.spark('ffffff',x+radius-4,y-radius+3,3)
        end
        if count>base then border='ffdf61' end
        if border then b(border,bx-half-1,by-9,half*2+2,18,4) end
        b(ink,bx-half,by-8,half*2,16,4)
        local offset=rightRail and (compact and 6 or 9) or 8
        for i,face in ipairs(heads) do
            P.blit(face,bx-half+offset+spacing*(i-1),by,compact and 9/11 or 1)
        end
        P.text('×'..count,bx+half-9,by,#heads>1 and cream or col,1,nil,true)
    end

    -- Flash a short dotted trail to the actual release point without
    -- delaying the first physics step or stopping the travelling outlet.
    local link=v.link
    if not link or u.phase~='drop' then return end
    local x,y=source(u,lines[link.line],link.line,link.column)
    local c=Marbles.types[link.id].color
    local fraction=1-link.life/.20
    local dx=link.x-x
    for k=0,15 do
        local f=k/15
        local px=math.floor(x+dx*f*f*(3-2*f))
        local py=math.floor(y+(104-y)*f)
        local alpha=(1-fraction)*(.56+.44*math.sin((f-fraction)*6))
        d(ink,px,py,2,nil,alpha*.6)
        d(c,px,py,1,nil,alpha)
    end
    P.spark('fff3a9',x,y,5,1-fraction)
end

function Slot.draw(a,sprites)
    local u,reels=a.game,a.reels
    local bank=banks[u.core] or banks.standard
    local grid=bank==banks.grid
    local width=bank.width
    local matched=not reels.spinning and a.matched
    g.push('all')
    P.blit(housing,320,51)
    for i=1,#reels.list do
        local x=left+(i-1)*(width+4)
        if i>1 then divider(x-4) end
        reels:drawPinDrum(i,sprites,bank,x,top,width,height)
        g.setBlendMode('alpha','premultiplied')
        P.blit(bank.shade,x+width/2,top+height/2)
        g.setBlendMode('alpha')
        if matched then
            for row=1,grid and 3 or 1 do
                local mask=grid and matched[row] or matched
                if mask and mask[i] then
                    local y=grid and top+(row-1)*bank.pitch or top+(height-bank.pitch)/2
                    winningCell(x,y,width,bank.pitch,a.time)
                end
            end
        end
        if u.locked[i] then lock(x+12) end
    end
    local result=not reels.spinning and u.result
    Guides.draw(u.core,left+width/2,50,width+4,bank.pitch,true,a.time,result)
    local phase=math.floor(a.time*(matched and a.hittime<1.1 and 14 or 6))
    for _,side in ipairs({1,-1}) do
        local rail=side==1 and 160 or 479
        for i=0,6 do
            local y=14+i*12
            local lit=(phase+i*side)%4<2
            d(lit and 'ffd336' or 'f97c22',rail,y,2)
            d(lit and 'fffec2' or 'ffc33c',rail,y,1)
        end
        local x=side==1 and 156 or 484
        if grid then
            for row=1,3 do
                if u.core~='cascade' or Guides.active(result,row) then
                    pointer(x,side,50+(row-2)*bank.pitch,true)
                end
            end
        else
            pointer(x,side,50,false)
        end
    end
    g.pop()
end

return Slot
