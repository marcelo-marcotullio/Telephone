#!/bin/sh
#
# Downloads, verifies and builds Opus, LibreSSL and PJSIP into ThirdParty/,
# following the steps in README.md. Usage: scripts/build-dependencies.sh
#
# PREFIX  where the libraries are installed (default: ThirdParty)
# WORK    where sources are downloaded and built (default: build/dependencies)

set -eu

ROOT=$(cd "$(dirname "$0")/.." && pwd)
PREFIX=${PREFIX:-$ROOT/ThirdParty}
WORK=${WORK:-$ROOT/build/dependencies}
PATCHES=$ROOT/ThirdParty/PJSIP/patches
FLAGS='-arch arm64 -arch x86_64 -Os -mmacosx-version-min=15.6'
JOBS=$(sysctl -n hw.ncpu)

case "$PREFIX$WORK" in
    *' '*) echo 'error: the paths must not contain spaces' >&2; exit 1 ;;
esac

# fetch <url> <file> <sha256>
fetch() {
    [ -f "$2" ] || curl -fsSL -o "$2" "$1"
    echo "$3  $2" | shasum -a 256 -c -
}

mkdir -p "$WORK"
cd "$WORK"

echo '==> Opus'
fetch https://archive.mozilla.org/pub/opus/opus-1.3.1.tar.gz opus-1.3.1.tar.gz \
    65b58e1e25b2a114157014736a3d9dfeaad8d41be1c8179866f144a2fb44ff9d
rm -rf opus-1.3.1 && tar xzf opus-1.3.1.tar.gz
(
    cd opus-1.3.1
    ./configure --prefix="$PREFIX/Opus" --disable-shared CFLAGS="$FLAGS"
    make -j"$JOBS"
    make install
) > opus.log 2>&1 || { echo "error: see $WORK/opus.log" >&2; exit 1; }

echo '==> LibreSSL'
fetch https://ftp.openbsd.org/pub/OpenBSD/LibreSSL/libressl-3.1.5.tar.gz libressl-3.1.5.tar.gz \
    2c13ddcec5081c0e7ba7f93d8370a91911173090f1922007e1d90de274500494
rm -rf libressl-3.1.5 && tar xzf libressl-3.1.5.tar.gz
(
    cd libressl-3.1.5
    ./configure --prefix="$PREFIX/LibreSSL" --disable-shared CFLAGS="$FLAGS"
    make -j"$JOBS"
    make install
) > libressl.log 2>&1 || { echo "error: see $WORK/libressl.log" >&2; exit 1; }

echo '==> PJSIP'
fetch https://codeload.github.com/pjsip/pjproject/tar.gz/2.10 pjproject-2.10.tar.gz \
    936a4c5b98601b52325463a397ddf11ab4106c6a7b04f8dc7cdd377efbb597de
rm -rf pjproject-2.10 && tar xzf pjproject-2.10.tar.gz
(
    cd pjproject-2.10
    cat > pjlib/include/pj/config_site.h <<'CONFIG'
#define PJSIP_DONT_SWITCH_TO_TCP 1
#define PJSUA_MAX_ACC 32
#define PJMEDIA_RTP_PT_TELEPHONE_EVENTS 101
#define PJ_DNS_MAX_IP_IN_A_REC 32
#define PJ_DNS_SRV_MAX_ADDR 32
#define PJSIP_MAX_RESOLVED_ADDRESSES 32
#define PJ_HAS_IPV6 1
CONFIG
    for patch in sock_qos_darwin os_core_unix coreaudio_dev; do
        patch -p0 -i "$PATCHES/$patch.patch"
    done
    ./configure --prefix="$PREFIX/PJSIP" --with-opus="$PREFIX/Opus" --with-ssl="$PREFIX/LibreSSL" \
        --disable-video --disable-libyuv --disable-libwebrtc --host=arm-apple-darwin \
        CFLAGS="$FLAGS -DNDEBUG" CXXFLAGS="$FLAGS -DNDEBUG"
    make lib
    make install
) > pjsip.log 2>&1 || { echo "error: see $WORK/pjsip.log" >&2; exit 1; }

echo "Done. Libraries are in $PREFIX"
