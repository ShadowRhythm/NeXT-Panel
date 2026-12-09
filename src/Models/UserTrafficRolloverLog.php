<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Query\Builder;

/**
 * @property int    $id
 * @property int    $user_id
 * @property int    $from_order_id
 * @property int    $to_order_id
 * @property int    $eligible_bytes
 * @property float  $rate
 * @property int    $rollover_bytes
 * @property int    $created_at
 *
 * @mixin Builder
 */
final class UserTrafficRolloverLog extends Model
{
    protected $connection = 'default';
    protected $table = 'user_traffic_rollover_log';

    protected $casts = [
        'user_id' => 'int',
        'from_order_id' => 'int',
        'to_order_id' => 'int',
        'eligible_bytes' => 'int',
        'rate' => 'float',
        'rollover_bytes' => 'int',
        'created_at' => 'int',
    ];
}
