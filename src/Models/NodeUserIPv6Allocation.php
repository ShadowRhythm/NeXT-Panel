<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Query\Builder;

/**
 * @property int    $id
 * @property int    $node_id
 * @property int    $user_id
 * @property int    $ipv6_epoch
 * @property string $ip
 * @property int    $active
 * @property int    $rotated_at
 * @property int    $created_at
 * @property int    $updated_at
 *
 * @mixin Builder
 */
final class NodeUserIPv6Allocation extends Model
{
    protected $connection = 'default';
    protected $table = 'node_user_ipv6_allocations';

    protected $casts = [
        'node_id' => 'int',
        'user_id' => 'int',
        'ipv6_epoch' => 'int',
        'active' => 'int',
        'rotated_at' => 'int',
        'created_at' => 'int',
        'updated_at' => 'int',
    ];
}
