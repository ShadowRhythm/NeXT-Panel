<?php

declare(strict_types=1);

namespace App\Services;

use Illuminate\Database\Eloquent\Builder;
use Psr\Http\Message\ServerRequestInterface;
use Illuminate\Support\Collection;
use function array_key_exists;
use function in_array;
use function is_array;
use function is_string;
use function max;
use function min;
use function str_contains;
use function str_replace;
use function strtolower;

final class DataTable
{
    /** @return array{data: Collection, draw: int, recordsTotal: int, recordsFiltered: int} */
    public static function paginate(
        Builder $query,
        ServerRequestInterface $request,
        array $searchable,
        array $orderable
    ): array {
        $total = (clone $query)->count();
        $body = $request->getParsedBody();
        $queryParams = $request->getQueryParams();
        $input = is_array($body) ? $body : $queryParams;
        $search = $input['search']['value'] ?? '';
        if (is_string($search) && $search !== '') {
            $escapedSearch = str_replace(['\\', '%', '_'], ['\\\\', '\\%', '\\_'], $search);
            $query->where(static function (Builder $query) use ($escapedSearch, $searchable): void {
                $pattern = '%' . $escapedSearch . '%';
                foreach ($searchable as $index => $column) {
                    $method = $index === 0 ? 'whereRaw' : 'orWhereRaw';
                    $query->{$method}("{$column} LIKE ? ESCAPE ?", [$pattern, '\\']);
                }
            });
        }

        $filtered = (clone $query)->count();
        $order = $input['order'][0] ?? [];
        $columnIndex = (int) ($order['column'] ?? -1);
        $columns = $input['columns'] ?? [];
        $columnName = $columns[$columnIndex]['data'] ?? '';
        $columnName = is_string($columnName) ? $columnName : '';
        $direction = strtolower((string) ($order['dir'] ?? 'desc')) === 'asc' ? 'asc' : 'desc';
        if (array_key_exists($columnName, $orderable) && is_string($orderable[$columnName])) {
            $orderTarget = $orderable[$columnName];
            if (str_contains($orderTarget, '+') || str_contains($orderTarget, '(')) {
                $query->orderByRaw("{$orderTarget} {$direction}");
            } else {
                $query->orderBy($orderTarget, $direction);
            }
        } elseif (in_array($columnName, $orderable, true)) {
            $query->orderBy($columnName, $direction);
        } else {
            $query->orderBy('id', 'desc');
        }

        $start = max(0, (int) ($input['start'] ?? 0));
        $length = (int) ($input['length'] ?? 10);
        $length = $length < 1 ? 100 : min($length, 100);

        return [
            'data' => $query->offset($start)->limit($length)->get(),
            'draw' => max(0, (int) ($input['draw'] ?? 0)),
            'recordsTotal' => $total,
            'recordsFiltered' => $filtered,
        ];
    }
}
