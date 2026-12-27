# Draws the text on the control point icons in rayshud's bold font: the letters
# A to E, and the point names on Steel (cp_steel). They're images, so the HUD's
# font settings don't reach them.
#
# It edits the images in materials/vgui/replay/thumbnails/cp_icons. Only the text
# is redrawn, so it's safe to run again.
#
# Run from the HUD's folder:
#   powershell -NoProfile -ExecutionPolicy Bypass -File .github\scripts\make-control-point-images.ps1
$ErrorActionPreference = 'Stop'
$icons = (Resolve-Path 'materials\vgui\replay\thumbnails\cp_icons').Path
$fontFile = (Resolve-Path 'resource\fonts\cerbetica-bold.ttf').Path

Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Text;
using System.IO;

public static class PointIcons
{
	// The images are ABGR8888 with mipmaps, smallest first, so the full size one is last
	static Color[,] Read(string path)
	{
		byte[] b = File.ReadAllBytes(path);
		int size = BitConverter.ToUInt16(b, 16);
		if (BitConverter.ToInt32(b, 52) != 1 || BitConverter.ToUInt16(b, 18) != size)
			throw new Exception(path + " isn't a square ABGR8888 image");
		int p = b.Length - size * size * 4;
		Color[,] c = new Color[size, size];
		for (int y = 0; y < size; y++)
			for (int x = 0; x < size; x++, p += 4)
				c[x, y] = Color.FromArgb(b[p], b[p + 3], b[p + 2], b[p + 1]);
		return c;
	}

	// Keeps the file's header and replaces every mipmap
	static void Write(string path, Color[,] c)
	{
		byte[] b = File.ReadAllBytes(path);
		int end = b.Length;
		for (int size = c.GetLength(0); ; size /= 2)
		{
			int p = end -= size * size * 4;
			for (int y = 0; y < size; y++)
				for (int x = 0; x < size; x++, p += 4)
				{
					b[p] = c[x, y].A; b[p + 1] = c[x, y].B; b[p + 2] = c[x, y].G; b[p + 3] = c[x, y].R;
				}
			if (size == 1) break;
			c = Halve(c);
		}
		File.WriteAllBytes(path, b);
	}

	static Color[,] Halve(Color[,] c)
	{
		int size = c.GetLength(0) / 2;
		Color[,] half = new Color[size, size];
		for (int y = 0; y < size; y++)
			for (int x = 0; x < size; x++)
			{
				int a = 0, r = 0, g = 0, bl = 0;
				for (int k = 0; k < 4; k++)
				{
					Color q = c[x * 2 + k % 2, y * 2 + k / 2];
					a += q.A; r += q.R * q.A; g += q.G * q.A; bl += q.B * q.A;
				}
				half[x, y] = a == 0 ? c[x * 2, y * 2] : Color.FromArgb((a + 2) / 4, r / a, g / a, bl / a);
			}
		return half;
	}

	// How much of each pixel the text covers, 0 to 255
	static int[,] Text(string text, string fontFile, int size, float height, float centerX, float centerY)
	{
		int[,] cover = new int[size, size];
		using (PrivateFontCollection fonts = new PrivateFontCollection())
		using (Bitmap image = new Bitmap(size, size))
		using (Graphics g = Graphics.FromImage(image))
		using (GraphicsPath path = new GraphicsPath())
		using (GraphicsPath capital = new GraphicsPath())
		using (Matrix move = new Matrix())
		{
			fonts.AddFontFile(fontFile);
			FontFamily font = fonts.Families[0];
			int style = (int)(font.IsStyleAvailable(FontStyle.Regular) ? FontStyle.Regular : FontStyle.Bold);
			capital.AddString("E", font, style, 100, PointF.Empty, StringFormat.GenericTypographic);
			path.AddString(text, font, style, 100 * height / capital.GetBounds().Height, PointF.Empty, StringFormat.GenericTypographic);
			RectangleF box = path.GetBounds();
			move.Translate(centerX - box.X - box.Width / 2, centerY - box.Y - box.Height / 2);
			path.Transform(move);
			g.SmoothingMode = SmoothingMode.AntiAlias;
			g.PixelOffsetMode = PixelOffsetMode.HighQuality;
			g.FillPath(Brushes.White, path);
			for (int y = 0; y < size; y++)
				for (int x = 0; x < size; x++)
					cover[x, y] = image.GetPixel(x, y).A;
		}
		return cover;
	}

	// White letter on a see-through background
	public static void Letter(string path, string letter, string fontFile)
	{
		Color[,] c = Read(path);
		int size = c.GetLength(0);
		int[,] cover = Text(letter, fontFile, size, 29, 21, 31);
		for (int y = 0; y < size; y++)
			for (int x = 0; x < size; x++)
				c[x, y] = Color.FromArgb(cover[x, y], 255, 255, 255);
		Write(path, c);
	}

	// Clears the strip with the old name, using the same icon without a name, then adds the new one.
	// It stays off the left and right edges, which are shaded differently on the locked icons.
	public static void Name(string path, string plainPath, string name, string fontFile)
	{
		Color[,] c = Read(path), plain = Read(plainPath);
		int size = c.GetLength(0);
		int[,] cover = Text(name, fontFile, size, 16, 64, 107);
		for (int y = 98; y <= 116; y++)
			for (int x = 16; x < size - 16; x++)
			{
				Color p = plain[x, y];
				int t = cover[x, y];
				c[x, y] = t == 0 ? p : Color.FromArgb(Math.Max(p.A, t),
					p.R + (255 - p.R) * t / 255, p.G + (255 - p.G) * t / 255, p.B + (255 - p.B) * t / 255);
			}
		Write(path, c);
	}
}
'@

foreach ($letter in 'a', 'b', 'c', 'd', 'e') {
	[PointIcons]::Letter("$icons\icon_obj_$letter.vtf", $letter.ToUpper(), $fontFile)
}

$names = @{ 1 = 'DOCK'; 2 = 'SHACK'; 3 = 'BRIDGE'; 4 = 'DOOR'; 5 = 'MAIN' }
foreach ($number in 1..5) {
	foreach ($team in 'red', 'blu', 'neutral') {
		foreach ($suffix in '', '_locked') {
			[PointIcons]::Name("$icons\icon_obj_${number}_$team$suffix.vtf", "$icons\icon_obj_$team.vtf", $names[$number], $fontFile)
		}
	}
}
'Redrew 5 letters and 30 Steel icons.'
