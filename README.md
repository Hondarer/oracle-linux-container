# Oracle Linux 開発用コンテナ

Oracle Linux ベースのポータブルな開発用コンテナシステムです。Podman を使用して、開発ツールや日本語環境が事前設定された開発環境を簡単に構築・利用できます。

Oracle Linux 8、9、10 のマルチバージョンに対応しています。

## 特徴

- **ポータブル設計**: ビルド時にユーザー情報に依存せず、どの環境でも利用可能
- **豊富な開発ツール**: Node.js、Java、.NET、Python、Go、C/C++ 開発環境
- **ドキュメント生成**: Doxygen、PlantUML、Pandoc による文書作成支援
- **日本語対応**: 日本語ロケール、フォント、マニュアルページを完備
- **セキュア**: SSH キー認証、適切な権限管理
- **高速**: rootless Podman による軽量コンテナ

## 利用シナリオ

このコンテナは、次のシナリオで利用できます。

### 🖥️ リモートサーバー開発（主用途）

**サーバー上にコンテナを常駐させ、VS Code Remote SSH で接続するスタイルです。**

コンテナ起動後は SSH サーバーが待機状態となり、ローカルの VS Code から [Remote - SSH 拡張機能](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-ssh) を通じて直接接続できます。
ホームディレクトリとワークスペースはホストにマウントされるため、コンテナを再起動しても作業データは保持されます。

```text
[ローカル PC の VS Code]
        |  SSH 接続 (port 40822 / 40922 / 41022)
        v
[リモートサーバー上の Podman コンテナ]
  +-- SSH サーバー (常駐)
  +-- 開発ツール群
  \-- /workspace  <- ホストにマウント
```

この設計により、ローカルに開発ツールをインストールせず、複数人が同一サーバーのコンテナを個別インスタンスとして利用する構成も可能です。

### 📦 VS Code Dev Container として利用

**プロジェクトに `.devcontainer/` を配置し、Dev Containers 拡張機能から起動するスタイルです。**

ローカル環境に Docker または Podman があれば、イメージをダウンロードするだけで即座に開発環境が構築できます。

```bash
# サンプル設定をプロジェクトにコピー
cp -r examples/devcontainer/ol8 /your/project/.devcontainer
```

VS Code で `Dev Containers: Reopen in Container` を実行すると、開発ツールが事前設定された環境が起動します。
詳細は [examples/devcontainer/](examples/devcontainer/) および [docs/using-in-vscode/](docs/using-in-vscode/) を参照してください。

### 🪟 WSL2 ディストリビューションとして利用（Windows）

