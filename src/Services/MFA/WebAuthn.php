<?php

declare(strict_types=1);

namespace App\Services\MFA;

use App\Controllers\AuthController;
use App\Models\Config;
use App\Models\MFADevice;
use App\Models\User;
use App\Services\Cache;
use App\Utils\Tools;
use function date;
use function error_log;
use function is_string;
use function json_decode;
use function json_encode;
use function random_bytes;
use function session_id;
use Cose\Algorithm\Manager;
use Cose\Algorithm\Signature\ECDSA;
use Cose\Algorithm\Signature\RSA;
use Cose\Algorithms;
use Exception;
use Symfony\Component\Clock\NativeClock;
use Symfony\Component\Serializer\SerializerInterface;
use Webauthn\AttestationStatement\AndroidKeyAttestationStatementSupport;
use Webauthn\AttestationStatement\AppleAttestationStatementSupport;
use Webauthn\AttestationStatement\AttestationStatementSupportManager;
use Webauthn\AttestationStatement\FidoU2FAttestationStatementSupport;
use Webauthn\AttestationStatement\NoneAttestationStatementSupport;
use Webauthn\AttestationStatement\PackedAttestationStatementSupport;
use Webauthn\AttestationStatement\TPMAttestationStatementSupport;
use Webauthn\AuthenticatorAssertionResponse;
use Webauthn\AuthenticatorAssertionResponseValidator;
use Webauthn\AuthenticatorAttestationResponse;
use Webauthn\AuthenticatorAttestationResponseValidator;
use Webauthn\AuthenticatorSelectionCriteria;
use Webauthn\CeremonyStep\CeremonyStepManagerFactory;
use Webauthn\Denormalizer\WebauthnSerializerFactory;
use Webauthn\PublicKeyCredential;
use Webauthn\PublicKeyCredentialCreationOptions;
use Webauthn\PublicKeyCredentialParameters;
use Webauthn\PublicKeyCredentialRequestOptions;
use Webauthn\PublicKeyCredentialRpEntity;
use Webauthn\PublicKeyCredentialSource;
use Webauthn\PublicKeyCredentialUserEntity;

