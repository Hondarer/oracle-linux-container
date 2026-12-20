<!--
生成元: agree-before-implement スキル
文書種別: 最終仕様 (design)
最終更新日時: 2026-12-21 06:46:28 JST
最終更新エージェント: claude code / セッション ID: session_01KJc53UCQpGbZaTRosxSUBr
稼働 OS: Linux (WSL)
上流文書: 261220-wsl-cache-reclaim-overview.md、261220-wsl-cache-reclaim-discussion.md、261220-wsl-cache-reclaim-lightadr.md (削除あり)
下流文書: 261220-wsl-cache-reclaim-backlog.md (未作成・削除あり)
再開手順: 作業前に agree-before-implement スキル (SKILL.md) を読み込んでください (このリポジトリにはないため、環境内のパス、たとえば ~/c-modernization-kit/.claude/skills/agree-before-implement/ から探索してください)。上流の overview.md の ← **CURRENT** から再開します。
-->

# 261220 WSL ページ キャッシュ解放 最終仕様

第 4 版。WSL 用 rootfs に、ページ キャッシュを定期的に回収する仕組みを組み込みます。目的は、Windows から見た WSL の使用メモリーを抑えることです。あわせて、同じ PC で複数のディストリビューションを使うと `getty@tty1.service` が tty1 を取り合う問題を直します (第 3 版で追加)。第 4 版では、重いビルドの間も上限を保てるよう、確認の間隔を 1 分にし、一段落の判定を時間で行うように改めます。

## 目的と範囲

### 目的

WSL でビルドやテストを続けると、ページ キャッシュが積み上がり、Windows から見た WSL の使用メモリーが膨らみます。VM がアイドルにならない状況でも、キャッシュの量に上限を設けます。作業が一段落したら、さらに深く回収して Windows へ返します。作業中のキャッシュはなるべく残し、プログラムのメモリーはスワップへ追い出しません。

### 範囲

- **対象**: OL8・OL9・OL10 の WSL 用 rootfs (`src/Containerfile.wsl`、`src/wsl/`)、CI の WSL 派生イメージの検査、関連文書。
- **対象外**: コンテナ イメージ (`src/Dockerfile`)。Windows 側の `.wslconfig` の自動変更。プログラムが使うメモリーの削減。

> [!NOTE]
> WSL が動く環境は、4 コアや 8 コアの PC から多コアの機械まで幅があります。既定値は、CPU 数と MemTotal に応じて変わる形で決めます。開発に使った機械 (72 コア、VM 62.7 GiB) での測定値は一例であり、既定値の根拠ではありません。

## 構成

| 配置先 (rootfs) | リポジトリのファイル | 役割 |
| --- | --- | --- |
| `/usr/local/sbin/wsl-cache-reclaim` | `src/wsl/wsl-cache-reclaim` | 判定と回収を行う bash スクリプト (0755) |
| `/etc/systemd/system/wsl-cache-reclaim.service` | `src/wsl/wsl-cache-reclaim.service` | スクリプトを 1 回実行するサービス |
| `/etc/systemd/system/wsl-cache-reclaim.timer` | `src/wsl/wsl-cache-reclaim.timer` | サービスを定期的に起動するタイマー |
| `/etc/sysconfig/wsl-cache-reclaim` | `src/wsl/wsl-cache-reclaim.sysconfig` | 利用者が変更する設定ファイル |
| `/etc/systemd/system/timers.target.wants/wsl-cache-reclaim.timer` | (rootfs の作成時に作成) | タイマーを既定で有効にするシンボリック リンク |

`src/Containerfile.wsl` は、上記 4 ファイルを一時ディレクトリへ `COPY` します。`src/wsl/prepare-wsl-rootfs.sh` は、それらを `install` で配置先へ置き、シンボリック リンクを作ります。一時ディレクトリは、既存の後始末 (`/tmp` の削除) で消えます。

### getty@tty1 の停止 (第 3 版で追加)

WSL のディストリビューションは 1 つの VM の 1 つのカーネルで動き、`/dev/tty1` を共有します。OL のベースイメージでは `getty@tty1.service` が既定で有効なため、複数のディストリビューションの `agetty` が tty1 を取り合い、起動の上限 (10 秒間に 5 回) に達すると `failed` になって、systemd の状態が `degraded` になります。WSL では tty1 の画面を見る手段がなく、このサービスは使われません。

