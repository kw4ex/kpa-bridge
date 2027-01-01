# KPA1500 bridge - network check (read-only: changes nothing). 3.0n: no built-in address.
param([string]$Amp = '')
$ErrorActionPreference = 'Continue'
"=== time ===";  Get-Date
"=== PowerShell ==="; $PSVersionTable.PSVersion.ToString()
"=== installer network list (.NET, as in the installer) ==="
try {
    foreach ($ni in [Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()) {
        foreach ($ua in $ni.GetIPProperties().UnicastAddresses) {
            if ($ua.Address.AddressFamily -ne 'InterNetwork') { continue }
            $pl = '?'; try { $pl = $ua.PrefixLength } catch { $pl = 'ERR: ' + $_.Exception.Message }
            "{0} | {1} | {2} | {3}/{4}" -f $ni.Name, $ni.OperationalStatus, $ni.NetworkInterfaceType, $ua.Address, $pl
        }
    }
} catch { "ERROR: " + $_.Exception.Message }
"=== Get-NetIPAddress ==="
try { Get-NetIPAddress -AddressFamily IPv4 -ErrorAction Stop | Format-Table InterfaceAlias,IPAddress,PrefixLength,PrefixOrigin -AutoSize | Out-String -Width 200 } catch { "ERROR: " + $_.Exception.Message }
"=== default routes ==="
try { Get-NetRoute -DestinationPrefix 0.0.0.0/0 -ErrorAction Stop | Format-Table InterfaceAlias,NextHop,RouteMetric -AutoSize | Out-String } catch { "ERROR: " + $_.Exception.Message }
"=== address given: [$Amp]   (empty = search) ==="
"=== bridge: search the network for the amplifier ==="
$disc = (& py -3 kpa_bridge.py --discover 2>&1 | Out-String)
$disc
$amp = $Amp.Trim()
$m = [regex]::Match($disc, 'Use it with:\s+--amp-ip\s+(\d+\.\d+\.\d+\.\d+)')
if (-not $amp -and $m.Success) { $amp = $m.Groups[1].Value }
if (-not $amp -and (Test-Path kpa1500_settings.json)) {
    try { $amp = [string]((Get-Content kpa1500_settings.json -Raw | ConvertFrom-Json).amp_ip) } catch { }
    if ($amp) { "(using the address saved in the settings file: $amp)" }
}
if ($amp) {
    "=== ping $amp ==="
    ping -n 2 -w 800 $amp
    "=== bridge: probe $amp (UDP port 1500) ==="
    & py -3 kpa_bridge.py --probe $amp 2>&1
    "exit code $LASTEXITCODE   (0 = a KPA1500 answered)"
} else { "=== no amplifier found and no address given: run KPA_Network_Check.bat again and type the address from the amp NET menu ===" }
"=== python processes running the bridge ==="
try { Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -like '*kpa1500*' -or $_.CommandLine -like '*kpa_bridge*' } | ForEach-Object { "{0} {1}: {2}" -f $_.ProcessId, $_.Name, $_.CommandLine } } catch { "ERROR: " + $_.Exception.Message }
"=== bridge: running? ==="
& py -3 kpa_bridge.py --check-running 2>&1
"exit code $LASTEXITCODE"
"=== firewall rules mentioning python or KPA ==="
(netsh advfirewall firewall show rule name=all verbose | Out-String) -split "(\r?\n){2,}" | Where-Object { $_ -match 'python|KPA1500|KPA Bridge' } | Out-String -Width 300
"=== settings file ==="
if (Test-Path kpa1500_settings.json) { Get-Content kpa1500_settings.json } else { "(none)" }
"=== end ==="
