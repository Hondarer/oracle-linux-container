# Dockerfile の RUN から source する、外部パッケージ取得用の関数群。bind mount で参照する。
#
# src/packages (/tmp/packages) に事前ダウンロード済みのファイルがあればそれを使い、
# なければ URL から取得する。取得はフォールバック URL を含めてリトライする。
#
# 使い方: . /tmp/download-lib.sh
#   download_required <表示名> <保存先> <URL> <packages 内のファイル名> [<フォールバック URL>...]
#   download_optional <表示名> <保存先> <URL> <packages 内のファイル名> [<フォールバック URL>...]
# 環境変数: DOWNLOAD_MAX_ATTEMPTS (既定値: 4)

DOWNLOAD_MAX_ATTEMPTS="${DOWNLOAD_MAX_ATTEMPTS:-4}"

download_with_retry() {
    level="$1"
    name="$2"
    dest="$3"
    shift 3
    attempt=1
    while [ "${attempt}" -le "${DOWNLOAD_MAX_ATTEMPTS}" ]; do
        for url in "$@"; do
            echo "=== download (${level}) attempt ${attempt}/${DOWNLOAD_MAX_ATTEMPTS}: ${name} ==="
            echo "url: ${url}"
            if curl --fail --location --show-error --connect-timeout 30 --max-time 600 -o "${dest}" "${url}"; then
                return 0
            fi
            status="$(curl --location --silent --output /dev/null --write-out '%{http_code}' "${url}" || echo curl_failed)"
            echo "${level}: failed to download ${name} from ${url} (http_status=${status})" >&2
        done
        if [ "${attempt}" -lt "${DOWNLOAD_MAX_ATTEMPTS}" ]; then
            sleep_sec=$((attempt * 20))
            echo "${level}: retrying ${name} in ${sleep_sec}s..." >&2
            sleep "${sleep_sec}"
        fi
        attempt=$((attempt + 1))
    done
    return 1
}

download_required() {
    name="$1"
    dest="$2"
    url="$3"
    cache="$4"
    shift 4
    if [ -f "/tmp/packages/${cache}" ]; then
        echo "=== using cached package: ${name} (/tmp/packages/${cache}) ==="
        cp "/tmp/packages/${cache}" "${dest}"
    else
        if ! download_with_retry "ERROR" "${name}" "${dest}" "${url}" "$@"; then
            echo "ERROR: failed to download ${name}" >&2
            echo "ERROR: source_urls=${url} $*" >&2
            return 1
        fi
    fi
}

download_optional() {
    name="$1"
    dest="$2"
    url="$3"
    cache="$4"
    shift 4
    if [ -f "/tmp/packages/${cache}" ]; then
        echo "=== using cached package: ${name} (/tmp/packages/${cache}) ==="
        cp "/tmp/packages/${cache}" "${dest}"
    else
        if ! download_with_retry "Warning" "${name}" "${dest}" "${url}" "$@"; then
            echo "Warning: failed to download ${name}" >&2
            echo "Warning: source_urls=${url} $*" >&2
            rm -f "${dest}"
            return 0
        fi
    fi
}
