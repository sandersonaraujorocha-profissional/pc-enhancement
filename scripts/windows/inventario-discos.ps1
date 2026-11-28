# Gera docs/inventario-discos.md com o layout atual dos discos (somente leitura).
# Uso: powershell -ExecutionPolicy Bypass -File scripts\windows\inventario-discos.ps1

$ErrorActionPreference = 'Stop'
$saida = Join-Path $PSScriptRoot '..\..\docs\inventario-discos.md'
$gb = { param($b) '{0:N2}' -f ($b / 1GB) }

$l = New-Object System.Collections.Generic.List[string]
$l.Add('# Inventário de discos')
$l.Add('')
$l.Add("Gerado em $(Get-Date -Format 'yyyy-MM-dd HH:mm') no Windows por ``scripts/windows/inventario-discos.ps1``.")
$l.Add('')

foreach ($d in Get-Disk | Sort-Object Number) {
    $pd = Get-PhysicalDisk | Where-Object DeviceId -eq "$($d.Number)"
    $l.Add("## Disco $($d.Number): $($d.FriendlyName)")
    $l.Add('')
    $l.Add("- Tipo: $($pd.MediaType) · Estilo: $($d.PartitionStyle) · Tamanho: $(& $gb $d.Size) GB · Saúde: $($pd.HealthStatus)")
    $l.Add("- Maior espaço não alocado: $(& $gb $d.LargestFreeExtent) GB")
    $l.Add('')
    $l.Add('| # | Letra | Tipo | Início (GB) | Tamanho (GB) | FS | Livre (GB) |')
    $l.Add('|---|---|---|---|---|---|---|')
    foreach ($p in Get-Partition -DiskNumber $d.Number | Sort-Object Offset) {
        $v = $null
        try { $v = $p | Get-Volume -ErrorAction Stop } catch {}
        $fs    = if ($v) { $v.FileSystem } else { '' }
        $livre = if ($v -and $v.Size) { & $gb $v.SizeRemaining } else { '' }
        $letra = if ($p.DriveLetter) { "$($p.DriveLetter):" } else { '' }
        $l.Add("| $($p.PartitionNumber) | $letra | $($p.Type) | $(& $gb $p.Offset) | $(& $gb $p.Size) | $fs | $livre |")
    }
    $l.Add('')
}

[IO.File]::WriteAllText((Resolve-Path (Split-Path $saida)).Path + '\inventario-discos.md', ($l -join "`n") + "`n", (New-Object Text.UTF8Encoding $false))
Write-Host "Inventário salvo em $saida"
