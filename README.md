# AD Daily Health Check

Script de PowerShell para realizar una revisión diaria de cuentas de usuario en Active Directory.

## ¿Por qué nace este proyecto?

Este script está basado en una tarea que realizaba habitualmente al comenzar la jornada de trabajo, después de revisar el estado de los servicios de los servidores.

Está enfocado en facilitar la gestión y revisión preventiva de usuarios de Active Directory, permitiendo identificar rápidamente:

- Usuarios bloqueados.

- Usuarios con contraseñas vencidas.

- Usuarios cuyas contraseñas vencerán en los próximos días.

El objetivo es reducir las comprobaciones manuales y detectar cuentas que pueden necesitar atención antes de que el usuario reporte el problema.

Cuando se detectan incidencias, el script genera automáticamente un reporte CSV con los usuarios afectados. Si no existen incidencias, no se genera ningún reporte.

La solución utiliza PowerShell y el módulo de Active Directory de Windows, sin depender de aplicaciones de terceros.

## Funcionalidades

El script realiza las siguientes comprobaciones sobre Active Directory:

- Detecta cuentas de usuario bloqueadas.

- Detecta usuarios con contraseñas vencidas.

- Identifica contraseñas próximas a vencer dentro de un periodo configurable.

- Muestra un resumen con el número de incidencias encontradas.

- Genera un reporte CSV cuando existen incidencias.

- Crea automáticamente la carpeta de reportes junto al script si no existe.

- Controla errores al cargar el módulo de Active Directory o al consultar el dominio.

## Requisitos

Para ejecutar el script se necesita:

- Windows PowerShell.

- Módulo `ActiveDirectory` disponible.

- Acceso a un dominio de Active Directory.

- Una cuenta con permisos suficientes para consultar la información utilizada por el script.

## Uso

1. Descarga o clona el repositorio.

2. Abre PowerShell en la ubicación donde se encuentra el script.

3. Ejecuta:

```powershell

.\AD-Daily-HealthCheck.ps1

```

El script consultará Active Directory y mostrará en pantalla las incidencias detectadas junto con un resumen final.

## Configuración

Por defecto, el script busca contraseñas que vencerán en los próximos 7 días.

Este valor puede modificarse al inicio del script:

```powershell

$DiasAviso = 7

```

Por ejemplo, para revisar los próximos 14 días:


```powershell

$DiasAviso = 14

```

## Ejemplo de ejecución

Ejemplo de una ejecución en la que se detecta una cuenta bloqueada:

```text

Modulo ActiveDirectory cargado correctamente.

USUARIOS BLOQUEADOS

Name           SamAccountName

----           --------------

Usuario Prueba usuario.prueba

Total de usuarios bloqueados: 1

No existen usuarios con la contrasena vencida.

No existen usuarios con contrasenas proximas a vencer.

========================================
   HEALTH CHECK ACTIVE DIRECTORY
========================================

Cuentas bloqueadas            : 1

Contrasenas vencidas          : 0

Proximas a vencer (0-7 dias)  : 0

========================================

Reporte generado en:

...\Reportes\AD-HealthCheck-YYYYMMDD-HHMMSS.csv

```

## Reporte CSV


Cuando el script encuentra una o más incidencias, genera automáticamente un archivo CSV dentro de la carpeta `Reportes`, ubicada junto al script.


El nombre del archivo incluye la fecha y hora de ejecución:

```text

AD-HealthCheck-YYYYMMDD-HHMMSS.csv

```

El reporte contiene los siguientes campos:

| Campo | Descripción |

|---|---|

| Tipo | Tipo de incidencia detectada. |

| Name | Nombre del usuario en Active Directory. |

| SamAccountName | Nombre de inicio de sesión del usuario. |

| FechaVencimiento | Fecha calculada de vencimiento de la contraseña, cuando corresponde. |

| DiasRestantes | Días restantes hasta el vencimiento, cuando corresponde. |


Los tipos de incidencia que puede registrar actualmente son:

- `Bloqueado`

- `PasswordExpired`

- `ProximaAVencer`

Si no se detectan incidencias, el script no genera un archivo CSV.

## Estructura del proyecto

```text

AD-Daily-HealthCheck/

│

├── AD-Daily-HealthCheck.ps1

├── README.md

├── .gitignore

└── Reportes/                  # Generada automáticamente y no versionada

```

`AD-Daily-HealthCheck.ps1` contiene la lógica principal del Health Check.

La carpeta `Reportes` se crea automáticamente cuando se ejecuta el script y no se publica en el repositorio.

## Seguridad

Los reportes generados pueden contener información sobre cuentas de Active Directory, por lo que la carpeta `Reportes` está excluida del control de versiones mediante `.gitignore`.

No se deben almacenar credenciales, contraseñas ni información sensible directamente en el script o en el repositorio.
## Mantenimiento del proyecto

Este proyecto se mantiene utilizando Git y GitHub. Las mejoras se desarrollan y validan antes de incorporarse a la rama principal.