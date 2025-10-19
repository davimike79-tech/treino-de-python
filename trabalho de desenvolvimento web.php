<?php
header('Content-Type: application/json; charset=utf-8');

$dataFile = __DIR__ . '/students.json';

function respond($ok, $data = null, $message = '') {
  echo json_encode(['success' => (bool)$ok, 'data' => $data, 'message' => $message], JSON_UNESCAPED_UNICODE);
  exit;
}

function loadData($path) {
  if (!file_exists($path)) return [];
  $raw = file_get_contents($path);
  $arr = json_decode($raw, true);
  if (!is_array($arr)) return [];
  return $arr;
}

function saveData($path, $arr) {
  // atomic write
  $tmp = $path . '.tmp';
  if (file_put_contents($tmp, json_encode($arr, JSON_UNESCAPED_UNICODE|JSON_PRETTY_PRINT), LOCK_EX) === false) return false;
  return rename($tmp, $path);
}

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
  $action = $_GET['action'] ?? 'list';
  if ($action === 'list') {
    $students = loadData($dataFile);
    respond(true, $students);
  } elseif ($action === 'get') {
    $id = isset($_GET['id']) ? intval($_GET['id']) : 0;
    $students = loadData($dataFile);
    foreach ($students as $s) if (intval($s['id']) === $id) respond(true, $s);
    respond(false, null, 'Aluno não encontrado.');
  } else {
    respond(false, null, 'Ação GET inválida.');
  }
} elseif ($method === 'POST') {
  $input = json_decode(file_get_contents('php://input'), true);
  if (!is_array($input)) respond(false, null, 'Dados inválidos.');

  $action = $input['action'] ?? '';
  $students = loadData($dataFile);

  if ($action === 'add') {
    $name = trim($input['name'] ?? '');
    $age = intval($input['age'] ?? 0);
    $email = trim($input['email'] ?? '');
    $course = trim($input['course'] ?? '');
    if ($name === '' || $age <= 0 || $email === '' || $course === '') respond(false, null, 'Campos obrigatórios faltando.');

    $ids = array_column($students, 'id');
    $next = $ids ? max($ids) + 1 : 1;
    $student = [
      'id' => $next,
      'name' => $name,
      'age' => $age,
      'email' => $email,
      'course' => $course,
      'created_at' => date('c')
    ];
    $students[] = $student;
    if (!saveData($dataFile, $students)) respond(false, null, 'Falha ao salvar.');
    respond(true, $student, 'Aluno criado.');
  }

  if ($action === 'update') {
    $id = intval($input['id'] ?? 0);
    if ($id <= 0) respond(false, null, 'ID inválido.');
    $found = false;
    foreach ($students as &$s) {
      if (intval($s['id']) === $id) {
        $s['name'] = trim($input['name'] ?? $s['name']);
        $s['age'] = intval($input['age'] ?? $s['age']);
        $s['email'] = trim($input['email'] ?? $s['email']);
        $s['course'] = trim($input['course'] ?? $s['course']);
        $s['updated_at'] = date('c');
        $found = $s;
        break;
      }
    }
    if (!$found) respond(false, null, 'Aluno não encontrado.');
    if (!saveData($dataFile, $students)) respond(false, null, 'Falha ao salvar.');
    respond(true, $found, 'Aluno atualizado.');
  }

  if ($action === 'delete') {
    $id = intval($input['id'] ?? 0);
    if ($id <= 0) respond(false, null, 'ID inválido.');
    $before = count($students);
    $students = array_values(array_filter($students, function($s) use ($id){ return intval($s['id']) !== $id; }));
    if (count($students) === $before) respond(false, null, 'Aluno não encontrado.');
    if (!saveData($dataFile, $students)) respond(false, null, 'Falha ao salvar.');
    respond(true, null, 'Aluno removido.');
  }

  respond(false, null, 'Ação POST inválida.');
} else {
  respond(false, null, 'Método inválido.');
}
?>