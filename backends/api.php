<?php
header('Content-Type: application/json; charset=utf-8');
$dataFile = __DIR__ . '/../.data/shared.json';
echo file_get_contents($dataFile);
