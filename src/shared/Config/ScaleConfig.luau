--!strict

export type ScaleSettings = {
	ScaleName: string,
	ReferenceWidthPixels: number,
	ReferenceHeightPixels: number,
	ScalePositionAttribute: string,
	MultiplierAttribute: string,
	MinScaleAttribute: string,
}

local ScaleConfig: ScaleSettings = {
	ScaleName = "ScreenScale",
	ReferenceWidthPixels = 1920,
	ReferenceHeightPixels = 1080,
	ScalePositionAttribute = "ScalePosition",
	MultiplierAttribute = "ScaleMultiplier",
	-- A UIScale with this attribute never drops below it, so text stays readable on phones.
	MinScaleAttribute = "MinScale",
}

return table.freeze(ScaleConfig)
