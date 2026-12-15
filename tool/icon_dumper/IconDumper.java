package io.github.sourajitk.adbdashboard;

import android.content.Context;
import android.content.pm.PackageManager;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.drawable.Drawable;
import android.os.Looper;
import android.util.Base64;

import java.io.ByteArrayOutputStream;

/**
 * Prints the launcher icons of installed apps. It runs on the device through
 * app_process, as the adb shell user, and only reads.
 *
 * <p>Arguments: the icon size in pixels, then package names. For each package
 * it prints one line: the name, a tab, and the icon as base64 PNG. The icon is
 * left empty when it cannot be drawn.
 */
public final class IconDumper {
    private IconDumper() {}

    public static void main(String[] args) throws Exception {
        int size = Integer.parseInt(args[0]);
        PackageManager packages = systemContext().getPackageManager();
        for (int i = 1; i < args.length; i++) {
            System.out.println(args[i] + '\t' + icon(packages, args[i], size));
        }
        // The system threads started above would keep the process alive.
        System.exit(0);
    }

    /** A plain app_process program has no Context, so one is borrowed. */
    private static Context systemContext() throws Exception {
        Looper.prepareMainLooper();
        Class<?> type = Class.forName("android.app.ActivityThread");
        Object thread = type.getMethod("systemMain").invoke(null);
        return (Context) type.getMethod("getSystemContext").invoke(thread);
    }

    private static String icon(PackageManager packages, String name, int size) {
        try {
            Drawable drawable = packages.getApplicationIcon(name);
            Bitmap bitmap =
                    Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888);
            drawable.setBounds(0, 0, size, size);
            drawable.draw(new Canvas(bitmap));
            ByteArrayOutputStream png = new ByteArrayOutputStream();
            bitmap.compress(Bitmap.CompressFormat.PNG, 100, png);
            bitmap.recycle();
            return Base64.encodeToString(png.toByteArray(), Base64.NO_WRAP);
        } catch (Exception | OutOfMemoryError error) {
            // One broken app must not stop the others.
            return "";
        }
    }
}
