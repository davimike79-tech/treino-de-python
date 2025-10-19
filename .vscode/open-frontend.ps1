# Abre o frontend no navegador usando a porta registrada em .vscode/php-server-port.txt ou 8000
$p = if (Test-Path '.vscode\\php-server-port.txt') { (Get-Content '.vscode\\php-server-port.txt').Trim() } else { '8000' }
Start-Process ("http://127.0.0.1:$p/frontend/index.html")
