package com.supertws.dubokutv;

import android.content.Context;
import android.content.res.Resources;
import android.graphics.drawable.Drawable;
import android.os.Build;
import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStreamReader;
import java.io.IOException;
import java.net.HttpURLConnection;
import java.net.InetAddress;
import java.net.URL;
import java.net.UnknownHostException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Enumeration;
import java.util.List;
import java.util.Properties;
import javax.net.ssl.SSLSocket;

public final class DubokuCompat {

    private static int sDnsCounter = 0;
    private static File sCacheFile = null;
    private static final Properties sCacheProps = new Properties();
    private static final Object sLock = new Object();
    private static boolean sPropsLoaded = false;

    // Default Seed IPs (Cloudflare & TMDB)
    private static final byte[][] DEFAULT_CF_IPS = new byte[][] {
        new byte[] { (byte) 104, (byte) 16, (byte) 133, (byte) 229 },
        new byte[] { (byte) 104, (byte) 16, (byte) 132, (byte) 229 },
        new byte[] { (byte) 104, (byte) 18, (byte) 2, (byte) 161 },
        new byte[] { (byte) 104, (byte) 19, (byte) 44, (byte) 10 },
        new byte[] { (byte) 162, (byte) 159, (byte) 135, (byte) 42 },
        new byte[] { (byte) 104, (byte) 17, (byte) 24, (byte) 14 }
    };

    private static final byte[][] DEFAULT_TMDB_IPS = new byte[][] {
        new byte[] { (byte) 143, (byte) 244, (byte) 50, (byte) 83 },
        new byte[] { (byte) 143, (byte) 244, (byte) 50, (byte) 88 },
        new byte[] { (byte) 143, (byte) 244, (byte) 50, (byte) 212 },
        new byte[] { (byte) 169, (byte) 150, (byte) 249, (byte) 164 }
    };

    public static void init(Context context) {
        if (context == null) return;
        synchronized (sLock) {
            try {
                File filesDir = context.getFilesDir();
                if (filesDir != null) {
                    sCacheFile = new File(filesDir, "duboku_net_cache.properties");
                    loadPropsLocked();
                }
            } catch (Throwable t) {
                logWarn("init failed: " + t);
            }
        }
    }

    private static void loadPropsLocked() {
        if (sPropsLoaded || sCacheFile == null || !sCacheFile.exists()) {
            sPropsLoaded = true;
            return;
        }
        FileInputStream fis = null;
        try {
            fis = new FileInputStream(sCacheFile);
            sCacheProps.load(fis);
            sPropsLoaded = true;
            if (pruneStaleLocked()) {
                savePropsLocked();
            }
        } catch (Throwable t) {
            logWarn("loadProps failed: " + t);
        } finally {
            if (fis != null) {
                try { fis.close(); } catch (Throwable ignored) {}
            }
        }
    }

    private static void savePropsLocked() {
        if (sCacheFile == null) return;
        FileOutputStream fos = null;
        try {
            fos = new FileOutputStream(sCacheFile);
            sCacheProps.store(fos, "Duboku Network Cache");
        } catch (Throwable t) {
            logWarn("saveProps failed: " + t);
        } finally {
            if (fos != null) {
                try { fos.close(); } catch (Throwable ignored) {}
            }
        }
    }

