// The accent colors in HUD Options. Loaded by clientscheme.res and sourcescheme.res.
// Picking one runs cfg/rayshud/accent_<color>.cfg, which saves it to tf/cfg/rayshud_accent.txt.
Scheme
{
	Colors
	{
		"AccentCyan"              "72 255 255 255"
		"AccentCyanDark"          "53 152 169 255"
		"AccentCyanDim"           "53 152 169 128"
		"AccentCyanShadow"        "72 100 100 255"
		"AccentCyanCard"          "31 74 82 255"
		"AccentCyanCardDark"      "24 59 66 255"
		"AccentOrange"            "255 150 40 255"
		"AccentOrangeDark"        "158 93 24 255"
		"AccentOrangeDim"         "158 93 24 128"
		"AccentOrangeShadow"      "100 84 66 255"
		"AccentOrangeCard"        "76 48 18 255"
		"AccentOrangeCardDark"    "61 39 16 255"
		"AccentRed"               "255 70 70 255"
		"AccentRedDark"           "158 43 43 255"
		"AccentRedDim"            "158 43 43 128"
		"AccentRedShadow"         "100 71 71 255"
		"AccentRedCard"           "76 26 26 255"
		"AccentRedCardDark"       "61 22 22 255"
		"AccentGreen"             "90 255 90 255"
		"AccentGreenDark"         "55 158 55 255"
		"AccentGreenDim"          "55 158 55 128"
		"AccentGreenShadow"       "74 100 74 255"
		"AccentGreenCard"         "32 76 32 255"
		"AccentGreenCardDark"     "26 61 26 255"
		"AccentYellow"            "255 225 60 255"
		"AccentYellowDark"        "158 139 37 255"
		"AccentYellowDim"         "158 139 37 128"
		"AccentYellowShadow"      "100 96 69 255"
		"AccentYellowCard"        "76 68 24 255"
		"AccentYellowCardDark"    "61 55 20 255"
		"AccentPink"              "255 110 200 255"
		"AccentPinkDark"          "158 68 124 255"
		"AccentPinkDim"           "158 68 124 128"
		"AccentPinkShadow"        "100 77 92 255"
		"AccentPinkCard"          "76 37 62 255"
		"AccentPinkCardDark"      "61 31 50 255"
		"AccentWhite"             "242 242 242 255"
		"AccentWhiteDark"         "150 150 150 255"
		"AccentWhiteDim"          "150 150 150 128"
		"AccentWhiteShadow"       "98 98 98 255"
		"AccentWhiteCard"         "73 73 73 255"
		"AccentWhiteCardDark"     "58 58 58 255"
	}

	// The default accent, used until one is picked
	BaseSettings
	{
		"ColorCyan"				"AccentCyan"
		"ColorCyanShadow"		"AccentCyanShadow"
		"DarkCyan"				"AccentCyanDark"
		"DarkCyanDim"			"AccentCyanDim"
		"UpgradeCard"			"AccentCyanCard"		// MvM upgrade station
		"UpgradeCardDark"		"AccentCyanCardDark"
	}
}
