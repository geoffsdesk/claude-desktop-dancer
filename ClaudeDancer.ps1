<#
  Claude Dancer - a pixel-art desktop mascot for Windows.
  Zero install: needs nothing but the PowerShell that ships with Windows 10/11.

  Run:        double-click Start-ClaudeDancer.vbs  (no console window)
  or:         powershell -ExecutionPolicy Bypass -File ClaudeDancer.ps1

  Right-click her for the menu. Left-drag to move. Double-click to make her cheer.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

# ---------------------------------------------------------------- paths ----
$script:Root = Join-Path $env:USERPROFILE '.claude-dancer'
if (-not (Test-Path $script:Root)) { New-Item -ItemType Directory -Force -Path $script:Root | Out-Null }
$script:StatusFile = Join-Path $script:Root 'status.txt'
$script:ConfigFile = Join-Path $script:Root 'config.json'
$script:LinesFile  = Join-Path $script:Root 'lines.txt'

# first run: seed the custom chatter file from the one shipped next to this script
$seed = Join-Path $PSScriptRoot 'lines.txt'
if ((Test-Path $seed) -and (-not (Test-Path $script:LinesFile))) {
    try { Copy-Item $seed $script:LinesFile -Force } catch { }
}

$script:cfg = @{ scale = 5; x = -1; y = -1; chatter = $true; topmost = $true }
if (Test-Path $script:ConfigFile) {
    try {
        $loaded = Get-Content $script:ConfigFile -Raw | ConvertFrom-Json
        foreach ($p in $loaded.PSObject.Properties) { $script:cfg[$p.Name] = $p.Value }
    } catch { }
}

function Save-Config {
    try { ($script:cfg | ConvertTo-Json -Compress) | Set-Content -Path $script:ConfigFile -Encoding UTF8 } catch { }
}

# -------------------------------------------------------------- palette ----
$script:PAL = New-Object System.Collections.Hashtable   # NOT @{} - literals are case-insensitive, 's' would clobber 'S'
$script:PAL['o'] = [System.Drawing.Color]::FromArgb(255, 42, 29, 24)
$script:PAL['s'] = [System.Drawing.Color]::FromArgb(255, 242, 201, 160)
$script:PAL['S'] = [System.Drawing.Color]::FromArgb(255, 217, 168, 124)
$script:PAL['h'] = [System.Drawing.Color]::FromArgb(255, 217, 119, 87)
$script:PAL['H'] = [System.Drawing.Color]::FromArgb(255, 181, 86, 60)
$script:PAL['k'] = [System.Drawing.Color]::FromArgb(255, 42, 29, 24)
$script:PAL['d'] = [System.Drawing.Color]::FromArgb(255, 250, 243, 236)
$script:PAL['D'] = [System.Drawing.Color]::FromArgb(255, 220, 205, 189)
$script:PAL['b'] = [System.Drawing.Color]::FromArgb(255, 51, 41, 42)
$script:PAL['B'] = [System.Drawing.Color]::FromArgb(255, 84, 69, 70)
$script:PAL['a'] = [System.Drawing.Color]::FromArgb(255, 217, 119, 87)
$script:PAL['w'] = [System.Drawing.Color]::FromArgb(255, 255, 255, 255)

