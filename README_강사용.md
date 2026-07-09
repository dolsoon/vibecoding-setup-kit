# 바이브코딩 세팅 키트 — 강사용 README

DoRm 선생님 연수의 **환경 세팅 부분(원고 1의 Part 1~4)** 을,
복사-붙여넣기 30여 개에서 **더블클릭 2번 + 붙여넣기 1줄**로 압축한 키트입니다.
Windows(WSL2) 대상. 선생님 배포 전 **반드시 실제 학교 노트북 1대에서 리허설**하세요.

---

## 설계 원칙 (왜 이렇게 나눴나)

> **항상 같고 배울 게 없는 것 = 자동화(고정). 매번 다르거나 자율성이 사는 곳 = 열되, '외운 명령어' 대신 '값싼 클릭'으로.**

- **배관(설치·환경·실행 의식)** → 스크립트가 다 처리. 선생님은 명령어를 몰라도 됨.
- **폴더(어느 앱)** → 유일하게 매번 달라지는 것 → 고정 안 함. 대신 `apps` 메뉴에서 **번호로 선택**.
- **AI와의 대화(프롬프팅·grill-me)** → 일부러 자동화하지 않음. 연수의 본질이라 남겨둠.

---

## 파일 구성

| 파일 | 실행 위치 | 역할 |
|---|---|---|
| `0_먼저읽기_선생님용.md` | — | 선생님에게 그대로 전달할 한 장 안내 |
| `1_prepare.bat` / `.ps1` | Windows(관리자) | `.wslconfig`(메모리 상한) · WSL 기능 · WSL2 · Windows Terminal 설치 → 재부팅 |
| `2_install.bat` / `.ps1` | Windows(관리자) | Ubuntu 설치 · Windows Terminal 프로파일 · 바탕화면 아이콘 3개 |
| `ubuntu_setup.sh` | Ubuntu 안 | nvm/Node · OpenCode · `~/apps` · `apps` 시작 메뉴 등록 |
| `templates/opencode.json` | 참고 | 새 앱 기본 설정(스키마만) |
| `templates/opencode.with-supabase-mcp.json` | 참고 | 원고 Part 8에서 붙여줄 Supabase MCP 설정 |
| `templates/windows-terminal-fragment.json` | 참고 | 등록되는 WT 프로파일 사본(수정 참고용) |

> `.bat`는 `.ps1`을 **관리자 권한 + ExecutionPolicy Bypass**로 실행하는 런처입니다.
> (학교 노트북에서 `.ps1` 더블클릭이 막히는 문제를 우회)

---

## 전체 흐름

```
1_prepare.bat  →  재부팅  →  2_install.bat
      → 시작메뉴 Ubuntu 실행(계정 생성)
      → 붙여넣기 1줄:  bash /mnt/c/vibecoding/ubuntu_setup.sh
      → 바탕화면 'OpenCode 시작' 아이콘
```

## 자동화가 안 되는(=사람이 해야 하는) 지점 — 정직하게

1. **Ubuntu 계정(이름/비번) 생성** — 최초 1회 대화형. (기본값 강제도 가능하지만 혼란 방지로 수동 유지)
2. **`ubuntu_setup.sh` 한 줄 붙여넣기** — 계정 생성 직후 1회.
3. **OpenRouter API Key 붙여넣기** — 사람마다 다른 키(현장 배부)라 최소 1회. OpenCode에서 `/connect`.
4. **OAuth 팝업**(GitHub·Supabase MCP·Vercel) — 브라우저 클릭 승인. 본질적으로 대화형.
5. **재부팅** 1회.

→ "명령어 복붙"은 사실상 사라지고, 남는 건 **몇 번의 클릭/붙여넣기 + AI와의 대화**뿐입니다.

---

## 커스터마이즈 포인트

- **메모리 상한**: `1_prepare.ps1` 의 `$capGB`(기본 = 전체 램의 절반, 최소 4GB). 저사양 노트북이면 그대로, 넉넉하면 상향.
- **워크숍 폴더 이름**: 기본 `~/apps/test`. 바꾸려면 `ubuntu_setup.sh`와 WT fragment의 `test`를 함께 수정.
- **모델/Provider 미리 넣기**: 현장에서 키를 미리 발급받는다면 `templates/opencode.json`에 provider 설정을 넣어 배포 가능.
- **분할 레이아웃**: `개발모드 (분할화면)` 아이콘은 `wt ... ; split-pane -V ...`. 가로 분할은 `-H`.

## 알려진 주의사항 (리허설에서 확인할 것)

- **학교 관리형 Windows**: winget/스크립트/미서명 실행 차단이 최대 리스크. 차단 시 → Windows Terminal은 Store로 수동 설치, 스크립트는 IT에 예외 요청 또는 서명.
- **Win11 22H2+** 라면 `wsl --install` 한 방에 가까워, `1_prepare`의 기능 활성화 상당수가 이미 되어 있을 수 있음(그래도 무해).
- **한글 깨짐**: `.ps1`은 UTF-8 **BOM**으로 저장되어 있어야 Windows PowerShell 5.1에서 한글이 안 깨집니다(이 키트는 그렇게 저장됨). 편집기로 다시 저장할 때 인코딩 유지.
- **Windows Terminal 미설치 상태**에서 아이콘은 클릭 시 wt.exe를 못 찾을 수 있음 → WT 설치 후 정상.
- 이 스크립트들은 **실제 Windows에서 테스트되지 않았습니다.** 배포 전 1대 파일럿 필수.
