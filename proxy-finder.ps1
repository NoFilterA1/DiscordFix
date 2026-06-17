#Requires -Version 3.0
# DiscordFix — Standalone Proxy Finder & Tester
# Использование: proxy-finder.ps1 [-MaxTest 200] [-Timeout 4000] [-Out proxy-list.txt]
param(
    [int]    $MaxTest  = 300,
    [int]    $Timeout  = 4000,
    [int]    $Parallel = 25,
    [string] $Out      = (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) "proxy-list.txt"),
    [switch] $SOCKS5,
    [switch] $NoTest
)

$host.UI.RawUI.WindowTitle = "DiscordFix — Proxy Finder"

function C([string]$text, [string]$color = "Cyan") { Write-Host $text -ForegroundColor $color }

C ""
C "  ╔═══════════════════════════════════════════╗" Cyan
C "  ║   DISCORDFIX — PROXY FINDER  v1.0         ║" Cyan
C "  ╚═══════════════════════════════════════════╝" Cyan
C ""

# ── Sources ──
$sources = @(
    @{ Name="TheSpeedX/HTTP";  Url="https://raw.githubusercontent.com/TheSpeedX/PROXY-List/master/http.txt";            Type="HTTP"  },
    @{ Name="monosans/HTTP";   Url="https://raw.githubusercontent.com/monosans/proxy-list/main/proxies/http.txt";        Type="HTTP"  },
    @{ Name="ShiftyTR/HTTP";   Url="https://raw.githubusercontent.com/ShiftyTR/Proxy-List/master/http.txt";              Type="HTTP"  },
    @{ Name="jetkai/HTTP";     Url="https://raw.githubusercontent.com/jetkai/proxy-list/main/online-proxies/txt/proxies-http.txt"; Type="HTTP" },
    @{ Name="ProxyScrape API"; Url="https://api.proxyscrape.com/v2/?request=getproxies&protocol=http&timeout=10000&country=all&ssl=all&anonymity=all"; Type="HTTP" }
)

if ($SOCKS5) {
    $sources += @(
        @{ Name="TheSpeedX/SOCKS5"; Url="https://raw.githubusercontent.com/TheSpeedX/PROXY-List/master/socks5.txt";   Type="SOCKS5" },
        @{ Name="hookzof/SOCKS5";   Url="https://raw.githubusercontent.com/hookzof/socks5_list/master/proxy.txt";      Type="SOCKS5" },
        @{ Name="monosans/SOCKS5";  Url="https://raw.githubusercontent.com/monosans/proxy-list/main/proxies/socks5.txt"; Type="SOCKS5" }
    )
}

# ── Download ──
$allProxies = @()
C "  [1/3] Загрузка списков..." Yellow

foreach ($src in $sources) {
    try {
        $wc = New-Object System.Net.WebClient
        $wc.Headers.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36")
        $wc.Proxy = [System.Net.WebRequest]::DefaultWebProxy
        $wc.Proxy.Credentials = [System.Net.CredentialCache]::DefaultCredentials
        $txt   = $wc.DownloadString($src.Url)
        $lines = $txt -split "`n" |
                 ForEach-Object { $_.Trim() } |
                 Where-Object   { $_ -match "^\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}:\d{2,5}$" }
        $allProxies += $lines | ForEach-Object { @{ Addr=$_; Type=$src.Type; Src=$src.Name } }
        C "    ✓ $($src.Name): $($lines.Count) прокси" Green
    } catch {
        C "    ✗ $($src.Name): ошибка загрузки" DarkGray
    }
}

# Deduplicate by address
$allProxies = $allProxies | Group-Object { $_['Addr'] } | ForEach-Object { $_.Group[0] }
C ""
C "  Всего уникальных прокси: $($allProxies.Count)" White

if ($allProxies.Count -eq 0) {
    C "  Не удалось загрузить ни одного прокси. Проверь интернет." Red
    Read-Host "`n  Enter для выхода"
    exit 1
}

if ($NoTest) {
    $allProxies | ForEach-Object { "$($_['Addr'])  [$($_['Type'])]  # $($_['Src'])" } |
        Set-Content $Out -Encoding UTF8
    C "  Сохранено в: $Out" Green
    exit 0
}

# ── Test ──
$testCount = [math]::Min($MaxTest, $allProxies.Count)
$batch     = $allProxies | Select-Object -First $testCount

C ""
C "  [2/3] Тест $testCount прокси (параллельность: $Parallel)..." Yellow
C ""

