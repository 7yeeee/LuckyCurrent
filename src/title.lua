local P=require('src.pixel')
local L=require('src.locale')
local UI=require('src.ui')
local Arcade=require('src.arcade')
local r,b,q,s,t=P.rect,P.box,P.poly,P.spark,P.text
local ink,gold,white='10102a','ffde62','fff9de'
local Title={build=Arcade.build,update=Arcade.update}
local floor,sin=math.floor,math.sin
local buttons={
    UI.button('begin',30,363,204,44),
    UI.button('settings',30,421,94,33),
    UI.button('quit',140,421,94,33)
}

function Title.hit(x,y)
    if Arcade.onHandle(x,y) then return 'begin' end
    for _,btn in ipairs(buttons) do
        if x>=btn.x and x<btn.x+btn.w and y>=btn.y and y<btn.y+btn.h then return btn.id end
    end
end

function Title.draw(a)
    local menu=a.page=='title' or a.page=='options' or a.page=='leave'
    Arcade.draw(menu,a.page=='title' and (a.focus or a.hover)=='begin')
    if not menu then return end
    for i,btn in ipairs(buttons) do
        local focused=a.page=='title' and (a.focus or a.hover)==btn.id
        local c=focused and 'fff6b2' or i==1 and 'ffb549' or '775882'
        b(ink,btn.x-5,btn.y-5,btn.w+10,btn.h+12,8)
        b(c,btn.x-3,btn.y-3,btn.w+6,btn.h+6,6)
        btn.page='title'
        local x,y=UI.face(a,btn,({'red','blue','slate'})[i])
        if i==1 then
            if L.en() then
                t(a.resume and 'CONTINUE' or 'START',x,y,white,2,'9b2636',true,106)
            else
                local label=a.resume and {'继','续','游','戏'} or {'开','始','游','戏'}
                for j,glyph in ipairs(label) do t(glyph,x+(j-2.5)*27,y,white,2,'9b2636',true) end
            end
            q('9b2636',x-73,y-7,x-60,y+2,x-73,y+11)
            q(gold,x-73,y-10,x-60,y-1,x-73,y+8)
            s(gold,x+68,y,4)
        elseif i==2 then
            UI.gear(x-32,y)
            t(L('设置 / EN','Settings'),x+9,y,white,1,ink)
        else
            b('b6ccdf',x-35,y-7,10,15,1)
            r('294057',x-33,y-5,8,11)
            r('b6ccdf',x-31,y-1,9,3)
            q('b6ccdf',x-25,y-5,x-20,y,x-25,y+6)
            t(L('退出游戏','Quit'),x+10,y,'dfedfc',1,ink)
        end
        if focused and i==1 then
            local offset=btn.w/2+6+floor(.5+sin(a.time*5))
            for _,side in ipairs({-1,1}) do
                local xx=x+side*offset
                q(ink,xx+side*8,y-9,xx-side*3,y,xx+side*8,y+9)
                q(gold,xx+side*6,y-5,xx,y,xx+side*6,y+5)
            end
        end
    end

end

function Title.key(a,key)
    local current=a.focus or 'begin'
    if key=='left' or key=='right' then
        if current=='begin' then a.focus=key=='left' and 'settings' or 'quit'
        else a.focus=current=='settings' and 'quit' or 'settings' end
    elseif key=='up' or key=='down' then
        if current=='begin' then a.focus=key=='down' and 'settings' or 'quit'
        else a.focus='begin' end
    elseif key=='return' or key=='kpenter' then return current
    elseif key=='space' then return 'begin'
    elseif key=='escape' and a.resume then return 'begin' end
end
return Title
