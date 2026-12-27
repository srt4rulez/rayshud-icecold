"resource/ui/classtipslist.res"
{
	"ClassTipsListPanel"
	{
		"ControlName"		"PanelListPanel"
		"fieldName"			"ClassTipsListPanel"
		"xpos"				"0"
		"ypos"				"0"
		"wide"				"284"
		"tall"				"134"
		"autoResize"		"3"
		"pinCorner"			"0"
		"visible"			"1"
		"enabled"			"1"
		"bgcolor_override"	"0 0 0 0"

		// The game makes these five itself, but can leave the scrollbar without a
		// position until you've looked at a few classes. Setting it here fixes that.
		"PanelListPanelVScroll"
		{
			"visible"		"1"
			"enabled"		"1"
		}

		"UpArrow"
		{
			"xpos"			"9999"
			"visible"		"0"
		}

		"DownArrow"
		{
			"xpos"			"9999"
			"visible"		"0"
		}

		"Line"
		{
			"xpos"			"276"
			"ypos"			"19"
			"zpos"			"10"
			"wide"			"3"
			"tall"			"96"
			"visible"		"0"
			"enabled"		"1"
			"scaleImage"	"1"
			"image"			"replay/thumbnails/transparent"
			"fillcolor"		"255 255 255 20"
		}

		"Box"
		{
			"xpos"			"276"
			"ypos"			"19"
			"zpos"			"11"
			"wide"			"3"
			"tall"			"30"
			"visible"		"0"
			"enabled"		"1"
			"scaleImage"	"1"
			"image"			"replay/thumbnails/transparent"
			"fillcolor"		"ColorCyan"
		}
	}
}
