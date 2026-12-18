<?php
declare(strict_types=1);

function assertTrue(bool $cond, string $msg): void
{
    if (!$cond) {
        fwrite(STDERR, "FAIL: {$msg}\n");
        exit(1);
    }
}

$root = dirname(__DIR__);

$modelPath = $root . '/src/opnsense/mvc/app/models/OPNsense/CodexAsApi/General.xml';
$model = simplexml_load_file($modelPath);
assertTrue($model !== false, 'General.xml parses');
assertTrue((string)$model->mount === '//OPNsense/CodexAsApi', 'model mount path');
foreach (['enabled', 'listenaddress', 'port', 'adminkey', 'modelid', 'statedir'] as $field) {
    assertTrue(isset($model->items->$field), "model field exists: {$field}");
}
assertTrue((string)$model->items->enabled->Default === '0', 'enabled default');
assertTrue((string)$model->items->listenaddress->Default === '0.0.0.0', 'listenaddress default');
assertTrue((string)$model->items->port->Default === '18080', 'port default');
assertTrue((string)$model->items->statedir->Default === '/var/db/codex-as-api', 'statedir default');

$form = simplexml_load_file($root . '/src/opnsense/mvc/app/controllers/OPNsense/CodexAsApi/forms/general.xml');
assertTrue($form !== false, 'general.xml form parses');
$formIds = [];
foreach ($form->field as $field) {
    $formIds[] = (string)$field->id;
}
foreach (['general.enabled', 'general.listenaddress', 'general.port', 'general.adminkey', 'general.modelid', 'general.statedir'] as $id) {
    assertTrue(in_array($id, $formIds, true), "form field exists: {$id}");
}

$menu = simplexml_load_file($root . '/src/opnsense/mvc/app/models/OPNsense/CodexAsApi/Menu/Menu.xml');
assertTrue($menu !== false && (string)$menu->Services->CodexAsApi['url'] === '/ui/codexasapi/general/index', 'menu URL');
$acl = simplexml_load_file($root . '/src/opnsense/mvc/app/models/OPNsense/CodexAsApi/ACL/ACL.xml');
assertTrue($acl !== false, 'ACL parses');
$patterns = [];
foreach ($acl->{'page-services-codexasapi'}->patterns->pattern as $p) {
    $patterns[] = (string)$p;
}
assertTrue(in_array('ui/codexasapi/*', $patterns, true), 'ACL ui pattern');
assertTrue(in_array('api/codexasapi/*', $patterns, true), 'ACL api pattern');

$targets = file_get_contents($root . '/src/opnsense/service/templates/OPNsense/CodexAsApi/+TARGETS');
assertTrue(str_contains($targets, 'codexasapi:/etc/rc.conf.d/codexasapi'), 'template target maps rc.conf');
assertTrue(str_contains($targets, 'env:/usr/local/etc/codex-as-api/env'), 'template target maps env file');
$template = file_get_contents($root . '/src/opnsense/service/templates/OPNsense/CodexAsApi/codexasapi');
foreach (['codexasapi_enable', 'codexasapi_host', 'codexasapi_port', 'codexasapi_path', 'codexasapi_model'] as $var) {
    assertTrue(str_contains($template, $var), "template emits {$var}");
}
$actions = file_get_contents($root . '/src/opnsense/service/conf/actions.d/actions_codexasapi.conf');
foreach (['[start]', '[stop]', '[restart]', '[reload]', '[status]', '[log]'] as $action) {
    assertTrue(str_contains($actions, $action), "action exists: {$action}");
}
$version = json_decode(file_get_contents($root . '/src/opnsense/version/codex-as-api'), true);
assertTrue(is_array($version) && $version['product_id'] === 'os-codex-as-api', 'version metadata');

echo "codex-as-api plugin tests OK\n";
