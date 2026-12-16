-- Primary colours use the physical row. Positional and palette effects can
-- use an alias, while the star wildcard only changes the scored combination.
return function(section)
    local item=section('item','色谱','84ecdd','图案')
    item('palette','调色盘','ffbd72','原色各异加 10 分','凑对或三同改加 24','add',
        function(s)
            local a,b,c=unpack(s.row)
            if a~=b and b~=c and a~=c then
                return s.kind=='miss' and 10 or 24
            end
        end)
    item('waxseal','纯色火漆','ff7980','原色对子得分 ×1.5','原色三同改为 ×2.5','factor',
        function(s)
            local a,b,c=unpack(s.row)
            if a==b and b==c then return 2.5 end
            if a==b or b==c or a==c then return 1.5 end
        end)
    item('film','彩色底片','91bcff','本线每种颜色加 3 分','含融合色，不重复','add',
        function(s)
            local colors=0
            for _,n in ipairs(s.n) do
                if n>0 then colors=colors+1 end
            end
            return colors*3
        end)
    item('macaron','马卡龙','ffabcd','两侧同色且中间异色','本线得分 ×2.5','factor',
        function(s)
            if s:same(1,3) and not s:same(1,2) and not s:same(2,3) then return 2.5 end
        end)
    item('sunmoon','日月扇','ffe580','黄橙红与绿蓝紫','交替排列加 28 分','add',
        function(s)
            local function warm(p) return s:at(p,2,3) or s:at(p,6) end
            local function cool(p) return s:at(p,1,4) or s:at(p,5) end
            if (warm(1) and cool(2) and warm(3)) or (cool(1) and warm(2) and cool(3)) then return 28 end
        end)
    item('chain','连环扣','79e1f5','相邻两枚同色','每对加 14 分','add',
        function(s) return (s:same(1,2) and 14 or 0)+(s:same(2,3) and 14 or 0) end)

    -- Modules consume only this line's original item report. A copied
    -- score never counts towards a threshold or another module's trigger.
    local gear=section('module','协作','ffbd7a','图案道具')
    gear('solo','独奏号','ffdd68','若仅一件图案道具','提供加分或倍率则复刻','echo',
        function(m)
            if #m.effects==1 then
                local e=m.effects[1]
                return e.value,'独奏·'..e.name,e.op
            end
        end)
    gear('coupler','并联管','83f2e6','图案道具同时提供','加分和倍率时 ×2','factor',
        function(m)
            if m.best==0 then return end
            for _,e in ipairs(m.effects) do
                if e.op=='factor' then return 2 end
            end
        end)
    gear('safety','应急包','ff836a','图案道具均未触发','每件所持道具加 5 分','add',
        function(m) if m.triggered==0 then return 5*m.owned end end,'道具')
    gear('boost','升压表','a1dcff','图案道具每加 12 分','倍率 +0.25，上限 ×2','factor',
        function(m)
            local sum=0
            for _,e in ipairs(m.effects) do
                if e.op=='add' then sum=sum+e.value end
            end
            if sum>=12 then return 1+math.min(4,math.floor(sum/12))*.25 end
        end)
    gear('duet','二重奏','ec9dff','至少两件同类图案道具','同时触发时得分 ×2','factor',
        function(m)
            for _,n in pairs(m.groups) do if n>=2 then return 2 end end
        end)
    gear('pilot','助推灯','ffba82','起始装备加分时 ×1.5','未加分则补 10 分','echo',
        function(m)
            if m.starterActive then return 1.5,'助推','factor' end
            return 10,'补给','add'
        end,'起始装备')
end