    private static boolean pruneStaleLocked() {
        long now = System.currentTimeMillis();
        long dnsMaxAge = 14L * 24L * 3600L * 1000L; // 14 days
        long proxyMaxAge = 7L * 24L * 3600L * 1000L; // 7 days
        boolean changed = false;
        Enumeration<?> e = sCacheProps.propertyNames();
        List<String> toRemove = new ArrayList<String>();
        while (e.hasMoreElements()) {
            String key = (String) e.nextElement();
            String val = sCacheProps.getProperty(key);
            if (val != null) {
                int pipe = val.indexOf('|');
                if (pipe >= 0) {
                    try {
                        long ts = Long.parseLong(val.substring(pipe + 1).trim());
                        if (now - ts > dnsMaxAge) {
                            toRemove.add(key);
                        }
                    } catch (Throwable ignored) {
                        toRemove.add(key);
                    }
                } else if (key.startsWith("proxy.")) {
                    try {
                        long ts = Long.parseLong(val.trim());
                        if (now - ts > proxyMaxAge) {
                            toRemove.add(key);
                        }
                    } catch (Throwable ignored) {
                        toRemove.add(key);
                    }
                }
            }
        }
        for (String k : toRemove) {
            sCacheProps.remove(k);
            changed = true;
        }
        // Cap total properties to 64 items by evicting oldest entries to avoid unbounded growth
        while (sCacheProps.size() > 64) {
            String oldestKey = null;
            long oldestTs = Long.MAX_VALUE;
            Enumeration<?> all = sCacheProps.propertyNames();
            while (all.hasMoreElements()) {
                String key = (String) all.nextElement();
                String val = sCacheProps.getProperty(key);
                long ts = 0L;
                if (val != null) {
                    int pipe = val.indexOf('|');
                    try {
                        ts = Long.parseLong((pipe >= 0 ? val.substring(pipe + 1) : val).trim());
                    } catch (Throwable ignored) {
                        ts = 0L;
                    }
                }
                if (oldestKey == null || ts < oldestTs) {
                    oldestKey = key;
                    oldestTs = ts;
                }
            }
            if (oldestKey == null) break;
            sCacheProps.remove(oldestKey);
            changed = true;
        }
        return changed;
    }

    public static void evictHost(String hostname) {
        if (hostname == null) return;
        synchronized (sLock) {
            boolean changed = false;
            String key = "dns." + hostname;
            if (sCacheProps.containsKey(key)) {
                sCacheProps.remove(key);
                changed = true;
            }
            if (changed) {
                savePropsLocked();
            }
        }
    }

    public static void markProxyHost(String hostname) {
        if (hostname == null || hostname.isEmpty()) return;
        String lower = hostname.toLowerCase(java.util.Locale.US);
        if (lower.equals("iyf.tv") || lower.endsWith(".iyf.tv")
                || lower.equals("tmdb.org") || lower.endsWith(".tmdb.org")) return;
        long now = System.currentTimeMillis();
        String key = "proxy." + lower;
        synchronized (sLock) {
            String existing = sCacheProps.getProperty(key);
            if (existing != null) {
                try {
                    long ts = Long.parseLong(existing.trim());
                    if (now - ts >= 0L && now - ts < 24L * 3600L * 1000L) {
                        return;
                    }
                } catch (Throwable ignored) {}
            }
            sCacheProps.setProperty(key, String.valueOf(now));
            pruneStaleLocked();
            savePropsLocked();
        }
    }

    public static boolean isProxyHost(String hostname) {
        if (hostname == null) return false;
        String lower = hostname.toLowerCase(java.util.Locale.US);
        if (lower.equals("iyf.tv") || lower.endsWith(".iyf.tv")
                || lower.equals("tmdb.org") || lower.endsWith(".tmdb.org")) return true;
        synchronized (sLock) {
            String val = sCacheProps.getProperty("proxy." + lower);
            if (val != null) {
                try {
                    long ts = Long.parseLong(val.trim());
                    // Active for 7 days
                    if (System.currentTimeMillis() - ts < 7L * 24L * 3600L * 1000L) {
                        return true;
                    }
                } catch (Throwable ignored) {}
            }
        }
        return false;
    }

    public static Drawable getDrawable(Resources res, int id, Resources.Theme theme) {
        if (Build.VERSION.SDK_INT >= 23) {
            return res.getDrawable(id, theme);
        }
        return res.getDrawable(id);
    }

    public static int getColor(Resources res, int id, Resources.Theme theme) {
        if (Build.VERSION.SDK_INT >= 23) {
            return res.getColor(id, theme);
        }
        return res.getColor(id);
    }

