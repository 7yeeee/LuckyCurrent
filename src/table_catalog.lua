-- Table builds: colour, current direction and the order of real landings.
return function(section)
    local item=section('board','场控','73eddf','弹珠台')
    item('amber','纯净琥珀','ffb84a','每颗单色球首撞金钉','增幅 +100%','contact',nil,'单色球')
    item('windchime','双色风铃','ea9dff','每颗融合球首次碰撞','连击全部弹力鼓','contact',nil,'融合球')
    item('paddle','分向挡板','73f8da','下半场向两侧推球','两侧边槽倍率 +1','field',nil,'下半场')
    item('sluice','变倍闸','63c5ff','第 2、4 槽倍率 +1.5','中央槽倍率 -1','pocket',nil,'落槽')
    item('mooring','连击扣','ff9572','本转连续落入同一槽','从第 2 颗起倍率 +2','pocket',nil,'同槽')
    item('net','兜底网','b4fb75','落袋前实撞不超 8 次','本球落槽倍率 +1.5','pocket',nil,'落袋')
end