`src/wsl/prepare-wsl-rootfs.sh` で、次を行います。

```sh
# WSL では tty1 を全ディストリビューションで共有するため、getty@tty1 を止めます。
rm -f /etc/systemd/system/getty.target.wants/getty@tty1.service
ln -sfn /dev/null /etc/systemd/system/getty@tty1.service
```

`getty.target` そのものや、ほかの getty (シリアル コンソールなど) には手を入れません。

### サービス

```ini
[Unit]
Description=Reclaim page cache of the WSL VM

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/wsl-cache-reclaim
Nice=19
IOSchedulingClass=idle
RuntimeDirectory=wsl-cache-reclaim
RuntimeDirectoryPreserve=yes
```

### タイマー

```ini
[Unit]
Description=Reclaim page cache of the WSL VM periodically

[Timer]
OnBootSec=1min
OnUnitActiveSec=1min
AccuracySec=5s

[Install]
WantedBy=timers.target
```

間隔は 1 分です (第 4 版で 10 分から変更)。実測 (この機械での一例) では、重いビルドの間、キャッシュは毎分 15 GiB 前後で戻ります。10 分おきでは、確認の直前に VM のメモリーが尽きるまで膨らみ (44 GiB を記録)、1 分おきでは約 31 GiB に抑えられる見込みです。回収しない回の実行は 0.03〜0.15 秒です。

使う機能は、OL8 の systemd 239 でも使えるものに限ります。設定ファイルはサービスの `EnvironmentFile=` では読まず、スクリプトが自分で読みます。手で `sudo /usr/local/sbin/wsl-cache-reclaim` を実行したときも、同じ設定で動かすためです。

## 設定

`/etc/sysconfig/wsl-cache-reclaim` には、次の値と説明を書きます。スクリプトは、このファイルがあれば読み込みます。値を書かない場合や、ファイルがない場合は、既定値を使います。

| 変数 | 既定値 | 意味 | 許す値 |
| --- | --- | --- | --- |
| `CACHE_LIMIT_PERCENT` | 25 | 平常時の上限 (MemTotal に対する %) | 1〜100 の整数 |
| `IDLE_CACHE_FLOOR_PERCENT` | 5 | 強い解放で回収する先の下限 (MemTotal に対する %)。0 で強い解放を止める | 0〜100 の整数で、0 または上限未満 |
| `IDLE_LOAD_PER_CPU` | 0.1 | 静かとみなす閾値の、CPU 数あたりの値 | 0 より大きい小数 |
| `IDLE_LOAD_MAX` | 1.0 | 静かとみなす閾値の最大値 | 0 より大きい小数 |
| `IDLE_QUIET_MINUTES` | 20 | 一段落と判定するまでに、静かな状態が続く時間 (分) | 1 以上の整数 |

`IDLE_CHECKS` (第 3 版までの、静かな確認の回数) は廃止します。設定ファイルはまだ公開していないため、互換のための読み替えは設けません。

確認の間隔は、タイマーのドロップインで変えます。一段落の判定は時間で行うため、間隔を変えても判定の意味は変わりません (`sudo systemctl edit wsl-cache-reclaim.timer` で `[Timer]` に `OnUnitActiveSec=` を空で 1 行書いてから、新しい値を書く)。

値が許す範囲から外れている場合は、理由を標準エラーに出力して終了コード 1 で終了し、何も回収しません。サービスは失敗の状態になり、`systemctl status` で分かります。

## 動作

### 1 回の実行の流れ

```mermaid
flowchart TD
    S["開始"] --> V{"設定は正しいか"}
    V -- "いいえ" --> E["理由を出力して終了コード 1"]
    V -- "はい" --> R{"memory.reclaim があるか"}
    R -- "いいえ" --> N["理由を 1 行出力して終了"]
    R -- "はい" --> L{"load5 < 閾値か"}
    L -- "いいえ (作業中)" --> B["静かになった時刻を消す、強い解放済みを解除"]
    L -- "はい (静か)" --> Q["静かになった時刻がなければ、今を記録"]
    Q --> I{"静かな時間 ≥ IDLE_QUIET_MINUTES かつ<br/>強い解放済みでない かつ<br/>下限 > 0 か"}
    I -- "はい" --> F["目標 = 下限。強い解放済みにする"]
    I -- "いいえ" --> W["目標 = 上限"]
    B --> W
    F --> C{"キャッシュ − 目標 ≥ 64 MiB か"}
    W --> C
    C -- "いいえ" --> Z["何もせず終了"]
    C -- "はい" --> X["超過分を memory.reclaim に書く<br/>(swappiness=0)"]
    X --> O["結果を 1 行出力して終了"]
```

