ARG OL_VERSION=8
FROM oraclelinux:${OL_VERSION}
ARG OL_VERSION

# レイヤーの並び順について
# 上のレイヤーが変わると、それより下のレイヤーはすべて再ビルドされます。
# そのため、ビルドに時間がかかり変更の少ないもの (dnf、LLVM、Doxygen、Git) を上に、
# 更新頻度が高く短時間で済むもの (npm、pip、個別ツール) を下に置き、ツールごとに RUN を分けています。
# - ツールを追加・更新するときは、該当する RUN だけを編集してください。
# - ARG は、宣言より下のすべての RUN のキャッシュキーに含まれます。使う RUN の直前で宣言してください。
# - 削除は、ファイルを作成した RUN と同じ RUN で行ってください (別レイヤーで消してもイメージは小さくなりません)。
# - bind mount したファイルの変更は、podman 4.9 ではキャッシュを無効化しません。
#   イメージの内容を左右するファイル (compact-image.py、インストーラー、fonts/、keys/) は COPY で配置します。
#   bind mount は、取得の補助だけを行い内容を左右しないもの (dnf-retry.sh、download-lib.sh) と、
#   URL から取得するものと同じファイルの事前ダウンロード (packages/) に限ります。

# ポート 22 を公開する宣言
EXPOSE 22

# 環境変数を設定
ENV PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
ENV SHELL="/bin/bash"
ENV PLANTUML_HOME="/usr/local/bin"
# Node.js の同梱 CA に残る eMudhra の信頼を避け、更新済み OS ストアを使用する。
# --use-system-ca は同梱 CA への追加なので、この用途では使用しない。
ENV NODE_OPTIONS="--use-openssl-ca"

# UID:1000 以上のユーザーとグループの削除 (nobody は除外)
RUN echo "Listing users with UID >= 1000:"; \
    awk -F: '$3 >= 1000 {print $1 ":" $3}' /etc/passwd && \
    echo "Removing users with UID >= 1000 and their home directories (excluding nobody):"; \
    awk -F: '$3 >= 1000 && $1 != "nobody" {print $1}' /etc/passwd | while read user; do \
        echo "Removing user: $user"; \
        userdel -r "$user" 2>/dev/null || true; \
    done && \
    echo "Listing groups with GID >= 1000:"; \
    awk -F: '$3 >= 1000 {print $1 ":" $3}' /etc/group && \
    echo "Removing groups with GID >= 1000 (excluding nobody):"; \
    awk -F: '$3 >= 1000 && $1 != "nobody" {print $1}' /etc/group | while read group; do \
        echo "Removing group: $group"; \
        groupdel "$group" 2>/dev/null || true; \
    done

# サイズ削減スクリプト
# 各 RUN の末尾で実行し、最後の RUN (SSH ホストキー) で /tmp ごと削除する。
# 整理ルールはすべてのレイヤーの内容に影響するため、変更時に全体を再ビルドするよう COPY で配置する。
COPY compact-image.py /tmp/compact-image.py

