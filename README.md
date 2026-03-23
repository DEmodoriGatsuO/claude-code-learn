# Claude Code 勉強会

Anthropic が開発した自律型 AI コーディングエージェント「Claude Code」を紹介する勉強会のリポジトリです。

## リポジトリの内容

| ファイル / ディレクトリ | 説明 |
|---|---|
| `docs/index.html` | GitHub Pages 用のイベント告知ページ |
| `claude_code_presentation.pptx` | 発表用スライド（20スライド） |
| `generate_presentation.js` | スライドを自動生成する Node.js スクリプト |
| `.devcontainer/` | 開発環境のサンプル devContainer 設定 |
| `CLAUDE.md` | Claude Code 向けのプロジェクト指示書 |

## GitHub Pages

`docs/index.html` が GitHub Pages で公開されます。
設定: **Settings → Pages → Source: Deploy from a branch → Branch: main / docs**

## スライドの再生成

### 前提条件

```bash
npm install -g pptxgenjs
pip install "markitdown[pptx]" --break-system-packages
```

### 実行

```bash
node generate_presentation.js
```

生成されたファイル: `claude_code_presentation.pptx`

## devContainer の使い方

`.devcontainer/` フォルダにサンプルの開発コンテナ設定が含まれています。
VS Code で開くと自動的に Docker コンテナ内の開発環境が起動します。

1. [VS Code](https://code.visualstudio.com/) と [Dev Containers 拡張機能](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) をインストール
2. このリポジトリをクローン
3. VS Code でフォルダを開き、「Reopen in Container」を選択
4. `ANTHROPIC_API_KEY` を環境変数に設定して Claude Code を起動

```bash
export ANTHROPIC_API_KEY=your_api_key_here
claude
```

## ライセンス

本リポジトリのコンテンツは非公式のコミュニティリソースです。
Claude および Claude Code は [Anthropic](https://www.anthropic.com) の商標です。
