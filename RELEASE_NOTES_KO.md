# v1.2.1

> [English](RELEASE_NOTES.md)

- 설치된 앱 번들에서 번역을 읽도록 바꿔, macOS의 우선 언어가 한국어일 때 Homebrew 앱이 시작 직후 종료되는 문제를 수정했습니다.
- 업데이트된 앱이 실행될 때까지 현재 실행 중인 Homebrew 앱 번들을 유지합니다.

---

# v1.2.0

## 메뉴 막대 제어와 AI 잔여 한도 개선

> [English](RELEASE_NOTES.md)

- 메뉴 막대에서 대시보드와 설정을 열고, 오버레이를 표시하거나 숨기고, 앱을 종료할 수 있습니다.
- 대시보드에서 Codex와 Claude Code의 잔여 한도를 나란히 비교합니다. 각 요약은 확인된 5시간·주간 한도 중 더 낮은 값을 표시합니다.
- AI 상세에서 Codex 프로필, 조회 가능한 누적 사용 토큰, 남은 크레딧을 확인할 수 있습니다. 줄여 표시한 토큰 수에 마우스를 올리면 정확한 값이 나옵니다.
- macOS에서 한국어를 우선 사용하면 오버레이, 시스템 대시보드, 실행 권장 상태가 한국어로 표시됩니다.
- Claude 로그를 폴더 단위로 감시해 열린 파일 수를 줄였습니다. AI 추세 그래프의 그리기 방식을 단순화했고 짧은 오버레이 값은 한 줄에 표시합니다.

---

# v1.1.1

## 대시보드 Settings 진입 안정화

> [English](RELEASE_NOTES.md)

- **네이티브 Settings 진입점 사용** — 대시보드의 톱니바퀴 버튼과 사용량 미연결 화면의 Settings 버튼이 동작하지 않는 responder-chain selector 대신 SwiftUI의 네이티브 Settings 링크를 사용합니다.
- **안정적인 클릭 영역** — 대시보드 톱니바퀴는 44pt 전체 시각 영역을 클릭 대상으로 사용하므로, 아이콘 모양을 정확히 눌러야만 Settings를 열 수 있던 문제가 사라집니다.

---

# v1.1.0

## 용량 코파일럿과 유연한 오버레이 레이아웃

> [English](RELEASE_NOTES.md)

### 주요 변경

- **모든 실행을 위한 Next action** — 대시보드는 Mac 준비도와 프로바이더 용량을 결합해 Run now, Run with caution, Refresh, Set up, Switch, Use reset, Wait for headroom, Wait for Mac 중 하나를 추천합니다. 근거, 신뢰도, 권장 프로바이더, 알 수 있는 경우 다음 안전 시각도 함께 설명합니다.
- **Mac 우선 안전 순서** — critical 메모리 압력과 열 상태는 프로바이더 추천보다 먼저 처리합니다. warning 압력, serious 열 상태, CPU 또는 메모리 90% 이상, 남은 저장 공간 10GiB 미만은 원인을 명시한 주의 실행 상태로 표시합니다.
- **세 가지 영구 레이아웃** — 오른쪽 클릭 Layout 메뉴나 Settings에서 가로형, 세로형, 2열형 오버레이를 선택할 수 있습니다. 기존 `systemMonitor` 설정은 안전하게 가로형으로 이전하며, 선택값은 재실행 뒤에도 유지합니다.
- **AI 팝오버의 추세 그래프** — AI 사용량 상세 화면에 대시보드와 공용으로 사용하는 높이 48pt의 7일 다중 프로바이더 헤드룸 그래프와, 로컬 이력을 만드는 동안에도 안정적인 빈 상태를 추가했습니다.
- **비공개 프로젝트 활동** — 사용량 상세 화면에 최근 24시간 상위 3개 로컬 프로젝트를 표시하고 전체 목록을 펼칠 수 있게 했습니다. Codex는 로컬 토큰 카운터의 양의 변화분만 사용하며 달러 비용을 표시하지 않습니다. Claude 추정값은 로컬 API-equivalent estimate로 명시합니다.
- **안전한 축소 네트워크 텍스트** — 모든 레이아웃에서 전송 단위가 한 줄에 유지되어 네트워크 지표가 오버레이를 늘리거나 잘리는 문제를 막았습니다.

