#!/usr/bin/env bash
# ============================================================
# postCreate.sh
# devcontainer 起動後に一度だけ実行される初期化スクリプト
# ============================================================
set -euo pipefail

echo "============================================"
echo "  Claude Code Presentation — postCreate.sh  "
echo "============================================"

# ── 0. 色付きログ関数 ────────────────────────────────────────
info()    { echo -e "\033[1;34m[INFO]\033[0m  $*"; }
success() { echo -e "\033[1;32m[OK]\033[0m    $*"; }
warn()    { echo -e "\033[1;33m[WARN]\033[0m  $*"; }
error()   { echo -e "\033[1;31m[ERROR]\033[0m $*"; }

# ── 1. npm グローバルパスの確認 ──────────────────────────────
info "npm グローバルパスを確認しています..."
NPM_GLOBAL="${HOME}/.npm-global"
mkdir -p "${NPM_GLOBAL}"
npm config set prefix "${NPM_GLOBAL}"

export PATH="${NPM_GLOBAL}/bin:${PATH}"

# ~/.bashrc にパスが入っていなければ追加
if ! grep -q "npm-global" "${HOME}/.bashrc" 2>/dev/null; then
  echo 'export PATH="${HOME}/.npm-global/bin:${PATH}"' >> "${HOME}/.bashrc"
fi
success "npm グローバルパス設定完了: ${NPM_GLOBAL}/bin"

# ── 2. npm グローバルパッケージのインストール / 更新 ─────────
info "npm グローバルパッケージをインストールしています..."

PACKAGES=(
  "@anthropic-ai/claude-code"
  "pptxgenjs"
  "react"
  "react-dom"
  "react-icons"
  "sharp"
)

for pkg in "${PACKAGES[@]}"; do
  if npm list -g --depth=0 "${pkg}" &>/dev/null; then
    info "  ${pkg} は既にインストール済み（スキップ）"
  else
    info "  インストール中: ${pkg}"
    npm install -g "${pkg}"
  fi
done

success "npm パッケージのセットアップ完了"

# ── 3. Python パッケージのインストール / 確認 ────────────────
info "Python パッケージをインストールしています..."

pip3 install --break-system-packages --quiet --no-cache-dir \
  "markitdown[pptx]" \
  Pillow \
  python-pptx \
  requests

success "Python パッケージのセットアップ完了"

# ── 4. LibreOffice の動作確認 ────────────────────────────────
info "LibreOffice の動作を確認しています..."
if command -v soffice &>/dev/null; then
  SOFFICE_VERSION=$(soffice --version 2>/dev/null | head -1)
  success "LibreOffice 検出: ${SOFFICE_VERSION}"
else
  warn "soffice コマンドが見つかりません。PDF 変換機能が使えない可能性があります。"
fi

# ── 5. Poppler (pdftoppm) の動作確認 ────────────────────────
info "Poppler (pdftoppm) の動作を確認しています..."
if command -v pdftoppm &>/dev/null; then
  success "pdftoppm 検出済み"
else
  warn "pdftoppm が見つかりません。apt-get install poppler-utils を試してください。"
fi

# ── 6. ANTHROPIC_API_KEY の確認 ──────────────────────────────
info "ANTHROPIC_API_KEY を確認しています..."
if [[ -n "${ANTHROPIC_API_KEY:-}" ]]; then
  KEY_PREVIEW="${ANTHROPIC_API_KEY:0:8}..."
  success "ANTHROPIC_API_KEY が設定されています（${KEY_PREVIEW}）"
else
  warn "ANTHROPIC_API_KEY が設定されていません。"
  warn "ホスト環境で export ANTHROPIC_API_KEY=sk-ant-... を設定してください。"
  warn "または .env ファイルを作成し docker-compose.yml の env_file に追加してください。"
fi

# ── 7. スクリプトディレクトリの確認 ─────────────────────────
info "scripts/ ディレクトリを確認しています..."
if [[ -d "/workspace/scripts/office" ]]; then
  success "scripts/office/ ディレクトリが存在します"
else
  warn "scripts/office/ ディレクトリが見つかりません。"
  warn "pptx スキルの soffice.py が必要な場合は /mnt/skills/public/pptx/scripts/ を参照してください。"
fi

# ── 8. バージョン情報のサマリ表示 ────────────────────────────
echo ""
echo "============================================"
echo "  インストール済みツール バージョン情報"
echo "============================================"
echo "  Node.js   : $(node --version 2>/dev/null || echo '未検出')"
echo "  npm       : $(npm --version 2>/dev/null || echo '未検出')"
echo "  Python3   : $(python3 --version 2>/dev/null || echo '未検出')"
echo "  pip3      : $(pip3 --version 2>/dev/null | awk '{print $2}' || echo '未検出')"
echo "  soffice   : $(soffice --version 2>/dev/null | head -1 || echo '未検出')"
echo "  pdftoppm  : $(pdftoppm -v 2>&1 | head -1 || echo '未検出')"
if command -v claude &>/dev/null; then
  echo "  claude    : $(claude --version 2>/dev/null || echo 'installed')"
else
  echo "  claude    : 未検出（PATH を確認してください）"
fi
echo "============================================"
echo ""

# ── 9. 完了メッセージ ────────────────────────────────────────
success "postCreate.sh の実行が完了しました！"
info "次のコマンドでプレゼンテーションを生成できます:"
echo ""
echo "    claude   # Claude Code を起動して CLAUDE.md の指示を実行"
echo ""
echo "または直接スクリプトを実行:"
echo "    node generate_presentation.js"
echo ""