# Makes the MvM upgrade station images in materials/vgui/pve.
#
# They're white and grey on purpose: the HUD tints them with the accent color,
# so one set covers every accent. See resource/ui/upgradebuypanel.res.
#
# Run from the HUD's folder, in Git Bash:
#   perl .github/scripts/make-upgrade-images.pl [output folder]
use strict;
use warnings;

my $out  = shift // 'materials/vgui/pve';
my $size = 64;

# name => [circle brightness, symbol, symbol brightness]
# Symbols: + and - for the buttons, o for a dot inside the circle
my %images = (
	buy_enabled       => [255, '+', 60],
	buy_selected      => [255, '+', 60],
	buy_disabled      => [128, '+', 60],
	sell_enabled      => [255, '-', 60],
	sell_selected     => [255, '-', 60],
	sell_disabled     => [128, '-', 60],
	upgrade_owned     => [255, '',  0],
	upgrade_purchased => [54,  'o', 255],
	upgrade_unowned   => [54,  '',  0],
);

sub in_symbol {
	my ($symbol, $dx, $dy) = @_;
	return sqrt($dx * $dx + $dy * $dy) < 13 if $symbol eq 'o';
	return 0 if $symbol eq '';
	return 1 if abs($dy) < 4 && abs($dx) < 16;
	return $symbol eq '+' && abs($dx) < 4 && abs($dy) < 16;
}

# VTF 7.2 header: one BGRA8888 image, no mipmaps or thumbnail
sub vtf_header {
	my $flags = 0x4 | 0x8 | 0x100 | 0x200 | 0x2000;    # clamp S and T, no mipmaps, no LOD, 8-bit alpha
	my $header = "VTF\0"
		. pack('VVV', 7, 2, 80)
		. pack('vvV', $size, $size, $flags)
		. pack('vv', 1, 0) . "\0" x 4
		. pack('f<3', .5, .5, .5) . "\0" x 4
		. pack('f<', 1)
		. pack('V', 12)                                # BGRA8888
		. pack('C', 1)
		. pack('V', 0xFFFFFFFF) . pack('CC', 0, 0)     # no thumbnail
		. pack('v', 1);
	return $header . "\0" x (80 - length $header);
}

for my $name (sort keys %images) {
	my ($circle, $symbol, $inside) = @{ $images{$name} };
	my $radius = $symbol =~ /[+-]/ ? 28 : 22;
	my $pixels = '';

	for my $y (0 .. $size - 1) {
		for my $x (0 .. $size - 1) {
			# Sample each pixel 16 times for smooth edges
			my ($hits, $sum) = (0, 0);
			for my $j (0 .. 3) {
				for my $i (0 .. 3) {
					my $dx = $x + ($i + .5) / 4 - $size / 2;
					my $dy = $y + ($j + .5) / 4 - $size / 2;
					next if sqrt($dx * $dx + $dy * $dy) > $radius;
					$hits++;
					$sum += in_symbol($symbol, $dx, $dy) ? $inside : $circle;
				}
			}
			my $value = $hits ? int($sum / $hits + .5) : $circle;
			$pixels .= pack('C4', $value, $value, $value, int($hits * 255 / 16 + .5));
		}
	}

	open my $file, '>:raw', "$out/$name.vtf" or die "Can't write $out/$name.vtf: $!\n";
	print $file vtf_header(), $pixels;
	close $file or die "Can't write $out/$name.vtf: $!\n";
	print "$out/$name.vtf\n";
}
