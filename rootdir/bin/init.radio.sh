#!/vendor/bin/sh
# Keep staging under the init-created directory: radio cannot rename children of /data/vendor.
set -eu
root=/data/vendor/modem_config
firmware=/vendor/firmware_mnt
configs=$firmware/image/modem_pr/mcfg/configs
version=$firmware/verinfo/ver_info.txt
ota=$firmware/image/modem_pr/mbn_ota.txt
cd "$root"
umask 077
chmod u+w .
trap 'chmod 0550 .' EXIT

# Only dispose of private staging or retired files, never the active tree.
discard() {
    if [ -d "$1" ]; then
        chmod -R u+rwX "$1"
        rm -r "$1"
    fi
}

# Moving one top-level entry at a time allows an interrupted rename to resume.
# The old tree is retained until all entries, including the version, are installed.
finish_install() {
    if [ -d .mbn-prepared ]; then
        mkdir -p .mbn-old
        for entry in ./*; do
            [ -e "$entry" ] || continue
            mv "$entry" .mbn-old/
        done
        mv .mbn-prepared .mbn-installing
    fi
    if [ -d .mbn-installing ]; then
        for entry in .mbn-installing/*; do
            [ -e "$entry" ] || continue
            mv "$entry" .
        done
        mv .mbn-installing/.version ver_info.txt
        rmdir .mbn-installing
    fi
    discard .mbn-old
}

# A reboot can occur between the version rename and rmdir.
if [ -d .mbn-installing ] && [ ! -e .mbn-installing/.version ]; then
    [ -s ver_info.txt ]
    rmdir .mbn-installing
fi
finish_install
[ -s "$version" ] && [ -f "$ota" ] || exit 1
if [ ! -f .mbn-managed ] || ! cmp -s "$version" ver_info.txt; then
    discard .mbn-staging
    mkdir .mbn-staging
    set -- "$configs"/*
    [ -e "$1" ] || exit 1
    cp --preserve=m -dr "$@" .mbn-staging/
    cp --preserve=m -d "$ota" .mbn-staging/mbn_ota.txt
    cp --preserve=m -d "$version" .mbn-staging/.version
    chown -hR radio:root .mbn-staging
    mv .mbn-staging .mbn-prepared
    finish_install
    touch .mbn-managed
fi
chmod 0550 .
trap - EXIT
setprop ro.vendor.ril.mbn_copy_completed 1
