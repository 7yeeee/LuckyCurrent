-- Probability rolls are keyed to a run, island, turn and line. Definitions
-- receive only their own roll and the usual symbols or equipment report.
return function(section)
    local start=section('starter','起始装备','ffdc50','开局')
    start('dicecup','船长骰盅','ff956b','每线掷一颗六面骰','加成等于点数 +1','starter',
        function(m,roll)
            local p=roll(6)
            return p+1,'掷出 '..p..' 点'
        end,'每条线')
    start('sextant','观星六分仪','78eaff','每转随机指定图案','每枚加 10 分','starter',
        function(m,roll)
            local id=roll(6,'spin')
            return m.n[id]*10,'指向'..m.names[id]
        end,'本转图案')
    start('parrot','寻宝鹦鹉','89f890','每关随机选一种图案','各轮添一枚，命中 +6','starter',
        function(m,roll)
            local id=roll(6,'stage')
            return 6*m.n[id],'寻宝'..m.names[id]
        end,'转轮')

    local item=section('item','好运','ffbf53','图案')
    item('luckycat','招财猫','ffcf64','每个铃铛各掷硬币','正面加 18 分','add',
        function(s,roll)
            local n=0
            for i=1,s.n[3] do if roll(2,nil,i)==1 then n=n+1 end end
            return n*18,'正面 '..n..' 次'
        end)
    item('scratch','刮刮卡','84e3ef','三个图案各不相同','随机加 4～24 分','add',
        function(s,roll) if s.kind=='miss' then return 3+roll(21),'刮开奖励' end end)
    item('bunny','幸运兔','ffb0ce','恰好两枚相同','一半机会得分 ×2','factor',
        function(s,roll) if s.kind=='pair' and roll(2)==1 then return 2,'幸运对子' end end)
    item('gumball','扭蛋机','ff978f','每线随机指定图案','每枚加 20 分','add',
        function(s,roll)
            local id=roll(6)
            return 20*s.n[id],'抽中'..s.names[id]
        end)
    item('wheel','幸运转盘','e9a8ff','含星星时随机获得','×1.25、×1.5 或 ×2','factor',
        function(s,roll) if s.n[5]>0 then return ({1.25,1.5,2})[roll(3)],'转盘倍率' end end)
    item('jackbox','惊喜魔盒','fe7392','出现红七时','1/4 机会加 60 分','add',
        function(s,roll) if s.n[6]>0 and roll(4)==1 then return 60,'魔盒大奖' end end)

    item=section('item','花样','80edcb','图案')
    item('pepper','火辣椒','ff8056','含樱桃或红七','随机加 6～18 分','add',
        function(s,roll) if s:count(1,6)>0 then return 5+roll(13),'辣度加成' end end)
    item('bubble','泡泡糖','ff92dc','每颗水果各抽一次','加 3、6 或 12 分','add',
        function(s,roll)
            local sum=0
            for i=1,s.fruit do sum=sum+({3,6,12})[roll(3,nil,i)] end
            return sum,'水果 '..s.fruit..' 颗'
        end)
    item('mint','薄荷糖','79ffdf','中间是柠檬或钻石','随机加 8 或 24 分','add',
        function(s,roll) if s:at(2,2,4) then return roll(2)==1 and 8 or 24,'薄荷夹心' end end)
    item('puzzle','彩色拼图','a9bcff','三种不同图案时','1/3 机会得分 ×3','factor',
        function(s,roll) if s.kind=='miss' and roll(3)==1 then return 3,'拼图完成' end end)
    item('rocket','冲天火箭','ffa85e','随机看左端或右端','钻石或星星加 18 分','add',
        function(s,roll)
            local left=roll(2)==1
            if s:at(left and 1 or 3,4,5) then return 18,left and '左端命中' or '右端命中' end
        end)
    item('kaleido','万花筒','c69aff','随机抽本线一枚','每枚同款加 5 分','add',
        function(s,roll)
            local id=s.row[roll(3)]
            local other=s.fusion and s.fusion[id] or 0
            if other~=0 and s.n[other]>s.n[id] then id=other end
            return 5*s.n[id],'抽中'..s.names[id]
        end)

    local gear=section('module','轮组','79dcff','转轮')
    gear('barrel','漂流桶','ffb57c','每关向随机一轮','加两枚随机图案','reel')
    gear('spyglass','远望镜','70e0fb','每关尝试删去两格','避开自动收集图案','reel')
    gear('windmill','风车','82f7cc','末轮落单时有 1/3','机会尝试跟随首轮','reel')
    gear('shuffler','洗牌机','da96ff','前三轮各异时','一半机会尝试凑对','reel')
    gear('stamp','复刻印章','ff7c88','每关选一轮复制','其停格图案两次','reel')
    gear('horseshoe','黄金马蹄','ffe269','首三轮恰有对子','1/4 机会尝试凑三同','reel')

    gear=section('module','机运','ffc176','转次')
    gear('cannon','礼花炮','ff7e87','每关首转','随机一线得分 ×2','factor',
        function(m,roll)
            if m.spin==1 and roll(m.lines,'spin')==m.line then return 2,'首转礼花' end
        end)
    gear('sundial','日晷','ffd867','每关前 3 转中','随机一转得分 ×3','factor',
        function(m,roll) if m.spin==roll(3,'stage') then return 3,'幸运时刻' end end)
    gear('cometgear','彗星怀表','a7baff','每转有 1/5 机会','全部线得分 ×2.5','factor',
        function(m,roll) if roll(5,'spin')==1 then return 2.5,'彗星掠过' end end)
    gear('jester','魔术帽','d498ff','随机复刻本线一件','图案道具加分或倍率','echo',
        function(m,roll)
            if #m.effects>0 then
                local v=m.effects[roll(#m.effects)]
                return v.value,'复刻'..v.name,v.op
            end
        end,'图案道具')
    gear('token','双色硬币','89dcff','每转抛一次硬币','每线加 8 分或 ×1.5','echo',
        function(m,roll)
            if roll(2,'spin')==1 then return 8,'硬币正面','add' end
            return 1.5,'硬币反面','factor'
        end)
    gear('roulette','轮盘筹码','ff9274','每件已持有道具','每线随机加 1～4 分','add',
        function(m,roll)
            local n=0
            for i=1,m.owned do n=n+roll(4,nil,i) end
            return n,'抽取 '..m.owned..' 次'
        end,'道具')
end
