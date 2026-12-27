"resource/ui/classtipsitem.res"
{
	"ClassTipsItemPanel"
	{
		"ControlName"		"CTFClassTipsItemPanel"
		"fieldName"			"ClassTipsItemPanel"
		"xpos"				"0"
		"ypos"				"0"
		"wide"				"160"
		"tall"				"28"
		"autoResize"		"0"
		"pinCorner"			"1"
		"visible"			"1"
		"enabled"			"1"
		"bgcolor_override"	"0 0 0 0"
		"textAlignment"		"north-west"

		"TipIcon"
		{
			"ControlName"	"ImagePanel"
			"fieldName"		"TipIcon"
			"xpos"			"0"
			"ypos"			"6"
			"wide"			"16"
			"tall"			"16"
			"visible"		"1"
			"enabled"		"1"
			"scaleimage"	"1"
		}

		// Keep this a fixed width. If it resizes, the game measures the text at the old
		// width, centers it too high and cuts the top off.
		"TipLabel"
		{
			"ControlName"	"CExLabel"
			"fieldName"		"TipLabel"
			"xpos"			"25"
			"ypos"			"0"
			"wide"			"225"
			"tall"			"28"
			"visible"		"1"
			"enabled"		"1"
			"wrap"			"1"
			"font"			"HudFontSmallest"
			"fgcolor"		"TanLight"
			"autoResize"	"0"
			"pinCorner"		"0"
			"textAlignment"	"west"
		}
	}
}
