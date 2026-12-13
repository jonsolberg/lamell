package se.jonsolberg.lamell;

import android.content.Context;
import android.content.pm.PackageManager;
import android.os.Handler;
import android.os.Looper;

import com.garmin.android.connectiq.ConnectIQ;
import com.garmin.android.connectiq.IQApp;
import com.garmin.android.connectiq.IQDevice;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

/**
 * Talks to "Lamell for Garmin" on the user's watch through Garmin Connect
 * (Connect IQ Mobile SDK). Does nothing at all on phones without Garmin Connect.
 *
 * Watch -> phone: {t: "finds", finds: [[id, unixTime, lat, lon, speciesId], ...]}
 *   handed to the page as onWatchFinds(finds).
 * Phone -> watch: {t: "sync", spots: [...], fav: [...], ack: [ids]}
 *   built by the page and sent with send().
 *
 * Messages go straight between the phone and the watch over Bluetooth;
 * nothing is sent anywhere else.
 *
 * Part of Lamell. Copyright (C) 2026 Jon Solberg.
 * Licensed under the GNU General Public License v3.
 */
final class Watch {
    /** Must match the application id in garmin/manifest.xml. */
    static final String APP_ID = "49725032-dccf-42a9-8237-955f0b2dcea3";
    private static final String GARMIN_CONNECT = "com.garmin.android.apps.connectmobile";

    interface Listener {
        /** The SDK is ready: the page should send its spots. */
        void onReady();
        /** Finds marked on the watch, as a JSON array. */
        void onFinds(String json);
    }

    private final Context context;
    private final Listener listener;
    private final Handler main = new Handler(Looper.getMainLooper());
    private final IQApp app = new IQApp(APP_ID);
    private ConnectIQ ciq;
    private boolean ready;
    private final List<IQDevice> devices = new ArrayList<>();

    Watch(Context context, Listener listener) {
        this.context = context.getApplicationContext();
        this.listener = listener;
    }

    static boolean hasGarminConnect(Context c) {
        try {
            c.getPackageManager().getPackageInfo(GARMIN_CONNECT, 0);
            return true;
        } catch (PackageManager.NameNotFoundException e) {
            return false;
        }
    }

    void start() {
        if (!hasGarminConnect(context)) return;
        try {
            ciq = ConnectIQ.getInstance(context, ConnectIQ.IQConnectType.WIRELESS);
            // false: never show Garmin's own "install Garmin Connect" dialogs
            ciq.initialize(context, false, new ConnectIQ.ConnectIQListener() {
                @Override
                public void onSdkReady() {
                    ready = true;
                    register();
                    listener.onReady();
                }

                @Override
                public void onInitializeError(ConnectIQ.IQSdkErrorStatus status) {
                    ready = false;
                }

                @Override
                public void onSdkShutDown() {
                    ready = false;
                }
            });
        } catch (Throwable t) {
            ciq = null;
        }
    }

    void stop() {
        if (ciq == null) return;
        try {
            if (ready) ciq.unregisterAllForEvents();
            ciq.shutdown(context);
        } catch (Throwable ignored) {
        }
        ready = false;
    }

    private void register() {
        devices.clear();
        try {
            List<IQDevice> known = ciq.getKnownDevices();
            if (known == null) return;
            for (IQDevice d : known) {
                devices.add(d);
                ciq.registerForAppEvents(d, app, (device, iqApp, messages, status) -> {
                    if (status != ConnectIQ.IQMessageStatus.SUCCESS || messages == null) return;
                    for (Object m : messages) handle(m);
                });
            }
        } catch (Throwable ignored) {
        }
    }

    private void handle(Object message) {
        if (!(message instanceof Map)) return;
        Map<?, ?> m = (Map<?, ?>) message;
        if (!"finds".equals(String.valueOf(m.get("t")))) return;
        Object finds = m.get("finds");
        JSONArray out = new JSONArray();
        if (finds instanceof List) {
            for (Object f : (List<?>) finds) {
                if (!(f instanceof List)) continue;
                List<?> l = (List<?>) f;
                if (l.size() < 5) continue;
                try {
                    out.put(new JSONArray()
                            .put(String.valueOf(l.get(0)))
                            .put(num(l.get(1)))
                            .put(num(l.get(2)))
                            .put(num(l.get(3)))
                            .put(num(l.get(4))));
                } catch (Exception ignored) {
                }
            }
        }
        // Also an empty list: the watch just started and wants the spots.
        main.post(() -> listener.onFinds(out.toString()));
    }

    private static double num(Object o) {
        return o instanceof Number ? ((Number) o).doubleValue() : 0;
    }

    /** Sends a sync message (JSON from the page) to every known watch. */
    void send(String json) {
        if (ciq == null || !ready) return;
        main.post(() -> {
            try {
                Object msg = toJava(new JSONObject(json));
                for (IQDevice d : devices) {
                    try {
                        ciq.sendMessage(d, app, msg, (device, iqApp, status) -> { });
                    } catch (Throwable ignored) {
                        // watch not connected or app not installed on it
                    }
                }
            } catch (Throwable ignored) {
            }
        });
    }

    /** JSON to the Map/List/Number/String objects the SDK sends to the watch. */
    private static Object toJava(Object v) throws Exception {
        if (v instanceof JSONObject) {
            JSONObject o = (JSONObject) v;
            Map<String, Object> m = new HashMap<>();
            Iterator<String> it = o.keys();
            while (it.hasNext()) {
                String k = it.next();
                m.put(k, toJava(o.get(k)));
            }
            return m;
        }
        if (v instanceof JSONArray) {
            JSONArray a = (JSONArray) v;
            List<Object> l = new ArrayList<>();
            for (int i = 0; i < a.length(); i++) l.add(toJava(a.get(i)));
            return l;
        }
        if (v instanceof Long) {
            long n = (Long) v;
            if (n >= Integer.MIN_VALUE && n <= Integer.MAX_VALUE) return (int) n;
            return n;
        }
        if (v == JSONObject.NULL) return null;
        return v;
    }
}