# パッケージのインストール
# ベースイメージが最新である場合、dnf update -y はビルド時間のみを増加させるため実行しません。
RUN --mount=type=bind,source=dnf-retry.sh,target=/tmp/dnf-retry.sh,readonly \
    # ミラー同期ずれなどの一時的な失敗に備え、ネットワークを使う dnf 操作はリトライする。
    dnf_retry() { bash /tmp/dnf-retry.sh "$@"; } && \
    dnf_retry --refresh install -y 'ca-certificates >= 2026.2.92_v9.0.319' && \
    update-ca-trust extract && \
    # 公式ビルドの Node.js (GitHub Actions がジョブ コンテナーへ持ち込むものを含む) は OPENSSLDIR が /etc/ssl のため、
    # --use-openssl-ca では /etc/ssl/cert.pem を読む。OL9/10 は ca-certificates が配置するが、OL8 には存在しない。
    # see: https://github.com/nodejs/node/blob/v24.21.0/deps/openssl/openssl_common.gypi
    if [ ! -e /etc/ssl/cert.pem ]; then \
        ln -s /etc/pki/ca-trust/extracted/pem/tls-ca-bundle.pem /etc/ssl/cert.pem; \
    fi && \
    dnf_retry install -y \
        oracle-epel-release-el${OL_VERSION} \
        dnf-plugins-core && \
    # リポジトリの有効化 (OL10 では oracle-epel-release-el10 により EPEL が自動的に有効化されます)
    dnf config-manager --enable \
        ol${OL_VERSION}_codeready_builder && \
    if [ "${OL_VERSION}" = "8" ] || [ "${OL_VERSION}" = "9" ]; then \
        dnf config-manager --enable "ol${OL_VERSION}_developer_EPEL"; \
    fi && \
    if [ "${OL_VERSION}" = "10" ]; then \
        rpm -Uvh --nodeps "https://download1.rpmfusion.org/free/el/rpmfusion-free-release-${OL_VERSION}.noarch.rpm"; \
    else \
        dnf_retry install -y "https://download1.rpmfusion.org/free/el/rpmfusion-free-release-${OL_VERSION}.noarch.rpm"; \
    fi && \
    dnf_retry group install -y 'Development Tools' && \
    if [ "${OL_VERSION}" = "8" ]; then \
        dnf_retry module install -y container-tools; \
    else \
        dnf_retry install -y podman; \
    fi && \
    dnf_retry install -y fuse-overlayfs podman-docker shadow-utils slirp4netns && \
    test -x /usr/bin/newuidmap && \
    test -x /usr/bin/newgidmap && \
    chmod u+s /usr/bin/newuidmap /usr/bin/newgidmap && \
    touch /etc/containers/nodocker && \
    # Node.js 26: OL8/OL9 はモジュールを有効化します。
    # OL10 は DNF モジュールが廃止されているため、AppStream の nodejs26 を導入し、後で alternatives を設定します。
    if [ "${OL_VERSION}" = "8" ] || [ "${OL_VERSION}" = "9" ]; then \
        dnf_retry module -y enable nodejs:26; \
    fi && \
    dnf_retry install -y \
        adwaita-cursor-theme \
        adwaita-icon-theme \
        at-spi2-atk \
        at-spi2-core \
        bc \
        binutils-devel \
        bubblewrap \
        cairo-gobject \
        cmake \
        colord-libs \
        dconf \
        dejavu-sans-mono-fonts \
        desktop-file-utils \
        dotnet-sdk-10.0 \
        elfutils-devel \
        expect \
        $(if [ "${OL_VERSION}" = "9" ]; then echo "ffmpeg-free"; else echo "ffmpeg"; fi) \
        glib-networking \
        glibc-langpack-ja \
        glibc-static \
        gsettings-desktop-schemas \
        gtk3 \
        hwdata \
        libssh-devel \
        jq \
        json-glib \
        kernel-headers \
        libGL \
        libX11-devel \
        libXt-devel \
        libXtst \
        libcap \
        libcurl-devel \
        libdrm \
        libedit-devel \
        libepoxy \
        liberation-fonts \
        liberation-fonts-common \
        liberation-mono-fonts \
        liberation-sans-fonts \
        liberation-serif-fonts \
        libgusb \
        libpciaccess \
        libproxy \
        libstdc++-static \
        libwayland-client \
        libwayland-cursor \
        libwayland-egl \
        libwayland-server \
        libxkbcommon \
        libxshmfence \
        lsof \
        man-db \
        man-pages \
        mesa-libgbm \
        mesa-vulkan-drivers \
        ninja-build \
        nkf \
        nmap-ncat \
        openssh \
        openssh-clients \
        openssh-server \
        openssl-devel \
        perl-Compress-Raw-Bzip2 \
        perl-Compress-Raw-Zlib \
        perl-Data-Dumper \
        perl-Digest-MD5 \
        perl-Digest-SHA \
        perl-Encode \
        perl-Env \
        perl-Errno \
        perl-IO \
        perl-IPC-Cmd \
        perl-MIME-Base64 \
        perl-PathTools \
        perl-Scalar-List-Utils \
        perl-Socket \
        perl-Storable \
        perl-Sys-Syslog \
        perl-Time-Piece \
        perl-Unicode-Normalize \
        perl-interpreter \
        perl-libs \
        perl-threads \
        perl-threads-shared \
        readline-devel \
        rsync \
        sudo \
        sysstat \
        systemd-devel \
        time \
        tree \
        unzip \
        vim-minimal \
        wget \
        vulkan-loader \
        xdg-utils \
        xkeyboard-config \
        # バージョン依存パッケージ
        $(if [ "${OL_VERSION}" = "8" ]; then echo \
            "java-21-openjdk java-21-openjdk-devel" \
            "platform-python" \
            "python3-libs" \
            "python3.12-pip" \
            "nodejs" \
            "npm" \
            "llvm-compat-libs" \
            "libmodman" \
            "libsoup" \
            "rest" \
            "abattis-cantarell-fonts" \
            "dejavu-fonts-common" \
            "perl-macros" \
            "vlgothic-fonts"; \
        elif [ "${OL_VERSION}" = "9" ]; then echo \
            "java-21-openjdk java-21-openjdk-devel" \
            "python3-pip" \
            "python3.14-pip" \
            "nodejs" \
            "npm" \
            "python-unversioned-command" \
            "perl-FindBin" \
            "google-noto-sans-cjk-ttc-fonts"; \
        else echo \
            "java-21-openjdk java-21-openjdk-devel" \
            "python3-pip" \
            "nodejs26" \
            "nodejs26-npm" \
            "perl-FindBin" \
            "google-noto-sans-cjk-fonts"; \
        fi) && \
    # Development Tools の jna は OL8/OL9 では Java 21 を依存先にできず、Java 8 を追加する。
    # 既定の JDK を 21 だけにするため、jna と 21 以外の OpenJDK を外す。
    if [ "${OL_VERSION}" = "8" ] || [ "${OL_VERSION}" = "9" ]; then \
        extra_jdk=""; \
        for pkg in jna \
            java-1.8.0-openjdk java-1.8.0-openjdk-headless \
            java-11-openjdk java-11-openjdk-headless \
            java-17-openjdk java-17-openjdk-headless java-17-openjdk-devel; do \
            if rpm -q "$pkg" >/dev/null 2>&1; then \
                extra_jdk="$extra_jdk $pkg"; \
            fi; \
        done; \
        if [ -n "$extra_jdk" ]; then \
            dnf_retry remove -y $extra_jdk; \
        fi; \
    fi && \
    if rpm -qa | grep -E '^java-(1\.8\.0|11|17)-openjdk'; then \
        exit 1; \
    fi && \
    # alternatives の設定
    if [ "${OL_VERSION}" = "8" ]; then \
        alternatives --set java $(alternatives --display java 2>/dev/null | grep -E '^/.*java-21-openjdk.*/bin/java( |$)' | head -1 | awk '{print $1}') && \
        alternatives --set python /usr/bin/python3.12 && \
        alternatives --set python3 /usr/bin/python3.12 && \
        update-alternatives --install /usr/bin/pip pip /usr/bin/pip3 1 && \
        update-alternatives --install /usr/bin/pip pip /usr/bin/pip3.12 2; \
    elif [ "${OL_VERSION}" = "9" ]; then \
        alternatives --set java $(alternatives --display java 2>/dev/null | grep -E '^/.*java-21-openjdk.*/bin/java( |$)' | head -1 | awk '{print $1}') && \
        # OS 用の /usr/bin/python3 (3.9) を保持し、開発用コマンドは 3.14 を優先します。
        ln -s /usr/bin/python3.14 /usr/local/bin/python && \
        ln -s /usr/bin/python3.14 /usr/local/bin/python3 && \
        ln -s /usr/bin/pip3.14 /usr/local/bin/pip && \
        ln -s /usr/bin/pip3.14 /usr/local/bin/pip3; \
    else \
        alternatives --install /usr/bin/python python /usr/bin/python3 1 && \
        alternatives --install /usr/bin/pip pip /usr/bin/pip3 1 && \
        # nodejs26 のコマンド名は node-26、npm-26、npx-26 のため、OL8/OL9 と同じ名前で使えるようにします。
        alternatives --install /usr/bin/node node /usr/bin/node-26 26 \
            --slave /usr/bin/npm npm /usr/bin/npm-26 \
            --slave /usr/bin/npx npx /usr/bin/npx-26; \
    fi && \
    java --version 2>&1 | head -1 | grep -E '^openjdk 21([.[:space:]]|$)' && \
    if [ "${OL_VERSION}" = "9" ]; then PYTHON_VER=3.14; else PYTHON_VER=3.12; fi && \
    python --version | grep -E "^Python ${PYTHON_VER}\." && \
    python3 --version | grep -E "^Python ${PYTHON_VER}\." && \
    node --version | grep -E '^v26\.' && \
    npm --version && \
    npx --version && \
    if [ "${OL_VERSION}" = "9" ]; then \
        /usr/bin/python3 -c 'import sys; assert sys.version_info[:2] == (3, 9)'; \
    fi && \
    python -B /tmp/compact-image.py base && \
    # ビルド時に有効化したリポジトリを既定で無効化
    if [ "${OL_VERSION}" = "8" ]; then \
        dnf config-manager --disable ol8_codeready_builder 2>/dev/null || true; \
        dnf config-manager --disable ol8_developer_EPEL 2>/dev/null || true; \
        dnf config-manager --disable ol8_developer_EPEL_modular 2>/dev/null || true; \
        dnf config-manager --disable rpmfusion-free 2>/dev/null || true; \
        dnf config-manager --disable rpmfusion-free-updates 2>/dev/null || true; \
    elif [ "${OL_VERSION}" = "9" ]; then \
        dnf config-manager --disable ol9_codeready_builder 2>/dev/null || true; \
        dnf config-manager --disable ol9_developer_EPEL 2>/dev/null || true; \
        dnf config-manager --disable rpmfusion-free 2>/dev/null || true; \
        dnf config-manager --disable rpmfusion-free-updates 2>/dev/null || true; \
    else \
        dnf config-manager --disable ol10_codeready_builder 2>/dev/null || true; \
        dnf config-manager --disable rpmfusion-free 2>/dev/null || true; \
        dnf config-manager --disable rpmfusion-free-updates 2>/dev/null || true; \
    fi && \
    dnf clean all && \
    rm -f /var/log/dnf* /var/log/hawkey.log && \
    rm -rf /var/cache/dnf /root/.cache/pip /root/.npm

