<?php
declare(strict_types=1);
require_once dirname(__DIR__) . '/src/bootstrap.php';
require_once dirname(__DIR__) . '/src/whatsapp.php';
require_method('POST');
$user=current_user();
$b=body_json();
$to=preg_replace('/\D+/', '', (string)($b['to']??''));
$message=trim((string)($b['message']??''));
if (strlen($to)<10 || strlen($to)>15 || $message==='' || strlen($message)>4000) json_out(['error'=>'Informe telefone internacional e mensagem de até 4000 caracteres.'],422);
try {
    $result=whatsapp_send_text($to,$message);
    json_out(['ok'=>true,'result'=>$result]);
} catch (Throwable $e) {
    error_log('WhatsApp send error: '.$e->getMessage());
    json_out(['error'=>'Não foi possível enviar. Confira a configuração do WhatsApp Business API.'],502);
}
