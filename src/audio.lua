-- All effects are synthesized once. The local noise generator never advances
-- the game's random stream, even when an audio device is unavailable.
local Audio = {}
Audio.__index = Audio

local RATE, TAU = 24000, math.pi * 2
local sin, exp, floor, min = math.sin, math.exp, math.floor, math.min

local function render(compose)
    local samples, length, seed = {}, 0, 5731
    -- Decay is in seconds. Bend adds a short pitch glide to the attack.
    local function layer(offset, hz, gain, decay, bend, grit)
        local start = floor(offset * RATE)
        local count = math.ceil(decay * 6 * RATE)
        length = math.max(length, start + count)
        local noise = 0
        for i = 0, count - 1 do
            local t = i / RATE
            local wave = sin(TAU * t * (hz + (bend or 0) / (1 + 100 * t)))
            if grit then
                seed = (seed * 16807) % 2147483647
                noise = 0.6 * noise + 0.4 * (seed / 1073741824 - 1)
                wave = wave + noise * grit
            end
            local env = min(1, i / 28, (count - i) / 48) * exp(-t / decay)
            local k = start + i
            samples[k] = (samples[k] or 0) + gain * wave * env
        end
    end

    compose(layer)
    local data = love.sound.newSoundData(length, RATE, 16, 1)
    for i = 0, length - 1 do
        data:setSample(i, samples[i] or 0)
    end
    return love.audio.newSource(data, "static")
end

-- A rounded chip tone with a slightly inharmonic coin-like overtone.
local function chime(layer, time, hz, gain, decay)
    layer(time, hz, gain, decay, 7)
    layer(time, hz * 2.013, gain * 0.30, decay * 0.51)
    layer(time, hz * 3.107, gain * 0.09, 0.021)
end

local function arpeggio(notes, step)
    return render(function(layer)
        for i, hz in ipairs(notes) do
            local t = (i - 1) * step
            chime(layer, t, hz, 0.157, i == #notes and 0.15 or 0.065)
            layer(t, hz / 2, 0.062, 0.048)
        end
    end)
end

local function buildBank()
    local bank = {}
    bank.click = render(function(layer)
        layer(0, 540, 0.12, 0.016, 260, 0.45)
        layer(0.009, 352, 0.079, 0.017)
    end)
    bank.start = render(function(layer)
        layer(0, 101, 0.21, 0.051, 131, 0.53)
        layer(0.037, 244, 0.12, 0.028, 80, 1.05)
        layer(0.061, 170, 0.078, 0.087, -105, 0.62)
        chime(layer, 0.069, 392, 0.094, 0.053)
    end)
    bank.tick = render(function(layer)
        layer(0, 408, 0.068, 0.009, 285, 1.4)
        layer(0.002, 189, 0.049, 0.010)
    end)
    -- Short, quiet impacts leave headroom when several marbles are in play.
    bank.launch = render(function(layer)
        layer(0, 136, 0.146, 0.026, 208, 0.78)
        layer(0.012, 374, 0.098, 0.061, -292, 0.42)
        layer(0.048, 568, 0.049, 0.047, -285)
    end)
    bank.ping = render(function(layer)
        layer(0, 698, 0.061, 0.013, 77, 0.53)
        layer(0, 352, 0.041, 0.010, 63)
        layer(0.002, 1394, 0.012, 0.008)
    end)
    bank.chime = render(function(layer)
        chime(layer, 0, 784, 0.083, 0.035)
        chime(layer, 0.026, 1046.5, 0.048, 0.032)
    end)
    bank.bounce = render(function(layer)
        layer(0, 136, 0.138, 0.033, 340, 0.19)
        layer(0.006, 267, 0.063, 0.039, 406)
        layer(0.025, 392, 0.037, 0.027, -163)
    end)
    bank.portal = render(function(layer)
        layer(0, 294, 0.089, 0.049, 520, 0.22)
        layer(0.054, 659, 0.070, 0.070, -416)
    end)
    bank.pump = render(function(layer)
        layer(0, 164, 0.099, 0.039, -94, 0.66)
        chime(layer, 0.033, 392, 0.076, 0.043)
        chime(layer, 0.083, 784, 0.064, 0.054)
    end)
    bank.arc = render(function(layer)
        for i = 0, 2 do
            layer(i*0.025, 392+196*i, 0.063, 0.019, 790, 1.1)
        end
        chime(layer, 0.07, 1174.66, 0.053, 0.041)
    end)
    bank.pocket = render(function(layer)
        layer(0, 106, 0.119, 0.031, 214, 0.76)
        layer(0.029, 162, 0.069, 0.021, 83, 0.57)
        chime(layer, 0.012, 523.25, 0.084, 0.029)
        chime(layer, 0.062, 392, 0.075, 0.042)
    end)
    -- Two-step latch: a downward snap to engage, a springy rise to release.
    bank.lock = render(function(layer)
        layer(0, 748, 0.092, 0.011, 187, 0.61)
        layer(0.035, 162, 0.17, 0.026, 145, 0.90)
        chime(layer, 0.038, 392, 0.082, 0.038)
    end)
    bank.unlock = render(function(layer)
        layer(0, 190, 0.119, 0.019, 120, 0.70)
        layer(0.03, 530, 0.082, 0.016, -208, 0.34)
        chime(layer, 0.043, 659.25, 0.099, 0.043)
    end)
    for i, hz in ipairs({392, 494, 587.33, 784}) do
        bank["stop" .. i] = render(function(layer)
            layer(0, 107, 0.20, 0.033, 126, 0.89)
            layer(0.023, 221, 0.095, 0.019, 73, 0.91)
            chime(layer, 0.009, hz, 0.115, 0.068)
        end)
    end
    bank.win = arpeggio({523.25, 659.25, 784, 1046.5}, 0.077)
    bank.jackpot = arpeggio({392, 523.25, 659.25, 784, 659.25, 784, 1046.5, 1174.66, 1568}, 0.086)
    bank.reset = arpeggio({392, 523.25}, 0.094)
    bank.lose = render(function(layer)
        layer(0, 261.63, 0.096, 0.046, 23)
        layer(0.084, 196, 0.128, 0.083, 16)
    end)
    bank.denied = render(function(layer)
        layer(0, 185, 0.11, 0.036, 36, 0.33)
        layer(0.068, 165, 0.11, 0.037, 31, 0.33)
    end)
    return bank
end

function Audio.new()
    local self = setmetatable({muted = false, tickDelay = 0}, Audio)
    if love and love.sound and love.audio then
        local ok, bank = pcall(buildBank)
        if ok then self.bank = bank end
    end
    return self
end

function Audio:setMuted(muted)
    self.muted = muted
    if muted and self.bank then
        for _, source in pairs(self.bank) do source:stop() end
    end
end

function Audio:update(dt)
    self.tickDelay = math.max(0, self.tickDelay - dt)
end

function Audio:play(name, index)
    if self.muted or not self.bank then return end
    if name == "stop" then name = "stop" .. (index or 1) end
    local source = self.bank[name]
    if not source then return end
    if name == "tick" then
        if self.tickDelay > 0 then return end
        self.tickDelay = 0.04
    elseif name == "start" or name == "reset" then
        self.bank.win:stop()
        self.bank.jackpot:stop()
        self.bank.lose:stop()
    end
    source:stop()
    source:play()
end

return Audio
