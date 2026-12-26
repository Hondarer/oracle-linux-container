<!--
生成元: agree-before-implement スキル
文書種別: discussion
最終更新日時: 2026-12-06 13:10:36 JST
最終更新エージェント: codex
稼働 OS: Linux (WSL)
関連文書: 261206-component-update-overview.md、261206-component-update-discussion.md、261206-component-update-lightadr.md、261206-component-update-design.md（未作成または削除の場合あり）
再開手順: スキルと最新の discussion を読み、overview の CURRENT を確認してください。
-->

# 261206 コンポーネント更新 検討

## 明確化のための確認項目

### Q-001 調査対象の範囲

**Status**　解決済み

**Question**

各 OS で、どのパッケージまで更新候補を調べますか。

**Context**

Windows 版には 64 件の定義があります。このリポジトリでは、Git のように版を固定したツール、Node.js 24 のように系列を選ぶランタイム、pytest のように版を指定せず直接導入するツールが混在します。さらに dnf のグループやベースイメージからもパッケージが入ります。[Dockerfile](../../../src/Dockerfile)

**Answer**（単一選択）

- [x] A（推奨）Dockerfile と導入スクリプトで直接指定したものを対象とする。版指定のない RPM・npm・pip、ビルド時だけ使うツールも含める。dnf グループはグループ単位で扱う。
- [ ] B 版・系列・下限・配布ファイルを明示的に選んでいるものに絞る。
- [ ] C A に加えて、ベースイメージ、dnf グループの構成 RPM、推移的依存を含む各イメージの全導入パッケージを調べる。
- [ ] D その他（希望する範囲を記入）
- [ ] X 意図不明（再提示を希望）

その他の回答 / 補足：

**Recommendation**

A を推奨します。Windows 版の「リポジトリで選んだ各定義」に最も近く、3 OS でパッケージ名や取得元が異なる項目も拾えます。版指定のない項目は「未固定」と記し、導入版の根拠がない場合は更新有無を未判定とします。