# --------------------------------------------------------------- frames ----
# Each frame is one string; rows are separated by '/'. '.' means transparent.
$script:RAW = @{}
$script:RAW['dance'] = @(
'........................./........................./.........oooooo........../.......oohhhhhhoo......../......ohhhhhhhhhho......./.....ohhhhhhhhhhhho....../....ohhhhhhhhhhhhhho...../.....ohhssssssssHho....../.....ohhskssssksHho....../.....ohhssssssssHho....../.....ohhsssaasssHho....../.....ohhhssssssHhho....../......ohhssssssHho......./......oshhssssssho......./.......ossssssdDoooo...../........ossaddssssssoo.../........odaaadDooosssso../........oddaddDo..oossso./........oDddddDo....ooo../.......oDddddddDoo......./......oDdddddddddDo....../.......ooossossooo......./.........ossosso........./........obbsosbbo......../........obbo.obbo......../........obbo.obbo......../.......obBboobBbo......../.......obbbbobbbbo......./........oooo.oooo......../.........................',
'........................./........................./..........oooooo........./........oohhhhhhoo......./.......ohhhhhhhhhho....../......ohhhhhhhhhhhho...../.....ohhhhhhhhhhhhhho..../......ohhssssssssHho...../......ohhskssssksHho...../......ohhssssssssHho...../......ohhsssaasssHho...../......ohhhssssssHhho...../......oshhssssssHho....../.......oshhssssssho....../........ossssssdDooooo.../.........ossdadsssssssoo./..........odaaaDoooosssso/..........oddadDo...oooo./.........oDddddDo......../........oDddddddDoo....../.......oDdddddddddDo...../........ooossossooo....../.........ossoosso......../.........obboobbo......../.........obboobbo......../........oobboobbo......../.......obBbbobBbo......../.......obbbbobbbbo......./........oooo.oooo......../.........................',
'...........oooooo......../.........oohhhhhhoo....../........ohhhhhhhhhho...../.......ohhhhhhhhhhhho..../......ohhhhhhhhhhhhhho.../.......ohhssssssssHho..../.......ohhskssssksHho..../.......ohhssssssssHho..../.......ohhsssaasssHho..../......oshhhssssssHhho..../......osshhssssssHho...../......ossohhssssssho...../.......ossoossssooo....../........ossdddddDooooooo./.........ossdaddsssssssso/..........odaaadDooooooo./..........oddadDo......../.........oDdddddDo......./........oDdddddddDo....../.......oDdddddddddDo...../........ooossoossoo....../.........osssosso......../.........obboobbo......../.........obboobbo......../........oobboobbo......../.......obBbbobBbo......../.......obbbbobbbbo......./........oooo.oooo......../........................./.........................',
'..........oooooo........./........oohhhhhhoo......./.......ohhhhhhhhhho....../......ohhhhhhhhhhhho...../.....ohhhhhhhhhhhhhho..../......ohhssssssssHho...../......ohhskssssksHho...../......ohhssssssssHho...../.....oohhsssaasssHho...../....osshhhssssssHhho...../.....osshhssssssHho....../.....ossohhssssssho....../......ossoossssooooooooo./.......osssdddddDssssssso/........osssdadssssooooo./.........oodaaaDooo....../..........oddadDo......../.........oDddddDo......../........oDddddddDoo....../.......oDdddddddddDo...../........ooossossooo....../.........ossoosso......../.........obboobbo......../.........obboobbo......../........oobboobbo......../.......obBbbobBbo......../.......obbbbobbbbo......./........oooo.oooo......../........................./.........................',
'.........oooooo........../.......oohhhhhhoo......../......ohhhhhhhhhho......./.....ohhhhhhhhhhhho....../....ohhhhhhhhhhhhhho...../.....ohhssssssssHho....../.....ohhskssssksHho....../.....ohhssssssssHho....../....oohhsssaasssHho....../...osshhhssssssHhho....../...ossshhssssssHho......./....ossohhssssssho......./....osssoossssooooooooo../.....ossssdddddDssssssso./......oosssaddsssoooooo../........odaaadDoo......../........oddaddDo........./........oDddddDo........./.......oDddddddDoo......./......oDdddddddddDo....../.......ooossossooo......./.........ossosso........./........obbsosbbo......../........obbo.obbo......../........obbo.obbo......../.......obBboobBbo......../.......obbbbobbbbo......./........oooo.oooo......../........................./.........................',
'.......oooooo............/.....oohhhhhhoo........../....ohhhhhhhhhho........./...ohhhhhhhhhhhho......../..ohhhhhhhhhhhhhho......./...ohhssssssssHho......../...ohhskssssksHho......../...ohhssssssssHhoo......./...ohhsssaasssHhsso....../...ohhhssssssHhhsso....../....ohhssssssHhosso....../.....ohhsssssshssso....../......oossssooosso......./...ooooddddddDsso......../.oosssssssaddsso........./ossssooodaaaDoo........../.oooo..oddadDo.........../.......oDddddDo........../.....ooDddddddDo........./....oDdddddddddDo......../.....oooossossoo........./........ossoosso........./........obboobbo........./........obboobbo........./........obboobbo........./.......obBboobBbo......../.......obbbbobbbbo......./........oooo.oooo......../........................./.........................',
'......oooooo............./....oohhhhhhoo.........../...ohhhhhhhhhho........../..ohhhhhhhhhhhho........./.ohhhhhhhhhhhhhho......../..ohhssssssssHho........./..ohhskssssksHho........./..ohhssssssssHho........./..ohhsssaasssHhooo......./..ohhhssssssHhhosso....../...ohhssssssHhoosso....../....ohhsssssshoosso....../.....oossssoooosso......./.ooooooddddddDsso......../ossssssssdadDsso........./.ooooooddaaaDoo........../.......oddadDo.........../......oDdddddDo........../.....oDdddddddDo........./....oDdddddddddDo......../.....ooossoossoo........./........ossossso........./........obboobbo........./........obboobbo........./........obboobbo........./.......obBboobBbo......../.......obbbbobbbbo......./........oooo.oooo......../........................./.........................',
'........................./........................./.......oooooo............/.....oohhhhhhoo........../....ohhhhhhhhhho........./...ohhhhhhhhhhhho......../..ohhhhhhhhhhhhhho......./...ohhssssssssHho......../...ohhskssssksHho......../...ohhssssssssHhoooo...../...ohhsssaasssHhossso..../...ohhhssssssHhhosso...../....ohhssssssHhoosso...../.ooooohhsssssshosso....../osssssssssssdDssso......./.ooooossssaddssso......../......oodaaaDooo........./.......oddadDo.........../.......oDddddDo........../.....ooDddddddDo........./....oDdddddddddDo......../.....oooossossoo........./........ossoosso........./........obboobbo........./........obboobbo........./........obboobbo........./.......obBboobBbo......../.......obbbbobbbbo......./........oooo.oooo......../.........................'
)

