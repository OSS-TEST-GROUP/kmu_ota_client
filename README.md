# kmu_ota_client

국민대학교에서 개발한 Adaptive AUTOSAR용 OTA Client입니다. Obigo
Multi-Middleware Framework(MMF) `v0.2.0`의 OTA Manager와 DDS로 통신하여
Client 등록과 애플리케이션 상태 정보 수신 기능을 제공합니다.

## 1. 개요

| 항목 | 현재 기준 |
| --- | --- |
| 애플리케이션 | Adaptive AUTOSAR OTA Client |
| Adaptive Platform | PopcornSAR PARA R20-11_25.07.03 |
| 연동 대상 | Obigo MMF OTA Manager `v0.2.0` |
| DDS | OTA Client: Cyclone DDS / OTA Manager: Fast DDS |
| 기본 DDS Domain ID | `42` |

현재 배포 범위는 OTA Manager와의 등록 및 상태 메시지 통신입니다. 실제 소프트웨어
패키지의 전송·설치·활성화·롤백은 포함하지 않습니다.

## 2. 주요 기능

- OTA Client 이름과 애플리케이션 목록 등록
- 등록 응답 확인 및 `client_id` 저장
- OTA Manager 준비 신호 수신 시 재등록
- 등록 실패 시 제한된 간격으로 재시도
- 자신의 `client_name`과 `client_id`에 해당하는 메시지 처리
- 애플리케이션 업데이트 상태 수신 및 저장
- 설정 파일을 이용한 Client 이름·애플리케이션 목록 관리
- 환경변수를 이용한 DDS Domain ID 설정

## 3. 디렉터리 구조

```text
Machine_OTAClient/
├── CM/                 # PARA Communication Management 구성
├── EM/                 # PARA Execution Management 구성
├── OTAClient/          # OTA Client 소스, 설정, manifest, 단위 테스트
├── cmake/              # PARA SDK CMake 연동
├── config/             # DLT 설정
└── idl/                # MMF OTA Client 연동 IDL
scripts/
├── build.sh            # 구성, 빌드, 테스트 및 설치
├── check_canonical_idl.sh
├── idlc-wrapper.sh
└── run_client.sh       # 실행 보조 스크립트
```

## 4. 사전 준비

다음 환경이 필요합니다.

- Ubuntu 22.04 x86_64
- CMake 3.16 이상
- GCC 11 이상 또는 호환되는 C++ 컴파일러
- PopcornSAR PARA SDK R20-11_25.07.03

PARA SDK는 별도로 제공받아야 하며 이 저장소에는 포함하지 않습니다.

## 5. 소스 코드 받기

```bash
git clone https://github.com/OSS-TEST-GROUP/kmu_ota_client.git
cd kmu_ota_client
```

## 6. 빌드 및 테스트

`PARA_SDK`에 SDK 경로를 지정한 뒤 빌드 스크립트를 실행합니다.

```bash
PARA_SDK=/path/to/para-sdk ./scripts/build.sh
```

빌드 스크립트는 다음 작업을 순서대로 수행합니다.

1. MMF `v0.2.0` 기준 IDL 확인
2. CMake 구성 및 Release 빌드
3. OTA Client 단위 테스트
4. 실행파일과 manifest 설치

기본 빌드 및 설치 경로는 각각 `build/`, `install/`입니다. 별도 경로를 사용하려면
다음과 같이 지정합니다.

```bash
PARA_SDK=/path/to/para-sdk \
BUILD_DIR=/tmp/kmu-ota-build \
INSTALL_PREFIX=/tmp/kmu-ota-install \
./scripts/build.sh
```

MMF 저장소의 IDL과 직접 비교하려면 `MMF_ROOT`도 지정합니다.

```bash
PARA_SDK=/path/to/para-sdk \
MMF_ROOT=/path/to/oss_multisw_framework \
./scripts/build.sh
```

## 7. 설정

저장소의 기본 Client 설정 파일은 다음 위치에 있습니다.

```text
Machine_OTAClient/OTAClient/config/ota_client_config.json
```

빌드 및 설치 후에는 기본적으로 다음 경로의 설정 파일을 사용합니다.

```text
install/opt/OTAClient/etc/ota_client_config.json
```

다른 설정 파일을 사용하려면 실행 시 `OTA_CLIENT_CONFIG`에 해당 경로를 지정합니다.

설정 파일에서 Client 이름, 등록할 애플리케이션 목록과 등록 재시도 간격을 지정할 수
있습니다. 여러 Client를 함께 실행할 때는 각 Client의 `client_name`을 서로 다르게
설정합니다.

DDS Domain ID는 OTA Manager와 동일해야 합니다. 기본값은 `42`이며 실행 시
`MMF_DDS_DOMAIN_ID`로 변경할 수 있습니다.

필요한 경우 `CYCLONEDDS_URI`로 Cyclone DDS 네트워크 인터페이스를 지정합니다.

## 8. 실행

배포 환경에서는 PARA Execution Manager가 manifest에 따라 OTA Client를 실행합니다.
이미 PARA 환경이 실행 중인 경우 다음 스크립트로 Client를 직접 실행할 수 있습니다.

```bash
./scripts/run_client.sh
```
