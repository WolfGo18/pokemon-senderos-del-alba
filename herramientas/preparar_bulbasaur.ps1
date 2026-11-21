# Fix singular bind-pose transforms; the animation tracks still control hidden vines.
$ErrorActionPreference = 'Stop'
$projectPath = Split-Path -Parent $PSScriptRoot
$sourcePath = Join-Path $projectPath 'recursos\externos\bulbasaur\bulbasaur.glb'
$bytes = [IO.File]::ReadAllBytes($sourcePath)
$jsonLength = [BitConverter]::ToUInt32($bytes,12)
$document = [Text.Encoding]::UTF8.GetString($bytes,20,$jsonLength) | ConvertFrom-Json
$fixed = 0
foreach ($node in $document.nodes) {
    if ($node.scale -and @($node.scale | Where-Object { $_ -eq 0 }).Count -eq 3) {
        $node.scale = @(1.0,1.0,1.0)
        $fixed++
    }
}
$json = [Text.Encoding]::UTF8.GetBytes(($document | ConvertTo-Json -Depth 100 -Compress))
$padding = (4 - ($json.Length % 4)) % 4
$remaining = $bytes.Length - 20 - $jsonLength
$stream = [IO.MemoryStream]::new()
$writer = [IO.BinaryWriter]::new($stream)
$writer.Write([uint32]0x46546C67)
$writer.Write([uint32]2)
$writer.Write([uint32](20+$json.Length+$padding+$remaining))
$writer.Write([uint32]($json.Length+$padding))
$writer.Write([uint32]0x4E4F534A)
$writer.Write($json)
for ($i=0; $i -lt $padding; $i++) { $writer.Write([byte]32) }
$writer.Write($bytes,20+$jsonLength,$remaining)
[IO.File]::WriteAllBytes((Join-Path $projectPath 'recursos\externos\bulbasaur\bulbasaur_godot.glb'),$stream.ToArray())
$writer.Dispose()
$stream.Dispose()
Write-Output "Rest transforms repaired: $fixed"