# ロケールを設定
ENV LANG=ja_JP.UTF-8

# clang-format (LLVM 23.1.7 ソースビルド)
# ビルド時間が最も長いため、dnf の直後に置いて他ツールの更新から切り離す。
RUN --mount=type=bind,source=packages,target=/tmp/packages,readonly \
    --mount=type=bind,source=download-lib.sh,target=/tmp/download-lib.sh,readonly \
    . /tmp/download-lib.sh && \
    LLVM_VER="23.1.7" && \
    LLVM_TARBALL="llvm-project-${LLVM_VER}.src.tar.xz" && \
    cd /tmp && \
    download_required "llvm-project" "/tmp/${LLVM_TARBALL}" "https://github.com/llvm/llvm-project/releases/download/llvmorg-${LLVM_VER}/${LLVM_TARBALL}" "${LLVM_TARBALL}" && \
    tar xfJ "${LLVM_TARBALL}" && \
    cd "llvm-project-${LLVM_VER}.src" && \
    cmake -S llvm -B build -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DLLVM_ENABLE_PROJECTS="clang" \
        -DLLVM_TARGETS_TO_BUILD="X86" \
        -DLLVM_INCLUDE_TESTS=OFF \
        -DLLVM_INCLUDE_EXAMPLES=OFF \
        -DLLVM_INCLUDE_BENCHMARKS=OFF \
        -DLLVM_ENABLE_TERMINFO=OFF && \
    cmake --build build --target clang-format -j"$(nproc)" && \
    install -m 0755 build/bin/clang-format /usr/local/bin/ && \
    install -m 0755 clang/tools/clang-format/git-clang-format /usr/local/bin/ && \
    cd /tmp && rm -rf "llvm-project-${LLVM_VER}.src" && \
    rm -f "/tmp/${LLVM_TARBALL}" && \
    python -B /tmp/compact-image.py packages

# Doxygen 1.17.0 (ソースビルド)
RUN --mount=type=bind,source=packages,target=/tmp/packages,readonly \
    --mount=type=bind,source=download-lib.sh,target=/tmp/download-lib.sh,readonly \
    . /tmp/download-lib.sh && \
    # OL8 標準の flex 2.6.1 では Doxygen の scanner を生成できないことがあるため、ビルド時だけ 2.6.3 を使用する。
    DOXYGEN_FLEX_ARG="" && \
    if [ "${OL_VERSION}" = "8" ]; then \
        cd /tmp && \
        download_required "flex" "/tmp/flex-2.6.3.tar.gz" "https://github.com/westes/flex/releases/download/v2.6.3/flex-2.6.3.tar.gz" "flex-2.6.3.tar.gz" && \
        tar xfz flex-2.6.3.tar.gz && \
        cd flex-2.6.3 && \
        ./configure --prefix=/tmp/flex-2.6.3-install && \
        make -j"$(nproc)" && \
        make install && \
        DOXYGEN_FLEX_ARG="-DFLEX_EXECUTABLE=/tmp/flex-2.6.3-install/bin/flex"; \
    fi && \
    # doxygen
    # 1.18.0 は C 関数を自己参照と誤判定する回帰があるため使用しない (doxygen/doxygen#12385)。
    # 1.19.0 以降がリリースされるまで 1.17.0 に固定する。
    cd /tmp && \
    download_required "doxygen" "/tmp/doxygen-1.17.0.src.tar.gz" "https://doxygen.nl/files/doxygen-1.17.0.src.tar.gz" "doxygen-1.17.0.src.tar.gz" "https://github.com/doxygen/doxygen/releases/download/Release_1_17_0/doxygen-1.17.0.src.tar.gz" && \
    tar xfz doxygen-1.17.0.src.tar.gz && \
    cd doxygen-1.17.0 && \
    mkdir build && \
    cd build && \
    cmake -G "Unix Makefiles" \
        -D CMAKE_BUILD_TYPE=Release \
        -D CMAKE_INSTALL_PREFIX=/usr/local \
        -D build_wizard=OFF \
        ${DOXYGEN_FLEX_ARG} \
        -W no-dev .. && \
    # flex/m4 による scanner 生成の既知の不安定性を避けるため、Doxygen は直列ビルドする。
    make -j1 && \
    make install && \
    cd /tmp && \
    rm -rf doxygen-1.17.0 flex-2.6.3 flex-2.6.3-install && \
    rm -f /tmp/doxygen-1.17.0.src.tar.gz /tmp/flex-2.6.3.tar.gz && \
    python -B /tmp/compact-image.py packages

