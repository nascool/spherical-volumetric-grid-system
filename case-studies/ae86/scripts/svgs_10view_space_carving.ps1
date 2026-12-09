Add-Type -AssemblyName System.Drawing
$ART = "C:\Users\LENOVO\.gemini\antigravity\brain\556e02f3-b977-447e-ad2e-0f00e381b9af"
$OUT = Join-Path $ART "scratch"

# ALL 10 GEMINI STUDIO IMAGES (with normalized camera azimuth & elevation!)
$CAMERAS = @(
    @{ Name="front";      File="ae86_studio_front_view_1796773194568.jpg";    Az=0.0;    El=0.0;  Ortho=$true },
    @{ Name="rear";       File="ae86_studio_rear_view_1796773338089.jpg";     Az=180.0;  El=0.0;  Ortho=$true },
    @{ Name="side_l";     File="ae86_studio_side_nose_left_1796773210623.jpg";Az=90.0;   El=0.0;  Ortho=$true },
    @{ Name="side_r";     File="ae86_studio_side_nose_right_1796773221001.jpg";Az=-90.0; El=0.0;  Ortho=$true },
    @{ Name="top";        File="ae86_studio_top_view_1796773231391.jpg";      Az=0.0;    El=90.0; Ortho=$true },
    @{ Name="front_l34";  File="ae86_studio_front_left_3_4_1796773532759.jpg";Az=-42.0;  El=10.0; Ortho=$false },
    @{ Name="front_r34";  File="ae86_studio_front_right_3_4_1796773546101.jpg";Az=42.0;  El=10.0; Ortho=$false },
    @{ Name="rear_l34";   File="ae86_studio_rear_left_3_4_1796773363631.jpg"; Az=-138.0; El=10.0; Ortho=$false },
    @{ Name="rear_r34";   File="ae86_studio_rear_right_3_4_1796773352153.jpg";Az=138.0;  El=10.0; Ortho=$false },
    @{ Name="top_rear";   File="ae86_studio_top_rear_view_1796773378931.jpg"; Az=180.0;  El=62.0; Ortho=$false }
)

