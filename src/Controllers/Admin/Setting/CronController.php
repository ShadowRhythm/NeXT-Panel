<?php

declare(strict_types=1);

namespace App\Controllers\Admin\Setting;

use App\Controllers\BaseController;
use App\Models\Config;
use App\Models\Node;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use Smarty\Exception;
use function array_diff;
use function array_values;

final class CronController extends BaseController
{
    private array $update_field;
    private array $settings;

    public function __construct()
    {
        parent::__construct();
        $this->update_field = array_values(array_diff(Config::getItemListByClass('cron'), ['last_daily_job_time']));
        $this->settings = Config::getClass('cron');
    }

    /**
     * @throws Exception
     */
    public function index(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        return $response->write(
            $this->view()
                ->assign('update_field', $this->update_field)
                ->assign('settings', $this->settings)
                ->fetch('admin/setting/cron.tpl')
        );
    }

    public function save(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $daily_job_hour = (int) $request->getParam('daily_job_hour');
        $daily_job_minute = (int) $request->getParam('daily_job_minute');
        $cancelled_order_retention_days = $request->getParam('cancelled_order_retention_days');

        if ($daily_job_hour < 0 || $daily_job_hour > 23) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '每日任务执行时间的小时数必须在 0-23 之间',
            ]);
        }

        if ($daily_job_minute < 0 || $daily_job_minute > 59) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '每日任务执行时间的分钟数必须在 0-59 之间',
            ]);
        }

        if ($cancelled_order_retention_days !== null && (int) $cancelled_order_retention_days < 0) {
            return $response->withJson([
                'ret' => 0,
                'msg' => '已取消订单保留天数不能小于 0',
            ]);
        }

        foreach ($this->update_field as $item) {
            if ($item === 'daily_job_minute') {
                Config::set($item, $daily_job_minute - ($daily_job_minute % 5));
                continue;
            }

            if ($item === 'last_daily_job_time') {
                continue;
            }

            $value = $request->getParam($item);
            if ($value === null) {
                continue;
            }

            if (! Config::set($item, $value)) {
                return $response->withJson([
                    'ret' => 0,
                    'msg' => '保存 ' . $item . ' 时出错',
                ]);
            }

            if ($item === 'enable_detect_gfw' && ! (bool) $value) {
                Node::where('gfw_block', 1)->update(['gfw_block' => 0]);
            }
        }

        return $response->withJson([
            'ret' => 1,
            'msg' => '保存成功',
        ]);
    }
}