# Git 2.56.1 (OL8/9/10 共通のソースビルド、補完・man ページを含む)
# COPY によりインストーラー変更時にビルドキャッシュを無効化する。
COPY install-git.sh /tmp/install-git.sh
RUN --mount=type=bind,source=packages,target=/tmp/packages,readonly \
    bash /tmp/install-git.sh "${OL_VERSION}" && \
    python -B /tmp/compact-image.py git && \
    rm -f /tmp/install-git.sh

# Node.js のグローバルパッケージ
RUN PUPPETEER_SKIP_DOWNLOAD=true npm install --global --prefix /usr/local \
        @antfu/ni@30.6.0 \
        pnpm@12.30.1 \
        @marp-team/marp-cli@4.5.1 \
        @mermaid-js/mermaid-cli@12.2.0 \
        widdershins@4.0.1 \
        puppeteer@25.19.0 \
        puppeteer-core@25.19.0 \
        minisearch@7.2.0 \
        @plantuml/core@1.2026.10 \
        sharp@0.35.6 \
        minimist@1.2.8 \
        textlint@16.1.4 \
        textlint-rule-preset-ja-technical-writing@12.1.0 \
        textlint-rule-preset-ja-spacing@3.1.0 && \
    npm cache clean --force && \
    test -d /usr/local/lib/node_modules/@antfu/ni && \
    test -d /usr/local/lib/node_modules/pnpm && \
    test -d /usr/local/lib/node_modules/@marp-team/marp-cli && \
    test -d /usr/local/lib/node_modules/@mermaid-js/mermaid-cli && \
    test -d /usr/local/lib/node_modules/widdershins && \
    test -d /usr/local/lib/node_modules/puppeteer && \
    test -d /usr/local/lib/node_modules/puppeteer-core && \
    test -d /usr/local/lib/node_modules/minisearch && \
    test -d /usr/local/lib/node_modules/@plantuml/core && \
    test -d /usr/local/lib/node_modules/sharp && \
    test -d /usr/local/lib/node_modules/minimist && \
    test -d /usr/local/lib/node_modules/textlint && \
    test -d /usr/local/lib/node_modules/textlint-rule-preset-ja-technical-writing && \
    test -d /usr/local/lib/node_modules/textlint-rule-preset-ja-spacing && \
    test -x /usr/local/bin/ni && \
    test -x /usr/local/bin/pnpm && \
    test -x /usr/local/bin/marp && \
    test -x /usr/local/bin/mmdc && \
    test -x /usr/local/bin/widdershins && \
    test -x /usr/local/bin/textlint && \
    python -B /tmp/compact-image.py base && \
    rm -rf /root/.npm

# Python のグローバルパッケージと CA 信頼設定の検証
COPY verify-ca-trust.py /usr/local/libexec/verify-ca-trust.py
COPY ca_distrust.py /usr/local/libexec/ca_distrust.py
COPY security/emudhra-roots.pem /usr/local/share/oracle-linux-dev-container/emudhra-roots.pem
# ドキュメント生成・変換の依存と libclang を、既定の Python へグローバル導入します。
# pymdown-extensions と watchdog は推移的依存として導入します。
# libclang は Clang Python Bindings (clang.cindex) と同梱の libclang.so を導入します。
# 直接指定するパッケージは、イメージを作るたびに変わらないようバージョンを固定する。
# certifi だけは、CA の更新 (信頼の取り消しを含む) を再ビルドで取り込めるよう、下限だけを指定する。
# pip は独自の certifi を同梱するため、OS 更新とは別に対策版へ更新する。
# 更新済み OS ストアの curl と公開 SHA256 で bootstrap する。
# ensurepip の参照先にも配置し、新規 venv が古い pip を導入することを防ぐ。
RUN PYTHON_WHEEL_DIR="$(python -c 'import sysconfig; print(sysconfig.get_config_var("WHEEL_PKG_DIR"))')" && \
    case "${PYTHON_WHEEL_DIR}" in /usr/share/python3.12-wheels|/usr/share/python3.14-wheels|/usr/share/python3-wheels) ;; *) exit 1 ;; esac && \
    mkdir -p "${PYTHON_WHEEL_DIR}" && \
    curl -fL 'https://files.pythonhosted.org/packages/81/58/267b69da183283de67d6f1567dca30b7725f556a5a96451a096e426097e4/pip-26.3.1-py3-none-any.whl' \
        -o "${PYTHON_WHEEL_DIR}/pip-26.3.1-py3-none-any.whl" && \
    echo "5a08f47025d7d2502ca1434017098ba9ad26ab253cbfde8065aa4accc0d22afb  ${PYTHON_WHEEL_DIR}/pip-26.3.1-py3-none-any.whl" | sha256sum -c - && \
    python -m pip install --no-index --no-cache-dir --upgrade "${PYTHON_WHEEL_DIR}/pip-26.3.1-py3-none-any.whl" && \
    python -m pip install --no-cache-dir \
        'certifi>=2026.10.19' \
        gcovr==8.9 \
        hjson==3.1.0 \
        libclang==18.1.1 \
        "markitdown[all]==0.1.10" \
        mkdocs==1.6.1 \
        mkdocs-material==9.8.3 \
        markdown-callouts==0.4.0 \
        mkdocs-awesome-nav==3.3.0 \
        podman-compose==1.6.0 \
        pytest==9.2.0 \
        pytest-cov==7.1.0 \
        yamllint==1.38.0 && \
    python -c 'import clang.cindex; from importlib.metadata import version; assert version("libclang") == "18.1.1"; index = clang.cindex.Index.create(); tu = index.parse("probe.c", unsaved_files=[("probe.c", "int probe(void) { return 1; }\n")]); assert [c.spelling for c in tu.cursor.get_children()] == ["probe"]; assert not any(d.severity >= clang.cindex.Diagnostic.Error for d in tu.diagnostics)' && \
    python -B /usr/local/libexec/ca_distrust.py && \
    python -B /usr/local/libexec/verify-ca-trust.py && \
    python -B /tmp/compact-image.py base && \
    rm -rf /root/.cache/pip

