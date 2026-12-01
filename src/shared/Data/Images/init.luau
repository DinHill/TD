--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	All UI images of the game, by name. Every ModuleScript under this one (folders allowed) returns
	`Name = assetId` (number); they are merged here into `Name = "rbxassetid://..."`.

		local Images = require(ReplicatedStorage.Shared.Data.Images)
		Image = Images.Example

	The Preloader preloads every image listed here.
]=]

local images: { [string]: string } = {}

for _, module in script:GetDescendants() do
	if not module:IsA("ModuleScript") then
		continue
	end

	local ok, result = pcall(require, module)
	if not ok or type(result) ~= "table" then
		warn(`[Images] Could not load {module:GetFullName()}:`, result)
		continue
	end

	for name, id in result do
		if images[name] then
			warn(`[Images] Duplicate image name "{name}" in {module:GetFullName()}`)
		end
		-- An id of 0 means "not uploaded yet": leave the image empty instead of loading a bad id
		images[name] = if type(id) == "number" and id > 0 then `rbxassetid://{id}` else ""
	end
end

return table.freeze(images)