# Downsample each image to 200x200 binary silhouette mask inside its exact car bounding box for blazing-fast carving!
$MASK_RES = 160
$camData = @()
foreach ($cam in $CAMERAS) {
    $bmp = [System.Drawing.Bitmap]::new((Join-Path $ART $cam.File))
    $W = $bmp.Width; $H = $bmp.Height
    $x0=$W; $x1=0; $y0=$H; $y1=0
    for ($y=0; $y -lt $H; $y+=3) {
        for ($x=0; $x -lt $W; $x+=3) {
            $c = $bmp.GetPixel($x,$y)
            $isG = ($c.G -gt 92) -and (($c.G - $c.R) -gt 26) -and (($c.G - $c.B) -gt 24)
            if (-not $isG) {
                if ($x -lt $x0){$x0=$x}; if ($x -gt $x1){$x1=$x}
                if ($y -lt $y0){$y0=$y}; if ($y -gt $y1){$y1=$y}
            }
        }
    }
    $mask = New-Object 'bool[,]' $MASK_RES, $MASK_RES
    $bw = [double]($x1 - $x0); $bh = [double]($y1 - $y0)
    for ($my=0; $my -lt $MASK_RES; $my++) {
        $py = [Math]::Min($H-1, [int]($y0 + ($my / [double]($MASK_RES-1)) * $bh))
        for ($mx=0; $mx -lt $MASK_RES; $mx++) {
            $px = [Math]::Min($W-1, [int]($x0 + ($mx / [double]($MASK_RES-1)) * $bw))
            $c = $bmp.GetPixel($px,$py)
            $mask[$mx,$my] = -not (($c.G -gt 92) -and (($c.G - $c.R) -gt 26) -and (($c.G - $c.B) -gt 24))
        }
    }
    $bmp.Dispose()

    # Precompute camera basis vectors (car centered at (0, 0, 0), X in [-0.5..0.5]*W_s, Y in [-0.5..0.5]*H_s, Z in [-0.5..0.5]*L_s)
    $azR = $cam.Az * [Math]::PI / 180.0
    $elR = $cam.El * [Math]::PI / 180.0
    # Camera looks FROM direction (sin(az)*cos(el), sin(el), -cos(az)*cos(el)) TOWARD origin
    $cx = [Math]::Sin($azR) * [Math]::Cos($elR)
    $cy = [Math]::Sin($elR)
    $cz = -[Math]::Cos($azR) * [Math]::Cos($elR)
    # Right vector in image plane (horizontal)
    if ($cam.El -gt 85.0) {
        $rx = 1.0; $ry = 0.0; $rz = 0.0
        $ux = 0.0; $uy = 0.0; $uz = 1.0 # +Z (rear) is UP in top_view!
    } else {
        # Forward = (-cx, -cy, -cz), WorldUp = (0, 1, 0), Right = Forward x WorldUp = (-cz, 0, cx) normalized
        $rLen = [Math]::Sqrt($cz*$cz + $cx*$cx)
        $rx = -$cz / $rLen; $ry = 0.0; $rz = $cx / $rLen
        # Up = Forward x Right (guarantees uy > 0 = right-side-up!)
        $ux = (-$cy)*$rz - (-$cz)*$ry
        $uy = (-$cz)*$rx - (-$cx)*$rz
        $uz = (-$cx)*$ry - (-$cy)*$rx
    }

    # Compute projected bounding box of the car's 8 corners in this camera so we normalize [0..1] identically to image bbox!
    $L_s = 20.184; $W_s = 7.800; $H_s = 6.408
    $uMin=1e9; $uMax=-1e9; $vMin=1e9; $vMax=-1e9
    foreach ($sx in @(-0.5,0.5)) { foreach ($sy in @(-0.5,0.5)) { foreach ($sz in @(-0.5,0.5)) {
        $px = $sx*$W_s; $py = $sy*$H_s; $pz = $sz*$L_s
        $pu = $px*$rx + $py*$ry + $pz*$rz
        $pv = $px*$ux + $py*$uy + $pz*$uz
        if ($pu -lt $uMin){$uMin=$pu}; if ($pu -gt $uMax){$uMax=$pu}
        if ($pv -lt $vMin){$vMin=$pv}; if ($pv -gt $vMax){$vMax=$pv}
    }}}
    $camData += @{ Name=$cam.Name; Ortho=$cam.Ortho; Mask=$mask; rx=$rx; ry=$ry; rz=$rz; ux=$ux; uy=$uy; uz=$uz; uMin=$uMin; uSpan=($uMax-$uMin); vMin=$vMin; vSpan=($vMax-$vMin) }
    Write-Output ("LOADED_CAM: " + $cam.Name + " bbox=" + [int]$bw + "x" + [int]$bh)
}

# CARVE DENSE 3D VOXEL GRID: NX=34, NY=28, NZ=72 (68,544 voxels across all 10 views!)
$NX = 34; $NY = 28; $NZ = 72
$L_s = 20.184; $W_s = 7.800; $H_s = 6.408
$vox = New-Object 'bool[,,]' $NX, $NY, $NZ
$insideCount = 0

for ($iz=0; $iz -lt $NZ; $iz++) {
    $pz = (($iz / [double]($NZ-1)) - 0.5) * $L_s
    for ($iy=0; $iy -lt $NY; $iy++) {
        $py = (($iy / [double]($NY-1)) - 0.5) * $H_s
        for ($ix=0; $ix -lt $NX; $ix++) {
            $px = (($ix / [double]($NX-1)) - 0.5) * $W_s
            $orthoHits = 0; $diagHits = 0
            foreach ($cd in $camData) {
                $pu = $px*$cd.rx + $py*$cd.ry + $pz*$cd.rz
                $pv = $px*$cd.ux + $py*$cd.uy + $pz*$cd.uz
                $nu = ($pu - $cd.uMin) / $cd.uSpan
                $nv = 1.0 - (($pv - $cd.vMin) / $cd.vSpan)
                $mx = [int]([Math]::Max(0, [Math]::Min($MASK_RES-1, $nu * ($MASK_RES-1))))
                $my = [int]([Math]::Max(0, [Math]::Min($MASK_RES-1, $nv * ($MASK_RES-1))))
                if ($cd.Mask[$mx, $my]) {
                    if ($cd.Ortho) { $orthoHits++ } else { $diagHits++ }
                }
            }
            # Require ALL 5 orthographic cameras (Front, Rear, SideL, SideR, Top) AND at least 3 of 5 diagonal/perspective cameras!
            if (($orthoHits -ge 5) -and ($diagHits -ge 3)) {
                $vox[$ix, $iy, $iz] = $true
                $insideCount++
            }
        }
    }
}

