<?php

declare(strict_types=1);

namespace App\Services\MFA;

use App\Controllers\AuthController;
use App\Models\MFADevice;
use App\Models\User;
use App\Services\Cache;
use App\Utils\Tools;
use Exception;
use function array_map;
use function date;
use function error_log;
use function is_string;
use function json_decode;
use function json_encode;
use function random_bytes;
use function session_id;
use Webauthn\AuthenticatorAssertionResponse;
use Webauthn\AuthenticatorAttestationResponse;
use Webauthn\AuthenticatorSelectionCriteria;
use Webauthn\PublicKeyCredential;
use Webauthn\PublicKeyCredentialCreationOptions;
use Webauthn\PublicKeyCredentialDescriptor;
use Webauthn\PublicKeyCredentialRequestOptions;
use Webauthn\PublicKeyCredentialSource;

final class FIDO
{
    public static function registerRequest(User $user): array
    {
        AuthController::startSessionIfNeeded();
        $sid = session_id();
        if ($sid === '') {
            return ['ret' => 0, 'msg' => '会话异常，请刷新页面重试'];
        }
        $redis = Cache::client();
        if ($redis === null) {
            return ['ret' => 0, 'msg' => '缓存服务不可用，请稍后重试'];
        }
        $rpEntity = WebAuthn::generateRPEntity();
        $userEntity = WebAuthn::generateUserEntity($user);
        $authenticatorSelectionCriteria = AuthenticatorSelectionCriteria::create();
        $publicKeyCredentialCreationOptions =
            PublicKeyCredentialCreationOptions::create(
                $rpEntity,
                $userEntity,
                random_bytes(32),
                pubKeyCredParams: WebAuthn::getPublicKeyCredentialParametersList(),
                authenticatorSelection: $authenticatorSelectionCriteria,
                attestation: PublicKeyCredentialCreationOptions::ATTESTATION_CONVEYANCE_PREFERENCE_NONE,
                timeout: WebAuthn::$timeout,
            );
        $serializer = WebAuthn::getSerializer();
        $jsonObject = $serializer->serialize($publicKeyCredentialCreationOptions, 'json');
        $redis->setex('fido_register_' . $sid, 300, $jsonObject);
        return json_decode($jsonObject, true);
    }

    public static function registerHandle(User $user, array $data): array
    {
        AuthController::startSessionIfNeeded();
        $sid = session_id();
        if ($sid === '') {
            return ['ret' => 0, 'msg' => '会话异常，请刷新页面重试'];
        }
        $serializer = WebAuthn::getSerializer();
        try {
            $publicKeyCredential = $serializer->deserialize(
                json_encode($data),
                PublicKeyCredential::class,
                'json'
            );
        } catch (Exception $e) {
            error_log('FIDO registerHandle deserialize error: ' . $e->getMessage());
            return ['ret' => 0, 'msg' => '密钥数据无效'];
        }
        if (! isset($publicKeyCredential->response) || ! $publicKeyCredential->response instanceof AuthenticatorAttestationResponse) {
            return ['ret' => 0, 'msg' => '密钥类型错误'];
        }
        $redis = Cache::client();
        if ($redis === null) {
            return ['ret' => 0, 'msg' => '缓存服务不可用，请稍后重试'];
        }
        $rawOptions = $redis->get('fido_register_' . $sid);
        if (! is_string($rawOptions) || $rawOptions === '') {
            return ['ret' => 0, 'msg' => '注册请求已过期，请刷新页面重试'];
        }
        $publicKeyCredentialCreationOptions = $serializer->deserialize(
            $rawOptions,
            PublicKeyCredentialCreationOptions::class,
            'json'
        );

        try {
            $authenticatorAttestationResponseValidator = WebAuthn::getAuthenticatorAttestationResponseValidator();
            $publicKeyCredentialSource = $authenticatorAttestationResponseValidator->check(
                $publicKeyCredential->response,
                $publicKeyCredentialCreationOptions,
                Tools::getSiteDomain()
            );
        } catch (Exception) {
            return ['ret' => 0, 'msg' => '验证失败'];
        }
        $jsonStr = WebAuthn::getSerializer()->serialize($publicKeyCredentialSource, 'json');
        $jsonObject = json_decode($jsonStr);
        $mfaCredential = new MFADevice();
        $mfaCredential->userid = $user->id;
        $mfaCredential->rawid = $jsonObject->publicKeyCredentialId;
        $mfaCredential->body = $jsonStr;
        $mfaCredential->created_at = date('Y-m-d H:i:s');
        $mfaCredential->used_at = null;
        $mfaCredential->name = ($data['name'] ?? '') === '' ? null : (string) $data['name'];
        $mfaCredential->type = 'fido';
        $mfaCredential->save();
        $redis->del('fido_register_' . $sid);
        return ['ret' => 1, 'msg' => '注册成功'];
    }