GitHub Releases から取得した WSL 用 rootfs (`tar.xz`) を、Windows 標準の PowerShell のみで WSL2 にインポートできます。
詳細は「[Windows 環境で WSL2 にインポート](#windows-環境で-wsl2-にインポート)」を参照してください。

### ⚙️ CI/CD での利用

GitHub Actions 等のビルド・テスト環境としても利用できます。
詳細は [docs/using-in-cicd/](docs/using-in-cicd/) を参照してください。

---

## 公開イメージ

### GitHub Container Registry

| イメージ | タグ |
|---------|------|
| [oracle-linux-8-dev](https://github.com/hondarer/oracle-linux-container/pkgs/container/oracle-linux-container%2Foracle-linux-8-dev) | `latest` / `main` / `vYYYYMMDD.x.x` |
| [oracle-linux-9-dev](https://github.com/hondarer/oracle-linux-container/pkgs/container/oracle-linux-container%2Foracle-linux-9-dev) | `latest` / `main` / `vYYYYMMDD.x.x` |
| [oracle-linux-10-dev](https://github.com/hondarer/oracle-linux-container/pkgs/container/oracle-linux-container%2Foracle-linux-10-dev) | `latest` / `main` / `vYYYYMMDD.x.x` |

```bash
podman pull ghcr.io/hondarer/oracle-linux-container/oracle-linux-8-dev:latest
podman pull ghcr.io/hondarer/oracle-linux-container/oracle-linux-9-dev:latest
podman pull ghcr.io/hondarer/oracle-linux-container/oracle-linux-10-dev:latest
```

### Docker Hub

GitHub Secrets (`DOCKERHUB_USERNAME` / `DOCKERHUB_TOKEN`) を設定した場合、ghcr.io と同一タグで push されます。

| イメージ | タグ |
|---------|------|
| [hondarer/oracle-linux-8-dev](https://hub.docker.com/r/hondarer/oracle-linux-8-dev) | `latest` / `main` / `vYYYYMMDD.x.x` |
| [hondarer/oracle-linux-9-dev](https://hub.docker.com/r/hondarer/oracle-linux-9-dev) | `latest` / `main` / `vYYYYMMDD.x.x` |
| [hondarer/oracle-linux-10-dev](https://hub.docker.com/r/hondarer/oracle-linux-10-dev) | `latest` / `main` / `vYYYYMMDD.x.x` |

```bash
podman pull hondarer/oracle-linux-8-dev:latest
podman pull hondarer/oracle-linux-9-dev:latest
podman pull hondarer/oracle-linux-10-dev:latest
```

## インストール済みツール

### 言語ランタイム

| ツール | OL8 | OL9 | OL10 |
|--------|-----|-----|------|
| Node.js | 26 | 26 | 26 |
| Java (OpenJDK) | 21 | 21 | 21 |
| .NET SDK | 10 | 10 | 10 |
| Python | 3.12 | 3.14 | 3.12 |
| Go | 1.27.5 | 1.27.5 | 1.27.5 |
| C/C++ (GCC) | 8 | 11 | 14 |

OL9 は `/usr/local/bin` の `python`、`python3`、`pip`、`pip3` で開発用の Python 3.14 を優先します。OS 用の `/usr/bin/python3` は 3.9 を維持します。OL9 だけバージョンが異なるのは、OL9 の Python 3.12 の提供が 2027 年 4 月に終わるためです。

Node.js は 3 OS とも Oracle Linux のリポジトリから導入します。OL8 と OL9 は DNF モジュール `nodejs:26`、OL10 は `nodejs26` パッケージで、どの OS でも `node`、`npm`、`npx` の名前で使えます。

Go は公式バイナリを `/usr/local/go` に導入し、3 OS でバージョンを揃えています。`go` と `gofmt` は `/usr/local/bin` から実行でき、`go install` の導入先 `~/go/bin` はログインシェルの `PATH` に含まれます。`/usr/local/go/go.env` で `GOTOOLCHAIN=local` を既定にしているため、`go.mod` がより新しい Go を要求しても別のツールチェーンは自動ダウンロードされず、エラーになります。自動取得が必要な場合は、`GOTOOLCHAIN=auto` を環境変数か `go env -w` で指定してください。イメージサイズを抑えるため、Go 自身のテスト (`*_test.go`、`testdata`、`test/`) は除去しています。利用者のコードの `go test` や `-race` には影響しませんが、`go test std` は実行できません。

<!-- dockerhub:exclude:start -->

Go の更新時は `src/install-go.sh` のバージョン・SHA256、`.github/workflows/build-and-publish.yml` の事前ダウンロード設定、`tests/verify-go.sh` の期待バージョン、Dockerfile のコメント、関連ドキュメント・ライセンス通知を更新して、各 OS のイメージを再ビルドします。ビルド時は `src/packages/go1.27.5.linux-amd64.tar.gz` をキャッシュとして利用でき、キャッシュにも SHA256 検証を適用します。

<!-- dockerhub:exclude:end -->

eMudhra 証明書問題への対応として、OS の CA パッケージ、pip と新規 venv 用 wheel、certifi を更新し、Node.js は OS の証明書ストアを使用します。コンポーネント別の対策版・導入可否と、Chrome / .NET SDK 同梱ストアの対策は [対応状況](docs/emudhra-certificate-response.md) を参照してください。

### Node.js パッケージマネージャー支援

- **@antfu/ni** (v30.6.0)
- **pnpm** (v12.30.1)

### ドキュメント・図版生成

- **Doxygen** (v1.17.0) + doxybook2 (v1.6.1)
- **PlantUML** (v1.2026.10)
- **Pandoc** (v3.15) + pandoc-crossref (v0.3.27)
- **Marp CLI** (v4.5.1)
- **Mermaid CLI** (`mmdc`, v12.2.0)
- **Widdershins** (v4.0.1)
- **MkDocs** (v1.6.1)、**mkdocs-material** (v9.8.3)
- **markdown-callouts** (v0.4.0)、**mkdocs-awesome-nav** (v3.3.0)
- **MarkItDown** (`markitdown[all]`、全オプション依存を含めてグローバル導入、v0.1.10)
- MkDocs 関連パッケージは既定の Python にグローバル導入します。**pymdown-extensions** と **watchdog** は推移的依存として導入します。
- **Puppeteer** / **puppeteer-core** (v25.19.0)
- **MiniSearch** (v7.2.0)
- **@plantuml/core** (v1.2026.10)
- **sharp** (v0.35.6)
- **minimist** (v1.2.8)
- **Chrome for Testing** (v158.0.8127.107)
- **Inkscape** (v1.4.4)

<!-- dockerhub:exclude:start -->

> [!WARNING]
> Doxygen は 1.17.0 に固定しています。最新版へ更新するときも 1.18.0 にしないでください。
>
> Doxygen 1.18.0 には、再帰呼び出しのない C 関数が自身の `References` と `Referenced by` に表示され、コールグラフにも自己ループが描かれる回帰があります ([doxygen/doxygen#12385](https://github.com/doxygen/doxygen/issues/12385))。
> この不具合は [doxygen/doxygen#12304](https://github.com/doxygen/doxygen/pull/12304) で修正済みです。ただし、修正は 1.19.0 開発版の `master` に入っているだけで、リリース版にはまだ含まれていません (Issue には `fixed but not released` ラベルが付いています)。
> 1.19.0 以降がリリースされたら、この制約は解消されます。その時点で最新版へ更新してください。

<!-- dockerhub:exclude:end -->

### テスト・ビルドツール

- **Make**、**CMake**、**automake**、**libtool**
- **pkg-config**、**cmake**
- **Perl モジュール** (IPC::Cmd、Time::Piece、FindBin)

### 開発ライブラリ

- **openssl-devel**、**libssh-devel**、**libcurl-devel**
- **binutils-devel**、**elfutils-devel**、**systemd-devel**、**libX11-devel**、**libXt-devel**
- **readline-devel**、**libedit-devel**
- **expat-devel**、**pcre2-devel**、**gettext-devel**、**zlib-devel** (OL10 は zlib-ng-compat-devel)
- **glibc-static**、**libstdc++-static**

### ユーティリティ

- **jq**、**tree**、**rsync**、**time**、**ripgrep** (`rg`、v16.0.0、OL8/9/10 共通)
- **clang-format**、**git-clang-format** (LLVM 23.1.7)
- **libclang** (v18.1.1、PyPI。Clang Python Bindings `clang.cindex` と同梱の libclang 共有ライブラリを既定の Python へ導入)
- **expect**、**nkf**、**cloc** (v2.12)
- **editorconfig-checker** (v4.1.0)
- **gcovr** (v8.9、C/C++ カバレッジレポートツール)
- **yamllint** (v1.38.0、YAML 構文・スタイルチェッカー)
- **pytest** (v9.2.0) / **pytest-cov** (v7.1.0) (Python テストフレームワーク・カバレッジ計測)
- **hjson** (v3.1.0、Human JSON パーサー)
- **textlint** (v16.1.4)、**textlint-rule-preset-ja-technical-writing** (v12.1.0)、**textlint-rule-preset-ja-spacing** (v3.1.0)
- **bubblewrap** (bwrap)
- **ffmpeg** (RPM Fusion free。OL9 は安定版 Oracle EPEL の **ffmpeg-free**)
- **git** (v2.56.1、OL8/9/10 共通)、**curl**、**wget**
- **pwsh** (v7.6.11、PowerShell)
- **Podman**、**podman-compose** (v1.6.0)、Docker 互換の **docker** コマンド

意図しないホスト名の書き換えを防ぐため、`hostname` コマンドは含めていません。ホスト名の確認には `uname -n` を使用してください。

### リポジトリ操作 CLI

- **gh** (v2.108.0) — GitHub CLI
- **glab** (v1.140.0) — GitLab CLI

Git は公式ソースから `/usr/local` に導入しています。Bash 補完と man ページも 2.56.1 に揃え、通常のログインと `sudo git` の両方でこのバージョンを使用します。システム設定ファイルは `/etc/gitconfig`、ユーザー設定は従来どおり `~/.gitconfig` です。PCRE2 対応 (`git grep -P`) と gettext によるメッセージの国際化を有効にしています。公式配布には日本語メッセージの翻訳が含まれないため、既定の日本語ロケールでは Git のメッセージは英語になります。

<!-- dockerhub:exclude:start -->

Git の更新時は `src/install-git.sh` のバージョン・ソースと man ページの SHA256、`.github/workflows/build-and-publish.yml` の事前ダウンロード設定、`tests/verify-git.sh` の期待バージョン、関連ドキュメント・ライセンス通知を更新して、各 OS のイメージを再ビルドします。`dnf update` は `/usr/local` の Git を更新しません。ビルド時は `src/packages/git-2.56.1.tar.xz` と `src/packages/git-manpages-2.56.1.tar.xz` をキャッシュとして利用でき、キャッシュにも SHA256 検証を適用します。

<!-- dockerhub:exclude:end -->

## クイックスタート

### イメージビルド

```bash
# OL8 をビルド (既定値)
./build-pod.sh 8

# OL9 をビルド
./build-pod.sh 9

# OL10 をビルド
./build-pod.sh 10
```

### コンテナ起動

```bash
# OL8 インスタンス1 を起動 (既定値)
./start-pod.sh 8

# OL9 インスタンス1 を起動
./start-pod.sh 9

# OL10 インスタンス1 を起動
./start-pod.sh 10
```

### SSH 接続

```bash
# OL8 SSH 接続 (ポート 40822)
ssh -p 40822 user@127.0.0.1

# OL9 SSH 接続 (ポート 40922)
ssh -p 40922 user@127.0.0.1

# OL10 SSH 接続 (ポート 41022)
ssh -p 41022 user@127.0.0.1

# 初回接続時、SSH 鍵キャッシュの破棄
ssh-keygen -R "[127.0.0.1]:40822"
```

### コンテナ停止

```bash
# OL8 を停止
./stop-pod.sh 8

# OL9 を停止
./stop-pod.sh 9

# OL10 を停止
./stop-pod.sh 10
```

## 基本的な使い方

### SSH キー認証の設定

ホストに `~/.ssh/id_rsa.pub` が存在する場合、自動的に SSH キー認証が設定されます。

```bash
# SSH キーペア生成 (必要に応じて)
ssh-keygen -t rsa -b 4096
```

### 開発環境の確認

```bash
# コンテナ内で各ツールのバージョン確認
node --version
java --version
dotnet --version
python --version
go version
gcc --version
```

### ドキュメント生成例

```bash
# PlantUML 図の生成
plantuml diagram.puml

# Doxygen ドキュメント生成
doxygen Doxyfile

# Pandoc による文書変換
pandoc README.md -o README.pdf

# Marp による PDF 変換 (システムの Chrome for Testing を自動使用)
marp slides.md -o slides.pdf

# Mermaid 図の SVG 変換
mmdc -i diagram.mmd -o diagram.svg \
  --puppeteerConfigFile /etc/mermaid/puppeteer-config.json
```

### Chrome for Testing と Puppeteer

Chrome for Testing は `/opt/chrome-for-testing/158.0.8127.107/` に配置され、`chrome` コマンドで利用できます。

```bash
chrome --version
```

`PUPPETEER_EXECUTABLE_PATH=/usr/local/bin/chrome` と `PUPPETEER_SKIP_DOWNLOAD=true` が設定済みのため、プロジェクトへ Puppeteer をインストールしてもブラウザは追加ダウンロードされません。

Mermaid CLI で既存の Chrome for Testing を使用する場合は、コンテナ用の Puppeteer 設定を指定してください。設定には Chrome の実行パスと `--no-sandbox` が含まれています。

```bash
npm install puppeteer
```

コンテナや WSL 環境では Chrome sandbox を利用できないため、起動時に `--no-sandbox` を指定してください。実行ファイルの指定は不要です。

```javascript
const puppeteer = require('puppeteer')

const browser = await puppeteer.launch({
  headless: true,
  args: ['--no-sandbox'],
})
```

Puppeteer が要求する別バージョンのブラウザを利用する場合は、システム設定を解除してからインストールしてください。

```bash
unset PUPPETEER_EXECUTABLE_PATH
export PUPPETEER_SKIP_DOWNLOAD=false
npm install puppeteer
```

Chrome for Testing はブラウザ自動化・テスト専用です。信頼できるコンテンツに対して使用してください。

## 高度な使い方

### イメージの保存・読み込み

```bash
# OL8 イメージを圧縮ファイルとして保存
./save-pod.sh 8

# OL9 イメージを保存
./save-pod.sh 9

# OL10 イメージを保存
./save-pod.sh 10

# 保存したイメージを読み込み
./load-pod.sh 8
./load-pod.sh 9
./load-pod.sh 10
```

### 追加パッケージの事前配置

`src/packages/` にパッケージファイルを配置すると、キャッシュとして動作します。
対象パッケージファイルは、`src/Dockerfile` を参照してください。

### カスタムフォントの追加

`src/fonts/` にフォントファイルを配置すると、システムフォントとして利用可能になります。

<!-- dockerhub:exclude:start -->

## ディレクトリ構成

```text
.
|-- build-pod.sh          # イメージビルドスクリプト
|-- start-pod.sh          # コンテナ起動スクリプト
|-- stop-pod.sh           # コンテナ停止スクリプト
|-- save-pod.sh           # イメージ保存スクリプト
|-- load-pod.sh           # イメージ読み込みスクリプト
|-- src/                  # ビルドファイル
|   |-- Dockerfile       # メインのビルド定義
|   |-- entrypoint.sh    # コンテナ起動スクリプト
|   |-- keys/            # SSH ホストキー (任意)
|   |-- fonts/           # 追加フォント (任意)
|   \-- packages/        # 追加パッケージ (任意)
|-- version-config.sh     # バージョン別共通設定
|-- storage/              # 永続化データ
|   |-- 8/1/             # OL8 インスタンス1
|   |   |-- home_${USER}/
|   |   \-- workspace/
|   |-- 9/1/             # OL9 インスタンス1
|   |   |-- home_${USER}/
|   |   \-- workspace/
|   \-- 10/1/            # OL10 インスタンス1
|       |-- home_${USER}/
|       \-- workspace/
|-- image/                # イメージ保存場所
|-- CLAUDE.md             # Claude Code 用ガイド
\-- README.md             # このファイル
```

<!-- dockerhub:exclude:end -->

## イメージサイズの整理

ビルド時に英語・日本語・言語共通のリソースを保持して、検証済みの他言語リソースを整理します。Node.js のソースマップ、対応するソースがある Python バイトコード、Git のデバッグ情報も削減します。各インストールと同じビルド層で処理し、Git のハードリンクを保持します。Python バイトコードは利用時に再生成されます。

保持条件とローカル実測は [サイズ削減調査](./docs/image-size-reduction-study.md) と [言語リソース調査](./docs/image-language-resource-study.md) を参照してください。

## 技術仕様

- **ベースイメージ**: Oracle Linux 8 / 9 / 10
- **コンテナエンジン**: Podman (rootless mode)
- **アーキテクチャ**: x86_64
- **ポート**: 22 (SSH、ホスト側は 40822/40922/41022 等)
- **マウント**: ホームディレクトリ、ワークスペース
- **UID/GID マッピング**: Podman keep-id
- **ストレージ**: `./storage/{version}/{instance}/`

## トラブルシューティング

### SSH 接続できない場合

```bash
# コンテナの状態確認
podman ps

# コンテナログの確認 (OL8 の場合)
podman logs oracle-linux-8_1

# SSH 鍵キャッシュの破棄 (OL8 の場合)
ssh-keygen -R "[127.0.0.1]:40822"
```

### 権限エラーが発生する場合

```bash
# SELinux コンテキストの修正
sudo restorecon -R ./storage/

# ストレージディレクトリの再作成 (OL8 インスタンス1 の場合)
rm -rf ./storage/8/1/
mkdir -p ./storage/8/1/{home_$(whoami),workspace}
```

### ビルドエラーが発生する場合

```bash
# 古いイメージの削除 (OL8 の場合)
podman rmi oracle-linux-8

# キャッシュ破棄後の再ビルド
podman system prune -f
./build-pod.sh 8
```

## Windows 環境で WSL2 にインポート

標準手順では、GitHub Releases に添付された WSL2 用 rootfs (`tar.xz`) を取得し、Windows 標準の PowerShell のみで WSL2 ディストリビューションとしてインポートします。
`tar.xz` のインポートには WSL 0.61.4 以降が必要です。古い場合は `wsl --update` で更新してください。
以前のリリースは `.tar.gz` です。同じ手順で取り込めます。

### クイックスタート (Windows)

```powershell
# WSL2 のインストール (未インストールの場合)
# --no-distribution を指定しない場合は既定の Ubuntu がインストールされます
wsl --install --no-distribution

# 1. GitHub Releases から OL8 用 rootfs をダウンロード
#    https://github.com/hondarer/oracle-linux-container/releases/latest
#    例: oracle-linux-8-dev-vYYYYMMDD.x.x-wsl-rootfs.tar.xz を Downloads に保存

# 2. import-wsl.ps1 をダウンロード
Invoke-WebRequest `
  -Uri "https://raw.githubusercontent.com/hondarer/oracle-linux-container/main/examples/import-wsl/import-wsl.ps1" `
  -OutFile ".\import-wsl.ps1"

# 3. OL8 をインポート
$RootFs8 = "$env:USERPROFILE\Downloads\oracle-linux-8-dev-vYYYYMMDD.x.x-wsl-rootfs.tar.xz"
powershell -ExecutionPolicy Bypass -File .\import-wsl.ps1 `
  -RootFsPath $RootFs8 `
  -WslDistroName "OracleLinux8-Dev"

# OL9 の場合
$RootFs9 = "$env:USERPROFILE\Downloads\oracle-linux-9-dev-vYYYYMMDD.x.x-wsl-rootfs.tar.xz"
powershell -ExecutionPolicy Bypass -File .\import-wsl.ps1 `
  -RootFsPath $RootFs9 `
  -WslDistroName "OracleLinux9-Dev"

# OL10 の場合
$RootFs10 = "$env:USERPROFILE\Downloads\oracle-linux-10-dev-vYYYYMMDD.x.x-wsl-rootfs.tar.xz"
powershell -ExecutionPolicy Bypass -File .\import-wsl.ps1 `
  -RootFsPath $RootFs10 `
  -WslDistroName "OracleLinux10-Dev"

# インポートされたディストリビューションを起動
wsl -d OracleLinux8-Dev
```

詳細は [examples/import-wsl/README.md](examples/import-wsl/README.md) を参照してください。

使用を続けて大きくなった仮想ディスク (`ext4.vhdx`) は、`examples/import-wsl/compact-wsl.ps1` で圧縮できます。
詳細は [仮想ディスクの圧縮](examples/import-wsl/README.md#仮想ディスクの圧縮) を参照してください。

WSL 用 rootfs は、ビルドなどで積み上がったページ キャッシュを定期的に回収し、Windows へメモリーを返します (`wsl-cache-reclaim.timer`、既定で有効)。
詳細は [メモリーの解放](examples/import-wsl/README.md#メモリーの解放) を参照してください。

### WSL で Podman を利用する

WSL 用 rootfs には rootless Podman、Docker 互換の `docker` コマンド、`podman-compose` が含まれます。
既定ユーザー `user` は、rootless 実行に必要な UID/GID マッピングと `cgroupfs` 設定を事前に保持します。

```bash
podman run --rm quay.io/podman/hello
docker --version
podman-compose --version
systemctl --user status podman.socket
```

`podman.socket` は systemd user socket として有効化済みです。
停止されている場合は `systemctl --user enable --now podman.socket` で起動できます。

## 関連ドキュメント

### プロジェクトドキュメント

- [docs/](docs/) - 追加ドキュメント
  - [コンテナイメージ公開ガイド (GitHub / Docker Hub)](docs/publishing-to-github.md) - イメージの公開方法
  - [VS Code Dev Container として使用する](docs/using-in-vscode/) - Dev Containers 拡張機能を使用した開発環境のセットアップ
  - [CI/CD でのコンテナイメージ利用ガイド](docs/using-in-cicd/) - 他のプロジェクトでの利用方法
    - 言語別サンプル: [C/C++](docs/using-in-cicd/cpp-example.md)、[Node.js](docs/using-in-cicd/nodejs-example.md)、[Java](docs/using-in-cicd/java-example.md)、[Python](docs/using-in-cicd/python-example.md)、[.NET](docs/using-in-cicd/dotnet-example.md)
- [examples/devcontainer/](examples/devcontainer/) - Dev Container サンプル設定ファイル (プロジェクトへコピーして利用)
- [CLAUDE.md](CLAUDE.md) - Claude Code を使用する際の詳細ガイド

### 外部リンク

- [Oracle Linux 8 公式ドキュメント](https://docs.oracle.com/en/operating-systems/oracle-linux/8/)
- [Oracle Linux 9 公式ドキュメント](https://docs.oracle.com/en/operating-systems/oracle-linux/9/)
- [Oracle Linux 10 公式ドキュメント](https://docs.oracle.com/en/operating-systems/oracle-linux/10/)
- [Podman 公式ドキュメント](https://podman.io/docs)

## ライセンス

このプロジェクトは、**スクリプト・ドキュメント**と**生成されるコンテナイメージ**でライセンスが異なります。

### プロジェクトスクリプトおよびドキュメント

- **ライセンス**: MIT License
- **適用範囲**: ビルドスクリプト (build-pod.sh、start-pod.sh など)、ドキュメント、設定ファイル
- **詳細**: [LICENSE](./LICENSE) を参照してください。

### コンテナイメージ

- **ライセンス**: GPL-2.0、GPL-3.0-or-later、MIT、BSD-3-Clause、PSF、OFL-1.1 などの複合ライセンス
- **適用範囲**: ビルドされるコンテナイメージとその内容
- **ベースOS ライセンス条項**: [src/LICENSE-IMAGE](./src/LICENSE-IMAGE) を参照してください。
- **含まれるコンポーネント**: [src/NOTICE](./src/NOTICE) を参照してください。

コンテナイメージは Oracle Linux (GPL-2.0) をベースとしており、GCC・PlantUML・rsync 等の GPL-3.0 コンポーネントを含む多数のオープンソースソフトウェアから構成されています。
イメージを再配布する場合は、含まれる各コンポーネントのライセンス条項 (特に GPL の copyleft 条件) に従う必要があります。

### 主要コンポーネントのライセンス

- **Oracle Linux 8/9/10**: GPL-2.0
- **OpenJDK 21**: GPL-2.0 with Classpath Exception
- **Node.js 26**: MIT License
- **.NET 10**: MIT License
- **Python 3.12 / 3.14**: PSF License
- **GCC 8/11/14**: GPL-3.0-or-later
- **Doxygen**: GPL-2.0
- **PlantUML**: GPL-3.0+
- **Pandoc**: GPL-2.0+
- **Inkscape**: GPL
- **FFmpeg**: LGPL-2.1+ / GPL-2.0+ components
- **rsync**: GPL-3.0

詳細なコンポーネントリストおよびライセンス情報は、次を参照してください。
- [THIRD_PARTY_LICENSES.md](./THIRD_PARTY_LICENSES.md) - 包括的なライセンス情報 (推奨)
- [src/NOTICE](./src/NOTICE) - コンテナイメージに含まれるサードパーティコンポーネント一覧
