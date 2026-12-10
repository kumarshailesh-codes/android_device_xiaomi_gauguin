package org.lineageos.settings.bypasscharging;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.res.ColorStateList;
import android.os.BatteryManager;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.TextView;

import androidx.preference.Preference;
import androidx.preference.PreferenceFragmentCompat;

import com.android.settingslib.widget.LayoutPreference;
import com.android.settingslib.widget.MainSwitchPreference;

import org.lineageos.settings.R;

import java.util.Locale;

public class BypassChargingFragment extends PreferenceFragmentCompat
        implements Preference.OnPreferenceChangeListener {

    private static final long REFRESH_INTERVAL_MS = 1500L;

    private MainSwitchPreference mSwitchPref;
    private Preference mPathPref;
    private Preference mThermalPref;

    private FrameLayout mIconBg;
    private ImageView mIconView;
    private TextView mBatteryPctView;
    private TextView mPowerSourceView;
    private TextView mStatusPillView;
    private TextView mCurrentView;
    private TextView mTempView;
    private TextView mVoltageView;

    private final Handler mHandler = new Handler(Looper.getMainLooper());
    private final Runnable mPollRunnable = new Runnable() {
        @Override
        public void run() {
            refreshAll(null);
            mHandler.postDelayed(this, REFRESH_INTERVAL_MS);
        }
    };

    private final BroadcastReceiver mBatteryReceiver = new BroadcastReceiver() {
        @Override
        public void onReceive(Context context, Intent intent) {
            refreshAll(intent);
        }
    };

    @Override
    public void onCreatePreferences(Bundle savedInstanceState, String rootKey) {
        setPreferencesFromResource(R.xml.bypass_charging, rootKey);

        LayoutPreference header = findPreference("bypass_header");
        if (header != null) {
            mIconBg = header.findViewById(R.id.bypass_icon_bg);
            mIconView = header.findViewById(R.id.bypass_icon);
            mBatteryPctView = header.findViewById(R.id.bypass_battery_pct);
            mPowerSourceView = header.findViewById(R.id.bypass_power_source);
            mStatusPillView = header.findViewById(R.id.bypass_status_pill);
            mCurrentView = header.findViewById(R.id.bypass_metric_current);
            mTempView = header.findViewById(R.id.bypass_metric_temp);
            mVoltageView = header.findViewById(R.id.bypass_metric_voltage);
        }

        mSwitchPref = findPreference("bypass_charging_switch");
        if (mSwitchPref != null) {
            mSwitchPref.setOnPreferenceChangeListener(this);
        }
        mPathPref = findPreference("bypass_power_path");
        mThermalPref = findPreference("bypass_thermal_info");
    }

    @Override
    public void onStart() {
        super.onStart();
        IntentFilter filter = new IntentFilter(Intent.ACTION_BATTERY_CHANGED);
        Intent sticky = requireContext().registerReceiver(mBatteryReceiver, filter);
        refreshAll(sticky);
        mHandler.removeCallbacks(mPollRunnable);
        mHandler.postDelayed(mPollRunnable, REFRESH_INTERVAL_MS);
    }

    @Override
    public void onStop() {
        super.onStop();
        mHandler.removeCallbacks(mPollRunnable);
        try {
            requireContext().unregisterReceiver(mBatteryReceiver);
        } catch (IllegalArgumentException ignored) {
        }
    }

    @Override
    public boolean onPreferenceChange(Preference preference, Object newValue) {
        if (preference == mSwitchPref) {
            boolean enable = Boolean.TRUE.equals(newValue);
            int targetMode = enable ? 2 : 0;
            if (!BypassChargingUtils.setBypassMode(requireContext(), targetMode)) {
                refreshAll(null);
                return false;
            }
            refreshAll(null);
            return true;
        }
        return false;
    }

    private void refreshAll(Intent batteryIntent) {
        Context ctx = getContext();
        if (ctx == null) return;

        if (batteryIntent == null) {
            batteryIntent = ctx.registerReceiver(null, new IntentFilter(Intent.ACTION_BATTERY_CHANGED));
        }

        int mode = BypassChargingUtils.readMode();
        boolean available = mode >= 0;
        boolean bypassOn = mode == 2;

        if (mSwitchPref != null) {
            mSwitchPref.setEnabled(available);
            mSwitchPref.setChecked(bypassOn);
            mSwitchPref.setSummary(available
                    ? (bypassOn ? R.string.bypass_charging_enabled : R.string.bypass_switch_summary)
                    : R.string.bypass_charging_unavailable);
        }

        int plugged = batteryIntent != null
                ? batteryIntent.getIntExtra(BatteryManager.EXTRA_PLUGGED, 0) : 0;
        int level = batteryIntent != null
                ? batteryIntent.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) : -1;
        int tempTenths = batteryIntent != null
                ? batteryIntent.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, -1) : -1;
        int voltageMv = batteryIntent != null
                ? batteryIntent.getIntExtra(BatteryManager.EXTRA_VOLTAGE, -1) : -1;

        BatteryManager bm = ctx.getSystemService(BatteryManager.class);
        long currentUa = bm != null
                ? bm.getLongProperty(BatteryManager.BATTERY_PROPERTY_CURRENT_NOW) : Long.MIN_VALUE;

        if (mBatteryPctView != null) {
            mBatteryPctView.setText(level >= 0
                    ? String.format(Locale.US, "%d%%", level) : "--%");
        }

        if (mPowerSourceView != null) {
            if (plugged == BatteryManager.BATTERY_PLUGGED_AC) {
                mPowerSourceView.setText(R.string.bypass_source_ac);
            } else if (plugged == BatteryManager.BATTERY_PLUGGED_USB) {
                mPowerSourceView.setText(R.string.bypass_source_usb);
            } else {
                mPowerSourceView.setText(R.string.bypass_source_unplugged);
            }
        }

        if (mCurrentView != null) {
            if (currentUa != Long.MIN_VALUE) {
                long currentMa = Math.abs(currentUa) > 10000 ? currentUa / 1000 : currentUa;
                mCurrentView.setText(String.format(Locale.US, "%+d mA", currentMa));
            } else {
                mCurrentView.setText("-- mA");
            }
        }

        if (mTempView != null) {
            mTempView.setText(tempTenths >= 0
                    ? String.format(Locale.US, "%.1f °C", tempTenths / 10.0f) : "-- °C");
        }

        if (mVoltageView != null) {
            mVoltageView.setText(voltageMv > 0
                    ? String.format(Locale.US, "%.2f V", voltageMv / 1000.0f) : "-- V");
        }

        boolean externalPower = plugged != 0;
        int pillTextRes;
        int containerColorRes;
        int accentColorRes;

        if (!available) {
            pillTextRes = R.string.bypass_status_unavailable;
            containerColorRes = R.color.bypass_error_container;
            accentColorRes = R.color.bypass_error_accent;
        } else if (bypassOn) {
            pillTextRes = R.string.bypass_status_active;
            containerColorRes = R.color.bypass_active_container;
            accentColorRes = R.color.bypass_active_accent;
        } else if (externalPower) {
            pillTextRes = R.string.bypass_status_charging;
            containerColorRes = R.color.bypass_charging_container;
            accentColorRes = R.color.bypass_charging_accent;
        } else {
            pillTextRes = R.string.bypass_status_idle;
            containerColorRes = R.color.bypass_idle_container;
            accentColorRes = R.color.bypass_idle_accent;
        }

        int containerColor = ctx.getColor(containerColorRes);
        int accentColor = ctx.getColor(accentColorRes);

        if (mStatusPillView != null) {
            mStatusPillView.setText(pillTextRes);
            mStatusPillView.setBackgroundTintList(ColorStateList.valueOf(containerColor));
            mStatusPillView.setTextColor(accentColor);
        }
        if (mIconBg != null) {
            mIconBg.setBackgroundTintList(ColorStateList.valueOf(containerColor));
        }
        if (mIconView != null) {
            mIconView.setImageTintList(ColorStateList.valueOf(accentColor));
        }

        if (mPathPref != null) {
            if (bypassOn && externalPower) {
                mPathPref.setSummary(R.string.bypass_path_direct);
            } else if (externalPower) {
                mPathPref.setSummary(R.string.bypass_path_normal);
            } else {
                mPathPref.setSummary(R.string.bypass_path_battery);
            }
        }
        if (mThermalPref != null) {
            mThermalPref.setSummary(bypassOn
                    ? R.string.bypass_thermal_bypass_desc
                    : R.string.bypass_thermal_normal_desc);
        }
    }
}
