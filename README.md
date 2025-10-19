# Treino de Python - Servidor PHP local (tarefas do VS Code)

Este repositório contém alguns exercícios/arquivos e uma configuração de tasks do VS Code para rodar um servidor PHP localmente.

## Tasks disponíveis (VS Code)

- **Start PHP Server** — inicia o servidor PHP embutido no diretório do workspace (docroot `.`) na porta `8000`.
- **Open Browser** — inicia o servidor (se necessário) e abre `http://localhost:8000` no navegador.

Para executar: abra a paleta de comandos (Ctrl+Shift+P) → `Tasks: Run Task` → escolha `Start PHP Server` ou `Open Browser`.

## Execução manual (PowerShell)

No PowerShell, você pode iniciar o servidor manualmente (se tiver PHP instalado). Exemplo:

```powershell
C:\\xampp\\php\\php.exe -S localhost:8000 -t .
```

Substitua o caminho para `php.exe` se necessário (ex.: `C:\\php\\php.exe`).

## Personalizações

- Porta: altere a porta em `args` na task `Start PHP Server` (arquivo: `.vscode/tasks.json`).
- Docroot: altere o `-t` para servir uma subpasta, por exemplo `-t public`.
- Usar `php` do PATH: se você preferir usar apenas `php` em vez do caminho absoluto, adicione o diretório do `php.exe` ao PATH do Windows e substitua `command` por `php` no `tasks.json`.

## Observações

- Adicione um `index.php`/`index.html` na raiz para evitar 404 ao acessar `/`.
- A task `Start PHP Server` está configurada como background e possui um `problemMatcher` simples para detectar quando o servidor começa a rodar; `Open Browser` usa PowerShell para abrir a URL.

Se quiser, eu posso:
- Mudar a porta padrão;
- Alterar a docroot para `public/`;
- Tornar o `index.php` mais específico (por exemplo, abrir diretamente `trabalho de desenvolvimento web.html`).