$testScript = {
    param($addr, $type, $timeout)
    $r = [PSCustomObject]@{ Addr=$addr; Type=$type; PingMs=$null; Speed='—'; OK=$false }
    try {
        $parts = $addr -split ":"
        $ip    = $parts[0]; $port = [int]$parts[1]
        $tcp   = New-Object System.Net.Sockets.TcpClient
        $sw    = [System.Diagnostics.Stopwatch]::StartNew()
        $ar    = $tcp.BeginConnect($ip, $port, $null, $null)
        if ($ar.AsyncWaitHandle.WaitOne($timeout) -and $tcp.Connected) {
            $tcp.EndConnect($ar)
            $sw.Stop()
            $ms = [int]$sw.ElapsedMilliseconds
            $r.PingMs = $ms
            $r.Speed  = if ($ms -lt 400) { 'быстрый' } elseif ($ms -lt 1500) { 'средний' } else { 'медленный' }
            $r.OK     = $true
        }
        $tcp.Close()
    } catch {}
    return $r
}

$pool = [RunspaceFactory]::CreateRunspacePool(1, $Parallel)
$pool.Open()

$jobs = @()
foreach ($p in $batch) {
    $ps = [PowerShell]::Create()
    $ps.RunspacePool = $pool
    $null = $ps.AddScript($testScript).AddArgument($p['Addr']).AddArgument($p['Type']).AddArgument($Timeout)
    $jobs += @{ PS=$ps; Handle=$ps.BeginInvoke(); Addr=$p['Addr'] }
}

$results  = @()
$done     = 0
$total    = $jobs.Count
$barWidth = 40

while ($jobs.Count -gt 0) {
    $completed = @($jobs | Where-Object { $_.Handle.IsCompleted })
    foreach ($j in $completed) {
        try   { $r = $j.PS.EndInvoke($j.Handle); $results += $r } catch {}
        $j.PS.Dispose()
        $done++
    }
    $jobs = @($jobs | Where-Object { -not $_.Handle.IsCompleted })

    # Progress bar
    $pct   = if ($total -gt 0) { [math]::Round($done / $total * 100) } else { 0 }
    $filled= [math]::Round($pct / 100 * $barWidth)
    $empty = $barWidth - $filled
    $bar   = "█" * $filled + "░" * $empty
    Write-Host "`r  [$bar] $pct%  ($done/$total)" -NoNewline -ForegroundColor Cyan

    Start-Sleep -Milliseconds 80
}

$pool.Close()
$pool.Dispose()
Write-Host ""
C ""

# ── Sort & Display ──
$ok = @($results | Where-Object { $_.OK } | Sort-Object PingMs)
C "  [3/3] Результаты: $($ok.Count) рабочих из $total" White
C ""

if ($ok.Count -eq 0) {
    C "  Ни один прокси не прошёл тест. Попробуй увеличить -Timeout." Red
} else {
    C "  ┌─────────────────────┬───────────┬─────────────┐" DarkCyan
    C "  │ IP:PORT             │  ПИНГ     │  СКОРОСТЬ   │" Cyan
    C "  ├─────────────────────┼───────────┼─────────────┤" DarkCyan
    foreach ($r in ($ok | Select-Object -First 20)) {
        $addrPad  = $r.Addr.PadRight(21)
        $pingPad  = "$($r.PingMs) ms".PadRight(10)
        $speedPad = $r.Speed.PadRight(12)
        $col = if ($r.PingMs -lt 400) { "Green" } elseif ($r.PingMs -lt 1500) { "Yellow" } else { "DarkYellow" }
        Write-Host "  │ $addrPad│ $pingPad│ $speedPad │" -ForegroundColor $col
    }
    C "  └─────────────────────┴───────────┴─────────────┘" DarkCyan

    $best = $ok[0]
    C ""
    C "  ★ ЛУЧШИЙ ПРОКСИ: $($best.Addr)  (пинг: $($best.PingMs) ms)" Green

    # Save to file
    $C = ""
    $lines = @("# DiscordFix Proxy List — $(Get-Date -Format 'yyyy-MM-dd HH:mm')")
    $lines += "# Отсортировано по пингу. Формат: IP:PORT [тип] [пинг]"
    $lines += ""
    foreach ($r in $ok) {
        $lines += "$($r.Addr)  # $($r.Type)  $($r.PingMs)ms"
    }
    $lines | Set-Content $Out -Encoding UTF8
    C "  Все рабочие прокси сохранены: $Out" Cyan

    # Offer to set system proxy
    C ""
    $ans = Read-Host "  Применить лучший прокси ($($best.Addr)) как системный? [y/N]"
    if ($ans -match "^[Yy]$") {
        $regPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings"
        Set-ItemProperty $regPath -Name ProxyServer -Value $best.Addr
        Set-ItemProperty $regPath -Name ProxyEnable -Value 1
        C "  ✓ Прокси $($best.Addr) установлен!" Green
        C "    Чтобы отключить: Set-ItemProperty HKCU:\...\Internet Settings -Name ProxyEnable -Value 0" DarkGray
    }
}

C ""
Read-Host "  Enter для выхода"