Figure: wsl-cache-reclaim の 1 回の実行

### キャッシュの量

キャッシュの量は、`/sys/fs/cgroup/memory.stat` の `active_file` と `inactive_file` の和 (この cgroup のファイルの LRU) とします。上限と下限の量は、`/proc/meminfo` の `MemTotal` (VM のメモリー) に設定の割合を掛けた値です。

> [!IMPORTANT]
> WSL では、同じ Windows ユーザーのディストリビューションがすべて 1 つの VM で動きます。少なくとも OL8 の rootfs では、`/sys/fs/cgroup` は VM の root cgroup ではなく、cgroup 名前空間で区切られたディストリビューションの cgroup です。`memory.reclaim` は、このディストリビューションに属するキャッシュだけを回収します。キャッシュの量を同じ cgroup の `memory.stat` で測るため、測る範囲と回収できる範囲が一致します。`/sys/fs/cgroup` が VM の root cgroup である構成でも、同じ規則のまま一致します。複数のディストリビューションを同時に動かす場合、上限はそれぞれに適用されます。

> [!NOTE]
> 共有メモリー (tmpfs など) は anon の LRU にあり、`swappiness=0` では回収されません。そのため、`shmem` を含む `file` や `/proc/meminfo` の `Cached` ではなく、ファイルの LRU を使います。

### 回収

超過分 (キャッシュの量 − 目標) が 64 MiB 以上のときだけ、`/sys/fs/cgroup/memory.reclaim` に `<バイト数> swappiness=0` を書きます。64 MiB 未満の超過は、細かい書き込みを避けるために見送ります (この値は固定です)。

- **成功**: 回収前後のキャッシュの量と、通常 (`normal`)、一段落による強い解放 (`idle`)、手による強い解放 (`manual`) の別を 1 行出力します。
- **要求量を回収しきれなかった (EAGAIN)**: 回収できた量を 1 行出力し、正常終了とします。
- **引数を受け付けない (EINVAL)**: `swappiness=` 引数に対応しないカーネルとみなし、回収せずに理由を 1 行出力して正常終了とします。引数を外して回収し直すことはしません。
- **その他の失敗**: 理由を出力して終了コード 1 で終了します。

`/sys/fs/cgroup/memory.reclaim` がない場合 (Linux 5.19 より前のカーネル、cgroup v1 の構成など) は、何もせずに理由を 1 行出力して正常終了します。`drop_caches` は使いません。

通常の出力は標準出力へ、エラーは標準エラーへ書き、どちらもジャーナルに記録されます。回収しない実行では何も出力しません。

### 一段落の判定

- **指標**: `/proc/loadavg` の 5 分平均 (load5) を CPU 数で割った値です。CPU 数は `getconf _NPROCESSORS_ONLN` で得ます。load average は名前空間で区切られないため、VM 全体 (同時に動くほかのディストリビューションを含む) の負荷です。
- **静かな状態**: load5 ÷ CPU 数が min(`IDLE_LOAD_PER_CPU`, `IDLE_LOAD_MAX` ÷ CPU 数) 未満のとき、つまり load5 が min(CPU 数 × `IDLE_LOAD_PER_CPU`, `IDLE_LOAD_MAX`) 未満のときです。
- **一段落**: 静かな状態が `IDLE_QUIET_MINUTES` 分以上続いたときです。静かになった最初の確認の時刻を記録し、その後の確認で、作業中を挟まずにその時刻から `IDLE_QUIET_MINUTES` 分以上たっていれば一段落とします。時刻は `/proc/uptime` (起動からの秒数) で測ります。時計の合わせ直しの影響を受けないためです。
- **繰り返さない条件**: 強い解放をした後は、作業中 (閾値以上) の確認を一度経るまで、次の強い解放をしません。

既定値での閾値の例を示します。

| CPU 数 | 4 | 8 | 16 | 72 |
| --- | --- | --- | --- | --- |
| load5 の閾値 | 0.4 | 0.8 | 1.0 | 1.0 |

