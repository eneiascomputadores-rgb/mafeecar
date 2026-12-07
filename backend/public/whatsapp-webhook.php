<?php
declare(strict_types=1);
require_once dirname(__DIR__) . '/src/bootstrap.php';

$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
if ($method === 'GET') {
    $mode = $_GET['hub.mode'] ?? '';
    $token = $_GET['hub.verify_token'] ?? '';
    $challenge = $_GET['hub.challenge'] ?? '';
    if ($mode === 'subscribe' && hash_equals((string)envv('WHATSAPP_VERIFY_TOKEN',''), (string)$token) && $challenge !== '') {
        header('Content-Type: text/plain'); echo $challenge; exit;
    }
    http_response_code(403); echo 'Verificação recusada'; exit;
}
if ($method !== 'POST') { http_response_code(405); exit; }

$raw = file_get_contents('php://input') ?: '';
$appSecret = (string)envv('WHATSAPP_APP_SECRET','');
$signature = $_SERVER['HTTP_X_HUB_SIGNATURE_256'] ?? '';
if ($appSecret !== '') {
    $expected = 'sha256=' . hash_hmac('sha256', $raw, $appSecret);
    if (!hash_equals($expected, $signature)) { http_response_code(401); echo 'Assinatura inválida'; exit; }
}
$data = json_decode($raw, true);
if (!is_array($data)) { http_response_code(400); echo 'JSON inválido'; exit; }

try {
    $type = (string)($data['entry'][0]['changes'][0]['field'] ?? 'unknown');
    $messages = $data['entry'][0]['changes'][0]['value']['messages'] ?? [];
    $pdo = db();
    if (!$messages) {
        $q=$pdo->prepare('INSERT INTO whatsapp_events(event_type,payload_json) VALUES(?,?)');
        $q->execute([$type,json_encode($data,JSON_UNESCAPED_UNICODE|JSON_UNESCAPED_SLASHES)]);
    } else {
        foreach ($messages as $message) {
            $q=$pdo->prepare('INSERT INTO whatsapp_events(event_type,wa_message_id,payload_json) VALUES(?,?,?)');
            $q->execute([$type,(string)($message['id']??''),json_encode($message,JSON_UNESCAPED_UNICODE|JSON_UNESCAPED_SLASHES)]);
        }
    }
} catch (Throwable $e) {
    error_log('WhatsApp webhook persistence error');
    http_response_code(500); echo 'Erro interno'; exit;
}
http_response_code(200); echo 'EVENT_RECEIVED';
