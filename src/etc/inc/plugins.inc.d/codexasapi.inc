<?php

function codexasapi_enabled()
{
    $model = new \OPNsense\CodexAsApi\General();
    return (string)$model->enabled === '1';
}

function codexasapi_services()
{
    $services = [];

    if (!codexasapi_enabled()) {
        return $services;
    }

    $services[] = [
        'description' => gettext('Codex as API'),
        'id' => 'codexasapi',
        'configd' => [
            'restart' => ['codexasapi restart'],
            'start' => ['codexasapi start'],
            'stop' => ['codexasapi stop'],
            'status' => ['codexasapi status'],
        ],
        'name' => 'codexasapi',
        'pidfile' => '/var/run/codex-as-api.pid',
    ];

    return $services;
}
