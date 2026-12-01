--!strict

return function(asset: Instance): Model?
	if asset:IsA("Model") then
		return asset
	elseif asset:IsA("BasePart") then
		local model = Instance.new("Model")
		model.Name = asset.Name
		asset.Parent = model
		model.PrimaryPart = asset
		return model
	end
	asset:Destroy()
	return nil
end
