<?php
declare(strict_types=1);
require_once __DIR__ . '/bootstrap.php';

/** Envia texto pela WhatsApp Business Platform Cloud API. Nunca coloque o token no aplicativo Android. */
function whatsapp_send_text(string $to, string $message): array {
    $token=(string)envv('WHATSAPP_ACCESS_TOKEN','');
    $phoneId=(string)envv('WHATSAPP_PHONE_NUMBER_ID','');
    $version=(string)envv('WHATSAPP_API_VERSION','v23.0');
    if ($token==='' || $phoneId==='') throw new RuntimeException('Configure WHATSAPP_ACCESS_TOKEN e WHATSAPP_PHONE_NUMBER_ID.');
    $url="https://graph.facebook.com/{$version}/{$phoneId}/messages";
    $payload=['messaging_product'=>'whatsapp','recipient_type'=>'individual','to'=>$to,'type'=>'text','text'=>['preview_url'=>false,'body'=>$message]];
    $ch=curl_init($url);
    curl_setopt_array($ch,[CURLOPT_POST=>true,CURLOPT_RETURNTRANSFER=>true,CURLOPT_HTTPHEADER=>['Authorization: Bearer '.$token,'Content-Type: application/json'],CURLOPT_POSTFIELDS=>json_encode($payload),CURLOPT_TIMEOUT=>20]);
    $body=curl_exec($ch); $status=(int)curl_getinfo($ch,CURLINFO_HTTP_CODE); $err=curl_error($ch); curl_close($ch);
    if ($body===false || $status<200 || $status>=300) throw new RuntimeException('Falha no envio WhatsApp. HTTP '.$status.' '.$err);
    $decoded=json_decode($body,true);
    return is_array($decoded)?$decoded:['raw'=>$body];
}
