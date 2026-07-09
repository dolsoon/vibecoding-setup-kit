#!/usr/bin/env bash
# ============================================================
#  바이브코딩 세팅 - 리눅스(Ubuntu) 안쪽 설치
#  Ubuntu 계정을 만든 뒤, 아래 한 줄로 실행됩니다:
#     bash /mnt/c/vibecoding/ubuntu_setup.sh
#  하는 일: 시스템 업데이트 -> Node.js(nvm) -> OpenCode ->
#           작업폴더(~/apps) -> 시작 도우미(apps 명령) 등록
# ============================================================
set -e

echo ""
echo "===== 바이브코딩 리눅스 환경 설치 시작 ====="
echo ""

echo "[1/5] 시스템 업데이트 (비밀번호를 물으면 아까 만든 비번 입력)"
sudo apt update && sudo apt upgrade -y

echo "[2/5] Node.js 설치 (nvm)"
if [ ! -d "$HOME/.nvm" ]; then
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.5/install.sh | bash
fi
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
nvm install --lts
echo "   node: $(node -v) / npm: $(npm -v)"

echo "[3/5] OpenCode 설치"
npm install -g opencode-ai

echo "[4/5] 작업 폴더(~/apps)와 워크숍 폴더(test) 준비"
mkdir -p ~/apps/test
# 새 앱을 만들 때 복사해 쓸 기본 설정 템플릿
cat > ~/apps/.opencode.template.json <<'JSON'
{
  "$schema": "https://opencode.ai/config.json"
}
JSON
cp -n ~/apps/.opencode.template.json ~/apps/test/opencode.json 2>/dev/null || true

echo "[5/5] 시작 도우미(apps 명령) 등록"
MARKER="# >>> vibecoding apps helper >>>"
if ! grep -qF "$MARKER" ~/.bashrc 2>/dev/null; then
cat >> ~/.bashrc <<'BASHRC'

# >>> vibecoding apps helper >>>
# 'apps' 라고 입력하면, 어떤 앱에서 작업할지 목록에서 고른 뒤 OpenCode가 켜집니다.
apps() {
  mkdir -p ~/apps && cd ~/apps
  echo ""
  echo "어떤 앱에서 작업할까요? (번호 입력)"
  local choices=()
  local d
  for d in */ ; do [ "$d" = "*/" ] || choices+=("${d%/}"); done
  local PS3="번호 선택> "
  local pick
  select pick in "${choices[@]}" "+ 새 앱 만들기"; do
    if [ "$pick" = "+ 새 앱 만들기" ]; then
      read -rp "새 앱 이름(영문): " name
      [ -n "$name" ] || { echo "이름이 비었습니다."; continue; }
      mkdir -p "$name"
      cp -n ~/apps/.opencode.template.json "$name/opencode.json" 2>/dev/null || true
      cd "$name"; break
    elif [ -n "$pick" ]; then
      cd "$pick"; break
    else
      echo "목록에 있는 번호를 입력해 주세요."
    fi
  done
  echo "▶ $(pwd) 에서 OpenCode를 시작합니다..."
  opencode
}
# <<< vibecoding apps helper <<<
BASHRC
fi

echo ""
echo "===== 설치 완료! ====="
echo "이 창에 exit 를 입력해 닫은 뒤,"
echo "바탕화면의 'OpenCode 시작' 아이콘을 더블클릭하세요."
echo ""
