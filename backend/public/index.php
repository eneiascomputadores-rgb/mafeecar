<?php
declare(strict_types=1);
require_once dirname(__DIR__) . '/src/bootstrap.php';

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Headers: Content-Type, Authorization');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') { http_response_code(204); exit; }

$path = parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH) ?: '/';
$path = preg_replace('#^/api#', '', $path);
$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';

if ($path === '/health' && $method === 'GET') json_out(['ok'=>true,'service'=>'Meu Assistente API']);

if ($path === '/register' && $method === 'POST') {
    $b = body_json();
    $name = trim((string)($b['name'] ?? ''));
    $email = strtolower(trim((string)($b['email'] ?? '')));
    $password = (string)($b['password'] ?? '');
    if ($name === '' || !filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($password) < 8) {
        json_out(['error'=>'Informe nome, e-mail válido e senha com pelo menos 8 caracteres.'], 422);
    }
    try {
        $q = db()->prepare('INSERT INTO users(name,email,password_hash) VALUES(?,?,?)');
        $q->execute([$name,$email,password_hash($password, PASSWORD_DEFAULT)]);
    } catch (PDOException $e) {
        if ((string)$e->getCode() === '23000') json_out(['error'=>'Este e-mail já está cadastrado.'], 409);
        throw $e;
    }
    json_out(['ok'=>true,'message'=>'Cadastro realizado. Faça login.'], 201);
}

if ($path === '/login' && $method === 'POST') {
    $b = body_json();
    $email = strtolower(trim((string)($b['email'] ?? '')));
    $password = (string)($b['password'] ?? '');
    $q = db()->prepare('SELECT id,name,email,password_hash FROM users WHERE email=? LIMIT 1');
    $q->execute([$email]);
    $u = $q->fetch();
    if (!$u || !password_verify($password, $u['password_hash'])) json_out(['error'=>'E-mail ou senha incorretos.'], 401);
    $token = bin2hex(random_bytes(32));
    $hours = max(1, (int)envv('SESSION_TTL_HOURS','168'));
    $q = db()->prepare('INSERT INTO sessions(user_id,token_hash,expires_at) VALUES(?,?,DATE_ADD(NOW(), INTERVAL ? HOUR))');
    $q->execute([$u['id'],hash('sha256',$token),$hours]);
    json_out(['token'=>$token,'user'=>['id'=>(int)$u['id'],'name'=>$u['name'],'email'=>$u['email']]]);
}

if ($path === '/logout' && $method === 'POST') {
    $token = bearer_token();
    if ($token) { $q=db()->prepare('DELETE FROM sessions WHERE token_hash=?'); $q->execute([hash('sha256',$token)]); }
    json_out(['ok'=>true]);
}

$user = current_user();
$uid = (int)$user['id'];

if ($path === '/me' && $method === 'GET') json_out(['user'=>$user]);

