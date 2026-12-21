<!--
生成元: agree-before-implement スキル
文書種別: 簡易 ADR (lightadr)
最終更新日時: 2026-12-21 12:00:31 JST
最終更新エージェント: claude code / セッション ID: session_01KJc53UCQpGbZaTRosxSUBr
稼働 OS: Linux (WSL)
上流文書: 261220-wsl-cache-reclaim-overview.md、261220-wsl-cache-reclaim-discussion.md (削除あり)
再開手順: 作業前に agree-before-implement スキル (SKILL.md) を読み込んでください (このリポジトリにはないため、環境内のパス、たとえば ~/c-modernization-kit/.claude/skills/agree-before-implement/ から探索してください)。上流の overview.md がある場合はそこから進行位置を確認し、なければ単体の決定事項の記録として扱います。
-->

# 261220 WSL ページ キャッシュ解放 簡易 ADR

この文書は、検討で得られた事実、ユーザーの選択とコメント、および現時点で有効な決定事項をまとめた簡易 ADR (Architectural Decision Record) です。

## 決定事項一覧

| 決定 ID | 題名 | 最終更新日 | 源泉 |
| --- | --- | --- | --- |
| [LADR-001](#ladr-001-環境の大きさに依存しない既定値) | 環境の大きさに依存しない既定値 | 2026-12-20 | ユーザーの指示 (c-modernization-kit 担当セッション経由) |
| [LADR-002](#ladr-002-rootfs-への組み込みと既定の有効状態) | rootfs への組み込みと既定の有効状態 | 2026-12-20 | [Q-001](261220-wsl-cache-reclaim-discussion.md#q-001-対策を組み込む場所)、[Q-007](261220-wsl-cache-reclaim-discussion.md#q-007-既定で有効にするか) |
| [LADR-003](#ladr-003-平常時の弱い解放) | 平常時の弱い解放 | 2026-12-20 | [Q-002](261220-wsl-cache-reclaim-discussion.md#q-002-キャッシュを解放する方式)、[Q-003](261220-wsl-cache-reclaim-discussion.md#q-003-スワップへの追い出しの扱い)、[Q-004](261220-wsl-cache-reclaim-discussion.md#q-004-memoryreclaim-がない環境での動作)、[Q-005](261220-wsl-cache-reclaim-discussion.md#q-005-キャッシュの上限の決め方)、[Q-006](261220-wsl-cache-reclaim-discussion.md#q-006-回収を行う間隔)、[Q-022](261220-wsl-cache-reclaim-discussion.md#q-022-キャッシュの量を測る範囲) |
| [LADR-004](#ladr-004-一段落したときの強い解放) | 一段落したときの強い解放 | 2026-12-20 | [Q-011](261220-wsl-cache-reclaim-discussion.md#q-011-負荷が一段落したときの強い解放)、[Q-012](261220-wsl-cache-reclaim-discussion.md#q-012-負荷の判定に使う指標)、[Q-013](261220-wsl-cache-reclaim-discussion.md#q-013-一段落と判定する条件)、[Q-014](261220-wsl-cache-reclaim-discussion.md#q-014-強い解放の中身)、[Q-015](261220-wsl-cache-reclaim-discussion.md#q-015-強い解放を繰り返さない条件)、[Q-016](261220-wsl-cache-reclaim-discussion.md#q-016-一段落と判定する閾値) |
| [LADR-005](#ladr-005-設定の変更方法) | 設定の変更方法 | 2026-12-20 | [Q-008](261220-wsl-cache-reclaim-discussion.md#q-008-設定を変更する方法)、[Q-017](261220-wsl-cache-reclaim-discussion.md#q-017-設定ファイルで変更できる値の範囲)、[Q-018](261220-wsl-cache-reclaim-discussion.md#q-018-ユニットと設定ファイルの名前) |
| [LADR-006](#ladr-006-vm-のメモリー上限の案内) | VM のメモリー上限の案内 | 2026-12-20 | [Q-009](261220-wsl-cache-reclaim-discussion.md#q-009-vm-のメモリー上限の案内) |
| [LADR-007](#ladr-007-効果と安全性の確かめ方) | 効果と安全性の確かめ方 | 2026-12-20 | [Q-010](261220-wsl-cache-reclaim-discussion.md#q-010-効果と安全性の確かめ方)、[Q-019](261220-wsl-cache-reclaim-discussion.md#q-019-ci-の-wsl-派生イメージの検査の直し方)、[Q-020](261220-wsl-cache-reclaim-discussion.md#q-020-インポートした状態での通しの確認の方法)、[Q-021](261220-wsl-cache-reclaim-discussion.md#q-021-通しの確認の対象-os) |
| [LADR-008](#ladr-008-手で強い解放を求める手段) | 手で強い解放を求める手段 | 2026-12-20 | [Q-023](261220-wsl-cache-reclaim-discussion.md#q-023-手で強い解放を求める手段) |
| [LADR-009](#ladr-009-wsl-での-gettytty1-の停止) | WSL での getty@tty1 の停止 | 2026-12-20 | [Q-024](261220-wsl-cache-reclaim-discussion.md#q-024-gettytty1-の取り合いの直し方)、[Q-025](261220-wsl-cache-reclaim-discussion.md#q-025-既存のディストリビューションへの案内)、[Q-026](261220-wsl-cache-reclaim-discussion.md#q-026-getty-の対処の確かめ方) |
| [LADR-010](#ladr-010-重いビルド中の追従) | 重いビルド中の追従 | 2026-12-21 | [Q-027](261220-wsl-cache-reclaim-discussion.md#q-027-重いビルド中の追従)、[Q-028](261220-wsl-cache-reclaim-discussion.md#q-028-ジャーナルへの記録の量)、[Q-029](261220-wsl-cache-reclaim-discussion.md#q-029-追従の変更の確かめ方) |

## LADR-001 環境の大きさに依存しない既定値

決定者: ユーザー (c-modernization-kit 担当セッション経由の発言)  
最終更新日: 2026-12-20

### 背景と課題

検討と実測は、72 コア、VM 62.7 GiB の WSL で行っています。ここで測った値を既定値の根拠にすると、利用者の多くの環境で意図どおりに動かないおそれがあります。

### 得られた事実

- ユーザーの発言 (原文): 「WSLが動作する環境はまちまちであり、この環境は豪勢だが、8コアや4コアもありうるので、あくまでも例とすること。」(2026-12-20、c-modernization-kit 担当セッションが転送)
- 検討に使っている WSL は nproc 72、MemTotal 62.7 GiB、Swap 16 GiB です (2026-12-20 17:46 JST、overview の参照資料)。

### 決定

この機械で測った値と、その値から計算した例は、一例として扱います。閾値や既定値の根拠にはしません。4 コアや 8 コアの環境、小さい VM でも意図どおりに動くことを、案件の前提とします。閾値や既定値をどう決めるか (コア数やメモリー量に比例させるかなど) は、各 Q の回答で決めます。

### 経緯

| 日時 (JST) | 源泉 | ユーザーの選択 | ユーザーのコメント | 決定への反映 |
| --- | --- | --- | --- | --- |
| 2026-12-20 17:51 | ユーザーの指示 (c-modernization-kit 担当セッション経由) | なし (指示) | 環境はまちまちで、4 コアや 8 コアもありうる。この環境の値はあくまで例とする | 新規に決定 |

## LADR-002 rootfs への組み込みと既定の有効状態

決定者: Tetsuo Honda  
最終更新日: 2026-12-20

### 背景と課題

WSL で積み上がるページ キャッシュへの対策を、どこに置き、インポート直後に動かすかを決める必要がありました。

### 得られた事実

- ユーザーが [Q-001](261220-wsl-cache-reclaim-discussion.md#q-001-対策を組み込む場所) で A、[Q-007](261220-wsl-cache-reclaim-discussion.md#q-007-既定で有効にするか) で A を選びました (補足なし)。
- WSL 用 rootfs は、OL8・OL9・OL10 で共通の `src/wsl/prepare-wsl-rootfs.sh` から作ります。このスクリプトは rootless Podman のユーザー ユニットと `/etc/wsl.conf` (`systemd=true`) を設定しています (基準コミット `9c3c979`)。

### 決定

WSL 用 rootfs (`src/wsl/prepare-wsl-rootfs.sh`) に、定期的にキャッシュを解放する systemd のタイマーとサービスを組み込みます。インポート直後から有効にしておき、止め方を README に書きます。`.wslconfig` は変更しません。

### 経緯

| 日時 (JST) | 源泉 | ユーザーの選択 | ユーザーのコメント | 決定への反映 |
| --- | --- | --- | --- | --- |
| 2026-12-20 17:56 | [Q-001](261220-wsl-cache-reclaim-discussion.md#q-001-対策を組み込む場所) | A: rootfs に systemd のタイマーとサービスを組み込む | なし | 新規に決定 |
| 2026-12-20 17:56 | [Q-007](261220-wsl-cache-reclaim-discussion.md#q-007-既定で有効にするか) | A: 有効にしておき、止め方を README に記載する | なし | 新規に決定 |

## LADR-003 平常時の弱い解放

決定者: Tetsuo Honda  
最終更新日: 2026-12-20

### 背景と課題

作業中のキャッシュをなるべく残しながら、Windows から見た WSL の使用メモリーを抑える方法を決める必要がありました。

### 得られた事実

- ユーザーが [Q-002](261220-wsl-cache-reclaim-discussion.md#q-002-キャッシュを解放する方式)、[Q-003](261220-wsl-cache-reclaim-discussion.md#q-003-スワップへの追い出しの扱い)、[Q-004](261220-wsl-cache-reclaim-discussion.md#q-004-memoryreclaim-がない環境での動作)、[Q-005](261220-wsl-cache-reclaim-discussion.md#q-005-キャッシュの上限の決め方)、[Q-006](261220-wsl-cache-reclaim-discussion.md#q-006-回収を行う間隔) でいずれも A を選びました (補足なし)。
- この WSL (カーネル 6.18.58.1-microsoft-standard-WSL2) で、`echo 2G > /sys/fs/cgroup/memory.reclaim` は 0.67 秒で成功し、Cached が 26.1 GB から 24.1 GB に減りました。`echo "1M swappiness=0" > /sys/fs/cgroup/memory.reclaim` も成功しました (2026-12-20、c-modernization-kit 担当セッションの測定)。
- この WSL (OL8 の rootfs v20261113.0.1、`/etc/wsl-release`) の `/sys/fs/cgroup` は、root cgroup にはない `memory.max` や `init.scope` を持ち、プロセスの cgroup は `0::/non-systemd` です。つまり、このディストリビューションの cgroup 名前空間の root です (2026-12-20 に確認)。
- ユーザーが [Q-022](261220-wsl-cache-reclaim-discussion.md#q-022-キャッシュの量を測る範囲) で A を選び、「現在の環境は、OL8のイメージをもとにしている。 /etc/wsl-release 参照。」と補足しました。

### 決定

(確認の間隔は [LADR-010](#ladr-010-重いビルド中の追従) で 1 分に置き換えました。) 10 分おきに、このディストリビューションの cgroup のページ キャッシュの量 (`/sys/fs/cgroup/memory.stat` の `active_file` と `inactive_file` の和) を確かめ、MemTotal の 25% を超えた分を、cgroup v2 の `memory.reclaim` に `swappiness=0` を付けて回収します。`drop_caches` は使いません。カーネルが `swappiness=` 引数を受け付けない場合は、回収せずに記録を残します。`memory.reclaim` がない場合は、何もせずに終了し、ジャーナルに理由を 1 行記録します。

### 経緯

| 日時 (JST) | 源泉 | ユーザーの選択 | ユーザーのコメント | 決定への反映 |
| --- | --- | --- | --- | --- |
| 2026-12-20 17:56 | [Q-002](261220-wsl-cache-reclaim-discussion.md#q-002-キャッシュを解放する方式) | A: memory.reclaim で上限の超過分だけを回収する | なし | 新規に決定 |
| 2026-12-20 17:56 | [Q-003](261220-wsl-cache-reclaim-discussion.md#q-003-スワップへの追い出しの扱い) | A: swappiness=0 を指定し、受け付けなければ回収せず記録する | なし | 新規に決定 |
| 2026-12-20 17:56 | [Q-004](261220-wsl-cache-reclaim-discussion.md#q-004-memoryreclaim-がない環境での動作) | A: 何もせず終了し、ジャーナルに 1 行記録する | なし | 新規に決定 |
| 2026-12-20 17:56 | [Q-005](261220-wsl-cache-reclaim-discussion.md#q-005-キャッシュの上限の決め方) | A: MemTotal に対する割合 (既定 25%) | なし | 新規に決定 |
| 2026-12-20 17:56 | [Q-006](261220-wsl-cache-reclaim-discussion.md#q-006-回収を行う間隔) | A: 10 分 | なし | 新規に決定 |
| 2026-12-20 19:11 | [Q-022](261220-wsl-cache-reclaim-discussion.md#q-022-キャッシュの量を測る範囲) | A: このディストリビューションの cgroup の memory.stat で測る | 現在の環境は、OL8 のイメージをもとにしている。/etc/wsl-release 参照 | 決定を補足 |

## LADR-004 一段落したときの強い解放

決定者: Tetsuo Honda  
最終更新日: 2026-12-20

### 背景と課題

作業が止まっている間は作業中のキャッシュを捨てる損が小さいため、平常時より強く解放する段を設けるか、またその条件を決める必要がありました。

### 得られた事実

- ユーザーの発言 (c-modernization-kit 担当セッション経由、2026-12-20): 「WSLの話は、sarなどを利用して、負荷が一段落したときは強い解放を促すとよさそうだ。」
- ユーザーが [Q-011](261220-wsl-cache-reclaim-discussion.md#q-011-負荷が一段落したときの強い解放)、[Q-012](261220-wsl-cache-reclaim-discussion.md#q-012-負荷の判定に使う指標)、[Q-013](261220-wsl-cache-reclaim-discussion.md#q-013-一段落と判定する条件)、[Q-014](261220-wsl-cache-reclaim-discussion.md#q-014-強い解放の中身)、[Q-015](261220-wsl-cache-reclaim-discussion.md#q-015-強い解放を繰り返さない条件) でいずれも A を選びました (補足なし)。
- ユーザーが [Q-016](261220-wsl-cache-reclaim-discussion.md#q-016-一段落と判定する閾値) で A を選びました (補足なし)。
- 閾値の値は、[Q-012](261220-wsl-cache-reclaim-discussion.md#q-012-負荷の判定に使う指標) と [Q-013](261220-wsl-cache-reclaim-discussion.md#q-013-一段落と判定する条件) では例として示しただけでした。

### 決定

平常時の弱い解放に加えて、一段落したときに強い解放をします。一段落の判定には、load average の 5 分平均を CPU 数で割った値を使います。閾値未満の確認が 2 回続いたら一段落と判定し (この判定は [LADR-010](#ladr-010-重いビルド中の追従) で、静かな状態が 20 分続くことに置き換えました)、MemTotal の 5% (下限) を超える分を `memory.reclaim` で回収します。スワップと古いカーネルの扱いは LADR-003 と同じです。強い解放の後は、指標が閾値以上になったことを一度確かめるまで、次の強い解放をしません。閾値は、CPU 数 × 0.1 と 1.0 の小さいほうです (既定値)。

### 経緯

| 日時 (JST) | 源泉 | ユーザーの選択 | ユーザーのコメント | 決定への反映 |
| --- | --- | --- | --- | --- |
| 2026-12-20 17:56 | [Q-011](261220-wsl-cache-reclaim-discussion.md#q-011-負荷が一段落したときの強い解放) | A: 弱い解放と強い解放を併用する | なし | 新規に決定 |
| 2026-12-20 17:56 | [Q-012](261220-wsl-cache-reclaim-discussion.md#q-012-負荷の判定に使う指標) | A: load average の 5 分平均 ÷ CPU 数 | なし | 新規に決定 |
| 2026-12-20 17:56 | [Q-013](261220-wsl-cache-reclaim-discussion.md#q-013-一段落と判定する条件) | A: 閾値未満が 2 回続いたら一段落 | なし | 新規に決定 |
| 2026-12-20 17:56 | [Q-014](261220-wsl-cache-reclaim-discussion.md#q-014-強い解放の中身) | A: 下限 (既定 5%) を超える分を memory.reclaim で回収する | なし | 新規に決定 |
| 2026-12-20 17:56 | [Q-015](261220-wsl-cache-reclaim-discussion.md#q-015-強い解放を繰り返さない条件) | A: 作業中を一度確かめるまで繰り返さない | なし | 新規に決定 |
| 2026-12-20 18:01 | [Q-016](261220-wsl-cache-reclaim-discussion.md#q-016-一段落と判定する閾値) | A: CPU 数 × 0.1 と 1.0 の小さいほうを閾値とする | なし | 決定を補足 |

## LADR-005 設定の変更方法

決定者: Tetsuo Honda  
最終更新日: 2026-12-20

### 背景と課題

利用者が環境に合わせて上限と間隔を変える方法を決める必要がありました。

### 得られた事実

- ユーザーが [Q-008](261220-wsl-cache-reclaim-discussion.md#q-008-設定を変更する方法)、[Q-017](261220-wsl-cache-reclaim-discussion.md#q-017-設定ファイルで変更できる値の範囲)、[Q-018](261220-wsl-cache-reclaim-discussion.md#q-018-ユニットと設定ファイルの名前) で A を選びました (補足なし)。

### 決定

上限、強い解放の下限、閾値 (CPU 数あたりの値と最大値)、連続回数は、設定ファイル `/etc/sysconfig/wsl-cache-reclaim` で変更します。下限を 0 にすると強い解放を止めます。確認の間隔は、タイマーのドロップイン (`systemctl edit wsl-cache-reclaim.timer`) で変更します。名前は `wsl-cache-reclaim` とし、`wsl-cache-reclaim.timer`、`wsl-cache-reclaim.service`、`/usr/local/sbin/wsl-cache-reclaim` を使います。

### 経緯

| 日時 (JST) | 源泉 | ユーザーの選択 | ユーザーのコメント | 決定への反映 |
| --- | --- | --- | --- | --- |
| 2026-12-20 17:56 | [Q-008](261220-wsl-cache-reclaim-discussion.md#q-008-設定を変更する方法) | A: 上限は /etc/sysconfig/ の設定ファイル、間隔はタイマーのドロップイン | なし | 新規に決定 |
| 2026-12-20 18:01 | [Q-017](261220-wsl-cache-reclaim-discussion.md#q-017-設定ファイルで変更できる値の範囲) | A: 上限、下限、閾値、連続回数を同じ設定ファイルで変更可能とし、下限 0 で強い解放を止める | なし | 決定を補足 |
| 2026-12-20 18:01 | [Q-018](261220-wsl-cache-reclaim-discussion.md#q-018-ユニットと設定ファイルの名前) | A: wsl-cache-reclaim とする | なし | 決定を補足 |

## LADR-006 VM のメモリー上限の案内

決定者: Tetsuo Honda  
最終更新日: 2026-12-20

### 背景と課題

キャッシュを回収しても、プログラムが使うメモリーは減りません。VM 全体の上限 (`.wslconfig` の `memory=`) をどう案内するかを決める必要がありました。

### 得られた事実

- ユーザーが [Q-009](261220-wsl-cache-reclaim-discussion.md#q-009-vm-のメモリー上限の案内) で A を選び、「基本的には環境への依存性が高いので、`memory=` はデフォルトでは採用せず、オプション扱いとする。」と補足しました。
- `.wslconfig` は Windows ユーザーのすべての WSL 2 ディストリビューションに効きます ([WSL の詳細設定](https://learn.microsoft.com/en-us/windows/wsl/wsl-config))。

### 決定

`examples/import-wsl/README.md` に、キャッシュ回収の説明とあわせて、`memory=` の設定例と影響範囲を書きます。`memory=` は既定や推奨としては示さず、利用者が必要に応じて選べるオプションとして書きます。スクリプトで `.wslconfig` を変更することはしません。

### 経緯

| 日時 (JST) | 源泉 | ユーザーの選択 | ユーザーのコメント | 決定への反映 |
| --- | --- | --- | --- | --- |
| 2026-12-20 17:56 | [Q-009](261220-wsl-cache-reclaim-discussion.md#q-009-vm-のメモリー上限の案内) | A: README に memory= の設定例と影響範囲を記載する | 「基本的には環境への依存性が高いので、`memory=` はデフォルトでは採用せず、オプション扱いとする。」 | 新規に決定 |

## LADR-007 効果と安全性の確かめ方

決定者: Tetsuo Honda  
最終更新日: 2026-12-20

### 背景と課題

CI では WSL を起動できず、実機はこの機械だけです。そのため、組み込んだ対策の正しさと効果をどう確かめるかを決める必要がありました。

### 得られた事実

- ユーザーが [Q-010](261220-wsl-cache-reclaim-discussion.md#q-010-効果と安全性の確かめ方)、[Q-019](261220-wsl-cache-reclaim-discussion.md#q-019-ci-の-wsl-派生イメージの検査の直し方)、[Q-020](261220-wsl-cache-reclaim-discussion.md#q-020-インポートした状態での通しの確認の方法)、[Q-021](261220-wsl-cache-reclaim-discussion.md#q-021-通しの確認の対象-os) で A を選びました (補足なし)。
- 既存の「Test WSL derivative image」は内側に `set -e` がなく、途中の失敗を見逃します。公開済みの v20261201.0.0 の rootfs は、3 OS ともその検査の条件を満たしていました (2026-12-20 に流し読みで確認)。
- CI は WSL 用 rootfs を作り、`etc/wsl.conf` が含まれることを確かめています (`.github/workflows/build-and-publish.yml`)。

### 決定

CI では、既存の「Test WSL derivative image」の内側に `set -euo pipefail` を付けます (容量を表示する `du` の失敗だけは無視します)。また、rootfs にユニットと設定ファイルが入っていること、ユニットの書式、および読む値を差し替えた試験による少ないコアと小さい VM での判定を確かめます。WSL 上の実測で、回収の量と、Windows 側 (VmmemWSL) の使用量の減少を確かめます。また、公開イメージを基にこの WSL で作った rootfs を、OL8・OL9・OL10 の順に試験用のディストリビューションとして一時的にインポートし、通しの動作を確かめます。確認後は登録を外し、作ったイメージと tar を削除します。WSL 上の実測は、この機械での一例として扱います (LADR-001)。

### 経緯

| 日時 (JST) | 源泉 | ユーザーの選択 | ユーザーのコメント | 決定への反映 |
| --- | --- | --- | --- | --- |
| 2026-12-20 17:56 | [Q-010](261220-wsl-cache-reclaim-discussion.md#q-010-効果と安全性の確かめ方) | A: CI の確認と値を差し替えた試験、および WSL 上の実測 | なし | 新規に決定 |
| 2026-12-20 19:11 | [Q-019](261220-wsl-cache-reclaim-discussion.md#q-019-ci-の-wsl-派生イメージの検査の直し方) | A: set -euo pipefail を付け、du の失敗だけを無視する | なし | 決定を補足 |
| 2026-12-20 19:11 | [Q-020](261220-wsl-cache-reclaim-discussion.md#q-020-インポートした状態での通しの確認の方法) | A: 手元で rootfs を作り、一時的にインポートして確かめる | なし | 決定を補足 |
| 2026-12-20 19:11 | [Q-021](261220-wsl-cache-reclaim-discussion.md#q-021-通しの確認の対象-os) | A: OL8・OL9・OL10 のすべて | なし | 決定を補足 |

## LADR-008 手で強い解放を求める手段

決定者: Tetsuo Honda  
最終更新日: 2026-12-20

### 背景と課題

負荷が高い間に手でスクリプトを実行しても、平常時の上限までしか回収しません。Windows 側で重い処理を始める前など、利用者がすぐに大きく返したい場合の手段を決める必要がありました。

### 得られた事実

- 2026-12-20、Windows 側の重いテストがメモリー不足で打ち切られたため、c-modernization-kit 担当セッションが手で `sync` と `drop_caches` を実行しました (同セッションの報告)。
- ユーザーが [Q-023](261220-wsl-cache-reclaim-discussion.md#q-023-手で強い解放を求める手段) で A を選びました (補足なし)。

### 決定

`wsl-cache-reclaim --idle` を設けます。負荷によらず、下限 (`IDLE_CACHE_FLOOR_PERCENT`) まで、`memory.reclaim` に `swappiness=0` を付けて回収します。Windows からの呼び出し方 (`wsl -d <ディストリビューション> -u root /usr/local/sbin/wsl-cache-reclaim --idle`) を README に書きます。

### 経緯

| 日時 (JST) | 源泉 | ユーザーの選択 | ユーザーのコメント | 決定への反映 |
| --- | --- | --- | --- | --- |
| 2026-12-20 19:11 | [Q-023](261220-wsl-cache-reclaim-discussion.md#q-023-手で強い解放を求める手段) | A: --idle を設け、負荷によらず下限まで回収する | なし | 新規に決定 |

## LADR-009 WSL での getty@tty1 の停止

決定者: Tetsuo Honda  
最終更新日: 2026-12-20

### 背景と課題

3 OS をインポートした状態での確認で、OL10 の試験用のディストリビューションが起動後に `degraded` になりました (BL-004)。同じ PC で複数のディストリビューションを使うと起きるため、直し方、既存の環境への案内、確かめ方を決める必要がありました。

### 得られた事実

- WSL のディストリビューションは 1 つの VM の 1 つのカーネルで動き、`/dev/tty1` を共有します。
- OL8・OL9・OL10 のベースイメージは、どれも `getty@tty1.service` が既定で有効です (`Restart=always`、`RestartSec=0`、起動の上限は 10 秒間に 5 回)。
- 2026-12-20 の確認では、試験用のディストリビューションの起動・停止のたびに、OracleLinux8-Dev の `getty@tty1.service` が起動し直していました (19:21〜19:37 に 8 回)。
- WSL は `console-getty.service` を無効化しますが、`getty@tty1.service` には手を入れません。WSL では tty1 の画面を見る手段がなく、このサービスは使われません。
- ユーザーが [Q-024](261220-wsl-cache-reclaim-discussion.md#q-024-gettytty1-の取り合いの直し方)、[Q-025](261220-wsl-cache-reclaim-discussion.md#q-025-既存のディストリビューションへの案内)、[Q-026](261220-wsl-cache-reclaim-discussion.md#q-026-getty-の対処の確かめ方) のすべてで A を選びました (補足なし)。

### 決定

- `src/wsl/prepare-wsl-rootfs.sh` で、`getty.target.wants` から `getty@tty1.service` のリンクを外し、`/etc/systemd/system/getty@tty1.service` を `/dev/null` へのリンクにして mask します。
- `examples/import-wsl/README.md` のトラブルシューティングに、症状と、インポート済みの環境で実行する手順 (`systemctl disable --now` と `mask`) を書きます。
- CI の「Test WSL derivative image」で、mask のリンクがあり、`getty.target.wants` にリンクがないことを確かめます。OL8・OL9・OL10 のすべてで、インポートした状態での確認を再び行います。

### 経緯

| 日時 (JST) | 源泉 | ユーザーの選択 | ユーザーのコメント | 決定への反映 |
| --- | --- | --- | --- | --- |
| 2026-12-20 21:03 | [Q-024](261220-wsl-cache-reclaim-discussion.md#q-024-gettytty1-の取り合いの直し方) | A: getty@tty1.service を無効化し、mask する | なし | 新規に決定 |
| 2026-12-20 21:03 | [Q-025](261220-wsl-cache-reclaim-discussion.md#q-025-既存のディストリビューションへの案内) | A: README のトラブルシューティングに、症状と手順を書く | なし | 新規に決定 |
| 2026-12-20 21:03 | [Q-026](261220-wsl-cache-reclaim-discussion.md#q-026-getty-の対処の確かめ方) | A: CI でファイルの状態を確かめ、3 OS で通しの確認を再び行う | なし | 新規に決定 |

## LADR-010 重いビルド中の追従

決定者: Tetsuo Honda  
最終更新日: 2026-12-21

### 背景と課題

実測で、重いビルドの間はキャッシュが毎分 15 GiB 前後で戻り、10 分おきの確認では上限を保てないことが分かりました (BL-005)。間隔、一段落の判定、記録の量、確かめ方を決め直す必要がありました。この決定は、[LADR-003](#ladr-003-平常時の弱い解放) の間隔 (10 分) と、[LADR-004](#ladr-004-一段落したときの強い解放) の判定 (静かな確認が 2 回続く) を置き換えます。

### 得られた事実

- 2026-12-20 22:35 (重いビルドの最中): 回収の直前のキャッシュは 44.35 GiB でした。回収の 20 秒後には再び上限 (15.68 GiB) を超え、74 秒後には 35 GiB に戻りました。
- 2026-12-21 02:01 (アイドル時): 回収した 11.70 GiB のうち 11.03 GiB が、45 秒以内に Windows へ戻りました。
- 1 回の実行は、回収しない回が 0.03〜0.15 秒、回収する回が 0.6〜2.2 秒でした。
- 2026-12-21 09:55〜10:55 (porter 全体の回帰の最中、1 分おきに実行): 各確認の直前のファイルの LRU の最大は 42.60 GiB (開始時に溜まっていた分)、2 回目以降は 18.24 GiB で、スワップは増えませんでした。負荷は軽く (load1 最大 2.71、キャッシュの増え方は毎分最大 2.55 GiB)、重いビルドは再現しませんでしたが、ユーザーはこの結果で受け入れると回答しました。
- ユーザーが、このセッションの対話で [Q-027](261220-wsl-cache-reclaim-discussion.md#q-027-重いビルド中の追従)、[Q-028](261220-wsl-cache-reclaim-discussion.md#q-028-ジャーナルへの記録の量)、[Q-029](261220-wsl-cache-reclaim-discussion.md#q-029-追従の変更の確かめ方) のすべてに A を選びました (補足なし)。

### 決定

- タイマーの間隔を 1 分にします (`OnBootSec=1min`、`OnUnitActiveSec=1min`、`AccuracySec=5s`)。ドロップインで、さらに短くすることもできます。
- 一段落の判定は、静かな状態が `IDLE_QUIET_MINUTES` (既定 20 分) 続いたことで行います。`IDLE_CHECKS` は廃止します。
- 記録は、今のまま、回収した回ごとに 1 行とします。
- 確かめ方: 試験の更新、3 OS の一時コンテナ、GitHub 上の CI (PR #29)、3 OS のインポートでの確認 (タイマーが 1 分おきに動くことを含む)、開発中の WSL でのビルド中の実測 (この機械での一例) をすべて行います。

### 経緯

| 日時 (JST) | 源泉 | ユーザーの選択 | ユーザーのコメント | 決定への反映 |
| --- | --- | --- | --- | --- |
| 2026-12-21 06:46 | [Q-027](261220-wsl-cache-reclaim-discussion.md#q-027-重いビルド中の追従) | A: 1 分おきのタイマー。一段落は、静かな状態が 20 分続くこと | なし | 新規に決定。LADR-003 の間隔と LADR-004 の判定を置き換え |
| 2026-12-21 06:46 | [Q-028](261220-wsl-cache-reclaim-discussion.md#q-028-ジャーナルへの記録の量) | A: 回収した回ごとに 1 行 | なし | 新規に決定 |
| 2026-12-21 06:46 | [Q-029](261220-wsl-cache-reclaim-discussion.md#q-029-追従の変更の確かめ方) | A: すべての確かめ方を行う | なし | 新規に決定 |
| 2026-12-21 12:00 | 対話での確認 (実測の結果の扱い) | 今回の結果で受け入れる | なし | 確かめ方の結果を記録 (決定の変更なし) |
