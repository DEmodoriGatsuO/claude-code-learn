# ──────────────────────────────────────────────────────────────────────
# Base image: Ubuntu 24.04 LTS
# ──────────────────────────────────────────────────────────────────────
FROM ubuntu:24.04

# ── 環境変数 ──────────────────────────────────────────────────────────
ENV DEBIAN_FRONTEND=noninteractive \
    TZ=Asia/Tokyo \
    LANG=ja_JP.UTF-8 \
    LANGUAGE=ja_JP:ja \
    LC_ALL=ja_JP.UTF-8 \
    NODE_VERSION=20 \
    NPM_GLOBAL=/home/devuser/.npm-global \
    PATH="/home/devuser/.npm-global/bin:${PATH}"

# ── システムパッケージのインストール ──────────────────────────────────
RUN apt-get update && apt-get install -y --no-install-recommends \
    # 基本ツール
    curl \
    wget \
    git \
    ca-certificates \
    gnupg \
    unzip \
    sudo \
    locales \
    # Python
    python3 \
    python3-pip \
    python3-dev \
    # LibreOffice（soffice：PPTX→PDF 変換に使用）
    libreoffice \
    libreoffice-impress \
    # Poppler（pdftoppm：PDF→画像 変換に使用）
    poppler-utils \
    # フォント（Noto Sans / Noto Sans JP / Heebo 相当）
    fonts-noto \
    fonts-noto-cjk \
    fonts-noto-color-emoji \
    # ビルドツール（sharp / node-gyp に必要）
    build-essential \
    libvips-dev \
    pkg-config \
    # その他ユーティリティ
    jq \
    && rm -rf /var/lib/apt/lists/*

# ── ロケール設定 ──────────────────────────────────────────────────────
RUN locale-gen ja_JP.UTF-8 && update-locale LANG=ja_JP.UTF-8

# ── Node.js 20.x のインストール ───────────────────────────────────────
RUN curl -fsSL https://deb.nodesource.com/setup_${NODE_VERSION}.x | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && rm -rf /var/lib/apt/lists/*

# ── 非 root ユーザーの作成 ────────────────────────────────────────────
RUN useradd -m -s /bin/bash devuser \
    && echo "devuser ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# ── npm グローバルディレクトリを devuser に設定 ───────────────────────
RUN mkdir -p /home/devuser/.npm-global \
    && chown -R devuser:devuser /home/devuser/.npm-global

# ── ワークスペースディレクトリを root 権限で作成し devuser に所有権を付与 ──
# ※ USER devuser に切り替えた後では /workspace（ルート直下）を作れないため
#    必ず root のうちに実行すること
RUN mkdir -p /workspace && chown devuser:devuser /workspace

USER devuser
WORKDIR /workspace

# ── npm グローバルパスの設定 ──────────────────────────────────────────
RUN npm config set prefix "${NPM_GLOBAL}"

# ── グローバル npm パッケージのインストール ───────────────────────────
#    ※ postCreate.sh でも再実行するが、イメージビルド時にキャッシュさせる
RUN npm install -g \
    @anthropic-ai/claude-code \
    pptxgenjs \
    react \
    react-dom \
    react-icons \
    sharp

# ── Python パッケージのインストール ──────────────────────────────────
RUN pip3 install --break-system-packages --no-cache-dir \
    "markitdown[pptx]" \
    Pillow \
    python-pptx \
    requests

# ── デフォルトシェルの設定 ────────────────────────────────────────────
RUN echo 'export PATH="${NPM_GLOBAL}/bin:$PATH"' >> /home/devuser/.bashrc \
    && echo 'export ANTHROPIC_API_KEY="${ANTHROPIC_API_KEY}"' >> /home/devuser/.bashrc

CMD ["/bin/bash"]