### 개인정보 경계

- 프로젝트 이름에는 마지막 디렉터리명만 사용합니다. 원본 경로, 대화 내용, 토큰 원장은 새로 저장하거나 안전 진단 또는 CSV 내보내기에 추가하지 않습니다.
- 손상된 로컬 레코드나 안전 읽기 한도 초과는 비차단 프로젝트 인사이트 안내로 표시하며, 프로바이더 한도 모니터링은 계속 동작합니다.

---

# v1.0.1

## 화면 끝까지 배치되는 오버레이

> [English](RELEASE_NOTES.md)

- **실제 디스플레이 경계 사용** — 플로팅 오버레이가 Dock과 메뉴 막대를 제외한 안전 영역에서 멈추지 않고, 실제 디스플레이의 모든 가장자리에 맞춰집니다.
- **안정적인 가장자리 정렬** — 드래그하거나 크기가 바뀌어도 현재 디스플레이 안에 오버레이 전체를 표시하면서 가장자리에 맞춘 위치를 유지합니다.

---

# v1.0.0

## 시스템 작업 용량 오버레이

> [English](RELEASE_NOTES.md)

### 주요 변경

- **하나의 작업 용량 화면** — 플로팅 바에 CPU, RAM, 네트워크, SSD 여유 공간, 현재 가장 제약적인 Codex 또는 Claude Code 한도를 함께 표시합니다. AI 프로바이더를 설정하지 않아도 시스템 지표는 계속 표시합니다.
- **지표별 상세 정보와 주문형 대시보드** — 축소 바의 지표를 클릭하면 세부 정보를 확인할 수 있으며, 오른쪽 대시보드 버튼에서는 저장 공간, 배터리가 있는 경우 전원 상태, 열 상태, 최근 60분 CPU·RAM 추세, CPU 또는 RAM 기준 상위 3개 접근 가능 프로세스를 확인할 수 있습니다.
- **AI 잔여 한도 추세** — 주문형 대시보드에서 로컬에 보관한 최근 7일 Codex와 Claude Code 잔여 한도 이력을 그래프로 표시합니다.
- **로컬 전용 수집** — 시스템 데이터는 기본 2초, 저전력 모드 5초 간격으로 수집하며 최근 60분 데이터만 메모리에 유지합니다.
- **집중된 알림** — 기존 AI 임계값 알림은 유지합니다. 메모리 압력과 심각한 열 상태는 한 번만 알리고 정상 복귀 후 다음 악화에서 다시 알립니다.
- **표시 방식 선택** — 새 기본값은 모든 앱에서 표시입니다. 설정에서 개발 도구에서만 표시하도록 선택할 수 있습니다. 클릭 통과, 화면 경계 보정, 전체 화면 동작, 동작 줄이기 지원은 유지합니다.
- **마이그레이션** — 기존 프로바이더, 업데이트, 로그인 시 실행, 단축키 설정은 보존합니다. 은퇴한 경험의 로컬 데이터는 정리하고 새 시스템 모니터 기본값을 적용합니다.

### 업데이트 안내

현재 릴리스는 Homebrew 백그라운드 서비스를 사용하지 않습니다. `brew upgrade cc-overlay`로 업데이트하고, 자동 실행이 필요하면 앱에서 **Launch at login**을 켜세요.

---

# v0.13.1

## 안정적인 인앱 업데이트

> [English](RELEASE_NOTES.md)

### 주요 변경

- **PATH 독립적인 Homebrew 업데이트** — 메뉴바 앱에 터미널 PATH가 전달되지 않아도 Apple Silicon과 Intel의 표준 Homebrew 실행 파일을 찾습니다.
- **더 안전한 업데이트 복구** — 수동 설치본은 업데이트하지 않고, 멈춘 Homebrew 명령에는 시간 제한을 적용하며, 실패 원인을 간결하게 표시합니다.
- **검증된 앱 전환** — 업그레이드한 앱의 초기화 완료를 확인할 때까지 현재 앱을 계속 실행합니다.
- **더 견고한 업데이트 확인** — 일시적인 GitHub 릴리스 확인 실패를 재시도하고 요청 시간 제한을 적용합니다.

