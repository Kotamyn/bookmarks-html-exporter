param (
    [string]$InputPath = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Bookmarks",
    [string]$OutputPath = "$env:USERPROFILE\Desktop\Edge_Bookmarks.html",
    [switch]$SkipIcons
)

if (!(Test-Path $InputPath)) { 
    Write-Host "File not found: $InputPath" -ForegroundColor Red
    exit 
}

Write-Host "Reading file: $InputPath" -ForegroundColor Cyan
$content = [System.IO.File]::ReadAllText($InputPath, [System.Text.Encoding]::UTF8)

# --- Step 1: Extract URLs and names ---
Write-Host "Extracting bookmarks..." -ForegroundColor Cyan
$urlPattern = '(https?://[^\s"\\]+)'
$matches = [regex]::Matches($content, $urlPattern)

$bookmarks = @()
$seen = @{}
foreach ($match in $matches) {
    $url = $match.Value.TrimEnd('",}')
    if ($seen.ContainsKey($url)) { continue }
    $seen[$url] = $true
    
    $contextStart = [Math]::Max(0, $match.Index - 500)
    $contextLength = [Math]::Min(1500, $content.Length - $contextStart)
    $context = $content.Substring($contextStart, $contextLength)
    
    $nameMatch = [regex]::Match($context, '"name"\s*:\s*"([^"]+)"')
    $name = if ($nameMatch.Success) { $nameMatch.Groups[1].Value } else { $url }
    
    $name = [regex]::Replace($name, '\\u([0-9a-fA-F]{4})', {
        param($m)
        [char]::ConvertFromUtf32([Convert]::ToInt32($m.Groups[1].Value, 16))
    })
    
    $bookmarks += [PSCustomObject]@{
        Name = $name
        Url  = $url
        Icon = ""
    }
}

Write-Host "Found $($bookmarks.Count) unique bookmarks" -ForegroundColor Green

if ($bookmarks.Count -eq 0) {
    Write-Host "No bookmarks found!" -ForegroundColor Red
    exit
}

# --- Step 2: Download favicons as base64 data URIs ---
if (-not $SkipIcons) {
    Write-Host "Downloading favicons (this may take a while)..." -ForegroundColor Cyan
    $iconCache = @{}
    $index = 0
    
    foreach ($bm in $bookmarks) {
        $index++
        try {
            $uri = [System.Uri]$bm.Url
            $domain = $uri.Host
        } catch {
            continue
        }
        
        if ([string]::IsNullOrWhiteSpace($domain)) { continue }
        
        if ($iconCache.ContainsKey($domain)) {
            $bm.Icon = $iconCache[$domain]
            continue
        }
        
        Write-Progress -Activity "Downloading favicons" -Status "$domain ($index / $($bookmarks.Count))" -PercentComplete (($index / $bookmarks.Count) * 100)
        
        $iconData = ""
        # Google favicon service - reliable and fast
        $faviconUrl = "https://www.google.com/s2/favicons?domain=$domain&sz=32"
        try {
            $resp = Invoke-WebRequest -Uri $faviconUrl -UseBasicParsing -TimeoutSec 5 -ErrorAction Stop
            if ($resp.StatusCode -eq 200 -and $resp.Content.Length -gt 0) {
                $b64 = [Convert]::ToBase64String($resp.Content)
                $mime = if ($resp.Headers['Content-Type']) { $resp.Headers['Content-Type'].Split(';')[0] } else { "image/png" }
                $iconData = "data:$mime;base64,$b64"
            }
        } catch {
            # Fallback: DuckDuckGo icons
            try {
                $resp = Invoke-WebRequest -Uri "https://icons.duckduckgo.com/ip3/$domain.ico" -UseBasicParsing -TimeoutSec 5 -ErrorAction Stop
                if ($resp.StatusCode -eq 200 -and $resp.Content.Length -gt 0) {
                    $b64 = [Convert]::ToBase64String($resp.Content)
                    $iconData = "data:image/x-icon;base64,$b64"
                }
            } catch {}
        }
        
        $iconCache[$domain] = $iconData
        $bm.Icon = $iconData
    }
    Write-Progress -Activity "Downloading favicons" -Completed
    
    $withIcons = ($bookmarks | Where-Object { $_.Icon -ne "" }).Count
    Write-Host "Icons downloaded for $withIcons bookmarks" -ForegroundColor Green
}

# --- Step 3: Generate HTML with PERSONAL_TOOLBAR_FOLDER ---
function Escape-Html($Text) { 
    if(!$Text){return ""}
    return $Text -replace '&','&amp;' -replace '<','&lt;' -replace '>','&gt;' -replace '"','&quot;'
}

$now = [int][double]::Parse((Get-Date -UFormat %s))

$header = @"
<!DOCTYPE NETSCAPE-Bookmark-file-1>
<META HTTP-EQUIV="Content-Type" CONTENT="text/html; charset=UTF-8">
<TITLE>Bookmarks</TITLE>
<H1>Bookmarks</H1>
<DL><p>
"@

# This is the KEY line: PERSONAL_TOOLBER_FOLDER="true" makes Edge put everything into the Bookmarks Bar
$body = "    <DT><H3 ADD_DATE=`"$now`" LAST_MODIFIED=`"$now`" PERSONAL_TOOLBAR_FOLDER=`"true`">Bookmarks bar</H3>`n"
$body += "    <DL><p>`n"

foreach ($bm in $bookmarks) {
    $name = Escape-Html $bm.Name
    $url  = Escape-Html $bm.Url
    if ($bm.Icon -ne "") {
        $body += "        <DT><A HREF=`"$url`" ADD_DATE=`"$now`" ICON=`"$($bm.Icon)`">$name</A>`n"
    } else {
        $body += "        <DT><A HREF=`"$url`" ADD_DATE=`"$now`">$name</A>`n"
    }
}

$body += "    </DL><p>`n"
$footer = "</DL><p>`n"

# --- Step 4: Save ---
$utf8NoBom = New-Object System.Text.UTF8Encoding $false
[System.IO.File]::WriteAllText($OutputPath, $header + "`n" + $body + $footer, $utf8NoBom)

Write-Host "SUCCESS! File saved to: $OutputPath" -ForegroundColor Green
Write-Host "Bookmarks will be imported into the Bookmarks Bar (Panel of Favorites)." -ForegroundColor Cyan
explorer (Split-Path $OutputPath -Parent)
