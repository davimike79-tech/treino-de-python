
param()

# Local path to php.exe (ajuste se necessário) - tentamos usar php do PATH primeiro
$phpPath = $null
try {
	$phpPath = (Get-Command php -ErrorAction Stop).Source
} catch {
	$phpPath = 'C:\\xampp\\php\\php.exe'
}

$portFile = Join-Path $PSScriptRoot 'php-server-port.txt'

# Docroot: raiz do workspace (pasta pai de .vscode)
$workspaceRoot = Resolve-Path (Join-Path $PSScriptRoot '..')

Write-Host "Using php: $phpPath"
Write-Host "Docroot: $workspaceRoot"

# Função para verificar se porta está em uso
function Test-PortListening($port) {
	try {
		$c = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue
		return $c -ne $null
	} catch {
		return $false
	}
}

# Gera lista de portas candidatas (ephemeral range)
$rand = New-Object System.Random
$ports = (1..100) | ForEach-Object { $rand.Next(49152, 65535) } | Select-Object -Unique

$phpProcess = $null
foreach ($port in $ports) {
	if (Test-PortListening $port) { continue }
	Write-Host "Trying port $port ..."
	# Inicia o php em processo separado
	$arg = "-S localhost:$port -t `"$workspaceRoot`""
	try {
		$phpProcess = Start-Process -FilePath $phpPath -ArgumentList $arg -PassThru -NoNewWindow -WindowStyle Hidden
	} catch {
		Write-Host "Failed to start php on $port: $($_.Exception.Message)" -ForegroundColor Yellow
		continue
	}

	Start-Sleep -Milliseconds 400

	if (Test-PortListening $port) {
		# Success
		Set-Content -Path $portFile -Value $port -NoNewline
		Write-Host "PHP started on port $port (PID $($phpProcess.Id))" -ForegroundColor Green
		# Wait for process to exit (keep script running)
		$phpProcess.WaitForExit()
		exit $phpProcess.ExitCode
	} else {
		# Not listening, kill and try next
		try { Stop-Process -Id $phpProcess.Id -Force -ErrorAction SilentlyContinue } catch {}
		$phpProcess = $null
	}
}

Write-Host "Unable to start PHP server on random ports." -ForegroundColor Red
exit 1