$script:RAW['idle'] = @(
'.........oooooo........../.......oohhhhhhoo......../......ohhhhhhhhhho......./.....ohhhhhhhhhhhho....../....ohhhhhhhhhhhhhho...../.....ohhssssssssHho....../.....ohhskssssksHho....../.....ohhssssssssHho....../.....ohhsssaasssHho....../.....ohhhssssssHhho....../......ohhssssssHho......./.......ohhssssssho......./........oossssooo......../........oddddddDo......../........ossaddsso......../.......osssaadssso......./.......ossdaddDsso......./.......ossddddDsso......./......osssdddddssso....../......ossdddddddsso....../......ossossossosso....../......ossossossosso....../.......ooobbobbooo......./.........obbobbo........./........obbbobbbo......../.......obBboobBbo......../.......obbbbobbbbo......./........oooo.oooo......../........................./.........................',
'........................./........................./.........oooooo........../.......oohhhhhhoo......../......ohhhhhhhhhho......./.....ohhhhhhhhhhhho....../....ohhhhhhhhhhhhhho...../.....ohhssssssssHho....../.....ohhskssssksHho....../.....ohhssssssssHho....../.....ohhsssaasssHho....../.....ohhhssssssHhho....../......ohhssssssHho......./.......ohhssssssho......./........odssssdDo......../........osssaddsso......./........ossaaadsso......./.......osssdadDssso....../.......ossDddddDsso....../.......ossddddddsso....../......osssddddddsso....../......ossossoossssso...../.......ooossoossosso...../.........obboobbooo....../.........obboobbo......../.........obboobbo......../........obBbobBbo......../........obbbbbbbbo......./.........oooooooo......../.........................',
'.........oooooo........../.......oohhhhhhoo......../......ohhhhhhhhhho......./.....ohhhhhhhhhhhho....../....ohhhhhhhhhhhhhho...../.....ohhssssssssHho....../.....ohhskssssksHho....../.....ohhssssssssHho....../.....ohhsssaasssHho....../.....ohhhssssssHhho....../......ohhssssssHho......./.......ohhssssssho......./........oossssooo......../........oddddddDo......../........ossaddsso......../.......osssaadssso......./.......ossdaddDsso......./.......ossddddDsso......./......osssdddddssso....../......ossdddddddsso....../......ossossossosso....../......ossossossosso....../.......ooobbobbooo......./.........obbobbo........./........obbbobbbo......../.......obBboobBbo......../.......obbbbobbbbo......./........oooo.oooo......../........................./.........................',
'........oooooo.........../......oohhhhhhoo........./.....ohhhhhhhhhho......../....ohhhhhhhhhhhho......./...ohhhhhhhhhhhhhho....../....ohhssssssssHho......./....ohhskssssksHho......./....ohhssssssssHho......./....ohhsssaasssHho......./....ohhhssssssHhho......./.....ohhssssssHho......../......ohhssssssho......../.......oossssooo........./.......oddddddDo........./.......ossdadssso......../.......ossaaaDsso......../......osssdadDssso......./......ossddddDosso......./......ossddddddsso......./.....oDssddddddssso....../.....osssssoossosso....../.....ossossoossooo......./......ooobboobbo........./........obboobbo........./........obboobbo........./.......obBbobBbo........./.......obbbbbbbbo......../........oooooooo........./........................./.........................'
)

