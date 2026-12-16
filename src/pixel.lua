-- Integer drawing helpers shared by the cabinet, sprites and UI.
local g = love.graphics
local P = {}
local cache = {}
local floor = math.floor

function P.color(hex, a)
    local c = cache[hex]
    if not c then
        local n = tonumber(hex, 16)
        c = {floor(n/65536)/255, floor(n/256)%256/255, n%256/255}
        cache[hex] = c
    end
    g.setColor(c[1], c[2], c[3], a or 1)
end

function P.rect(c,x,y,w,h,a)
    P.color(c,a)
    g.rectangle('fill',x,y,w,h)
end

-- Chamfered corners, in the style of a stair-stepped pixel outline.
function P.box(c,x,y,w,h,r,a)
    local cut = math.min(r or 2, floor(w/2), floor(h/2))
    P.color(c,a)
    g.rectangle('fill',x,y+cut,w,h-2*cut)
    for k=0,cut-1 do
        local d = cut-k
        g.rectangle('fill',x+d,y+k,w-2*d,1)
        g.rectangle('fill',x+d,y+h-1-k,w-2*d,1)
    end
end

function P.disc(c,x,y,rx,ry,a)
    ry = ry or rx
    P.color(c,a)
    for i=-ry,ry do
        local dx = floor((rx+0.25)*math.sqrt(1-(i/(ry+0.32))^2))
        g.rectangle('fill',x-dx,y+i,dx*2+1,1)
    end
end

-- Scan conversion allows both concave and convex sprites without antialiasing.
function P.poly(c, ...)
    P.color(c)
    local v, cuts = {...}, {}
    local ymin,ymax = v[2],v[2]
    for i=4,#v,2 do ymin,ymax = math.min(ymin,v[i]),math.max(ymax,v[i]) end
    for j=ymin,ymax-1 do
        local y = j+0.5
        for i=1,#v,2 do
            local k = (i+1)%#v+1
            local u,b = v[i+1],v[k+1]
            if (u<=y and b>y) or (u>y and b<=y) then
                cuts[#cuts+1] = floor(v[i]+(y-u)*(v[k]-v[i])/(b-u)+0.5)
            end
        end
        table.sort(cuts)
        for i=1,#cuts,2 do g.rectangle('fill',cuts[i],j,cuts[i+1]-cuts[i],1) end
        for i=#cuts,1,-1 do cuts[i]=nil end
    end
end

function P.spark(c,x,y,r,a)
    P.rect(c,x-r,y,2*r+1,1,a)
    P.rect(c,x,y-r,1,2*r+1,a)
    if r>2 then P.rect(c,x-1,y-1,3,3,a) end
    if r>4 then
        P.rect(c,x-1,y-2,3,5,a)
        P.rect(c,x-2,y-1,5,3,a)
    end
end

-- Render once, then keep CPU-backed images. LÖVE can discard Canvas contents
-- on a display-mode change, while Images reload from their original pixels.
function P.canvas(w,h,draw)
    local c = g.newCanvas(w,h)
    c:setFilter("nearest","nearest")
    g.push("all")
    g.origin()
    g.setCanvas(c)
    g.clear(0,0,0,0)
    g.setShader()
    g.setBlendMode("alpha")
    draw()
    g.pop()
    local data=c:newImageData()
    local image=g.newImage(data)
    image:setFilter('nearest','nearest')
    c:release()
    return image,data
end

function P.blit(img,x,y,scale,angle,tint,a,sy)
    local sx = scale or 1
    P.color(tint or 'ffffff',a)
    g.draw(img,math.floor(x+0.5),math.floor(y+0.5),angle or 0,sx,sy or sx,
        img:getWidth()/2,img:getHeight()/2)
end

function P.fonts()
    P.font = g.newFont("assets/fonts/fusion-pixel-12px-monospaced-zh_hans.ttf",12,"mono")
    P.font:setFilter("nearest","nearest")
end

-- Centred bitmap labels. Reuse the original glyph grid at every size.
function P.text(t,x,y,c,s,shadow,weight,maxWidth)
    s = s or 1
    local f = P.font
    local width = f:getWidth(t)
    local sx = maxWidth and math.min(s,maxWidth/math.max(1,width)) or s
    -- A second 1px stroke closes the counters on small Latin letters.
    if weight and sx<1.9 and tostring(t):find('[A-Za-z]') then weight=false end
    if P.checkText then P.checkText(t,x,y,width,s,sx) end
    local x0 = floor(x-width*sx/2+0.5)
    local y0 = floor(y-f:getHeight()*s/2+0.5)
    local function ink(color,dy)
        P.color(color)
        g.print(t,f,x0,y0+dy,0,sx,s)
        if weight then g.print(t,f,x0+1,y0+dy,0,sx,s) end
    end
    if shadow then ink(shadow,s) end
    ink(c,0)
end

return P
