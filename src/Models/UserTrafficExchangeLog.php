<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Query\Builder;

/**
 * @property int     $id
 * @property int     $user_id
 * @property int     $target_class
 * @property int     $days
 * @property int     $cost_bytes
 * @property int     $from_class
 * @property ?string $from_expire
 * @property string  $to_expire
 * @property int     $transfer_before
 * @property int     $transfer_after
 * @property int     $created_at
 *
 * @mixin Builder
 */
final class UserTrafficExchangeLog extends Model
{
    protected $connection = 'default';
    protected $table = 'user_traffic_exchange_log';

    protected $casts = [
        'user_id' => 'int',
        'target_class' => 'int',
        'days' => 'int',
        'cost_bytes' => 'int',
        'from_class' => 'int',
        'transfer_before' => 'int',
        'transfer_after' => 'int',
        'created_at' => 'int',
    ];
}
