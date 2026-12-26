# Third-Party Component Licenses

このドキュメントは、Oracle Linux Development Container で使用されているサードパーティコンポーネントとそのライセンス情報を記載しています。

## ベースイメージとOS

### Oracle Linux 8/9/10
- **バージョン**: 8/9/10
- **ライセンス**: GPLv2 and other open source licenses
- **URL**: https://www.oracle.com/linux/
- **説明**: コンテナイメージのベースOS

## プログラミング言語とランタイム

### Node.js
- **バージョン**: 26 (OL8/9/10)
- **ライセンス**: MIT License
- **URL**: https://nodejs.org/
- **説明**: JavaScript/TypeScript ランタイム環境

### @antfu/ni
- **バージョン**: 30.6.0
- **ライセンス**: MIT License
- **URL**: https://github.com/antfu-collective/ni
- **説明**: ロックファイル等から適切な Node.js パッケージマネージャーを選択する CLI

### pnpm
- **バージョン**: 12.30.1
- **ライセンス**: MIT License
- **URL**: https://pnpm.io/
- **説明**: 高速でディスク効率の良い Node.js パッケージマネージャー

### OpenJDK (Java)
- **バージョン**: 21 (OL8 / OL9 / OL10)
- **ライセンス**: GPLv2 with Classpath Exception
- **URL**: https://openjdk.org/
- **説明**: Java 開発キットとランタイム

### .NET SDK
- **バージョン**: 10.0
- **ライセンス**: MIT License
- **URL**: https://dotnet.microsoft.com/
- **説明**: .NET 開発環境

### Python
- **バージョン**: 3.12 (OL8 / OL10) / 3.14 (OL9)
- **ライセンス**: PSF License (Python Software Foundation License)
- **URL**: https://www.python.org/
- **説明**: Python プログラミング言語

### Go
- **バージョン**: 1.27.5 (OL8 / OL9 / OL10)
- **ライセンス**: BSD 3-Clause License
- **URL**: https://go.dev/
- **配布元**: https://go.dev/dl/go1.27.5.linux-amd64.tar.gz
- **同梱ライセンス**: `/usr/local/go/LICENSE`
- **説明**: 公式バイナリから導入する Go ツールチェーン。Go 自身のテスト類は除去

## リポジトリ操作ツール

### Git

- **バージョン**: 2.56.1 (OL8/9/10 共通)
- **ライセンス**: GPL-2.0-only (一部の同梱コンポーネントは独自のライセンス)
- **URL**: https://git-scm.com/
- **ソース**: https://www.kernel.org/pub/software/scm/git/git-2.56.1.tar.xz
- **同梱ライセンス**: `/usr/local/share/doc/git/COPYING`
- **説明**: 公式ソースから導入する分散バージョン管理ツール。Bash 補完と公式 man ページも同版を使用

## Python パッケージ

### hjson
- **バージョン**: 3.1.0
- **ライセンス**: MIT License
- **URL**: https://github.com/hjson/hjson-py
- **説明**: Human JSON パーサー

### gcovr
- **バージョン**: 8.9
- **ライセンス**: BSD 3-Clause License
- **URL**: https://github.com/gcovr/gcovr
- **説明**: コードカバレッジレポートツール

### pytest
- **バージョン**: 9.2.0
- **ライセンス**: MIT License
- **URL**: https://github.com/pytest-dev/pytest
- **説明**: Python テストフレームワーク

### pytest-cov
- **バージョン**: 7.1.0
- **ライセンス**: MIT License
- **URL**: https://github.com/pytest-dev/pytest-cov
- **説明**: pytest 向けカバレッジ計測プラグイン

### yamllint
- **バージョン**: 1.38.0
- **ライセンス**: GPL-3.0-or-later
- **URL**: https://github.com/adrienverge/yamllint
- **説明**: YAML ファイルの構文・スタイルチェッカー

### libclang
- **バージョン**: 18.1.1
- **ライセンス**: Apache License 2.0 with LLVM Exceptions
- **URL**: https://github.com/sighingnow/libclang
- **説明**: Clang Python Bindings (`clang.cindex`) と、同梱の libclang 共有ライブラリ。PyPI の `libclang` を既定の Python へ導入する

## ドキュメント生成ツール

