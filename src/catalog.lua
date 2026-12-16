-- One entry per object. The resolver supplies a symbol-only view to items
-- and a turn/loadout view to dock equipment. New rows also populate the book.
local C={info={},groups={},gear={},list={},modules={},board={}}
local allowed={
    starter={starter=true},
    item={wild=true,add=true,factor=true},
    board={launch=true,wall=true,field=true,contact=true,pocket=true},
    module={setup=true,add=true,factor=true,reel=true,echo=true},
}
local function section(kind,name,color,target)
    local number=#C.groups+1
    local group={name=name,color=color,kind=kind,ids={}}
    if kind~='starter' then C.groups[number]=group end
    local pool=({starter=C.gear,item=C.list,module=C.modules,board=C.board})[kind]
    return function(id,title,tint,first,second,op,fn,override)
        assert(not C.info[id] and allowed[kind][op],id)
        assert(kind=='board' or op=='reel' or type(fn)=='function' or (op=='setup' and type(fn)=='table'),id)
        local def={id=id,name=title,color=tint,kind=kind,lines={first,second},op=op,effect=fn}
        def.target=override or target or name
        if kind~='starter' then def.group=number end
        C.info[id]=def
        group.ids[#group.ids+1]=id
        pool[#pool+1]=id
    end
end

-- Starter rules own their base scoring and the starting turn budget.
local start=section('starter','起始装备','ffdc50','基础分')
start('sail','黄金双轮','ffd060','两枚相同加 6 分','三枚相同加 12 分','starter',
    function(m) return m.kind=='pair' and 6 or m.kind=='triple' and 12 or 0 end)
start('helm','精密转盘','65eddf','每关多改造 1 格','每线加 4 分','starter',
    function(m) return m.used>0 and 4 or 0 end,'改造')
C.info.helm.setup={edits=1}
start('diver','三色镜','e7a3ff','三个图案各不相同','加 10 分','starter',
    function(m) return m.kind=='miss' and 10 or 0 end)

-- s.n counts each identity. Use :count for a union and :both for two
-- distinct positions. s.kind includes any wildcard substitution.
local item=section('item','图案','ffbb77')
item('cherry','樱桃果酱','ff8079','每出现一颗樱桃','加 8 分','add',function(s) return 8*s.n[1] end)
item('citrus','柠檬汽水','f4ed72','每颗樱桃或柠檬','加 4 分','add',function(s) return 4*s.fruit end)
item('bell','回声铃','ffbb5b','每出现一个铃铛','加 7 分','add',function(s) return 7*s.n[3] end)
item('prism','水晶棱镜','67e9ff','只要有钻石','本线得分 ×1.5','factor',function(s) return s.n[4]>0 and 1.5 end)
item('seven','红七筹码','ff747e','每出现一个红七','加 9 分','add',function(s) return 9*s.n[6] end)
item('lemon','糖渍柠檬','fae875','有柠檬时','每颗水果加 6 分','add',function(s) return s.n[2]>0 and 6*s.fruit end)

item=section('item','组合','86eccc')
item('mask','星辰面具','e2a4ff','星星百搭','取最高基础分','wild',function(s) return s.n[5]>0 and 5 end)
item('scrap','回收桶','83e2ac','三个图案各不相同','加 12 分','add',function(s) return s.kind=='miss' and 12 end)
item('anchor','对子夹','99caff','恰好两个图案相同','加 9 分','add',function(s) return s.kind=='pair' and 9 end)
item('mirror','对称魔镜','78defa','左右两侧同色','加 13 分','add',function(s) return s:same(1,3) and 13 end)
item('crown','三连王冠','ffd760','三枚相同','本线得分 ×1.5','factor',function(s) return s.kind=='triple' and 1.5 end)
item('rainbow','雨后彩虹','ff9aba','三个图案各不相同','本线得分 ×2.5','factor',function(s) return s.kind=='miss' and 2.5 end)

item=section('item','甜点','ff99ae','图案')
item('ruby','红莓糖','ff787b','每颗樱桃或红七','加 5 分','add',function(s) return 5*s:count(1,6) end)
item('lime','青柠片','cbeb66','每出现一颗柠檬','加 9 分','add',function(s) return 9*s.n[2] end)
item('cone','双味甜筒','ffc5af','樱桃与柠檬同现','加 24 分','add',function(s) return s:both(1,2) and 24 end)
item('pie','樱桃派','ff9e75','至少两颗樱桃','本线得分 ×2','factor',function(s) return s.n[1]>=2 and 2 end)
item('juice','鲜榨果汁','ffdb67','出现樱桃或柠檬','本线得分 ×1.25','factor',function(s) return s.fruit>0 and 1.25 end)
item('cookie','果仁饼干','ffbd83','中间是樱桃或柠檬','加 14 分','add',function(s) return s:at(2,1,2) and 14 end)

item=section('item','珍宝','b4b1ff','图案')
item('nebula','星云石','dbabff','每出现一颗星星','加 9 分','add',function(s) return 9*s.n[5] end)
item('comet','流星碎片','89ecff','星星与钻石同现','加 24 分','add',function(s) return s:both(5,4) and 24 end)
item('tiara','蓝钻头冠','7fdcff','至少两颗钻石','本线得分 ×2','factor',function(s) return s.n[4]>=2 and 2 end)
item('ring','冰蓝钻戒','c1efff','每出现一颗钻石','加 8 分','add',function(s) return 8*s.n[4] end)
item('twin','双响铃','ffce5b','至少两个铃铛','加 32 分','add',function(s) return s.n[3]>=2 and 32 end)
item('jackpot','霓虹红七','ff8974','出现红七','本线得分 ×1.5','factor',function(s) return s.n[6]>0 and 1.5 end)

item=section('item','方位','76deff')
item('buoy','红白筹码','ff967f','左侧是铃铛或钻石','加 14 分','add',function(s) return s:at(1,3,4) and 14 end)
item('flag','信号旗','ff8874','右侧是红七或星星','加 14 分','add',function(s) return s:at(3,5,6) and 14 end)
item('crab','抓奖钳','ff7e66','中间与任一侧相同','加 12 分','add',function(s) return (s:same(2,1) or s:same(2,3)) and 12 end)
item('shell','回音喇叭','ddadff','左右两侧的铃铛','每枚加 12 分','add',function(s) return 12*(s.n[3]-(s:at(2,3) and 1 or 0)) end)
item('coral','黄金弹簧','ffab97','中间是红七或钻石','本线得分 ×1.5','factor',function(s) return s:at(2,6,4) and 1.5 end)
item('fish','幸运锦鲤','ffc27a','左侧是水果或星星','加 9 分','add',function(s) return (s:at(1,1,2) or s:at(1,5)) and 9 end)

item=section('item','街机','ff86b9','图案')
item('joystick','电玩摇杆','ff879b','左边两枚图案相同','本线得分 ×2','factor',function(s) return s:same(1,2) and 2 end)
item('ticket','金奖券','ffda57','中间是红七','加 24 分','add',function(s) return s:at(2,6) and 24 end)
item('soda','气泡汽水','74edf4','有铃铛时','每颗水果加 12 分','add',function(s) return s.n[3]>0 and 12*s.fruit end)
item('headset','霓虹耳机','ed9bff','左右两端都是水果','本线得分 ×2','factor',function(s) return s:at(1,1,2) and s:at(3,1,2) and 2 end)
item('cartridge','经典卡带','96caff','红七与星星合计','至少 2 枚加 25 分','add',function(s) return s:count(6,5)>=2 and 25 end)
item('ufo','飞碟','79f9bb','本线没有水果','加 14 分','add',function(s) return s.fruit==0 and 14 end)

-- Dock equipment can change the action budget or consume the aggregate
-- item report. No module sees another module's derived score.
local equip=section('module','节奏','dab3ff','转次')
equip('compass','开场罗盘','95efdd','每关前 2 转','得分 ×2','factor',function(m) return m.spin<=2 and 2 end)
equip('engine','过载引擎','ff9e72','每关最后一转','得分 ×3','factor',function(m) return m.spin==m.limit and 3 end)
equip('clock','黄铜怀表','ffd588','每关第 2、4、6 转','加 9 分','add',function(m) return m.spin%2==0 and 9 end)
equip('battery','蓄电池','a0e974','每关首转加 2 分','之后每转多加 2 分','add',function(m) return m.spin*2 end)
equip('moon','新月吊坠','c9c2ff','每关最后 3 转','得分 ×1.5','factor',function(m) return m.spin>m.limit-3 and 1.5 end)
equip('dice','幸运骰子','ff98ad','每关第 3、6 转','加 16 分','add',function(m) return m.spin%3==0 and 16 end)

equip=section('module','改装','74caff','改造')
equip('hourglass','时光沙漏','ffdf79','每关多 1 次旋转','共可旋转 7 次','setup',{spins=1},'转次')
equip('magnet','强力磁铁','72bbff','每关自动改造时','额外改造 2 格','setup',{edits=2})
equip('stardust','星砂瓶','edbbff','每出现一颗星星','加 6 分','add',function(m) return m.stars*6 end,'星星')
equip('gloves','巧手套','ff9192','转轮自动改造后','得分 ×1.5','factor',function(m) return m.used>0 and 1.5 end)
equip('wrench','棘轮扳手','a2d8ff','本关每改造 1 次','加 10 分','add',function(m) return m.used*10 end)
equip('chart','红七蓝图','97f0c7','每关额外插入','一枚红七','setup',{redSevens=1},'转轮')

equip=section('module','联动','ffcd6d','道具')
equip('gearbox','联动齿轮','fff08e','起始装备效果翻倍','含转盘的额外改造','setup',{starterBoost=1},'装备')
equip('lens','聚光镜','89e8ff','单件道具最高加分','再加一次，不含倍率','add',function(m) return m.best end)
equip('coil','共鸣线圈','e49aff','每触发一件图案道具','本转加 5 分','add',function(m) return 5*m.triggered end)
equip('forge','余热熔炉','ff8d5b','未触发的图案道具','本转加 3 分','add',function(m) return 3*(m.itemCount-m.triggered) end)
equip('pearl','珍珠','ffcee9','每件已持有道具','每线加 2 分','add',function(m) return m.owned*2 end)
equip('chest','百宝箱','ffbe77','持有道具每有一类','每线加 2 分','add',function(m) return m.distinct*2 end)
-- Board items share inventory slots with symbol items. Their hooks run
-- on the fixed simulation clock, never in a payline.
local device=section('board','弹珠','69f3e3','弹珠台')
device('portal','折跃门','9a9aff','每球首次碰侧墙','传送到对侧顶部','wall',nil,'侧墙')
device('pump','回送泵','58eeed','每球首落第2或4槽','保留增幅再落一次','pocket',nil,'第 2、4 槽')
device('gild','点金锤','ffce4a','银钉被撞后变金钉','持续到本关结束','contact',nil,'银钉')
device('tide','聚心磁场','70caff','球台下半部的磁场','将球吸向中央槽','field',nil,'下半场')
device('arc','电弧线圈','e6a0ff','每球首次撞金钉','连击全部弹力鼓','contact',nil,'金钉')
device('relay','接力灯','ff9274','落袋后邻槽倍率 +1','本转最多各加 3','pocket',nil,'相邻槽')

device=section('board','机关','ffbb76','弹珠台')
device('split','双生弹仓','84edf8','每转复制首颗弹珠','属性与能量相同','launch',nil,'出球')
device('spring','弹簧靴','82f2a5','每球首次撞弹力鼓','强力向上反弹','contact',nil,'弹力鼓')
device('flare','烟花筒','ff8d94','每球第 6 撞 +100%','不计电弧连击','contact',nil,'碰撞')
device('frost','冰晶钉','96deff','每次撞到银钉','额外增幅 +10%','contact',nil,'银钉')
device('lantern','头奖灯','ffca59','首球出球点正下方','该槽本转倍率 +2','pocket',nil,'落点槽')
device('rainbowrail','彩虹桥','f7a1e8','每转每槽首次落球','后续球全槽倍率 +0.5','pocket',nil,'全部槽')
require('src.chance_catalog')(section)
require('src.surprise_board')(section)
require('src.strategy_catalog')(section)
require('src.table_catalog')(section)
return C
