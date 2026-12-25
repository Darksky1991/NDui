local source = assert(arg[1], "pass the path to AddOns/Others.lua")

unpack = table.unpack

local Skins = {}
local reskinned = {}
local arrows = {}
local icons = {}

local function frame()
	return {
		ClearAllPoints = function() end,
		SetPoint = function() end,
	}
end

local B = {
	GetModule = function()
		return Skins
	end,
	Reskin = function(button)
		assert(button, "Reskin received a nil frame")
		reskinned[button] = true
	end,
	ReskinArrow = function(button)
		assert(button, "ReskinArrow received a nil frame")
		arrows[button] = true
	end,
	ReskinCheck = function(button)
		assert(button, "ReskinCheck received a nil frame")
	end,
	ReskinIcon = function(icon)
		assert(icon, "ReskinIcon received a nil texture")
		icons[icon] = true
	end,
}

local ns = {B, {AddOns = {IsAddOnLoaded = function() return true end}}, {}, {r = 1, g = 1, b = 1}}

C_AddOns = {IsAddOnLoaded = function() return true end}
PostalSelectOpenButton = frame()
PostalSelectReturnButton = frame()
PostalOpenAllButton = frame()
PostalForwardButton = nil
Postal_ModuleMenuButton = frame()
Postal_OpenAllMenuButton = frame()
MailFrame = {CloseButton = frame()}

assert(loadfile(source))("NDui", ns)

local ok, err = pcall(Skins.PostalSkin, Skins)
assert(ok, "Postal skin must tolerate an unavailable forward button: "..tostring(err))
assert(reskinned[PostalOpenAllButton], "Postal skin must still reskin available buttons")

PostalSelectOpenButton = nil
PostalSelectReturnButton = nil
reskinned = {}
Skins:PostalSkin()
assert(reskinned[PostalOpenAllButton], "Postal skin must work with Select disabled")

PostalSelectOpenButton = frame()
PostalSelectReturnButton = frame()
PostalOpenAllButton = nil
Postal_OpenAllMenuButton = nil
arrows = {}
Skins:PostalSkin()
assert(reskinned[PostalSelectOpenButton], "Postal skin must work with OpenAll disabled")
assert(arrows[Postal_ModuleMenuButton], "Postal skin must still style the main menu")

local function texture(layer)
	return {
		IsObjectType = function(_, kind) return kind == "Texture" end,
		GetDrawLayer = function() return layer end,
		SetAlpha = function(self, alpha) self.alpha = alpha end,
		SetColorTexture = function(self, _, _, _, alpha) self.alpha = alpha end,
	}
end

local icon, border, pushed, hover = texture("ARTWORK"), texture("BACKGROUND"), texture("ARTWORK"), texture("HIGHLIGHT")
Postal_QuickAttachButton1 = {
	GetNormalTexture = function() return nil end,
	GetPushedTexture = function() return pushed end,
	GetHighlightTexture = function() return hover end,
	GetRegions = function() return border, icon, hover, pushed end,
}

local legacyIcon, legacyNormal, legacyPushed = texture("ARTWORK"), texture("ARTWORK"), texture("ARTWORK")
Postal_QuickAttachButton2 = {
	icon = legacyIcon,
	GetNormalTexture = function() return legacyNormal end,
	GetPushedTexture = function() return legacyPushed end,
	GetHighlightTexture = function() return nil end,
}

Skins:PostalSkin()
assert(icons[icon] and not icons[pushed], "QuickAttach must reskin the item icon")
assert(pushed.alpha == nil and hover.alpha == .25, "QuickAttach must retain hover and press feedback")
assert(icons[legacyIcon] and legacyNormal.alpha == 0 and legacyPushed.alpha == 0, "QuickAttach must still style legacy texture slots")

print("PASS: Postal optional controls and QuickAttach textures")