$script:RAW['think'] = @(
'........oooooo.........../......oohhhhhhoo........./.....ohhhhhhhhhho......../....ohhhhhhhhhhhho......./...ohhhhhhhhhhhhhho....../....ohhssssssssHho......./....ohhskssssksHho......./....ohhssssssssHho......./....ohhsssaasssHho......./....ohhhssssssHhho......./.....ohhssssssHho......../......ohhssssssho......../.......oossssooo........./.......oddddddDooo......./.......ossdadDsssso....../.......ossaaaDsssso....../......osssdadDossso....../......ossdddddDssso....../......ossddddddDoo......./.....oDssdddddddDo......./.....ossossoossoo......../.....ossossoosso........./......ooobbo.obbo......../........obbo.obbo......../........obbo.obbo......../.......obBbo.obBbo......./.......obbbboobbbbo....../........oooo..oooo......./........................./.........................',
'........oooooo.........../......oohhhhhhoo........./.....ohhhhhhhhhho......../....ohhhhhhhhhhhho......./...ohhhhhhhhhhhhhho....../....ohhssssssssHho......./....ohhskssssksHho......./....ohhssssssssHho......./....ohhsssaasssHho......./....ohhhssssssHhho......./.....ohhssssssHho......../......ohhssssssho......../.......oossssooo........./.......oddddddDooo......./.......ossdadDsssso....../.......ossaaaDsssso....../......osssdadDossso....../......ossdddddDssso....../......ossddddddDoo......./.....oDssdddddddDo......./.....ossossoossoo......../.....ossossoosso........./......ooobboobbo........./........obboobbo........./........obboobbo........./.......obBbobBbo........./.......obbbbbbbbo......../........oooooooo........./........................./.........................',
'........oooooo.........../......oohhhhhhoo........./.....ohhhhhhhhhho......../....ohhhhhhhhhhhho......./...ohhhhhhhhhhhhhho....../....ohhssssssssHho......./....ohhskssssksHho......./....ohhssssssssHho......./....ohhsssaasssHho......./....ohhhssssssHhho......./.....ohhssssssHho......../......ohhssssssho......../.......oossssooo........./.......oddddddDooo......./.......ossdadDsssso....../.......ossaaaDsssso....../......osssdadDossso....../......ossdddddDssso....../......ossddddddDoo......./.....oDssdddddddDo......./.....ossossoossoo......../.....ossossoosso........./......ooobbo.obbo......../........obbo.obbo......../........obbo.obbo......../.......obBbo.obBbo......./.......obbbboobbbbo....../........oooo..oooo......./........................./.........................',
'........oooooo.........../......oohhhhhhoo........./.....ohhhhhhhhhho......../....ohhhhhhhhhhhho......./...ohhhhhhhhhhhhhho....../....ohhssssssssHho......./....ohhskssssksHho......./....ohhssssssssHho......./....ohhsssaasssHho......./....ohhhssssssHhho......./.....ohhssssssHho......../......ohhssssssho......../.......oossssooo........./.......oddddddDooo......./.......ossdadDsssso....../.......ossaaaDsssso....../......osssdadDossso....../......ossdddddDssso....../......ossddddddDoo......./.....oDssdddddddDo......./.....ossossoossoo......../.....ossossoosso........./......ooobboobbo........./........obboobbo........./........obboobbo........./.......obBbobBbo........./.......obbbbbbbbo......../........oooooooo........./........................./.........................'
)

$script:RAW['cheer'] = @(
'.........oooooo........../.......oohhhhhhoo......../......ohhhhhhhhhho......./.....ohhhhhhhhhhhho....../....ohhhhhhhhhhhhhho...../.....ohhssssssssHho....../.....ohhskssssksHho....../.....ohhssssssssHhoo...../....oshhsssaasssHhsso..../....oshhhssssssHhhsso..../.....oshhssssssHhsso...../.....osshhsssssshsso...../.....osssossssoossso...../......osssdddddssso....../.......oossaddssoo......./........odaaadDo........./........oddaddDo........./........oDddddDo........./.......oDddddddDoo......./......oDdddddddddDo....../.......ooossossooo......./.........ossosso........./........obbsosbbo......../........obbo.obbo......../........obbo.obbo......../.......obBboobBbo......../.......obbbbobbbbo......./........oooo.oooo......../........................./.........................',
'....ohhhhhhhhhhhhhho...../.....ohhssssssssHho....../.....ohhskssssksHho....../.....ohhssssssssHho....../.....ohhsssaasssHho....../.....ohhhssssssHhho....../.....oshhssssssHhsso...../......oshhsssssshso....../......ossossssoosso....../......ossooooo.osso....../......osssooooossso....../.......ossdddddsso......./........ossaddsso......../........odaaadDo........./........oddaddDo........./........oDddddDo........./.......oDddddddDoo......./......oDdddddddddDo....../.......oosssosssoo......./........osso.osso......../........obbo.obbo......../......oobbbo.obbbo......./.....obBbbo...obBoo....../.....obbbbo...obbbbo...../......oooo.....oooo....../........................./........................./........................./........................./.........................',
'....ohhhhhhhhhhhhhho...../.....ohhssssssssHho....../.....ohhskssssksHho....../.....ohhssssssssHho....../.....ohhsssaasssHho....../.....ohhhssssssHhho....../.....oshhssssssHhsso...../......oshhsssssshso....../......ossossssoosso....../......ossooooo.osso....../......osssooooossso....../.......ossdddddsso......./........ossaddsso......../........odaaadDo........./........oddaddDo........./........oDddddDo........./.......oDddddddDoo......./......oDdddddddddDo....../.......oosssosssoo......./........osso.osso......../........obbo.obbo......../......oobbbo.obbbo......./.....obBbbo...obBoo....../.....obbbbo...obbbbo...../......oooo.....oooo....../........................./........................./........................./........................./.........................',
'....ohhhhhhhhhhhhhho...../.....ohhssssssssHho....../.....ohhskssssksHho....../.....ohhssssssssHho....../.....ohhsssaasssHho....../.....ohhhssssssHhhoo...../....osshhssssssHhosso..../....ossshhsssssshssso..../.....ossoossssooosso...../.....osso.oooo..osso...../.....osssooooooossso...../......osssdddddssso....../.......oossaddssoo......./........odaaadDo........./........oddaddDo........./........oDddddDo........./.......oDddddddDoo......./......oDdddddddddDo....../.......oosssosssoo......./........osso.osso......../........obbo.obbo......../......oobbbo.obbbo......./.....obBbbo...obBoo....../.....obbbbo...obbbbo...../......oooo.....oooo....../........................./........................./........................./........................./.........................',
'.........oooooo........../.......oohhhhhhoo......../......ohhhhhhhhhho......./.....ohhhhhhhhhhhho....../....ohhhhhhhhhhhhhho...../.....ohhssssssssHho....../.....ohhskssssksHho....../.....ohhssssssssHho....../....oohhsssaasssHhooo..../...osshhhssssssHhhssso.../....osshhssssssHhosso..../....ossohhsssssshosso..../.....ossoossssooosso...../......osssdddddssso....../.......osssaddssso......./........odaaadDoo......../........oddaddDo........./........oDddddDo........./.......oDddddddDoo......./......oDdddddddddDo....../.......ooossossooo......./.........ossosso........./........obbsosbbo......../........obbo.obbo......../........obbo.obbo......../.......obBboobBbo......../.......obbbbobbbbo......./........oooo.oooo......../........................./.........................',
'.........oooooo........../.......oohhhhhhoo......../......ohhhhhhhhhho......./.....ohhhhhhhhhhhho....../....ohhhhhhhhhhhhhho...../.....ohhssssssssHho....../.....ohhskssssksHho....../.....ohhssssssssHho....../....oohhsssaasssHhooo..../...osshhhssssssHhhssso.../....osshhssssssHhosso..../....ossohhsssssshosso..../.....ossoossssooosso...../......osssdddddssso....../.......osssaddssso......./........odaaadDoo......../........oddaddDo........./........oDddddDo........./.......oDddddddDoo......./......oDdddddddddDo....../.......ooossossooo......./.........ossosso........./........obbsosbbo......../........obbo.obbo......../........obbo.obbo......../.......obBboobBbo......../.......obbbbobbbbo......./........oooo.oooo......../........................./.........................'
)

