param(
    [int]$ProjectNumber = 1,
    [string]$Owner = "PitereQ767",
    [string]$Repo = "elprofesoriqo/rpi",
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)

function Rest-Api {
    param([string]$Method, [string]$Path, $BodyObj = $null)
    $argsList = @("api", "-X", $Method, "-H", "X-GitHub-Api-Version: 2022-11-28", $Path)
    if ($null -ne $BodyObj) {
        $json = $BodyObj | ConvertTo-Json -Depth 10 -Compress
        $tmp = Join-Path $env:TEMP "rankit-rest-body.json"
        [System.IO.File]::WriteAllText($tmp, $json, $utf8NoBom)
        $argsList += @("--input", $tmp)
    }
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $out = & gh @argsList 2>&1
    $code = $LASTEXITCODE
    $ErrorActionPreference = $prev
    $txt = ($out | ForEach-Object { "$_" }) -join "`n"
    if ($code -ne 0) { throw ("Blad REST ($code) $Method ${Path}:`n$txt") }
    return ($txt | ConvertFrom-Json)
}

$meta = [ordered]@{
    "PB-01" = @{ type = "F";  moscow = "Must (P1)";   bv = 100; sp = 5; plan = "Sprint 1"; hrs = 12 }
    "PB-02" = @{ type = "F";  moscow = "Must (P1)";   bv = 95;  sp = 5; plan = "Sprint 1"; hrs = 9  }
    "PB-03" = @{ type = "F";  moscow = "Must (P1)";   bv = 95;  sp = 5; plan = "Sprint 1"; hrs = 10 }
    "PB-04" = @{ type = "F";  moscow = "Must (P1)";   bv = 90;  sp = 3; plan = "Sprint 1"; hrs = 8  }
    "PB-05" = @{ type = "F";  moscow = "Must (P1)";   bv = 85;  sp = 2; plan = "Sprint 1"; hrs = 5  }
    "PB-06" = @{ type = "NF"; moscow = "Must (P1)";   bv = 80;  sp = 3; plan = "Sprint 1"; hrs = 7  }
    "PB-07" = @{ type = "NF"; moscow = "Must (P1)";   bv = 80;  sp = 3; plan = "Sprint 1"; hrs = 5  }
    "PB-08" = @{ type = "F";  moscow = "Must (P1)";   bv = 85;  sp = 8; plan = "Sprint 2"; hrs = $null }
    "PB-09" = @{ type = "F";  moscow = "Should (P2)"; bv = 75;  sp = 3; plan = "Sprint 2"; hrs = $null }
    "PB-10" = @{ type = "F";  moscow = "Should (P2)"; bv = 70;  sp = 3; plan = "Sprint 2"; hrs = $null }
    "PB-11" = @{ type = "F";  moscow = "Should (P2)"; bv = 65;  sp = 3; plan = "Sprint 2"; hrs = $null }
    "PB-12" = @{ type = "F";  moscow = "Should (P2)"; bv = 60;  sp = 3; plan = "Sprint 3"; hrs = $null }
    "PB-13" = @{ type = "F";  moscow = "Should (P2)"; bv = 60;  sp = 2; plan = "Sprint 3"; hrs = $null }
    "PB-14" = @{ type = "F";  moscow = "Could (P3)";  bv = 50;  sp = 5; plan = "Sprint 3"; hrs = $null }
    "PB-15" = @{ type = "F";  moscow = "Could (P3)";  bv = 45;  sp = 3; plan = "Sprint 3"; hrs = $null }
    "PB-16" = @{ type = "NF"; moscow = "Could (P3)";  bv = 40;  sp = 3; plan = "Sprint 3"; hrs = $null }
    "PB-17" = @{ type = "F";  moscow = "Won't (P4)";  bv = 25;  sp = 5; plan = "Poza MVP"; hrs = $null }
}

if ($DryRun) {
    Write-Host "[DRY-RUN] Projects v2 REST API -> $Owner/projects/$ProjectNumber <- $Repo (17 items)" -ForegroundColor Cyan
    exit 0
}

$base = "/users/$Owner/projectsV2/$ProjectNumber"
$fieldsList = Rest-Api "GET" "$base/fields"
$fMap = @{}
foreach ($f in $fieldsList) {
    $oMap = @{}
    if ($f.PSObject.Properties["options"] -and $f.options) {
        foreach ($o in $f.options) {
            $oName = if ($o.name -is [string]) { $o.name } else { $o.name.raw }
            $oMap[$oName] = $o.id
        }
    }
    $fMap[$f.name] = @{ id = [long]$f.id; options = $oMap }
}

$issues = Rest-Api "GET" "/repos/$Repo/issues?state=all&per_page=50"
$existingItems = Rest-Api "GET" "$base/items?per_page=50"
$itemByPb = @{}
foreach ($it in $existingItems) {
    if ($it.content -and $it.content.title -match '^\[(PB-\d{2})\]') { $itemByPb[$Matches[1]] = [long]$it.id }
}
$issueByPb = @{}
foreach ($iss in $issues) {
    if ($iss.PSObject.Properties["pull_request"] -and $iss.pull_request) { continue }
    if ($iss.title -match '^\[(PB-\d{2})\]') { $issueByPb[$Matches[1]] = [long]$iss.id }
}

foreach ($pbId in $meta.Keys) {
    $m = $meta[$pbId]
    if (-not $itemByPb.ContainsKey($pbId)) {
        $addR = Rest-Api "POST" "$base/items" @{ type = "Issue"; id = $issueByPb[$pbId] }
        $itemByPb[$pbId] = [long]$addR.id
    }
    $itemId = $itemByPb[$pbId]
    $pf = @(
        @{ id = $fMap["PB ID"].id;          value = $pbId },
        @{ id = $fMap["Business Value"].id; value = $m.bv },
        @{ id = $fMap["Story Points"].id;   value = $m.sp },
        @{ id = $fMap["Plan"].id;           value = $fMap["Plan"].options[$m.plan] }
    )
    if ($fMap.ContainsKey("Typ"))    { $pf += @{ id = $fMap["Typ"].id;    value = $fMap["Typ"].options[$m.type] } }
    if ($fMap.ContainsKey("MoSCoW")) { $pf += @{ id = $fMap["MoSCoW"].id; value = $fMap["MoSCoW"].options[$m.moscow] } }
    if ($null -ne $m.hrs) {
        $pf += @{ id = $fMap["Estimate (h)"].id; value = $m.hrs }
        if ($fMap.ContainsKey("Status") -and $fMap["Status"].options.ContainsKey("Todo")) {
            $pf += @{ id = $fMap["Status"].id; value = $fMap["Status"].options["Todo"] }
        }
    }
    Rest-Api "PATCH" "$base/items/$itemId" @{ fields = $pf } | Out-Null
    Write-Host ("OK " + $pbId + " -> " + $m.type + " | " + $m.moscow + " | BV=" + $m.bv + " | SP=" + $m.sp + " | " + $m.plan) -ForegroundColor Green
}
