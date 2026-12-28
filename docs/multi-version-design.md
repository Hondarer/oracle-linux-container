# Oracle Linux コンテナ マルチバージョン対応

## 概要

リポジトリ `oracle-linux-container` は Oracle Linux 8、9、10 に対応しており、将来のバージョン追加も容易な構造となっています。
マルチインスタンス対応と組み合わせ、`./storage/{version}/{instance}/` の階層構造でデータを管理します。

## 設計方針

| 項目 | 内容 |
|------|------|
| Dockerfile | 単一ファイル + `ARG OL_VERSION` で分岐 |
| シェルスクリプト | 第1引数でバージョン指定、共通設定を `version-config.sh` に集約 |
| ストレージ | `./storage/{version}/{instance}/` 例: `./storage/8/1/`, `./storage/9/1/`, `./storage/10/1/` |
| ポート | 計算式: `40000 + (OL_VERSION * 100) + (21 + INSTANCE_NUM)` |
| ツールバージョン | 各ディストリビューションの標準に合わせる |
| コンテナ名 | `oracle-linux-{ver}_{instance}` 例: `oracle-linux-8_1` |

## ポート番号体系

```text
OL8  インスタンス1: 40822  インスタンス2: 40823  インスタンス3: 40824 ...
OL9  インスタンス1: 40922  インスタンス2: 40923  インスタンス3: 40924 ...
OL10 インスタンス1: 41022  インスタンス2: 41023  インスタンス3: 41024 ...
```

計算式: `40000 + (OL_VERSION * 100) + (21 + INSTANCE_NUM)`

複数インスタンス (1〜9) の同時起動が可能であり、バージョン間のポート衝突も発生しません。

## 実装詳細

### `version-config.sh` — 共通設定ファイル

全スクリプトから `source` される共通設定ファイルです。
バージョンとインスタンス番号に基づいて次の変数を設定します。

```text
引数: $1 = OL_VERSION (既定値: 8), $2 = INSTANCE_NUM (既定値: 1)

設定される変数:
- OL_VERSION         バージョン番号 (8, 9, or 10)
- INSTANCE_NUM       インスタンス番号
- CONTAINER_NAME     ベースイメージ名 (例: oracle-linux-8)
- CONTAINER_INSTANCE コンテナインスタンス名 (例: oracle-linux-8_1)
- SSH_HOST_PORT      SSH ポート番号 (計算式に基づく)
- STORAGE_DIR        ストレージパス (例: ./storage/8/1)
- BASE_IMAGE         OCI ベースイメージ (例: oraclelinux:8)
```

冪等性を考慮し、変数 (`CONTAINER_INSTANCE`) が設定済みの場合は再設定をスキップします。
バージョンは 8、9、10 のみ受け付け、それ以外はエラーとなります。

### `src/Dockerfile` — マルチバージョン対応

単一の Dockerfile で `ARG OL_VERSION` による条件分岐を行い、OL8/OL9/OL10 をサポートします。

**ベースイメージ**:

```dockerfile
ARG OL_VERSION=8
FROM oraclelinux:${OL_VERSION}
ARG OL_VERSION
```

**主な条件分岐**:

| 項目 | OL8 | OL9 | OL10 |
|------|-----|-----|------|
| EPEL | `oracle-epel-release-el8` | `oracle-epel-release-el9` | `oracle-epel-release-el10` |
| リポジトリ | `ol8_codeready_builder`, `ol8_developer_EPEL` | `ol9_codeready_builder`, `ol9_developer_EPEL` | `ol10_codeready_builder` |
| Node.js | module 26 | module 26 | AppStream の `nodejs26` |
| Java | OpenJDK 21 | OpenJDK 21 | OpenJDK 21 |
| Python | 3.12 | 3.14 | 3.12 |
| フォント | DejaVu + VLGothic | Google Noto Sans CJK TTC | Google Noto Sans CJK |
| doxybook2 | `linux-el8-x64` | `linux-el9-x64` | `linux-el10-x64` |
| OL8互換ライブラリ | あり | 不要 | 不要 |

条件分岐は RUN ブロック内で OL8、OL9、OL10 を明示して実装しています。

**alternatives 設定**:

Java、Python、Node.js のコマンドはバージョンに応じて設定します。OL9 は `/usr/local/bin` の `python`、`python3`、`pip`、`pip3` を Python 3.14 に向け、OS 用の `/usr/bin/python3` (3.9) を保持します。OL10 は `node`、`npm`、`npx` を `node-26`、`npm-26`、`npx-26` に向けます。

**doxybook2**:

GitHub リポジトリ (`Hondarer/doxybook2-bin`) から `linux-el${OL_VERSION}-x64` のバイナリを取得してインストールします。

### シェルスクリプト — バージョン指定による操作

全スクリプトは先頭で `version-config.sh` を source し、第1引数でバージョンを指定します。

#### `build-pod.sh`

