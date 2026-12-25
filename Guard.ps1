param([switch]$CheckOnly)
$exe = Join-Path $env:LOCALAPPDATA 'Google\Gemini\Gemini.exe'
# Личные аккаунты, https://support.google.com/gemini/answer/13575153
$supported = 'AX AL DZ AS AD AO AI AQ AG AR AM AW AU AT AZ BH BD BB BE BZ BJ BM BT BO BA BW BR IO VG BN BG BF BI CV KH CM CA BQ KY CF TD CL CX CC CO KM CK CR CI HR CW CZ CD DK DJ DM DO EC EG SV GQ ER EE SZ ET FK FO FJ FI FR GF PF TF GA GE DE GH GI GR GL GD GP GU GT GG GN GW GY HT HM HN HK HU IS IN ID IQ IE IM IL IT JM JP JE JO KZ KE KI XK KW KG LA LV LB LS LR LY LI LT LU MO MG MW MY MV ML MT MH MQ MR MU YT MX FM MD MC MN ME MS MA MZ MM NA NR NP NL NC NZ NI NE NG NU NF MK MP NO OM PK PW PS PA PG PY PE PH PN PL PT PR QA CY CG RE RO RW BL SH KN LC MF PM VC WS SM ST SA SN RS SC SL SG SX SK SI SB SO ZA GS KR SS ES LK SD SR SJ SE CH TW TJ TZ TH BS GM TL TG TK TO TT TN TR TM TC TV VI UG UA AE GB US UM UY UZ VU VA VE VN WF EH YE ZM ZW' -split ' '
function Get-Page($url, $family) {
    $result = & "$env:SystemRoot\System32\curl.exe" -q "-$family" -fs --max-time 10 --connect-timeout 4 $url 2>$null
    if ($LASTEXITCODE -eq 0) { return ($result -join '') }
}
function Read-GoogleIP($page) {
    if ($page -match '^\s*([0-9a-fA-F.:]+)\s*=>') {
        $address = $null
        if ([ipaddress]::TryParse($Matches[1], [ref]$address)) { return $address.ToString() }
    }
}
function Read-Region($page) {
    if ($page -cmatch '"GL"\s*:\s*"([A-Z]{2})"') { return $Matches[1] }
}
function Show-Estimate {
    Write-Host 'Проверка Google Video и YouTube без входа в аккаунт…' -ForegroundColor Cyan
    $regions = @()
    foreach ($family in 4,6) {
        $ip = Read-GoogleIP (Get-Page 'https://redirector.googlevideo.com/report_mapping?di=no' $family) $family
        $region = Read-Region (Get-Page 'https://www.youtube.com/?hl=en' $family)
        if (!$ip -and !$region) { Write-Host "IPv$family — нет данных"; continue }
        if (!$ip) { $ip = 'не определён' }
        if (!$region) { $region = '?' }
        Write-Host "Запрос IPv$family   Google Video: $ip   Регион YouTube: $region"
        $regions += $region
    }
    if ($regions | Where-Object { $_ -in 'RU','BY','IR','CU','KP','SY','AF','CN' }) {
        Write-Host 'Gemini: NO' -ForegroundColor Red
    } elseif ($regions.Count -and !($regions | Where-Object { $_ -notin $supported })) {
        Write-Host 'Gemini: YES' -ForegroundColor Green
    } else {
        Write-Host 'Gemini: ? — недостаточно данных' -ForegroundColor Yellow
    }
    Write-Host 'Прогноз по региону YouTube для личного аккаунта. У Gemini могут быть другой IP и другие ограничения.'
}
function New-LaunchInfo {
    $info = New-Object System.Diagnostics.ProcessStartInfo
    $info.FileName = $exe
    $info.WorkingDirectory = Split-Path $exe
    $info.UseShellExecute = $false
    $info.EnvironmentVariables['TZ'] = 'UTC'
    return $info
}

function Stop-GeminiTree {
    $root = (Split-Path -Parent $exe) + '\'
    $deadline = [DateTime]::UtcNow.AddSeconds(10)
    do {
        $targets = @(Get-Process -Name 'Gemini*' -ErrorAction SilentlyContinue | Where-Object {
            $_.Path -and $_.Path.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)
        })
        if (!$targets.Count) { return }
        foreach ($target in $targets) {
            if (!$target.HasExited) {
                & "$env:SystemRoot\System32\taskkill.exe" /PID $target.Id /T /F 2>&1 | Out-Null
            }
        }
        Start-Sleep -Milliseconds 250
    } while ([DateTime]::UtcNow -lt $deadline)
    throw 'Не удалось завершить процессы Gemini за 10 секунд. Повторный запуск отменён.'
}

if ($CheckOnly) { Show-Estimate; return }
while ($true) {
    Show-Estimate
    Write-Host '1  Запустить / принудительно перезапустить Gemini (TZ=UTC)    2  Проверить снова    0  Выход'
    switch (Read-Host 'Выберите действие') {
        '0' { return }
        '1' {
            try {
                Stop-GeminiTree
                [void][Diagnostics.Process]::Start((New-LaunchInfo))
                return
            } catch { Write-Warning "Ошибка запуска: $($_.Exception.Message)" }
        }
    }
}