---

# v0.13.0

## 무제한 Codex CLI 프로필과 토큰 활동량

> [English](RELEASE_NOTES.md)

### 주요 변경

- **무제한 Codex CLI 프로필** — 격리된 `CODEX_HOME` 프로필을 개수 제한 없이 추가하고 활성화, 선택, 로그인, 제거할 수 있으며 실제 인증 디렉터리는 삭제하지 않습니다.
- **계정별 잔여량과 토큰 활동량** — 공식 Codex app-server에서 rate limit과 오늘·최근 7일의 정확한 활동량을 읽고, 활동량을 토큰 한도처럼 표시하지 않습니다.
- **수동 전환과 최적 계정 안내** — 계정 자동 회전 없이 사용자가 직접 전환하며, 활성 프로필 중 현재 headroom이 가장 큰 계정을 안내합니다.
- **프로필 인식 터미널 실행** — 선택한 프로필의 `CODEX_HOME`으로 Codex CLI와 로그인 세션을 실행하며 Codex 데스크톱 GUI 로그인은 변경하지 않습니다.
- **제한된 백그라운드 갱신** — 선택 계정은 설정 주기, 나머지는 5분 주기로 갱신하고 동시에 최대 3개 프로필만 조회합니다.
- **마이그레이션과 확장성 검증** — 기존 `~/.codex` 로그인을 기본 프로필로 이전하고 0·1·2·5·20개 프로필 상태를 검증합니다.

---

# v0.12.1

## 안정적인 인앱 업데이트

> [English](RELEASE_NOTES.md)

### 주요 변경

- **PATH 독립적인 Homebrew 탐색** — 메뉴바 앱에 터미널 PATH가 전달되지 않아도 Apple Silicon과 Intel의 표준 Homebrew 실행 파일을 찾습니다.
- **셸 없는 업데이트 명령** — `/bin/bash`를 거치지 않고 탐색한 Homebrew 실행 파일을 직접 호출합니다.
- **일관된 검증과 재시작** — 같은 실행 파일로 설치된 앱 버전을 확인한 뒤에만 재시작을 제안합니다.
- **실행 가능한 오류 안내** — Homebrew 출력을 간결하게 표시하고 Homebrew가 없을 때 복구 방법을 안내합니다.

---

# v0.12.0

## 가이드 실행과 프로바이더 상태

> [English](RELEASE_NOTES.md)

### 주요 변경

- **Codex 우선 라우팅** — 선택한 작업이 안전하게 들어가면 Codex를 기본 프로바이더로 사용하고, 최대 headroom 전략과 Claude Code 폴백도 유지합니다.
- **만료 인식 Full Reset** — 최신 Codex app-server에서 공식 reset 상세를 읽어 다음 만료를 표시하고, 만료된 항목은 제외하며, 적용 가능한 reset이 임박하면 보존보다 사용을 우선합니다.
- **Activation Doctor** — CLI 미설치, 로그인 필요, stale 데이터, 프로바이더 응답 변경, 정상 연결을 구분하고 바로 복구할 수 있게 합니다.
- **실제 Run / Switch 액션** — 활성 프로젝트 위치에서 Terminal 또는 iTerm2로 Claude Code/Codex를 실행하며, 실패 시 안전하게 전체 명령을 복사합니다.
- **실행 결과 학습** — 완료, 한도 도달, 프로바이더 전환, 리셋 사용, 취소 결과를 로컬에 기록해 작업 적합도 추정을 개선합니다.
- **설명 가능한 추천** — Run / Wait / Switch의 근거가 된 잔여량, 작업 적합도, 데이터 품질, 대안을 보여줍니다.
- **Full Reset 정책** — 균형 사용, 마지막 reset 보존, 전환보다 reset 우선 중 하나를 선택할 수 있습니다.
- **로컬 트렌드와 예측** — 7일 잔여량 차트와 현재 페이스 기준 한도 도달 예상 시간을 제공합니다.
- **프로바이더 상태** — Settings에서 연결 상태, 마지막 성공, 응답 시간, 연속 실패, 복구, 재확인을 확인할 수 있습니다.

