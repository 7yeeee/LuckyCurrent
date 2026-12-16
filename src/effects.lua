local UI=require('src.ui')
local P=require('src.pixel')
local L=require('src.locale')
local FX={}
FX.__index=FX

function FX.new()
    return setmetatable({bits={},rng=love.math.newRandomGenerator(4307)},FX)
end

function FX:burst(triple)
    local rng = self.rng
    for i=1,(triple and 46 or 18) do
        self.bits[#self.bits+1]={
            x=320+rng:random(-120,120),y=220+rng:random(-20,10),
            vx=rng:random(-126,126),vy=-rng:random(154,282),
            t=0,life=0.71+rng:random()*0.7,
            coin=(i%4==0),spin=rng:random()*4
        }
    end
end

function FX:update(dt)
    for i=#self.bits,1,-1 do
        local z=self.bits[i]
        z.t=z.t+dt
        z.x=z.x+dt*z.vx
        z.y=z.y+dt*z.vy
        z.vy=z.vy+419*dt
        if z.t>=z.life then table.remove(self.bits,i) end
    end
end

function FX:draw(a)
    for _,z in ipairs(self.bits) do
        local x,y=math.floor(z.x),math.floor(z.y)
        if z.coin then
            love.graphics.push()
            love.graphics.translate(x,y)
            love.graphics.scale(0.75*math.abs(math.sin(12*z.t+z.spin))+0.1,0.8)
            UI.coin(0,0)
            love.graphics.pop()
        else
            local radius=math.floor((1-z.t/z.life)*4)+1
            P.spark('ffdb48',x,y,radius)
            P.spark('fffee1',x,y,math.max(radius-1,0))
        end
    end
    if a.game.lastWin>0 and a.hittime<1.6 and not a.game.voyage then
        local y=math.floor(104-8*math.min(1,a.hittime*6)-math.max(0,a.hittime-1.35)*240)
        local mult=a.game.lastMultiplier
        local message=(mult==30 and L('头奖  +','JACKPOT  +') or mult>2 and L('三连  +','TRIPLE  +') or '+')..a.game.lastWin
        local w=math.max(80,P.font:getWidth(message)*2+42)
        P.box('101829',320-w/2,y-16,w,35,7)
        P.box('ffce44',323-w/2,y-14,w-6,29,6)
        P.box('973041',325-w/2,y-12,w-10,25,4)
        P.text(message,320,y,'fff5bc',2,'481c36',true)
    end
end

return FX
