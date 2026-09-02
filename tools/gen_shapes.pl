#!/usr/bin/perl
#
# Regenerates MouseFinder's two ring textures.
#
#   perl tools/gen_shapes.pl [outdir] [size]
#
#   outdir  where to write the .tga files   (default: Media)
#   size    texture dimension, power of two (default: 256)
#
# MouseFinder does not ship a ring image. It draws a filled disc and punches a
# circular hole through it with a mask, which is what allows the line thickness
# to be set in absolute pixels independently of the circle's diameter:
#
#   Disc_White.tga  the filled disc  -> anchored to the frame, so it is the outer edge
#   Hole_Mask.tga   the inverse disc -> sized to the inner diameter, so it cuts the hole
#
# Both are drawn from the circle equation with a one-pixel anti-aliased edge, so
# they are exactly round -- the hand-drawn art they replaced was 4% out of round
# with a line that varied 29.5% in width.
#
# The circle is drawn at radius (size/2 - 1) so that one texel of padding remains
# for the anti-aliased edge. That makes the displayed diameter equal to the frame
# size, so the "Circle size" setting means what it says.
#
# Output is 32-bit RLE TGA, bottom-left origin -- the format WoW expects.

use strict;
use warnings;

my $dir  = shift || 'Media';
my $SIZE = shift || 256;
my $R    = $SIZE / 2 - 1;
my $c    = ($SIZE - 1) / 2;

sub write_tga {
    my ($path, $alpha_fn) = @_;
    my @rows;
    for my $y (0 .. $SIZE - 1) {
        my @row;
        for my $x (0 .. $SIZE - 1) {
            my $dx = $x - $c;
            my $dy = $y - $c;
            my $a  = $alpha_fn->(sqrt($dx * $dx + $dy * $dy));
            $a = 0 if $a < 0;
            $a = 1 if $a > 1;
            # RGB is white everywhere and only alpha carries the shape, so
            # bilinear filtering never drags dark pixels into the edge as the
            # texture scales down. SetVertexColor does the tinting.
            push @row, pack('CCCC', 255, 255, 255, int($a * 255 + 0.5));
        }
        $rows[$y] = \@row;
    }

    # RLE packets, never crossing a scanline.
    my $body = '';
    for my $y (reverse 0 .. $SIZE - 1) {    # descriptor 8 = bottom-left origin
        my $row = $rows[$y];
        my $i   = 0;
        while ($i < $SIZE) {
            my $run = 1;
            $run++ while $i + $run < $SIZE && $row->[$i + $run] eq $row->[$i] && $run < 128;
            if ($run >= 2) {
                $body .= pack('C', 0x80 | ($run - 1)) . $row->[$i];
                $i += $run;
            } else {
                my $start = $i;
                my $n     = 0;
                while ($i < $SIZE && $n < 128) {
                    my $r = 1;
                    $r++ while $i + $r < $SIZE && $row->[$i + $r] eq $row->[$i] && $r < 2;
                    last if $r >= 2 && $n > 0;
                    $i++;
                    $n++;
                }
                $body .= pack('C', $n - 1) . join('', @{$row}[$start .. $i - 1]);
            }
        }
    }

    my $hdr = pack('CCCvvCvvvvCC', 0, 0, 10, 0, 0, 0, 0, 0, $SIZE, $SIZE, 32, 8);
    open(my $o, '>:raw', $path) or die "$path: $!";
    print $o $hdr . $body;
    close $o;
    printf "  %-24s %6d bytes\n", $path, 18 + length($body);
}

printf "generating %dx%d textures in %s/\n", $SIZE, $SIZE, $dir;
# Opaque inside the radius, one-pixel falloff at the rim.
write_tga("$dir/Disc_White.tga", sub { return 0.5 + ($R - $_[0]) });
# The exact inverse, so the two anti-aliased edges complement rather than overlap.
write_tga("$dir/Hole_Mask.tga",  sub { return 0.5 + ($_[0] - $R) });