final class WebAuthn
{
    public static int $timeout = 30_000;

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
        try {
            $rpEntity = self::generateRPEntity();
            $userEntity = self::generateUserEntity($user);
            $authenticatorSelectionCriteria = AuthenticatorSelectionCriteria::create(
                userVerification: AuthenticatorSelectionCriteria::USER_VERIFICATION_REQUIREMENT_REQUIRED,
                residentKey: AuthenticatorSelectionCriteria::RESIDENT_KEY_REQUIREMENT_REQUIRED
            );
            $publicKeyCredentialCreationOptions =
                PublicKeyCredentialCreationOptions::create(
                    $rpEntity,
                    $userEntity,
                    random_bytes(32),
                    pubKeyCredParams: self::getPublicKeyCredentialParametersList(),
                    authenticatorSelection: $authenticatorSelectionCriteria,
                    attestation: PublicKeyCredentialCreationOptions::ATTESTATION_CONVEYANCE_PREFERENCE_NONE,
                    timeout: self::$timeout,
                );
            $serializer = self::getSerializer();
            $jsonObject = $serializer->serialize($publicKeyCredentialCreationOptions, 'json');
            $redis->setex('webauthn_register_' . $sid, 300, $jsonObject);
            return json_decode($jsonObject, true);
        } catch (Exception $e) {
            error_log('WebAuthn registerRequest error: ' . $e->getMessage());
            return [
                'ret' => 0,
                'msg' => '请求失败，请稍后重试',
            ];
        }
    }

    public static function generateRPEntity(): PublicKeyCredentialRpEntity
    {
        return PublicKeyCredentialRpEntity::create(Config::getAppName(), Tools::getSiteDomain());
    }

    public static function generateUserEntity(User $user): PublicKeyCredentialUserEntity
    {
        return PublicKeyCredentialUserEntity::create(
            $user->email,
            $user->uuid,
            $user->email
        );
    }

    public static function getPublicKeyCredentialParametersList(): array
    {
        return [
            PublicKeyCredentialParameters::create('public-key', Algorithms::COSE_ALGORITHM_ES256K),
            PublicKeyCredentialParameters::create('public-key', Algorithms::COSE_ALGORITHM_ES256),
            PublicKeyCredentialParameters::create('public-key', Algorithms::COSE_ALGORITHM_RS256),
            PublicKeyCredentialParameters::create('public-key', Algorithms::COSE_ALGORITHM_PS256),
            PublicKeyCredentialParameters::create('public-key', Algorithms::COSE_ALGORITHM_ED256),
        ];
    }

    public static function getSerializer(): SerializerInterface
    {
        $clock = new NativeClock();
        $coseAlgorithmManager = Manager::create();
        $coseAlgorithmManager->add(ECDSA\ES256::create());
        $coseAlgorithmManager->add(RSA\RS256::create());
        $attestationStatementSupportManager = AttestationStatementSupportManager::create();
        $attestationStatementSupportManager->add(NoneAttestationStatementSupport::create());
        $attestationStatementSupportManager->add(FidoU2FAttestationStatementSupport::create());
        $attestationStatementSupportManager->add(AppleAttestationStatementSupport::create());
        $attestationStatementSupportManager->add(AndroidKeyAttestationStatementSupport::create());
        $attestationStatementSupportManager->add(TPMAttestationStatementSupport::create($clock));
        $attestationStatementSupportManager->add(PackedAttestationStatementSupport::create($coseAlgorithmManager));
        $factory = new WebauthnSerializerFactory($attestationStatementSupportManager);
        return $factory->create();
    }

    public static function assertRequest(): array
    {
        AuthController::startSessionIfNeeded();
        $sid = session_id();
        if ($sid === '') {
            return ['ret' => 0, 'msg' => '会话异常，请刷新页面重试'];
        }
        try {
            $publicKeyCredentialRequestOptions = self::getPublicKeyCredentialRequestOptions();
            $serializer = self::getSerializer();
            $jsonObject = $serializer->serialize($publicKeyCredentialRequestOptions, 'json');
            $redis = Cache::client();
            if ($redis === null) {
                return ['ret' => 0, 'msg' => '缓存服务不可用，请稍后重试'];
            }
            $redis->setex('webauthn_assertion_' . $sid, 300, $jsonObject);
            return json_decode($jsonObject, true);
        } catch (Exception $e) {
            error_log('WebAuthn assertRequest error: ' . $e->getMessage());
            return [
                'ret' => 0,
                'msg' => '请求失败，请稍后重试',
            ];
        }
    }

    public static function getPublicKeyCredentialRequestOptions(): PublicKeyCredentialRequestOptions
    {
        return PublicKeyCredentialRequestOptions::create(
            random_bytes(32),
            rpId: Tools::getSiteDomain(),
            userVerification: PublicKeyCredentialRequestOptions::USER_VERIFICATION_REQUIREMENT_REQUIRED,
            timeout: self::$timeout,
        );
    }

    public static function assertHandle(array $data): array
    {
        AuthController::startSessionIfNeeded();
        $sid = session_id();
        if ($sid === '' || ! isset($data['id']) || ! is_string($data['id'])) {
            return ['ret' => 0, 'msg' => '验证失败'];
        }
        $serializer = self::getSerializer();
        try {
            $publicKeyCredential = $serializer->deserialize(json_encode($data), PublicKeyCredential::class, 'json');
        } catch (Exception $e) {
            error_log('WebAuthn assertHandle deserialize error: ' . $e->getMessage());
            return ['ret' => 0, 'msg' => '验证失败'];
        }
        if (! $publicKeyCredential->response instanceof AuthenticatorAssertionResponse) {
            return ['ret' => 0, 'msg' => '验证失败'];
        }
        $publicKeyCredentialSource = (new MFADevice())
            ->where('rawid', $data['id'])
            ->where('type', 'passkey')
            ->first();
        if ($publicKeyCredentialSource === null) {
            return ['ret' => 0, 'msg' => '设备未注册'];
        }
        $user = (new User())->where('id', $publicKeyCredentialSource->userid)->first();
        if ($user === null) {
            return ['ret' => 0, 'msg' => '用户不存在'];
        }
        $redis = Cache::client();
        if ($redis === null) {
            return ['ret' => 0, 'msg' => '缓存服务不可用，请稍后重试'];
        }
        try {
            $rawOptions = $redis->get('webauthn_assertion_' . $sid);
            if (! is_string($rawOptions) || $rawOptions === '') {
                return ['ret' => 0, 'msg' => '验证请求已过期，请刷新页面重试'];
            }
            $publicKeyCredentialRequestOptions = $serializer->deserialize(
                $rawOptions,
                PublicKeyCredentialRequestOptions::class,
                'json'
            );
            $authenticatorAssertionResponseValidator = self::getAuthenticatorAssertionResponseValidator();
            $publicKeyCredentialSource_body = $serializer->deserialize($publicKeyCredentialSource->body, PublicKeyCredentialSource::class, 'json');
            $result = $authenticatorAssertionResponseValidator->check(
                $publicKeyCredentialSource_body,
                $publicKeyCredential->response,
                $publicKeyCredentialRequestOptions,
                Tools::getSiteDomain(),
                $user->uuid,
            );
        } catch (Exception $e) {
            error_log('WebAuthn assertHandle error: ' . $e->getMessage());
            return ['ret' => 0, 'msg' => '验证失败'];
        }
        $publicKeyCredentialSource->body = $serializer->serialize($result, 'json');
        $publicKeyCredentialSource->used_at = date('Y-m-d H:i:s');
        $publicKeyCredentialSource->save();
        $redis->del('webauthn_assertion_' . $sid);
        return ['ret' => 1, 'msg' => '验证成功', 'user' => $user];
    }

    public static function getAuthenticatorAssertionResponseValidator(): AuthenticatorAssertionResponseValidator
    {
        $csmFactory = new CeremonyStepManagerFactory();
        $requestCSM = $csmFactory->requestCeremony();
        return AuthenticatorAssertionResponseValidator::create(
            ceremonyStepManager: $requestCSM
        );
    }

    public static function registerHandle(User $user, array $data): array
    {
        AuthController::startSessionIfNeeded();
        $sid = session_id();
        if ($sid === '') {
            return ['ret' => 0, 'msg' => '会话异常，请刷新页面重试'];
        }
        try {
            $serializer = self::getSerializer();
            try {
                $publicKeyCredential = $serializer->deserialize(
                    json_encode($data),
                    PublicKeyCredential::class,
                    'json'
                );
            } catch (Exception $e) {
                error_log('WebAuthn registerHandle deserialize error: ' . $e->getMessage());
                return ['ret' => 0, 'msg' => '密钥数据无效'];
            }
            if (! isset($publicKeyCredential->response) || ! $publicKeyCredential->response instanceof AuthenticatorAttestationResponse) {
                return ['ret' => 0, 'msg' => '密钥类型错误'];
            }
            $redis = Cache::client();
            if ($redis === null) {
                return ['ret' => 0, 'msg' => '缓存服务不可用，请稍后重试'];
            }
            $rawOptions = $redis->get('webauthn_register_' . $sid);
            if (! is_string($rawOptions) || $rawOptions === '') {
                return ['ret' => 0, 'msg' => '注册请求已过期，请刷新页面重试'];
            }
            $publicKeyCredentialCreationOptions = $serializer->deserialize(
                $rawOptions,
                PublicKeyCredentialCreationOptions::class,
                'json'
            );

            try {
                $authenticatorAttestationResponseValidator = self::getAuthenticatorAttestationResponseValidator();
                $publicKeyCredentialSource = $authenticatorAttestationResponseValidator->check(
                    $publicKeyCredential->response,
                    $publicKeyCredentialCreationOptions,
                    Tools::getSiteDomain(),
                );
            } catch (Exception) {
                return ['ret' => 0, 'msg' => '验证失败'];
            }
            // save public key credential source
            $jsonStr = self::getSerializer()->serialize($publicKeyCredentialSource, 'json');
            $jsonObject = json_decode($jsonStr);
            $webauthn = new MFADevice();
            $webauthn->userid = $user->id;
            $webauthn->rawid = $jsonObject->publicKeyCredentialId;
            $webauthn->body = $jsonStr;
            $webauthn->created_at = date('Y-m-d H:i:s');
            $webauthn->used_at = null;
            $webauthn->name = ($data['name'] ?? '') === '' ? null : (string) $data['name'];
            $webauthn->type = 'passkey';
            $webauthn->save();
            $redis->del('webauthn_register_' . $sid);
            return ['ret' => 1, 'msg' => '注册成功'];
        } catch (Exception $e) {
            error_log('WebAuthn registerHandle error: ' . $e->getMessage());
            return ['ret' => 0, 'msg' => '请求失败，请稍后重试'];
        }
    }

    public static function getAuthenticatorAttestationResponseValidator(): AuthenticatorAttestationResponseValidator
    {
        $csmFactory = new CeremonyStepManagerFactory();
        $creationCSM = $csmFactory->creationCeremony();
        return AuthenticatorAttestationResponseValidator::create(
            ceremonyStepManager: $creationCSM
        );
    }
}
