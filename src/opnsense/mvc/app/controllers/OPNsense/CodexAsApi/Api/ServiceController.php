<?php

namespace OPNsense\CodexAsApi\Api;

use OPNsense\Base\ApiMutableServiceControllerBase;
use OPNsense\Core\Backend;

class ServiceController extends ApiMutableServiceControllerBase
{
    protected static $internalServiceClass = '\OPNsense\CodexAsApi\General';
    protected static $internalServiceEnabled = 'enabled';
    protected static $internalServiceTemplate = 'OPNsense/CodexAsApi';
    protected static $internalServiceName = 'codexasapi';

    public function logAction()
    {
        $backend = new Backend();
        return ['log' => $backend->configdRun('codexasapi log')];
    }
}