    public static function assertRequest(User $user): array
    {
        AuthController::startSessionIfNeeded();
        $sid = session_id();
        if ($sid === '') {
            return ['ret' => 0, 'msg' => '会话异常，请刷新页面重试'];
        }
        try {
            $serializer = WebAuthn::getSerializer();
            $userCredentials = (new MFADevice())
                ->where('userid', $user->id)
                ->where('type', 'fido')
                ->select('body')->get();
            $credentials = [];
            foreach ($userCredentials as $credential) {
                $credentials[] = $serializer->deserialize($credential->body, PublicKeyCredentialSource::class, 'json');
            }
            $allowedCredentials = array_map(
                static function (PublicKeyCredentialSource $credential): PublicKeyCredentialDescriptor {
                    return $credential->getPublicKeyCredentialDescriptor();
                },
                $credentials
            );
            $publicKeyCredentialRequestOptions = PublicKeyCredentialRequestOptions::create(
                random_bytes(32),
                rpId: Tools::getSiteDomain(),
                allowCredentials: $allowedCredentials,
                userVerification: 'discouraged',
                timeout: WebAuthn::$timeout,
            );
            $jsonObject = $serializer->serialize($publicKeyCredentialRequestOptions, 'json');
            $redis = Cache::client();
            if ($redis === null) {
                return ['ret' => 0, 'msg' => '缓存服务不可用，请稍后重试'];
            }
            $redis->setex('fido_assertion_' . $sid, 300, $jsonObject);
            return json_decode($jsonObject, true);
        } catch (Exception $e) {
            error_log('FIDO assertRequest error: ' . $e->getMessage());
            return ['ret' => 0, 'msg' => '请求失败，请稍后重试'];
        }
    }

    public static function assertHandle(?User $user, array $data): array
    {
        AuthController::startSessionIfNeeded();
        $sid = session_id();
        if ($user === null || $sid === '' || ! isset($data['id']) || ! is_string($data['id'])) {
            return ['ret' => 0, 'msg' => '验证失败'];
        }
        $serializer = WebAuthn::getSerializer();
        try {
            $publicKeyCredential = $serializer->deserialize(json_encode($data), PublicKeyCredential::class, 'json');
        } catch (Exception $e) {
            error_log('FIDO assertHandle deserialize error: ' . $e->getMessage());
            return ['ret' => 0, 'msg' => '验证失败'];
        }
        if (! $publicKeyCredential->response instanceof AuthenticatorAssertionResponse) {
            return ['ret' => 0, 'msg' => '验证失败'];
        }
        $publicKeyCredentialSource = (new MFADevice())
            ->where('rawid', $data['id'])
            ->where('userid', $user->id)
            ->where('type', 'fido')
            ->first();
        if ($publicKeyCredentialSource === null) {
            return ['ret' => 0, 'msg' => '设备未注册'];
        }
        $redis = Cache::client();
        if ($redis === null) {
            return ['ret' => 0, 'msg' => '缓存服务不可用，请稍后重试'];
        }
        try {
            $rawOptions = $redis->get('fido_assertion_' . $sid);
            if (! is_string($rawOptions) || $rawOptions === '') {
                return ['ret' => 0, 'msg' => '验证请求已过期，请刷新页面重试'];
            }
            $publicKeyCredentialRequestOptions = $serializer->deserialize(
                $rawOptions,
                PublicKeyCredentialRequestOptions::class,
                'json'
            );
            $authenticatorAssertionResponseValidator = WebAuthn::getAuthenticatorAssertionResponseValidator();
            $publicKeyCredentialSource_body = $serializer->deserialize($publicKeyCredentialSource->body, PublicKeyCredentialSource::class, 'json');
            $result = $authenticatorAssertionResponseValidator->check(
                $publicKeyCredentialSource_body,
                $publicKeyCredential->response,
                $publicKeyCredentialRequestOptions,
                Tools::getSiteDomain(),
                $user->uuid,
            );
        } catch (Exception $e) {
            error_log('FIDO assertHandle error: ' . $e->getMessage());
            return ['ret' => 0, 'msg' => '验证失败'];
        }
        $publicKeyCredentialSource->body = $serializer->serialize($result, 'json');
        $publicKeyCredentialSource->used_at = date('Y-m-d H:i:s');
        $publicKeyCredentialSource->save();
        $redis->del('fido_assertion_' . $sid);
        return ['ret' => 1, 'msg' => '验证成功', 'userid' => $user->id];
    }
}
