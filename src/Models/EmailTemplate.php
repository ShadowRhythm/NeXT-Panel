<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Query\Builder;

/**
 * @property int    $id         模板ID
 * @property string $name       模板名称
 * @property string $subject    邮件主题
 * @property string $content    邮件HTML内容
 * @property int    $created_at 创建时间
 * @property int    $updated_at 更新时间
 *
 * @mixin Builder
 */
final class EmailTemplate extends Model
{
    protected $connection = 'default';
    protected $table = 'email_template';
}
