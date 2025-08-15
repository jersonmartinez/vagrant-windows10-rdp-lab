# Changelog - Vagrant Environment

## [2.0.0] - 2024-12-19

### Added
- **Modular Installation System**: Refactorización completa del sistema de instalación de herramientas de desarrollo
- **New Scripts**:
  - `install-dev-tools-modular.ps1` - Funciones modulares independientes para instalación
  - `example-modular-installation.ps1` - Ejemplo de uso del sistema modular
- **New Functions**:
  - `Install-SpecificTools` - Instalar herramientas específicas
  - `Install-Editors` - Instalar solo editores de código
  - `Install-Utilities` - Instalar solo utilidades del sistema
  - `Install-TerminalTools` - Instalar solo herramientas de terminal
  - `Install-MinimalDev` - Instalar entorno mínimo de desarrollo
  - `Install-FullDev` - Instalar entorno completo de desarrollo
  - `Get-InstalledTools` - Verificar herramientas instaladas
  - `Show-InstallationStatus` - Mostrar estado de instalación
  - `Repair-InstalledTools` - Reparar herramientas instaladas
  - `Uninstall-Tools` - Desinstalar herramientas
  - `Show-AvailableTools` - Mostrar herramientas disponibles

### Changed
- **Refactored `install-dev-tools.ps1`**:
  - Convertido a sistema modular con parámetros
  - Mejor manejo de errores y validación
  - Configuración centralizada de herramientas disponibles
  - Soporte para instalación selectiva
- **Updated Documentation**:
  - README.md actualizado con ejemplos de uso modular
  - Nueva sección de instalación modular
  - Ejemplos de comandos PowerShell
  - Estructura del proyecto actualizada

### Features
- **Selective Installation**: Instalar solo las herramientas necesarias
- **Status Monitoring**: Verificar qué herramientas están instaladas
- **Repair Capability**: Reparar instalaciones existentes
- **Uninstall Support**: Desinstalar herramientas específicas
- **Better Error Handling**: Manejo robusto de errores de instalación
- **Configuration-Driven**: Configuración centralizada de herramientas

### Usage Examples
```powershell
# Importar funciones modulares
. "C:\BatchScripts\provision\install-dev-tools-modular.ps1"

# Instalar herramientas específicas
Install-SpecificTools -Tools @('notepadplusplus', 'git')

# Instalar entorno mínimo
Install-MinimalDev

# Verificar estado
Show-InstallationStatus

# Reparar instalaciones
Repair-InstalledTools
```

### Backward Compatibility
- El script original `install-dev-tools.ps1` mantiene compatibilidad
- Vagrantfile no requiere cambios
- Instalación automática durante provisión sigue funcionando

---

## [1.0.0] - Initial Release

### Added
- Entorno completo de Windows 10 para desarrollo de scripts
- Scripts de provisión automatizada
- Configuración de RDP y herramientas de desarrollo
- Documentación completa 