### Doxygen
- **バージョン**: 1.17.0
- **ライセンス**: GPLv2
- **URL**: https://www.doxygen.nl/
- **説明**: ソースコードドキュメント生成ツール

### doxybook2
- **バージョン**: Custom build for el8/el9/el10
- **ライセンス**: MIT License
- **URL**: https://github.com/matusnovak/doxybook2
- **Custom builds**: https://github.com/Hondarer/doxybook2-bin
- **説明**: Doxygen XML を Markdown に変換するツール

### PlantUML
- **バージョン**: 1.2026.10
- **ライセンス**: GPLv3 or later
- **URL**: https://plantuml.com/
- **説明**: UML 図作成ツール

### Pandoc
- **バージョン**: 3.15
- **ライセンス**: GPLv2 or later
- **URL**: https://pandoc.org/
- **説明**: ドキュメント変換ツール

### pandoc-crossref
- **バージョン**: 0.3.27
- **ライセンス**: GPLv2
- **URL**: https://github.com/lierdakil/pandoc-crossref
- **説明**: Pandoc の相互参照フィルター

### Marp CLI
- **バージョン**: 4.5.1
- **ライセンス**: MIT License
- **URL**: https://github.com/marp-team/marp-cli
- **説明**: Markdown からスライド、PDF、PPTX、画像を生成するツール

### Mermaid CLI
- **バージョン**: 12.2.0
- **ライセンス**: MIT License
- **URL**: https://github.com/mermaid-js/mermaid-cli
- **説明**: Mermaid 図を SVG、PNG、PDF へ変換する CLI

### Widdershins
- **バージョン**: 4.0.1
- **ライセンス**: MIT License
- **URL**: https://github.com/Mermade/widdershins
- **説明**: OpenAPI 定義から Markdown を生成するツール

### Puppeteer / puppeteer-core
- **バージョン**: 25.19.0
- **ライセンス**: Apache-2.0
- **URL**: https://github.com/puppeteer/puppeteer
- **説明**: Chrome DevTools Protocol によるブラウザー自動化。既定の実行ファイルは Chrome for Testing

### MiniSearch
- **バージョン**: 7.2.0
- **ライセンス**: MIT License
- **URL**: https://github.com/lucaong/minisearch
- **説明**: クライアント側の全文検索ライブラリ

### @plantuml/core
- **バージョン**: 1.2026.10
- **ライセンス**: MIT License
- **URL**: https://www.npmjs.com/package/@plantuml/core
- **説明**: ブラウザー上で PlantUML を描画する JavaScript / WebAssembly 配布

### sharp
- **バージョン**: 0.35.6
- **ライセンス**: Apache-2.0
- **URL**: https://github.com/lovell/sharp
- **説明**: libvips を使った画像変換

### minimist
- **バージョン**: 1.2.8
- **ライセンス**: MIT License
- **URL**: https://github.com/minimistjs/minimist
- **説明**: コマンドライン引数の解析

### textlint
- **バージョン**: 16.1.4
- **ライセンス**: MIT License
- **URL**: https://github.com/textlint/textlint
- **説明**: 自然言語テキスト (Markdown 等) のための pluggable lint ツール

### textlint-rule-preset-ja-technical-writing
- **バージョン**: 12.1.0
- **ライセンス**: MIT License
- **URL**: https://github.com/textlint-ja/textlint-rule-preset-ja-technical-writing
- **説明**: 技術文書向けの textlint ルールプリセット

### textlint-rule-preset-ja-spacing
- **バージョン**: 3.1.0
- **ライセンス**: MIT License
- **URL**: https://github.com/textlint-ja/textlint-rule-preset-ja-spacing
- **説明**: 半角/全角スペースの表記を扱う textlint ルールプリセット

### Chrome for Testing
- **バージョン**: 158.0.8127.107
- **ライセンス**: Google Chrome and ChromeOS Additional Terms of Service および同梱サードパーティライセンス
- **URL**: https://googlechromelabs.github.io/chrome-for-testing/
- **利用規約**: https://www.google.com/chrome/terms/
- **同梱通知**: `/opt/chrome-for-testing/158.0.8127.107/chrome-linux64/ABOUT`
- **説明**: Marp CLI と Puppeteer が使用するブラウザ自動化・テスト専用の Chrome