---

# v0.11.0

## 실행 전에 결정하기

> [English](RELEASE_NOTES.md)

### 주요 변경

- **Run / Wait / Switch 추천** — 연결된 프로바이더의 한도와 페이스를 하나의 실행 가능한 추천으로 요약합니다.
- **신뢰도와 stale 차단** — Live, Estimate, Mixed, Stale 입력을 구분하고 만료된 데이터로는 추천하지 않습니다.
- **작업 적합도 학습** — 개인정보가 로컬에 머무르는 사용 변화 기록으로 Small, Medium, Large 작업의 적합도를 학습합니다.
- **의사결정 액션** — 추천 CLI 명령 복사, 리셋 알림 예약, 도움됨/틀림 로컬 피드백을 제공합니다.
- **Codex Full Reset** — 보유 reset credit을 파싱·표시하고 즉시 적용 가능하면 Codex Usage 열기를 추천합니다.
- **첫 실행 설정** — 모니터링 전에 로컬 전용 데이터 처리, 프로바이더 감지, 오버레이 조작을 안내합니다.
- **개인정보 보호 진단** — credential, 사용량 기록, 프로젝트 이름, 로컬 경로 없이 지원 정보를 복사합니다.
- **제품 피드백 루프** — 앱 내 피드백 진입점과 문제·의향·가격 검증용 GitHub 양식을 추가합니다.
- **출시 기반** — 전환 중심 웹사이트, 개인정보 친화적 분석, 90일 스코어카드, 출시 키트, BM 검증 게이트를 제공합니다.

---

# v0.10.7

## 업데이트 후에도 안정적인 로그인 시 실행

> [English](RELEASE_NOTES.md)

### 주요 변경

- **버전 기반 Login Item 등록** — Launch at login을 등록한 앱 버전을 함께 저장합니다.
- **자동 경로 복구** — 업그레이드 후 오래된 Homebrew Cellar Login Item 경로를 현재 설치 앱으로 교체합니다.
- **사용자 설정 보존** — Launch at login이 켜진 경우에만 등록을 복구하고, 꺼둔 사용자는 변경하지 않습니다.
- **회귀 테스트 추가** — 비활성, 최신, 오래된 등록 및 등록 누락 상태를 검증합니다.

---

# v0.10.6

## 안정적인 Homebrew 리소스와 주간 미터 전체 너비 표시

> [English](RELEASE_NOTES.md)

### 주요 변경

- **안정적인 패키지 리소스** — SwiftPM 빌드 디렉터리 폴백 대신 설치된 앱 번들에서 provider icon을 불러옵니다.
- **주간 미터 전체 너비 표시** — 7D가 유일한 rate-limit window일 때 접힌 overlay graph를 가용 너비만큼 확장합니다.
- **안전한 레거시 정리** — 지원되지 않는 Homebrew service 명령 없이 이전 LaunchAgent를 제거합니다.
- **Formula 검증 강화** — 설치 후 두 provider icon이 모두 존재하는지 검사합니다.

---

# v0.10.5

## 안정적인 릴리스 확인과 오버레이 이동

> [English](RELEASE_NOTES.md)

### 주요 변경

- **rate limit 없는 업데이트 확인** — 비인증 GitHub API 대신 latest release 리다이렉트로 버전을 확인합니다.
- **읽기 쉬운 긴 카운트다운** — 24시간 이상은 일·시간, 미만은 시간·분으로 표시합니다.
- **충돌 없는 오버레이 이동** — hover 확장을 지연해 즉시 press-drag 시 접힌 pill 크기 그대로 이동합니다.
- **안전한 입력 우선순위** — 확장된 컨트롤과 Start expanded 설정은 유지하고 이동 중 확장을 막습니다.

