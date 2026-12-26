# AGENTS.md

このファイルは、AI エージェントがこのリポジトリのコードを操作する際のガイダンスを提供します。

## 概要

このプロジェクトは、Oracle Linux (8/9/10) ベースのポータブルな開発用コンテナを Podman で構築・管理するためのシステムです。コンテナには開発ツール (Node.js、Java、.NET、Python、Go)、ドキュメント生成ツール (Doxygen、PlantUML、Pandoc)、日本語マニュアルページが含まれます。

## アーキテクチャ

- **ベースイメージ**: Oracle Linux 8 / 9 / 10 (ARG OL_VERSION でパラメータ化)
- **コンテナエンジン**: Podman (rootless mode)
- **主要ディレクトリ**:
  - `src/`: コンテナイメージのビルドファイル群
  - `storage/`: ホストとコンテナ間の永続化データ (`storage/{version}/{instance}/`)
  - `image/`: イメージの tar ファイル保存場所

### マルチバージョン設計

- `version-config.sh`: 全スクリプトが source する共通設定ファイル
- 引数: `$1` = OL_VERSION (8, 9, or 10)、`$2` = INSTANCE_NUM (既定値: 1)
- ポート番号: `40000 + (OL_VERSION * 100) + (21 + INSTANCE_NUM)` (例: OL8#1=40822, OL10#1=41022)
- コンテナ名: `oracle-linux-{ver}_{instance}` (例: `oracle-linux-8_1`)

### コンテナビルド仕様

Dockerfile は `ARG OL_VERSION` により、OL8/OL9/OL10 をサポートします。

1. Oracle Linux パッケージの更新と開発ツールの導入
2. 開発環境 (Git 2.56.1、Node.js 26、Java 21、.NET 10、Python 3.12 (OL9 は 3.14)、Go 1.27.5)
3. ドキュメント生成ツール (Doxygen、PlantUML、Pandoc 系)
4. 日本語環境とフォント設定
5. SSH サーバーと認証キー設定
6. 日本語マニュアルページの自動インストール
7. sudo 設定 (wheel グループ)

**注意**: ユーザー作成はビルド時ではなく、コンテナ起動時に entrypoint.sh で動的に行います。

### ユーザー管理と UID/GID マッピング

- **ポータブル設計**: ビルド時にユーザーを作成せず、起動時に動的作成
- **環境変数**: HOST_USER、HOST_UID、HOST_GID でユーザー情報を指定
- **keep-id オプション**: Podman の UID/GID マッピングでファイル権限を保持
- **root 権限**: entrypoint.sh は root で実行され、ユーザー作成や設定を実行

## 共通コマンド

### コンテナ管理

```bash
# イメージビルド (引数: OL_VERSION [INSTANCE_NUM])
./build-pod.sh 8        # OL8 をビルド
./build-pod.sh 9        # OL9 をビルド
./build-pod.sh 10       # OL10 をビルド

# コンテナ起動
./start-pod.sh 8        # OL8 を起動
./start-pod.sh 9        # OL9 を起動
./start-pod.sh 10       # OL10 を起動

# コンテナ停止
./stop-pod.sh 8
./stop-pod.sh 9
./stop-pod.sh 10

# イメージ保存 (圧縮 tar として)
./save-pod.sh 8

# イメージ読み込み
./load-pod.sh 8
```

### 接続方法

```bash
# OL8 SSH 接続 (ポート 40822)
ssh -p 40822 user@127.0.0.1

# OL9 SSH 接続 (ポート 40922)
ssh -p 40922 user@127.0.0.1

# OL10 SSH 接続 (ポート 41022)
ssh -p 41022 user@127.0.0.1

# SSH 鍵キャッシュの破棄 (新規ビルド後)
ssh-keygen -R "[127.0.0.1]:40822"
```

## 重要な設定

### SSH 認証

- `~/.ssh/id_rsa.pub` が存在する場合、自動的に `authorized_keys` に設定されます。
- 公開鍵認証が有効な場合、パスワード認証は自動的に無効化されます。
- SSH ホストキーは `src/keys/` に保存して再利用が可能です。
- sshd は root 権限で起動し、作成されたユーザーでログインします。

### マウント設定

- `./storage/{ver}/{inst}/home_${USER}` → `/home/${USER}` (ホームディレクトリ)
- `./storage/{ver}/{inst}/workspace` → `/workspace` (作業ディレクトリ)

### 環境変数

- `LANG=ja_JP.UTF-8` (日本語ロケール)
- Node.js パッケージはユーザーローカル (`~/.node_modules`)

## 開発環境詳細

### インストール済みツール

- **言語ランタイム**: Node.js 26、Java 21、.NET 10、Python 3.12 (OL9 だけ 3.14)、Go 1.27.5
- **ビルドツール**: GCC、Make、CMake、automake、libtool、clang-format (LLVM 23.1.7)、Perl モジュール (IPC::Cmd、Time::Piece、FindBin)
- **開発ライブラリ**: openssl-devel、libssh-devel、libcurl-devel、binutils-devel、elfutils-devel、readline-devel、libedit-devel
- **ドキュメント**: Doxygen、doxybook2、PlantUML、Pandoc、Marp CLI、Mermaid CLI、Widdershins
- **Python パッケージ (システム)**: pytest 9.2.0、pytest-cov 7.1.0、gcovr 8.9、hjson 3.1.0、yamllint 1.38.0、libclang 18.1.1、podman-compose 1.6.0、mkdocs 1.6.1、mkdocs-material 9.8.3、markdown-callouts 0.4.0、mkdocs-awesome-nav 3.3.0、markitdown[all] 0.1.10 (pymdown-extensions と watchdog は推移的依存)
- **ユーティリティ**: jq、tree、rsync、ripgrep (`rg`、v16.0.0)、expect、cloc、time、editorconfig-checker、textlint (preset-ja-technical-writing、preset-ja-spacing)、pwsh (PowerShell)
- **リポジトリ操作 CLI**: Git 2.56.1 (OL8/9/10 共通)、gh (GitHub CLI)、glab (GitLab CLI)

### パッケージ管理

- **Node.js**: npm (ユーザーローカルプレフィックス設定済み)
- **Python**: pip (システムとユーザー両方利用可能)
- **Java**: OpenJDK 21 が既定値
- **.NET**: SDK 10
- **Go**: 公式バイナリ 1.27.5 (`/usr/local/go`、`GOTOOLCHAIN=local`)

### カスタムインストール処理

- Git: `src/install-git.sh` で公式ソースから `/usr/local` に導入。`NO_RUST=YesPlease`、`USE_LIBPCRE2=YesPlease`、`sysconfdir=/etc` を指定し、同版の Bash 補完・man ページを配置。sudo の `secure_path` でも `/usr/local/bin` を優先します。
- Git 更新時はインストーラーのバージョン・SHA256、GitHub Actions の事前ダウンロード設定、`tests/verify-git.sh` の期待バージョン、関連ドキュメント・ライセンス通知を揃えて更新し、3 OS の一時コンテナ内で `bash tests/verify-git.sh` を root として実行します。`dnf update` ではソース導入した Git は更新されません。
- `build-pod.sh` は `podman rmi --no-prune` により親イメージを保持し、再ビルドでキャッシュを利用します。Git インストーラーの変更は Dockerfile の `COPY` によりキャッシュへ反映されます。
- Go: `src/install-go.sh` で公式バイナリを `/usr/local/go` に導入し、`go`・`gofmt` を `/usr/local/bin` にリンクします。`$GOROOT/go.env` の `GOTOOLCHAIN` を `local` に変更し、別ツールチェーンの自動ダウンロードを止めます (環境変数と `go env -w` で上書き可能)。WSL rootfs の 2 GiB 上限に備え、Go 自身の `*_test.go`、`testdata`、`test/` を除去します。Git の再ビルドを避けるため、Dockerfile では Git より後のレイヤーに置きます。
- Go 更新時はインストーラーのバージョン・SHA256、GitHub Actions の事前ダウンロード設定、`tests/verify-go.sh` の期待バージョン、Dockerfile のコメント、関連ドキュメント・ライセンス通知を揃えて更新し、3 OS の一時コンテナ内で `bash tests/verify-go.sh` を root として実行します。
- Doxygen: 公式ソースから 1.17.0 をビルドします (下記 admonition を参照)。更新時は Dockerfile、GitHub Actions の事前ダウンロード設定とバージョン検証、README、THIRD_PARTY_LICENSES.md、`src/NOTICE` を揃えて更新します。
- Node.js: OL8/OL9 は DNF モジュール `nodejs:26`、OL10 は AppStream の `nodejs26` と `nodejs26-npm` を導入します。OL10 のコマンド名は `node-26` などのため、alternatives で `/usr/bin` の `node`・`npm`・`npx` を用意します。
- Python: OL8 と OL10 は 3.12、OL9 だけは 3.14 です。OL9 の Python 3.12 は 2027 年 4 月に OS 側の提供が終わるためです。OL9 の OS 用の Python 3.9 (`/usr/bin/python3`) は変えず、開発用のコマンドは `/usr/local/bin` のリンクで 3.14 を指します。
- Python パッケージ: 直接指定するものは、イメージを作るたびに変わらないよう Dockerfile でバージョンを固定します。`certifi` だけは、CA の更新 (信頼の取り消しを含む) を再ビルドで取り込めるよう、下限だけを指定します。CI は固定したバージョンを確認するため、更新時は Dockerfile と `.github/workflows/build-and-publish.yml` の期待バージョンを揃えます。
- 組で更新するもの: pandoc-crossref は対応する Pandoc のバージョンが決まっているため、Pandoc と同時に更新します。Puppeteer と `puppeteer-core` は同じバージョンにし、Chrome for Testing は Puppeteer が対応する系列から選びます。Mermaid CLI は対応する Puppeteer の系列を `peerDependencies` で指定しているため、範囲内かどうかを確かめます。
- レイヤー構成: Dockerfile は、ビルドに時間がかかり変更の少ないもの (dnf、clang-format、Doxygen、Git) を上に、更新頻度が高く短時間で済むもの (npm、pip、個別ツール) を下に置き、ツールごとに RUN を分けます。あるレイヤーを変更すると、それより下だけが再ビルドされます。ツールの追加・更新は該当する RUN だけを編集し、一時ファイルの削除と `compact-image.py` の実行は、ファイルを作成した RUN と同じ RUN で行います。`ARG` は宣言より下のすべての RUN のキャッシュキーに含まれるため、使う RUN の直前で宣言します。ビルドごとに変わる `container-release` と、更新の多い README・ラベルは末尾に置きます。
- 外部パッケージの取得: 各 RUN は `src/download-lib.sh` を bind mount して source し、`download_required` で `src/packages/` の事前ダウンロード分、なければ URL から取得します。
- bind mount とキャッシュ: bind mount したファイルの変更は、podman 4.9 ではキャッシュを無効化しません。そのため、イメージの内容を左右するファイル (`compact-image.py`、`install-git.sh`、`install-go.sh`、`packages/man-pages-ja-auto-installer.sh`、`fonts/`、`keys/`) は `COPY` で配置し、変更時に該当レイヤー以降を再ビルドします。`compact-image.py` はすべてのレイヤーで使うため、変更すると全体が再ビルドされます。bind mount は、取得の補助だけを行う `dnf-retry.sh`・`download-lib.sh` と、URL から取得するものと同じファイルを置く `src/packages/` の事前ダウンロードに限ります。これらの変更では再ビルドは起きません。
- dnf のリトライ: ネットワークを使う dnf 操作は、`src/dnf-retry.sh` を bind mount した `dnf_retry` 関数経由で実行します。ミラー同期ずれ (古い `repomd.xml` の参照先が 404) などの一時的な失敗に備え、失敗時は `dnf clean metadata` 後に間隔を空けて最大 4 回試行します。パッケージ名の誤りなどの恒久的な失敗も、失敗確定まで約 3 分余計にかかります。
- 日本語マニュアルページ: `man-pages-ja-auto-installer.sh` で自動インストール
- フォント: `src/fonts/` からシステムフォントとして自動配置
- 追加パッケージ: `src/packages/` から各種ツールを個別インストール
- サイズ削減: `src/compact-image.py` を各インストールと同じ RUN 内で実行。英語・日本語・ニュートラルを保持して検証済みの他言語リソースを整理し、Node.js ソースマップ、対応ソースのある Python バイトコード、Git デバッグ情報を削減する。Git のハードリンクは維持する。保持条件・動作は `tests/verify-image-compaction.sh` で確認する。
- WSL のページ キャッシュ回収: WSL 用 rootfs だけに、`src/wsl/wsl-cache-reclaim` (スクリプト) と同名の `.service`・`.timer`・`.sysconfig` を `src/Containerfile.wsl` と `src/wsl/prepare-wsl-rootfs.sh` で配置し、タイマーを既定で有効にします。回収は cgroup v2 の `memory.reclaim` に `swappiness=0` を付けて行い、プログラムのメモリーをスワップへ追い出す回収や `drop_caches` は使いません。WSL の `/sys/fs/cgroup` はディストリビューションごとの cgroup で、回収はその範囲に限られるため、キャッシュの量も `/proc/meminfo` ではなく同じ cgroup の `memory.stat` で測ります。手による強い解放は `wsl-cache-reclaim --idle` です。確認は 1 分おきで、一段落の判定は `/proc/uptime` で測る時間 (`IDLE_QUIET_MINUTES`、既定 20 分) で行います。重いビルドの間はキャッシュが毎分 10 GiB 以上で戻ることがあり、10 分おきでは上限を保てなかったためです。WSL が動く環境は 4 コアの PC から多コアの機械まで幅があるため、既定値は CPU 数と MemTotal に応じて変わる形で決め、特定の機械の測定値を根拠にしません。判定の変更時は `tests/verify-wsl-cache-reclaim.sh` を更新し、3 OS の一時コンテナで実行します (CI は WSL 派生イメージで実行)。
- WSL の getty@tty1: WSL のディストリビューションは 1 つの VM で `/dev/tty1` を共有し、各ディストリビューションの `getty@tty1.service` が取り合って `failed` (systemd が `degraded`) になるため、`src/wsl/prepare-wsl-rootfs.sh` で mask します。CI の「Test WSL derivative image」で確認します。

> [!WARNING]
> ツールを最新版へ更新するときも、Doxygen を 1.18.0 にしないでください。
>
> Doxygen 1.18.0 には、再帰呼び出しのない C 関数が自身の `References` と `Referenced by` に表示され、コールグラフにも自己ループが描かれる回帰があります ([doxygen/doxygen#12385](https://github.com/doxygen/doxygen/issues/12385))。
> 修正 ([doxygen/doxygen#12304](https://github.com/doxygen/doxygen/pull/12304)) は 1.19.0 開発版の `master` に入っていますが、まだリリースされていません。
> 1.19.0 以降がリリースされたらこの制約は解消されるため、その版へ更新してください。この admonition と README の同じ注記も、そのとき削除してください。

## ファイル配置規則

- `version-config.sh`: バージョン別共通設定 (全スクリプトが source)
- `src/keys/`: SSH ホストキー (任意)
- `src/fonts/`: 追加フォントファイル (任意)
- `src/packages/`: 追加パッケージの事前ダウンロード (任意)
- `src/container-release`: ビルド時刻の記録 (自動生成)
- `.github/scripts/make-dockerhub-readme.py`: README から Docker Hub の description を生成します。Docker Hub の上限は 25,000 バイトです。README のうち保守者向けの部分 (更新手順、リポジトリ構成、バージョン固定の注記など) は `<!-- dockerhub:exclude:start -->` と `<!-- dockerhub:exclude:end -->` で囲み、Docker Hub 向けから外します。上限を超えると末尾の節が外れ、CI に警告が出ます。

## エンコーディング規則

- `.ps1` ファイルは **BOM あり UTF-8** (UTF-8 with BOM) で保存します。
  - Windows 標準の PowerShell は BOM なし UTF-8 を正常に認識しない場合があるためです。

## 注意事項

- rootless Podman を使用するため、システムレベルの特権操作は制限されます。
- コンテナ内での sudo の実行は可能です (wheel グループ、NOPASSWD 設定)。
- UID/GID マッピングにより、ホストとコンテナ間でファイル所有権が保持されます。
- イメージはポータブル設計であり、異なる環境間での再利用が可能です。
- entrypoint.sh は root 権限で実行され、動的にユーザー作成や環境設定を実行します。
