-- The menu has its own physical window size. Keep a single 3:4 design
-- centred in wider windows, with the marquee background filling the wings.
local win,g=love.window,love.graphics
local D={}
local wide={w=640,h=360}
local tall={w=360,h=480,pad=460}
local active,windowed=tall,tall
local resizeOnPresent=false

-- Changing the display mode is slow on some Windows drivers. Resize
-- just this game's existing SDL window, leaving the GL context intact.
local function loadResize()
    if love.system.getOS()~='Windows' then return end
    local ffi=require('ffi')
    ffi.cdef[[
        void *SDL_GL_GetCurrentWindow(void);
        void SDL_SetWindowSize(void *window, int w, int h);
        void SDL_SetWindowMinimumSize(void *window, int w, int h);
    ]]
    local sdl=ffi.load('SDL2')
    return function(w,h,minW,minH)
        local window=sdl.SDL_GL_GetCurrentWindow()
        if window==nil then return false end
        local x,y,display=win.getPosition()
        local dw,dh=win.getDesktopDimensions(display)
        x=math.max(0,math.min(dw-w,x+math.floor((g.getWidth()-w)/2)))
        y=math.max(32,math.min(dh-h-46,y+math.floor((g.getHeight()-h)/2)))
        sdl.SDL_SetWindowMinimumSize(window,minW,minH)
        sdl.SDL_SetWindowSize(window,w,h)
        win.setPosition(x,y,display)
        love.event.pump()
        return g.getWidth()==w and g.getHeight()==h
    end
end
local loaded,resize=pcall(loadResize)

local function defaultSize(layout,display)
    local w,h=win.getDesktopDimensions(display)
    local fit=math.min((w-32)/layout.w,(h-94)/layout.h)
    -- Prefer integer scaling, and half-steps on smaller displays.
    local s=math.max(1,math.min(2,math.floor(fit*2)/2))
    return layout.w*s,layout.h*s
end

-- LÖVE 11.5 has no hidden-window flag. On Windows, prepare the GL
-- drawable past the right edge of the entire virtual desktop, not just
-- monitor 1. Moving the finished frame into place keeps the same context.
local function stagingPosition()
    if love.system.getOS()~='Windows' then return end
    local ffi=require('ffi')
    ffi.cdef[[int __stdcall GetSystemMetrics(int index);]]
    local user=ffi.load('user32')
    -- SM_XVIRTUALSCREEN + SM_CXVIRTUALSCREEN, including negative origins.
    local right=user.GetSystemMetrics(76)+user.GetSystemMetrics(78)
    if right>0 then return right+64 end
end

function D.open()
    local w,h=defaultSize(tall,1)
    local flags={minwidth=tall.w,minheight=tall.h,resizable=true,vsync=1,display=1}
    local ok,x=pcall(stagingPosition)
    if ok and x then flags.centered,flags.x,flags.y=false,x,32 end
    win.setTitle("幸运潮汐  /  Lucky Tide  v0.22")
    assert(win.setMode(w,h,flags),'Could not create the game window')
    return function()
        if not flags.x then return end
        local dw,dh=win.getDesktopDimensions(1)
        win.setPosition(math.floor((dw-w)/2),math.max(32,math.floor((dh-h)/2)),1)
    end
end

local function fitWindow()
    if win.getFullscreen() or win.isMaximized() then return end
    if windowed~=active then
        windowed.saved={g.getDimensions()}
        windowed=active
    end
    local w,h
    if active.saved then w,h=unpack(active.saved)
    else
        local _,_,display=win.getPosition()
        w,h=defaultSize(active,display)
    end
    if g.getWidth()==w and g.getHeight()==h then return end
    if loaded and resize then
        local ok,changed=pcall(resize,w,h,active.w,active.h)
        if ok and changed then return end
    end
    -- Portable fallback for builds without LuaJIT or a shared SDL2 library.
    win.updateMode(w,h,{centered=true,minwidth=active.w,minheight=active.h})
end

function D.resize()
    -- Mode changes can queue older resize events. Use the current drawable.
    if windowed~=active then fitWindow() end
    local w,h=g.getDimensions()
    local s=math.min(w/active.w,h/active.h)
    D.s=s
    D.x=math.floor((w-active.w*s)/2)
    D.y=math.floor((h-active.h*s)/2)
end

function D.build()
    D.resize()
    wide.canvas=g.newCanvas(wide.w,wide.h)
    tall.canvas=g.newCanvas(tall.w+2*tall.pad,tall.h)
end

function D.menu(on)
    local layout=on and tall or wide
    if active==layout then return end
    active=layout
    -- Draw the new page into its canvas before resizing the SDL client.
    -- A full updateMode fallback must run first because it can clear canvases.
    resizeOnPresent=loaded and resize~=nil
    if not resizeOnPresent then D.resize() end
    return true
end

function D.fullscreen()
    win.setFullscreen(not win.getFullscreen(),'desktop')
    D.resize()
end

-- Settings and the quit dialog keep their usual centre at (320,180).
function D.point(x,y,page)
    x,y=(x-D.x)/D.s,(y-D.y)/D.s
    if active==tall and page~='title' then x,y=x+140,y-60 end
    return x,y
end

function D.begin()
    g.setCanvas(active.canvas)
    g.clear()
    g.push()
    if active.pad then g.translate(active.pad,0) end
end

function D.dialog()
    if active==tall then g.translate(-140,60) end
end

function D.present(shader,crt)
    g.pop()
    g.setCanvas()
    if resizeOnPresent then
        resizeOnPresent=false
        D.resize()
    end
    g.clear(.028,.07,.11)
    g.setShader(shader)
    shader:send('strength',crt and 1 or 0)
    shader:send('rows',active.h)
    g.setColor(1,1,1)
    g.draw(active.canvas,D.x-(active.pad or 0)*D.s,D.y,0,D.s,D.s)
    g.setShader()
end

return D
