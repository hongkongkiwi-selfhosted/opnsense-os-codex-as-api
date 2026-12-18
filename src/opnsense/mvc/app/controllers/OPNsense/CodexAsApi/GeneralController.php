<?php

namespace OPNsense\CodexAsApi;

use OPNsense\Base\IndexController;

class GeneralController extends IndexController
{
    public function indexAction()
    {
        $this->view->pick('OPNsense/CodexAsApi/general');
        $this->view->generalForm = $this->getForm('general');
    }
}