# Count exact outer surface boundary voxels (thousands of 3D surface points!)
$surfPts = 0
for ($iz=0; $iz -lt $NZ; $iz++) {
    for ($iy=0; $iy -lt $NY; $iy++) {
        for ($ix=0; $ix -lt $NX; $ix++) {
            if ($vox[$ix,$iy,$iz]) {
                $isEdge = ($ix -eq 0) -or ($ix -eq ($NX-1)) -or ($iy -eq 0) -or ($iy -eq ($NY-1)) -or ($iz -eq 0) -or ($iz -eq ($NZ-1)) -or
                          (-not $vox[($ix-1),$iy,$iz]) -or (-not $vox[($ix+1),$iy,$iz]) -or
                          (-not $vox[$ix,($iy-1),$iz]) -or (-not $vox[$ix,($iy+1),$iz]) -or
                          (-not $vox[$ix,$iy,($iz-1)]) -or (-not $vox[$ix,$iy,($iz+1)])
                if ($isEdge) { $surfPts++ }
            }
        }
    }
}
Write-Output ("10VIEW_VOXELS_CARVED: total_solid=" + $insideCount + " | outer_surface_points=" + $surfPts)

# Export 36 symmetric Z-slices x 24 angular contour rays (864 exact 10-view carved surface vertices!) as a Luau table!
$SLICES = 36; $SEGS = 24
$luaLines = @("return {")
for ($s=0; $s -lt $SLICES; $s++) {
    $iz = [int](($s / [double]($SLICES-1)) * ($NZ-1))
    $zWorld = [Math]::Round((($iz / [double]($NZ-1)) - 0.5) * $L_s, 3)
    # Find Y center of this slice
    $yMinV=$NY; $yMaxV=0
    for ($iy=0; $iy -lt $NY; $iy++) { for ($ix=0; $ix -lt $NX; $ix++) { if ($vox[$ix,$iy,$iz]) { if($iy -lt $yMinV){$yMinV=$iy}; if($iy -gt $yMaxV){$yMaxV=$iy} } } }
    if ($yMaxV -le $yMinV) { continue }
    $yc = ($yMinV + $yMaxV) * 0.5
    $xc = ($NX - 1) * 0.5
    $ringStr = @()
    for ($k=0; $k -lt $SEGS; $k++) {
        $ang = ($k / [double]$SEGS) * [Math]::PI * 2.0
        $dx = [Math]::Sin($ang); $dy = [Math]::Cos($ang)
        # March outward from center (xc, yc) to find exact 10-view carved boundary radius!
        $bestT = 0.0
        for ($step=1; $step -le 40; $step++) {
            $t = $step * 0.5
            $tx = [int][Math]::Round($xc + $dx * $t)
            $ty = [int][Math]::Round($yc + $dy * $t)
            if ($tx -ge 0 -and $tx -lt $NX -and $ty -ge 0 -and $ty -lt $NY) {
                if ($vox[$tx, $ty, $iz]) { $bestT = $t }
            }
        }
        $rxW = [Math]::Round((($xc + $dx*$bestT)/($NX-1) - 0.5) * $W_s, 3)
        $ryW = [Math]::Round((($yc + $dy*$bestT)/($NY-1)) * $H_s, 3)
        $ringStr += ("{" + $rxW + "," + $ryW + "}")
    }
    $luaLines += ("  {z=" + $zWorld + ", r={" + ($ringStr -join ",") + "}},")
}
$luaLines += "}"
$outLua = Join-Path $OUT "ae86_10view_carved_rings.lua"
Set-Content -Path $outLua -Value ($luaLines -join "`n")
Write-Output ("SAVED_CARVED_RINGS: " + $outLua)
