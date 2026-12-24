package com.supertws.dubokutv;

import android.util.Base64;
import org.json.JSONException;
import org.json.JSONObject;
import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;

/** Short-lived phone-assisted account linking for the TV family panel. */
public final class FamilyAuthClient {
    private static final String BASE = CloudSyncClient.BASE_URL;
    private static final int MAX_RESPONSE_BYTES = 65536;
    private FamilyAuthClient() { }

    public static JSONObject create(String familyId, String familySecret) throws Exception {
        return create(familyId, familySecret, true, defaultDeviceName());
    }

    public static JSONObject create(String familyId, String familySecret, boolean join) throws Exception {
        return create(familyId, familySecret, join, defaultDeviceName());
    }

    public static JSONObject create(String familyId, String familySecret, boolean join, String deviceName) throws Exception {
        CloudSyncClient.registerFamilyForAuth(familyId, familySecret);
        String path = "/v1/family-auth/sessions?familyId=" + enc(familyId) + (join ? "&mode=join" : "");
        String cleanName = sanitizeDeviceName(deviceName);
        if (!cleanName.isEmpty()) path += "&deviceName=" + enc(cleanName);
        return request("POST", path, familySecret, null);
    }

    private static String defaultDeviceName() {
        return sanitizeDeviceName(android.os.Build.MODEL);
    }

    private static String sanitizeDeviceName(String value) {
        if (value == null) return "";
        StringBuilder sb = new StringBuilder();
        boolean lastSpace = false;
        for (int i = 0; i < value.length() && sb.length() < 64; i++) {
            char c = value.charAt(i);
            if (c < 32 || c == 127) continue;
            if (Character.isWhitespace(c)) {
                if (sb.length() > 0 && !lastSpace) {
                    sb.append(' ');
                    lastSpace = true;
                }
            } else {
                sb.append(c);
                lastSpace = false;
            }
        }
        return sb.toString().trim();
    }

    public static JSONObject status(String sessionId, String pollSecret) throws Exception {
        return request("GET", "/v1/family-auth/sessions/" + enc(sessionId), pollSecret, null);
    }

    public static void cancel(String sessionId, String pollSecret) throws Exception {
        request("POST", "/v1/family-auth/sessions/" + enc(sessionId) + "/cancel", pollSecret, "{}");
    }

    public static JSONObject claimFamily(String sessionId, String ticket) throws Exception {
        return request("POST", "/v1/family-auth/sessions/" + enc(sessionId) + "/claim", ticket, "{}");
    }

    public static JSONObject accounts(String familyId, String familySecret) throws Exception {
        return request("GET", "/v1/families/" + enc(familyId) + "/accounts", familySecret, null);
    }

    public static String qrImageDataUri(String sessionId) throws Exception {
        if (!sessionId.matches("[A-Za-z0-9_-]{43}")) throw new IllegalArgumentException("invalid_session");
        HttpURLConnection connection = null;
        try {
            connection = (HttpURLConnection) new URL(BASE + "/auth/qr/" + sessionId + ".svg").openConnection();
            CloudSyncClient.configureTls(connection);
            connection.setConnectTimeout(5000);
            connection.setReadTimeout(5000);
            connection.setRequestProperty("Accept", "image/svg+xml");
            int code = connection.getResponseCode();
            if (code < 200 || code >= 300) throw new IllegalStateException("qr_http_" + code);
            String type = connection.getContentType();
            if (type == null || !type.toLowerCase(java.util.Locale.US).startsWith("image/svg+xml")) {
                throw new IllegalStateException("qr_invalid_content_type");
            }
            InputStream input = connection.getInputStream();
            ByteArrayOutputStream output = new ByteArrayOutputStream();
            byte[] buffer = new byte[1024];
            int count;
            while ((count = input.read(buffer)) >= 0) {
                if (output.size() + count > 16384) throw new IllegalStateException("qr_too_large");
                output.write(buffer, 0, count);
            }
            input.close();
            byte[] svg = output.toByteArray();
            String markup = new String(svg, "UTF-8").trim();
            if (!markup.startsWith("<svg") || !markup.endsWith("</svg>")) throw new IllegalStateException("qr_invalid_svg");
            return "data:image/svg+xml;base64," + Base64.encodeToString(svg, Base64.NO_WRAP);
        } finally { if (connection != null) connection.disconnect(); }
    }

    private static JSONObject request(String method, String path, String secret, String body) throws Exception {
        HttpURLConnection connection = null;
        try {
            connection = (HttpURLConnection) new URL(BASE + path).openConnection();
            CloudSyncClient.configureTls(connection);
            connection.setRequestMethod(method);
            connection.setConnectTimeout(5000);
            connection.setReadTimeout(5000);
            connection.setRequestProperty("Accept", "application/json");
            connection.setRequestProperty("Authorization", "Bearer " + secret);
            if (body != null) {
                connection.setDoOutput(true);
                connection.setRequestProperty("Content-Type", "application/json; charset=utf-8");
                OutputStream output = connection.getOutputStream();
                output.write(body.getBytes("UTF-8"));
                output.close();
            }
            int code = connection.getResponseCode();
            InputStream input = code >= 400 ? connection.getErrorStream() : connection.getInputStream();
            if (input == null) throw new IllegalStateException(code < 200 || code >= 300 ? ("http_" + code) : "request_failed");
            ByteArrayOutputStream output = new ByteArrayOutputStream();
            try {
                byte[] buffer = new byte[1024];
                int count;
                while ((count = input.read(buffer)) >= 0) {
                    if (output.size() + count > MAX_RESPONSE_BYTES) throw new IllegalStateException("response_too_large");
                    output.write(buffer, 0, count);
                }
            } finally { input.close(); }
            String response = output.toString("UTF-8");
            if (code < 200 || code >= 300) {
                String errorCode = null;
                try {
                    errorCode = new JSONObject(response).optString("error", "");
                } catch (JSONException ignored) { }
                if (errorCode != null && !errorCode.isEmpty()) {
                    throw new IllegalStateException(errorCode);
                }
                String summary = response.replaceAll("<[^>]*>", " ")
                        .replaceAll("[^\\x20-\\x7E]", "")
                        .replaceAll("\\s+", " ")
                        .trim();
                if (summary.length() > 64) summary = summary.substring(0, 64);
                throw new IllegalStateException(summary.isEmpty() ? ("http_" + code) : ("http_" + code + ": " + summary));
            }
            return new JSONObject(response);
        } finally { if (connection != null) connection.disconnect(); }
    }

    private static String enc(String value) throws Exception { return URLEncoder.encode(value, "UTF-8"); }
}
