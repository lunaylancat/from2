#!/usr/bin/env bash
set -euo pipefail

PKGNAME="from2"
PKGVER="1.0.0"
API_URL="https://lancat.de/from2/api.php"

WORKDIR="$(mktemp -d /tmp/from2-install.XXXXXX)"
cleanup() { rm -rf "$WORKDIR"; }
trap cleanup EXIT

if [ "$EUID" -eq 0 ]; then
  echo "Bitte nicht als root ausführen (makepkg/xbps-src verweigern root; sudo wird intern genutzt)." >&2
  exit 1
fi

# 1. CLI-Client schreiben
cat <<EOF > "$WORKDIR/from2"
#!/usr/bin/env bash
set -euo pipefail

API_URL="${API_URL}"

if [ "\$#" -ne 2 ]; then
  echo "usage: \$(basename "\$0") <input> <output>" >&2
  exit 2
fi

in_file="\$1"
out_file="\$2"

if [ ! -f "\$in_file" ]; then
  echo "not possible: input file not found" >&2
  exit 1
fi

tmp_body="\$(mktemp)"
tmp_hdr="\$(mktemp)"
trap 'rm -f "\$tmp_body" "\$tmp_hdr"' EXIT

http_code="\$(
  curl -sS -D "\$tmp_hdr" -o "\$tmp_body" -w "%{http_code}" \\
    -F "file=@\${in_file}" \\
    -F "target_name=\$(basename "\$out_file")" \\
    "\$API_URL"
)"

if [ "\$http_code" -ne 200 ] || grep -qiE '^X-From2-Error:\\s*1' "\$tmp_hdr"; then
  if [ -s "\$tmp_body" ]; then
    cat "\$tmp_body" >&2
  else
    echo "not possible" >&2
  fi
  exit 1
fi

mv "\$tmp_body" "\$out_file"
trap - EXIT
rm -f "\$tmp_hdr"
EOF
chmod +x "$WORKDIR/from2"

install_arch_pacman() {
  echo "[from2] pacman/makepkg erkannt -> baue Arch-Paket..."
  cat <<EOF > "$WORKDIR/PKGBUILD"
pkgname=${PKGNAME}
pkgver=${PKGVER}
pkgrel=1
pkgdesc="Remote file converter CLI client for lancat.de/from2"
arch=('any')
license=('MIT')
depends=('bash' 'curl' 'coreutils' 'grep')
source=('from2')
sha256sums=('SKIP')

package() {
  install -Dm755 "\$srcdir/from2" "\$pkgdir/usr/bin/from2"
  for alias in frm2 fm2 f2; do
    ln -sf from2 "\$pkgdir/usr/bin/\${alias}"
  done
}
EOF
  (
    cd "$WORKDIR"
    makepkg -f --noconfirm
    sudo pacman -U --noconfirm "${PKGNAME}-${PKGVER}-1-any.pkg.tar.zst"
  )
}

install_void_xbps_src() {
  local vp_dir="${VOID_PACKAGES:-$HOME/void-packages}"
  echo "[from2] kein pacman -> nutze xbps-src (${vp_dir})..."
  mkdir -p "${vp_dir}/srcpkgs/${PKGNAME}/files"
  cp "$WORKDIR/from2" "${vp_dir}/srcpkgs/${PKGNAME}/files/from2"

  cat <<EOF > "${vp_dir}/srcpkgs/${PKGNAME}/template"
pkgname=${PKGNAME}
version=${PKGVER}
revision=1
archs="x86_64 i686 armv6l armv7l aarch64"
depends="bash curl"
short_desc="Remote file converter CLI client for lancat.de/from2"
maintainer="Lunay Lancat <lunaylancat@outlook.de>"
license="MIT"
homepage="https://lancat.de/from2/"

do_install() {
    vbin "\${FILESDIR}/from2"
    vmkdir usr/bin
    for alias in frm2 fm2 f2; do
        ln -sf from2 "\${DESTDIR}/usr/bin/\${alias}"
    done
}
EOF

  (
    cd "$vp_dir"
    unset XBPS_TARGET_ARCH XBPS_ARCH || true
    ./xbps-src -N pkg "${PKGNAME}" 2>/dev/null || ./xbps-src pkg "${PKGNAME}"
    sudo xbps-install --repository=hostdir/binpkgs "${PKGNAME}"
  )
}

install_standalone_fallback() {
  echo "[from2] kein pacman/xbps-src -> installiere nach /usr/local/bin + Uninstaller..."
  sudo install -Dm755 "$WORKDIR/from2" /usr/local/bin/from2
  for alias in frm2 fm2 f2; do
    sudo ln -sf from2 "/usr/local/bin/${alias}"
  done

  sudo tee /usr/local/bin/uninstall-from2 >/dev/null <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
sudo rm -f /usr/local/bin/from2 /usr/local/bin/frm2 /usr/local/bin/fm2 /usr/local/bin/f2 /usr/local/bin/uninstall-from2
EOF
  sudo chmod +x /usr/local/bin/uninstall-from2
}

if command -v pacman >/dev/null 2>&1 && command -v makepkg >/dev/null 2>&1; then
  install_arch_pacman
elif command -v xbps-install >/dev/null 2>&1 && [ -x "${VOID_PACKAGES:-$HOME/void-packages}/xbps-src" ]; then
  install_void_xbps_src || {
    echo "[from2] xbps-src fehlgeschlagen -> Fallback auf /usr/local/bin..." >&2
    install_standalone_fallback
  }
else
  install_standalone_fallback
fi

echo "[from2] fertig. Test: fm2 bild.png bild.jpg"