---

# v0.10.4

## 간결한 Codex 주간 레이아웃

> [English](RELEASE_NOTES.md)

### 주요 변경

- **콘텐츠 기반 패널 높이** — Codex에 주간 윈도우만 있을 때 메뉴 패널을 compact 높이로 표시합니다.
- **필요한 제한에 집중** — 사용하지 않는 Spark 제한은 숨기고 다른 보조 제한은 유지합니다.
- **반응형 밀도** — 5H와 7D 윈도우가 모두 있으면 기존 패널 높이를 유지합니다.

---

# v0.10.3

## 안정적인 인앱 업데이트

> [English](RELEASE_NOTES.md)

### 주요 변경

- **정확한 버전 확인** — 오래된 소스 메타데이터 대신 설치된 앱 번들의 실제 버전을 사용합니다.
- **업그레이드 검증** — 재시작을 안내하기 전에 Homebrew가 요청한 버전을 실제로 설치했는지 확인합니다.
- **안전한 재시작** — 설치 번들을 다시 검증하고 업데이트 실패를 메뉴바에 표시합니다.
- **asdf Codex 탐지** — asdf로 관리되는 Codex CLI 설치를 감지합니다.

---

# v0.10.0

## 신뢰할 수 있는 사용량, 네이티브 오버레이, 서명된 배포

> [English](RELEASE_NOTES.md)

### 주요 변경

- **신뢰 가능한 프로바이더 lifecycle** — 매 갱신 때 인증을 재검증하고, 인증이 해제된 프로바이더와 오래된 Codex snapshot을 제거합니다.
- **엄격한 사용량 파싱** — 잘못된 Claude OAuth payload를 정상적인 0% 사용량으로 표시하지 않고 실패로 처리합니다.
- **Codex 지원 집중** — 지원되지 않는 API-key billing 경로를 제거하고 Codex CLI의 ChatGPT OAuth 세션만 사용합니다.
- **추정값 투명성** — JSONL 폴백 데이터를 메뉴바와 오버레이에서 일관되게 표시합니다.
- **릴리즈 품질 강화** — CI가 배포 전 테스트, Formula 문법, 앱 메타데이터, 리소스, 서명, 공증, zip artifact를 검증합니다.

### 배포

- 릴리즈 archive는 provider icon을 포함한 완전한 `CC-Overlay.app`을 담고 Finder metadata side file을 제외합니다.
- Homebrew는 배포 서명을 덮어쓰지 않고 서명된 앱 번들을 설치합니다.

---

# v0.9.1

## 실행 안정성: macOS 15 Brew 복구, 더 안전한 시작, Codex GUI 오버레이

> [English](RELEASE_NOTES.md)

### 주요 변경

- **macOS 15 Homebrew 복구 가이드 추가** — `0.8.x`에서 업그레이드 후 예전 `opt_bin` LaunchAgent에 걸린 사용자를 위한 정리/재설치 절차 문서화
- **알림 초기화 안전성 개선** — `CostAlertManager`가 `UNUserNotificationCenter`를 지연 초기화하도록 바꿔 앱 시작 시점의 notification center 초기화 의존성을 제거
- **Codex GUI 오버레이 whitelist 보강** — Codex 데스크톱 helper 번들 ID도 허용해 Codex helper 프로세스가 포커스를 잡아도 플로팅 오버레이가 유지되도록 개선
- **회귀 테스트 추가** — notification center 지연 초기화와 Codex helper whitelist 동작을 검증하는 테스트 추가

### 릴리즈 메모

- 앱 번들 메타데이터의 버전 문자열을 실제 배포 버전인 `0.9.1`로 맞춰 기존의 stale `0.8.0` 값 문제를 정리
- 릴리즈 자동화(`.github/workflows/release.yml`)가 태그 푸시 시 macOS 아티팩트를 빌드/패키징하고 Homebrew formula를 tap과 동기화
- 이번 릴리즈 태그: `v0.9.1`

---

# v0.8.0

## 메뉴바 리프레시, 오버레이 내비게이션, 프로바이더 파싱 안정화

