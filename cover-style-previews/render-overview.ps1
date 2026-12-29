Add-Type -AssemblyName System.Drawing
$out = Join-Path $PSScriptRoot 'overview.png'
$bitmap = [System.Drawing.Bitmap]::new(1480,1010)
$g = [System.Drawing.Graphics]::FromImage($bitmap)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$g.Clear([System.Drawing.ColorTranslator]::FromHtml('#35101f'))
function Solid([string]$hex) { [System.Drawing.SolidBrush]::new([System.Drawing.ColorTranslator]::FromHtml($hex)) }
function WriteText([string]$text,[string]$font,[float]$size,[string]$style,[string]$color,[float]$x,[float]$y,[float]$w,[float]$h) {
  $f=[System.Drawing.Font]::new($font,$size,([System.Drawing.FontStyle]::$style),[System.Drawing.GraphicsUnit]::Pixel)
  $b=Solid $color
  $fmt=[System.Drawing.StringFormat]::new()
  $fmt.Alignment=[System.Drawing.StringAlignment]::Near
  $fmt.LineAlignment=[System.Drawing.StringAlignment]::Center
  $g.DrawString($text,$f,$b,[System.Drawing.RectangleF]::new($x,$y,$w,$h),$fmt)
  $fmt.Dispose();$f.Dispose();$b.Dispose()
}
function DrawCard([string]$style,[int]$idx,[float]$x,[float]$y) {
  $img=[System.Drawing.Image]::FromFile((Join-Path $PSScriptRoot ('..\images\cover '+$idx+'.jpeg')))
  $w=270;$h=200;$pad=8
  if($style -eq 'heirloom') {
    $bg=Solid '#fff5e8';$g.FillRectangle($bg,$x,$y,$w,$h+38);$bg.Dispose()
    $pen=[System.Drawing.Pen]::new([System.Drawing.ColorTranslator]::FromHtml('#b68b50'),2)
    $g.DrawRectangle($pen,$x,$y,$w,$h+38);$pen.Dispose();$pad=7
  } elseif($style -eq 'postcard') {
    $bg=Solid '#fff4ef';$g.FillRectangle($bg,$x,$y,$w,$h+42);$bg.Dispose()
    $pen=[System.Drawing.Pen]::new([System.Drawing.ColorTranslator]::FromHtml('#ad6d79'),1)
    $pen.DashStyle=[System.Drawing.Drawing2D.DashStyle]::Dash
    $g.DrawRectangle($pen,($x+2),($y+2),($w-4),($h+38));$pen.Dispose();$pad=8
  } else {
    $bg=Solid '#68263d';$g.FillRectangle($bg,$x,$y,$w,$h+38);$bg.Dispose()
    $pen=[System.Drawing.Pen]::new([System.Drawing.ColorTranslator]::FromHtml('#c39a60'),2)
    $g.DrawRectangle($pen,$x,$y,$w,$h+38);$pen.Dispose();$pad=7
  }
  $dest=[System.Drawing.Rectangle]::new(($x+$pad),($y+$pad),($w-2*$pad),($h-2*$pad))
  $sourceHeight=[int]($img.Width*(($h-2*$pad)/($w-2*$pad)))
  $source=[System.Drawing.Rectangle]::new(0,0,$img.Width,$sourceHeight)
  $g.DrawImage($img,$dest,$source,[System.Drawing.GraphicsUnit]::Pixel)
  $img.Dispose()
  $label=if($style -eq 'heirloom'){'memory '+$idx}elseif($style -eq 'postcard'){@('open our memory','a little surprise','made with love','tap to uncover')[$idx-1]}else{'♥  reveal'}
  $ink=if($style -eq 'velvet'){'#f7d7c8'}else{'#87354c'}
  WriteText $label 'Georgia' 17 'Italic' $ink ($x+8) ($y+$h) ($w-16) 32
}
WriteText 'GIFT TWO · COVER CARD STYLE IDEAS' 'Georgia' 34 'Italic' '#fff0e5' 34 18 1400 50
$styles=@(
  @{id='heirloom';name='1. Heirloom rose';note='Double gold edge · cream paper'},
  @{id='postcard';name='2. Blush postcard';note='Rounded blush · stitched edge'},
  @{id='velvet';name='3. Burgundy keepsake';note='Wine frame · gold outline'}
)
for($r=0;$r -lt 3;$r++){
  $row=$styles[$r];$y=94+$r*300
  WriteText $row.name 'Georgia' 23 'Italic' '#f9dfd2' 35 ($y+2) 210 38
  WriteText $row.note 'Segoe UI' 14 'Regular' '#dfbeb8' 35 ($y+39) 205 48
  for($i=1;$i -le 4;$i++){DrawCard $row.id $i (258+($i-1)*300) $y}
}
$g.Dispose()
$bitmap.Save($out,[System.Drawing.Imaging.ImageFormat]::Png)
$bitmap.Dispose()
