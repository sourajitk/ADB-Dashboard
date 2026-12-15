package io.github.sourajitk.adbdashboard;

import android.content.Context;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.drawable.Drawable;
import android.os.Looper;
import android.util.Base64;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.nio.charset.StandardCharsets;

/**
 * Reports what adb has no command for about installed apps. It runs on the
 * device through app_process, as the adb shell user, and only reads.
 *
 * <p>{@code info} prints one line per installed package, tab separated: the
 * name, the label and the version name (both base64 UTF-8), the size of its
 * APKs in bytes, and 1 if it is debuggable or else 0.
 *
 * <p>{@code icons <pixels> <package>...} prints one line per package: the name,
 * a tab, and the icon as base64 PNG. The icon is left empty when it cannot be
 * drawn.
 */
public final class AppHelper {
    private AppHelper() {}

    public static void main(String[] args) throws Exception {
        PackageManager packages = systemContext().getPackageManager();
        if (args[0].equals("info")) {
            printInfo(packages);
        } else {
            int size = Integer.parseInt(args[1]);
            for (int i = 2; i < args.length; i++) {
                String icon = icon(packages, args[i], size);
                System.out.println(args[i] + '\t' + icon);
            }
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

    private static void printInfo(PackageManager packages) {
        for (PackageInfo found : packages.getInstalledPackages(0)) {
            ApplicationInfo app = found.applicationInfo;
            if (app == null) {
                continue;
            }
            try {
                String label = app.loadLabel(packages).toString();
                boolean debuggable =
                        (app.flags & ApplicationInfo.FLAG_DEBUGGABLE) != 0;
                System.out.println(String.join("\t",
                        found.packageName,
                        encode(label),
                        encode(found.versionName),
                        Long.toString(size(app)),
                        debuggable ? "1" : "0"));
            } catch (Exception | OutOfMemoryError error) {
                // One broken app must not stop the others.
                continue;
            }
        }
    }

    private static String encode(String text) {
        byte[] bytes = text == null
                ? new byte[0]
                : text.getBytes(StandardCharsets.UTF_8);
        return Base64.encodeToString(bytes, Base64.NO_WRAP);
    }

    /** The base APK and any split APKs, not the app's data. */
    private static long size(ApplicationInfo app) {
        long total = app.sourceDir == null ? 0 : new File(app.sourceDir).length();
        if (app.splitSourceDirs != null) {
            for (String split : app.splitSourceDirs) {
                total += new File(split).length();
            }
        }
        return total;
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
