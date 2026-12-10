/*
 * Copyright (C) 2023 The LineageOS Project
 *
 * SPDX-License-Identifier: Apache-2.0
 */

#define LOG_TAG "libnotifyaudiohal"

#include <android/hardware/audio/7.0/IDevicesFactory.h>
#include <errno.h>
#include <log/log.h>
#include <string.h>

using android::sp;
using android::hardware::audio::V7_0::IDevicesFactory;
using android::hardware::audio::V7_0::IPrimaryDevice;
using android::hardware::audio::V7_0::Result;

static int ultrasound_enable(int enable) {
    ALOGD("ultrasound_enable: %d", enable);
    auto factory = IDevicesFactory::getService();
    if (factory == nullptr) return -ENODEV;
    int status = -ENODEV;
    auto opened = factory->openPrimaryDevice([&](Result retval, const sp<IPrimaryDevice>& result) {
        if (retval == Result::OK && result != nullptr) {
            auto applied = result->setParameters({}, {{"ultrasound-sensor", std::to_string(enable)}});
            status = applied.isOk() && static_cast<Result>(applied) == Result::OK ? 0 : -EIO;
        }
    });
    return opened.isOk() ? status : -EIO;
}

extern "C" int elliptic_notify_audio_hal(char* param) {
    if (!param) return -EINVAL;
    if (!strcmp(param, "ultrasound-proximity=1")) {
        return ultrasound_enable(1);
    } else if (!strcmp(param, "ultrasound-proximity=0")) {
        return ultrasound_enable(0);
    }

    return 0;
}

extern "C" bool elliptic_ultrasound_supported() {
    return true;
}