$script:RAW['sleep'] = @(
'........................./........................./........................./........................./........................./.........oooooo........../.......oohhhhhhoo......../......ohhhhhhhhhho......./.....ohhhhhhhhhhhho....../....ohhhhhhhhhhhhhho...../.....ohhssssssssHho....../.....ohhskksskksHho....../.....ohhssssssssHho....../.....ohhssoossssHho....../.....ohhhssssssHhho....../......ohhssssssHho......./.......ohhssssssho......./........ossssssso......../.......osssaadssso......./.......ossdaddDsso......./......osssddddDssso....../......ossddddddDsso....../......ossdddddddsso....../.....osssossossossso...../.....ossoossossoosso...../......ooobbsosbbooo....../........obbo.obbo......../........obbo.obbo......../.......obBboobBbo......../.......obbbbobbbbo.......',
'........................./........................./........................./........................./........................./........................./........................./.........oooooo........../.......oohhhhhhoo......../......ohhhhhhhhhho......./.....ohhhhhhhhhhhho....../....ohhhhhhhhhhhhhho...../.....ohhssssssssHho....../.....ohhskksskksHho....../.....ohhssssssssHho....../.....ohhssoossssHho....../.....ohhhssssssHhho....../......ohhssssssHho......./.......ohhssssssho......./.......ossssssssso......./.......ossdaddDsso......./......osssddddDssso....../......ossddddddDsso....../......ossdddddddsso....../.....osssossossossso...../.....ossoossossoosso...../......ooobbsosbbooo....../........obbo.obbo......../........obbo.obbo......../.......obBboobBbo........'
)

# state name -> which frame set to play and how fast
$script:STATES = @{
    'idle'    = @{ set = 'idle';  ms = 260 }
    'dance'   = @{ set = 'dance'; ms = 105 }
    'party'   = @{ set = 'dance'; ms = 70  }
    'think'   = @{ set = 'think'; ms = 220 }
    'working' = @{ set = 'think'; ms = 160 }
    'busy'    = @{ set = 'think'; ms = 160 }
    'cheer'   = @{ set = 'cheer'; ms = 110 }
    'done'    = @{ set = 'cheer'; ms = 110 }
    'sleep'   = @{ set = 'sleep'; ms = 900 }
    'away'    = @{ set = 'sleep'; ms = 900 }
}

$script:CHATTER = @(
    'i am dancing in your taskbar',
    'still here. still dancing.',
    'ship it',
    'that build looked fine to me',
    'no notes',
    'go drink some water',
    'i have no idea what time it is',
    'you have been staring at that for a while',
    'context window feels roomy today',
    'boop'
)
if (Test-Path $script:LinesFile) {
    try {
        $custom = Get-Content $script:LinesFile | Where-Object { $_.Trim() -ne '' -and -not $_.StartsWith('#') }
        if ($custom.Count -gt 0) { $script:CHATTER = $custom }
    } catch { }
}

