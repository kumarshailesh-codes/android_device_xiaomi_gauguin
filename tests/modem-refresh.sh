#!/bin/sh
# Host-only regression test. Rewrite the Android paths into a disposable fixture.
set -eu
source_dir=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'chmod -R u+rwX "$work"; rm -r "$work"' EXIT
export root="$work/data" firmware="$work/fw" log="$work/prop"
mkdir -p "$root" "$firmware/verinfo" "$firmware/image/modem_pr/mcfg/configs/carrier" "$work/bin"
sed '/^root=/d; /^firmware=/d' "$source_dir/rootdir/bin/init.radio.sh" > "$work/refresh.sh"
cat > "$work/bin/setprop" <<'EOF'
#!/bin/sh
echo "$*" >> "$log"
EOF
# Android radio:root does not exist on the host. Exercise chown failure separately.
cat > "$work/bin/chown" <<'EOF'
#!/bin/sh
exit "${FAIL_CHOWN:-0}"
EOF
chmod +x "$work/bin/"*
export PATH="$work/bin:$PATH"
echo working > "$root/carrier-old"
refresh() { sh "$work/refresh.sh"; }
expect_failure() {
    if refresh; then echo 'Unexpected success' >&2; exit 1; fi
    test ! -e "$log"
    test "$(cat "$root/carrier-old")" = working
}
expect_failure
echo v2 > "$firmware/verinfo/ver_info.txt"
echo ota > "$firmware/image/modem_pr/mbn_ota.txt"
echo new > "$firmware/image/modem_pr/mcfg/configs/carrier/data"
export FAIL_CHOWN=1
expect_failure
unset FAIL_CHOWN
refresh
test ! -e "$root/carrier-old"
test "$(cat "$root/carrier/data")" = new
test "$(cat "$root/ver_info.txt")" = v2
test "$(cat "$log")" = 'ro.vendor.ril.mbn_copy_completed 1'
refresh
test "$(wc -l < "$log")" -eq 2

# Emulate interruption after the first old entry has moved and before version publication.
chmod u+w "$root"
mkdir "$root/.mbn-prepared" "$root/.mbn-old"
mv "$root/carrier" "$root/.mbn-old/"
echo newer > "$root/.mbn-prepared/carrier-new"
cp "$firmware/image/modem_pr/mbn_ota.txt" "$root/.mbn-prepared/"
echo v3 > "$root/.mbn-prepared/.version"
echo v3 > "$firmware/verinfo/ver_info.txt"
refresh
test "$(cat "$root/carrier-new")" = newer
test "$(cat "$root/ver_info.txt")" = v3
test ! -e "$root/.mbn-old"
echo 'Modem refresh fixtures passed'
