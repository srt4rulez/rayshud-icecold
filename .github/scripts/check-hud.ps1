# Checks the HUD files for mistakes that TF2 would silently ignore.
#
#   powershell -ExecutionPolicy Bypass -File .github\scripts\check-hud.ps1
#
# Problems listed in known-issues.txt (mostly inherited from rayshud) are ignored,
# so only new ones fail. Use -UpdateKnownIssues to accept everything found right now.
param(
	[string]$Root = (Join-Path $PSScriptRoot '..\..'),
	[string]$KnownIssues = (Join-Path $PSScriptRoot 'known-issues.txt'),
	[switch]$UpdateKnownIssues
)

# One setting (has a Value) or one block (Value is null, has Children).
class Node {
	[string]$Key
	[object]$Value
	[int]$Index
	[string]$Condition = ''
	[Collections.Generic.List[Node]]$Children
	Node([string]$key, [object]$value, [int]$index) {
		$this.Key = $key; $this.Value = $value; $this.Index = $index
		if ($null -eq $value) { $this.Children = New-Object 'Collections.Generic.List[Node]' }
	}
}

$ErrorActionPreference = 'Stop'
$Root = (Resolve-Path -LiteralPath $Root).ProviderPath.TrimEnd('\', '/')
# labelText may span lines when it is made of %variables%.
$tokenPattern = [regex]'//[^\r\n]*|(?<=labelText"\s{1,20})"%[^"{}]*%"|"[^"\r\n]*"|[{}]|\[[^\]\r\n]*\]|[^\s"{}]+|"'
$problems = New-Object System.Collections.Generic.List[object]
$parsed = @{}

function Get-RelativePath([string]$path) { $path.Substring($Root.Length + 1).Replace('\', '/') }

function Get-LineNumber([string]$text, [int]$index) { $text.Substring(0, $index).Split("`n").Length }

function Add-Problem($doc, [int]$index, [string]$message) {
	$problems.Add([pscustomobject]@{
		File    = $doc.File
		Line    = Get-LineNumber $doc.Text $index
		Message = $message
	})
}

# Reads a KeyValues file (.res, .vmt, .vdf) into a tree of nodes.
function Read-KeyValues([string]$path) {
	$path = [IO.Path]::GetFullPath($path)
	if ($parsed.ContainsKey($path)) { return $parsed[$path] }

	$text = [IO.File]::ReadAllText($path)
	$top = [Node]::new('', $null, 0)
	$doc = [pscustomobject]@{ Path = $path; File = Get-RelativePath $path; Text = $text; Top = $top; Panels = $null }
	$parsed[$path] = $doc

	$stack = New-Object 'Collections.Generic.Stack[Node]'
	$stack.Push($top)
	$block = $top; $key = $null; $keyIndex = 0; $keyCondition = ''; $last = $null

	$m = $tokenPattern.Match($text)
	while ($m.Success) {
		$word = $m.Value
		$first = $word[0]
		if ($first -eq '{') {
			if ($null -eq $key) { Add-Problem $doc $m.Index 'block has no name'; $key = '' }
			$node = [Node]::new($key, $null, $keyIndex)
			$node.Condition = $keyCondition
			$block.Children.Add($node)
			$stack.Push($node)
			$block = $node; $key = $null; $keyCondition = ''; $last = $null
		}
		elseif ($first -eq '}') {
			if ($null -ne $key) { Add-Problem $doc $keyIndex "'$key' has no value"; $key = $null; $keyCondition = '' }
			if ($stack.Count -eq 1) { Add-Problem $doc $m.Index 'extra closing brace' } else { [void]$stack.Pop(); $block = $stack.Peek() }
			$last = $null
		}
		elseif ($first -eq '[') {
			if ($null -ne $key) { $keyCondition = $word } elseif ($null -ne $last) { $last.Condition = $word }
		}
		elseif ($word -eq '"') { Add-Problem $doc $m.Index 'unclosed quote' }
		elseif (-not $word.StartsWith('//')) {
			if ($first -eq '"') { $word = $word.Substring(1, $word.Length - 2) }
			if ($null -eq $key) { $key = $word; $keyIndex = $m.Index }
			else {
				$last = [Node]::new($key, $word, $keyIndex)
				$last.Condition = $keyCondition
				$block.Children.Add($last)
				$key = $null; $keyCondition = ''
			}
		}
		$m = $m.NextMatch()
	}

	if ($null -ne $key) { Add-Problem $doc $keyIndex "'$key' has no value" }
	while ($stack.Count -gt 1) { $open = $stack.Pop(); Add-Problem $doc $open.Index "'$($open.Key)' is missing its closing brace" }
	$doc
}

# Files outside the HUD, such as settings saved in tf/cfg, may not exist yet.
function Test-Outside([string]$path) { -not $path.StartsWith($Root + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase) }

# Where a #base file could be. Customizations are written to be copied into resource/ui first.
function Get-BasePaths($doc, [string]$name) {
	[IO.Path]::GetFullPath([IO.Path]::Combine([IO.Path]::GetDirectoryName($doc.Path), $name))
	if ($doc.File -like 'resource/ui/#customizations/*') {
		[IO.Path]::GetFullPath([IO.Path]::Combine("$Root/resource/ui", $name))
	}
}

# Finds a #base file inside the HUD.
function Resolve-Base($doc, [string]$name) {
	foreach ($path in Get-BasePaths $doc $name) {
		if (-not (Test-Outside $path) -and [IO.File]::Exists($path)) { return $path }
	}
	$null
}

# The files a file pulls in with #base, at any depth.
function Get-BaseDocs($doc, [hashtable]$seen) {
	foreach ($node in $doc.Top.Children) {
		if ($node.Key -ne '#base') { continue }
		$path = Resolve-Base $doc $node.Value
		if ($null -eq $path -or $seen.ContainsKey($path)) { continue }
		$seen[$path] = $true
		$base = Read-KeyValues $path
		$base
		Get-BaseDocs $base $seen
	}
}

# Maps each block's path to the names of the panels directly inside it.
function Get-Panels($doc) {
	if ($null -eq $doc.Panels) {
		$doc.Panels = @{}
		foreach ($rootBlock in $doc.Top.Children) { if ($null -eq $rootBlock.Value) { Add-Panels $doc.Panels $rootBlock '' } }
	}
	$doc.Panels
}

function Add-Panels([hashtable]$panels, [Node]$block, [string]$path) {
	if (-not $panels.ContainsKey($path)) { $panels[$path] = New-NameSet }
	foreach ($child in $block.Children) {
		if ($null -ne $child.Value) { continue }
		[void]$panels[$path].Add($child.Key)
		foreach ($setting in $child.Children) { if ($setting.Key -eq 'fieldName' -and $setting.Value) { [void]$panels[$path].Add($setting.Value) } }
		Add-Panels $panels $child "$path/$($child.Key)"
	}
}

function New-NameSet { , (New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)) }

$colors = New-NameSet
$fonts = New-NameSet
$scheme = Read-KeyValues (Join-Path $Root 'resource\clientscheme.res')
foreach ($doc in @($scheme) + @(Get-BaseDocs $scheme @{})) {
	foreach ($section in ($doc.Top.Children | ForEach-Object { $_.Children })) {
		$set = switch ($section.Key) { 'Colors' { , $colors } 'BaseSettings' { , $colors } 'Fonts' { , $fonts } default { $null } }
		if ($null -ne $set) { foreach ($entry in $section.Children) { [void]$set.Add($entry.Key) } }
	}
}

function Test-Color($doc, $node) {
	$value = $node.Value.Trim()
	if ($value -eq '' -or $value -match '^[\d.\s-]+$' -or $value -match '^[%#]') { return }
	if (-not $colors.Contains($value)) { Add-Problem $doc $node.Index "'$($node.Key)' uses unknown color '$value'" }
}

# Blocks that TF2 reads as lists, so repeats are fine.
$listBlocks = 'button', 'animation', 'boxtop'
$kinds = @{}

function Get-Kind([string]$key) {
	if (-not $kinds.ContainsKey($key)) {
		$kinds[$key] = switch -Regex ($key) {
			'^(fg|bg)color(_override)?$|(Fg|Bg)Color_override$|^(fillcolor|textcolor|image_.*color|drawcolor)$' { 'color'; break }
			'^font(_minmode)?$' { 'font'; break }
			'^pin_to_sibling$' { 'pin'; break }
			'image$|^icon$' { 'image'; break }
			default { '' }
		}
	}
	$kinds[$key]
}

# $parentPath is the path of the block that holds $block; $null for the root block.
function Test-Block($doc, [Node]$block, $parentPath, $baseDocs) {
	$path = if ($null -eq $parentPath) { '' } else { "$parentPath/$($block.Key)" }
	$seen = New-NameSet
	foreach ($node in $block.Children) {
		if ($node.Condition -eq '' -and -not $node.Key.Contains('$_disabled_') -and $node.Key[0] -ne '#' -and
			-not $seen.Add($node.Key) -and $listBlocks -notcontains $node.Key) {
			Add-Problem $doc $node.Index "'$($node.Key)' is set twice in '$($block.Key)'"
		}

		if ($null -eq $node.Value) { Test-Block $doc $node $path $baseDocs; continue }
		if ($node.Value -eq '') { continue }

		switch (Get-Kind $node.Key) {
			'color' { Test-Color $doc $node }
			'font' {
				if (-not $fonts.Contains($node.Value)) { Add-Problem $doc $node.Index "'$($node.Key)' uses unknown font '$($node.Value)'" }
			}
			'pin' {
				$found = $false
				foreach ($d in @($doc) + $baseDocs) {
					$names = (Get-Panels $d)["$parentPath"]
					if ($null -ne $names -and $names.Contains($node.Value)) { $found = $true; break }
				}
				if (-not $found) { Add-Problem $doc $node.Index "'$($block.Key)' is pinned to '$($node.Value)', which is not next to it" }
			}
			'image' {
				# Only this HUD's own images can be checked; the rest ship with TF2.
				if ($node.Value -match '^(\.\./)?(vgui/)?(replay/thumbnails/.+)$') {
					$image = $Matches[3] -replace '\.vmt$', ''
					if (-not [IO.File]::Exists("$Root/materials/vgui/$image.vmt")) { Add-Problem $doc $node.Index "'$($node.Key)' uses missing image '$($node.Value)'" }
				}
			}
		}
	}
}

$files = Get-ChildItem -LiteralPath $Root -Recurse -File |
	Where-Object { $_.Extension -in '.res', '.vmt', '.vdf' } | Sort-Object FullName

foreach ($file in $files) {
	$doc = Read-KeyValues $file.FullName
	$isScheme = $doc.File -match '^resource/([^/]*scheme[^/]*\.res|scheme/)'

	foreach ($node in $doc.Top.Children) {
		if ($node.Key -eq '#base' -and $null -eq (Resolve-Base $doc $node.Value) -and
			-not (Get-BasePaths $doc $node.Value | Where-Object { Test-Outside $_ })) {
			Add-Problem $doc $node.Index "#base file '$($node.Value)' does not exist"
		}
	}

	if ($file.Extension -eq '.res' -and -not $isScheme) {
		$baseDocs = @(Get-BaseDocs $doc @{ $doc.Path = $true })
		foreach ($rootBlock in $doc.Top.Children) {
			if ($null -eq $rootBlock.Value) { Test-Block $doc $rootBlock $null $baseDocs }
		}
	}
}

# Animation scripts use their own format: check braces and color names.
foreach ($file in Get-ChildItem -LiteralPath (Join-Path $Root 'scripts') -Filter 'hudanimations*.txt') {
	$text = [IO.File]::ReadAllText($file.FullName)
	$doc = [pscustomobject]@{ Path = $file.FullName; File = Get-RelativePath $file.FullName; Text = $text }
	$code = [regex]::Replace($text, '//[^\r\n]*', { param($m) ' ' * $m.Length })
	$depth = 0
	foreach ($m in [regex]::Matches($code, '[{}]')) {
		if ($m.Value -eq '{') { $depth++ } else { $depth-- }
		if ($depth -lt 0 -or $depth -gt 1) { Add-Problem $doc $m.Index 'braces do not match up'; $depth = [Math]::Max(0, [Math]::Min(1, $depth)) }
	}
	if ($depth -ne 0) { Add-Problem $doc ($code.Length - 1) 'last event is missing its closing brace' }
	foreach ($m in [regex]::Matches($code, '(?i)\bAnimate\s+\S+\s+"?(FgColor|BgColor)"?\s+(?:"([^"]*)"|(\S+))')) {
		$value = $m.Groups[2].Value + $m.Groups[3].Value
		Test-Color $doc ([pscustomobject]@{ Key = $m.Groups[1].Value; Value = $value; Index = $m.Index })
	}
}

$found = @($problems | ForEach-Object { "$($_.File): $($_.Message)" } | Sort-Object -Unique)

if ($UpdateKnownIssues) {
	[IO.File]::WriteAllLines($KnownIssues, [string[]]$found)
	Write-Host "Saved $($found.Count) known issues."
	exit 0
}

$known = New-NameSet
if (Test-Path -LiteralPath $KnownIssues) { foreach ($line in [IO.File]::ReadAllLines($KnownIssues)) { [void]$known.Add($line) } }
$new = @($problems | Where-Object { -not $known.Contains("$($_.File): $($_.Message)") })

foreach ($p in $new) {
	Write-Host "$($p.File):$($p.Line): $($p.Message)"
	if ($env:GITHUB_ACTIONS) { Write-Host "::error file=$($p.File),line=$($p.Line)::$($p.Message)" }
}
Write-Host "Checked $(@($files).Count) files: $($new.Count) new problem(s), $($found.Count) found in total."
if ($new.Count -gt 0) { exit 1 }
exit 0
