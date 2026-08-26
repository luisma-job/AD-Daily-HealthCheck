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