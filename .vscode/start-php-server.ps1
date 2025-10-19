param()

# Local path to php.exe (ajuste se necessário)
$phpPath = 'C:\\xampp\\php\\php.exe'

# Calcula a porta livre usando TCPListener com porta 0 (o SO escolhe)
$listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, 0)
$listener.Start()
$localEndPoint = $listener.LocalEndpoint
# Extraindo a porta do IPEndPoint
$port = ($localEndPoint.ToString().Split(':') | Select-Object -Last 1)
$listener.Stop()

$portFile = Join-Path $PSScriptRoot 'php-server-port.txt'
Set-Content -Path $portFile -Value $port -NoNewline
Write-Host "Chosen port: $port" -ForegroundColor Green

# Docroot: raiz do workspace (pasta pai de .vscode)
$workspaceRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
Write-Host "Starting PHP dev server on http://localhost:$port (docroot: $workspaceRoot)"

# Inicia o servidor PHP (este processo fica em primeiro plano para que o task matcher funcione)
& $phpPath -S "localhost:$port" -t $workspaceRoot