# 追加パッケージのインストール
# 更新時に他ツールを再インストールしないよう、ツールごとに RUN を分ける。

# man-pages-ja
# COPY によりインストーラー変更時にビルドキャッシュを無効化する。
COPY packages/man-pages-ja-auto-installer.sh /tmp/man-pages-ja-auto-installer.sh
RUN --mount=type=bind,source=packages,target=/tmp/packages,readonly \
    --mount=type=bind,source=download-lib.sh,target=/tmp/download-lib.sh,readonly \
    . /tmp/download-lib.sh && \
    cd /tmp && \
    download_required "man-pages-ja" "/tmp/man-pages-ja-20261216.tar.gz" "https://github.com/linux-jm/manual/releases/download/v20261216/man-pages-ja-20261216.tar.gz" "man-pages-ja-20261216.tar.gz" && \
    tar xzf man-pages-ja-20261216.tar.gz && \
    cd man-pages-ja-20261216 && \
    sh /tmp/man-pages-ja-auto-installer.sh && \
    cd /tmp && rm -rf man-pages-ja-20261216 man-pages-ja-20261216.tar.gz man-pages-ja-auto-installer.sh

# doxybook2 (バージョン依存バイナリ)
RUN --mount=type=bind,source=packages,target=/tmp/packages,readonly \
    --mount=type=bind,source=download-lib.sh,target=/tmp/download-lib.sh,readonly \
    . /tmp/download-lib.sh && \
    DOXYBOOK2_URL="https://github.com/Hondarer/doxybook2-bin/raw/main/bin/linux-el${OL_VERSION}-x64/doxybook2" && \
    download_required "doxybook2 for el${OL_VERSION}" "/tmp/doxybook2" "${DOXYBOOK2_URL}" "doxybook2-linux-el${OL_VERSION}-x64" && \
    chmod +x /tmp/doxybook2 && \
    cp /tmp/doxybook2 /usr/local/bin/ && \
    rm -f /tmp/doxybook2

# pandoc、pandoc-crossref (pandoc-crossref は対応する pandoc のバージョンが決まっているため同じ RUN で導入)
RUN --mount=type=bind,source=packages,target=/tmp/packages,readonly \
    --mount=type=bind,source=download-lib.sh,target=/tmp/download-lib.sh,readonly \
    . /tmp/download-lib.sh && \
    cd /tmp && \
    download_required "pandoc" "/tmp/pandoc-3.15-linux-amd64.tar.gz" "https://github.com/jgm/pandoc/releases/download/3.15/pandoc-3.15-linux-amd64.tar.gz" "pandoc-3.15-linux-amd64.tar.gz" && \
    tar xfz pandoc-3.15-linux-amd64.tar.gz && \
    BASE="pandoc-3.15" && \
    install -d /usr/local/bin /usr/local/share/man/man1 && \
    install -m 0755 "$BASE/bin/pandoc" /usr/local/bin/pandoc && \
    ln -s /usr/local/bin/pandoc /usr/local/bin/pandoc-server && \
    ln -s /usr/local/bin/pandoc /usr/local/bin/pandoc-lua && \
    install -m 0644 "$BASE/share/man/man1/pandoc.1.gz" /usr/local/share/man/man1/pandoc.1.gz && \
    install -m 0644 "$BASE/share/man/man1/pandoc-server.1.gz" /usr/local/share/man/man1/pandoc-server.1.gz && \
    install -m 0644 "$BASE/share/man/man1/pandoc-lua.1.gz" /usr/local/share/man/man1/pandoc-lua.1.gz && \
    rm -rf "$BASE" && \
    # pandoc-crossref
    download_required "pandoc-crossref" "/tmp/pandoc-crossref-0.3.27-Linux-X64.tar.xz" "https://github.com/lierdakil/pandoc-crossref/releases/download/v0.3.27/pandoc-crossref-Linux-X64.tar.xz" "pandoc-crossref-0.3.27-Linux-X64.tar.xz" && \
    tar xfJ pandoc-crossref-0.3.27-Linux-X64.tar.xz && \
    gzip -9n pandoc-crossref.1 && \
    install -d /usr/local/bin /usr/local/share/man/man1 && \
    install -m 0755 "pandoc-crossref" /usr/local/bin/pandoc-crossref && \
    install -m 0644 "pandoc-crossref.1.gz" /usr/local/share/man/man1/pandoc-crossref.1.gz && \
    rm -f pandoc-crossref pandoc-crossref.1.gz && \
    rm -f /tmp/pandoc-3.15-linux-amd64.tar.gz /tmp/pandoc-crossref-0.3.27-Linux-X64.tar.xz

