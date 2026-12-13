#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

from extract_utils.fixups_blob import (
    blob_fixup,
    blob_fixups_user_type,
)
from extract_utils.fixups_lib import (
    lib_fixups,
    lib_fixups_user_type,
)
from extract_utils.main import (
    ExtractUtils,
    ExtractUtilsModule,
)

namespace_imports = [
    'device/xiaomi/gauguin',
    'hardware/qcom-caf/common/libqti-perfd-client',
    'hardware/qcom-caf/sm8250',
    'hardware/qcom-caf/wlan',
    'hardware/xiaomi',
    'vendor/qcom/opensource/commonsys/display',
    'vendor/qcom/opensource/commonsys-intf/display',
    'vendor/qcom/opensource/dataservices',
    'vendor/qcom/opensource/display',
]


def lib_fixup_vendor_suffix(lib: str, partition: str, *args, **kwargs):
    return f'{lib}_{partition}' if partition == 'vendor' else None


lib_fixups: lib_fixups_user_type = {
    **lib_fixups,
    (
        'com.qualcomm.qti.dpm.api@1.0',
        'libmmosal',
        'vendor.qti.hardware.fm@1.0',
        'vendor.qti.imsrtpservice@3.0',
    ): lib_fixup_vendor_suffix,
}

blob_fixups: blob_fixups_user_type = {
    'vendor/etc/msm_irqbalance.conf': blob_fixup()
        .regex_replace('IGNORED_IRQ=19,21,38$', 'IGNORED_IRQ=19,21,38,58,212'),
    'vendor/etc/init/init.batterysecret.rc': blob_fixup()
        .regex_replace(' +seclabel u:r:batterysecret:s0\n', ''),
    'vendor/etc/init/init.mi_thermald.rc': blob_fixup()
        .regex_replace(' +seclabel u:r:mi_thermald:s0\n', ''),
    'vendor/lib64/camera/components/com.mi.node.watermark.so': blob_fixup()
        .add_needed('libpiex_shim.so'),
    ('vendor/lib64/libarcsoft_hta.so', 'vendor/lib64/libarcsoft_hdrplus_hvx_stub.so', 'vendor/lib64/libarcsoft_super_night_raw.so', 'vendor/lib64/libmialgo_rfs.so', 'vendor/lib64/libMIAIHDRhvx_interface.so'): blob_fixup()
        .clear_symbol_version('remote_handle_close')
        .clear_symbol_version('remote_handle_invoke')
        .clear_symbol_version('remote_handle_open')
        .clear_symbol_version('remote_register_buf_attr')
        .clear_symbol_version('remote_register_buf')
        .clear_symbol_version('rpcmem_alloc')
        .clear_symbol_version('rpcmem_free')
        .clear_symbol_version('rpcmem_to_fd'),
    ('vendor/lib64/libalhLDC.so', 'vendor/lib64/libalLDC.so'): blob_fixup()
        .clear_symbol_version('AHardwareBuffer_allocate')
        .clear_symbol_version('AHardwareBuffer_describe')
        .clear_symbol_version('AHardwareBuffer_lock')
        .clear_symbol_version('AHardwareBuffer_release')
        .clear_symbol_version('AHardwareBuffer_unlock'),
    'vendor/lib64/vendor.qti.hardware.camera.postproc@1.0-service-impl.so': blob_fixup()
        .sig_replace('E7 09 00 94', '1F 20 03 D5'),
    'vendor/lib/libqcodec2_v4l2codec.so': blob_fixup()
        .sig_replace('04 BF 10 98 50 45 43 D0', '02 D3 10 98 50 45 43 D2'),
    ('vendor/lib64/hw/camera.qcom.so', 'vendor/lib64/libFaceDetectpp-0.5.2.so', 'vendor/lib64/libfacedet.so'): blob_fixup()
        .replace_needed('libmegface.so', 'libfacedet.so')
        .replace_needed('libMegviiFacepp-0.5.2.so', 'libFaceDetectpp-0.5.2.so')
        .replace_needed('megviifacepp_0_5_2_model', 'facedetectpp_0_5_2_model'),
    'vendor/lib64/camera/components/com.vidhance.node.eis.so': blob_fixup()
        # Allocate 0x1000 instead of 0x100 bytes for each android::GraphicBuffer
        # the node constructs; the current one is 0xd30 bytes.
        .sig_replace('02 20 80 52 19 6B 41 29', '02 00 82 52 19 6B 41 29')
        .sig_replace('02 20 80 52 BF 03 1F F8', '02 00 82 52 BF 03 1F F8')
        .sig_replace('02 20 80 52 0D 07 18 12', '02 00 82 52 0D 07 18 12'),
    'vendor/lib64/hw/com.qti.chi.override.so': blob_fixup()
        # Disable VideoEIS v2/v3 checks, bypass EISV3 in DefaultMatchingUsecase,
        # and map 1080p60 (0x803c) and 4K30 (0xf010) to 0x8004 video pipeline
        .sig_replace(
            '00 00 00 00 48 01 00 B0 08 31 43 F9 08 01 40 B9',
            '00 00 00 00 E0 03 1F 2A C0 03 5F D6 08 01 40 B9',
        )
        .sig_replace(
            '00 00 00 00 48 01 00 B0 08 35 43 F9 08 01 40 B9',
            '00 00 00 00 E0 03 1F 2A C0 03 5F D6 08 01 40 B9',
        )
        .sig_replace(
            '88 D8 00 36 A8 12 40 B9 C9 00 90 52',
            '88 D8 00 36 A8 13 00 14 C9 00 90 52',
        )
        .sig_replace(
            'AB 83 1F F8 08 00 40 B9 BF 83 1C F8',
            'AB 83 1F F8 D5 01 00 14 BF 83 1C F8',
        )
        .sig_replace(
            '9C 3B 43 F9 EE 30 00 34 DF 09 00 71 81 00 00 54 8B 00 90 52 08 01 0B 2A 08 13 00 B9 6D 00 90 12 0C 01 0D 0B 9F 2D 00 71 C8 2F 00 54 2E 00 80 52 2F 40 81 52 D0 21 CC 1A 1F 02 0F 6A 20 2F 00 54 BF BE 21 71 F5 DF 81 52 60 83 55 7A 7B 01 80 52 F1 01 80 52 2A 82 9B 1A 5A 1E 00 B4 82 00 90 52 1F 01 02 6B E1 1D 00 54 4B 03 40 B9 7F 05 00 71 81 1D 00 54 83 02 40 39 E3 17 18 37',
            '9C 3B 43 F9 87 01 00 14 05 13 40 B9 87 00 90 52 BF 00 07 6B 40 01 00 54 A7 01 90 52 BF 00 07 6B E0 00 00 54 E7 01 90 52 BF 00 07 6B 80 00 00 54 87 00 9E 52 BF 00 07 6B 41 00 00 54 1F 13 00 B9 08 03 40 B9 1D FE FF 17 60 83 55 7A 7B 01 80 52 A8 12 40 B9 89 07 90 52 1F 01 09 6B 80 00 00 54 09 02 9E 52 1F 01 09 6B 61 00 00 54 88 00 90 52 A8 12 00 B9 50 EC FF 17 E3 17 18 37',
        ),
    'vendor/lib64/libwvhidl.so': blob_fixup()
        .add_needed('libcrypto_shim.so'),
    'vendor/lib64/libdpps.so': blob_fixup()
        .replace_needed('libtinyxml2.so', 'libtinyxml2-v34.so'),
}  # fmt: skip

module = ExtractUtilsModule(
    'gauguin',
    'xiaomi',
    blob_fixups=blob_fixups,
    lib_fixups=lib_fixups,
    namespace_imports=namespace_imports,
)

if __name__ == '__main__':
    utils = ExtractUtils.device(module)
    utils.run()
