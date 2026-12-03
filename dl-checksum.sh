#!/usr/bin/env sh

set -e

MIRROR=https://github.com/projectcalico/calico/releases/download
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

# https://github.com/projectcalico/calico/releases/download/v3.23.2/calicoctl-darwin-amd64

dl()
{
    local ver="$1"
    local os="$2"
    local arch="$3"
    local suffix="${4:-}"
    local url="$MIRROR/v$ver/calicoctl-$os-$arch$suffix"
    local lfile="$DIR/calicoctl-$os-$arch-$ver$suffix"
    local sum

    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url";
    then
        echo "failed to download $url" >&2
        exit 1
    fi
    sum=$(sha256sum "$lfile" | awk '{print $1}')
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$';
    then
        echo "bad sha256 for $url: '$sum'" >&2
        exit 1
    fi
    rm -f "$lfile"

    printf "    # %s\n" "$url"
    printf "    %s-%s: sha256:%s\n" "$os" "$arch" "$sum"
}

dl_ver() {
    local ver="$1"
    printf "  '%s':\n" "$ver"
    dl "$ver" darwin amd64
    dl "$ver" darwin arm64
    dl "$ver" linux amd64
    dl "$ver" linux arm64
    dl "$ver" linux ppc64le
    dl "$ver" linux s390x
    dl "$ver" windows amd64 .exe
}

for v in "${@:-3.33.1}"
do
    dl_ver "$v"
done
