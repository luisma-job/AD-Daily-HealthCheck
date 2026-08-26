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