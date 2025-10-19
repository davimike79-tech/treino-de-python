<#
Baixa e executa o instalador MSI do Node.js LTS (Windows x64).
O script fará o download para `.vscode\\.cache\\node-lts.msi` e tentará executar o MSI com elevação (-Verb RunAs).
Será solicitado UAC; aceite para que a instalação prossiga.

Observações:
- O instalador oficial atualiza o PATH sistemicamente; pode ser necessário reiniciar o terminal para que o novo `node` seja reconhecido.
- Se preferir uma instalação portátil, cancele e peça a opção portátil.
#>

$ErrorActionPreference = 'Stop'
$cacheDir = Join-Path $PSScriptRoot '.cache'
if (-not (Test-Path $cacheDir)) { New-Item -ItemType Directory -Path $cacheDir | Out-Null }

Write-Host 'Buscando versão LTS mais recente do Node.js...'
$indexUrl = 'https://nodejs.org/dist/index.json'
$index = Invoke-WebRequest -UseBasicParsing -Uri $indexUrl | ConvertFrom-Json
$lts = $index | Where-Object { $_.lts -ne $null } | Select-Object -First 1
if (-not $lts) { Write-Error 'Não foi possível localizar uma versão LTS no index.json'; exit 1 }
$ver = $lts.version
$msiName = "node-$ver-x64.msi"
$msiPath = Join-Path $cacheDir $msiName
$msiUrl = "https://nodejs.org/dist/$ver/$msiName"

if (-not (Test-Path $msiPath)) {
    Write-Host "Baixando $msiUrl para $msiPath ..."
    Invoke-WebRequest -Uri $msiUrl -OutFile $msiPath -UseBasicParsing
} else {
    Write-Host "MSI já existe em $msiPath, pulando download."
}

Write-Host 'Iniciando instalador MSI do Node.js via msiexec (você verá um prompt de UAC).'
Write-Host 'Se cancelar o UAC, a instalação não ocorrerá.'
# Use msiexec para garantir execução mesmo que associações de arquivo estejam ausentes
$quoted = '"' + $msiPath + '"'
Start-Process -FilePath 'msiexec.exe' -ArgumentList '/i', $quoted, '/passive' -Verb RunAs -Wait

# Depois da instalação, tentar localizar node.exe no caminho padrão e exibir versão
$possible = @("C:\\Program Files\\nodejs\\node.exe","C:\\Program Files (x86)\\nodejs\\node.exe")
$found = $null
foreach ($p in $possible) {
    if (Test-Path $p) { $found = $p; break }
}

if ($found) {
    Write-Host "Executando $found -v"
    & $found -v
    exit 0
} else {
    Write-Host 'Instalação concluída (ou cancelada). Tentando executar `node -v` no PATH...'
    try { & node -v; exit 0 } catch { Write-Host 'node não encontrado no PATH após instalação. Reinicie o terminal e verifique manualmente.'; exit 1 }
}
