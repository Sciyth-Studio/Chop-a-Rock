--!strict

local LazySound = {
	Attribute = "LazySoundId",
}

function LazySound.Resolve(sound: Sound): Sound
	local lazyId = sound:GetAttribute(LazySound.Attribute)
	if type(lazyId) == "string" and lazyId ~= "" and sound.SoundId == "" then
		sound.SoundId = lazyId
	end
	return sound
end

function LazySound.Clone(template: Sound): Sound
	return LazySound.Resolve(template:Clone())
end

return LazySound
