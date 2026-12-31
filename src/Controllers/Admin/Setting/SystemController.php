<?php

declare(strict_types=1);

namespace App\Controllers\Admin\Setting;

use App\Controllers\BaseController;
use App\Models\Config;
use App\Services\I18n;
use App\Services\QQWryIpdb;
use App\Services\SiteImage;
use App\Utils\Tools;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use Smarty\Exception;
use function filter_var;
use function in_array;
use function is_dir;
use function trim;
use const BASE_PATH;
use const FILTER_VALIDATE_INT;

final class SystemController extends BaseController
{
    private array $update_field;
    private array $settings;

    public function __construct()
    {
        parent::__construct();
        $this->update_field = Config::getItemListByClass('system');
        $this->settings = Config::getClass('system');
    }

    /**
     * @throws Exception
     */
    public function index(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        // qqwry.ipdb 更新时间
        $ipdbPath = BASE_PATH . '/storage/qqwry.ipdb';
        $ipdbInfo = null;
        if (is_readable($ipdbPath)) {
            try {
                $reader = new QQWryIpdb($ipdbPath);
                $meta = $reader->getMeta();
                // ipdb meta 里有 build 字段（UTC 时间戳）
                $buildTs = $meta['build'] ?? 0;
                $ipdbInfo = $buildTs > 0
                    ? date('Y-m-d H:i', $buildTs) . ' UTC'
                    : '文件存在，版本未知';
            } catch (\Exception) {
                $ipdbInfo = '文件损坏';
            }
        }

        // MaxMind GeoLite2-City 更新时间
        $mmdbPath = BASE_PATH . '/storage/GeoLite2-City/GeoLite2-City.mmdb';
        if (! is_readable($mmdbPath)) {
            $mmdbPath = BASE_PATH . '/storage/GeoLite2-City.mmdb';
        }
        $maxmindInfo = null;
        if (is_readable($mmdbPath)) {
            $maxmindInfo = date('Y-m-d H:i', filemtime($mmdbPath));
        }

        $themes = [];
        foreach (Tools::getDir(BASE_PATH . '/resources/views') as $dir) {
            if (is_dir(BASE_PATH . '/resources/views/' . $dir)) {
                $themes[] = $dir;
            }
        }
        $locales = I18n::getLocaleList();

        // Populate effective values (DB overrides .config.php) so admins see real active settings
        $settings = $this->settings;
        $settings['appName'] = Config::getAppName();
        $settings['theme'] = (string) Config::obtainOrEnv('theme', 'theme', 'tabler');
        $settings['locale'] = (string) Config::obtainOrEnv('locale', 'locale', 'zh_CN');
        $settings['locale_auto_detect'] = (bool) Config::obtainOrEnv('locale_auto_detect', 'locale_auto_detect', true);
        $settings['jump_delay'] = (int) Config::obtainOrEnv('jump_delay', 'jump_delay', 1000);
        $settings['webAPI'] = (bool) Config::obtainOrEnv('webAPI', 'webAPI', true);
        $settings['checkNodeIp'] = (bool) Config::obtainOrEnv('checkNodeIp', 'checkNodeIp', true);

        return $response->write(
            $this->view()
                ->assign('update_field', $this->update_field)
                ->assign('settings', $settings)
                ->assign('themes', $themes)
                ->assign('locales', $locales)
                ->assign('ipdb_info', $ipdbInfo)
                ->assign('maxmind_info', $maxmindInfo)
                ->fetch('admin/setting/system.tpl')
        );
    }

    public function save(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $themes = Tools::getDir(BASE_PATH . '/resources/views');
        $locales = I18n::getLocaleList();

        $values = [];
        foreach ($this->update_field as $item) {
            $raw = $request->getParam($item);
            $trimmed = trim((string) ($raw ?? ''));

            if (in_array($item, ['site_logo', 'site_icon'], true) && $trimmed !== '' && ! SiteImage::isAddress($trimmed)) {
                return $response->withJson([
                    'ret' => 0,
                    'msg' => $item . ' 地址格式不正确，请以 https://、http:// 或 / 开头',
                ]);
            }

            if ($item === 'theme' && $trimmed !== '' && ! in_array($trimmed, $themes, true)) {
                return $response->withJson([
                    'ret' => 0,
                    'msg' => '所选默认主题不存在',
                ]);
            }

            if ($item === 'locale' && $trimmed !== '' && ! in_array($trimmed, $locales, true)) {
                return $response->withJson([
                    'ret' => 0,
                    'msg' => '所选默认语言不支持',
                ]);
            }

            if ($item === 'jump_delay') {
                $delay = filter_var($trimmed, FILTER_VALIDATE_INT);
                if ($delay === false || $delay < 0) {
                    return $response->withJson([
                        'ret' => 0,
                        'msg' => '跳转延时必须是非负整数（毫秒）',
                    ]);
                }
            }

            $values[$item] = $raw;
        }

        foreach ($values as $item => $value) {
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