    public static android.net.Network getActiveNetwork(android.net.ConnectivityManager cm) {
        if (Build.VERSION.SDK_INT >= 23) {
            return cm.getActiveNetwork();
        }
        return null;
    }

    public static android.graphics.Point getDisplayModeSize(android.view.Display display) {
        if (Build.VERSION.SDK_INT >= 23) {
            android.view.Display.Mode m = display.getMode();
            return new android.graphics.Point(m.getPhysicalWidth(), m.getPhysicalHeight());
        }
        android.graphics.Point p = new android.graphics.Point();
        display.getRealSize(p);
        return p;
    }

    public static android.media.AudioTrack createAudioTrack(
            android.media.AudioAttributes attrs, int sampleRate, int channelConfig,
            int encoding, int bufferSizeInBytes, int sessionId, int transferMode) {
        if (Build.VERSION.SDK_INT >= 23) {
            android.media.AudioFormat fmt = new android.media.AudioFormat.Builder()
                    .setSampleRate(sampleRate)
                    .setChannelMask(channelConfig)
                    .setEncoding(encoding)
                    .build();
            return new android.media.AudioTrack.Builder()
                    .setAudioAttributes(attrs)
                    .setAudioFormat(fmt)
                    .setTransferMode(transferMode)
                    .setBufferSizeInBytes(bufferSizeInBytes)
                    .setSessionId(sessionId)
                    .build();
        }
        int usage = attrs != null ? attrs.getUsage() : android.media.AudioAttributes.USAGE_MEDIA;
        int streamType = android.media.AudioManager.STREAM_MUSIC;
        if (usage == android.media.AudioAttributes.USAGE_ALARM) {
            streamType = android.media.AudioManager.STREAM_ALARM;
        } else if (usage == android.media.AudioAttributes.USAGE_NOTIFICATION_RINGTONE) {
            streamType = android.media.AudioManager.STREAM_RING;
        } else if (usage == android.media.AudioAttributes.USAGE_NOTIFICATION) {
            streamType = android.media.AudioManager.STREAM_NOTIFICATION;
        } else if (usage == android.media.AudioAttributes.USAGE_VOICE_COMMUNICATION) {
            streamType = android.media.AudioManager.STREAM_VOICE_CALL;
        }
        return new android.media.AudioTrack(streamType, sampleRate, channelConfig,
                encoding, bufferSizeInBytes, transferMode, sessionId);
    }

    public static int writeAudioTrack(android.media.AudioTrack track, java.nio.ByteBuffer buffer, int sizeInBytes, int writeMode) {
        if (Build.VERSION.SDK_INT < 23) {
            writeMode = 0;
        }
        return track.write(buffer, sizeInBytes, writeMode);
    }

    public static String fixImageUrl(String url) {
        url = rewriteChinaImageUrl(url);
        if (Build.VERSION.SDK_INT < 26) {
            if (url != null && url.startsWith("https://")) {
                return "http://" + url.substring(8);
            }
        }
        return url;
    }

    public static String rewriteChinaImageUrl(String url) {
        if (url != null && isChinaEnvironment()) {
            String host = extractHost(url);
            if (host != null
                    && !host.equals("cleanyourtv-img-proxy.netlify.app")
                    && !host.equals("wsrv.nl") && !host.endsWith(".wsrv.nl")
                    && !host.equals("weserv.nl") && !host.endsWith(".weserv.nl")
                    && isProxyHost(host)) {
                try {
                    return "https://cleanyourtv-img-proxy.netlify.app/img?url="
                            + java.net.URLEncoder.encode(url, "UTF-8");
                } catch (Throwable ignored) {
                    return url;
                }
            }
        }
        return url;
    }