# ------------------------------------------------------------- bitmaps -----
function New-FrameBitmap([string]$data) {
    $rows = $data.Split('/')
    $h = $rows.Count
    $w = $rows[0].Length
    $bmp = New-Object System.Drawing.Bitmap($w, $h, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    for ($y = 0; $y -lt $h; $y++) {
        $row = $rows[$y]
        for ($x = 0; $x -lt $w; $x++) {
            $c = [string]$row[$x]
            if ($c -ne '.') {
                $col = $script:PAL[$c]
                if ($col) { $bmp.SetPixel($x, $y, $col) }
            }
        }
    }
    return $bmp
}

$script:SETS = @{}
foreach ($key in $script:RAW.Keys) {
    $list = New-Object System.Collections.ArrayList
    foreach ($f in $script:RAW[$key]) { [void]$list.Add((New-FrameBitmap $f)) }
    $script:SETS[$key] = $list
}
$script:SpriteW = $script:SETS['idle'][0].Width
$script:SpriteH = $script:SETS['idle'][0].Height

# --------------------------------------------------------- mutable state ---
$script:state       = 'dance'
$script:autoState   = $true          # follow the status file
$script:frame       = 0
$script:bubbleText  = ''
$script:bubbleUntil = [datetime]::MinValue
$script:revertTo    = $null
$script:revertAt    = [datetime]::MaxValue
$script:lastStamp   = [datetime]::MinValue
if (Test-Path $script:StatusFile) {
    try { $script:lastStamp = (Get-Item $script:StatusFile).LastWriteTimeUtc } catch { }
}
$script:nextChatter = (Get-Date).AddSeconds((Get-Random -Minimum 40 -Maximum 100))
$script:dragging    = $false
$script:dragOrigin  = New-Object System.Drawing.Point(0, 0)

$BubbleH  = 72
$KeyColor = [System.Drawing.Color]::FromArgb(255, 255, 0, 255)

# ----------------------------------------------------------------- form ----
$form = New-Object System.Windows.Forms.Form
$form.FormBorderStyle = 'None'
$form.ShowInTaskbar   = $false
$form.TopMost         = [bool]$script:cfg.topmost
$form.BackColor       = $KeyColor
$form.TransparencyKey = $KeyColor
$form.StartPosition   = 'Manual'
$form.Text            = 'Claude Dancer'
$form.GetType().GetProperty('DoubleBuffered', [System.Reflection.BindingFlags]'Instance,NonPublic').SetValue($form, $true, $null)

function Set-FormSize {
    $w = [Math]::Max(($script:SpriteW * [int]$script:cfg.scale) + 40, 210)
    $h = ($script:SpriteH * [int]$script:cfg.scale) + $BubbleH
    $form.Size = New-Object System.Drawing.Size($w, $h)
}
Set-FormSize

$wa = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
if ([int]$script:cfg.x -lt 0 -or [int]$script:cfg.y -lt 0) {
    $script:cfg.x = $wa.Right - $form.Width - 30
    $script:cfg.y = $wa.Bottom - $form.Height
}
$form.Location = New-Object System.Drawing.Point([int]$script:cfg.x, [int]$script:cfg.y)

# ---------------------------------------------------------------- paint ----
$form.Add_Paint({
    param($sender, $e)
    $g = $e.Graphics
    $g.InterpolationMode  = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
    $g.PixelOffsetMode    = [System.Drawing.Drawing2D.PixelOffsetMode]::Half
    $g.SmoothingMode      = [System.Drawing.Drawing2D.SmoothingMode]::None

    $sc  = [int]$script:cfg.scale
    $set = $script:SETS[$script:STATES[$script:state].set]
    if (-not $set) { $set = $script:SETS['idle'] }
    $bmp = $set[$script:frame % $set.Count]

    $dw = $script:SpriteW * $sc
    $dh = $script:SpriteH * $sc
    $dx = [int](($form.Width - $dw) / 2)
    $dy = $form.Height - $dh
    $g.DrawImage($bmp, $dx, $dy, $dw, $dh)

    if ($script:bubbleText -ne '' -and (Get-Date) -lt $script:bubbleUntil) {
        $font = New-Object System.Drawing.Font('Consolas', 9, [System.Drawing.FontStyle]::Bold)
        $maxW = $form.Width - 16
        $sz   = $g.MeasureString($script:bubbleText, $font, $maxW)
        $bw   = [int]$sz.Width + 14
        $bh   = [int]$sz.Height + 10
        $bx   = [int](($form.Width - $bw) / 2)
        $by   = [int]($dy - $bh - 8)
        if ($by -lt 0) { $by = 0 }

        $fill   = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 250, 243, 236))
        $ink    = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 42, 29, 24))
        $pen    = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 42, 29, 24)), 2
        $g.FillRectangle($fill, $bx, $by, $bw, $bh)
        $g.DrawRectangle($pen, $bx, $by, $bw, $bh)
        # little pixel tail pointing at her head
        $tx = [int]($form.Width / 2) - 3
        $g.FillRectangle($fill, $tx, $by + $bh, 7, 4)
        $g.FillRectangle($fill, $tx + 2, $by + $bh + 4, 3, 3)
        $g.DrawLine($pen, $tx, $by + $bh + 4, $tx + 2, $by + $bh + 6)
        $g.DrawLine($pen, $tx + 7, $by + $bh + 4, $tx + 5, $by + $bh + 6)

        $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::SingleBitPerPixelGridFit
        $rect = New-Object System.Drawing.RectangleF(($bx + 7), ($by + 5), ($bw - 12), ($bh - 8))
        $g.DrawString($script:bubbleText, $font, $ink, $rect)

        $fill.Dispose(); $ink.Dispose(); $pen.Dispose(); $font.Dispose()
    }
})

