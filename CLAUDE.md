# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 出力設定

日本語で応答してください。
コードのコメントなどは元の言語のままにしてください。

全角記号より半角記号を優先して使ってください。
特に全角括弧は禁止。

## プロジェクト構造

このリポジトリは個人用dotfilesを管理するプロジェクトです。

### 主要なディレクトリ構成

- `mise.toml`: dotfilesのリンク定義と開発ツール
- `.config/`, `.local/`: `~/.config`, `~/.local`にリンクするファイル
- `zsh/`, `bash/`: シェル関連設定
- `mise.private.toml`: `private`環境のHomebrewパッケージ

### dotfilesの管理

`mise.toml`で定義し、miseで適用します。

- `[dotfiles]`: リンクするファイル。`.config/`と`.local/`は`manifest = "git"`のため、Gitのindexにあるファイルだけがリンクされる。ファイルを追加したら`git add`してから`mise dot apply`を実行する
- `[bootstrap.directories]`: 作成するディレクトリ

## 開発コマンド

### セットアップ

```bash
mise bootstrap \
  --from https://github.com/yhorikawa/dotfiles.git \
  --from-dir ~/dotfiles
mise trust ~/dotfiles/mise.toml
```

### シェルスクリプトの品質チェック

```bash
make lint                  # shellcheckによるリント
make format                # shfmtによるフォーマット
make lint-github-actions   # GitHub Actionsワークフローのリント (actionlint, ghalint)
make lint-all              # 全てのリント実行
```

### 依存関係管理

- `mise.toml`: shellcheck、shfmt、actionlint、ghalintとdotfilesの管理
- `.config/mise/config.toml`: グローバルに使う開発ツールの管理
- `mise.lock`, `.config/mise/mise.lock`: 実際に使うバージョン、URL、チェックサムの記録。ツールを追加・変更したら`mise lock`と`mise lock --global`をリポジトリ内で実行する
- `[bootstrap.packages]`: Homebrewパッケージの管理。共通は`mise.toml`、`private`環境用は`mise.private.toml`、PC固有のものはGit管理外の`mise.local.toml`に書く
- `renovate.json`: GitHub Actionsとmiseのツールを更新する。miseは`mise.lock`のみ書き換わる

miseのツールは`latest`で指定し、RenovateのPRで更新します。マージ前に`mise.lock`の差分でprovenanceの消失とbackendの変化がないか確認し、マージ後に`mise install`を実行します。

手動で更新する場合:

```bash
mise lock --bump && mise lock --global --bump
git diff -- mise.lock .config/mise/mise.lock   # provenanceの消失とbackendの変化がないか確認
mise install
```

### ワークフロー

- シェルスクリプトを編集した場合はタスク実行後にlintとformatを実行しエラーを修正してください。
- GitHub Actionsワークフローを編集した場合はタスク実行後にlint-github-actionsを実行しエラーを修正してください。

## CI/CD

### GitHub Actions

- `.github/workflows/ci.yml`: 自動的にlint/formatチェックを実行
  - Push・Pull Request時に自動実行
  - shellcheckによるシェルスクリプトのリント
  - actionlint・ghalintによるGitHub Actionsワークフローのリント
  - shfmtによるフォーマットチェック

## 使用ツール

### 開発環境

- **mise**: 開発ツールのバージョン管理 (shellcheck、shfmt、actionlint、ghalint)
- **sheldon**: Zshプラグイン管理
- **starship**: プロンプトカスタマイズ

### 品質チェック

- **shellcheck**: シェルスクリプトの静的解析
- **shfmt**: シェルスクリプトのフォーマット
- **actionlint**: GitHub Actionsワークフローのリント
- **ghalint**: GitHub Actionsワークフローのセキュリティチェック

### パッケージ管理

- **Homebrew**: macOSでのパッケージ管理 (miseの`[bootstrap.packages]`で定義)
