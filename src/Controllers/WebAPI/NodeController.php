<?php

declare(strict_types=1);

namespace App\Controllers\WebAPI;

use App\Controllers\BaseController;
use App\Models\Config;
use App\Models\Node;
use App\Utils\ResponseHelper;
use App\Utils\Tools;
use App\Models\StreamMedia;
use Psr\Http\Message\ResponseInterface;
use Slim\Http\Response;
use Slim\Http\ServerRequest;
use function base64_decode;
use function is_array;
use function is_numeric;
use function is_string;
use function json_decode;
use function json_encode;
use function preg_match;
use function strlen;
use function time;
use const VERSION;

final class NodeController extends BaseController
{
    private const MAX_REPORT_CONTENT_BYTES = 1_048_576; // 1 MB base64 cap

    /**
     * @param array     $args
     */
    public function saveReport(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $node_id = $request->getParam('node_id');
        if (! is_numeric($node_id) || (int) $node_id <= 0) {
            return ResponseHelper::error($response, 'Invalid node_id.');
        }

        $targetId = (int) $node_id;
        /** @var Node|null $verifiedNode */
        $verifiedNode = $request->getAttribute('node');
        if ($verifiedNode instanceof Node && (int) $verifiedNode->id !== $targetId) {
            return ResponseHelper::error($response, 'Node mismatch.');
        }

        $node = $verifiedNode instanceof Node ? $verifiedNode : (new Node())->find($targetId);
        if ($node === null) {
            return ResponseHelper::error($response, 'Node not found.');
        }

        if ((int) $node->type === 0) {
            return ResponseHelper::error($response, 'Node is not enabled.');
        }

        $content = $request->getParam('content');
        if (! is_string($content) || $content === '' || strlen($content) > self::MAX_REPORT_CONTENT_BYTES) {
            return ResponseHelper::error($response, 'Invalid report content.');
        }

        $decoded = base64_decode($content, true);
        if ($decoded === false) {
            return ResponseHelper::error($response, 'Invalid report encoding.');
        }

        $result = json_decode($decoded, true);
        if (! is_array($result)) {
            return ResponseHelper::error($response, 'Invalid report payload.');
        }

        $report = new StreamMedia();
        $report->node_id = $targetId;
        $report->result = (string) json_encode($result);
        $report->created_at = time();
        $report->save();

        return $response->withJson([
            'ret' => 1,
            'data' => 'ok',
        ]);
    }
    /**
     * GET /mod_mu/nodes/{id}/info
     */
    public function getInfo(ServerRequest $request, Response $response, array $args): ResponseInterface
    {
        $targetId = (int) $args['id'];
        /** @var Node|null $verifiedNode */
        $verifiedNode = $request->getAttribute('node');
        if ($verifiedNode instanceof Node && (int) $verifiedNode->id !== $targetId) {
            return ResponseHelper::error($response, 'Node mismatch.');
        }

        $node = $verifiedNode instanceof Node ? $verifiedNode : (new Node())->find($targetId);

        if ($node === null) {
            return ResponseHelper::error($response, 'Node not found.');
        }

        if ((int) $node->type === 0) {
            return ResponseHelper::error($response, 'Node is not enabled.');
        }

        $data = [
            'node_speedlimit' => $node->node_speedlimit,
            'sort' => $node->sort,
            'server' => $node->server,
            'custom_config' => Tools::decodeCustomConfig($node->custom_config),
            'type' => Config::getAppName(),
            'version' => $this->convertVersionFormat(VERSION),
        ];

        return ResponseHelper::successWithDataEtag($request, $response, $data);
    }

    /**
     * Convert version format from YY.M.P to YYYY.M.P for backward compatibility
     * This ensures XrayR and other backends can correctly compare versions
     *
     * @param string $version Version string in YY.M.P format (e.g., "25.1.0")
     *
     * @return string Version string in YYYY.M.P format (e.g., "2025.1.0")
     */
    private function convertVersionFormat(string $version): string
    {
        // Match version pattern: YY.M.P
        if (preg_match('/^(\d{2})\.(\d+)\.(\d+)$/', $version, $matches)) {
            $year = (int) $matches[1];
            $month = $matches[2];
            $patch = $matches[3];

            // Convert 2-digit year to 4-digit year
            // Assume years 00-99 map to 2000-2099
            $fullYear = 2000 + $year;

            return "{$fullYear}.{$month}.{$patch}";
        }

        // If format doesn't match, return original version
        return $version;
    }
}
