package com.lakkisr4.salat;

import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.content.Context;
import android.media.AudioAttributes;
import android.net.Uri;
import android.os.Build;

import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;

@CapacitorPlugin(name = "AdhanChannel")
public class AdhanChannelPlugin extends Plugin {
    @PluginMethod
    public void create(PluginCall call) {
        if (Build.VERSION.SDK_INT >= 26) {
            Context c = getContext();
            NotificationManager nm = (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE);
            Uri uri = Uri.parse("android.resource://" + c.getPackageName() + "/raw/adhan");
            AudioAttributes aa = new AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ALARM)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build();
            NotificationChannel ch = new NotificationChannel("adhan_alarm", "Adhan", NotificationManager.IMPORTANCE_HIGH);
            ch.setDescription("Prayer time adhan");
            ch.setSound(uri, aa);
            ch.enableVibration(true);
            ch.setVibrationPattern(new long[]{0, 500, 250, 500, 250, 800});
            ch.setLockscreenVisibility(1);
            try { ch.setBypassDnd(true); } catch (Exception e) { }
            nm.createNotificationChannel(ch);
        }
        call.resolve();
    }
}
