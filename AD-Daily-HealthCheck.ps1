# ============================================================
# AD DAILY HEALTH CHECK
# Revision preventiva de cuentas de Active Directory
# ============================================================

# Numero de dias de anticipacion para avisar del vencimiento
$DiasAviso = 7


# ============================================================
# 1. VALIDACION DEL MODULO ACTIVE DIRECTORY
# ============================================================

try {
    Import-Module ActiveDirectory -ErrorAction Stop

    Write-Host "Modulo ActiveDirectory cargado correctamente."
}
catch {
    Write-Host "ERROR: No se pudo cargar el modulo ActiveDirectory."
    exit
}

# ============================================================
# 2. RECOPILACION DE DATOS DE ACTIVE DIRECTORY
# ============================================================
# @() mantiene el resultado como coleccion para poder usar .Count
# tanto con 0, 1 como con varios usuarios.

try {

    $UsuariosBloqueados = @(
        Search-ADAccount `
            -LockedOut `
            -UsersOnly `
            -ErrorAction Stop |
        Select-Object Name, SamAccountName
    )

    $ContrasenasVencidas = @(
        Search-ADAccount `
            -PasswordExpired `
            -UsersOnly `
            -ErrorAction Stop |
        Select-Object Name, SamAccountName
    )

    $Politica = Get-ADDefaultDomainPasswordPolicy `
        -ErrorAction Stop

    $MaxPasswordAge = $Politica.MaxPasswordAge

    $Usuarios = Get-ADUser `
        -Filter * `
        -Properties PasswordLastSet, PasswordNeverExpires, Enabled `
        -ErrorAction Stop
}
catch {

    Write-Host ""
    Write-Host "ERROR: No se pudo consultar Active Directory."
    Write-Host "Detalle: $($_.Exception.Message)"
    exit
}


# ============================================================
# 3. USUARIOS BLOQUEADOS
# ============================================================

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

# ============================================================
# 4. CONTRASENAS VENCIDAS
# ============================================================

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

# ============================================================
# 5. CONTRASENAS PROXIMAS A VENCER
# ============================================================

$ProximasAVencer = @()
foreach ($Usuario in $Usuarios) {

    # Solo se evaluan cuentas activas, con PasswordLastSet
    # y cuya contrasena este configurada para expirar.
    if (
        $Usuario.Enabled -eq $true -and
        $null -ne $Usuario.PasswordLastSet -and
        $Usuario.PasswordNeverExpires -eq $false
    ) {

        $FechaVencimiento = $Usuario.PasswordLastSet + $MaxPasswordAge
        $TiempoRestante   = $FechaVencimiento - (Get-Date)

        if (
            $TiempoRestante.Days -ge 0 -and
            $TiempoRestante.Days -le $DiasAviso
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

# ============================================================
# 6. RESUMEN DEL HEALTH CHECK
# ============================================================

Write-Host ""
Write-Host "========================================"
Write-Host "      HEALTH CHECK ACTIVE DIRECTORY"
Write-Host "========================================"
Write-Host "Fecha de ejecucion            : $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
Write-Host "Cuentas bloqueadas            : $($UsuariosBloqueados.Count)"
Write-Host "Contrasenas vencidas          : $($ContrasenasVencidas.Count)"
Write-Host "Proximas a vencer (0-$DiasAviso dias)  : $($ProximasAVencer.Count)"
Write-Host "========================================"

# ============================================================
# 7. GENERACION DEL REPORTE CSV
# ============================================================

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
$RutaReportes = Join-Path $PSScriptRoot "Reportes"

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