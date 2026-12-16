-- Store language independently of game saves and playback speed. Keep IDs,
-- rolls and cached reports unchanged when switching languages mid-run.
local english=false
local file='language.txt'
local L=setmetatable({}, {__call=function(_,zh,en)
    if english then return en end
    return zh
end})

function L.en() return english end
function L.load(fs)
    english=(fs.read(file,16) or ''):match('^%s*en%s*$')~=nil
end
function L.toggle(fs)
    english=not english
    return fs.write(file,english and 'en' or 'zh')
end

local cores={
    quad={'Quad','Reels 123 and 234','Four alike: ×2 total','4 balls, lines 123/234','Match 4: ×2 Energy'},
    grid={'Grid','Score all three rows','Use adjacent symbols','9 balls, 3 rows','Each row can add more'},
    lock={'Lock','A pair holds 2 reels','for the next spin'},
    cross={'Cross','Score both diagonals','and the middle row','9 balls, middle row','and diagonals match'},
    cascade={'Cascade','Mid pair adds top row','Triple adds both rows','9 balls. Pair adds top','Triple unlocks both'},
    orbit={'Orbit','4 reels wrap around','4 lines of 3 in a row','4 balls, 4 lines','Wrap around to match'},
    standard={'Standard','3 reels, one row','Score the middle line','3 balls per spin','Pair +1, triple +2'}
}
local function entry(info)
    return cores[info.id] or assert(require('src.english_cards')[info.id],tostring(info.id))
end
function L.name(info)
    if english then return entry(info)[1] end
    return info.name
end
function L.description(game,info,i)
    local e=entry(info)
    return game.marble and e[i+3] or e[i+1]
end

local groups={
    ['起始装备']='Starter',['图案']='Icon',['组合']='Set',['甜点']='Treat',['珍宝']='Gem',
    ['方位']='Spot',['街机']='Play',['好运']='Luck',['花样']='Mix',['色谱']='Hue',
    ['节奏']='Tempo',['改装']='Mods',['联动']='Links',['弹珠']='Balls',['机关']='Table',
    ['场控']='Field',['轮组']='Reels',['机运']='Chance',['协作']='Team',
    ['奇遇']='Wild',['轨迹']='Path',['异能']='Power'
}
function L.group(group)
    local name=type(group)=='table' and group.name or group
    if english then return (assert(groups[name],name)) end
    return name
end
local islands={'Cherry St','Lemon Park','Bell Tower','Gem City','Star Hall','Red 7 Club'}
function L.island(stage)
    if english then return islands[stage] end
    return require('src.voyage').islands[stage]
end
local lines={['上行']='Top',['中行']='Mid',['下行']='Low',['左']='Left',['右']='Right',['下斜']='Down',['上斜']='Up'}
function L.line(label)
    return english and lines[label] or label
end
local balls={'Cherry','Lemon','Bell','Diamond','Star','Red 7'}
local colors={'Green','Yellow','Orange','Blue','Purple','Red'}
local rules={'Hits 1–3 +10%','More bounce','Bumpers +60%','Edge bins ×2.5','Gold pegs +40%','Center bin ×5'}
function L.ball(i)
    return english and balls[i] or require('src.marbles').types[i].name
end
function L.color(i)
    return english and colors[i] or require('src.fusion').colors[i]
end
function L.rule(i)
    return english and rules[i] or require('src.marbles').types[i].rule
end

-- Notes are stored in the original scoring records. Translate only at draw
-- time, including the referenced item in copy effects and random ball rolls.
local notes={
    ['刮开奖励']='Scratch bonus',['幸运对子']='Lucky pair',['转盘倍率']='Wheel',
    ['魔盒大奖']='Jackpot',['辣度加成']='Spice',['薄荷夹心']='Mint filling',
    ['拼图完成']='Puzzle solved',['左端命中']='Left hit',['右端命中']='Right hit',
    ['首转礼花']='Fireworks',['幸运时刻']='Lucky spin',['彗星掠过']='Comet',
    ['硬币正面']='Heads',['硬币反面']='Tails',['助推']='Boost',['补给']='Supplies'
}
local function ballNames(text)
    for i,b in ipairs(require('src.marbles').types) do
        text=text:gsub(b.name,balls[i])
    end
    return text
end
local byName
function L.note(text)
    if not english or not text then return text end
    if notes[text] then return notes[text] end
    local copied=text:match('^复刻(.+)') or text:match('^独奏·(.+)')
    if copied then
        if not byName then
            byName={}
            for _,v in pairs(require('src.catalog').info) do byName[v.name]=v end
        end
        return (text:find('^复刻') and 'Copy ' or 'Solo ')..L.name(byName[copied])
    end
    return ballNames(text:gsub('^掷出 (%d+) 点','Roll %1'):gsub('^正面 (%d+) 次','Heads ×%1')
        :gsub('^抽取 (%d+) 次','Draws ×%1'):gsub('^水果 (%d+) 颗','Fruit ×%1')
        :gsub('^指向','Target '):gsub('^点名','Parrot '):gsub('^抽中','Pick ')
        :gsub('^鹦鹉 · ','Parrot · '):gsub('^第(%d+)轮 ','Reel %1 '))
end
function L.autoNote(u) return L.note(u.autoNote) end
function L.modNote(u,id) return L.note(u.modNotes and u.modNotes[id]) end
function L.notice(result) return require('src.relics').notice(result) end
return L
