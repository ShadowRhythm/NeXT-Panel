<?php

declare(strict_types=1);

namespace App\Services;

use App\Controllers\User\ServerController;
use App\Models\Config;
use App\Models\Link;
use App\Models\Node;
use App\Services\Subscribe\AnyTLS;
use App\Services\Subscribe\Clash;
use App\Services\Subscribe\Hysteria2;
use App\Services\Subscribe\Json;
use App\Services\Subscribe\Loon;
use App\Services\Subscribe\Only;
use App\Services\Subscribe\QuantumultX;
use App\Services\Subscribe\SingBox;
use App\Services\Subscribe\SIP002;
use App\Services\Subscribe\SIP008;
use App\Services\Subscribe\SS;
use App\Services\Subscribe\Stash;
use App\Services\Subscribe\Trojan;
use App\Services\Subscribe\V2Ray;
use App\Services\Subscribe\V2RayJson;
use App\Services\Subscribe\VLESS;
use App\Utils\Tools;
use Illuminate\Support\Collection;
use function strcasecmp;
use function strcmp;
use const PHP_INT_MAX;

final class Subscribe
{
    /**
     * Preferred region order for subscription node lists; remaining regions follow alphabetically.
     *
     * @var array<string, int>
     */
    private const REGION_PRIORITY = [
        'US' => 0,
        'JP' => 1,
        'SG' => 2,
        'HK' => 3,
    ];

    /**
     * Subscription display suffix mapped from node_class (0..5 => F..A, higher class = higher grade).
     *
     * @var array<int, string>
     */
    private const NODE_CLASS_LABELS = [
        0 => 'F',
        1 => 'E',
        2 => 'D',
        3 => 'C',
        4 => 'B',
        5 => 'A',
    ];

    private static ?Only $activeFilter = null;

    public static function getUniversalSubLink($user): string
    {
        $userid = $user->id;
        $token = (new Link())->where('userid', $userid)->first();

        if ($token === null) {
            $token = new Link();
            $token->userid = $userid;
            $token->token = Tools::genSubToken();
            $token->save();
        }

        return Config::getSubUrl() . '/sub/' . $token->token;
    }

    public static function getUserNodes($user, bool $show_all_nodes = false, bool $append_class_label = false): Collection
    {
        $query = Node::query();
        $query->where('type', 1);

        if (! $show_all_nodes) {
            $query->where('node_class', '<=', $user->class);
        }

        if (! $user->is_admin) {
            $group = ($user->node_group !== 0 ? [0, $user->node_group] : [0]);
            $query->whereIn('node_group', $group);
        }

        $nodes = $query->where(static function ($query): void {
            $query->where('node_bandwidth_limit', '=', 0)->orWhereRaw('node_bandwidth < node_bandwidth_limit');
        })->orderBy('name')
            ->get();

        $sorted = self::sortNodesByRegionPriority($nodes);

        if (self::$activeFilter !== null && ! self::$activeFilter->isAll()) {
            $filter = self::$activeFilter;
            $sorted = $sorted->filter(static fn ($node): bool => $filter->matches($node))->values();
        }

        if ($append_class_label) {
            foreach ($sorted as $node) {
                $node->name = self::appendNodeClassLabel((string) $node->name, (int) $node->node_class);
            }
        }

        return $sorted;
    }

    /**
     * Append the grade label (|<F..A>) derived from node_class to a subscription node name.
     */
    public static function appendNodeClassLabel(string $name, int $nodeClass): string
    {
        $label = self::NODE_CLASS_LABELS[$nodeClass] ?? '';
        if ($label === '') {
            return $name;
        }

        return $name . '|' . $label;
    }

    /**
     * Sort nodes with US, JP, SG, HK first, then all others alphabetically by name.
     */
    public static function sortNodesByRegionPriority(Collection $nodes): Collection
    {
        return $nodes->sort(static function ($a, $b): int {
            $nameA = (string) ($a->name ?? '');
            $nameB = (string) ($b->name ?? '');
            $codeA = ServerController::resolveNodeCountry($nameA)['code'];
            $codeB = ServerController::resolveNodeCountry($nameB)['code'];

            $prioA = self::REGION_PRIORITY[$codeA] ?? PHP_INT_MAX;
            $prioB = self::REGION_PRIORITY[$codeB] ?? PHP_INT_MAX;
            if ($prioA !== $prioB) {
                return $prioA <=> $prioB;
            }

            $cmp = strcasecmp($nameA, $nameB);
            return $cmp !== 0 ? $cmp : strcmp($nameA, $nameB);
        })->values();
    }

    public static function getActiveFilterSuffix(): string
    {
        return self::$activeFilter !== null ? self::$activeFilter->querySuffix() : '';
    }

    public static function getContent($user, string $type, ?Only $only = null): string
    {
        self::$activeFilter = $only;
        try {
            return self::getClient($type)->getContent($user);
        } finally {
            self::$activeFilter = null;
        }
    }

    public static function getClient(string $type): Json|SS|SIP002|V2Ray|Trojan|Clash|Stash|Loon|SIP008|SingBox|V2RayJson|QuantumultX|Hysteria2|AnyTLS|VLESS
    {
        return match ($type) {
            'ss' => new SS(),
            'sip002' => new SIP002(),
            'v2ray' => new V2Ray(),
            'vless' => new VLESS(),
            'trojan' => new Trojan(),
            'clash' => new Clash(),
            'stash' => new Stash(),
            'loon' => new Loon(),
            'sip008' => new SIP008(),
            'singbox' => new SingBox(),
            'v2rayjson' => new V2RayJson(),
            'qx' => new QuantumultX(),
            'hysteria2', 'hysteria', 'hy2' => new Hysteria2(),
            'anytls' => new AnyTLS(),
            default => new Json(),
        };
    }
}