if ($path === '/dashboard' && $method === 'GET') {
    $q = db()->prepare("SELECT
      COALESCE(SUM(CASE WHEN kind='entrada' THEN amount ELSE 0 END),0) entradas,
      COALESCE(SUM(CASE WHEN kind='saida' THEN amount ELSE 0 END),0) saidas
      FROM transactions WHERE user_id=? AND transaction_date >= DATE_FORMAT(CURDATE(),'%Y-%m-01')");
    $q->execute([$uid]); $fin=$q->fetch();
    $q=db()->prepare("SELECT COUNT(*) total FROM work_orders WHERE user_id=? AND status IN ('aberta','em_andamento')");
    $q->execute([$uid]); $os=$q->fetch();
    json_out(['user'=>$user,'entradas_mes'=>(float)$fin['entradas'],'saidas_mes'=>(float)$fin['saidas'],
      'saldo_mes'=>(float)$fin['entradas']-(float)$fin['saidas'],'ordens_abertas'=>(int)$os['total']]);
}

if ($path === '/transactions' && $method === 'GET') {
    $q=db()->prepare('SELECT id,scope,kind,category,description,amount,transaction_date FROM transactions WHERE user_id=? ORDER BY transaction_date DESC,id DESC LIMIT 100');
    $q->execute([$uid]); json_out(['items'=>$q->fetchAll()]);
}
if ($path === '/transactions' && $method === 'POST') {
    $b=body_json(); $scope=$b['scope']??'pessoal'; $kind=$b['kind']??'saida';
    $amount=filter_var($b['amount']??null,FILTER_VALIDATE_FLOAT);
    $desc=trim((string)($b['description']??'')); $cat=trim((string)($b['category']??'Geral'));
    $date=(string)($b['transaction_date']??date('Y-m-d'));
    if (!in_array($scope,['pessoal','oficina'],true)||!in_array($kind,['entrada','saida'],true)||$amount===false||$amount<=0||$desc===''||!preg_match('/^\d{4}-\d{2}-\d{2}$/',$date)) json_out(['error'=>'Confira tipo, valor, descrição e data.'],422);
    $q=db()->prepare('INSERT INTO transactions(user_id,scope,kind,category,description,amount,transaction_date) VALUES(?,?,?,?,?,?,?)');
    $q->execute([$uid,$scope,$kind,$cat,$desc,$amount,$date]); json_out(['ok'=>true,'id'=>(int)db()->lastInsertId()],201);
}

if ($path === '/customers' && $method === 'GET') {
    $q=db()->prepare('SELECT id,name,phone,vehicle,plate,notes FROM customers WHERE user_id=? ORDER BY name LIMIT 200');
    $q->execute([$uid]); json_out(['items'=>$q->fetchAll()]);
}
if ($path === '/customers' && $method === 'POST') {
    $b=body_json(); $name=trim((string)($b['name']??''));
    if ($name==='') json_out(['error'=>'Informe o nome do cliente.'],422);
    $q=db()->prepare('INSERT INTO customers(user_id,name,phone,vehicle,plate,notes) VALUES(?,?,?,?,?,?)');
    $q->execute([$uid,$name,trim((string)($b['phone']??'')),trim((string)($b['vehicle']??'')),trim((string)($b['plate']??'')),trim((string)($b['notes']??''))]);
    json_out(['ok'=>true,'id'=>(int)db()->lastInsertId()],201);
}
if ($path === '/work-orders' && $method === 'GET') {
    $q=db()->prepare('SELECT id,customer_id,vehicle,plate,description,status,amount,created_at FROM work_orders WHERE user_id=? ORDER BY id DESC LIMIT 100');
    $q->execute([$uid]); json_out(['items'=>$q->fetchAll()]);
}
if ($path === '/work-orders' && $method === 'POST') {
    $b=body_json(); $vehicle=trim((string)($b['vehicle']??'')); $desc=trim((string)($b['description']??''));
    $amount=filter_var($b['amount']??0,FILTER_VALIDATE_FLOAT);
    $customer=isset($b['customer_id'])?(int)$b['customer_id']:null;
    if ($vehicle===''||$desc===''||$amount===false||$amount<0) json_out(['error'=>'Informe veículo, descrição e valor válido.'],422);
    if ($customer) { $q=db()->prepare('SELECT id FROM customers WHERE id=? AND user_id=?'); $q->execute([$customer,$uid]); if(!$q->fetch()) json_out(['error'=>'Cliente não encontrado.'],422); }
    $q=db()->prepare('INSERT INTO work_orders(user_id,customer_id,vehicle,plate,description,amount) VALUES(?,?,?,?,?,?)');
    $q->execute([$uid,$customer,$vehicle,trim((string)($b['plate']??'')),$desc,$amount]);
    json_out(['ok'=>true,'id'=>(int)db()->lastInsertId()],201);
}

json_out(['error'=>'Rota não encontrada.'],404);