# plantuml
RUN --mount=type=bind,source=packages,target=/tmp/packages,readonly \
    --mount=type=bind,source=download-lib.sh,target=/tmp/download-lib.sh,readonly \
    . /tmp/download-lib.sh && \
    cd /tmp && \
    download_required "plantuml" "/tmp/plantuml-1.2026.10.jar" "https://github.com/plantuml/plantuml/releases/download/v1.2026.10/plantuml-1.2026.10.jar" "plantuml-1.2026.10.jar" && \
    chown root:root plantuml-1.2026.10.jar && \
    chmod 0755 plantuml-1.2026.10.jar && \
    cp plantuml-1.2026.10.jar /usr/local/bin/ && \
    cd /usr/local/bin && ln -s plantuml-1.2026.10.jar plantuml.jar && \
    echo '#!/bin/bash' > /usr/local/bin/plantuml && \
    echo 'export LANG=ja_JP.UTF-8' >> /usr/local/bin/plantuml && \
    echo '/usr/bin/java -Djava.io.tmpdir=/var/tmp -Djava.awt.headless=true -jar /usr/local/bin/plantuml.jar -charset UTF-8 "$@"' >> /usr/local/bin/plantuml && \
    chmod 0755 /usr/local/bin/plantuml && \
    echo '#!/bin/bash' > /etc/profile.d/plantuml.sh && \
    echo 'export PLANTUML_HOME=/usr/local/bin' >> /etc/profile.d/plantuml.sh && \
    chmod 0644 /etc/profile.d/plantuml.sh && \
    rm -f /tmp/plantuml-1.2026.10.jar

# inkscape
RUN --mount=type=bind,source=packages,target=/tmp/packages,readonly \
    --mount=type=bind,source=download-lib.sh,target=/tmp/download-lib.sh,readonly \
    . /tmp/download-lib.sh && \
    cd /tmp && \
    INKSCAPE_VERSION="1.4.4" && \
    INKSCAPE_APPIMAGE="Inkscape-${INKSCAPE_VERSION}.AppImage" && \
    INKSCAPE_SHA256="d217fe05c92faaed5c3af46856b6299c98933dc722819cb5bc2ca052c5522166" && \
    INKSCAPE_URL="https://media.inkscape.org/dl/resources/file/Inkscape-1.4.4.AppImage" && \
    INKSCAPE_FALLBACK_URL="https://inkscape.org/gallery/item/59506/Inkscape-1.4.4.AppImage" && \
    download_required "inkscape" "/tmp/${INKSCAPE_APPIMAGE}" "${INKSCAPE_URL}" "${INKSCAPE_APPIMAGE}" "${INKSCAPE_FALLBACK_URL}" && \
    echo "${INKSCAPE_SHA256}  /tmp/${INKSCAPE_APPIMAGE}" | sha256sum -c - && \
    chmod +x "/tmp/${INKSCAPE_APPIMAGE}" && \
    rm -rf /tmp/squashfs-root /opt/inkscape && \
    install -d /opt && \
    "/tmp/${INKSCAPE_APPIMAGE}" --appimage-extract && \
    mv /tmp/squashfs-root /opt/inkscape && \
    chown -R root:root /opt/inkscape && \
    echo '#!/bin/bash' > /usr/local/bin/inkscape && \
    echo ': "${_INKSCAPE_GC:=disable}"' >> /usr/local/bin/inkscape && \
    echo 'export _INKSCAPE_GC' >> /usr/local/bin/inkscape && \
    echo 'exec /opt/inkscape/AppRun "$@"' >> /usr/local/bin/inkscape && \
    chmod 0755 /usr/local/bin/inkscape && \
    rm -f "/tmp/${INKSCAPE_APPIMAGE}" && \
    python -B /tmp/compact-image.py packages

