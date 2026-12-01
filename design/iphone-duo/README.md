# iPhone Duo 화면 및 프로모션

작업 이슈: [#21](https://github.com/wsysangyoung2730-debug/2026-C2-connectingapp/issues/21)

![펼친 화면 프로모션](preview/inner-overview.png)

[접은 화면 모아보기](preview/outer-overview.png) · [전체 이미지 갤러리](index.html)

## 구성

- `raw/inner`, `raw/outer`: 실제 iOS 시뮬레이터에서 실행한 앱 화면. 인물과 기록은 Debug 전용 메모리 샘플입니다.
- `promo/inner`: 펼친 화면용 2007 × 2853 PNG 6장.
- `promo/outer`: 접은 화면용 1398 × 2034 PNG 6장.
- `preview`: 전체 이미지 모아보기.
- `index.html`: 12개 이미지를 비교하고 원본을 열 수 있는 갤러리.
- `compose.swift`: 원본 화면을 변형하지 않고 문구와 단순한 기기 프레임을 합성하는 재현용 제작 도구.

`compose.swift`는 `raw/<inner|outer>/{home,journal,interests,discover,conversations,chat}.png`를 읽습니다.

Device Hub에서 전용 Duo 시뮬레이터를 세로 방향으로 두고, 각각 Open / Closed로 전환한 뒤 실행합니다. 디스플레이 번호는 `simctl io <UDID> enumerate`로 확인합니다. 이 도구는 출시 빌드에서 작동하지 않는 Debug 전용 샘플을 사용합니다.

```sh
cd design/iphone-duo
python3 capture.py <UDID> inner
python3 capture.py <UDID> outer
swift compose.swift "$PWD"
```

## 검증 · 2026-12-01

- Xcode 27.1, iPhone Duo / iOS 27.1: 테스트 빌드 성공, 단위 테스트 53개 통과.
- Duo UI 테스트 3개 통과: 기록 입력·저장과 대화방 선택·초안의 회전 유지, 홈부터 개별 채팅까지 이동.
- iPhone 17e / iOS 26.5: 같은 흐름과 6개 고유 관심사·직접 입력 길이 제한을 포함한 UI 테스트 4개 통과.
- 실제 내부 화면에서 홈·기록·발견의 두 열 배치, 목록과 채팅의 동시 표시를 확인했습니다.
- 펼친 채팅방에서 접었을 때 같은 대화가 한 화면으로 이어지는 것을 시뮬레이터에서 확인했습니다.
- 이미지 12장 모두 규격 일치 및 알파 채널 없는 RGB PNG를 확인했습니다.
- 실계정/Firebase 통신과 실기기 테스트는 이번 UI 검증 범위에 포함하지 않았습니다.

## 프로모션 텍스트

펼칠수록 넓어지는 나만의 하루. 오늘의 질문에 답하고, 여섯 가지 관심사로 나를 소개해 보세요. 닮은 취향의 친구와 작은 안부를 나누고, iPhone Duo의 넓은 화면에서 기록과 대화를 편안하게 이어가세요.

## App Store 심사 제출 · 2026-12-01

날담 1.1 (빌드 4)을 한국 App Store 심사에 제출했습니다. 제출 직후 App Store Connect에서 ‘심사 대기 중’을 확인했으며 승인 후 수동 출시로 설정했습니다.

**스토어에 저장한 업데이트 설명**

iPhone Duo를 펼치면 오늘의 질문과 최근 기록 5개를 한눈에 볼 수 있어요. 질문을 보면서 답을 쓰고, 발견에서는 닮은 관심사의 친구들을 나란히 살펴보세요. 대화 목록에서 친구를 선택하면 옆에 채팅방이 열리고, 화면을 접어도 같은 대화가 이어집니다.

**Duo에 등록한 스크린샷 6장** (스토어 표시 순서)

1. [홈 · 펼친 화면](promo/inner/01-home.png)
2. [기록 · 펼친 화면](promo/inner/02-journal.png)
3. [관심사 · 접은 화면](promo/outer/03-interests.png)
4. [발견 · 펼친 화면](promo/inner/04-discover.png)
5. [대화 목록 · 접은 화면](promo/outer/05-conversations.png)
6. [개별 채팅 · 펼친 화면](promo/inner/06-chat.png)

## 화면 변경

- 모델 이름 대신 실제 창 너비와 가로 크기 분류를 사용합니다. 큰 글자 설정에서는 한 열로 되돌립니다.
- 홈: 오늘의 질문·이번 주 기록과 최근 5개 기록을 두 열에 배치합니다.
- 기록: 질문과 작성 영역을 나란히 배치하며, 창 크기가 바뀌어도 작성 상태를 유지합니다.
- 발견: 첫 추천 프로필과 추가 추천 목록을 나란히 표시합니다.
- 대화: 기본 iOS 분할 내비게이션을 사용합니다. 펼치면 목록과 선택한 방을 함께 보고, 접으면 목록/채팅방의 한 화면 탐색으로 전환합니다.
- 봉투: 배경은 전체 너비를 채우고 내용은 읽기 좋은 폭으로 제한합니다. 높이가 짧은 창에서는 접힌 봉투를 요약합니다.
- 화면 안전 영역은 시스템 값을 따릅니다. 양쪽 여백이 같다고 가정하지 않습니다.

## 참고

- [Apple Duo 앱 준비 안내](https://developer.apple.com/videos/play/tech-talks/111461/)
- [Apple 스크린샷 규격](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications)
