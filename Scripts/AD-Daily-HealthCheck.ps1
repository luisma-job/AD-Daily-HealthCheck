try {
    Import-Module ActiveDirectory -ErrorAction Stop

    Write-Host "Modulo ActiveDirectory cargado correctamente."
}
catch {
    Write-Host "ERROR: No se pudo cargar el modulo ActiveDirectory."
    exit
}