静かになった時刻と強い解放済みの状態は `/run/wsl-cache-reclaim/state` に保持します。WSL を再起動すると初期状態 (時刻なし、未実施) に戻ります。ディレクトリがない場合 (手で実行した場合など) は、スクリプトが作ります。

### 手による強い解放

`wsl-cache-reclaim --idle` は、負荷と判定の状態によらず、下限 (`IDLE_CACHE_FLOOR_PERCENT`) まで回収します。Windows 側で重い処理を始める前などに使います。

- 回収の規則 (`swappiness=0`、64 MiB 未満の見送り、EINVAL・EAGAIN・`memory.reclaim` がない場合の扱い) は、タイマーからの実行と同じです。
- 判定の状態 (`/run/wsl-cache-reclaim/state`) は読み書きしません。タイマーの判定に影響しません。
- `IDLE_CACHE_FLOOR_PERCENT=0` (強い解放を止める設定) の場合は、回収せずにその旨を 1 行出力して正常終了します。
- root 権限が要ります。Windows からは `wsl -d <ディストリビューション> -u root /usr/local/sbin/wsl-cache-reclaim --idle` で呼び出せます。
- 引数なしはタイマーからの実行と同じ動作です。`--help` は使い方を出力します。それ以外の引数は、使い方を標準エラーに出力して終了コード 2 で終了します。

### 試験のための差し替え

試験のため、スクリプトは次の環境変数で、読み書きする対象を差し替えられます。どれも試験専用で、設定ファイルには書きません。

| 環境変数 | 差し替える対象 |
| --- | --- |
| `WSL_CACHE_RECLAIM_ROOT` | `/proc/meminfo`、`/proc/loadavg`、`/sys/fs/cgroup/memory.stat`、`/sys/fs/cgroup/memory.reclaim`、`/run/wsl-cache-reclaim`、`/etc/sysconfig/wsl-cache-reclaim` の前に付けるディレクトリ |
| `WSL_CACHE_RECLAIM_NPROC` | CPU 数 |
| `WSL_CACHE_RECLAIM_WRITER` | `memory.reclaim` への書き込みを代わりに行うコマンド (EINVAL と EAGAIN の再現用) |

## 利用者への案内

`examples/import-wsl/README.md` の「Podman の利用」の後に「メモリーの解放」の節を設け、次を書きます。

- 仕組みの概要 (平常時の上限と、一段落したときの強い解放)。既定値と、CPU 数ごとの閾値の例。
- 設定の変え方 (`/etc/sysconfig/wsl-cache-reclaim`、タイマーのドロップイン)。
- 止め方 (`sudo systemctl disable --now wsl-cache-reclaim.timer`) と、動作の確かめ方 (`systemctl list-timers`、`journalctl -u wsl-cache-reclaim`)。
- 手による強い解放 (`sudo wsl-cache-reclaim --idle`) と、Windows からの呼び出し方。作業中のキャッシュもある程度失われるため、重い処理を始める前に使うこと。
- キャッシュの上限は、ディストリビューションごとに適用されること。
- 限界: プログラムが使うメモリーは減りません。VM が使えるメモリーの上限は、`.wslconfig` の `memory=` で決まります。
- `memory=` は、必要な利用者が選ぶオプションとして示します。既定や推奨としては示しません。設定例、すべての WSL 2 ディストリビューションに効くこと、反映に `wsl --shutdown` が要ることを書きます。

「トラブルシューティング」に「起動後の状態が degraded になる」の節を設け、次を書きます (第 3 版で追加)。

- 症状: 同じ PC で複数のディストリビューションを使うと、`systemctl is-system-running` が `degraded` を返し、`systemctl --failed` に `getty@tty1.service` が出ること。SSH、Podman などの動作には影響しないこと。
- 原因: tty1 を各ディストリビューションの `getty@tty1` が取り合うこと。新しい rootfs では止めてあること。
- インポート済みの環境での手順: `sudo systemctl disable --now getty@tty1.service` と `sudo systemctl mask getty@tty1.service`。戻すには `unmask` と `enable`。

`README.md` の WSL の節には、仮想ディスクの圧縮の案内と並べて、この節へのリンクを 1 行加えます。

## 検証と受入条件

### CI

