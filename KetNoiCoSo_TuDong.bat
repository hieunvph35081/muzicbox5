@echo off
>nul 2>&1 "%SYSTEMROOT%\system32\cacls.exe" "%SYSTEMROOT%\system32\config\system"
if '%errorlevel%' NEQ '0' (
    echo Dang yeu cau quyen Administrator...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

title KET NOI CO SO KARAOKE
set /p SERVER_URL="1. Dan link Cloudflare vao day roi nhan Enter: "
if "%SERVER_URL%"=="" set SERVER_URL=http://localhost:3000

set "DIR=%ProgramData%\KaraokeAgent"
if not exist "%DIR%" mkdir "%DIR%"
set "PS_FILE=%DIR%\agent.ps1"

powershell -NoProfile -ExecutionPolicy Bypass -Command "$sep = '::PS_' + 'START::'; $txt = Get-Content -LiteralPath '%~f0' -Raw -Encoding UTF8; $ps = ($txt -split $sep)[-1].Trim(); [IO.File]::WriteAllText('%PS_FILE%', $ps, [Text.UTF8Encoding]::new($false))"
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_FILE%" -rawUrl "%SERVER_URL%"
pause
exit /b

::PS_START::
param([string]$rawUrl)
$ErrorActionPreference = 'Stop'

try {
    $cleanUrl = $rawUrl.Trim()
    if ($cleanUrl -notmatch '^https?://') { $cleanUrl = 'https://' + $cleanUrl }
    $u = [Uri]$cleanUrl
    $srv = $u.Scheme + '://' + $u.Authority
} catch {
    Write-Host "LOI: Link Server khong hop le ($rawUrl)" -ForegroundColor Red
    exit 1
}

$sec = 'KARAOKE_AGENT_2026_SECRET'
$dir = Join-Path $env:ProgramData 'KaraokeAgent'
$cfgFile = Join-Path $dir 'config.json'
$psFile = Join-Path $dir 'agent.ps1'

if ($PSBoundParameters.ContainsKey('rawUrl')) {
    $bName = Read-Host '2. Nhap Ten co so (hoac nhan Enter de dat tu dong)'
    $rInput = Read-Host '3. Nhap So luong phong (hoac nhan Enter de mac dinh 8)'
    $rCount = if ($rInput -match '^\d+$' -and [int]$rInput -gt 0) { [int]$rInput } else { 8 }
    @{ srv = $srv; branchName = $bName; roomCount = $rCount } | ConvertTo-Json | Set-Content -Path $cfgFile -Encoding UTF8

    $act = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-WindowStyle Hidden -NoProfile -ExecutionPolicy Bypass -File `"$psFile`""
    $trg = New-ScheduledTaskTrigger -AtLogOn
    Register-ScheduledTask -TaskName 'KaraokeBranchAgent' -Action $act -Trigger $trg -RunLevel Highest -Force | Out-Null
}

$cfg = Get-Content $cfgFile -Raw -Encoding UTF8 | ConvertFrom-Json
if (-not $srv) { $srv = $cfg.srv }

$ErrorActionPreference = 'SilentlyContinue'
$mId = (Get-CimInstance Win32_ComputerSystemProduct).UUID
if (-not $mId) { $mId = $env:COMPUTERNAME }
$lanIp = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object {$_.InterfaceAlias -notmatch 'Loopback' -and $_.IPAddress -notlike '169.*'} | Select-Object -First 1).IPAddress

Write-Host '[1/3] Dang quet thiet bi Modbus (Port 502) trong mang LAN...' -ForegroundColor Yellow
$modbusIp = ''
if ($lanIp) {
    $p = ($lanIp -split '\.')[0..2] -join '.'
    foreach ($i in 1..254) {
        $ip = "$p.$i"
        if ($ip -ne $lanIp) {
            $t = New-Object System.Net.Sockets.TcpClient
            $ar = $t.BeginConnect($ip, 502, $null, $null)
            if ($ar.AsyncWaitHandle.WaitOne(35, $false) -and $t.Connected) {
                $modbusIp = $ip
                $t.Close()
                break
            }
            $t.Close()
        }
    }
}
if ($modbusIp) { Write-Host "   -> Tim thay Relay tai: $modbusIp" -ForegroundColor Green }
else { Write-Host '   -> Chua thay thiet bi port 502 (Dien IP sau tren Web)' -ForegroundColor DarkYellow }

Write-Host '[2/3] Dang dang ky chi nhanh len Server...' -ForegroundColor Yellow
$ErrorActionPreference = 'Stop'
try {
    $regBody = @{ secret=$sec; machineId=$mId; machineName=$env:COMPUTERNAME; branchName=$cfg.branchName; lanIp=$lanIp; detectedModbusIp=$modbusIp; roomCount=$cfg.roomCount } | ConvertTo-Json
    $reg = Invoke-RestMethod -Uri "$srv/api/agent/auto-provision" -Method Post -Body $regBody -ContentType 'application/json; charset=utf-8'
    if (-not $reg.ok) { throw $reg.msg }
    $branchId = $reg.branchId
    Write-Host "   -> THANH CONG: $($reg.branchName) [Ma: $branchId]" -ForegroundColor Cyan
} catch {
    Write-Host "   -> LOI KET NOI SERVER: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

$ErrorActionPreference = 'SilentlyContinue'
Write-Host '[3/3] Dang lang nghe lenh bat/tat phong tu xa (Giu nguyen cua so nay)...' -ForegroundColor Green
while ($true) {
    try {
        $pb = @{ secret=$sec; branchId=$branchId; machineName=$env:COMPUTERNAME; lanIp=$lanIp; modbusIp=$modbusIp } | ConvertTo-Json
        $res = Invoke-RestMethod -Uri "$srv/api/agent/poll" -Method Post -Body $pb -ContentType 'application/json' -TimeoutSec 20
        if ($res.cmd) {
            $c = $res.cmd
            try {
                $tcp = New-Object System.Net.Sockets.TcpClient
                $iar = $tcp.BeginConnect($c.ip, [int]$c.port, $null, $null)
                if (-not $iar.AsyncWaitHandle.WaitOne(2000, $false)) { throw 'Timeout LAN' }
                $tcp.EndConnect($iar)
                $st = $tcp.GetStream()
                $vh = if ($c.state) { 0xFF } else { 0x00 }
                [byte[]]$pkt = @(0,1,0,0,0,6,[byte]$c.unitId,[byte]$c.functionCode,[byte]([math]::Floor($c.coil/256)),[byte]($c.coil%256),$vh,0)
                $st.Write($pkt, 0, $pkt.Length)
                Start-Sleep -Milliseconds 120
                $tcp.Close()
                Invoke-RestMethod -Uri "$srv/api/agent/result" -Method Post -Body (@{ secret=$sec; cmdId=$c.cmdId; ok=$true } | ConvertTo-Json) -ContentType 'application/json' | Out-Null
            } catch {
                Invoke-RestMethod -Uri "$srv/api/agent/result" -Method Post -Body (@{ secret=$sec; cmdId=$c.cmdId; ok=$false; error=$_.Exception.Message } | ConvertTo-Json) -ContentType 'application/json' | Out-Null
            }
        }
    } catch { Start-Sleep -Seconds 3 }
}