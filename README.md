# 🏢 굉장한미인비서실 (Pickle Joint Office)

유림(피클 **희동&버들&튼튼**), 심찬미(피클 **히로시**), 이보슬(피클 **이보슬 피클**) 세 사람이 함께 쓰는
아기자기한 아이소메트릭 2D 사무실 웹페이지입니다.

- 🌐 **바로 열기**: https://ggamang16.github.io/pickle-office/
- 🧩 빌드 없음 — `index.html` 한 장으로 동작합니다. (HTML + CSS + SVG + Vanilla JS)
- 🔄 Supabase를 연결하면 세 사람 폰에서 **실시간으로 같이** 움직이고 대화합니다.
- 🔌 키가 없어도 **데모 모드**로 3마리 피클이 스스로 돌아다니고, 회의 소집·채팅이 모두 동작합니다.

---

## 공간 구성

| 구역 | 내용 |
| --- | --- |
| 💻 오픈형 사무실 | 피클별 전용 책상 3개(모니터·서류·화분), 프린터, 창가 |
| 🪑 다용도 회의실 | 유리벽 회의실, 큰 회의 테이블 + 의자 6개, `📢 회의 소집` 시 전원 착석 |
| ☕ 셀프카페 | 카운터·커피머신·머그컵·메뉴보드, 원형 테이블 + 스툴 |
| 🛋️ 라운지 | 소파·쿠션·커피 테이블·책장·스탠드·화분 |

## 캐릭터

| 피클 | 사람 | 생김새 |
| --- | --- | --- |
| 희동&버들&튼튼 | 유림 | 하늘색(cyan) 둥근 몸 + 주황빛 glow + 연주황 입/귀 + 큰 눈 |
| 히로시 | 심찬미 | 라벤더 파스텔 몸 + 크림색 귀 |
| 이보슬 피클 | 이보슬 | 민트 파스텔 몸 + 분홍 귀 |

- 구역 사이를 **부드럽게 걸어가고**(걷기 바운스·팔 흔들기·방향 전환), 머리 위 말풍선에
  `업무 중 / 집중 중 / 커피 타임 / 회의 중 / 휴식 중` 상태가 표시됩니다.
- 캐릭터를 **클릭**하면 내 피클로 선택됩니다.

## 기능

- **내 피클 선택** — 희동&버들&튼튼 / 히로시 / 이보슬 피클
- **구역 이동** — 사무실 · 회의실 · 카페 · 라운지 버튼
- **📢 회의 소집** — 모든 피클이 회의실로 총총 걸어가 둘러앉고, 채팅에 시스템 알림이 남습니다. (한 번 더 누르면 `🍵 회의 종료`)
- **실시간 채팅** — 보내면 내 피클 머리 위 말풍선 + 채팅 로그에 표시
- **상태 메시지 변경** — 직접 입력 또는 빠른 칩(업무 중, 클립 편집 중, 커피 타임 …)
- **🎬 모션 ON/OFF** — 데모 자율 움직임 켜고 끄기
- **⚙️ 실시간 DB 설정** — Supabase URL / anon key 입력 (브라우저에 저장됨)

---

## Supabase 실시간 연결

**이미 연결되어 있습니다.** `index.html` 에 굉장한미인비서실 Supabase 프로젝트(`xvswdpoltidvpggwfrtx`)의 Project URL 과 anon key 가 기본값(`SB_DEFAULT`)으로 들어 있어서, [https://ggamang16.github.io/pickle-office/](https://ggamang16.github.io/pickle-office/) 을 열면 바로 실시간 DB 에 붙습니다.

- 접속 주소에 `?sb_url=…&sb_key=…` 를 붙이거나 **⚙️ 실시간 DB 설정** 에서 저장하면 그 값이 기본값보다 우선합니다.
- 설정 창의 **해제** 를 누르면 이 기기 안에서만 도는 데모 모드로 돌아갑니다.

### 처음부터 다시 만들 때 (참고)

1. [supabase.com](https://supabase.com) 에서 **무료 프로젝트**를 만듭니다.
2. 왼쪽 **SQL Editor** → `supabase-schema.sql` 내용을 붙여 넣고 **RUN**.
   (`pickle_states`, `office_messages` 테이블 + RLS 공개 읽기/쓰기 정책 + Realtime publication + 세 피클 초기 행까지 생성)
3. **Project Settings → API** 에서 **Project URL** 과 **anon public key** 를 복사합니다.
4. 페이지 오른쪽 아래 **⚙️ 실시간 DB 설정** 에 붙여 넣고 **저장하고 연결**.
   또는 주소에 파라미터로 바로 열 수 있습니다.

   ```
   https://ggamang16.github.io/pickle-office/?sb_url=https://xxxx.supabase.co&sb_key=eyJhbGciOi...
   ```

### 동작 방식

- `pickle_states` — 피클별 현재 구역/상태/좌표 (upsert + `postgres_changes` 구독)
- `office_messages` — 채팅 (insert + `postgres_changes` 구독)
- Supabase `presence` — 지금 접속한 사람 수 표시
- 키가 없거나 연결에 실패하면 **로컬 모드**: `BroadcastChannel` + `localStorage` 로 같은 기기의 여러 탭끼리도 동기화됩니다.

> anon key는 공개용 키입니다. RLS 정책이 "공개 읽기/쓰기"로 되어 있는 사무실 놀이용 스키마이므로
> 민감한 개인정보는 채팅에 올리지 않는 것을 권장합니다.

---

## 파일

| 파일 | 설명 |
| --- | --- |
| `index.html` | 앱 전체 (씬·캐릭터·패널·실시간 로직) |
| `supabase-schema.sql` | Supabase 테이블·정책·Realtime 설정 SQL |
| `README.md` | 이 문서 |

## 배포

GitHub Pages — `main` 브랜치 `/` 루트에서 정적 호스팅.
수정 후 `git push` 하면 1분 안에 반영됩니다.