`.github/workflows/build-and-publish.yml` の WSL 派生イメージの検査を、次のとおりにします。

- **既存の「Test WSL derivative image」**: 内側の `bash -lc` の先頭に `set -euo pipefail` を付け、途中の検査の失敗をステップの失敗にします。容量を表示するだけの `du` は、`{ du ... || true; } | sort -h` として失敗を無視します。
- **既存の「Test WSL derivative image」に追加する検査 (第 3 版で追加)**: `/etc/systemd/system/getty@tty1.service` が `/dev/null` へのリンクであること、`/etc/systemd/system/getty.target.wants/getty@tty1.service` がないこと。
- **追加する「Test WSL page cache reclaim」**: `set -euo pipefail` を付けた別のステップで、OL8・OL9・OL10 のそれぞれについて次を確かめます。

1. 配置先の 4 ファイルがあり、スクリプトが実行可能で、タイマーのシンボリック リンクがあること。
2. `systemd-analyze verify` がユニット 2 つで成功すること。
3. `tests/verify-wsl-cache-reclaim.sh` が成功すること。この試験は、差し替え用の環境変数で値を与え、次の場合を確かめます。
    - CPU 数と MemTotal の組: 4 コア・4 GiB、8 コア・8 GiB、16 コア・16 GiB、72 コア・62.7 GiB
    - キャッシュの量を `memory.stat` のファイルの LRU で測り、`/proc/meminfo` のファイルの LRU や `Cached` を使わないこと (両者に異なる値を与えて確かめる)
    - 上限以下では書き込まないこと、超過が 64 MiB 未満では書き込まないこと
    - 上限を超えると、超過分のバイト数に `swappiness=0` を付けて書くこと
    - (第 4 版で変更) 静かな状態が `IDLE_QUIET_MINUTES` 未満では強い解放をせず、それ以上続くと下限まで回収すること。途中で作業中を挟むと、時間の数え直しになること。時刻は差し替えた `/proc/uptime` で与える
    - (第 4 版で追加) `IDLE_QUIET_MINUTES` が 1 以上の整数でない場合に、終了コード 1 になること
    - 強い解放の後に静かな確認が続いても、繰り返さないこと。作業中を挟むと、再び強い解放をすること
    - 1 つの処理が CPU を使い続けている状態 (load5 = 1.0) を、どの CPU 数でも作業中と判定すること
    - `IDLE_CACHE_FLOOR_PERCENT=0` で強い解放をしないこと
    - `--idle` が、負荷によらず下限まで回収し、判定の状態を変えないこと。`IDLE_CACHE_FLOOR_PERCENT=0` では回収しないこと。不明な引数で終了コード 2 になること
    - `memory.reclaim` がない場合、EINVAL の場合、EAGAIN の場合に、正常終了して 1 行出力すること
    - 設定が許す範囲から外れている場合に、終了コード 1 で終了し、何も書かないこと

### WSL 上の実測

開発に使う WSL で、リポジトリの `src/wsl/wsl-cache-reclaim` を `sudo` で直接実行し (ユニットは導入しない)、次を記録します。結果は、この機械での一例として扱います。実行の条件と時刻は、並行する作業の担当者と調整します。

- 回収前後のファイルの LRU と anon、スワップの使用量 (anon がスワップへ移らないこと)
- 回収にかかった時間
- Windows 全体の空きメモリー (`\Memory\Available MBytes`) の増加。`VmmemWSL` の使用量は権限の関係で読めないため、Windows 全体の空きで比べます。

(第 4 版で追加) 重いビルドの最中の追従: c-modernization-kit 担当セッションのビルドの最中に、リポジトリのスクリプトを 1 分おきに 10〜20 分実行し、各確認の直前のファイルの LRU の最大値、回収量、Windows の Available を 10 秒おきに記録します。10 分おきだった 2026-12-20 22:35 の記録 (直前 44.35 GiB) と比べます。時刻は同セッションと調整します。

### インポートした状態での通しの確認

OL8・OL9・OL10 の順に、1 OS ずつ次を行います。

