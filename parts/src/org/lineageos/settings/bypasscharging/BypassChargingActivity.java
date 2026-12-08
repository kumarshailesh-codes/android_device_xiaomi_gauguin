package org.lineageos.settings.bypasscharging;

import android.os.Bundle;

import com.android.settingslib.collapsingtoolbar.CollapsingToolbarBaseActivity;
import com.android.settingslib.collapsingtoolbar.R;

public class BypassChargingActivity extends CollapsingToolbarBaseActivity {
    private static final String TAG = "bypass_charging";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        if (getSupportFragmentManager().findFragmentByTag(TAG) == null) {
            getSupportFragmentManager()
                    .beginTransaction()
                    .replace(R.id.content_frame, new BypassChargingFragment(), TAG)
                    .commit();
        }
    }
}
