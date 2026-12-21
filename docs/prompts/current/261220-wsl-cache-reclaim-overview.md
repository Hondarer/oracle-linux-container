<!--
生成元: agree-before-implement スキル
文書種別: 全体管理文書 (overview)
最終更新日時: 2026-12-21 12:35:48 JST
最終更新エージェント: claude code / セッション ID: session_01KJc53UCQpGbZaTRosxSUBr
稼働 OS: Linux (WSL)
下流文書: 261220-wsl-cache-reclaim-discussion.md、261220-wsl-cache-reclaim-lightadr.md、261220-wsl-cache-reclaim-design.md、261220-wsl-cache-reclaim-backlog.md (未作成・削除あり)
再開手順: 作業前に agree-before-implement スキル (SKILL.md) を読み込んでください (このリポジトリにはないため、環境内のパス、たとえば ~/c-modernization-kit/.claude/skills/agree-before-implement/ から探索してください)。この文書と最新の検討用 Markdown、対象成果物の実態を照合し、作業 WBS の (並行待機時は 🔁️) から再開します。
-->

# 261220 WSL ページ キャッシュ解放 全体管理

## 案件の識別

検討 ID: 261220-wsl-cache-reclaim

検討用 Markdown の版: 7

状態: 完了

## 作業 WBS と進捗管理

凡例: ⏸️ 未着手、🔁️ 実施中、🚫 ブロック中、⚠️ 要注意、✅ 完了。現在取り組んでいる末端項目の末尾に `← **CURRENT**` を付けます。