- `source ./version-config.sh "${1:-8}" "${2:-1}"`
- `podman build --build-arg OL_VERSION=${OL_VERSION} -t ${CONTAINER_NAME} ./src/`
- ビルド前に `stop-pod.sh` を source して既存コンテナを停止
- `src/container-release` にビルドメタデータ (ビルド日時、Git コミット等) を記録

#### `start-pod.sh`

- `source ./version-config.sh "${1:-8}" "${2:-1}"`
- ストレージディレクトリ (`${STORAGE_DIR}/home_${USER}`, `${STORAGE_DIR}/workspace`) を自動作成
- `~/.ssh/id_rsa.pub` が存在すれば、ストレージの authorized_keys にコピー
- `podman run` で以下を指定:
  - `--userns=keep-id` により UID/GID マッピングを維持
  - `--user root` で entrypoint.sh を root 実行
  - `-p ${SSH_HOST_PORT}:22` でバージョン別ポートを割り当て
  - 環境変数 `HOST_USER`、`HOST_UID`、`HOST_GID` でユーザー情報を渡す

**ストレージ移行案内**: 旧構造 (`./storage/1/`) が検出された場合、新構造 (`./storage/8/1/`) への移行メッセージを表示します。

#### `stop-pod.sh`

- `CONTAINER_INSTANCE` が未設定の場合のみ `version-config.sh` を source
- `podman stop` / `podman rm` で対象コンテナを停止・削除 (エラーは抑制)

#### `save-pod.sh` / `load-pod.sh`

- `source ./version-config.sh "${1:-8}"`
- `image/${CONTAINER_NAME}.tar.gz` としてイメージを保存・読み込み

### GitHub Actions ワークフロー — マトリックスビルド

`.github/workflows/build-and-publish.yml` にて、`strategy.matrix.ol_version: ["8", "9", "10"]` により OL8、OL9、OL10 を並列にビルド・テスト・公開します。

- **イメージ名**: `oracle-linux-{8|9|10}-dev`
- **ビルド引数**: `--build-arg OL_VERSION=${{ matrix.ol_version }}`
- **テスト項目**: Node.js、Java、Python、.NET、Doxygen、PlantUML、sshd
- **公開先**: `ghcr.io/hondarer/oracle-linux-container/oracle-linux-{8|9|10}-dev:TAG`
- **WSL rootfs**: WSL インポート用 `tar.xz` を release asset として配布
- **Release asset 名**: `oracle-linux-{8|9|10}-dev-{tag}-wsl-rootfs.tar.xz`
- **プッシュ条件**: PR イベント以外の場合のみレジストリにプッシュ

### Dev Container 設定 — バージョン別構成

`examples/devcontainer/` に OL8、OL9、OL10 の個別設定を配置しています。

```text
examples/devcontainer/
|-- README.md
|-- ol8/
|   \-- devcontainer.json
|-- ol9/
|   \-- devcontainer.json
\-- ol10/
    \-- devcontainer.json
```

全バージョン共通の設定:
- イメージ: `ghcr.io/hondarer/oracle-linux-container/oracle-linux-{8|9|10}-dev:latest`
- postCreateCommand: `devcontainer-entrypoint.sh` を root で実行し、動的にユーザーを作成
- SSH 鍵: ホストの `~/.ssh` を読み取り専用でマウント
- ワークスペース: `/workspace` にバインドマウント
- VS Code 拡張機能: C++、Node.js、Java、.NET、Python、ドキュメントツール

### WSL インポートスクリプト — バージョンパラメータ対応

`examples/import-wsl/import-wsl.ps1` は GitHub Releases から取得した WSL rootfs を WSL2 にインポートします。

- **標準入力**: GitHub Releases から取得した `tar.xz` を `-RootFsPath` で指定 (以前のリリースの `tar.gz` と、展開した `tar` も指定可能)
- **ディストリビューション名**: `-WslDistroName` で指定 (必須)
- **処理フロー**: ローカル rootfs 指定 → WSL インポート → 動作テスト
- **安全性**: 既存ディストリビューションが存在する場合、データ消失の警告を表示

## OL8、OL9、OL10 のパッケージ差分

| パッケージ | OL8 | OL9 | OL10 |
|-----------|-----|-----|------|
| Node.js | module 26 | module 26 | AppStream の `nodejs26` |
| Java | 21 | 21 | 21 |
| Python | 3.12 | 3.14 | 3.12 |
| GCC | 8 | 11 | 14 |
| Noto CJK | なし | TTC | あり |
| doxybook2 | el8 | el9 | el10 |
| .NET SDK | 10 | 10 | 10 |

## バージョン拡張

新しい Oracle Linux バージョン (例: OL11) を追加する場合は、次の手順を実施します。

1. `version-config.sh` のバージョン検証処理に追加
2. `src/Dockerfile` にパッケージの条件分岐を追加
3. GitHub Actions のマトリックスにバージョンを追加
4. `examples/devcontainer/` にバージョン別設定を追加

シェルスクリプト (`build-pod.sh` 等) は `version-config.sh` 経由でバージョンを受け取るため、変更は不要です。