    private static String extractHost(String url) {
        if (url == null) return null;
        try {
            int start = url.indexOf("://");
            if (start < 0) return null;
            start += 3;
            int end = url.length();
            for (int i = start; i < end; i++) {
                char c = url.charAt(i);
                if (c == '/' || c == '?' || c == '#') {
                    end = i;
                    break;
                }
            }
            int at = url.lastIndexOf('@', end - 1);
            if (at >= start) start = at + 1;
            int colon = url.indexOf(':', start);
            if (colon >= 0 && colon < end) {
                end = colon;
            }
            if (end <= start) return null;
            return url.substring(start, end).toLowerCase(java.util.Locale.US);
        } catch (Throwable ignored) {
            return null;
        }
    }

    private static String applySchemeCompat(String url) {
        if (Build.VERSION.SDK_INT < 26 && url != null && url.startsWith("https://")) {
            return "http://" + url.substring(8);
        }
        return url;
    }

    private static String resolveRedirectUrl(String baseUrl, String location) {
        if (baseUrl == null || location == null) return null;
        String loc = location.trim();
        if (loc.isEmpty()) return null;
        for (int i = 0; i < loc.length(); i++) {
            char c = loc.charAt(i);
            if (c == '/' || c == '?' || c == '#') break;
            if (c == ':') {
                String scheme = loc.substring(0, i);
                if ((!"http".equalsIgnoreCase(scheme) && !"https".equalsIgnoreCase(scheme))
                        || loc.length() <= i + 2 || loc.charAt(i + 1) != '/' || loc.charAt(i + 2) != '/') {
                    return null;
                }
                break;
            }
        }
        try {
            URL resolved = new URL(new URL(baseUrl), loc);
            String proto = resolved.getProtocol();
            String host = resolved.getHost();
            if ((!"http".equalsIgnoreCase(proto) && !"https".equalsIgnoreCase(proto))
                    || host == null || host.isEmpty()) {
                return null;
            }
            return resolved.toString();
        } catch (java.net.MalformedURLException e) {
            return null;
        }
    }

