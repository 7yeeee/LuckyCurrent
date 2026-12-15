-- Run from the project root with Lua 5.1+ or LuaJIT: lua tests/game_spec.lua
local Game = require("src.game")

local function same(actual, expected)
    assert(#actual == #expected)
    for i, v in ipairs(expected) do
        assert(actual[i] == v, "mismatch at index " .. i)
    end
end

same(Game.bets, {1, 2, 5, 10, 20})
same(Game.payouts, {5, 7, 10, 15, 20, 30})

-- Check all ordered outcomes, including a pair on the two outer reels.
local losses, pairsWon, triples, sum = 0, 0, 0, 0
for a = 1, 6 do
    for b = 1, 6 do
        for c = 1, 6 do
            local row = {a, b, c}
            local counts = {}
            for _, v in ipairs(row) do counts[v] = (counts[v] or 0) + 1 end
            local multiplier, mask = Game.evaluate(row)
            same(mask, {counts[a] > 1, counts[b] > 1, counts[c] > 1})
            if counts[a] == 3 then
                assert(multiplier == Game.payouts[a])
                triples = triples + 1
            elseif counts[a] == 2 or counts[b] == 2 then
                assert(multiplier == 2)
                pairsWon = pairsWon + 1
            else
                assert(multiplier == 0)
                losses = losses + 1
            end
            sum = sum + multiplier
        end
    end
end
assert(losses == 120 and pairsWon == 90 and triples == 6 and sum == 267)

local function cycle(values)
    local i = 0
    return function(n)
        assert(n == 6)
        i = i % #values + 1
        return values[i]
    end
end

local game = Game.new(cycle({6, 6, 6, 5, 2, 5, 1, 2, 3}))
assert(game.balance == 100 and game.bet == 5 and game.round == 0)
assert(game:canSpin() and not game:finish())
same(game.symbols, {1, 6, 4})
assert(game:changeBet(-2) and game.bet == 1 and not game:changeBet(-1))
assert(game:changeBet(4) and game.bet == 20 and not game:changeBet(1))
assert(not game:changeBet(0))
local result = game:spin()
same(result, {6, 6, 6})
result[1] = 1
same(game.symbols, {1, 6, 4})
assert(game.spinning and game.round == 1 and game.balance == 80)
assert(not game:canSpin() and game:spin() == nil)
assert(not game:changeBet(-1) and not game:reset())
assert(game:finish() and not game:finish())
same(game.symbols, {6, 6, 6})
assert(game.lastBet == 20 and game.lastMultiplier == 30 and game.lastWin == 600)
assert(game.balance == 680 and game.round == 1)
assert(game:changeBet(-2) and game.bet == 5)
same(game:spin(), {5, 2, 5})
assert(game.lastWin == 0 and game.balance == 675)
assert(game:finish() and game.lastWin == 10 and game.balance == 685)
assert(game:spin() and game:finish() and game.lastWin == 0 and game.balance == 680)
assert(game:reset() and game.balance == 100 and game.bet == 5 and game.round == 0)
same(game.symbols, {1, 6, 4})

-- The last affordable spin can still win. A loss can skip several bet levels.
local low = Game.new(cycle({1, 2, 3}))
assert(low:changeBet(2))
low.balance = 23
assert(low:spin() and low:finish() and low.lastBet == 20 and low.bet == 2)
assert(low.balance == 3 and not low:changeBet(1))
assert(low:spin() and low:finish() and low.balance == 1 and low.bet == 1)
assert(low:spin() and low:finish() and low.balance == 0)
assert(not low:canSpin() and not low:changeBet(1) and low:spin() == nil)
assert(low:reset() and low:canSpin())
local saved = Game.new(cycle({1, 1, 2}))
saved.balance = 5
assert(saved:spin() and saved.balance == 0 and saved.spinning)
assert(saved:finish() and saved.bet == 5 and saved.balance == 10)
print("OK: 216 outcomes, stake limits, spin locking, settlement and reset")
