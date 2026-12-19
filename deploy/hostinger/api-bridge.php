<?php
declare(strict_types=1);

/*
 * Forwards /api/* from the website to the FreshLife API, which listens on a Unix socket
 * in the hosting account (shared hosting allows no open ports). When the API is not
 * running, it starts it in the background and answers 503 so the browser retries.
 *
 * Settings come from the generated .htaccess (SetEnv), written by deploy.py from .env:
 *   FRESHLIFE_BRIDGE_SOCKET         Unix socket the API listens on
 *   FRESHLIFE_BRIDGE_START_SCRIPT   script that starts the API when it is down
 *   FRESHLIFE_BRIDGE_TIMEOUT        seconds to wait for one API answer
 *   FRESHLIFE_BRIDGE_RETRY_AFTER    seconds the browser is told to wait while it starts
 */

function bridge_setting(string $name): string
{
    $value = getenv($name);
    if ($value === false || $value === '') {
        $value = $_SERVER[$name] ?? $_SERVER['REDIRECT_' . $name] ?? '';
    }
    if ($value === '') {
        bridge_fail(500, 'bridge_config', "The API bridge is missing the {$name} setting.");
    }
    return (string) $value;
}

function bridge_fail(int $status, string $code, string $detail, array $headers = []): never
{
    http_response_code($status);
    header('Content-Type: application/json');
    header('X-FreshLife-Error: ' . $code);
    foreach ($headers as $header) {
        header($header);
    }
    echo json_encode(['detail' => $detail]);
    exit;
}

function start_api(string $script): void
{
    // exec() is disabled on this host; proc_open with setsid detaches the API process.
    $process = proc_open(
        ['setsid', 'bash', $script],
        [0 => ['file', '/dev/null', 'r'], 1 => ['file', '/dev/null', 'w'], 2 => ['file', '/dev/null', 'w']],
        $pipes
    );
    if (is_resource($process)) {
        proc_close($process);
    }
}

$socket = bridge_setting('FRESHLIFE_BRIDGE_SOCKET');
$startScript = bridge_setting('FRESHLIFE_BRIDGE_START_SCRIPT');
$timeout = (int) bridge_setting('FRESHLIFE_BRIDGE_TIMEOUT');
$retryAfter = (int) bridge_setting('FRESHLIFE_BRIDGE_RETRY_AFTER');

set_time_limit($timeout + 10);

$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
if (!in_array($method, ['GET', 'POST'], true)) {
    bridge_fail(405, 'method_not_allowed', 'Only GET and POST are supported.');
}

$forwardHeaders = [];
foreach (['CONTENT_TYPE' => 'Content-Type', 'HTTP_ACCEPT' => 'Accept'] as $key => $name) {
    if (!empty($_SERVER[$key])) {
        $forwardHeaders[] = $name . ': ' . $_SERVER[$key];
    }
}
// Without this curl sends "Expect: 100-continue" for large uploads and waits for it.
$forwardHeaders[] = 'Expect:';

$responseHeaders = [];
$curl = curl_init('http://localhost' . ($_SERVER['REQUEST_URI'] ?? '/'));
curl_setopt_array($curl, [
    CURLOPT_UNIX_SOCKET_PATH => $socket,
    CURLOPT_CUSTOMREQUEST => $method,
    CURLOPT_HTTPHEADER => $forwardHeaders,
    CURLOPT_RETURNTRANSFER => true,
    CURLOPT_CONNECTTIMEOUT => 5,
    CURLOPT_TIMEOUT => $timeout,
    CURLOPT_HEADERFUNCTION => static function ($handle, string $line) use (&$responseHeaders): int {
        $parts = explode(':', $line, 2);
        if (count($parts) === 2) {
            $responseHeaders[strtolower(trim($parts[0]))] = trim($parts[1]);
        }
        return strlen($line);
    },
]);
if ($method === 'POST') {
    // The upload is forwarded byte for byte (.htaccess turns off PHP's own form parsing).
    curl_setopt($curl, CURLOPT_POSTFIELDS, file_get_contents('php://input'));
}

$body = curl_exec($curl);
$error = curl_errno($curl);
$status = (int) curl_getinfo($curl, CURLINFO_RESPONSE_CODE);

if ($error === CURLE_COULDNT_CONNECT || ($error !== 0 && !file_exists($socket))) {
    start_api($startScript);
    bridge_fail(
        503,
        'api_starting',
        'The analysis service is starting. Please try again in a minute.',
        ['Retry-After: ' . $retryAfter]
    );
}
if ($error === CURLE_OPERATION_TIMEDOUT) {
    bridge_fail(504, 'api_timeout', 'The analysis took too long. Please try again.');
}
if ($error !== 0 || $body === false) {
    bridge_fail(502, 'api_unreachable', 'The analysis service did not answer.');
}

http_response_code($status);
foreach (['content-type' => 'Content-Type', 'x-freshlife-error' => 'X-FreshLife-Error'] as $key => $name) {
    if (isset($responseHeaders[$key])) {
        header($name . ': ' . $responseHeaders[$key]);
    }
}
echo $body;