    public static okhttp3.i0 executeImageRequest(okhttp3.z client, okhttp3.c0 request, String url) throws java.io.IOException {
        java.io.IOException lastEx = null;
        okhttp3.i0 lastResp = null;
        String curUrl = url;

        // Try direct request with redirect following (up to 3 hops)
        for (int hop = 0; hop < 3; hop++) {
            try {
                okhttp3.c0 curReq = request;
                if (curUrl != null && !curUrl.equals(url)) {
                    okhttp3.b0 b = request.b();
                    b.f(curUrl);
                    curReq = b.b();
                }
                okhttp3.i0 resp = com.google.firebase.perf.network.FirebasePerfOkHttpClient.execute(client.a(curReq));
                if (resp.i() || resp.d == 304) {
                    return resp;
                }
                // Handle 301, 302, 307, 308 redirects
                if (resp.d == 301 || resp.d == 302 || resp.d == 307 || resp.d == 308) {
                    String loc = resp.g != null ? resp.g.a("Location") : null;
                    String nextUrl = resolveRedirectUrl(curUrl, loc);
                    if (nextUrl != null) {
                        logImageHttpCode(curUrl, resp.d);
                        if (resp.i != null) {
                            try { resp.i.close(); } catch (Throwable ignored) {}
                        }
                        curUrl = applySchemeCompat(nextUrl);
                        continue;
                    }
                }
                // Check 403 or 451 hotlink/geo-blocking
                if ((resp.d == 403 || resp.d == 451) && isChinaEnvironment()) {
                    String h = extractHost(curUrl);
                    if (h != null) {
                        markProxyHost(h);
                    }
                }
                logImageHttpCode(curUrl, resp.d);
                lastResp = resp;
                break;
            } catch (java.io.IOException e) {
                logImageError(curUrl, e);
                lastEx = e;
                String h = extractHost(curUrl);
                if (h != null) {
                    evictHost(h);
                }
                break;
            } catch (IllegalArgumentException e) {
                logImageError(curUrl, e);
                lastEx = new java.io.IOException(e);
                break;
            }
        }

        // Retry via proxy fallbacks on any direct failure
        if (url != null) {
            String rawUrl = url;
            String reqHost = extractHost(url);
            if (reqHost != null && (reqHost.equals("cleanyourtv-img-proxy.netlify.app")
                    || reqHost.equals("wsrv.nl") || reqHost.endsWith(".wsrv.nl")
                    || reqHost.equals("weserv.nl") || reqHost.endsWith(".weserv.nl"))) {
                int qIdx = url.indexOf('?');
                if (qIdx >= 0) {
                    String query = url.substring(qIdx + 1);
                    for (String pair : query.split("&")) {
                        if (pair.startsWith("url=")) {
                            try {
                                String decoded = java.net.URLDecoder.decode(pair.substring(4), "UTF-8");
                                if (!decoded.isEmpty()) {
                                    rawUrl = decoded;
                                }
                            } catch (Throwable ignored) {}
                            break;
                        }
                    }
                }
            }
            String encodedRaw;
            try {
                encodedRaw = java.net.URLEncoder.encode(rawUrl, "UTF-8");
            } catch (Throwable ignored) {
                encodedRaw = rawUrl;
            }
            String[] proxies = isChinaEnvironment()
                ? new String[] { "https://cleanyourtv-img-proxy.netlify.app/img?url=" + encodedRaw }
                : new String[] {
                    "https://cleanyourtv-img-proxy.netlify.app/img?url=" + encodedRaw,
                    "https://wsrv.nl/?url=" + encodedRaw,
                    "https://images.weserv.nl/?url=" + encodedRaw
                };
            for (String p : proxies) {
                String target = applySchemeCompat(p);
                if (target.equals(url)) {
                    continue;
                }
                if (lastResp != null && lastResp.i != null) {
                    try {
                        lastResp.i.close();
                    } catch (Throwable ignored) {
                    }
                    lastResp = null;
                }
                try {
                    okhttp3.b0 b = request.b();
                    b.f(target);
                    okhttp3.i0 retryResp = com.google.firebase.perf.network.FirebasePerfOkHttpClient.execute(client.a(b.b()));
                    if (retryResp.i() || retryResp.d == 304) {
                        String rawHost = extractHost(rawUrl);
                        if (rawHost != null) {
                            markProxyHost(rawHost);
                        }
                        android.util.Log.e("DubokuImg", "RETRY_OK " + target);
                        return retryResp;
                    }
                    logImageHttpCode(target, retryResp.d);
                    lastResp = retryResp;
                } catch (java.io.IOException e2) {
                    logImageError(target, e2);
                    lastEx = e2;
                } catch (IllegalArgumentException e2) {
                    logImageError(target, e2);
                    lastEx = new java.io.IOException(e2);
                }
            }
        }

        if (lastResp != null) {
            return lastResp;
        }
        if (lastEx != null) {
            throw lastEx;
        }
        return com.google.firebase.perf.network.FirebasePerfOkHttpClient.execute(client.a(request));
    }

    public static boolean isChinaEnvironment() {
        try {
            String tz = java.util.TimeZone.getDefault().getID();
            if (tz != null && (tz.contains("Shanghai") || tz.contains("Chongqing") || tz.contains("Harbin") || tz.contains("Urumqi") || tz.contains("Asia/Beijing") || tz.contains("PRC") || tz.contains("GMT+08:00") || tz.contains("GMT+8"))) {
                return true;
            }
            String country = java.util.Locale.getDefault().getCountry();
            if (country != null && "CN".equalsIgnoreCase(country)) {
                return true;
            }
        } catch (Throwable ignored) {
            // Ignore reflection / security issues
        }
        return false;
    }

