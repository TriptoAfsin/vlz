# VLZ: pack an unpacked portable build into an (unsigned) .msix for the Microsoft Store, which signs it itself.
#   make-msix.ps1 -Source <folder with vlz.exe> -Arch x64|arm64 -Out <file.msix>
# IdentityName, Publisher and PublisherDisplayName must match Partner Center > Product identity exactly. The defaults
# are placeholders: good for checking the package, refused by the Store.
param(
    [Parameter(Mandatory)] [string] $Source,
    [Parameter(Mandatory)] [ValidateSet('x64', 'arm64')] [string] $Arch,
    [Parameter(Mandatory)] [string] $Out,
    [string] $IdentityName = 'VLZ.Placeholder',
    [string] $Publisher = 'CN=VLZ-Placeholder',
    [string] $PublisherDisplayName = 'VLZ',
    [string] $DisplayName = 'VLZ Media Player'  # the name reserved in Partner Center; the Store refuses any other
)
$ErrorActionPreference = 'Stop'
$root = Split-Path (Split-Path (Split-Path $PSScriptRoot))
if (-not (Test-Path "$Source\vlz.exe")) { throw "No vlz.exe in $Source" }

# The executable must really be for this architecture (PE header, Machine field)
$pe = [IO.File]::ReadAllBytes((Resolve-Path "$Source\vlz.exe"))
$machine = [BitConverter]::ToUInt16($pe, [BitConverter]::ToInt32($pe, 0x3C) + 4)
$want = @{ x64 = 0x8664; arm64 = 0xAA64 }[$Arch]
if ($machine -ne $want) { throw ('vlz.exe is machine 0x{0:X4}, not {1}' -f $machine, $Arch) }

# A paid Store build must not contain DVD decryption (see store/README.md)
if (Get-ChildItem "$Source\plugins" -Recurse -Filter '*dvd*_plugin.dll' |
        Where-Object { [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($_.FullName)).Contains('DVDCSS_METHOD') }) {
    throw 'libdvdcss is linked into this build'
}

$stage = Join-Path ([IO.Path]::GetTempPath()) "vlz-msix-$Arch-$PID"
New-Item -ItemType Directory "$stage\Assets" -Force | Out-Null
try {
    # Development files and the installer's own files aren't part of the app
    robocopy $Source $stage /E /XD sdk NSIS helpers languages portable /XF *.a *.nsi *.nsh /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -ge 8) { throw "robocopy failed ($LASTEXITCODE)" }

    Add-Type -AssemblyName System.Drawing
    $icon = [Drawing.Image]::FromFile("$root\extras\vlz\brand\vlz-icon-512.png")
    foreach ($a in @(@('StoreLogo', 50), @('Square44x44Logo', 44), @('Square150x150Logo', 150),
                     @('Square44x44Logo.targetsize-44_altform-unplated', 44), @('Square44x44Logo.targetsize-256_altform-unplated', 256))) {
        $bmp = New-Object Drawing.Bitmap $a[1], $a[1]
        $g = [Drawing.Graphics]::FromImage($bmp)
        $g.InterpolationMode = 'HighQualityBicubic'
        $g.DrawImage($icon, 0, 0, $a[1], $a[1])
        $bmp.Save("$stage\Assets\$($a[0]).png", [Drawing.Imaging.ImageFormat]::Png)
        $g.Dispose(); $bmp.Dispose()
    }
    $icon.Dispose()

    # 0.3.0 -> 1.3.0.0: a Store version can't start with 0 and must end in .0; adding 1 keeps later ones higher
    $v = ((Get-Content "$root\extras\vlz\VERSION" -Raw).Trim() -split '-')[0].Split('.')
    $types = { param($list) ($list.Split(' ') | ForEach-Object { "              <uap:FileType>.$_</uap:FileType>" }) -join "`n" }
    $values = @{
        IDENTITY_NAME = $IdentityName; PUBLISHER = $Publisher; PUBLISHER_DISPLAY_NAME = $PublisherDisplayName
        DISPLAY_NAME = $DisplayName; ARCH = $Arch
        VERSION = '{0}.{1}.{2}.0' -f ([int]$v[0] + 1), $v[1], $v[2]
        VIDEO_TYPES = & $types '3g2 3gp asf avi divx f4v flv m2ts m2v m4v mkv mov mp4 mpeg mpg mts mxf ogm ogv rmvb ts vob webm wmv'
        AUDIO_TYPES = & $types 'aac ac3 aiff alac amr ape au dts flac m4a mka mp2 mp3 mpc oga ogg opus tta wav wma wv m3u m3u8 pls xspf cue'
    }
    $xml = Get-Content "$PSScriptRoot\AppxManifest.xml.in" -Raw
    foreach ($k in $values.Keys) {
        $val = if ($k -like '*_TYPES') { $values[$k] } else { [Security.SecurityElement]::Escape($values[$k]) }
        $xml = $xml.Replace("@$k@", $val)
    }
    [IO.File]::WriteAllText("$stage\AppxManifest.xml", $xml)

    $makeappx = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin\*\x64\makeappx.exe" |
        Sort-Object { [version]$_.Directory.Parent.Name } | Select-Object -Last 1
    if (-not $makeappx) { throw 'makeappx.exe not found: install the Windows SDK' }
    # /l would skip the checks: without it makeappx validates the manifest and every file it names
    $log = & $makeappx.FullName pack /o /h SHA256 /d $stage /p $Out
    if ($LASTEXITCODE) { $log | Select-Object -Last 15 | Out-Host; throw "makeappx failed ($LASTEXITCODE)" }
    '{0}  {1:N1} MB, {2} {3}' -f $Out, ((Get-Item $Out).Length / 1MB), $Arch, $values.VERSION
} finally {
    Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue
}