function Show-Bubble([string]$text, [int]$seconds = 6) {
    if ($text -eq $null -or $text.Trim() -eq '') { return }
    $script:bubbleText  = $text.Trim()
    $script:bubbleUntil = (Get-Date).AddSeconds($seconds)
    $form.Invalidate()
}

function Set-State([string]$name, [switch]$Temporary, [int]$Seconds = 8) {
    if (-not $script:STATES.ContainsKey($name)) { $name = 'idle' }
    if ($Temporary) {
        if (-not $script:revertTo) { $script:revertTo = $script:state }
        $script:revertAt = (Get-Date).AddSeconds($Seconds)
    } else {
        $script:revertTo = $null
        $script:revertAt = [datetime]::MaxValue
    }
    $script:state = $name
    $script:frame = 0
    $script:timer.Interval = [int]$script:STATES[$name].ms
    $form.Invalidate()
}

# ------------------------------------------------------------ status file --
function Read-Status {
    if (-not (Test-Path $script:StatusFile)) { return }
    try {
        $stamp = (Get-Item $script:StatusFile).LastWriteTimeUtc
        if ($stamp -le $script:lastStamp) { return }
        $raw = (Get-Content $script:StatusFile -Raw)
        if (-not $raw) { return }
        $raw = $raw.Trim()
        if ($raw -eq '') { return }
        # only now is the write definitely complete - a truncate-then-write can
        # otherwise let us mark an update consumed that we never actually saw
        $script:lastStamp = $stamp

        $stateWord = ''
        $message   = ''
        if ($raw.Contains('|')) {
            $parts = $raw.Split([char[]]'|', 2)
            $stateWord = $parts[0].Trim().ToLower()
            $message   = $parts[1].Trim()
        } else {
            $lines = $raw -split "`r?`n"
            $stateWord = $lines[0].Trim().ToLower()
            if ($lines.Count -gt 1) { $message = ($lines[1..($lines.Count - 1)] -join ' ').Trim() }
        }

        if ($script:autoState -and $script:STATES.ContainsKey($stateWord)) {
            if ($stateWord -eq 'done' -or $stateWord -eq 'cheer') {
                Set-State $stateWord -Temporary -Seconds 10
            } else {
                Set-State $stateWord
            }
        } elseif ((-not $script:STATES.ContainsKey($stateWord)) -and $message -eq '' -and $stateWord -ne '') {
            # no known state word -> treat the whole thing as something to say
            $message = $raw
        }
        if ($message -ne '') { Show-Bubble $message 12 }
    } catch { }
}

# ---------------------------------------------------------------- timers ---
$script:timer = New-Object System.Windows.Forms.Timer
$script:timer.Interval = 105
$script:timer.Add_Tick({
    $script:frame++
    if ($script:revertTo -and (Get-Date) -gt $script:revertAt) {
        $back = $script:revertTo
        $script:revertTo = $null
        Set-State $back
    }
    if ($script:bubbleText -ne '' -and (Get-Date) -ge $script:bubbleUntil) { $script:bubbleText = '' }
    $form.Invalidate()
})
$script:timer.Start()

$script:poll = New-Object System.Windows.Forms.Timer
$script:poll.Interval = 1000
$script:poll.Add_Tick({
    Read-Status
    if ($script:cfg.chatter -and (Get-Date) -gt $script:nextChatter) {
        $script:nextChatter = (Get-Date).AddSeconds((Get-Random -Minimum 60 -Maximum 180))
        if ($script:bubbleText -eq '') {
            Show-Bubble ($script:CHATTER | Get-Random) 6
        }
    }
})
$script:poll.Start()

# ------------------------------------------------------------ interaction --
$form.Add_MouseDown({
    param($sender, $e)
    if ($e.Button -eq [System.Windows.Forms.MouseButtons]::Left) {
        $script:dragging = $true
        $script:dragOrigin = New-Object System.Drawing.Point($e.X, $e.Y)
    }
})
$form.Add_MouseMove({
    param($sender, $e)
    if ($script:dragging) {
        $p = [System.Windows.Forms.Cursor]::Position
        $form.Location = New-Object System.Drawing.Point(($p.X - $script:dragOrigin.X), ($p.Y - $script:dragOrigin.Y))
    }
})
$form.Add_MouseUp({
    param($sender, $e)
    if ($script:dragging) {
        $script:dragging = $false
        $script:cfg.x = $form.Location.X
        $script:cfg.y = $form.Location.Y
        Save-Config
    }
})
$form.Add_DoubleClick({ Set-State 'cheer' -Temporary -Seconds 6 })