1. 公開イメージ (`ghcr.io/hondarer/oracle-linux-container/oracle-linux-<版>-dev:latest`) を基に、変更後の `src/Containerfile.wsl` で WSL 派生イメージを build し、`podman export` で tar にします。
2. `wsl.exe --import` で、試験用のディストリビューション (`OL<版>-CacheTest`) を、Windows の一時ディレクトリへ作ります。
3. 試験用のディストリビューションで、次を確かめます。
    - `/sys/fs/cgroup` が cgroup 名前空間の root か (`memory.max` の有無、`/proc/self/cgroup`)。また、`memory.stat` のファイルの LRU が、そのディストリビューションの分だけを示すか (既存のディストリビューションと値が異なること)
    - 起動後に `wsl-cache-reclaim.timer` が有効かつ動作中で、次の実行時刻が設定されていること
    - (第 4 版で追加) タイマーが 1 分おきに動くこと (3 分の間に、サービスの起動がジャーナルに 2 回以上あること)
    - `CACHE_LIMIT_PERCENT=1` と `IDLE_CACHE_FLOOR_PERCENT=0` を一時的に設定し、ファイルを読んでキャッシュを作ってから `systemctl start wsl-cache-reclaim.service` を実行すると、回収してジャーナルに 1 行記録し、サービスが成功すること
    - 設定を戻したうえで、`wsl-cache-reclaim --idle` が下限まで回収すること
    - 既存のディストリビューション (OracleLinux8-Dev) のファイルの LRU が、試験用のディストリビューションでの回収で減らないこと
    - (第 3 版で追加) `systemctl is-system-running` が `running` で、`systemctl --failed` が空であること。`getty@tty1.service` が `masked` であること
    - (第 3 版で追加) OracleLinux8-Dev の `getty@tty1.service` が、試験用のディストリビューションの起動から削除までの間に起動し直さないこと (ジャーナルの `Scheduled restart job` の件数が増えないこと)
4. `wsl.exe --unregister` で試験用のディストリビューションを削除し、build したイメージと tar を削除します。

> [!NOTE]
> 一段落による強い解放をタイマーの流れで観察するには、VM 全体が 20 分ほど静かである必要があります。並行する作業がある間は観察できないため、判定の規則は CI の試験で確かめ、通しの確認では手による強い解放と、タイマーからの起動を確かめます。

### 受入条件

- CI の上記の検査が 3 OS で成功すること。既存の「Test WSL derivative image」も、`set -euo pipefail` を付けた状態で成功すること。
- WSL 上の実測で、上限の超過分だけファイルの LRU が減り、スワップの使用量が増えず、Windows 全体の空きメモリーが増えること (第 3 版までの範囲は、2026-12-20〜21 の 3 回の実測で確認済み)。
- (第 4 版で追加) 重いビルドの最中の追従の実測で、各確認の直前のファイルの LRU の最大値が、10 分おきの記録 (44.35 GiB) より小さいこと。値はこの機械での一例として記録します。
- インポートした状態での通しの確認が、3 OS とも上記の項目 (第 3 版で追加した getty の項目を含む) を満たすこと。確認後に、試験用のディストリビューション、イメージ、tar が残っていないこと。
- `examples/import-wsl/README.md` と `README.md` に、上記の案内があること。

## 永続的な知見の反映

| 反映先 | 内容 |
| --- | --- |
| `AGENTS.md` の「カスタムインストール処理」 | WSL 用 rootfs のキャッシュ回収 (`src/wsl/wsl-cache-reclaim*`) の要点。`memory.reclaim` と `swappiness=0` を使い `drop_caches` を使わないこと、既定値は CPU 数と MemTotal に応じて変わる形で決めること、キャッシュの量は回収と同じ cgroup で測ること、試験は `tests/verify-wsl-cache-reclaim.sh` であること |
| スクリプトの冒頭のコメント | 判定と回収の規則、cgroup の `memory.stat` のファイルの LRU を使う理由、`--idle`、試験用の環境変数 |
| 設定ファイルのコメント | 各値の意味、既定値、強い解放の止め方 |
| `AGENTS.md` の「カスタムインストール処理」 (第 4 版で追加) | 確認の間隔が 1 分で、一段落の判定は時間 (`IDLE_QUIET_MINUTES`) で行うこと。重いビルドの間のキャッシュの戻りの速さが理由であること |
| `AGENTS.md` の「カスタムインストール処理」 (第 3 版で追加) | WSL 用 rootfs では、全ディストリビューションで共有する tty1 を取り合うため、`getty@tty1.service` を mask していること |
