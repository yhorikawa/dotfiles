# dotfiles

個人用dotfiles管理プロジェクト

## 概要

このリポジトリは個人の開発環境の設定ファイル(dotfiles)を管理するためのプロジェクトです。シェル設定、エディタ設定、ターミナル設定など、開発に必要な各種設定を一元管理し、新しい環境で素早くセットアップできるようにしています。

## 主要機能

- 設定ファイルの自動シンボリックリンク作成
- Homebrewを使用したパッケージ管理
- VS Code拡張機能の自動インストール
- シェルスクリプトの品質チェック機能
- XDG準拠のディレクトリ構成

## セットアップ

### 基本インストール

先に[mise](https://mise.jdx.dev/)をインストールしてから実行します。リポジトリのclone、ディレクトリとリンクの作成、ツールのインストールまで行います。

```bash
mise bootstrap \
  --from https://github.com/yhorikawa/dotfiles.git \
  --from-dir ~/dotfiles
mise trust ~/dotfiles/mise.toml
```

リンク先に実ファイルがある場合は、何も置き換えずにエラーで停止します。リポジトリ側の内容で置き換える場合は`--force-dotfiles`を付けます。元のファイルは`~/.local/state/mise/dotfiles-backups/`に退避されます。

### dotfilesの管理

`mise.toml`で定義しています。

- `[dotfiles]`: リンクするファイル。`.config/`と`.local/`は、Gitのindexにあるファイルを1つずつリンクする
- `[bootstrap.directories]`: 作成するディレクトリ

`.config/`や`.local/`にファイルを追加したら、`git add`してから適用します。

```bash
mise dot status   # 状態の確認
mise dot apply    # 適用
```

### 手動インストール依存関係

macOSでは[Homebrew](https://brew.sh/)を使用して以下をインストールしてください:

```bash
# 基本ツール
brew install sheldon starship mise

# フォント
brew tap homebrew/cask-fonts
brew install font-udev-gothic-nf font-jetbrains-mono

# ターミナル
brew install --cask wezterm

# すべての依存関係をインストール
brew bundle
```

## プロジェクト構造

```txt
dotfiles/
├── Brewfile                # Homebrewパッケージ一覧
├── Makefile                # 開発用タスク
├── mise.toml               # dotfilesのリンク定義と開発ツール
├── mise.lock               # miseのバージョン固定
├── scripts/
│   └── completion.zsh      # Zsh補完の生成
├── .config/                # 各種設定ファイル (~/.configにリンク)
├── .local/                 # 自作コマンド (~/.localにリンク)
├── zsh/                    # Zsh設定
├── bash/                   # Bash設定
└── aliases/                # エイリアス設定
```

## 開発

### 品質チェック

```bash
# シェルスクリプトのリント
make lint

# シェルスクリプトのフォーマット
make format

# GitHub Actionsワークフローのリント
make lint-github-actions

# 全てのリント実行
make lint-all
```

### ツールの更新

miseで管理するツールは`latest`で指定し、実際に使うバージョンは`mise.lock`で固定しています。公開から7日未満のバージョンは対象外です。

GitHub Actionsとmiseのツールは、RenovateがPRで更新します。miseのPRは、マージ前に`mise.lock`の差分でprovenanceの消失とbackendの変化がないか確認し、マージ後に`mise install`を実行します。

手動で更新する場合は以下を実行します。

```bash
# リポジトリ内で実行
mise lock --bump && mise lock --global --bump

# provenanceの消失とbackendの変化がないか確認
git diff -- mise.lock .config/mise/mise.lock

mise install
```

確認後、`mise.lock`と`.config/mise/mise.lock`をコミットします。

### 使用ツール

- **shellcheck**: シェルスクリプトの静的解析
- **shfmt**: シェルスクリプトのフォーマット
- **actionlint**: GitHub Actionsワークフローのリント
- **ghalint**: GitHub Actionsワークフローのセキュリティチェック
- **mise**: 開発ツールのバージョン管理
- **sheldon**: Zshプラグイン管理
- **starship**: プロンプトカスタマイズ

## VS Code Dev Container

VS Codeの設定ファイル(`settings.json`)に以下を追加することで、Dev Containerでも同じ環境を再現できます:

```json
{
  "dev.containers.defaultFeatures": {
    "ghcr.io/devcontainers-extra/features/gh-release:1": {
      "binaryNames": "sheldon",
      "repo": "rossmacarthur/sheldon",
      "version": "latest"
    },
    "ghcr.io/devcontainers-extra/features/starship:1": {},
    "ghcr.io/devcontainers/features/common-utils:2": {
      "configureZshAsDefaultShell": true,
      "installZsh": true,
      "upgradePackages": true
    }
  }
}
```

## 含まれる設定

- **シェル**: Zsh/Bash設定とプラグイン
- **エディタ**: VS Code設定と拡張機能
- **ターミナル**: WeZterm設定
- **Git**: グローバル設定
- **開発ツール**: mise、sheldon、starshipの設定
