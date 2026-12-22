<?php

declare(strict_types=1);

namespace App\Models;

use App\Services\Cache;
use App\Utils\Tools;
use Exception;
use Illuminate\Database\Query\Builder;
use function dns_get_record;
use function hash;
use function time;
use const DNS_A;
use const DNS_AAAA;

/**
 * @property int    $id                      节点ID
 * @property string $name                    节点名称
 * @property int    $type                    节点启用
 * @property string $server                  节点地址
 * @property string $custom_config           自定义配置
 * @property int    $sort                    节点类型
 * @property float  $traffic_rate            流量倍率
 * @property int    $is_dynamic_rate         是否启用动态流量倍率
 * @property int    $dynamic_rate_type       动态流量倍率计算方式
 * @property string $dynamic_rate_config     动态流量倍率配置
 * @property int    $node_class              节点等级
 * @property int    $node_speedlimit         节点限速
 * @property int    $node_bandwidth          节点流量
 * @property int    $node_bandwidth_limit    节点流量限制
 * @property int    $bandwidthlimit_resetday 流量重置日
 * @property int    $node_heartbeat          节点心跳
 * @property int    $online_user             节点在线用户
 * @property string $ipv4                    IPv4地址
 * @property string $ipv6                    IPv6地址
 * @property ?string $user_ipv6_prefix       节点心跳上报的独立IPv6前缀
 * @property int     $user_ipv6_status       独立IPv6健康状态(0=未上报/未开启,1=正常,-1=异常回退)
 * @property int     $user_ipv6_status_updated_at 独立IPv6状态最后变更时间
 * @property int    $node_group              节点群组
 * @property string $remark                  节点备注
 * @property int    $online                  在线状态
 * @property int    $gfw_block               是否被GFW封锁
 * @property string $password                后端连接密码
 * @property string $backend_version         后端版本号
 * @property int    $upgrade_pending         待升级标志
 * @property int    $restart_pending         待重启标志
 *
 * @mixin Builder
 */
final class Node extends Model
{
    protected $connection = 'default';
    protected $table = 'node';

    protected $casts = [
        'sort' => 'int',
        'type' => 'int',
        'upgrade_pending' => 'int',
        'restart_pending' => 'int',
        'traffic_rate' => 'float',
        'user_ipv6_status' => 'int',
        'user_ipv6_status_updated_at' => 'int',
    ];

    /**
     * 节点状态颜色
     */
    public function getColorAttribute(): string
    {
        return match ($this->getNodeOnlineStatus()) {
            0 => 'orange',
            1 => 'green',
            default => 'red',
        };
    }

    public function getConnectionTypeAttribute(): int
    {
        // 0 = IPv4, 1 = IPv6, 2 = DualStack
        return $this->ipv6 !== '::1' && $this->ipv4 !== '127.0.0.1' ? 2 : ($this->ipv4 !== '127.0.0.1' ? 0 : 1);
    }

    /**
     * 节点是否显示和隐藏
     */
    public function type(): string
    {
        return $this->type ? '显示' : '隐藏';
    }

    /**
     * 节点类型
     */
    public function sort(): string
    {
        return match ($this->sort) {
            0 => 'Shadowsocks',
            1 => 'Shadowsocks2022',
            2 => 'TUIC',
            3 => 'WireGuard',
            4 => 'Hysteria2',
            5 => 'AnyTLS',
            11 => 'Vmess',
            14 => 'Trojan',
            15 => 'VLESS',
            default => '未知',
        };
    }

    public function isDynamicRate(): string
    {
        return $this->is_dynamic_rate ? '是' : '否';
    }

    public function dynamicRateType(): string
    {
        return match ($this->dynamic_rate_type) {
            0 => 'Logistic',
            1 => 'Linear',
            default => '未知',
        };
    }

    /**
     * 获取节点在线状态
     *
     * @return int 0 = new node, -1 = offline, 1 = online
     */
    public function getNodeOnlineStatus(): int
    {
        return (int) $this->node_heartbeat === 0 ? 0 : ((int) $this->node_heartbeat + 600 > time() ? 1 : -1);
    }

    public static function tokenCacheKey(string $token): string
    {
        return 'node_token_' . hash('sha256', $token);
    }

    public static function forgetTokenCache(?string $token): void
    {
        if ($token === null || $token === '') {
            return;
        }

        Cache::forget(self::tokenCacheKey($token));
    }

    public static function forgetAllTokenCaches(): void
    {
        $passwords = self::pluck('password');
        foreach ($passwords as $password) {
            self::forgetTokenCache((string) $password);
        }
    }

    /**
     * 更新节点 IP
     */
    public function updateNodeIp(): void
    {
        if (Tools::isIPv4($this->server)) {
            $this->ipv4 = $this->server;
            $this->ipv6 = '::1';
        } elseif (Tools::isIPv6($this->server)) {
            $this->ipv4 = '127.0.0.1';
            $this->ipv6 = $this->server;
        } else {
            try {
                $result = dns_get_record($this->server, DNS_A + DNS_AAAA);
                $this->ipv4 = $result[0]['ip'] ?? '127.0.0.1';
                $this->ipv6 = $result[1]['ipv6'] ?? '::1';
            } catch (Exception) {
                $this->ipv4 = '127.0.0.1';
                $this->ipv6 = '::1';
            }
        }
    }
}