# UDEVGothic font
RUN --mount=type=bind,source=packages,target=/tmp/packages,readonly \
    --mount=type=bind,source=download-lib.sh,target=/tmp/download-lib.sh,readonly \
    . /tmp/download-lib.sh && \
    cd /tmp && \
    download_required "UDEVGothic" "/tmp/UDEVGothic_HSRF_EM_v2.2.0.2.zip" "https://github.com/Hondarer/udev-gothic-rf/releases/download/v2.2.0.2/UDEVGothic_HSRF_EM_v2.2.0.2.zip" "UDEVGothic_HSRF_EM_v2.2.0.2.zip" && \
    unzip -q UDEVGothic_HSRF_EM_v2.2.0.2.zip && \
    mkdir -p /usr/share/fonts/udev-gothic && \
    cp UDEVGothic_HSRF_EM_v2.2.0.2/UDEVGothicHSRFJPDOCEM-Bold.ttf /usr/share/fonts/udev-gothic/ && \
    cp UDEVGothic_HSRF_EM_v2.2.0.2/UDEVGothicHSRFJPDOCEM-BoldItalic.ttf /usr/share/fonts/udev-gothic/ && \
    cp UDEVGothic_HSRF_EM_v2.2.0.2/UDEVGothicHSRFJPDOCEM-Italic.ttf /usr/share/fonts/udev-gothic/ && \
    cp UDEVGothic_HSRF_EM_v2.2.0.2/UDEVGothicHSRFJPDOCEM-Regular.ttf /usr/share/fonts/udev-gothic/ && \
    chown root:root /usr/share/fonts/udev-gothic/*.ttf && \
    chmod 0644 /usr/share/fonts/udev-gothic/*.ttf && \
    fc-cache -fv > /dev/null 2>&1 && \
    rm -rf UDEVGothic_HSRF_EM_v2.2.0.2 && \
    rm -f /tmp/UDEVGothic_HSRF_EM_v2.2.0.2.zip

# cloc
RUN --mount=type=bind,source=packages,target=/tmp/packages,readonly \
    --mount=type=bind,source=download-lib.sh,target=/tmp/download-lib.sh,readonly \
    . /tmp/download-lib.sh && \
    download_required "cloc" "/usr/local/bin/cloc" "https://github.com/AlDanial/cloc/releases/download/v2.12/cloc-2.12.pl" "cloc-2.12.pl" && \
    chmod +x /usr/local/bin/cloc

# editorconfig-checker
RUN --mount=type=bind,source=packages,target=/tmp/packages,readonly \
    --mount=type=bind,source=download-lib.sh,target=/tmp/download-lib.sh,readonly \
    . /tmp/download-lib.sh && \
    EC_VER="4.1.0" && \
    EC_TARBALL_CACHE="editorconfig-checker-linux-amd64-v${EC_VER}.tar.gz" && \
    EC_TARBALL_DL="editorconfig-checker-linux-amd64.tar.gz" && \
    cd /tmp && \
    download_required "editorconfig-checker" "/tmp/${EC_TARBALL_DL}" "https://github.com/editorconfig-checker/editorconfig-checker/releases/download/v${EC_VER}/${EC_TARBALL_DL}" "${EC_TARBALL_CACHE}" && \
    tar xzf "${EC_TARBALL_DL}" editorconfig-checker && \
    install -m 0755 editorconfig-checker /usr/local/bin/editorconfig-checker && \
    rm -f editorconfig-checker "/tmp/${EC_TARBALL_DL}"

# ripgrep (rg) - 公式 musl 静的バイナリ (OL8/9/10 共通、必要ファイルのみ配置して容量増を抑える)
RUN --mount=type=bind,source=packages,target=/tmp/packages,readonly \
    --mount=type=bind,source=download-lib.sh,target=/tmp/download-lib.sh,readonly \
    . /tmp/download-lib.sh && \
    RG_VER="16.0.0" && \
    RG_SHA256="54268ab4643c00a290a29b0086066d64b3f56236dd805ec64629a86f9bd29fd0" && \
    RG_DIR="ripgrep-${RG_VER}-x86_64-unknown-linux-musl" && \
    RG_TARBALL="${RG_DIR}.tar.gz" && \
    cd /tmp && \
    download_required "ripgrep ${RG_VER}" "/tmp/${RG_TARBALL}" "https://github.com/BurntSushi/ripgrep/releases/download/${RG_VER}/${RG_TARBALL}" "${RG_TARBALL}" && \
    echo "${RG_SHA256}  /tmp/${RG_TARBALL}" | sha256sum -c - && \
    tar xzf "${RG_TARBALL}" && \
    gzip -9n "${RG_DIR}/doc/rg.1" && \
    install -d /usr/local/bin /usr/local/share/man/man1 && \
    install -m 0755 "${RG_DIR}/rg" /usr/local/bin/rg && \
    install -m 0644 "${RG_DIR}/doc/rg.1.gz" /usr/local/share/man/man1/rg.1.gz && \
    install -D -m 0644 "${RG_DIR}/complete/rg.bash" /usr/local/share/bash-completion/completions/rg && \
    rm -rf "${RG_DIR}" "/tmp/${RG_TARBALL}" && \
    /usr/local/bin/rg --version | grep -Eq "^ripgrep ${RG_VER}( |$)"

# gh (GitHub CLI)、glab (GitLab CLI)、pwsh (PowerShell)
# dnf のメタデータ取得を 1 回にまとめるため、RPM は同じ RUN で導入する。
RUN --mount=type=bind,source=packages,target=/tmp/packages,readonly \
    --mount=type=bind,source=dnf-retry.sh,target=/tmp/dnf-retry.sh,readonly \
    --mount=type=bind,source=download-lib.sh,target=/tmp/download-lib.sh,readonly \
    . /tmp/download-lib.sh && \
    dnf_retry() { bash /tmp/dnf-retry.sh "$@"; } && \
    cd /tmp && \
    GH_VER="2.108.0" && \
    GH_RPM="gh_${GH_VER}_linux_amd64.rpm" && \
    download_required "gh ${GH_VER}" "/tmp/${GH_RPM}" "https://github.com/cli/cli/releases/download/v${GH_VER}/${GH_RPM}" "${GH_RPM}" && \
    dnf_retry install -y "/tmp/${GH_RPM}" && \
    rm -f "/tmp/${GH_RPM}" && \
    # glab (GitLab CLI)
    GLAB_VER="1.140.0" && \
    GLAB_RPM="glab_${GLAB_VER}_linux_amd64.rpm" && \
    download_required "glab ${GLAB_VER}" "/tmp/${GLAB_RPM}" "https://gitlab.com/gitlab-org/cli/-/releases/v${GLAB_VER}/downloads/${GLAB_RPM}" "${GLAB_RPM}" && \
    dnf_retry install -y "/tmp/${GLAB_RPM}" && \
    rm -f "/tmp/${GLAB_RPM}" && \
    # pwsh (PowerShell)
    PWSH_VER="7.6.11" && \
    PWSH_RPM="powershell-${PWSH_VER}-1.rh.x86_64.rpm" && \
    download_required "pwsh ${PWSH_VER}" "/tmp/${PWSH_RPM}" "https://github.com/PowerShell/PowerShell/releases/download/v${PWSH_VER}/${PWSH_RPM}" "${PWSH_RPM}" && \
    dnf_retry install -y "/tmp/${PWSH_RPM}" && \
    rm -f "/tmp/${PWSH_RPM}" && \
    test -x /usr/bin/pwsh && \
    pwsh --version && \
    python -B /tmp/compact-image.py packages && \
    dnf clean all && \
    rm -f /var/log/dnf* /var/log/hawkey.log && \
    rm -rf /var/cache/dnf

# Go 1.27.5 (OL8/9/10 共通の公式バイナリ、テスト類を除去、GOTOOLCHAIN=local)
# Git のソースビルドを再利用できるよう、Git より後のレイヤーに置く。
COPY install-go.sh /tmp/install-go.sh
RUN --mount=type=bind,source=packages,target=/tmp/packages,readonly \
    bash /tmp/install-go.sh && \
    rm -f /tmp/install-go.sh

# mandb
# man ページを導入するすべての RUN より後に置く (これ以降の Chrome for Testing は man ページを持たない)。
RUN echo "Processing manual pages with mandb..."; \
    mandb > /dev/null 2>&1

# Chrome for Testing (Marp CLI / Puppeteer)
# ARG は宣言より下の RUN すべてのキャッシュキーに含まれるため、使用する RUN の直前で宣言する。
# 配布元は SHA256 を公開していないため、この値は取得したファイルから計算した (取得時に、配信元が返す MD5 と一致することを確認)。
# バージョンを変えるときは、この値も計算し直す。
ARG CHROME_FOR_TESTING_VERSION=158.0.8127.107
ARG CHROME_FOR_TESTING_SHA256=6cd5523dce2a8fe69e1578f36602afcee2ddda3d89ca8030abe25d60929353f7
RUN --mount=type=bind,source=packages,target=/tmp/packages,readonly \
    --mount=type=bind,source=download-lib.sh,target=/tmp/download-lib.sh,readonly \
    . /tmp/download-lib.sh && \
    CHROME_ARCHIVE="chrome-linux64-${CHROME_FOR_TESTING_VERSION}.zip" && \
    CHROME_INSTALL_DIR="/opt/chrome-for-testing/${CHROME_FOR_TESTING_VERSION}" && \
    download_required "Chrome for Testing ${CHROME_FOR_TESTING_VERSION}" "/tmp/${CHROME_ARCHIVE}" "https://storage.googleapis.com/chrome-for-testing-public/${CHROME_FOR_TESTING_VERSION}/linux64/chrome-linux64.zip" "${CHROME_ARCHIVE}" && \
    echo "${CHROME_FOR_TESTING_SHA256}  /tmp/${CHROME_ARCHIVE}" | sha256sum -c - && \
    install -d "${CHROME_INSTALL_DIR}" && \
    unzip -q "/tmp/${CHROME_ARCHIVE}" -d "${CHROME_INSTALL_DIR}" && \
    chown -R root:root /opt/chrome-for-testing && \
    chmod -R a+rX /opt/chrome-for-testing && \
    ln -s "${CHROME_INSTALL_DIR}/chrome-linux64/chrome" /usr/local/bin/chrome && \
    test -x /usr/local/bin/chrome && \
    /usr/local/bin/chrome --version && \
    rm -f "/tmp/${CHROME_ARCHIVE}" && \
    python -B /tmp/compact-image.py packages

# Chrome for Testing を Marp CLI と Puppeteer の既定ブラウザに設定
ENV CHROME_PATH="/usr/local/bin/chrome" \
    PUPPETEER_EXECUTABLE_PATH="/usr/local/bin/chrome" \
    PUPPETEER_SKIP_DOWNLOAD="true"

# Mermaid CLI 用の Puppeteer 設定
# コンテナ内部では Chrome sandbox を利用できないため、インストール済みの Chrome パスと --no-sandbox を明示的に指定します。
RUN install -d /etc/mermaid && \
    printf '%s\n' \
        '{' \
        '  "executablePath": "/usr/local/bin/chrome",' \
        '  "args": ["--no-sandbox"]' \
        '}' > /etc/mermaid/puppeteer-config.json && \
    chmod 0644 /etc/mermaid/puppeteer-config.json

RUN printf '%s\n' \
        'export CHROME_PATH=/usr/local/bin/chrome' \
        'export PUPPETEER_EXECUTABLE_PATH=/usr/local/bin/chrome' \
        'export PUPPETEER_SKIP_DOWNLOAD=true' \
        > /etc/profile.d/chrome-for-testing.sh && \
    chmod 0644 /etc/profile.d/chrome-for-testing.sh

# 追加フォント
# fonts/ の変更でキャッシュを無効化するため、bind mount ではなく COPY を使う。
# 利用者ごとに内容が異なるため、ツール類より後に置く。
COPY --chmod=0644 fonts/ /usr/share/fonts/
# --chmod はサブディレクトリにも適用されるため、ディレクトリの実行権限を戻す。
RUN find /usr/share/fonts -type d -exec chmod 0755 {} + && \
    fc-cache -f > /dev/null 2>&1

# SSH ホストキーの配置または生成
# keys/ に ssh_host_*_key* が存在する場合は /etc/ssh へコピーし、所有者と権限を設定します。
# 存在しない場合は SSH ホストキーを新規生成します。
# ホストキーの再生成後に接続する場合は、ssh-keygen -R "[127.0.0.1]:40822" を実行して過去のホストキーキャッシュを破棄してください。
# keys/ の変更でキャッシュを無効化するため、bind mount ではなく COPY を使う。
COPY keys /tmp/keys/
RUN if [ -n "$(ls -A /tmp/keys/ssh_host_*_key* 2>/dev/null)" ]; then \
        echo "Using existing SSH host keys"; \
        cp /tmp/keys/ssh_host_*_key* /etc/ssh/ && \
        chown root:root /etc/ssh/ssh_host_*_key* && \
        chmod 0600 /etc/ssh/ssh_host_*_key && \
        chmod 0644 /etc/ssh/ssh_host_*_key.pub; \
    else \
        echo "Generating new SSH host keys"; \
        ssh-keygen -A; \
    fi && \
    rm -rf /tmp/*

# wheel グループの sudo 設定
RUN echo "%wheel ALL=(ALL) NOPASSWD: ALL" >/etc/sudoers.d/wheel && \
    chmod 0440 /etc/sudoers.d/wheel && \
    visudo -c

# 利用者による DNF 操作時に明示的な -y 指定を必須化します。
RUN dnf config-manager --save --setopt=assumeyes=False

# 作業用ディレクトリの作成
WORKDIR /workspace

# エントリーポイント用スクリプトの配置
COPY --chmod=0755 entrypoint.sh devcontainer-entrypoint.sh /usr/local/bin/

# ドキュメントの配置 (ビルド時に src/ に提供される)
# README などの更新で他のレイヤーを再ビルドしないよう、末尾に置く。
COPY --chmod=0644 README.md LICENSE NOTICE /usr/share/doc/oracle-linux-dev-container/

# container-release の配置
# ビルドのたびに内容が変わるため、ファイルを扱う命令の中で最後に置く。
COPY --chmod=0644 container-release /etc/container-release

# メタデータラベル
LABEL org.opencontainers.image.title="Oracle Linux ${OL_VERSION} Development Container"
LABEL org.opencontainers.image.description="Oracle Linux ${OL_VERSION} based development container with Node.js, Java, .NET, Python, Doxygen, PlantUML, Inkscape, and other development tools"
LABEL org.opencontainers.image.licenses="GPL-2.0 AND GPL-3.0-or-later AND Apache-2.0 AND LGPL-2.1-or-later AND MIT AND BSD-3-Clause AND PSF-2.0 AND OFL-1.1 AND LicenseRef-Google-Chrome"
LABEL org.opencontainers.image.vendor="hondarer"
LABEL org.opencontainers.image.base.name="oraclelinux:${OL_VERSION}"

# エントリーポイントの設定
ENTRYPOINT ["/bin/sh", "-c", "/usr/local/bin/entrypoint.sh 2>&1 | tee /var/log/entrypoint.log"]
