try {
    Import-Module ActiveDirectory -ErrorAction Stop

    Write-Host "Modulo ActiveDirectory cargado correctamente."
}
catch {
    Write-Host "ERROR: No se pudo cargar el modulo ActiveDirectory."
    exit
}
$UsuariosBloqueados = @(Search-ADAccount -LockedOut -UsersOnly |
    Select-Object Name, SamAccountName)

if ($UsuariosBloqueados) {

    Write-Host ""
    Write-Host "USUARIOS BLOQUEADOS"

    $UsuariosBloqueados | Format-Table -AutoSize

    Write-Host "Total de usuarios bloqueados: $($UsuariosBloqueados.Count)"
}
else {

    Write-Host ""
    Write-Host "No existen usuarios bloqueados en este momento."
}
$ContrasenasVencidas = @(
    Search-ADAccount -PasswordExpired -UsersOnly |
        Select-Object Name, SamAccountName
)

if ($ContrasenasVencidas) {

    Write-Host ""
    Write-Host "CONTRASENAS VENCIDAS"

    $ContrasenasVencidas | Format-Table -AutoSize

    Write-Host "Total de contrasenas vencidas: $($ContrasenasVencidas.Count)"
}
else {

    Write-Host ""
    Write-Host "No existen usuarios con la contrasena vencida."
}
$Politica = Get-ADDefaultDomainPasswordPolicy
$MaxPasswordAge = $Politica.MaxPasswordAge

$Usuarios = Get-ADUser `
    -Filter * `
    -Properties PasswordLastSet, PasswordNeverExpires, Enabled
$ProximasAVencer = @()
foreach ($Usuario in $Usuarios) {

    if (
        $Usuario.Enabled -eq $true -and
        $null -ne $Usuario.PasswordLastSet -and
        $Usuario.PasswordNeverExpires -eq $false
    ) {

        $FechaVencimiento = $Usuario.PasswordLastSet + $MaxPasswordAge
        $TiempoRestante   = $FechaVencimiento - (Get-Date)

        if (
            $TiempoRestante.Days -ge 0 -and
            $TiempoRestante.Days -le 7
        ) {

            $ProximasAVencer += [PSCustomObject]@{
                Name             = $Usuario.Name
                SamAccountName   = $Usuario.SamAccountName
                FechaVencimiento = $FechaVencimiento
                DiasRestantes    = $TiempoRestante.Days
            }
        }
    }
}
if ($ProximasAVencer) {

    Write-Host ""
    Write-Host "CONTRASENAS PROXIMAS A VENCER"

    $ProximasAVencer |
        Format-Table Name, SamAccountName, FechaVencimiento, DiasRestantes -AutoSize

    Write-Host "Total proximas a vencer: $($ProximasAVencer.Count)"
}
else {

    Write-Host ""
    Write-Host "No existen usuarios con contrasenas proximas a vencer."
}
Write-Host ""
Write-Host "========================================"
Write-Host "      HEALTH CHECK ACTIVE DIRECTORY"
Write-Host "========================================"
Write-Host "Cuentas bloqueadas            : $($UsuariosBloqueados.Count)"
Write-Host "Contrasenas vencidas          : $($ContrasenasVencidas.Count)"
Write-Host "Proximas a vencer (0-7 dias)  : $($ProximasAVencer.Count)"
Write-Host "========================================"
$Reporte = @()

foreach ($Usuario in $UsuariosBloqueados) {

    $Reporte += [PSCustomObject]@{
        Tipo             = "Bloqueado"
        Name             = $Usuario.Name
        SamAccountName   = $Usuario.SamAccountName
        FechaVencimiento = ""
        DiasRestantes    = ""
    }
}

foreach ($Usuario in $ContrasenasVencidas) {

    $Reporte += [PSCustomObject]@{
        Tipo             = "PasswordExpired"
        Name             = $Usuario.Name
        SamAccountName   = $Usuario.SamAccountName
        FechaVencimiento = ""
        DiasRestantes    = ""
    }
}

foreach ($Usuario in $ProximasAVencer) {

    $Reporte += [PSCustomObject]@{
        Tipo             = "ProximaAVencer"
        Name             = $Usuario.Name
        SamAccountName   = $Usuario.SamAccountName
        FechaVencimiento = $Usuario.FechaVencimiento
        DiasRestantes    = $Usuario.DiasRestantes
    }
}
$RutaReportes = "C:\Scripts\Reportes"

if (-not (Test-Path $RutaReportes)) {
    New-Item -ItemType Directory -Path $RutaReportes | Out-Null
}

$ArchivoReporte = Join-Path `
    $RutaReportes `
    "AD-HealthCheck-$(Get-Date -Format 'yyyyMMdd-HHmmss').csv"
if ($Reporte.Count -gt 0) {

    $Reporte |
        Export-Csv `
            -Path $ArchivoReporte `
            -NoTypeInformation `
            -Encoding UTF8

    Write-Host ""
    Write-Host "Reporte generado en:"
    Write-Host $ArchivoReporte
}
else {

    Write-Host ""
    Write-Host "No se genero reporte CSV porque no existen incidencias."
}