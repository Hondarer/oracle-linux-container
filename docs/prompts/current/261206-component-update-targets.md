# Oracle Linux 8・9・10 コンポーネント更新候補

調査日 2026-12-06 JST。基準コミットは `9c3c979`、対象は Linux x86_64 です。

| OS | 候補あり | 更新なし | 更新不可 | 確認不能 | 導入版不明 | グループ | 対象計 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| OL8 | 29 | 13 | 1 | 0 | 132 | 1 | 176 |
| OL9 | 30 | 13 | 1 | 0 | 124 | 1 | 169 |
| OL10 | 29 | 13 | 1 | 0 | 123 | 1 | 167 |

「候補あり」は、固定した配布物に新版がある場合と、選択した OS・モジュール系列から上位系列へ移行できる場合を含みます。同じ項目に両方の候補があっても 1 件です。「導入版不明」は配布版を確認できても、対象イメージに入った版を定義から特定できない項目です。「確認不能」は公開版または配布条件の根拠が取れない場合です。グループを構成する RPM、ベースイメージ由来だけのパッケージ、推移的依存は集計対象外です。

## OS によって更新判断が変わる項目

| 対象 | OL8 | OL9 | OL10 |
| --- | --- | --- | --- |
| Node.js 24 の公開 RPM → 26 系の候補 | AppStream 24.21.0 → 26.13.1 | AppStream 24.22.3 → 26.13.1 | NodeSource 24.23.0 → 26.14.0 |
| 上記と同時に取得する npm | 11.19.0 → 11.20.0 | 11.19.1 → 11.20.0 | 両 RPM とも 11.21.3 を同梱 |
| OpenJDK 21 → 25（JDK と devel） | 調べたリポジトリに 25 の RPM なし | AppStream に 25.0.5.1.2 あり | AppStream に 25.0.5.1.2 あり |
| .NET SDK 10 → 11 | AppStream に 11.0.100 あり | 同左 | 同左 |
| Doxygen のビルド用 flex | ソースから直接導入。更新時は scanner の生成を確認 | 個別導入は対象外 | 個別導入は対象外 |