# ------------------------------------------------------------------ menu ---
$menu = New-Object System.Windows.Forms.ContextMenuStrip

function Add-MenuItem($parent, [string]$text, [scriptblock]$action) {
    $mi = New-Object System.Windows.Forms.ToolStripMenuItem($text)
    if ($action) { $mi.Add_Click($action) }
    [void]$parent.Items.Add($mi)
    return $mi
}

$mMood = New-Object System.Windows.Forms.ToolStripMenuItem('Mood')
foreach ($m in @('dance', 'party', 'idle', 'think', 'cheer', 'sleep')) {
    $item = New-Object System.Windows.Forms.ToolStripMenuItem($m)
    $item.Tag = $m
    $item.Add_Click({
        $script:autoState = $false
        $mAuto.Checked = $false
        Set-State $this.Tag
    })
    [void]$mMood.DropDownItems.Add($item)
}
[void]$mMood.DropDownItems.Add((New-Object System.Windows.Forms.ToolStripSeparator))
$mAuto = New-Object System.Windows.Forms.ToolStripMenuItem('Follow status file')
$mAuto.CheckOnClick = $true
$mAuto.Checked = $true
$mAuto.Add_Click({ $script:autoState = $this.Checked })
[void]$mMood.DropDownItems.Add($mAuto)
[void]$menu.Items.Add($mMood)

$mSize = New-Object System.Windows.Forms.ToolStripMenuItem('Size')
foreach ($s in @(3, 4, 5, 6, 8, 10)) {
    $item = New-Object System.Windows.Forms.ToolStripMenuItem("${s}x")
    $item.Tag = $s
    $item.Add_Click({
        $bottom = $form.Location.Y + $form.Height
        $centre = $form.Location.X + ($form.Width / 2)
        $script:cfg.scale = [int]$this.Tag
        Set-FormSize
        $form.Location = New-Object System.Drawing.Point([int]($centre - $form.Width / 2), [int]($bottom - $form.Height))
        $script:cfg.x = $form.Location.X
        $script:cfg.y = $form.Location.Y
        Save-Config
        $form.Invalidate()
    })
    [void]$mSize.DropDownItems.Add($item)
}
[void]$menu.Items.Add($mSize)

$mChat = New-Object System.Windows.Forms.ToolStripMenuItem('Random chatter')
$mChat.CheckOnClick = $true
$mChat.Checked = [bool]$script:cfg.chatter
$mChat.Add_Click({ $script:cfg.chatter = $this.Checked; Save-Config })
[void]$menu.Items.Add($mChat)

$mTop = New-Object System.Windows.Forms.ToolStripMenuItem('Always on top')
$mTop.CheckOnClick = $true
$mTop.Checked = [bool]$script:cfg.topmost
$mTop.Add_Click({ $script:cfg.topmost = $this.Checked; $form.TopMost = $this.Checked; Save-Config })
[void]$menu.Items.Add($mTop)

[void]$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))

Add-MenuItem $menu 'Snap to bottom right' {
    $wa = [System.Windows.Forms.Screen]::FromPoint([System.Windows.Forms.Cursor]::Position).WorkingArea
    $form.Location = New-Object System.Drawing.Point(($wa.Right - $form.Width - 30), ($wa.Bottom - $form.Height))
    $script:cfg.x = $form.Location.X; $script:cfg.y = $form.Location.Y; Save-Config
} | Out-Null

Add-MenuItem $menu 'Open her folder' {
    Invoke-Item $script:Root
} | Out-Null

Add-MenuItem $menu 'Say something' {
    Show-Bubble ($script:CHATTER | Get-Random) 8
} | Out-Null

[void]$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))
Add-MenuItem $menu 'Quit' { $form.Close() } | Out-Null

$form.ContextMenuStrip = $menu

# ------------------------------------------------------------- tray icon ---
$icon = New-Object System.Drawing.Bitmap(16, 16)
$ig = [System.Drawing.Graphics]::FromImage($icon)
$ig.Clear([System.Drawing.Color]::Transparent)
$sb = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 217, 119, 87))
$ig.FillRectangle($sb, 7, 2, 2, 12)
$ig.FillRectangle($sb, 2, 7, 12, 2)
$ig.Dispose(); $sb.Dispose()
$tray = New-Object System.Windows.Forms.NotifyIcon
$tray.Icon = [System.Drawing.Icon]::FromHandle($icon.GetHicon())
$tray.Text = 'Claude Dancer'
$tray.Visible = $true
$tray.ContextMenuStrip = $menu
$tray.Add_MouseDoubleClick({
    $form.Visible = -not $form.Visible
})

$form.Add_FormClosing({
    $script:timer.Stop()
    $script:poll.Stop()
    $tray.Visible = $false
    $tray.Dispose()
    Save-Config
})

# greet, then go
Show-Bubble 'claude, reporting for duty' 6
Set-State 'dance'
[void]$form.Show()
[System.Windows.Forms.Application]::Run($form)