> [English](RELEASE_NOTES.md)

### 주요 변경

- **메뉴바 재설계** — 더 넓고 스크롤 가능한 패널, 정리된 프로바이더 헤더, 빠른 액션 클러스터, 개선된 빈 상태 안내 추가
- **프로바이더 요약 카드** — Claude Code와 Codex를 빠르게 비교할 수 있는 compact/standard 요약 카드 추가
- **오버레이 상세 탐색** — 확장 pill에서 프로바이더 선택, pin 고정, 세션 리셋/최근 활동 정보, stale 상태 표시 개선
- **Settings 정리** — 설정을 더 명확한 섹션으로 재구성하고, 고급 인증 정보와 fallback 튜닝은 disclosure로 분리
- **Claude OAuth 파싱 강화** — 중첩 payload 형태 지원, 잘못된 응답의 안전한 zero-bucket 처리, 플랜 식별자 정규화, Keychain access denied 대응 추가
- **한도 표시 정규화 개선** — Claude fallback 추정이 감지된 플랜 티어와 세션 소진 예측을 사용하고, Codex 게이지는 가장 제한적인 window를 기준으로 더 읽기 쉬운 라벨을 표시
- **회귀 테스트 추가** — OAuth 응답 파서와 프로바이더 사용량 정규화에 대한 집중 테스트 추가

### Brew 릴리즈 메모

- 릴리즈 자동화(`.github/workflows/release.yml`)가 태그 기준으로 Homebrew formula URL/SHA를 갱신하고 tap 저장소와 동기화
- 이번 릴리즈 태그: `v0.8.0`

---

# v0.7.0

## Quick Wins: 안정성, 보안, 접근성

> [English](RELEASE_NOTES.md)

### 주요 변경

- **프로바이더 아키텍처 안정화** — `fetchUsage()`를 프로토콜 요구사항으로 명시
- **비용 예산 설정 노출** — Settings에 Claude 플랜 티어 선택 + custom weighted limit 입력 추가
- **Stale 데이터 표시기** — 데이터가 `refresh interval`의 2배 이상 오래되면 메뉴바/오버레이에 경고 표시
- **알림 임계값 커스터마이즈** — Warning/Critical 임계값을 Settings에서 조절하고 알림 로직에 반영
- **API 키 보안 마이그레이션** — Codex 수동 API 키를 UserDefaults에서 Keychain으로 이전(기존 값 자동 마이그레이션)
- **VoiceOver 접근성 개선** — 메뉴바 상태, 오버레이 상태, 새로고침 액션에 접근성 라벨/값 추가

### Brew 릴리즈 메모

- 릴리즈 자동화(`.github/workflows/release.yml`)가 태그 기준으로 Homebrew formula URL/SHA를 갱신하고 tap 저장소와 동기화
- 이번 릴리즈 태그: `v0.7.0`

---

# v0.6.0

## Homebrew OTA 자동 업데이트

> [English](RELEASE_NOTES.md)

### 신규 기능

- **자동 업데이트 체크** — 앱 시작 시 (3초 딜레이) + 24시간마다 GitHub Releases API를 통해 새 버전 확인
- **메뉴바 업데이트 뱃지** — 업데이트 가능 시 메뉴바 아이콘에 파란 점 표시
- **업데이트 배너** — 메뉴바 드롭다운에 상태별 인앱 배너:
  - **업데이트 가능** (파란색) — 새 버전 표시 + "Update Now" / 닫기 버튼
  - **설치 중** — `brew update && brew upgrade` 실행 중 프로그레스 표시
  - **재시작 대기** (초록색) — 설치 완료 후 "Restart Now" / "Later" 버튼
- **Settings > Updates 섹션** — 자동 업데이트 토글, 현재 버전, 마지막 체크 시간, 수동 "Check for Updates" 버튼 및 실시간 상태 표시
- **CI 버전 자동 주입** — 릴리스 워크플로우에서 git 태그 기반으로 소스코드 버전 자동 주입 후 빌드

### 내부 변경