    public static InetAddress[] resolveHost(String hostname) throws UnknownHostException {
        if (hostname == null || hostname.isEmpty()) {
            throw new UnknownHostException("Empty host");
        }

        boolean isCfHost = hostname.endsWith(".dbokutv.com") || hostname.equals("dbokutv.com")
                || hostname.endsWith(".duboku.tv") || hostname.equals("duboku.tv")
                || hostname.equals("wsrv.nl") || hostname.endsWith(".wsrv.nl")
                || hostname.endsWith(".weserv.nl") || hostname.endsWith(".iyf.tv");
        boolean isTmdb = hostname.equals("image.tmdb.org") || hostname.endsWith(".tmdb.org");

        if (isChinaEnvironment()) {
            // 1. Check disk-persisted / memory cache (< 24h)
            InetAddress[] cached = getCachedAddresses(hostname);
            if (cached != null && cached.length > 0) {
                return rotate(cached);
            }

            // 2. Query HTTPDNS (119.29.29.29)
            InetAddress[] httpDnsAddrs = queryHttpDns(hostname);
            if (httpDnsAddrs != null && httpDnsAddrs.length > 0) {
                putCachedAddresses(hostname, httpDnsAddrs);
                return rotate(httpDnsAddrs);
            }

            // 3. Fallback to hardcoded seed IPs if known CF or TMDB domain
            if (isCfHost) {
                return rotate(getSeedAddresses(hostname, DEFAULT_CF_IPS));
            }
            if (isTmdb) {
                return rotate(getSeedAddresses(hostname, DEFAULT_TMDB_IPS));
            }
        }

        // Overseas or non-China: standard system DNS resolution
        try {
            InetAddress[] addrs = InetAddress.getAllByName(hostname);
            if (addrs != null && addrs.length > 0) {
                return addrs;
            }
        } catch (Throwable ignored) {}

        if (isCfHost) {
            return rotate(getSeedAddresses(hostname, DEFAULT_CF_IPS));
        }
        if (isTmdb) {
            return rotate(getSeedAddresses(hostname, DEFAULT_TMDB_IPS));
        }
        throw new UnknownHostException(hostname);
    }

    private static InetAddress[] getCachedAddresses(String hostname) {
        synchronized (sLock) {
            String val = sCacheProps.getProperty("dns." + hostname);
            if (val != null) {
                int pipe = val.indexOf('|');
                if (pipe > 0) {
                    try {
                        long ts = Long.parseLong(val.substring(pipe + 1).trim());
                        // 24-hour DNS TTL
                        if (System.currentTimeMillis() - ts < 24L * 3600L * 1000L) {
                            String[] ipStrs = val.substring(0, pipe).split(",");
                            List<InetAddress> list = new ArrayList<InetAddress>();
                            for (String ipStr : ipStrs) {
                                byte[] ipBytes = parseIpv4Bytes(ipStr.trim());
                                if (ipBytes != null) {
                                    list.add(InetAddress.getByAddress(hostname, ipBytes));
                                }
                            }
                            if (!list.isEmpty()) {
                                return list.toArray(new InetAddress[0]);
                            }
                        }
                    } catch (Throwable ignored) {}
                }
            }
        }
        return null;
    }