- ✅ 1. 検討用 Markdown のための情報収集と質問の実施
    - ✅ 1.1. 前提条件と要求事項の調査 (引き継ぎ内容、`src/wsl/prepare-wsl-rootfs.sh`、この WSL の cgroup・メモリー・PSI)
    - ✅ 1.2. 課題・論点の抽出と確認項目 ([Q-001](261220-wsl-cache-reclaim-discussion.md#q-001-対策を組み込む場所) から [Q-015](261220-wsl-cache-reclaim-discussion.md#q-015-強い解放を繰り返さない条件)) の作成
    - ✅ 1.3. ユーザー回答の受付と記録 (第 1 版、Q-001〜Q-015)
    - ✅ 1.4. この WSL での実測 (時刻は c-modernization-kit 担当セッションと調整)
        - ✅ 1.4.1. `memory.reclaim` の `swappiness=0` 引数の可否 (同セッションが実施)
        - ✅ 1.4.2. この機械での一例として、ビルド中とアイドル時の load average・PSI の記録 (1 分おき。17:58 に記録項目を増やして再開し、最長 8 時間の記録を実行中)
    - ✅ 1.5. 第 1 版の回答検証、簡易 ADR (LADR-002〜LADR-007) 反映、WBS 見直し
    - ✅ 1.6. 追加の確認項目 ([Q-016](261220-wsl-cache-reclaim-discussion.md#q-016-一段落と判定する閾値)〜[Q-018](261220-wsl-cache-reclaim-discussion.md#q-018-ユニットと設定ファイルの名前)) の作成 (第 2 版)
    - ✅ 1.7. ユーザー回答の受付と記録 (第 2 版)
    - ✅ 1.8. 第 2 版の回答検証、簡易 ADR (LADR-004、LADR-005) 反映、WBS 見直し (第 3 版)
- ✅ 2. 前提合意と残懸念の解消 (第 1 ゲート: 自動通過)
    - ✅ 2.1. 全論点の未解決事項・質問の解消確認
    - ✅ 2.2. 方針確定・簡易 ADR 一致確認・合意版記録
- ✅ 3. 最終仕様 (`design.md`) の作成と承認の受付 (第 2 ゲート)
    - ✅ 3.1. 最終仕様 (`261220-wsl-cache-reclaim-design.md`) の作成
    - ✅ 3.2. 受入条件と整合性の確認
    - ✅ 3.3. 最終仕様の承認の受付 (第 2 ゲート)
- ✅ 4. 承認された最終仕様に従った作業の実施
    - ✅ 4.1. スクリプト、ユニット、設定ファイルの作成 (`src/wsl/wsl-cache-reclaim`、`.service`、`.timer`、`.sysconfig`)
    - ✅ 4.2. rootfs への組み込み (`src/Containerfile.wsl`、`src/wsl/prepare-wsl-rootfs.sh`)
    - ✅ 4.3. 試験の作成 (`tests/verify-wsl-cache-reclaim.sh`)
    - ✅ 4.4. CI の検査の追加 (`.github/workflows/build-and-publish.yml`)
    - ✅ 4.5. 文書への反映 (`examples/import-wsl/README.md`、`README.md`)
    - ✅ 4.6. 永続的知見の反映 (`AGENTS.md`)
    - ✅ 4.7. 局所の試験と機械的検証 (3 OS の一時コンテナで試験を実行、shellcheck、textlint など)
    - ✅ 4.8. WSL 上の実測 (日中の 2 回は一例。受入条件の判断は 2026-12-21 02:01 のアイドル時の測定)
    - ✅ 4.9. 受入条件への適合確認
    - ✅ 4.10. 簡易 ADR (`lightadr.md`) の最終確認
    - ✅ 4.11. 残課題一覧 (`backlog.md`) の再構築と整理 (残渣なしのため削除)
- ✅ 6. 残課題の解消のための追加検討 (ユーザーの指示「backlog は原則解消したい」による。完了後にフェーズ 4 の残りと第 3 ゲートへ進む)
    - ✅ 6.1. 残課題 BL-001〜BL-003 の追加調査 (公開済み rootfs の流し読み、cgroup の範囲)
    - ✅ 6.2. 追加の確認項目 (Q-019〜Q-023) の作成 (第 4 版)
    - ✅ 6.3. ユーザー回答の受付と記録 (Q-019〜Q-023、すべて A。Q-022 に補足)
    - ✅ 6.4. 回答検証、簡易 ADR (LADR-003、LADR-007、LADR-008) 反映、第 1 ゲートの再確認 (第 5 版)
    - ✅ 6.5. 最終仕様の改版 (第 2 版) と承認の受付 (第 2 ゲート)
    - ✅ 6.6. 承認された改版に従った作業の実施と検証
        - ✅ 6.6.1. スクリプトの変更 (`src/wsl/wsl-cache-reclaim`: `memory.stat` で測る、`--idle`)
        - ✅ 6.6.2. 試験の更新 (`tests/verify-wsl-cache-reclaim.sh`)
        - ✅ 6.6.3. CI の既存の検査の修正 (`.github/workflows/build-and-publish.yml`)
        - ✅ 6.6.4. 文書への反映 (`examples/import-wsl/README.md`、`AGENTS.md`、設定ファイルのコメント)
        - ✅ 6.6.5. 3 OS の一時コンテナでの試験と機械的検証
        - ✅ 6.6.6. 3 OS のインポートでの通しの確認 (時刻は c-modernization-kit 担当セッションと調整)
- ✅ 7. 通しの確認で見つかった残課題 BL-004 の解消 (ユーザーの指示「調べて直して」による)
    - ✅ 7.1. 原因の調査 (`getty@tty1` の取り合い)
    - ✅ 7.2. 追加の確認項目 ([Q-024](261220-wsl-cache-reclaim-discussion.md#q-024-gettytty1-の取り合いの直し方)〜[Q-026](261220-wsl-cache-reclaim-discussion.md#q-026-getty-の対処の確かめ方)) の作成 (第 6 版)
    - ✅ 7.3. ユーザー回答の受付と記録 (Q-024〜Q-026、すべて A。補足なし)
    - ✅ 7.4. 回答検証、簡易 ADR (LADR-009) 反映、第 1 ゲートの再確認
    - ✅ 7.5. 最終仕様の改版 (第 3 版) と承認の受付 (第 2 ゲート)
    - ✅ 7.6. 承認された改版に従った作業の実施と検証 (3 OS のインポートでの確認を含む)
        - ✅ 7.6.1. rootfs の変更 (`src/wsl/prepare-wsl-rootfs.sh`)
        - ✅ 7.6.2. CI の検査の追加
        - ✅ 7.6.3. 文書への反映 (`examples/import-wsl/README.md`、`AGENTS.md`)
        - ✅ 7.6.4. 3 OS の一時コンテナでの確認
        - ✅ 7.6.5. 3 OS のインポートでの通しの確認 (2 回目)
- ✅ 8. 実測で見つかった残課題 BL-005 の解消 (ユーザーの指示「backlog は原則解消したい」による)
    - ✅ 8.1. アイドル時の実測による切り分け (Windows へ戻る量と遅れ)
    - ✅ 8.2. 追加の確認項目 ([Q-027](261220-wsl-cache-reclaim-discussion.md#q-027-重いビルド中の追従)〜[Q-029](261220-wsl-cache-reclaim-discussion.md#q-029-追従の変更の確かめ方)) の作成 (第 7 版)
    - ✅ 8.3. ユーザー回答の受付と記録 (Q-027〜Q-029、対話で回答。すべて A)
    - ✅ 8.4. 回答検証、簡易 ADR (LADR-010) 反映、第 1 ゲートの再確認
    - ✅ 8.5. 最終仕様の改版 (第 4 版) と承認の受付 (第 2 ゲート)
    - ✅ 8.6. 承認された改版に従った作業の実施と検証
        - ✅ 8.6.1. スクリプト・タイマー・設定ファイルの変更
        - ✅ 8.6.2. 試験の更新
        - ✅ 8.6.3. 文書への反映 (`examples/import-wsl/README.md`、`AGENTS.md`)
        - ✅ 8.6.4. 3 OS の一時コンテナでの試験と GitHub 上の CI (PR #29)
        - ✅ 8.6.5. 3 OS のインポートでの通しの確認 (3 回目・4 回目)
        - ✅ 8.6.6. 重いビルドの最中の追従の実測 (回帰の最中の 60 分。負荷は軽かったが、ユーザーの判断でこの結果で受け入れ)
- ✅ 5. 成果物の承認の受付 (第 3 ゲート)
    - ✅ 5.1. 成果物・検証結果・残課題の提示
    - ✅ 5.2. 成果物の承認の受付 (第 3 ゲート・終了処理)

## 対象と参照資料

対象成果物: WSL 用 rootfs のページ キャッシュ解放の仕組みと、その説明文書 (具体的なファイルは [Q-001](261220-wsl-cache-reclaim-discussion.md#q-001-対策を組み込む場所) の回答で確定)

今回の対象範囲: OL8・OL9・OL10 の WSL 用 rootfs。コンテナ イメージ (`src/Dockerfile`) と Windows 側の `.wslconfig` の自動変更は、現時点では対象外の想定です ([Q-001](261220-wsl-cache-reclaim-discussion.md#q-001-対策を組み込む場所)、[Q-009](261220-wsl-cache-reclaim-discussion.md#q-009-vm-のメモリー上限の案内) で確認)。

書き込み可能な検討文書: この文書、検討用 Markdown (`261220-wsl-cache-reclaim-discussion.md`)、簡易 ADR (`261220-wsl-cache-reclaim-lightadr.md`)、残課題一覧 (`261220-wsl-cache-reclaim-backlog.md`、必要時)

参照資料と版:

- 基準コミット `9c3c979` の [WSL 用 rootfs の初期設定](../../../src/wsl/prepare-wsl-rootfs.sh)、[Containerfile.wsl](../../../src/Containerfile.wsl)、[WSL インポート ツールの README](../../../examples/import-wsl/README.md)、[ビルドと公開のワークフロー](../../../.github/workflows/build-and-publish.yml)
- [WSL の詳細設定](https://learn.microsoft.com/en-us/windows/wsl/wsl-config) (2026-10-16 更新、c-modernization-kit 担当セッションが参照)
- c-modernization-kit 担当セッション (c-mod-main-wsl) からの引き継ぎ 2 通 (2026-12-20)。ユーザーの発言の引用と、同セッションの見解 (提案であり決定ではない) を含みます。
- この WSL の状態 (2026-12-20 17:46 JST): OracleLinux8-Dev、カーネル 6.18.58.1-microsoft-standard-WSL2、systemd 239、cgroup v2 (`/sys/fs/cgroup/memory.reclaim` あり)、MemTotal 62.7 GiB、Swap 16 GiB、`vm.swappiness` 60

## 観点別の確認

| 観点 | 状態 | 根拠・関連 Q |
| --- | --- | --- |
| 目的・利用者 | 確認済み | Windows から見た WSL の使用メモリーを抑える。WSL 用 rootfs の利用者が、操作なしで効果を得る ([LADR-002](261220-wsl-cache-reclaim-lightadr.md#ladr-002-rootfs-への組み込みと既定の有効状態)) |
| 範囲・境界 | 確認済み | 対象は OL8・OL9・OL10 の WSL 用 rootfs と README。`.wslconfig` は変更せず、`memory=` はオプションとして案内 ([LADR-002](261220-wsl-cache-reclaim-lightadr.md#ladr-002-rootfs-への組み込みと既定の有効状態)、[LADR-006](261220-wsl-cache-reclaim-lightadr.md#ladr-006-vm-のメモリー上限の案内)) |
| 入力・根拠 | 確認済み | `swappiness=0` 引数はこの WSL で受け付けを確認 (WBS 1.4.1)。この機械の実測は一例として扱う ([LADR-001](261220-wsl-cache-reclaim-lightadr.md#ladr-001-環境の大きさに依存しない既定値)) |
| 整合性・依存関係 | 確認済み | 既存の rootfs 初期設定、CI の WSL 派生イメージの検査と整合。キャッシュの量を回収と同じ cgroup で測る ([LADR-003](261220-wsl-cache-reclaim-lightadr.md#ladr-003-平常時の弱い解放))。設定の範囲と名前は [LADR-005](261220-wsl-cache-reclaim-lightadr.md#ladr-005-設定の変更方法) |
| 実現性・例外 | 確認済み | 古いカーネルとスワップの扱い ([LADR-003](261220-wsl-cache-reclaim-lightadr.md#ladr-003-平常時の弱い解放))、閾値と繰り返しの条件 ([LADR-004](261220-wsl-cache-reclaim-lightadr.md#ladr-004-一段落したときの強い解放)) |
| 受入条件・検証 | 確認済み | [LADR-007](261220-wsl-cache-reclaim-lightadr.md#ladr-007-効果と安全性の確かめ方) (CI の修正、3 OS のインポートでの通しの確認を含む)、[LADR-008](261220-wsl-cache-reclaim-lightadr.md#ladr-008-手で強い解放を求める手段) |

## 質問一覧

| Q-ID | 論点 | 状態 | 依存・関連 | 反映先の決定 |
| --- | --- | --- | --- | --- |
| [Q-001](261220-wsl-cache-reclaim-discussion.md#q-001-対策を組み込む場所) | 対策を組み込む場所 | 解決済み (A) | なし | [LADR-002](261220-wsl-cache-reclaim-lightadr.md#ladr-002-rootfs-への組み込みと既定の有効状態) |
| [Q-002](261220-wsl-cache-reclaim-discussion.md#q-002-キャッシュを解放する方式) | キャッシュを解放する方式 | 解決済み (A) | Q-001 | [LADR-003](261220-wsl-cache-reclaim-lightadr.md#ladr-003-平常時の弱い解放) |
| [Q-003](261220-wsl-cache-reclaim-discussion.md#q-003-スワップへの追い出しの扱い) | スワップへの追い出しの扱い | 解決済み (A) | Q-002、WBS 1.4 | [LADR-003](261220-wsl-cache-reclaim-lightadr.md#ladr-003-平常時の弱い解放) |
| [Q-004](261220-wsl-cache-reclaim-discussion.md#q-004-memoryreclaim-がない環境での動作) | memory.reclaim がない環境での動作 | 解決済み (A) | Q-002 | [LADR-003](261220-wsl-cache-reclaim-lightadr.md#ladr-003-平常時の弱い解放) |
| [Q-005](261220-wsl-cache-reclaim-discussion.md#q-005-キャッシュの上限の決め方) | キャッシュの上限の決め方 | 解決済み (A) | Q-002 | [LADR-003](261220-wsl-cache-reclaim-lightadr.md#ladr-003-平常時の弱い解放) |
| [Q-006](261220-wsl-cache-reclaim-discussion.md#q-006-回収を行う間隔) | 回収を行う間隔 | 解決済み (A) | Q-001 | [LADR-003](261220-wsl-cache-reclaim-lightadr.md#ladr-003-平常時の弱い解放) |
| [Q-007](261220-wsl-cache-reclaim-discussion.md#q-007-既定で有効にするか) | 既定で有効にするか | 解決済み (A) | Q-001、Q-003 | [LADR-002](261220-wsl-cache-reclaim-lightadr.md#ladr-002-rootfs-への組み込みと既定の有効状態) |
| [Q-008](261220-wsl-cache-reclaim-discussion.md#q-008-設定を変更する方法) | 設定を変更する方法 | 解決済み (A) | Q-005、Q-006 | [LADR-005](261220-wsl-cache-reclaim-lightadr.md#ladr-005-設定の変更方法) |
| [Q-009](261220-wsl-cache-reclaim-discussion.md#q-009-vm-のメモリー上限の案内) | VM のメモリー上限の案内 | 解決済み (A) | なし | [LADR-006](261220-wsl-cache-reclaim-lightadr.md#ladr-006-vm-のメモリー上限の案内) |
| [Q-010](261220-wsl-cache-reclaim-discussion.md#q-010-効果と安全性の確かめ方) | 効果と安全性の確かめ方 | 解決済み (A) | Q-001 | [LADR-007](261220-wsl-cache-reclaim-lightadr.md#ladr-007-効果と安全性の確かめ方) |
| [Q-011](261220-wsl-cache-reclaim-discussion.md#q-011-負荷が一段落したときの強い解放) | 負荷が一段落したときの強い解放 | 解決済み (A) | Q-002 | [LADR-004](261220-wsl-cache-reclaim-lightadr.md#ladr-004-一段落したときの強い解放) |
| [Q-012](261220-wsl-cache-reclaim-discussion.md#q-012-負荷の判定に使う指標) | 負荷の判定に使う指標 | 解決済み (A) | Q-011、WBS 1.4 | [LADR-004](261220-wsl-cache-reclaim-lightadr.md#ladr-004-一段落したときの強い解放) |
| [Q-013](261220-wsl-cache-reclaim-discussion.md#q-013-一段落と判定する条件) | 一段落と判定する条件 | 解決済み (A) | Q-006、Q-012 | [LADR-004](261220-wsl-cache-reclaim-lightadr.md#ladr-004-一段落したときの強い解放) |
| [Q-014](261220-wsl-cache-reclaim-discussion.md#q-014-強い解放の中身) | 強い解放の中身 | 解決済み (A) | Q-003、Q-011 | [LADR-004](261220-wsl-cache-reclaim-lightadr.md#ladr-004-一段落したときの強い解放) |
| [Q-015](261220-wsl-cache-reclaim-discussion.md#q-015-強い解放を繰り返さない条件) | 強い解放を繰り返さない条件 | 解決済み (A) | Q-011、Q-013 | [LADR-004](261220-wsl-cache-reclaim-lightadr.md#ladr-004-一段落したときの強い解放) |
| [Q-016](261220-wsl-cache-reclaim-discussion.md#q-016-一段落と判定する閾値) | 一段落と判定する閾値 | 解決済み (A) | Q-012、Q-013 | [LADR-004](261220-wsl-cache-reclaim-lightadr.md#ladr-004-一段落したときの強い解放) |
| [Q-017](261220-wsl-cache-reclaim-discussion.md#q-017-設定ファイルで変更できる値の範囲) | 設定ファイルで変更できる値の範囲 | 解決済み (A) | Q-008、Q-016 | [LADR-005](261220-wsl-cache-reclaim-lightadr.md#ladr-005-設定の変更方法) |
| [Q-018](261220-wsl-cache-reclaim-discussion.md#q-018-ユニットと設定ファイルの名前) | ユニットと設定ファイルの名前 | 解決済み (A) | Q-008、Q-017 | [LADR-005](261220-wsl-cache-reclaim-lightadr.md#ladr-005-設定の変更方法) |
| [Q-019](261220-wsl-cache-reclaim-discussion.md#q-019-ci-の-wsl-派生イメージの検査の直し方) | CI の WSL 派生イメージの検査の直し方 | 解決済み (A) | BL-001 | [LADR-007](261220-wsl-cache-reclaim-lightadr.md#ladr-007-効果と安全性の確かめ方) |
| [Q-020](261220-wsl-cache-reclaim-discussion.md#q-020-インポートした状態での通しの確認の方法) | インポートした状態での通しの確認の方法 | 解決済み (A) | BL-002、Q-022 | [LADR-007](261220-wsl-cache-reclaim-lightadr.md#ladr-007-効果と安全性の確かめ方) |
| [Q-021](261220-wsl-cache-reclaim-discussion.md#q-021-通しの確認の対象-os) | 通しの確認の対象 OS | 解決済み (A) | Q-020 | [LADR-007](261220-wsl-cache-reclaim-lightadr.md#ladr-007-効果と安全性の確かめ方) |
| [Q-022](261220-wsl-cache-reclaim-discussion.md#q-022-キャッシュの量を測る範囲) | キャッシュの量を測る範囲 | 解決済み (A) | Q-002、Q-005 (作業中に判明) | [LADR-003](261220-wsl-cache-reclaim-lightadr.md#ladr-003-平常時の弱い解放) |
| [Q-023](261220-wsl-cache-reclaim-discussion.md#q-023-手で強い解放を求める手段) | 手で強い解放を求める手段 | 解決済み (A) | BL-003、Q-014 | [LADR-008](261220-wsl-cache-reclaim-lightadr.md#ladr-008-手で強い解放を求める手段) |
| [Q-024](261220-wsl-cache-reclaim-discussion.md#q-024-gettytty1-の取り合いの直し方) | getty@tty1 の取り合いの直し方 | 解決済み (A) | BL-004 | [LADR-009](261220-wsl-cache-reclaim-lightadr.md#ladr-009-wsl-での-gettytty1-の停止) |
| [Q-025](261220-wsl-cache-reclaim-discussion.md#q-025-既存のディストリビューションへの案内) | 既存のディストリビューションへの案内 | 解決済み (A) | Q-024 | [LADR-009](261220-wsl-cache-reclaim-lightadr.md#ladr-009-wsl-での-gettytty1-の停止) |
| [Q-026](261220-wsl-cache-reclaim-discussion.md#q-026-getty-の対処の確かめ方) | getty の対処の確かめ方 | 解決済み (A) | Q-020、Q-024 | [LADR-009](261220-wsl-cache-reclaim-lightadr.md#ladr-009-wsl-での-gettytty1-の停止) |
| [Q-027](261220-wsl-cache-reclaim-discussion.md#q-027-重いビルド中の追従) | 重いビルド中の追従 | 解決済み (A) | BL-005、Q-006、Q-013 | [LADR-010](261220-wsl-cache-reclaim-lightadr.md#ladr-010-重いビルド中の追従) |
| [Q-028](261220-wsl-cache-reclaim-discussion.md#q-028-ジャーナルへの記録の量) | ジャーナルへの記録の量 | 解決済み (A) | Q-027 | [LADR-010](261220-wsl-cache-reclaim-lightadr.md#ladr-010-重いビルド中の追従) |
| [Q-029](261220-wsl-cache-reclaim-discussion.md#q-029-追従の変更の確かめ方) | 追従の変更の確かめ方 | 解決済み (A) | Q-027、LADR-007 | [LADR-010](261220-wsl-cache-reclaim-lightadr.md#ladr-010-重いビルド中の追従) |

## 対象成果物と合意版

最終仕様の設計書: `261220-wsl-cache-reclaim-design.md`

検討用 Markdown の合意版 (第 1 ゲート): 第 7 版 (Q-001〜Q-029 解決済み。第 3 版・第 5 版・第 6 版でも通過)

最終仕様の合意版 (第 2 ゲート): 第 3 版 (2026-12-20 承認。第 1 版・第 2 版も同日承認)。第 4 版も同セッションで承認 (2026-12-21)

更新予定の成果物: `src/wsl/wsl-cache-reclaim`、`src/wsl/wsl-cache-reclaim.service`、`src/wsl/wsl-cache-reclaim.timer`、`src/wsl/wsl-cache-reclaim.sysconfig` (新規)、`src/Containerfile.wsl`、`src/wsl/prepare-wsl-rootfs.sh`、`tests/verify-wsl-cache-reclaim.sh` (新規)、`.github/workflows/build-and-publish.yml`、`examples/import-wsl/README.md`、`README.md`、`AGENTS.md`

受入条件: 最終仕様の「検証と受入条件」のとおり (CI の検査が 3 OS で成功、WSL 上の実測で超過分だけファイルの LRU が減りスワップが増えず Windows 側の使用量が減る、README の案内)

## 経緯

| 日時 (JST) | 出来事 | 内容・参照先 |
| --- | --- | --- |
| 2026-12-20 17:45 | 案件の引き継ぎ | c-modernization-kit 担当セッションから、ユーザーの指示「oracle-linux-container に案件ファイルを作成しましょう」と論点を受領 |
| 2026-12-20 17:47 | 論点の追加 | 同セッション経由で、負荷が一段落したときに強い解放を促す案 (ユーザーの発言) を受領。Q-011 から Q-015 を作成 |
| 2026-12-20 17:48 | 案件の開始 | 全体管理文書と検討用 Markdown (第 1 版、Q-001 から Q-015) を作成 |
| 2026-12-20 17:49 | 実測の結果を受領 | 同セッションが `echo "1M swappiness=0" > /sys/fs/cgroup/memory.reclaim` を実行し、成功 (rc=0) と報告 |
| 2026-12-20 17:49 | 実測の開始 | ビルド中とアイドル時の負荷指標の記録を開始 (WBS 1.4.2) |
| 2026-12-20 17:51 | ユーザーの指示を受領・Q の補強 | 同セッション経由で「環境はまちまちで、この環境の値はあくまで例とする」との指示を受領。LADR-001 に記録し、未回答の Q-001、Q-005、Q-010、Q-012、Q-013、Q-014 を同じ Q-ID のまま補強 |
| 2026-12-20 17:56 | 第 1 版の回答 | ユーザーが Q-001〜Q-015 に回答 (すべて A、Q-009 に補足)。同セッション経由で「記載しました」と連絡を受け、ファイルで確認 |
| 2026-12-20 17:58 | 実測の再開 | 記録項目 (実行可能プロセス数、CPU 使用の上位) を増やして負荷の記録を再開。17:49〜17:57 の記録は別ファイルに保存 |
| 2026-12-20 17:59 | 第 2 版の作成 | 回答を検証し、LADR-002〜LADR-007 に反映。未決定の閾値、設定範囲、名前について Q-016〜Q-018 を追加 |
| 2026-12-20 18:01 | 第 2 版の回答 | ユーザーが Q-016〜Q-018 に回答 (すべて A、補足なし)。同セッション経由で連絡を受け、ファイルで確認 |
| 2026-12-20 18:03 | 回答の反映 | LADR-004、LADR-005 を更新。検討用 Markdown を第 3 版とする |
| 2026-12-20 18:04 | 第 1 ゲートの通過 | 全 Q の解決と 6 観点の確認済みを確かめ、自動通過。最終仕様 第 1 版を作成し、承認を依頼 |
| 2026-12-20 18:05 | 承認の転送を受領 | c-modernization-kit 担当セッションから、ユーザーの「実装に着手してよい」(同セッションでの対話) の転送を受領。このセッションでユーザーに直接確認するまで、第 2 ゲートは承認待ちのままとする。その間の下書きはセッションの一時ディレクトリで行う |
| 2026-12-20 18:39 | 第 2 ゲートの通過 | このセッションでユーザーが「最終仕様を承認します。」と回答。第 1 版に従って作業に着手 |
| 2026-12-20 18:44 | 実装と局所検証の完了 | WBS 4.1〜4.7 を完了。WSL 上の実測の時刻と方法を c-modernization-kit 担当セッションに相談 |
| 2026-12-20 18:59 | 追加検討の開始 | ユーザーの指示「backlog は原則解消したい。追加調査、追加Qを行いこの案件で解消することを目指してください。」を受け、WBS にフェーズ 6 を追加 |
| 2026-12-20 19:09 | 追加の確認項目の作成 | 調査結果を記録し、Q-019〜Q-023 を作成 (第 4 版)。Q-022 は作業中に判明した cgroup の範囲の食い違い |
| 2026-12-20 19:11 | 第 4 版の回答 | ユーザーが Q-019〜Q-023 に回答 (すべて A、Q-022 に補足)。「記載した」との連絡を受け、ファイルで確認 |
| 2026-12-20 19:14 | 第 1 ゲートの再通過 | LADR-003・007・008 に反映し、6 観点の確認済みを確かめて自動通過。最終仕様 第 2 版を作成し、承認を依頼 |
| 2026-12-20 19:15 | 第 2 ゲートの再通過 | このセッションでユーザーが「承認します。」と回答。第 2 版に従って作業に着手 |
| 2026-12-20 19:18 | 第 2 版の反映と局所検証の完了 | WBS 6.6.1〜6.6.5 を完了。通しの確認の時刻を c-modernization-kit 担当セッションに相談 |
| 2026-12-20 19:19 | 通しの確認の開始 | c-modernization-kit 担当セッションの了承 (条件: Windows の Available MBytes を 12,288 MB 以上に保つ) を受け、実測の見張りを止めて開始 |
| 2026-12-20 19:52 | 通しの確認と 1 回目の実測の完了 | 3 OS のインポートでの確認、CI の 2 ステップの手元実行、1 回目の実測を記録。Windows 側の効果を時系列で確かめる 2 回目の見張りを開始 |
| 2026-12-20 19:53 | 実測の読み方の調整 | c-modernization-kit 担当セッションから、並行作業で anon が安定する時間帯は約束できないとの回答と、読み方の提案を受領。日中の測定は一例として直後 10 秒の差・その後の推移・anon を差し引いた値を並べ、夜のアイドル時に同セッションの連絡を受けて測る 1 回を受入条件の判断に使う |
| 2026-12-20 20:45 | BL-004 の調査と追加の確認項目の作成 | ユーザーの「調べて直して」を受けて調査。原因 (共有の tty1 を各ディストリビューションの getty@tty1 が取り合う) を記録し、Q-024〜Q-026 を作成 (第 6 版) |
| 2026-12-20 21:03 | 第 6 版の回答 | ユーザーが Q-024〜Q-026 に回答 (すべて A、補足なし)。「書いた」との連絡を受け、ファイルで確認 |
| 2026-12-20 21:04 | 第 1 ゲートの再通過 | LADR-009 に反映し、6 観点の確認済みを確かめて自動通過。最終仕様 第 3 版を作成し、承認を依頼 |
| 2026-12-20 21:05 | 第 2 ゲートの再通過 | このセッションでユーザーが「承認します。」と回答。第 3 版に従って作業に着手 |
| 2026-12-20 21:06 | 2 回目の通しの確認の開始 | c-modernization-kit 担当セッションに通知し、実測の見張りを止めて開始 |
| 2026-12-20 21:33 | 2 回目の通しの確認の完了 | 3 OS とも失敗 0 件。BL-004 を対応済みとし、実測の見張りを再開 |
| 2026-12-20 21:56 | 既存の環境での手順の確認 | c-modernization-kit 担当セッションから、ユーザーが OracleLinux8-Dev で README の 3 行を実行したと連絡を受領。このセッションで masked・inactive・失敗 0 件・running を確認 |
| 2026-12-20 22:25 | GitHub 上の CI の開始 | ユーザーの許可を受け、`feature/wsl-cache-reclaim` に案件の変更だけをコミット (34aea9a、別案件の 261206 のステージ済みファイルは含めない) して push し、main 宛てのドラフト PR #29 を作成。pull_request の実行ではイメージの公開は行われない |
| 2026-12-20 22:35 | 2 回目の実測 | 見張りが file LRU 44.35 GiB で 1 回実行 (28.67 GiB を 0.61 秒で回収)。22:37:27 に c-modernization-kit 担当セッションが手で 16G を回収したため、それ以降の値は解釈から外す |
| 2026-12-20 22:38 | 残課題の摘出 | 2 回目の実測から、重いビルド中はキャッシュが 1 分ほどで上限を超えて戻ること、回収で空いた VM のメモリーが Windows へ戻るのが遅いことが分かった。BL-005 として記録 |
| 2026-12-20 23:26 | GitHub 上の CI の成功 | PR #29 の実行 50630879760 が 3 OS とも成功。BL-001 の残り (GitHub 上での確認) を解消 |
| 2026-12-21 01:58 | 負荷の記録の完了 | 8 時間の負荷の記録 (WBS 1.4.2) が終了。00:05 から VM が静かなことを確認 |
| 2026-12-21 02:00 | アイドル時の実測 | c-modernization-kit 担当セッションに通知し、了承 (WSL での作業と手での回収を控える) を受けて実施 |
| 2026-12-21 02:15 | BL-005 の切り分けと追加の確認項目の作成 | Windows へ戻るのは 1 分以内で、ビルド中はキャッシュの戻りが速いことが原因と判明。Q-027〜Q-029 を作成 (第 7 版) |
| 2026-12-21 06:46 | 第 7 版の回答 | ユーザーの指示「027-029は対話で教えて」により、このセッションの対話で Q-027〜Q-029 を尋ね、すべて A の回答を受けた。回答欄はエージェントが代行で記入 |
| 2026-12-21 06:46 | 第 1 ゲートの再通過 | LADR-010 に反映し、6 観点の確認済みを確かめて自動通過。最終仕様 第 4 版を作成し、承認を依頼 |
| 2026-12-21 06:54 | 第 2 ゲートの再通過 | このセッションでユーザーが「承認します」と回答。第 4 版に従って作業に着手 |
| 2026-12-21 06:58 | 3 回目の通しの確認の開始 | c-modernization-kit 担当セッションの了承 (今すぐ可。重いビルドの予定はなく、次の候補は数時間後で、開始前に知らせる) を受けて開始 |
| 2026-12-21 07:55 | GitHub 上の CI (2 回目) の成功 | PR #29 の実行 50685357793 (14733b7) が 3 OS とも成功 |
| 2026-12-21 09:21 | 実測の取りやめ | c-modernization-kit 担当セッションのビルドが 09:20 に 5 秒でコンパイルのエラーで止まったと連絡を受領。測定は始まる前に止めた (回収は実行していない) |
| 2026-12-21 09:55 | 回帰の最中の実測 | 同セッションの porter 全体の回帰 (差分の make と make test) の最中に、リポジトリのスクリプトを 1 分おきに 60 分実行 |
| 2026-12-21 10:55 | 回帰の最中の実測の完了 | 各確認の直前のファイルの LRU の最大は、測定の開始時の 42.60 GiB (それまでに溜まった分)、2 回目以降は 18.24 GiB。ただし負荷は軽く (load1 最大 2.71)、キャッシュの増え方は毎分最大 2.55 GiB で、2026-12-20 22:35 の重いビルド (毎分約 15 GiB) は再現しなかった |
| 2026-12-21 12:00 | 実測の結果の扱い | 負荷が軽かった結果の扱いをユーザーに尋ね、「今回の結果で受け入れる」との回答を受けた。c-modernization-kit 担当セッションに、11:52 からの回帰の間は測らないと連絡 |
| 2026-12-21 12:00 | 第 3 ゲート前の整理 | 受入条件の照合、簡易 ADR の最終確認 (LADR-003・LADR-004 に LADR-010 による置き換えを明記)、残課題一覧の整理 (BL-001〜BL-005 がすべて対応済みで残渣がないため削除) を行い、成果物の承認を依頼 |
| 2026-12-21 12:35 | 第 3 ゲートの通過と案件の完了 | このセッションでユーザーが「承認。」と回答。案件を完了 (PR #29 はドラフトのまま。マージはユーザーが判断) |
| 2026-12-21 07:21 | 3 回目の通しの確認の失敗と再実行 | タイマーの確認で、待つ時間を VM 全体の /proc/uptime で測る手順の誤りにより 3 OS とも失敗 (ほかの 54 項目は合格)。手順を直して再実行 |
| 2026-12-21 08:17 | 4 回目の通しの確認の完了 | 3 OS とも失敗 0 件 |

## 反映と検証の記録

### 第 1 ゲート前の実測

- **`swappiness=0` 引数 (WBS 1.4.1)**: 2026-12-20 17:50 JST ごろ、c-modernization-kit 担当セッションがこの WSL (カーネル 6.18.58.1-microsoft-standard-WSL2) で `echo "1M swappiness=0" | sudo -n tee /sys/fs/cgroup/memory.reclaim` を実行し、成功 (rc=0、エラー出力なし) と報告しました。これより古いカーネルでの可否は確認していません。
- **負荷指標 (WBS 1.4.2)**: 2026-12-20 17:49 JST から、1 分おきに load average、PSI (cpu・io・memory)、ビルド関連のプロセス数、Cached を記録しています (読み取りのみ。記録はセッションの一時ディレクトリ)。この WSL は nproc 72 です。ユーザーの指示により、この記録は閾値や既定値の根拠にせず、この機械での一例として残します ([LADR-001](261220-wsl-cache-reclaim-lightadr.md#ladr-001-環境の大きさに依存しない既定値))。同セッションのビルドは複数のエージェントが断続的に実行するため、開始と終了の時刻は事前に分かりません。記録とプロセス数を後から照らし合わせて、ビルド中とアイドル時を分けます。17:49〜17:57 は `make docs` (Chrome による図の生成) の実行中で、load average の 5 分平均は 7.3〜8.3 (CPU 数あたり 0.10〜0.12)、PSI の cpu some は常に 0.00、io some の avg300 は 0.27 から 0.02 へ下がりました。最初の記録はビルド関連のプロセス数に Chrome を数えていなかったため、17:58 に記録項目を増やして再開しました。アイドルになったら同セッションから連絡を受ける予定です。

### 追加検討のための調査 (WBS 6.1)

- **公開済み rootfs の検査条件 (BL-001)**: 2026-12-20、v20261201.0.0 の WSL 用 rootfs (OL8・OL9・OL10) を保存せずに流し読みしました。既存の「Test WSL derivative image」の検査対象 (setuid、`nodocker`、subuid・subgid、`containers.conf`、Podman のユーザー ユニット、Chrome の環境変数、キャッシュの削除) は、3 OS とも条件を満たしています。`containers.conf` の所有者は、tar の数値 ID だけでは確かめていません。OL10 の subuid・subgid は `user:524288:65536` です (OL8・OL9 は `user:100000:65536`)。
- **CI のログ (BL-001)**: 最新の実行 (run 46631539502、OL8) のログには、途中の検査の失敗は出ません。これは失敗しても出力がないためで、検査が通っている根拠にはなりません。
- **cgroup の範囲 (作業中に判明)**: この WSL の `/sys/fs/cgroup` には、root cgroup にはない `memory.max`・`cpu.max`・`init.scope` などがあり、プロセスの cgroup は `0::/non-systemd` です。つまり `/sys/fs/cgroup` は、このディストリビューションの cgroup 名前空間の root です。`memory.reclaim` は、このディストリビューションのキャッシュだけを回収します。
- **通しの確認の準備 (BL-002)**: 公開イメージ (`oracle-linux-8-dev:latest`) は、圧縮時 約 1.99 GiB (39 レイヤー) です。この WSL のディスクの空きは 565 GB です。`wsl.exe` は、この WSL から呼び出せます (登録済みは OracleLinux8-Dev だけ)。
- **Windows 側の使用量 (WBS 4.8)**: `powershell.exe` から `VmmemWSL` の WorkingSet を読むと 0 になるため、Windows 全体の `\Memory\Available MBytes` で比べます。

### 成果物への反映

| 対象 | 内容 |
| --- | --- |
| `src/wsl/wsl-cache-reclaim` (新規) | 判定と回収のスクリプト。`LC_ALL=C` でエラーの文言を英語に固定し、EINVAL・EAGAIN を判別 |
| `src/wsl/wsl-cache-reclaim.service`、`.timer`、`.sysconfig` (新規) | 最終仕様のとおり。タイマーと設定ファイルに変更方法のコメント |
| `src/Containerfile.wsl`、`src/wsl/prepare-wsl-rootfs.sh` | 4 ファイルを `/tmp/wsl-cache-reclaim/` へ COPY し、`install` で配置してタイマーのシンボリック リンクを作成 |
| `tests/verify-wsl-cache-reclaim.sh` (新規) | 値を差し替えた 53 件の試験 |
| `.github/workflows/build-and-publish.yml` | 「Test WSL page cache reclaim」ステップを追加 (`set -euo pipefail` で実行) |
| `examples/import-wsl/README.md`、`README.md` | 「メモリーの解放」の節と、その節へのリンク |
| `AGENTS.md` | 「カスタムインストール処理」に WSL のページ キャッシュ回収の要点を追加 |

### 局所の試験と機械的検証 (WBS 4.7)

- `tests/verify-wsl-cache-reclaim.sh` (53 件) を、この WSL と、oraclelinux:8・9・10 の一時コンテナで実行し、すべて成功 (bash 4.4.20、5.1.8、5.2.26)。
- `systemd-analyze verify` は、systemd 239 (OL8)、252 (OL9)、257 (OL10) で警告なし。
- `prepare-wsl-rootfs.sh` の追加部分を oraclelinux:8 で実行し、配置先、権限、シンボリック リンク、`systemctl is-enabled` が `enabled` になることを確認。
- shellcheck: 新規の 2 スクリプトは警告なし。`prepare-wsl-rootfs.sh` の警告 2 件 (SC2129、SC2016) は今回変更していない既存行。
- ワークフローの YAML は構文解析に成功。
- textlint: リポジトリに設定がないため、preset-ja-technical-writing と preset-ja-spacing を一時設定で実行。最終仕様の 2 か所を意味を変えずに直した。リンク前後の空白はリポジトリの既存の書き方に合わせ、検討用 Markdown の回答済みの Q は改変しない。
- CI 上の実行は、ドラフト PR #29 で確認した (下記「GitHub 上の CI」)。

### 最終仕様 第 2 版の反映と局所の検証 (WBS 6.6.1〜6.6.5)

- `src/wsl/wsl-cache-reclaim`: キャッシュの量を `/sys/fs/cgroup/memory.stat` の `active_file` と `inactive_file` で測るように変更し、`--idle`・`--help` を追加。`--idle` で下限内の場合は、その旨を 1 行出力する (手で実行したときに結果が分かるようにするため)。
- `tests/verify-wsl-cache-reclaim.sh`: `/proc/meminfo` に `memory.stat` と異なる値を与えて `memory.stat` だけで判定することを確かめ、`--idle` の試験を追加 (59 件)。
- `.github/workflows/build-and-publish.yml`: 既存の「Test WSL derivative image」の内側に `set -euo pipefail` を付け、`du` の失敗だけを無視。
- `examples/import-wsl/README.md`、`src/wsl/wsl-cache-reclaim.sysconfig`、`AGENTS.md`: ディストリビューションごとの測定、`--idle` と Windows からの呼び出し方を追記。
- 試験 59 件と `systemd-analyze verify` を、oraclelinux:8・9・10 の一時コンテナで実行し、すべて成功。shellcheck は新規の 2 スクリプトで警告なし。

### インポートした状態での通しの確認 (WBS 6.6.6)

2026-12-20 19:19〜19:40 JST、公開イメージ (`oracle-linux-<版>-dev:latest`) を基に変更後の `src/Containerfile.wsl` で build した rootfs を、OL8・OL9・OL10 の順に `OL<版>-CacheTest` として一時的にインポートしました。各段の前と、キャッシュを作る間 (500 ファイルごと) に Windows の Available MBytes を確かめました。最小は 42,121 MB で、下限 (12,288 MB) に余裕 (4 GB) を足した値を下回ることはありませんでした。

| 確認項目 | OL8 (systemd 239) | OL9 (systemd 252) | OL10 (systemd 257) |
| --- | --- | --- | --- |
| 起動後の状態 | running | running | degraded (`getty@tty1.service` の失敗。今回のユニットとは無関係) |
| タイマーが有効かつ動作中で、次の実行が約 10 分後 | 合格 | 合格 | 合格 |
| `/sys/fs/cgroup` が cgroup 名前空間の root (`memory.max` あり、`0::/non-systemd`) | 合格 | 合格 | 合格 |
| 上限 1%・下限 0 でのサービス実行 (成功、ジャーナルに 1 行) | 合格 (3.40 → 0.63 GiB) | 合格 (3.34 → 0.63 GiB) | 合格 (3.44 → 0.63 GiB) |
| 既定の設定に戻して `--idle` (下限 3.14 GiB まで) | 合格 (3.36 → 3.14 GiB) | 合格 (3.30 → 3.14 GiB) | 合格 (3.41 → 3.14 GiB) |
| 既存の OracleLinux8-Dev のファイルの LRU が減らない | 合格 (29.71 → 30.67 GiB) | 合格 (32.09 → 33.10 GiB) | 合格 (34.01 → 34.97 GiB) |
| 試験用のディストリビューション、イメージ、tar の削除 | 合格 | 合格 | 合格 |

- 同じ手順の中の「CI のステップの手元実行」は、ワークフローを読む Python を `-I` で起動したため yaml モジュールを読めず、実行されませんでした。19:41〜19:50 JST に別途、3 OS の手元のイメージで「Test WSL derivative image」(`set -euo pipefail` 付き) と「Test WSL page cache reclaim」をワークフローの本文のまま実行し、すべて成功しました。流し読みでは確かめられなかった `containers.conf` の所有者の検査も、これで通っています。
- 確認の手順のログで、「cache before」を出力する awk の引用が崩れて値が出ませんでした。回収前の量は、スクリプト自身の出力 (上表) で確かめています。

### WSL 上の実測 (WBS 4.8、この機械での一例)

1 回目 (2026-12-20 19:50:55 JST、`sudo -n src/wsl/wsl-cache-reclaim` を 1 回):

| 項目 | 前 | 直後 | 60 秒後 |
| --- | --- | --- | --- |
| この cgroup のファイルの LRU (スクリプトの出力) | 24.26 GiB | 15.75 GiB (目標 15.68 GiB) | — |
| MemFree | 30.72 GiB | 39.47 GiB | 40.57 GiB |
| AnonPages | 5.42 GiB | 5.39 GiB | 2.80 GiB |
| SwapFree / memory.swap.current | 16,771,808 kB / 5,537,792 B | 変化なし | 変化なし |
| Windows の Available MBytes | 50,552 | 50,283 | 53,569 |

- 回収量は 8.58 GiB、所要時間は 2.23 秒でした。`mode=normal` (load5 2.45、閾値 1.00) です。
- スワップの使用量は増えていません。anon がスワップへ移っていないことを確かめました。
- Windows の空きは、直後には増えず、60 秒後に 3.0 GB 増えました。ただしこの間に、並行する作業の anon が 2.6 GB 減り、キャッシュも再び増えています。そのため、回収の効果を分けて読み取れません。受入条件の「Windows 全体の空きメモリーが増えること」は、まだ確認できていません。10 秒おきの時系列で確かめる 2 回目を待っています。受入条件の判断には、夜のアイドル時 (同セッションから連絡を受ける) に測る 1 回を使います。

### BL-004 の調査 (WBS 7.1)

- OL8・OL9・OL10 の公開ベースイメージ (`oraclelinux:<版>`) は、どれも `getty@tty1.service` が `getty.target.wants` で有効です。`getty@.service` には `ConditionPathExists=/dev/tty0`、`Restart=always`、`RestartSec=0` があり、起動の上限は 10 秒間に 5 回です。
- この WSL (OracleLinux8-Dev) のジャーナルでは、試験用のディストリビューションの起動・停止の各時刻 (19:21:58、19:25:30、19:30:02、19:32:56、19:37:21) に `getty@tty1.service` が終了して起動し直し、`restart counter` が 8 まで増えていました。19:21:58 には 0.1 秒の間に 4 回続きました。
- WSL は `/run/systemd/generator/` で `console-getty.service` を `/dev/null` に向けて無効化していますが、`getty@tty1.service` には手を入れていません。
- 結論: 1 つの VM の中で `/dev/tty1` が共有され、各ディストリビューションの `agetty` が取り合っています。OL10 は起動の上限に達して `failed` になったと考えられます。今回の変更の前からある事象です。

### 第 3 版の反映と通しの確認 (WBS 7.6)

- `src/wsl/prepare-wsl-rootfs.sh` に `getty@tty1.service` の mask を追加し、CI の「Test WSL derivative image」に 2 つの検査を追加しました。`examples/import-wsl/README.md` のトラブルシューティングに「起動後の状態が degraded になる」を追加し、`AGENTS.md` に 1 行追加しました。README の手順には、仕様の 2 行に加えて `sudo systemctl reset-failed` を書きました (すでに `failed` の記録が残っている環境で、`degraded` の表示を消すため)。
- oraclelinux:8・9・10 の一時コンテナで追加部分を実行し、`systemctl is-enabled getty@tty1.service` が 3 OS とも `masked` になることを確かめました。
- 2026-12-20 21:06〜21:33 JST に、3 OS をインポートした状態での確認を再び行い、失敗は 0 件でした。前回の項目に加え、手順の中で CI の 2 ステップをワークフローの本文のまま実行して成功しました (前回の手順の不具合を修正)。Windows の Available MBytes の最小は 50,498 MB でした。

| 追加した確認項目 | OL8 | OL9 | OL10 |
| --- | --- | --- | --- |
| 起動後の状態が `running` | 合格 | 合格 | 合格 (前回は degraded) |
| `systemctl --failed` が空 | 合格 | 合格 | 合格 |
| `getty@tty1.service` が `masked` | 合格 | 合格 | 合格 |
| OracleLinux8-Dev の `getty@tty1` の起動し直しが 0 回 (前回は 8 回) | 合格 | 合格 | 合格 |
- 2026-12-20 21:56 JST、ユーザーが既存の OracleLinux8-Dev (20261113 版の rootfs) で、README の 3 行 (`disable --now`、`mask`、`reset-failed`) を実行しました (c-modernization-kit 担当セッションの連絡)。このセッションで確かめたところ、`getty@tty1.service` は `masked`・`inactive`、失敗したユニットは 0 件、`systemctl is-system-running` は `running` でした。インポート済みの環境向けの手順が、実際の環境で効くことを確かめられました。

2 回目 (2026-12-20 22:35:16 JST、見張りが file LRU 24 GiB 以上を検知して 1 回実行。10 秒おきの記録の抜粋。並行する重いビルドの最中):

| 時刻 | 区間 | Windows の Available (MB) | file LRU (GiB) | MemFree (GiB) | anon (GiB) |
| --- | --- | --- | --- | --- | --- |
| 22:34:26 | 前 | 13,587 | 36.54 | 0.65 | 24.05 |
| 22:35:07 | 前 (直前) | 16,551 | 42.34 | 10.24 | 8.59 |
| 22:35:16 | 回収 | — | 44.35 → 15.77 (スクリプトの出力) | — | — |
| 22:35:18 | 後 2 秒 | 17,054 | 16.43 | 35.15 | 9.68 |
| 22:35:28 | 後 12 秒 | 19,451 | 19.05 | 37.37 | 4.68 |
| 22:35:39 | 後 23 秒 | 21,061 | 22.06 | 33.43 | 5.84 |
| 22:35:59 | 後 43 秒 | 22,039 | 27.34 | 27.25 | 6.83 |
| 22:36:30 | 後 74 秒 | 19,529 | 35.34 | 18.50 | 7.50 |
| 22:37:22 | 後 126 秒 | 15,081 | 32.90 | 2.18 | 26.20 |

- 28.67 GiB を 0.61 秒で回収しました (`mode=normal`、load5 2.84)。記録の終わり (22:40:17) のスワップの使用量は 5.66 MB (memory.swap.current)、SwapFree は 16,771,688 kB で、1 回目 (19:50) からほぼ変わっていません。22:37:27 に c-modernization-kit 担当セッションが手で 16G を回収したため、それ以降の値は使いません。
- 回収の直後、VM の MemFree は 24.9 GiB 増えましたが、Windows の Available の増加は 2 秒後に 0.5 GB、12 秒後に 2.9 GB、43 秒後に最大の 5.5 GB でした。この間に anon は 1.1 GiB 減って戻っただけで、anon の変化を差し引いても、Windows へ戻った量は VM で空いた量の 2 割ほどです。
- キャッシュは、回収後 74 秒で 35 GiB に戻りました (毎分 15 GiB 前後)。上限 (15.68 GiB) を超える状態は、回収後 20 秒ほどで再び始まっています。
- この VM では Free page reporting が有効です (`hv_balloon`、`page_reporting_order` は 5)。`.wslconfig` は `[wsl2]` だけで、`autoMemoryReclaim` などは設定されていません。
- 受入条件の「Windows 全体の空きメモリーが増えること」は、この記録では増加を確認できましたが、量は VM で空いた量より大幅に少なく、並行の作業の影響も分けきれていません。夜のアイドル時の測定で確かめます。

### GitHub 上の CI (ドラフト PR #29)

- 2026-12-20 22:24〜23:24 JST ごろ、`feature/wsl-cache-reclaim` (34aea9a) の pull_request の実行 ([50630879760](https://github.com/Hondarer/oracle-linux-container/actions/runs/50630879760)) が、`prepare-packages` と `build-and-push (8)`・`(9)`・`(10)` のすべてで成功しました。
- 3 OS とも、`set -euo pipefail` を付けた「Test WSL derivative image」(getty の検査を含む) と「Test WSL page cache reclaim」(`all wsl-cache-reclaim checks passed`) が成功しました。
- WSL rootfs の大きさ (gzip): OL8 1,861 MiB、OL9 1,953 MiB、OL10 1,929 MiB。2 GiB の上限の検査は通っています。今回追加したファイルは数 KB で、OL9 の余裕 (約 95 MiB) は今回の変更によるものではありません。
- pull_request の実行のため、イメージの push と release asset の upload は行われていません。

3 回目 (2026-12-21 02:01〜02:14 JST、アイドル時。受入条件の判断に使う測定):

- 条件: 00:05 から VM の load5 は 0.3 未満でした。c-modernization-kit 担当セッションは WSL での作業と手での回収を控えました。WSL の外で、Hyper-V の検証機 (動的メモリー 2〜16 GB) がビルドを動かしていました。ただし、回収前 2 分の Windows の Available の揺れは ±50 MB 以内でした。
- 手順: `~/.local/share/containers` の 1 MiB 以上のファイルを読むだけでキャッシュを作りました (02:01:40〜02:01:59)。2 分待ってから `sudo -n src/wsl/wsl-cache-reclaim --idle` を 1 回実行し、その後 10 分、5 秒おきに記録しました。

| 時刻 | 区間 | Windows の Available (MB) | file LRU (GiB) | MemFree (GiB) | anon (GiB) |
| --- | --- | --- | --- | --- | --- |
| 02:01:33 | キャッシュを作る前 | 74,385 | 1.74 | 55.70 | 2.95 |
| 02:04:00 | 回収の直前 | 61,323 | 14.84 | 42.57 | 2.95 |
| 02:04:07 | 回収 | — | 14.84 → 3.14 (スクリプトの出力) | — | — |
| 02:04:14 | 後 7 秒 | 61,773 | 3.15 | 54.31 | 2.96 |
| 02:04:20 | 後 13 秒 | 70,785 | 3.16 | 54.33 | 2.96 |
| 02:04:52 | 後 45 秒 | 72,616 | 3.16 | 54.36 | 2.95 |
| 02:14:06 | 後 10 分 | 72,726 | 3.16 | 54.37 | 2.95 |

- 11.70 GiB を 0.79 秒で回収しました (`mode=manual`)。スワップの使用量は 5.64 MB で、変わっていません。
- キャッシュを作ると、Windows の Available は 13,062 MB (12.76 GiB) 減りました。file LRU の増加は 13.10 GiB で、ほぼ同じ量です。
- 回収すると、Windows の Available は 13 秒後に 9,462 MB、45 秒後に 11,293 MB (11.03 GiB) 増え、その後は変わりませんでした。回収した量の約 94% が、1 分以内に Windows へ戻っています。
- 結論 (この機械での一例): 回収で空いたメモリーは、並行の作業がなければ 1 分以内に Windows へ戻ります。2 回目に戻った量が少なかったのは、戻る前に、ビルドがキャッシュとして再び使ったためと考えられます (BL-005)。
- 受入条件の「上限の超過分だけファイルの LRU が減り、スワップの使用量が増えず、Windows 全体の空きメモリーが増えること」は、1 回目・2 回目 (`mode=normal`、目標どおり減少、スワップ増加なし) と、この 3 回目 (Windows の空きの増加) で満たしました。

### 負荷の記録 (WBS 1.4.2、この機械での一例)

2026-12-20 17:58〜2026-12-21 01:57 JST、1 分おきに 480 回記録しました (72 コア。強い解放の閾値は min(72×0.1, 1.0) = 1.0)。

| 時間帯 | load5 の平均 (最小〜最大) | load5 < 1.0 の分数 |
| --- | --- | --- |
| 18 時台 | 9.92 (6.38〜12.58) | 0 / 60 |
| 19 時台 | 3.51 (1.80〜6.22) | 0 / 60 |
| 20 時台 | 1.47 (0.57〜2.10) | 11 / 60 |
| 21 時台 | 1.32 (0.25〜2.34) | 14 / 60 |
| 22 時台 | 3.44 (0.15〜8.36) | 17 / 60 |
| 23 時台 | 6.46 (2.18〜8.34) | 0 / 60 |
| 0 時台 | 0.37 (0.11〜1.87) | 55 / 60 |
| 1 時台 | 0.17 (0.10〜0.28) | 58 / 58 |

- 20 分以上続いた静かな時間は、21:49〜22:16 (27 分) と、00:05〜01:57 (112 分以上) の 2 回でした。いずれも、タイマーの 2 回の確認で強い解放が起きる長さです。
- PSI の cpu some (60 秒) は、最大でも 0.59% でした。多コアの機械では負荷の判定に使えないことを、改めて確かめました (LADR-004)。

### 第 4 版の反映と局所の検証 (WBS 8.6.1〜8.6.4)

- `src/wsl/wsl-cache-reclaim`: `IDLE_CHECKS` を `IDLE_QUIET_MINUTES` (既定 20) に置き換えました。状態ファイルには、静かになった時刻 (`/proc/uptime` の秒数、なければ `-`) と強い解放済みかを保持します。
- `src/wsl/wsl-cache-reclaim.timer`: `OnBootSec=1min`、`OnUnitActiveSec=1min`、`AccuracySec=5s`。設定ファイルのコメント、README、`AGENTS.md` も合わせて更新しました。
- `tests/verify-wsl-cache-reclaim.sh`: `/proc/uptime` を差し替えて時刻を進め、次を確かめる試験に改めました (71 件)。
    - 18 分 59 秒では強い解放をしないこと、20 分ではすること
    - 作業中を挟むと数え直しになること
    - 10 分おき・10 秒おきのどちらでも 20 分で判定すること
    - `/proc/uptime` が読めない場合
    - `IDLE_QUIET_MINUTES` の範囲
- 試験が判定の誤りを見つけられることを、スクリプトをわざと変えて確かめました。既定を 19 分にする、時間を 60 秒多く数える、作業中で数え直さない、のいずれでも試験が失敗しました。
- oraclelinux:8・9・10 の一時コンテナで、試験と `systemd-analyze verify` がすべて成功しました。shellcheck は警告なしです。
- GitHub 上の CI: PR #29 の 2 回目の実行 ([50685357793](https://github.com/Hondarer/oracle-linux-container/actions/runs/50685357793)、14733b7) が、3 OS ともすべてのジョブで成功しました (`all wsl-cache-reclaim checks passed`)。rootfs の大きさは 1 回目とほぼ同じです (OL8 1,861 MiB、OL9 1,953 MiB、OL10 1,929 MiB)。

### 第 4 版のインポートでの通しの確認 (WBS 8.6.5)

- 3 回目 (2026-12-21 06:58〜07:21 JST): 足した確認 (タイマーが 1 分おきに動くこと) が 3 OS とも失敗しました。待つ時間を `/proc/uptime` で測っていたためです。この値は VM 全体の起動からの秒数 (約 70,700 秒) なので、手順は待たずに回数を数えていました。手順の誤りであり、製品の側の問題ではありません。`list-timers` の次の実行は 3 OS とも起動の約 1 分後で、ほかの 54 項目は合格でした。WSL の systemd はコンテナとして動くため、`OnBootSec=` は systemd の起動から数えられます。
- 4 回目 (2026-12-21 07:21〜08:16 JST): 3 OS とも失敗は 0 件でした (57 項目)。
    - タイマーの確認: 直した待ち方も、引用の誤りで経過時間を 0 と読み、上限の 10 分 20 秒待ってから数えました。その間のサービスの起動は 3 OS とも 9 回で、1 分おきに動いていることの確認になっています。手順の表示 (`since systemd start 0s`) は正しくありません。
    - そのほか: 起動後の状態 `running`、失敗したユニットなし、`getty@tty1` が `masked`、タイマーが有効、cgroup の範囲、サービスの回収とジャーナル、`--idle`、OracleLinux8-Dev のキャッシュが減らないこと、その `getty@tty1` が起動し直さないこと、後片付け。いずれも 3 OS で合格しました。
    - Windows の Available の最小は 31,370 MB でした。

### 回帰の最中の追従の実測 (WBS 8.6.6)

c-modernization-kit 担当セッションが WSL (OracleLinux8-Dev) で porter 全体の回帰 (ビルド済みのため差分だけの make と、make test) を流す間に測りました。2026-12-21 09:55:00〜10:55:02 JST の 60 分です。値はこの機械 (72 コア、MemTotal 約 62.7 GiB) での一例です。

- 方法: ユニットは入れず、リポジトリの `src/wsl/wsl-cache-reclaim` を `sudo -n` で 1 分おきに手で実行しました。Windows の Available、ファイルの LRU (`memory.stat` の `active_file` + `inactive_file`)、MemFree、AnonPages、load1 を 10 秒おきに記録しました。Windows の Available が 16,384 MB を下回ったら回収を止める条件にしましたが、該当はありませんでした。同セッションは手での回収をしていません。
- 実行: 60 回とも終了コード 0 でした。回収したのは 36 回で、ほかの 24 回は上限からの超過が 64 MiB 未満のため、何もせず出力もありませんでした。回収はすべて `mode=normal` (load5 は 2.1〜2.3、閾値 1.00) で、上限は 15.68 GiB でした。
- 1 回目 (09:55:05): 42.61 GiB → 15.69 GiB (26.93 GiB を 3.26 秒で回収)。42.61 GiB は測定の開始までに溜まった分で、1 分おきの確認の間に増えた量ではありません。Windows の Available は 36,291 MB (09:55:02) から、27 秒後に 48,430 MB、38 秒後に 55,026 MB へ増えました (+18,735 MB)。
- 2 回目以降の各確認の直前のファイルの LRU: 最大 18.24 GiB (09:56:02)、上限からの増え方は毎分最大 2.55 GiB、平均 0.63 GiB でした。10:00 以降の Windows の Available は 55,790〜57,977 MB の範囲でした。
- スワップ: memory.swap.current は 27,119,616 バイト (開始) から 26,951,680 バイト (終了) で、増えていません。終了時の SwapFree は 16,750,896 kB でした。
- 負荷: load1 は最大 2.71 でした。今回の回帰はテストが中心で、2026-12-20 22:35 の重いビルド (キャッシュが毎分約 15 GiB で戻った) ほどのファイルの読み書きはありませんでした。
- 受入条件との照合: 各確認の直前のファイルの LRU の最大は 42.60 GiB (開始時) で、44.35 GiB より小さく、2 回目以降は 18.24 GiB です。ただし、受入条件が想定した重いビルドの負荷は再現していません。ユーザーに尋ね、この結果で受け入れるとの回答を受けました (2026-12-21 12:00)。
- 記録: `/tmp/claude-1000/s/125628126245/scratchpad/measure/result3.txt` (一時領域)。

### 受入条件への適合確認 (WBS 4.9)

| 受入条件 | 結果 | 根拠 |
| --- | --- | --- |
| CI の検査が 3 OS で成功し、「Test WSL derivative image」も `set -euo pipefail` で成功する | 適合 | PR #29 の実行 50630879760 (34aea9a) と 50685357793 (14733b7) が 3 OS とも成功 |
| 上限の超過分だけファイルの LRU が減り、スワップが増えず、Windows の空きメモリーが増える | 適合 | 2026-12-20〜21 の 3 回の実測と、回帰の最中の実測 (スワップは増えず、1 回目の回収で Windows の Available が +18,735 MB) |
| 重いビルドの最中の追従で、各確認の直前のファイルの LRU の最大値が 44.35 GiB より小さい | 適合 (条件付き) | 最大 42.60 GiB (開始時)、2 回目以降 18.24 GiB。負荷は軽く、重いビルドは再現していないが、ユーザーの判断でこの結果で受け入れ |
| インポートした状態での通しの確認が 3 OS とも項目を満たし、後片付けが済んでいる | 適合 | 4 回目の確認で 3 OS とも失敗 0 件 (57 項目)。試験用のディストリビューション、イメージ、tar は残っていない |
| `examples/import-wsl/README.md` と `README.md` に案内がある | 適合 | 「メモリーの解放」の節と、「起動後の状態が degraded になる」の節。`README.md` から `#メモリーの解放` へのリンク |
