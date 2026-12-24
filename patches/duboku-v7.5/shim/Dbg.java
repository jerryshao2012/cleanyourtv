package com.supertws.dubokutv;

import android.util.Log;

/** Stripped no-op/Logcat startup breadcrumb helper matching packaged Dbg.smali. */
public final class Dbg {
    private Dbg() {
    }

    public static void install() {
    }

    public static void stage(String s) {
        Log.i("DubokuDbg", s);
    }

    public static void stage(String s, int v) {
        Log.i("DubokuDbg", s + "=" + v);
    }
}
