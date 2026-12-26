<!--
生成元: agree-before-implement スキル
文書種別: overview
最終更新日時: 2026-12-06 13:34:40 JST
最終更新エージェント: codex
稼働 OS: Linux (WSL)
関連文書: 261206-component-update-overview.md、261206-component-update-discussion.md、261206-component-update-lightadr.md、261206-component-update-design.md（未作成または削除の場合あり）
再開手順: スキルと最新の discussion を読み、overview の CURRENT を確認してください。
-->

# 261206 コンポーネント更新 全体管理

## 案件の識別

検討 ID: 261206-component-update  
検討用 Markdown の版: 1  
状態: 完了

## 作業 WBS と進捗管理

- ✅ Windows 版の仕様・一覧と Linux 版の導入定義を照合し、[Q-001](261206-component-update-discussion.md#q-001-調査対象の範囲) を作成
- ✅ [Q-001](261206-component-update-discussion.md#q-001-調査対象の範囲) の回答受付（A）
- ✅ 回答を検証し、簡易 ADR に記録。残懸念の解消を確認（第 1 ゲート）
- ✅ design.md に対象範囲、比較元、判定基準、表の構成、受入条件を記載
- ✅ 最終仕様第 1 版の承認受付（第 2 ゲート）
- ✅ 対象を棚卸しし、各配布元の安定版・Linux 配布物と OS ごとの条件を照合
- ✅ targets.md を作成し、元定義との対応、件数、未判定の理由を確認
- ✅ 残課題を backlog に整理
- ✅ 成果物の承認受領（第 3 ゲート完了）

## 対象と参照資料

基準コミットは `9c3c979` です。[Dockerfile](../../../src/Dockerfile)、[Git](../../../src/install-git.sh)、[Go](../../../src/install-go.sh)、[CI の期待値](../../../.github/workflows/build-and-publish.yml)、[リポジトリ規約](../../../AGENTS.md) を参照します。Windows 側の参照資料は `/mnt/d/Users/tetsuo/Local/repos/devbin-win/docs/prompts/current/261205-component-update-*.md` の 5 文書です。

第 1 ゲート前の作業文書は overview、discussion、lightadr です。

## 観点別の確認

| 観点 | 判断材料 |
| --- | --- |
| 目的 | OL8・OL9・OL10 の更新を適用前に判断する資料を作成します。 |
| 範囲 | [Q-001](261206-component-update-discussion.md#q-001-調査対象の範囲) で A を確認しました。直接指定を対象にし、dnf グループはグループ単位とします。 |
| 比較元 | 版固定、系列指定、下限指定、未固定を区別します。 |
| 配布条件 | Node.js 24 は OL8/9 が dnf モジュール、OL10 が NodeSource です。doxybook2 は OS ごとに異なる配布ファイルを取得します。 |
| 例外 | Doxygen 1.18.0 の回帰制約を考慮します。現行系列と上位安定系列を調査時点の一次資料で確認します。 |
| 表の構成案 | 冒頭に OS 別の件数を掲載します。候補と条件が同じものは共通表に一度記載し、違いがあるものは OL8・OL9・OL10 の列で横に比較します。 |
| 受入条件案 | 対象定義との対応、各 OS の判定、根拠 URL、確認日を追え、「更新なし」「確認不能」「対象外」を識別できます。 |

## 質問一覧

[Q-001](261206-component-update-discussion.md#q-001-調査対象の範囲) 調査対象の範囲（解決済み、A、LADR-002）

## 対象成果物と合意版

承認済みの成果物は `261206-component-update-targets.md` です。検討用 Markdown の合意版は第 1 版、最終仕様は第 1 版を承認済みです。

## 経緯

2026-12-06 に参照資料を確認し、初回の質問票を作成しました。

2026-12-06 13:10 JST、回答 A を確認し、第 1 ゲートを通過しました。

2026-12-06 13:14 JST、ユーザーが第 1 版を承認しました。RPM、npm・PyPI、個別配布物の照合を分担し、主管が定義・出典・集計をレビューします。

2026-12-06 13:34:40 JST、ユーザーの「承認」を受領し、調査を完了しました。

## 反映と検証の記録

[調査一覧](261206-component-update-targets.md) を作成しました。RPM の直接指定名を別途抽出した集合と照合し、OL8 は 128 件、OL9 は 122 件、OL10 は 120 件で一致しました。npm 14 件と Python 14 件は元定義の行に突き合わせました。個別配布物は OL8 のみの flex を含め 20 件です。公開版と OS 別の判定をレビューし、実機確認は [残課題一覧](261206-component-update-backlog.md) に記録しました。

