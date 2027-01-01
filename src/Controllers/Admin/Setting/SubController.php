<?php

declare(strict_types=1);

namespace App\Controllers\Admin\Setting;

use App\Controllers\BaseController;
use App\Models\Config;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use Smarty\Exception;
use function is_numeric;
use function trim;

final class SubController extends BaseController
{
    private array $update_field;
    private array $settings;

    public function __construct()
    {
        parent::__construct();
        $this->update_field = Config::getItemListByClass('subscribe');
        $this->settings = Config::getClass('subscribe');
    }

    /**
     * @throws Exception
     */
    public function index(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $settings = $this->settings;
        $settings['subscribe_enable'] = (bool) Config::obtainOrEnv('subscribe_enable', 'Subscribe', true);
        if (($settings['sub_url'] ?? '') === '') {
            $settings['sub_url'] = Config::getSubUrl();
        }

        return $response->write(
            $this->view()
                ->assign('update_field', $this->update_field)
                ->assign('settings', $settings)
                ->fetch('admin/setting/sub.tpl')
        );
    }

    public function save(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        foreach ($this->update_field as $item) {
            $value = $request->getParam($item);
            if ($item === 'subscribe_daily_rate') {
                $trimmed = trim((string) ($value ?? ''));
                if ($trimmed !== '' && (! is_numeric($trimmed) || (float) $trimmed < 0)) {
                    return $response->withJson([
                        'ret' => 0,
                        'msg' => '「日常」最大倍率必须是非负数字（支持小数，填 0 隐藏）',
                    ]);
                }
                $value = $trimmed === '' ? '1' : $trimmed;
            }
            if (! Config::set($item, $value)) {
                return $response->withJson([
                    'ret' => 0,
                    'msg' => '保存 ' . $item . ' 时出错',
                ]);
            }
        }

        return $response->withJson([
            'ret' => 1,
            'msg' => '保存成功',
        ]);
    }
}