### Inkscape
- **バージョン**: 1.4.4
- **ライセンス**: GPL
- **URL**: https://inkscape.org/
- **説明**: 公式 AppImage からインストールするベクターグラフィックスエディター

### FFmpeg
- **ライセンス**: LGPL-2.1-or-later / GPL-2.0-or-later components
- **URL**: https://ffmpeg.org/
- **パッケージ提供元**: RPM Fusion free (OL8/OL10)、Oracle EPEL の `ffmpeg-free` (OL9)
- **説明**: 音声・動画の変換、処理、解析を行うマルチメディアフレームワーク

## フォント

### VLGothic (OL8 のみ)
- **ライセンス**: BSD License (mplus) + custom license
- **URL**: https://github.com/project-vc/vlgothic
- **説明**: 日本語 Gothic フォント

### Google Noto Sans CJK (OL9/OL10)
- **ライセンス**: SIL Open Font License 1.1
- **URL**: https://github.com/googlefonts/noto-cjk
- **説明**: Google Noto CJK フォント（日本語・中国語・韓国語）

### Liberation Fonts
- **ライセンス**: SIL Open Font License 1.1
- **URL**: https://github.com/liberationfonts/liberation-fonts
- **説明**: メトリック互換フォント

### Cantarell (OL8 のみ)
- **ライセンス**: SIL Open Font License 1.1
- **URL**: https://gitlab.gnome.org/GNOME/cantarell-fonts
- **説明**: GNOME デフォルトフォント

### DejaVu Fonts
- **ライセンス**: Free license (Bitstream Vera License + Public Domain)
- **URL**: https://dejavu-fonts.github.io/
- **説明**: Unicode カバレッジの高いフォント

### UDEV Gothic HSRF EM
- **バージョン**: 2.2.0.2
- **ライセンス**: SIL Open Font License 1.1
- **URL**: https://github.com/Hondarer/udev-gothic-rf
- **Original**: https://github.com/yuru7/udev-gothic
- **説明**: BIZ UDゴシックと JetBrains Mono を合成した開発者向けフォント

## ドキュメント

### man-pages (英語)
- **ライセンス**: GPLv2+ and various free licenses
- **URL**: https://www.kernel.org/doc/man-pages/
- **説明**: Linux マニュアルページ

### man-pages-ja (日本語マニュアルページ)
- **バージョン**: 20261216
- **ライセンス**: BSD License, GPLv2, and other free licenses
- **URL**: https://github.com/linux-jm/manual
- **説明**: Linux マニュアルページの日本語翻訳

## 開発ツールとユーティリティ

### OpenSSH
- **ライセンス**: BSD-2-Clause
- **URL**: https://www.openssh.com/
- **説明**: SSH サーバー。このコンテナの主要アクセス手段（Oracle Linux に同梱）

### GNU Development Tools
- **パッケージ**: gcc, make, automake, autoconf, libtool, binutils
- **バージョン**: GCC 8 (OL8) / GCC 11 (OL9) / GCC 14 (OL10)
- **ライセンス**: GPLv3 or later
- **URL**: https://www.gnu.org/
- **説明**: GNU コンパイラコレクションとビルドツール

### CMake
- **ライセンス**: BSD 3-Clause License
- **URL**: https://cmake.org/
- **説明**: クロスプラットフォームビルドシステム

### clang-format / LLVM
- **バージョン**: 23.1.7
- **ライセンス**: Apache License 2.0 with LLVM Exceptions
- **URL**: https://github.com/llvm/llvm-project
- **説明**: C/C++/Java/JavaScript などのコードフォーマットツール (git-clang-format を含む)

### jq
- **ライセンス**: MIT License
- **URL**: https://jqlang.github.io/jq/
- **説明**: JSON 処理ツール

### tree
- **ライセンス**: GPLv2
- **URL**: http://mama.indstate.edu/users/ice/tree/
- **説明**: ディレクトリツリー表示ツール

### rsync
- **ライセンス**: GPLv3
- **URL**: https://rsync.samba.org/
- **説明**: ファイル同期ツール

### ripgrep (v16.0.0)
- **ライセンス**: Unlicense OR MIT
- **URL**: https://github.com/BurntSushi/ripgrep
- **ソース**: https://github.com/BurntSushi/ripgrep/releases/tag/16.0.0 (`ripgrep-16.0.0-x86_64-unknown-linux-musl.tar.gz`)
- **説明**: gitignore を考慮してディレクトリを再帰検索する行指向の検索ツール (OL8/9/10 共通。コマンドは `rg`、PCRE2 対応)