    private static void putCachedAddresses(String hostname, InetAddress[] addrs) {
        if (hostname == null || addrs == null || addrs.length == 0) return;
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < addrs.length; i++) {
            if (i > 0) sb.append(',');
            sb.append(addrs[i].getHostAddress());
        }
        sb.append('|').append(System.currentTimeMillis());
        synchronized (sLock) {
            sCacheProps.setProperty("dns." + hostname, sb.toString());
            pruneStaleLocked();
            savePropsLocked();
        }
    }

    private static InetAddress[] queryHttpDns(String hostname) {
        HttpURLConnection conn = null;
        try {
            URL u = new URL("http://119.29.29.29/d?dn=" + hostname);
            conn = (HttpURLConnection) u.openConnection();
            conn.setConnectTimeout(1500);
            conn.setReadTimeout(1500);
            conn.setUseCaches(false);
            if (conn.getResponseCode() == 200) {
                BufferedReader reader = null;
                String line;
                try {
                    reader = new BufferedReader(new InputStreamReader(conn.getInputStream()));
                    line = reader.readLine();
                } finally {
                    if (reader != null) {
                        try { reader.close(); } catch (Throwable ignored) {}
                    }
                }
                if (line != null && !line.trim().isEmpty()) {
                    String[] parts = line.trim().split(";");
                    List<InetAddress> list = new ArrayList<InetAddress>();
                    for (String part : parts) {
                        byte[] ip = parseIpv4Bytes(part.trim());
                        if (ip != null) {
                            list.add(InetAddress.getByAddress(hostname, ip));
                        }
                    }
                    if (!list.isEmpty()) {
                        return list.toArray(new InetAddress[0]);
                    }
                }
            }
        } catch (Throwable t) {
            logWarn("queryHttpDns failed for " + hostname + ": " + t);
        } finally {
            if (conn != null) {
                try { conn.disconnect(); } catch (Throwable ignored) {}
            }
        }
        return null;
    }

    private static byte[] parseIpv4Bytes(String ipStr) {
        if (ipStr == null) return null;
        String[] parts = ipStr.split("\\.");
        if (parts.length != 4) return null;
        try {
            byte[] b = new byte[4];
            for (int i = 0; i < 4; i++) {
                int val = Integer.parseInt(parts[i]);
                if (val < 0 || val > 255) return null;
                b[i] = (byte) val;
            }
            return b;
        } catch (Throwable t) {
            return null;
        }
    }

    private static InetAddress[] getSeedAddresses(String hostname, byte[][] seedIps) throws UnknownHostException {
        InetAddress[] addrs = new InetAddress[seedIps.length];
        for (int i = 0; i < seedIps.length; i++) {
            addrs[i] = InetAddress.getByAddress(hostname, seedIps[i]);
        }
        return addrs;
    }

    private static InetAddress[] rotate(InetAddress[] all) {
        if (all == null || all.length <= 1) return all;
        int offset = (sDnsCounter++ & 0x7fffffff) % all.length;
        InetAddress[] rotated = new InetAddress[all.length];
        for (int i = 0; i < all.length; i++) {
            rotated[i] = all[(i + offset) % all.length];
        }
        return rotated;
    }

    public static void enableTls12(SSLSocket socket) {
        if (Build.VERSION.SDK_INT < 26) {
            try {
                String[] supported = socket.getSupportedProtocols();
                if (supported != null) {
                    boolean hasTls12 = false;
                    for (String p : supported) {
                        if ("TLSv1.2".equals(p)) {
                            hasTls12 = true;
                            break;
                        }
                    }
                    if (hasTls12) {
                        String[] enabled = socket.getEnabledProtocols();
                        List<String> list = new ArrayList<String>();
                        if (enabled != null) {
                            list.addAll(Arrays.asList(enabled));
                        }
                        if (!list.contains("TLSv1.2")) {
                            list.add("TLSv1.2");
                        }
                        if (!list.contains("TLSv1.1")) {
                            list.add("TLSv1.1");
                        }
                        socket.setEnabledProtocols(list.toArray(new String[0]));
                    }
                }
            } catch (Throwable ignored) {
            }
        }
    }

    public static void logImageError(String url, Throwable t) {
        try {
            android.util.Log.e("DubokuImg", "FAIL url=" + url + " err=" + t);
        } catch (Throwable ignored) {
        }
    }

    public static void logImageHttpCode(String url, int code) {
        try {
            android.util.Log.e("DubokuImg", "HTTP " + code + " url=" + url);
        } catch (Throwable ignored) {
        }
    }

    private static void logWarn(String msg) {
        try {
            android.util.Log.w("DubokuCompat", msg);
        } catch (Throwable ignored) {
        }
    }

    private DubokuCompat() {
    }
}
