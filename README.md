# dotfiles

個人用dotfiles管理プロジェクト

## 概要

このリポジトリは個人の開発環境の設定ファイル(dotfiles)を管理するためのプロジェクトです。シェル設定、エディタ設定、ターミナル設定など、開発に必要な各種設定を一元管理し、新しい環境で素早くセットアップできるようにしています。

## 主要機能

- 設定ファイルの自動シンボリックリンク作成
- Homebrewを使用したパッケージ管理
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

### Homebrewパッケージ

`[bootstrap.packages]`で定義し、`mise bootstrap`でインストールします。PCごとの違いはファイルで分けています。

| ファイル | 対象 | Git管理 |
| --- | --- | --- |
| `mise.toml` | すべてのPC | する |
| `mise.private.toml` | `private`環境のPC | する |
| `mise.local.toml` | そのPCだけ | しない |

`private`環境のPCでは、初回だけ`-E private`と`--save-env`を付けます。以降は指定しなくても`mise.private.toml`が読み込まれます。

```bash
mise -E private bootstrap --save-env \
  --from https://github.com/yhorikawa/dotfiles.git \
  --from-dir ~/dotfiles
```

PC固有のパッケージがある場合は、基本インストールのコマンドに`--skip packages`を付けて実行します。そのあと`~/dotfiles/mise.local.toml`を作成し、リポジトリ内で`mise bootstrap`を実行します。

```toml
[bootstrap.packages]
"brew-cask:firefox" = "latest"
"brew-cask:raycast" = { skip = true }   # 共通のパッケージを除外する
```

パッケージの確認と追加:

```bash
mise bootstrap packages status
mise bootstrap packages use brew-cask:firefox              # 共通
mise bootstrap packages use -e private brew-cask:firefox   # private環境
```

## プロジェクト構造

```txt
dotfiles/
├── Makefile                # 開発用タスク
├── mise.toml               # dotfilesのリンク定義、開発ツール、共通のHomebrewパッケージ
├── mise.private.toml       # private環境のHomebrewパッケージ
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
- **エディタ**: Helix、Vim設定
- **ターミナル**: WeZterm設定
- **Git**: グローバル設定
- **開発ツール**: mise、sheldon、starshipの設定