### expect
- **ライセンス**: Public Domain
- **URL**: https://core.tcl-lang.org/expect/
- **説明**: 対話的プログラム自動化ツール

### lsof
- **ライセンス**: Custom license (permissive)
- **URL**: https://github.com/lsof-org/lsof
- **説明**: オープンファイル一覧表示ツール

### bubblewrap
- **ライセンス**: LGPL-2.0+
- **URL**: https://github.com/containers/bubblewrap
- **説明**: 軽量サンドボックスツール（setuid なし）。Flatpak 等でも利用される非特権コンテナ実行ツール

### unzip
- **ライセンス**: Info-ZIP License (BSD-like)
- **URL**: http://www.info-zip.org/
- **説明**: ZIP アーカイブ展開ツール

### cloc (Count Lines of Code)
- **バージョン**: 2.12
- **ライセンス**: GPLv2
- **URL**: https://github.com/AlDanial/cloc
- **説明**: ソースコードの行数計測ツール

### editorconfig-checker
- **バージョン**: 4.1.0
- **ライセンス**: MIT License
- **URL**: https://github.com/editorconfig-checker/editorconfig-checker
- **説明**: `.editorconfig` 違反 (インデント、改行コード、末尾空白等) を検出するチェッカー

### gh (GitHub CLI)
- **バージョン**: 2.108.0
- **ライセンス**: MIT License
- **URL**: https://github.com/cli/cli
- **説明**: GitHub の公式 CLI。リポジトリ・PR・issue・workflow などをターミナルから操作

### glab (GitLab CLI)
- **バージョン**: 1.140.0
- **ライセンス**: MIT License
- **URL**: https://gitlab.com/gitlab-org/cli
- **説明**: GitLab の公式 CLI。リポジトリ・MR・issue・CI などをターミナルから操作

### PowerShell
- **バージョン**: 7.6.11
- **ライセンス**: MIT License
- **URL**: https://github.com/PowerShell/PowerShell
- **説明**: クロスプラットフォームのコマンドラインシェルおよびスクリプト言語 (pwsh)

## グラフィックスとデスクトップライブラリ

これらのライブラリは、PlantUML や Doxygen などのグラフィカルツールの依存関係として含まれています。

### GTK3
- **ライセンス**: LGPLv2+
- **URL**: https://www.gtk.org/
- **説明**: GIMP ツールキット

### Mesa (Vulkan drivers)
- **ライセンス**: MIT License and others
- **URL**: https://www.mesa3d.org/
- **説明**: オープンソース 3D グラフィックスライブラリ

### X11 Libraries
- **ライセンス**: MIT License
- **URL**: https://www.x.org/
- **説明**: X Window System ライブラリ

### Wayland
- **ライセンス**: MIT License
- **URL**: https://wayland.freedesktop.org/
- **説明**: 次世代ディスプレイサーバープロトコル

## ライセンスに関する注意事項

1. **プロジェクトスクリプトおよびドキュメントのライセンス**: MIT License (LICENSE ファイルを参照)
2. **コンテナイメージのライセンス**: このコンテナイメージには、GPLv2、GPLv3、MIT、BSD などの複数のライセンスを持つソフトウェアが含まれています
3. **GPL ライセンスの影響**: GPL ライセンスのソフトウェア（Oracle Linux、Doxygen、PlantUML など）は、そのソースコードの入手可能性と再配布時の条件に従う必要があります
4. **Oracle Linux の使用**: Oracle Linux の使用には、Oracle の配布条件が適用される場合があります

## ライセンス全文の入手方法

各コンポーネントのライセンス全文は、以下の方法で入手できます：

- **コンテナ内**: `/usr/share/licenses/` ディレクトリ
- **オンライン**: 各プロジェクトの URL を参照
- **パッケージマネージャー**: `rpm -qi <package-name>` でライセンス情報を確認

## 更新履歴

- 2025-11-15: 初版作成 (実装に合わせてコンポーネントとライセンスを文書化)
- 2026-09-06: pwsh (PowerShell) を追加
- 2026-09-12: pytest / pytest-cov を追加
- 2026-10-25: libclang 18.1.1 を追加
