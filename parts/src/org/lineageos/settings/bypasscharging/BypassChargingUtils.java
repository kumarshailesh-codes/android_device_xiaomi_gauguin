package org.lineageos.settings.bypasscharging;

import android.content.ComponentName;
import android.content.Context;
import android.preference.PreferenceManager;
import android.service.quicksettings.TileService;
import android.util.Log;

import java.io.BufferedReader;
import java.io.FileReader;
import java.io.FileWriter;
import java.io.IOException;

public final class BypassChargingUtils {
    private static final String TAG = "BypassCharging";
    private static final String KEY = "bypass_charging_mode";
    private static final String NODE = "/sys/class/power_supply/battery/bypass_charging";

    // Keep the existing preference values (0/2); the dedicated kernel ABI is boolean.
    static int readMode() {
        try (BufferedReader reader = new BufferedReader(new FileReader(NODE))) {
            String value = reader.readLine();
            if (value != null) {
                value = value.trim();
                if ("1".equals(value)) return 2;
                if ("0".equals(value)) return 0;
            }
        } catch (IOException | SecurityException e) {
            Log.w(TAG, "Cannot read bypass vote", e);
        }
        return -1;
    }

    private static boolean writeMode(int mode) {
        try (FileWriter writer = new FileWriter(NODE)) {
            writer.write(mode == 2 ? "1" : "0");
        } catch (IOException | SecurityException e) {
            Log.w(TAG, "Cannot set bypass vote", e);
            return false;
        }
        return readMode() == mode;
    }

    static synchronized boolean setBypassMode(Context context, int mode) {
        if ((mode != 0 && mode != 2) || !writeMode(mode)) return false;
        PreferenceManager.getDefaultSharedPreferences(context).edit()
                .putString(KEY, String.valueOf(mode)).apply();
        TileService.requestListeningState(
                context, new ComponentName(context, BypassChargingTile.class));
        return true;
    }

    public static synchronized void restore(Context context) {
        String saved = PreferenceManager.getDefaultSharedPreferences(context).getString(KEY, "0");
        if (!writeMode("2".equals(saved) ? 2 : 0)) Log.w(TAG, "Could not restore bypass vote");
    }
}
