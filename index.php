<?php
// index.php: redireciona para a primeira página existente encontrada
$candidates = [
    'index.php',
    'index.html',
    'index.htm',
    'trabalho de desenvolvimento web.html',
    'trabalho de desenvolvimento.html',
    'treino.html',
    'trabalho de desenvolvimento web.php',
    'trabalho dde desenvolvimento web.php'
];
foreach ($candidates as $file) {
    if (file_exists(__DIR__ . DIRECTORY_SEPARATOR . $file) && realpath(__DIR__ . DIRECTORY_SEPARATOR . $file) !== realpath(__FILE__)) {
        header('Location: ' . '/' . str_replace('\\\\', '/', $file));
        exit;
    }
}
// se nada for encontrado, exibe uma lista simples de arquivos
$files = array_filter(scandir(__DIR__), function($f){ return preg_match('/\\.(php|html|htm)$/i', $f) && $f !== basename(__FILE__); });
?><!doctype html>
<html lang="pt-BR">
<head>
  <meta charset="utf-8">
  <title>Página inicial</title>
</head>
<body>
  <h1>Diretório do projeto</h1>
  <p>Nenhuma página padrão encontrada. Arquivos disponíveis:</p>
  <ul>
<?php foreach ($files as $f): ?>
    <li><a href="/<?php echo htmlspecialchars($f); ?>"><?php echo htmlspecialchars($f); ?></a></li>
<?php endforeach; ?>
  </ul>
</body>
</html>
