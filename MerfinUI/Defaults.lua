local _, _, V = unpack(ElvUI)
local _, Private = ...

Private.resolutions = {
	FULL_HD = 'Full HD (1920-1080px)',
	QUAD_HD = 'Quad HD (2560-1440px)',
}

-- E.private.MUI
V.MUI = {
	general = {
		profileSettings = {
			media = {
				resolution = Private.Resolution,
				texture = Private.Texture,
			},
			gameMenu = {
				show = true,
			},
			actionbars = {
				showGrid = false,
				showMouseover = false,
			},
			Portrait = {
				playerPortrait = false,
				targetPortrait = false,
			},
			Pets = {
				partyPets = false,
				raidPets = false,
			},
			CastBar = {
				playerCastBar = false,
				petCastBar = false,
				targetCastBar = false,
				focusCastBar = false,
			},
			blacklist = {
				movers = false,
				actionBars = false,
			},
			nameplates = {
				style = 'Classic',
			},
		},
		layout = {
			dark = {
				color = { r = 0.1803921568627451, g = 0.1607843137254902, b = 0.1607843137254902, a = 1 },
				backdrop = { r = 0.5490196078431373, g = 0.4549019607843137, b = 0.4549019607843137, a = 1 },
				dead = { r = 1, g = 0.25098039215686, b = 0.25098039215686, a = 1 },
			},
		},
	},
	automatation = {
		deleteFill = true,
	},
}
