-- The board roll belongs to the current drop. The catalogue only describes
-- the device, so opening the compendium cannot roll its effect.
return function(section)
    local item=section('board','奇遇','ffabbe','弹珠台')
    item('potluck','幸运锅','ffd577','每颗球登场随机获得','20%～100% 增幅','launch',nil,'出球')
    item('bullseye','飞镖靶','ff7279','每转随机选中一槽','该槽倍率 +4','pocket',nil,'随机槽')
    item('firefly','萤火瓶','ccff71','随机选 8 枚银钉','本转变成金钉','field',nil,'银钉')
    item('meteor','流星雨','85d5ff','每球首次碰撞时','随机连击 1～4 枚钉','contact',nil,'首撞')
    item('clover','四叶草','70f69b','每球落袋时有 25%','概率使本球倍率 +3','pocket',nil,'落袋')
    item('pinata','彩纸驴','ff94d3','每撞有 15% 概率','增幅 +150% 每球 1 次','contact',nil,'碰撞')

    item=section('board','轨迹','85f5ee','弹珠台')
    item('glider','滑翔翼','84e1ff','每球首次撞银钉后','随机向左或右滑翔','contact',nil,'银钉')
    item('lifering','回弹垫','ff9959','每球首落第2或4槽','从中央再落一次','pocket',nil,'第 2、4 槽')
    item('balloon','热气球','ffc270','每球首次到下半场','有 50% 概率升空','field',nil,'下半场')
    item('compassrose','风向标','b5caff','每转上半场起风','风向随机向左或右','field',nil,'上半场')
    item('sonar','脉冲器','61ffdf','每次撞到弹力鼓','连击最近的两枚钉','contact',nil,'弹力鼓')
    item('beacon','追光灯','ffda69','落袋后随机亮一槽','下颗落此槽倍率 +4','pocket',nil,'随机槽')

    item=section('board','异能','f6ce74','弹珠台')
    item('fork','分裂种子','82ffbd','每转前两颗球首撞时','分裂出半能量子球','contact',nil,'首撞')
    item('nova','星爆核心','ffde6c','每球首次碰撞时','连击最近两枚钉或鼓','contact',nil,'首撞')
    item('mirrorboard','镜面棱镜','97eaff','每球落袋时','另得对侧槽得分的 25%','pocket',nil,'落袋')
end
