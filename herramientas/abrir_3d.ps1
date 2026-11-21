$ErrorActionPreference = 'Stop'
$projectPath = Split-Path -Parent $PSScriptRoot
$engine = Get-Command godot -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty Source
if (-not $engine) {
    $engine = Get-ChildItem -Path (Join-Path $env:USERPROFILE 'Downloads\Godot*\Godot*_win64.exe') -File -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
}
if (-not $engine) {
    Write-Host 'No se encontro Godot. Importa project.godot, abre escenas/pueblo_3d.tscn y pulsa F6.'
    Read-Host 'Pulsa Enter para cerrar'
    exit 1
}
Start-Process -FilePath $engine -ArgumentList @('--path', ('"' + $projectPath + '"'), 'res://escenas/pueblo_3d.tscn') -WorkingDirectory $projectPath
