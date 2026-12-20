<!--
生成元: agree-before-implement スキル
文書種別: 残課題一覧 (backlog)
最終更新日時: 2026-12-20 21:33:23 JST
最終更新エージェント: claude code / セッション ID: session_01KJc53UCQpGbZaTRosxSUBr
稼働 OS: Linux (WSL)
上流文書: 261220-wsl-cache-reclaim-overview.md、261220-wsl-cache-reclaim-design.md、261220-wsl-cache-reclaim-discussion.md、261220-wsl-cache-reclaim-lightadr.md (削除あり)
下流文書: (この残課題一覧を対策する継続作業の生成物パスを追記。未作成・削除あり)
再開手順: 作業前に agree-before-implement スキル (SKILL.md) を読み込んでください (このリポジトリにはないため、環境内のパス、たとえば ~/c-modernization-kit/.claude/skills/agree-before-implement/ から探索してください)。「整理状態」が「随時追記中」なら第 3 ゲート前に整理します。残課題を対策する場合は新規案件として開始し、このファイルは削除せず継続作業の進行に合わせて随時更新します。
-->

# 261220 WSL ページ キャッシュ解放 残課題一覧

## 案件の識別

案件名: WSL ページ キャッシュ解放  
作成日: 2026-12-20  
整理状態: 随時追記中

## 残課題一覧

| 課題 ID | 題名 | 区分 | 優先度 / 影響度 | 状態 |
| --- | --- | --- | --- | --- |
| BL-001 | CI の WSL 派生イメージの検査が途中の失敗を見逃す | 作業中摘出 | 中 | 対応済み (手元で CI のステップを実行して確認。GitHub 上の CI はプッシュ後) |
| BL-002 | 新しい rootfs をインポートした状態での通しの確認 | 検討時見送り | 中 | 対応済み (3 OS で確認) |
| BL-003 | 手動で強い解放を求める手段がない | 作業中摘出 | 低 | 対応済み (`--idle`) |
| BL-004 | OL10 の WSL で getty@tty1.service が失敗し、systemd が degraded になる | 作業中摘出 | 低 | 対応済み (getty@tty1 を mask。3 OS で確認) |

## BL-001 CI の WSL 派生イメージの検査が途中の失敗を見逃す

- 現状: `.github/workflows/build-and-publish.yml` の「Test WSL derivative image」は、`podman run ... bash -lc '...'` の内側に `set -e` がなく、途中の `test` が失敗してもステップは成功します (最後のコマンドの終了コードだけが反映されます)。
- 摘出契機: WBS 4.4 で検査を追加する際に発見しました。今回の検査は別ステップ (`set -euo pipefail`) に置いたため影響を受けません。

## BL-002 新しい rootfs をインポートした状態での通しの確認

- 現状: WSL 上の実測は、スクリプトの直接実行だけです。CI が作った新しい rootfs を `wsl --import` し、タイマーが起動後に動くこと、ジャーナルの記録、強い解放までの通しの動作は確かめていません。
- 摘出契機: 最終仕様で WSL 上の実測の範囲を決めた際に見送りました (rootfs の作成に CI が必要なため)。

## BL-003 手動で強い解放を求める手段がない

- 現状: `sudo /usr/local/sbin/wsl-cache-reclaim` を手で実行すると、負荷が高い間は平常時の上限 (25%) までしか回収しません。Windows 側で重い処理を始める前など、利用者がすぐに大きく返したい場合は、従来どおり `drop_caches` を使うしかありません。
- 摘出契機: 2026-12-20、c-modernization-kit 担当セッションから、Windows 側のテストがメモリー不足で打ち切られ、手動で drop_caches を実行したとの報告を受けて気付きました。

## BL-004 OL10 の WSL で getty@tty1.service が失敗し、systemd が degraded になる

- 現状: 2026-12-20、OL10 の WSL 用 rootfs (公開イメージ `oracle-linux-10-dev:latest` を基に build) をインポートすると、`systemctl is-system-running` が `degraded` になり、`systemctl --failed` に `getty@tty1.service` が表示されました。OL8・OL9 は `running` でした。調査の結果、1 つの VM の中で共有される `/dev/tty1` を、各ディストリビューションの `getty@tty1.service` が取り合うことが原因でした。今回のユニットとは無関係で、今回の変更の前からある事象です。
- 摘出契機: WBS 6.6.6 の通しの確認で発見しました。