- `AppConstants.version`, `AppConstants.githubRepo`, `AppConstants.updateCheckInterval` 상수 추가
- `AppSettings.autoUpdateEnabled` (Bool) 및 `AppSettings.lastUpdateCheck` (Date?) UserDefaults 지원 추가
- `UpdateService` 신규 추가 (`@Observable @MainActor`) — GitHub API 체크, 시맨틱 버전 비교, `/bin/bash -l -c`로 brew 업데이트/업그레이드, `brew services restart`로 재시작

> 과거 안내: 위 Homebrew service 경로는 v0.10.6에서 폐기되었습니다. 현재 릴리즈는 Homebrew 서비스를 설치하거나 재시작하지 않으며, 앱의 검증된 업데이트 전환과 **Launch at login**을 사용합니다.
- `UpdateBannerView` 신규 추가 — `ErrorBannerView`의 glass-effect 패턴을 파란색/초록색 틴트로 적용
- `MenuBarLabel`, `MenuBarView`, `SettingsView`, `CCOverlayApp`, `AppDelegate`, `WindowCoordinator`에 `UpdateService` 연결
- `.github/workflows/release.yml`에 "Inject version" 스텝 추가

### 변경된 파일

- 수정: 10개 파일
- 추가: 2개 파일

---

# v0.5.0

## 멀티 프로바이더: Codex CLI 지원

> [English](RELEASE_NOTES.md)

### 신규 기능

- **멀티 프로바이더 아키텍처** — CC-Overlay가 **Claude Code**와 **OpenAI Codex CLI** 사용량을 동시에 모니터링
- **자동 CLI 감지** — 설치된 CLI 자동 감지 (Claude Code: `~/.claude`, Codex: Homebrew/npm/`~/.local/bin`) 및 OAuth 인증 정보
- **Codex CLI 통합** — OpenAI API를 통한 실시간 사용량 모니터링: rate limit, 크레딧 잔액, 비용 추정
- **프로바이더 탭 사이드바** — 메뉴바 드롭다운에서 Claude Code와 Codex 뷰 전환
- **프로바이더 뱃지** — 각 프로바이더 상태 시각적 표시 (활성, 비활성, 경고)
- **Codex 크레딧 카드** — 플랜 유형, 크레딧 잔액, 추가 사용 상태 표시
- **Codex rate window 카드** — 일별/주별 rate limit 상세 분석 및 리셋 타이머
- **프로바이더별 설정** — 각 프로바이더 개별 활성화/비활성화; Codex API 키 수동 입력 지원

### 개선 사항

- **정규화된 사용량 모델** — `ProviderUsageData`로 모든 CLI 프로바이더에 대한 통합 데이터 구조 제공
- **Critical 프로바이더 추적** — 플로팅 필과 메뉴바가 자동으로 한도에 가장 가까운 프로바이더를 표시
- **하위 호환성** — 기존 Claude Code 단독 사용자는 UI 변경 없음; Codex 기능은 감지 시에만 표시

### 내부 변경

- `CLIProvider` enum (`.claudeCode`, `.codex`) 및 `BillingMode` enum 추가
- `ProviderUsageData`, `RateBucket`, `CostSummary`, `CreditsDisplayInfo`, `DetailedRateWindow` 모델 추가
- `MultiProviderUsageService` 코디네이터 신규 추가 (프로바이더별 서비스 관리)
- `ClaudeCodeProviderService` 신규 추가 (기존 `UsageDataService` 래핑)
- Codex 서비스 레이어: `CodexDetector`, `CodexOAuthService`, `CodexProviderService`, `OpenAIAPIService`, `OpenAICostCalculator`
- 신규 UI 컴포넌트: `ProviderTabSidebar`, `ProviderBadge`, `ProviderSectionView`, `CreditsInfoCardView`, `RateWindowsCardView`
- `cc-overlay.entitlements` 추가 (네트워크 클라이언트 권한)
- 소스 트리에서 번들된 `CC-Overlay.app` 바이너리 제거

### 변경된 파일

- 수정: 17개 파일
- 추가: 10개 파일
- 삭제: 2개 파일
