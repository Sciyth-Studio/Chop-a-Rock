--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local EnemyConfig = require(ReplicatedStorage.Config.EnemyConfig)
local Trove = require(ReplicatedStorage.Packages.Trove)
local Audio = require(script.Parent.Audio)

local SleepMusic = {}

local trove = Trove.new()
local sound: Sound? = nil
local equalizer: EqualizerSoundEffect? = nil
local fullVolume = 0
local isTense: boolean? = nil

local function stop()
	if sound then
		sound = nil
		equalizer = nil
		isTense = nil
		trove:Clean()
	end
end

local function setTense(tense: boolean)
	local current = sound
	if not current or isTense == tense then
		return
	end
	isTense = tense
	local settings = EnemyConfig.SleepMusic
	local info = TweenInfo.new(settings.TweenSeconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	TweenService:Create(current, info, {
		Volume = if tense then fullVolume else fullVolume * settings.VolumeShare,
		PlaybackSpeed = if tense then 1 else settings.Speed,
	}):Play()
	if equalizer then
		TweenService:Create(equalizer, info, {
			HighGain = if tense then 0 else settings.HighGain,
			MidGain = if tense then 0 else settings.MidGain,
		}):Play()
	end
end

local function start(musicController: any)
	local settings = EnemyConfig.SleepMusic
	local started, volume = Audio.StartMusic(trove, musicController, settings.VolumeShare)
	if not started then
		return
	end
	sound = started
	fullVolume = volume
	started.Name = "GuardianSleepMusic"
	started.PlaybackSpeed = settings.Speed
	local effect = Instance.new("EqualizerSoundEffect")
	effect.Name = "SleepCalm"
	effect.HighGain = settings.HighGain
	effect.MidGain = settings.MidGain
	effect.LowGain = 0
	effect.Parent = started
	equalizer = effect
	isTense = false
end

function SleepMusic.Update(isSleeping: boolean, left: number, musicController: any)
	if not isSleeping then
		stop()
		return
	end
	if not sound then
		start(musicController)
	end
	setTense(left <= EnemyConfig.SleepMusic.TenseSeconds)
end

function SleepMusic.Stop()
	stop()
end

return SleepMusic