RPM の完全な版番号・出典・対象外の内訳は末尾の [RPM 一覧](#公開-rpm-一覧) に記載します。Doxygen は全 OS とも 1.17.0 を維持します。1.18.0 の回帰修正は開発版に入り、正式版にはまだ収録されていません。[Doxygen 配布一覧](https://www.doxygen.nl/download.html)・[Issue #12385](https://github.com/doxygen/doxygen/issues/12385)

## 個別配布物

D は [Dockerfile](../../../src/Dockerfile) の行番号、Git と Go はそれぞれの [Git インストーラー](../../../src/install-git.sh) と [Go インストーラー](../../../src/install-go.sh) を表します。flex は OL8 専用、他の行は 3 OS 共通です。Git 本体と manpages は、それぞれ取得してハッシュを照合するため 2 件です。ローカルの `src/fonts/` には追跡対象の追加フォントがありません。

| 配布物 | 定義 | 現行指定 | 現行系列の公開版 | 上位系列 | 判定 | 適用条件・出典 |
| --- | --- | --- | --- | --- | --- | --- |
| flex（OL8 ビルド専用） | D322 | 2.6.3 | 2.7.16 | — | 候補あり | ソース配布。Doxygen の scanner 生成は BL-002。[配布元](https://github.com/westes/flex/releases/tag/v2.7.16) |
| LLVM / clang-format | D298 | 23.1.1 | 23.1.7 | — | 候補あり | LLVM ソースから clang-format を作成します。[配布元](https://github.com/llvm/llvm-project/releases) |
| Doxygen | D336 | 1.17.0 | 1.18.0 | — | 更新不可 | C 関数の自己参照の回帰があるため 1.17.0 を維持します。[配布元](https://www.doxygen.nl/download.html) |
| Git 本体 | Git | 2.56.0 | 2.56.1 | — | 候補あり | セキュリティ修正版。manpages と一緒に更新します。[配布元](https://git-scm.com/install/source) |
| Git manpages | Git | 2.56.0 | 2.56.1 | — | 候補あり | 独立した tar.xz と SHA256 を持ちます。[配布元](https://www.kernel.org/pub/software/scm/git/) |
| Go | Go | 1.27.4 | 1.27.4 | — | 更新なし | Linux amd64 の公式アーカイブ。[配布元](https://go.dev/dl/) |
| 日本語 man ページ（JM） | D450 | 20260115 | 20261115 | — | 候補あり | 日付を版として比較します。[配布元](https://github.com/linux-jm/manual/releases) |
| doxybook2 | D460 | main／記載 1.6.1 | 公開 1.6.1 | — | 導入版不明 | EL ごとに異なるバイナリ。下記の静的照合を参照。[配布元](https://github.com/Hondarer/doxybook2-bin) |
| Pandoc | D471 | 3.11 | 3.14 | — | 候補あり | Linux amd64 tar.gz。crossref と組み合わせます。[配布元](https://github.com/jgm/pandoc/releases/tag/3.14) |
| pandoc-crossref | D483 | 0.3.25a | 0.3.26b | — | 候補あり | Linux-X64 バイナリは Pandoc 3.14 用です。[配布元](https://github.com/lierdakil/pandoc-crossref/releases) |
| PlantUML | D497 | 1.2026.8 | 1.2026.10 | — | 候補あり | OpenJDK 21 を使う JAR 配布。[配布元](https://github.com/plantuml/plantuml/releases) |
| Inkscape | D516 | 1.4.4 | 1.4.4 | — | 更新なし | Linux x86_64 AppImage を展開します。[配布元](https://inkscape.org/release/inkscape-1.4.4/) |
| UDEVGothic HSRF EM | D542 | 2.2.0.1 | 2.2.0.1 | — | 更新なし | 実際の配布元の最新リリースに同名の ZIP を確認しました。[配布元](https://github.com/Hondarer/udev-gothic-rf/releases/tag/v2.2.0.1) |
| cloc | D559 | 2.10 | 2.12 | — | 候補あり | 配布元がアーカイブ処理のセキュリティ修正として公開しています。[配布元](https://github.com/AlDanial/cloc/releases/tag/v2.12) |
| editorconfig-checker | D570 | 3.7.0 | 3.11.3 | 4.0.2 | 候補あり | 4 系は Linux amd64 の配布名が変わるため、URL と展開後の配置を見直します。[配布元](https://github.com/editorconfig-checker/editorconfig-checker/releases/tag/v4.0.2)・[3 系](https://github.com/editorconfig-checker/editorconfig-checker/releases/tag/v3.11.3) |
| ripgrep | D585 | 16.0.0 | 16.0.0 | — | 更新なし | Linux x86_64 musl の静的バイナリ。[配布元](https://github.com/BurntSushi/ripgrep/releases/tag/16.0.0) |
| GitHub CLI | D606 | 2.103.2 | 2.106.1 | — | 候補あり | Linux amd64 RPM。[配布元](https://github.com/cli/cli/releases) |
| GitLab CLI | D612 | 1.118.0 | 1.135.0 | — | 候補あり | Linux amd64 RPM。[配布元](https://gitlab.com/gitlab-org/cli/-/releases/v1.135.0) |
| PowerShell | D618 | 7.6.6 | 7.6.10（LTS）／7.7.0 | — | 候補あり | RHEL 用 x86_64 RPM。7.6 系を維持する場合は 7.6.10 です。[配布元](https://github.com/PowerShell/PowerShell/releases) |
| Chrome for Testing | D642 | 153.0.8010.36 | 153.0.8010.52 | 158.0.8127.107 | 候補あり | Linux64 の配布と Stable を確認。Puppeteer との対応版は npm 表を参照。[配布元](https://googlechromelabs.github.io/chrome-for-testing/last-known-good-versions.json)・[153 系 Stable](https://chromereleases.googleblog.com/2026/09/stable-channel-update-for-desktop_0194356994.html) |

## 更新の組み合わせと OS ごとの注意点

| 対象 | 更新を選ぶときの判断 |
| --- | --- |
| Node.js | 現行の 24 系と上位の 26 系は LTS、27 系は Alpha です。OL8・9 の AppStream と OL10 の NodeSource では、同じ日に選べる版が異なります。下表の RPM とストリームを優先して判断します。公式 Linux x64 バイナリへ取得方式を変える場合、26 系は glibc 2.28 以上と libatomic が必要です。[リリース系列](https://nodejs.org/en/about/previous-releases)・[26 系の Linux 要件](https://github.com/nodejs/node/blob/v26.14.0/BUILDING.md#official-binary-platforms-and-toolchains) |
| .NET SDK | 上位の 11 は STS、現行の 10 は LTS です。11 へ移る場合は対象 OS の `dotnet-sdk-11.0` の提供状況、CI の 10 系指定、SDK 同梱の署名用証明書バンドルを確認します。[Microsoft のリリース一覧](https://dotnet.microsoft.com/en-us/download/dotnet)・[既存の証明書対策](../../emudhra-certificate-response.md) |
| pip・Python | pip の更新時は導入用 wheel の URL・SHA256 と、新規 venv の初期 pip が使う wheel を揃えます。開発用 Python は 3.12 です。OL8 の platform-python と OL9 の OS 用 Python 3.9 は別に管理します。[Dockerfile](../../../src/Dockerfile)・[既存の検証項目](../../emudhra-certificate-response.md) |
| Chrome・Mermaid CLI・Puppeteer | Mermaid CLI の peer 依存、Puppeteer とブラウザーの対応版、Marp が内部で使う Puppeteer を確認します。Chrome を更新する際は、既存の証明書ポリシーを適用した状態での描画と HTTPS の動作確認が残ります。[ブラウザー設定](../../../README.md#chrome-for-testing-と-puppeteer)・[検証の残課題](261206-component-update-backlog.md#bl-002-更新候補の組み合わせを各-os-で検証する) |
| ソースから導入する Git・Go の公式配布物 | 版と SHA256 を変えるときは事前ダウンロード設定、検証の期待版、文書・ライセンス表記も更新対象です。Go はツールチェーンの自動取得とイメージ圧縮の条件も維持します。[更新規約](../../../AGENTS.md) |

### doxybook2 の EL 別バイナリ

README と NOTICE の記載版は 1.6.1 です。配布側の `v20260802.0.0` と調査時の `main` は同じコミット `ff25cdb2e4877ad558db3efa66c6f329cb4f6c52` を指し、3 ファイルとも静的に読み取った版表示は `v1.6.1` でした。配布側のビルド元は Antonz0/doxybook2 の v1.6.1 です。現在の配布物と文書の記載版は一致します。Dockerfile は可変 URL または事前取得ファイルを使うため、各イメージに実際に入った版は「導入版不明」として集計します。[配布コミット](https://github.com/Hondarer/doxybook2-bin/tree/ff25cdb2e4877ad558db3efa66c6f329cb4f6c52)・[ソースのタグ](https://github.com/Antonz0/doxybook2/tree/v1.6.1)

| 静的に確認した項目 | OL8 | OL9 | OL10 |
| --- | --- | --- | --- |
| 配布ファイルの Git blob ID（先頭 12 桁） | `9b8155d4083b` | `76d0b5427110` | `3f9250e98c04` |
| 要求する GLIBC シンボル版の最大値 | 2.18 | 2.35 | 2.38 |

OL9 バイナリが参照する `_dl_find_object@GLIBC_2.35` は EL9 の glibc にバックポートされています。OL9 の公称 glibc 版は 2.34 ですが、公開 RPM glibc-2.34-283.0.1.el9_8.x86_64 内の libc.so.6 が当該シンボルを公開していることを静的に確認しました。個別の導入版とロード可否は backlog の確認対象です。[Oracle Linux 9 の RPM Provides](https://yum.oracle.com/repowatch/oraclelinux9.x86_64/ol9_baseos_latest/78c1344a1fc8673db5a81d541adde98d01c8fcf2ced249be170703512f556502?display=related)

## npm グローバルパッケージ

確認日 2026-12-06 JST。全行とも OL8・OL9・OL10 共通。Node.js 24 を前提とし、[Dockerfile 364–378 行](../../../src/Dockerfile#L364-L378) の固定版を比較元とします。各行の定義欄は同ファイルの行番号です。現行系列はメジャー番号で区切り、sharp の 0.x は 0.35 系列を用います。候補判定は公開版・宣言要件に基づきます。

| ID | パッケージ | 定義 | 固定版 | 現行系列の最新安定版 | 上位安定系列 | 3 OS 共通判定 | 適用条件と出典 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| NPM-01 | `@antfu/ni` | L365 | 30.5.0 | 30.6.0 | — | 候補あり | Node.js >=20.19.0。OS・CPU 指定なし。[npm](https://registry.npmjs.org/%40antfu%2Fni) |
| NPM-02 | `pnpm` | L366 | 12.5.1 | 12.27.0 | — | 候補あり | 12.27.0 は公式正式リリース。npm の `latest` は 12.26.0、12.27.0 は `next-12` なので明示指定で取得。npm 経由の導入は Node.js >=18。Linux x64 glibc バイナリの ELF が要求する最大 glibc シンボル版は 2.18。[npm](https://registry.npmjs.org/pnpm)・[正式リリース](https://github.com/pnpm/pnpm/releases/tag/v12.27.0)・[Linux x64 配布](https://registry.npmjs.org/%40pnpm%2Fexe.linux-x64/12.27.0) |
| NPM-03 | `@marp-team/marp-cli` | L367 | 4.5.1 | 4.5.1 | — | 更新なし | Node.js >=18。CLI は内部で `puppeteer-core ^24.43.1` を使用するため、共通 Chrome の更新時に PDF 出力の確認が残る。[npm](https://registry.npmjs.org/%40marp-team%2Fmarp-cli/4.5.1) |
| NPM-04 | `@mermaid-js/mermaid-cli` | L368 | 11.17.0 | 11.17.1 | 12.2.0 | 候補あり | 11.17.1 は Node.js `^18.19` または >=20、Puppeteer 23/24/25。12.2.0 は Node.js >=22.13、Puppeteer `^25.0.0`。12 系は Mermaid 12 に切り替わるため既存図の出力確認が残る。[npm 11.17.1](https://registry.npmjs.org/%40mermaid-js%2Fmermaid-cli/11.17.1)・[npm 12.2.0](https://registry.npmjs.org/%40mermaid-js%2Fmermaid-cli/12.2.0)・[公式リリース](https://github.com/mermaid-js/mermaid-cli/releases/tag/12.2.0) |
| NPM-05 | `widdershins` | L369 | 4.0.1 | 4.0.1 | — | 更新なし | npm の最新は 4.0.1。OS・CPU 指定なし。[npm](https://registry.npmjs.org/widdershins) |
| NPM-06 | `puppeteer` | L370 | 25.11.0 | 25.19.0 | 26.0.0 | 候補あり | 両候補とも Node.js >=22.12。25.19.0 と同版 core は Chrome 158.0.8127.88 に対応。26.0.0 の対応 Chrome は 158.0.8127.91 で、Mermaid CLI 11.17.1/12.2.0 の peer 要件により共通の Puppeteer としては更新不可。[npm](https://registry.npmjs.org/puppeteer)・[対応 Chrome](https://pptr.dev/supported-browsers) |
| NPM-07 | `puppeteer-core` | L371 | 25.11.0 | 25.19.0 | 26.0.0 | 候補あり | 両候補とも Node.js >=22.12。Puppeteer 本体に従属する core は同一版で指定されており、共通のバージョンを揃える構成では NPM-06 と同じ組み合わせを採る。core の単独更新では Mermaid の peer 条件は解消しない。[npm](https://registry.npmjs.org/puppeteer-core)・[Puppeteer の直接依存](https://registry.npmjs.org/puppeteer/25.19.0) |
| NPM-08 | `minisearch` | L372 | 7.2.0 | 7.2.0 | — | 更新なし | OS・CPU 指定なし。[npm](https://registry.npmjs.org/minisearch) |
| NPM-09 | `@plantuml/core` | L373 | 1.2026.8 | 1.2026.10 | — | 候補あり | JavaScript 版の npm 配布。CI が参照する `plantuml.js` を収録。OS・CPU 指定なし。[npm](https://registry.npmjs.org/%40plantuml%2Fcore) |
| NPM-10 | `sharp` | L374 | 0.35.4 | 0.35.6 | — | 候補あり | Node.js >=20.9、Linux x86_64 用 sharp と libvips の配布あり。glibc >=2.28 は 3 OS で充足。実行ホストの SSE4.2 と npm の optional dependencies が必要。[npm](https://registry.npmjs.org/sharp)・[Linux x64 配布](https://registry.npmjs.org/%40img%2Fsharp-linux-x64/0.35.6)・[公式要件](https://sharp.pixelplumbing.com/install/) |
| NPM-11 | `minimist` | L375 | 1.2.8 | 1.2.8 | — | 更新なし | OS・CPU 指定なし。[npm](https://registry.npmjs.org/minimist) |
| NPM-12 | `textlint` | L376 | 15.8.0 | 15.8.0 | 16.1.4 | 候補あり | 16 系は Node.js >=22.12。組み込みプラグインの ESM 化と Markdown AST の変更があり、日本語プリセットを使う既存設定の確認が残る。[npm](https://registry.npmjs.org/textlint)・[16 系移行ガイド](https://textlint.org/blog/2026/11/15/textlint-16) |
| NPM-13 | `textlint-rule-preset-ja-technical-writing` | L377 | 12.0.2 | 12.1.0 | — | 候補あり | `@textlint/module-interop` が 14 系から 16 系に更新。既存 textlint と NPM-12 の移行候補で、対象の設定と日本語文書による確認が残る。[npm](https://registry.npmjs.org/textlint-rule-preset-ja-technical-writing/12.1.0) |
| NPM-14 | `textlint-rule-preset-ja-spacing` | L378 | 3.0.3 | 3.1.0 | — | 候補あり | 収録するルールも 3.1 系。OS・CPU 指定なし。[npm](https://registry.npmjs.org/textlint-rule-preset-ja-spacing/3.1.0) |

Chrome は Dockerfile がダウンロードを抑止して別途配置します。調査時点の Stable は 158.0.8127.107 です。158.0.8127.88、158.0.8127.91 および Stable の Linux x64 配布を確認しました。共通 Chrome の更新時は、現行系列の Puppeteer 対応版 158.0.8127.88 を起点に、Stable との組み合わせや Marp の PDF、Mermaid の SVG を確認する作業が残ります。公開サポート対象の Linux ディストリビューションには Oracle Linux の明記がありません。[Dockerfile](../../../src/Dockerfile#L642-L678)・[Chrome Stable](https://googlechromelabs.github.io/chrome-for-testing/last-known-good-versions-with-downloads.json)・[Chrome 配布一覧](https://googlechromelabs.github.io/chrome-for-testing/known-good-versions-with-downloads.json)・[Puppeteer システム要件](https://pptr.dev/guides/system-requirements)

## Python グローバルパッケージ

確認日 2026-12-06 JST。全行とも OL8・OL9・OL10 共通。既定の Python 3.12 を使用します。[Dockerfile 413–433 行](../../../src/Dockerfile#L413-L433) のインストール指定を比較元とします。各行の定義欄は同ファイルの行番号です。PyPI の安定版から取り下げ済みファイルとプレリリースを除外し、行の配布版に Linux x86_64 を対象とする wheel または共通 wheel があることを確認しました。下限指定と未固定の行は PyPI の配布版を示し、既存イメージの導入版を「導入版不明」とします。

| ID | パッケージ | 定義 | 固定版・指定 | 現行系列の最新安定版 | 上位安定系列または指定に該当する最新安定版 | 3 OS 共通判定 | 適用条件と出典 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| PIP-01 | `pip` | L413–419 | 26.2.2 | 26.3 | — | 候補あり | Python >=3.10、共通 wheel。wheel URL・SHA256 と `WHEEL_PKG_DIR` 配置を合わせ、既定 pip と新規 venv の CA 信頼検証が残る。26.3 の同梱 certifi は 2026.10.23。[PyPI](https://pypi.org/pypi/pip/26.3/json)・[変更履歴](https://pip.pypa.io/en/stable/news/#v26-3) |
| PIP-02 | `certifi` | L421 | >=2026.10.19 | — | 2026.11.20 | 導入版不明 | Python >=3.7、共通 wheel。pip の同梱 certifi とは独立した指定。[PyPI](https://pypi.org/pypi/certifi/json) |
| PIP-03 | `gcovr` | L422 | 未固定 | — | 8.9 | 導入版不明 | Python >=3.10、共通 wheel。lxml 6.2.1 に Python 3.12 用 manylinux x86_64 wheel あり。OS の gcov を使った実行確認が残る。[PyPI](https://pypi.org/pypi/gcovr/json)・[lxml](https://pypi.org/pypi/lxml/6.2.1/json) |
| PIP-04 | `hjson` | L423 | 未固定 | — | 3.1.0 | 導入版不明 | Python 3 用共通 wheel。[PyPI](https://pypi.org/pypi/hjson/json) |
| PIP-05 | `libclang` | L424 | 18.1.1 | 18.1.1 | — | 更新なし | `manylinux2010_x86_64` wheel に `libclang.so` 同梱。PyPI の独立した `clang` パッケージや OS の LLVM RPM は別配布物。[PyPI](https://pypi.org/pypi/libclang/json) |
| PIP-06 | `markitdown[all]` | L425 | 未固定 | — | 0.1.10 | 導入版不明 | Python >=3.10,<3.15、共通 wheel。`all` が要求する `azure-ai-contentunderstanding>=1.2.0b3` はその時点で 1.2.0b3 のみ。magika・ONNX Runtime・pandas に glibc 2.28 対応の Linux x86_64 wheel あり。全形式の依存解決と動作確認が残る。[PyPI](https://pypi.org/pypi/markitdown/json)・[Azure 依存](https://pypi.org/pypi/azure-ai-contentunderstanding/json)・[magika](https://pypi.org/pypi/magika/json)・[ONNX Runtime](https://pypi.org/pypi/onnxruntime/json)・[pandas](https://pypi.org/pypi/pandas/json) |
| PIP-07 | `mkdocs` | L426 | 1.6.1 | 1.6.1 | — | 更新なし | Python >=3.8、共通 wheel。[PyPI](https://pypi.org/pypi/mkdocs/json) |
| PIP-08 | `mkdocs-material` | L427 | 9.7.7 | 9.8.2 | — | 候補あり | Python >=3.11、共通 wheel、MkDocs >=1.6,<2 のため固定 1.6.1 と整合。9.8 で PyMdown Extensions 等の下限変更、9.8.2 で privacy プラグインの修正。既存のサイト構成での動作確認が残る。[PyPI](https://pypi.org/pypi/mkdocs-material/9.8.2/json)・[9.8.0 リリース](https://github.com/squidfunk/mkdocs-material/releases/tag/9.8.0)・[9.8.2 リリース](https://github.com/squidfunk/mkdocs-material/releases/tag/9.8.2) |
| PIP-09 | `markdown-callouts` | L428 | 0.4.0 | 0.4.0 | — | 更新なし | Python >=3.8、共通 wheel、Markdown >=3.3.3。[PyPI](https://pypi.org/pypi/markdown-callouts/json) |
| PIP-10 | `mkdocs-awesome-nav` | L429 | 3.3.0 | 3.3.0 | — | 更新なし | Python >=3.10、共通 wheel、MkDocs >=1.6.0。[PyPI](https://pypi.org/pypi/mkdocs-awesome-nav/json) |
| PIP-11 | `podman-compose` | L430 | 未固定 | — | 1.6.0 | 導入版不明 | Python >=3.9、共通 wheel。上流は Podman >=3.4 で 1.x を案内。既存の Compose 構成での動作確認が残る。[PyPI](https://pypi.org/pypi/podman-compose/json)・[公式要件](https://github.com/containers/podman-compose/tree/v1.6.0#versions) |
| PIP-12 | `pytest` | L431 | 未固定 | — | 9.2.0 | 導入版不明 | Python >=3.10、共通 wheel。既存テスト設定とプラグインを含む実行確認が残る。[PyPI](https://pypi.org/pypi/pytest/json) |
| PIP-13 | `pytest-cov` | L432 | 未固定 | — | 7.1.0 | 導入版不明 | Python >=3.9、共通 wheel。pytest >=7、coverage >=7.10.6。coverage 7.18.0 は Python 3.12 用 manylinux x86_64 wheel あり。既存カバレッジ設定での確認が残る。[PyPI](https://pypi.org/pypi/pytest-cov/json)・[coverage](https://pypi.org/pypi/coverage/7.18.0/json) |
| PIP-14 | `yamllint` | L433 | 1.38.0 | 1.38.0 | — | 更新なし | Python >=3.10、共通 wheel。固定版が CI の検証条件にも記載される。[PyPI](https://pypi.org/pypi/yamllint/json)・[CI](../../../.github/workflows/build-and-publish.yml#L426) |

`pymdown-extensions` と `watchdog` は、Dockerfile のコメントに記載される推移的依存です。固定版や直接指定の集計には含めません。[Dockerfile](../../../src/Dockerfile#L407-L408)・[MkDocs メタデータ](https://pypi.org/pypi/mkdocs/1.6.1/json)・[MkDocs Material メタデータ](https://pypi.org/pypi/mkdocs-material/9.8.2/json)

## ディストリビューション RPM、モジュール、グループ

確認日 2026-12-06 JST。対象は `9c3c979` の x86_64／noarch の直接指定です。定義欄の D は [Dockerfile](../../../src/Dockerfile)、G は [Git インストーラー](../../../src/install-git.sh) の行番号です。Git で再指定する `libcurl-devel` と `openssl-devel` は各 OS で 1 件とし、Git だけが指定する RPM も含めました。OL8/OL9 の `nodejs:24` と OL10 の NodeSource 24 は `nodejs` の取得条件です。 `container-tools` は OL8 のモジュール導入 1 件、`Development Tools` は各 OS でグループ 1 件です。

パッケージ欄は公開メタデータで確認した最新の RPM EVR を記載します。epoch が 0 の場合は省略しました。未固定の既存導入版は不明です。実際の導入版はベースの状態、モジュール、依存解決、Mirrorlist の同期時点に左右されます。コンテナの操作、ビルド、インスタンス化は行っていません。

| 判定 | OL8 | OL9 | OL10 |
| --- | ---: | ---: | ---: |
| 候補あり | 3 | 5 | 4 |
| 更新なし | 0 | 0 | 0 |
| 更新不可 | 0 | 0 | 0 |
| 確認不能 | 0 | 0 | 0 |
| 導入版不明 | 124 | 116 | 115 |
| グループ | 1 | 1 | 1 |
| 対象計 | 128 | 122 | 120 |

### 系列と適用条件

- `ca-certificates` の下限は `2026.2.92_v9.0.319` です。掲載の公開版は各 OS で条件を満たします。既存の RPM が条件を満たす場合、`dnf install` だけではアップグレードを保証しません。
- `java-21-openjdk` と `java-21-openjdk-devel` は 21 系、`dotnet-sdk-10.0` は 10.0 系、`python3.12-pip` は Python 3.12 用です。コンテナは Java 21、Python 3.12 を検証しており、系列移行には定義と検証条件の見直しが必要です。
- `ffmpeg` は OL8/OL10 の指定、`ffmpeg-free` は OL9 の指定です。 `zlib-devel` は OL10 で `zlib-ng-compat-devel` の仮想提供を使います。
- OL10 の `oracle-epel-release-el10-1.0-9.el10` の有効なリポジトリ定義は `ol10_u2_developer_EPEL` でした。OL10.3 用 EPEL も公開されています。表は現行のリポジトリ設定を使用します。 [Oracle EPEL リリース RPM](https://yum.oracle.com/repo/OracleLinux/OL10/baseos/latest/x86_64/getPackage/oracle-epel-release-el10-1.0-9.el10.x86_64.rpm)
- OL10 の Oracle AppStream にも `nodejs24` と `nodejs26` があり、`nodejs26` の公開版は `1:26.13.1-1.0.1.el10_3` です。配布元の変更を伴うため、表の移行候補には現行と同じ NodeSource を記載します。
- RPM Fusion リリース RPM は定義の URL から取得して RPM ヘッダーを確認しました。OL10 では既定の EPEL 設定に続き `rpm -Uvh --nodeps` で導入します。配布リリース RPM の有効な設定は Free Updates でした。
- OL10 の `npm` は NodeSource RPM の仮想提供です。現行公開 Node.js 24 と移行先 Node.js 26 の x86_64 RPM に同梱された npm はいずれも 11.21.3 でした。 [Node.js 24 RPM](https://rpm.nodesource.com/pub_24.x/nodistro/nodejs/x86_64/nodejs-24.23.0-1nodesource.x86_64.rpm)、[Node.js 26 RPM](https://rpm.nodesource.com/pub_26.x/nodistro/nodejs/x86_64/nodejs-26.14.0-1nodesource.x86_64.rpm)

| 上位系列の公開 RPM | OL8 | OL9 | OL10 |
| --- | --- | --- | --- |
| `nodejs` | 1:26.13.1-1.module+el8.10.0+91170+67aa4e2d（8-appstream） | 1:26.13.1-1.module+el9.9.0+91162+7924e108（9-appstream） | 2:26.14.0-1nodesource（10-nodesource26） |
| `npm` | 1:11.20.0-1.26.13.1.1.module+el8.10.0+91170+67aa4e2d（8-appstream） | 1:11.20.0-1.26.13.1.1.module+el9.9.0+91162+7924e108（9-appstream） | `nodejs` 2:26.14.0-1nodesource（10-nodesource26） 同梱 npm 11.21.3 |
| `java-25-openjdk` | 該当 RPM なし | 1:25.0.5.1.2-1.1.0.1.el9（9-appstream） | 1:25.0.5.1.2-1.1.0.1.el10（10-appstream） |
| `java-25-openjdk-devel` | 該当 RPM なし | 1:25.0.5.1.2-1.1.0.1.el9（9-appstream） | 1:25.0.5.1.2-1.1.0.1.el10（10-appstream） |
| `dotnet-sdk-11.0` | 11.0.100-1.0.1.el8_10（8-appstream） | 11.0.100-1.0.1.el9_9（9-appstream） | 11.0.100-1.0.1.el10_3（10-appstream） |

### 公開 RPM 一覧

版に続く識別子は出典表に対応します。★ は系列変更の候補あり、Development Tools はグループ、その他の公開版のあるセルは導入版不明です。

| 直接指定 | 定義 | OL8 公開版 | OL9 公開版 | OL10 公開版 |
| --- | --- | --- | --- | --- |
| `abattis-cantarell-fonts` | D205 | 0.0.25-6.el8（8-appstream） | 対象外 | 対象外 |
| `adwaita-cursor-theme` | D95 | 3.28.0-3.el8（8-appstream） | 40.1.1-3.el9（9-appstream） | 46.0-3.el10（10-appstream） |
| `adwaita-icon-theme` | D96 | 3.28.0-3.el8（8-appstream） | 40.1.1-3.el9（9-appstream） | 46.0-3.el10（10-appstream） |
| `at-spi2-atk` | D97 | 2.26.2-1.el8（8-appstream） | 2.38.0-4.el9（9-appstream） | 2.56.1-1.el10（10-appstream） |
| `at-spi2-core` | D98 | 2.28.0-1.el8（8-appstream） | 2.40.3-1.el9（9-appstream） | 2.56.1-1.el10（10-appstream） |
| `bash-completion` | G33 | 1:2.7-5.el8（8-base） | 1:2.11-5.el9（9-base） | 1:2.11-16.el10（10-base） |
| `bc` | D99 | 1.07.1-5.el8（8-base） | 1.07.1-14.el9（9-base） | 1.07.1-23.el10（10-base） |
| `binutils-devel` | D100 | 2.30-128.0.1.el8_10（8-appstream） | 2.35.2-72.0.1.el9（9-appstream） | 2.41-66.0.1.el10_3（10-appstream） |
| `bubblewrap` | D101 | 0.4.0-3.el8_10（8-base） | 0.6.3-1.el9_9.1（9-base） | 0.10.0-5.el10_2（10-base） |
| `ca-certificates` | D54 | 2026.2.92_v9.0.319-81.3.el8_10（8-base） | 2026.2.92_v9.0.319-90.3.el9_8（9-base） | 2026.2.92_v9.0.319-100.3.el10_2（10-base） |
| `cairo-gobject` | D102 | 1.15.12-6.el8（8-appstream） | 1.17.4-7.el9（9-appstream） | 1.18.2-3.el10（10-appstream） |
| `cmake` | D103 | 3.26.5-2.el8（8-appstream） | 3.31.8-3.el9（9-appstream） | 3.31.8-1.el10（10-appstream） |
| `colord-libs` | D104 | 1.4.2-1.el8（8-appstream） | 1.4.5-6.el9_6（9-appstream） | 1.4.7-6.el10（10-appstream） |
| `container-tools` | D78 | `container-tools:ol8/common`（既定。参考 `podman` 4:4.9.4-39.0.1.module+el8.10.0+91134+c49258a9）（8-appstream modulemd） | 対象外 | 対象外 |
| `dconf` | D105 | 0.28.0-4.0.1.el8（8-appstream） | 0.40.0-6.el9（9-appstream） | 0.40.0-17.el10（10-appstream） |
| `dejavu-fonts-common` | D206 | 2.35-7.el8（8-base） | 対象外 | 対象外 |
| `dejavu-sans-mono-fonts` | D106 | 2.35-7.el8（8-base） | 2.37-18.el9（9-base） | 2.37-25.el10（10-base） |
| `desktop-file-utils` | D107 | 0.26-1.el8（8-appstream） | 0.26-6.el9（9-appstream） | 0.26-15.el10_1（10-appstream） |
| `Development Tools` | D76 | 提供あり（ID `development`）（8-appstream comps） | 提供あり（ID `development`）（9-appstream comps） | 提供あり（ID `development`）（10-appstream comps） |
| `dnf-plugins-core` | D64 | 4.0.21-25.0.1.el8（8-base） | 4.3.0-27.0.1.el9（9-base） | 4.7.0-12.0.1.el10（10-base） |
| `dotnet-sdk-10.0` | D108 | ★ 10.0.115-1.0.1.el8_10（8-appstream） | ★ 10.0.115-1.0.1.el9_9（9-appstream） | ★ 10.0.115-1.0.1.el10_3（10-appstream） |
| `elfutils-devel` | D109 | 0.190-2.el8（8-base） | 0.195-1.el9（9-appstream） | 0.195-1.el10（10-appstream） |
| `expat-devel` | G33 | 2.5.0-10.el8_10（8-base） | 2.5.0-9.el9_9.8（9-appstream） | 2.7.3-2.el10_3.8（10-appstream） |
| `expect` | D110 | 5.45.4-5.el8（8-base） | 5.45.4-16.0.1.el9（9-appstream） | 5.45.4-25.el10（10-appstream） |
| `ffmpeg` | D111 | 4.4.8-1.el8（8-fusion-updates） | 対象外 | 7.1.5-1.el10（10-fusion-updates） |
| `ffmpeg-free` | D111 | 対象外 | 7.1.5-3.el9（9-epel） | 対象外 |
| `fuse-overlayfs` | D82 | 1.13-1.module+el8.10.0+91134+c49258a9（8-appstream） | 1.17-1.el9（9-appstream） | 1.17-1.el10（10-appstream） |
| `gettext-devel` | G33 | 0.19.8.1-17.el8（8-base） | 0.21-8.el9（9-appstream） | 0.22.5-6.el10（10-appstream） |
| `glib-networking` | D112 | 2.56.1-1.1.el8（8-base） | 2.68.3-3.el9_9.1（9-base） | 2.80.0-3.el10_3.4（10-base） |
| `glibc-langpack-ja` | D113 | 2.28-251.0.5.el8_10.53（8-base） | 2.34-290.0.1.el9_9（9-base） | 2.39-147.0.1.el10_3（10-base） |
| `glibc-static` | D114 | 2.28-251.0.5.el8_10.53（8-crb） | 2.34-290.0.1.el9_9（9-crb） | 2.39-147.0.1.el10_3（10-crb） |
| `google-noto-sans-cjk-fonts` | D220 | 対象外 | 対象外 | 1:2.004-9.el10（10-appstream） |
| `google-noto-sans-cjk-ttc-fonts` | D215 | 対象外 | 20230817-2.el9（9-appstream） | 対象外 |
| `gsettings-desktop-schemas` | D115 | 3.32.0-6.el8（8-base） | 40.0-8.el9_7（9-base） | 47.1-4.el10（10-base） |
| `gtk3` | D116 | 3.22.30-13.el8_10（8-appstream） | 3.24.31-11.el9（9-appstream） | 3.24.43-5.el10（10-appstream） |
| `hwdata` | D117 | 0.314-8.22.el8（8-base） | 0.348-9.24.el9（9-base） | 0.379-10.10.el10（10-base） |
| `java-21-openjdk` | D197 / D210 / D217 | 1:21.0.13.1.2-1.1.0.1.el8（8-appstream） | ★ 1:21.0.13.1.2-1.2.0.1.el9（9-appstream） | ★ 1:21.0.13.1.2-1.2.0.1.el10（10-appstream） |
| `java-21-openjdk-devel` | D197 / D210 / D217 | 1:21.0.13.1.2-1.1.0.1.el8（8-appstream） | ★ 1:21.0.13.1.2-1.2.0.1.el9（9-appstream） | ★ 1:21.0.13.1.2-1.2.0.1.el10（10-appstream） |
| `jq` | D119 | 1.6-12.el8_10（8-appstream） | 1.6-21.el9_9（9-appstream） | 1.7.1-13.el10_3（10-base） |
| `json-glib` | D120 | 1.4.4-2.el8_10（8-base） | 1.6.6-1.el9_9.1（9-base） | 1.8.0-6.el10_3（10-base） |
| `kernel-headers` | D121 | 4.18.0-553.193.1.el8_10（8-base） | 5.14.0-741.29.1.el9_9（9-appstream） | 6.12.0-264.22.1.el10_3（10-appstream） |
| `libcap` | D126 | 2.48-6.el8_10.1（8-base） | 2.48-10.el9_8.1（9-base） | 2.69-7.el10_2.1（10-base） |
| `libcurl-devel` | D127/G33 | 7.61.1-34.el8_10.21（8-base） | 7.76.1-44.el9_9.1（9-appstream） | 8.12.1-9.el10_3（10-appstream） |
| `libdrm` | D128 | 2.4.115-2.el8（8-appstream） | 2.4.128-1.el9（9-base） | 2.4.128-1.el10（10-base） |
| `libedit-devel` | D129 | 3.1-23.20170329cvs.el8（8-crb） | 3.1-39.20210216cvs.el9（9-appstream） | 3.1-52.20230828cvs.el10（10-appstream） |
| `libepoxy` | D130 | 1.5.8-1.el8（8-appstream） | 1.5.5-4.el9（9-appstream） | 1.5.10-10.el10（10-appstream） |
| `liberation-fonts` | D131 | 1:2.00.3-7.el8（8-base） | 1:2.1.3-5.el9（9-appstream） | 1:2.1.5-11.el10（10-appstream） |
| `liberation-fonts-common` | D132 | 1:2.00.3-7.el8（8-base） | 1:2.1.3-5.el9（9-appstream） | 1:2.1.5-11.el10（10-appstream） |
| `liberation-mono-fonts` | D133 | 1:2.00.3-7.el8（8-base） | 1:2.1.3-5.el9（9-appstream） | 1:2.1.5-11.el10（10-appstream） |
| `liberation-sans-fonts` | D134 | 1:2.00.3-7.el8（8-base） | 1:2.1.3-5.el9（9-appstream） | 1:2.1.5-11.el10（10-appstream） |
| `liberation-serif-fonts` | D135 | 1:2.00.3-7.el8（8-base） | 1:2.1.3-5.el9（9-appstream） | 1:2.1.5-11.el10（10-appstream） |
| `libGL` | D122 | `libglvnd-glx` 1:1.3.4-2.el8（8-appstream） | `libglvnd-glx` 1:1.3.4-1.el9（9-appstream） | `libglvnd-glx` 1:1.7.0-7.el10（10-appstream） |
| `libgusb` | D136 | 0.3.0-1.el8（8-base） | 0.3.8-2.el9（9-base） | 0.4.9-4.el10（10-base） |
| `libmodman` | D202 | 2.0.1-17.el8（8-base） | 対象外 | 対象外 |
| `libpciaccess` | D137 | 0.14-1.el8（8-base） | 0.16-7.el9（9-base） | 0.16-16.el10（10-base） |
| `libproxy` | D138 | 0.4.15-5.5.el8_10（8-base） | 0.4.15-35.el9（9-base） | 0.5.5-4.el10（10-base） |
| `libsoup` | D203 | 2.62.3-19.el8_10（8-base） | 対象外 | 対象外 |
| `libssh-devel` | D118 | 0.9.6-17.el8_10（8-appstream） | 0.10.4-19.el9_8（9-appstream） | 0.12.2-2.el10（10-appstream） |
| `libstdc++-static` | D139 | 8.5.0-31.0.1.el8_10（8-crb） | 11.5.0-17.0.1.el9_9（9-crb） | 14.4.1-5.0.1.el10_3（10-crb） |
| `libwayland-client` | D140 | 1.21.0-1.el8（8-appstream） | 1.21.0-1.el9（9-appstream） | 1.25.0-1.el10（10-appstream） |
| `libwayland-cursor` | D141 | 1.21.0-1.el8（8-appstream） | 1.21.0-1.el9（9-appstream） | 1.25.0-1.el10（10-appstream） |
| `libwayland-egl` | D142 | 1.21.0-1.el8（8-appstream） | 1.21.0-1.el9（9-appstream） | 1.25.0-1.el10（10-appstream） |
| `libwayland-server` | D143 | 1.21.0-1.el8（8-appstream） | 1.21.0-1.el9（9-appstream） | 1.25.0-1.el10（10-appstream） |
| `libX11-devel` | D123 | 1.6.8-10.el8_10（8-appstream） | 1.8.12-1.el9_9.1（9-appstream） | 1.8.13-1.el10_3.1（10-appstream） |
| `libxkbcommon` | D144 | 0.9.1-1.el8（8-appstream） | 1.0.3-4.el9（9-appstream） | 1.7.0-4.el10（10-appstream） |
| `libxshmfence` | D145 | 1.3-2.el8（8-appstream） | 1.3-10.el9（9-appstream） | 1.3.2-5.el10（10-appstream） |
| `libXt-devel` | D124 | 1.1.5-12.el8（8-appstream） | 1.2.0-6.el9（9-appstream） | 1.3.0-5.el10（10-appstream） |
| `libXtst` | D125 | 1.2.3-8.el8_10（8-appstream） | 1.2.3-16.el9_9.1（9-appstream） | 1.2.4-8.el10_3.1（10-appstream） |
| `llvm-compat-libs` | D201 | 17.0.6-3.0.1.module+el8.10.0+90583+7e562d96（8-appstream） | 対象外 | 対象外 |
| `lsof` | D146 | 4.93.2-1.el8（8-base） | 4.94.0-4.el9（9-base） | 4.98.0-7.el10（10-base） |
| `man-db` | D147 | 2.7.6.1-18.el8（8-base） | 2.9.3-9.el9（9-base） | 2.12.0-10.el10（10-base） |
| `man-pages` | D148 | 4.15-7.el8（8-base） | 6.04-10.el9_8（9-base） | 6.06-13.el10_2（10-base） |
| `mesa-libgbm` | D149 | 23.1.4-4.el8_10（8-appstream） | 26.1.1-1.el9（9-appstream） | 26.1.1-2.el10（10-appstream） |
| `mesa-vulkan-drivers` | D150 | 23.1.4-4.el8_10（8-appstream） | 26.1.1-1.el9（9-appstream） | 26.1.1-2.el10（10-appstream） |
| `ninja-build` | D151 | 1.8.2-1.el8（8-crb） | 1.10.2-6.el9（9-crb） | 1.11.1-9.el10（10-crb） |
| `nkf` | D152 | 1:2.1.4-8.el8（8-crb） | 1:2.1.4-23.el9（9-epel） | 1:2.1.4-35.el10_1（10-epel2） |
| `nmap-ncat` | D153 | 2:7.92-2.el8_10（8-appstream） | 3:7.92-5.el9（9-appstream） | 4:7.92-5.el10（10-appstream） |
| `nodejs` | D154 | ★ 1:24.21.0-1.0.1.module+el8.10.0+91164+5b23d317（8-appstream） | ★ 1:24.22.3-1.module+el9.9.0+91161+74a67318（9-appstream） | ★ 2:24.23.0-1nodesource（10-nodesource） |
| `npm` | D155 | ★ 1:11.19.0-1.24.21.0.1.0.1.module+el8.10.0+91164+5b23d317（8-appstream） | ★ 1:11.19.1-1.24.22.3.1.module+el9.9.0+91161+74a67318（9-appstream） | `nodejs` 2:24.23.0-1nodesource 同梱 npm 11.21.3（10-nodesource） |
| `openssh` | D156 | 8.0p1-35.0.1.el8_10（8-base） | 9.9p1-17.0.1.el9_9（9-base） | 9.9p1-34.0.1.el10_3（10-base） |
| `openssh-clients` | D157 | 8.0p1-35.0.1.el8_10（8-base） | 9.9p1-17.0.1.el9_9（9-base） | 9.9p1-34.0.1.el10_3（10-base） |
| `openssh-server` | D158 | 8.0p1-35.0.1.el8_10（8-base） | 9.9p1-17.0.1.el9_9（9-base） | 9.9p1-34.0.1.el10_3（10-base） |
| `openssl-devel` | D159/G33 | 1:1.1.1k-19.el8_10（8-base） | 1:3.5.9-1.0.1.el9_9（9-appstream） | 1:3.5.9-1.0.1.el10_3（10-appstream） |
| `oracle-epel-release-el10` | D63 | 対象外 | 対象外 | 1.0-9.el10（10-base） |
| `oracle-epel-release-el8` | D63 | 1.0-5.el8（8-base） | 対象外 | 対象外 |
| `oracle-epel-release-el9` | D63 | 対象外 | 1.0-1.el9（9-base） | 対象外 |
| `pcre2-devel` | G34 | 10.32-4.el8_10（8-base） | 10.40-7.0.1.el9_8（9-appstream） | 10.44-1.5.0.1.el10_2（10-appstream） |
| `perl-Compress-Raw-Bzip2` | D160 | 2.081-1.el8（8-appstream） | 2.101-5.el9（9-appstream） | 2.212-512.el10（10-appstream） |
| `perl-Compress-Raw-Zlib` | D161 | 2.081-1.el8（8-appstream） | 2.101-5.el9（9-appstream） | 2.212-513.el10（10-appstream） |
| `perl-Data-Dumper` | D162 | 2.167-399.el8（8-base） | 2.174-462.el9（9-appstream） | 2.189-512.el10（10-appstream） |
| `perl-Digest-MD5` | D163 | 2.55-396.el8（8-appstream） | 2.58-4.el9（9-appstream） | 2.59-6.el10（10-appstream） |
| `perl-Digest-SHA` | D164 | 1:6.02-1.el8（8-appstream） | 1:6.02-461.el9（9-appstream） | 1:6.04-512.el10（10-appstream） |
| `perl-Encode` | D165 | 4:2.97-3.el8（8-base） | 4:3.08-462.el9（9-appstream） | 4:3.21-511.el10（10-appstream） |
| `perl-Env` | D166 | 1.04-395.el8（8-appstream） | 1.04-460.el9（9-appstream） | 1.06-511.el10（10-appstream） |
| `perl-Errno` | D167 | 1.28-423.el8_10.1（8-base） | 1.30-484.el9_8（9-appstream） | 1.38-515.el10_2（10-appstream） |
| `perl-FindBin` | D214 / D219 | 対象外 | 1.51-484.el9_8（9-appstream） | 1.54-515.el10_2（10-appstream） |
| `perl-interpreter` | D178 | 4:5.26.3-423.el8_10.1（8-base） | 4:5.32.1-484.el9_8（9-appstream） | 4:5.40.2-515.el10_2（10-appstream） |
| `perl-IO` | D168 | 1.38-423.el8_10.1（8-base） | 1.43-484.el9_8（9-appstream） | 1.55-515.el10_2（10-appstream） |
| `perl-IPC-Cmd` | D169 | 2:1.02-1.el8（8-appstream） | 2:1.04-461.el9（9-appstream） | 2:1.04-512.el10（10-appstream） |
| `perl-libs` | D179 | 4:5.26.3-423.el8_10.1（8-base） | 4:5.32.1-484.el9_8（9-appstream） | 4:5.40.2-515.el10_2（10-appstream） |
| `perl-macros` | D207 | 4:5.26.3-423.el8_10.1（8-base） | 対象外 | 対象外 |
| `perl-MIME-Base64` | D170 | 3.15-396.el8（8-base） | 3.16-4.el9（9-appstream） | 3.16-511.el10（10-appstream） |
| `perl-PathTools` | D171 | 3.74-1.el8（8-base） | 3.78-461.el9（9-appstream） | 3.91-512.el10（10-appstream） |
| `perl-Scalar-List-Utils` | D172 | 3:1.49-2.el8（8-base） | 4:1.56-462.el9（9-appstream） | 5:1.63-511.el10（10-appstream） |
| `perl-Socket` | D173 | 4:2.027-3.el8（8-base） | 4:2.031-4.el9（9-appstream） | 4:2.038-511.el10（10-appstream） |
| `perl-Storable` | D174 | 1:3.11-3.el8（8-base） | 1:3.21-460.el9（9-appstream） | 1:3.32-511.el10（10-appstream） |
| `perl-Sys-Syslog` | D175 | 0.35-397.el8（8-appstream） | 0.36-461.el9（9-appstream） | 0.36-512.el10（10-appstream） |
| `perl-threads` | D180 | 1:2.21-2.el8（8-base） | 1:2.25-460.el9（9-appstream） | 1:2.40-511.el10（10-appstream） |
| `perl-threads-shared` | D181 | 1.58-2.el8（8-base） | 1.61-460.el9（9-appstream） | 1.69-511.el10（10-appstream） |
| `perl-Time-Piece` | D176 | 1.31-423.el8_10.1（8-appstream） | 1.3401-484.el9_8（9-appstream） | 1.3401-515.el10_2（10-appstream） |
| `perl-Unicode-Normalize` | D177 | 1.25-396.el8（8-base） | 1.27-461.el9（9-appstream） | 1.32-511.el10（10-appstream） |
| `platform-python` | D198 | 3.6.8-82.0.1.el8_10（8-base） | 対象外 | 対象外 |
| `podman` | D80 | 対象外 | 6:5.8.5-5.0.1.el9_9（9-appstream） | 7:6.1.4-1.0.1.el10_3（10-appstream） |
| `podman-docker` | D82 | 4:4.9.4-39.0.1.module+el8.10.0+91134+c49258a9（8-appstream） | 6:5.8.5-5.0.1.el9_9（9-appstream） | 7:6.1.4-1.0.1.el10_3（10-appstream） |
| `python-unversioned-command` | D213 | 対象外 | 3.9.25-17.0.1.el9_9（9-appstream） | 対象外 |
| `python3-libs` | D199 | 3.6.8-82.0.1.el8_10（8-base） | 対象外 | 対象外 |
| `python3-pip` | D211 / D218 | 対象外 | 21.3.1-2.el9_8（9-appstream） | 23.3.2-11.el10_2（10-appstream） |
| `python3.12-pip` | D200 / D212 | 23.2.1-4.el8（8-appstream） | 23.2.1-5.el9（9-appstream） | 対象外 |
| `readline-devel` | D182 | 7.0-10.el8（8-base） | 8.1-4.el9（9-appstream） | 8.2-11.el10（10-appstream） |
| `rest` | D204 | 0.8.1-3.el8_10（8-appstream） | 対象外 | 対象外 |
| `rpmfusion-free-release` | D72/D74 | 8-0.1（[R8](https://download1.rpmfusion.org/free/el/rpmfusion-free-release-8.noarch.rpm)） | 9-1（[R9](https://download1.rpmfusion.org/free/el/rpmfusion-free-release-9.noarch.rpm)） | 10-1（[R10](https://download1.rpmfusion.org/free/el/rpmfusion-free-release-10.noarch.rpm)） |
| `rsync` | D183 | 3.1.3-30.el8_10（8-base） | 3.2.7-4.el9_9（9-base） | 3.5.0-4.el10_3（10-base） |
| `shadow-utils` | D82 | 2:4.6-23.el8_10（8-base） | 2:4.9-17.el9（9-base） | 2:4.15.0-13.el10（10-base） |
| `slirp4netns` | D82 | 1.2.3-1.module+el8.10.0+91134+c49258a9（8-appstream） | 1.3.4-1.el9（9-appstream） | 1.3.4-1.el10（10-appstream） |
| `sudo` | D184 | 1.9.5p2-2.0.1.el8_10（8-base） | 1.9.17p2-4.el9_9.3（9-base） | 1.9.17-10.p2.el10_3.13（10-base） |
| `sysstat` | D185 | 11.7.3-13.0.3.el8_10（8-appstream） | 12.5.4-11.0.2.el9（9-appstream） | 12.7.6-4.0.1.el10（10-appstream） |
| `systemd-devel` | D186 | 239-82.0.13.el8_10.20（8-base） | 252-79.0.1.el9_9.1（9-appstream） | 257-33.0.1.el10（10-appstream） |
| `time` | D187 | 1.9-3.el8（8-base） | 1.9-19.el9（9-base） | 1.9-25.el10（10-base） |
| `tree` | D188 | 1.7.0-15.el8（8-base） | 1.8.0-10.el9（9-base） | 2.1.0-8.el10（10-base） |
| `unzip` | D189 | 6.0-48.0.1.el8_10（8-base） | 6.0-60.el9（9-base） | 6.0-69.el10（10-base） |
| `vim-minimal` | D190 | 2:8.0.1763-34.0.1.el8_10（8-base） | 2:8.2.2637-44.0.1.el9_9（9-base） | 2:9.1.083-26.0.1.el10_3（10-base） |
| `vlgothic-fonts` | D208 | 20141206-15.el8.1（8-epel） | 対象外 | 対象外 |
| `vulkan-loader` | D192 | 1.3.283.0-1.el8_10（8-appstream） | 1.4.341.0-1.el9（9-appstream） | 1.4.341.0-1.el10（10-appstream） |
| `wget` | D191 | 1.19.5-16.0.1.el8_10（8-appstream） | 1.21.1-11.el9_8（9-appstream） | 1.24.5-8.el10_2（10-appstream） |
| `xdg-utils` | D193 | 1.1.2-5.el8（8-appstream） | 1.1.3-13.el9_6（9-appstream） | 1.2.0-4.el10（10-appstream） |
| `xkeyboard-config` | D194 | 2.28-1.el8（8-appstream） | 2.33-2.el9（9-appstream） | 2.41-3.el10（10-appstream） |
| `zlib-devel` | G34 | 1.2.11-25.el8（8-base） | 1.2.11-40.el9（9-appstream） | `zlib-ng-compat-devel` 2.2.3-3.el10_1（10-appstream） |

### 出典

各リポジトリの `repomd.xml` に示された primary XML の SHA-256 を照合し、RPM の epoch、version、release、Provides を確認しました。OL8/OL9 の AppStream では modulemd、3 OS では AppStream の comps も確認しました。件数は直接指定の名前単位です。

| 出典 ID | リポジトリ | primary 更新時刻（UTC） |
| --- | --- | --- |
| 10-addons | [repomd.xml](https://yum.oracle.com/repo/OracleLinux/OL10/addons/x86_64/repodata/repomd.xml) | 2026-11-23 13:58 |
| 10-appstream | [repomd.xml](https://yum.oracle.com/repo/OracleLinux/OL10/appstream/x86_64/repodata/repomd.xml) | 2026-12-04 17:49 |
| 10-base | [repomd.xml](https://yum.oracle.com/repo/OracleLinux/OL10/baseos/latest/x86_64/repodata/repomd.xml) | 2026-12-04 17:51 |
| 10-crb | [repomd.xml](https://yum.oracle.com/repo/OracleLinux/OL10/codeready/builder/x86_64/repodata/repomd.xml) | 2026-12-04 17:47 |
| 10-epel2 | [repomd.xml](https://yum.oracle.com/repo/OracleLinux/OL10/2/developer/EPEL/x86_64/repodata/repomd.xml) | 2026-11-10 15:57 |
| 10-epel3 | [repomd.xml](https://yum.oracle.com/repo/OracleLinux/OL10/3/developer/EPEL/x86_64/repodata/repomd.xml) | 2026-12-05 04:10 |
| 10-fusion-updates | [repomd.xml](https://download1.rpmfusion.org/free/el/updates/10/x86_64/repodata/repomd.xml) | 2026-12-04 12:25 |
| 10-nodesource | [repomd.xml](https://rpm.nodesource.com/pub_24.x/nodistro/nodejs/x86_64/repodata/repomd.xml) | 2026-11-30 23:21 |
| 10-nodesource26 | [repomd.xml](https://rpm.nodesource.com/pub_26.x/nodistro/nodejs/x86_64/repodata/repomd.xml) | 2026-11-30 23:21 |
| 8-addons | [repomd.xml](https://yum.oracle.com/repo/OracleLinux/OL8/addons/x86_64/repodata/repomd.xml) | 2026-12-03 20:06 |
| 8-appstream | [repomd.xml](https://yum.oracle.com/repo/OracleLinux/OL8/appstream/x86_64/repodata/repomd.xml) | 2026-12-04 23:58 |
| 8-base | [repomd.xml](https://yum.oracle.com/repo/OracleLinux/OL8/baseos/latest/x86_64/repodata/repomd.xml) | 2026-12-04 19:20 |
| 8-crb | [repomd.xml](https://yum.oracle.com/repo/OracleLinux/OL8/codeready/builder/x86_64/repodata/repomd.xml) | 2026-12-04 19:16 |
| 8-epel | [repomd.xml](https://yum.oracle.com/repo/OracleLinux/OL8/developer/EPEL/x86_64/repodata/repomd.xml) | 2026-12-04 03:43 |
| 8-epel_mod | [repomd.xml](https://yum.oracle.com/repo/OracleLinux/OL8/developer/EPEL/modular/x86_64/repodata/repomd.xml) | 2024-07-19 18:58 |
| 8-fusion-updates | [repomd.xml](https://download1.rpmfusion.org/free/el/updates/8/x86_64/repodata/repomd.xml) | 2026-12-04 12:20 |
| 9-addons | [repomd.xml](https://yum.oracle.com/repo/OracleLinux/OL9/addons/x86_64/repodata/repomd.xml) | 2026-12-02 20:58 |
| 9-appstream | [repomd.xml](https://yum.oracle.com/repo/OracleLinux/OL9/appstream/x86_64/repodata/repomd.xml) | 2026-12-04 18:22 |
| 9-base | [repomd.xml](https://yum.oracle.com/repo/OracleLinux/OL9/baseos/latest/x86_64/repodata/repomd.xml) | 2026-12-04 03:06 |
| 9-crb | [repomd.xml](https://yum.oracle.com/repo/OracleLinux/OL9/codeready/builder/x86_64/repodata/repomd.xml) | 2026-12-04 18:11 |
| 9-epel | [repomd.xml](https://yum.oracle.com/repo/OracleLinux/OL9/developer/EPEL/x86_64/repodata/repomd.xml) | 2026-11-12 07:41 |
| 9-fusion-updates | [repomd.xml](https://download1.rpmfusion.org/free/el/updates/9/x86_64/repodata/repomd.xml) | 2026-12-04 12:22 |

[Oracle Linux 8 公開リポジトリ](https://yum.oracle.com/oracle-linux-8.html)、[Oracle Linux 9 公開リポジトリ](https://yum.oracle.com/oracle-linux-9.html)、[Oracle Linux 10 公開リポジトリ](https://yum.oracle.com/oracle-linux-10.html)、[NodeSource 24 のリポジトリ設定](https://rpm.nodesource.com/setup_24.x)

