# Duboku v7.5 browser feasibility

**Research date:** 31 December 2026
**Scope:** Read-only review of repository sources, the owner-provided Android evidence report, and public provider pages. No provider-private requests, media downloads, credential extraction, sign-in, builds, device operations, or sync writes were performed.

## Executive summary

The owner build played an HLS stream on one Sony Android TV session, with Media3 selecting an AVC decoder and AAC audio. Static app sources show separate catalog, search, detail, episode, and playback-address flows. The provider also exposes a public watch-page URL, but that does not establish an embeddable player, a documented API, or browser authorization.

The owner’s family history service already uses HTTPS request/response snapshots. Its Android sync behavior and credentials do not by themselves provide browser authorization or device discovery. This research did not test a browser player or the deployed CORS configuration.

**Android evidence does not establish browser compatibility, provider authorization, or rights to access or reuse catalog, artwork, player, or media.**

## Evidence method and repository locators

The primary input was the owner evidence report at `/var/folders/tf/bx1ch8j90fl00rpjv8mf5t7r0000gn/T/duboku-feasibility.XejCKOVa.txt` (read-only evidence dated 31 December 2026). It correlates the patch overlay with `apks/common/Updated独播库TV_v7.5.apk`; the report records identical SHA-256 `3b83ad84976e7b9dbec66c199e6855b13a253c783e394c2f15c515574257d3a6` for that APK and the Sony session’s `after.apk`.

The patch is an overlay. Below, `P` means `cleanyourtv/patches/duboku-v7.5`; `S` means `P/smali_classes3/com/supertws/dubokutv`; `V` means `S/presentation/screens/videoPlayer`; and `W` means `P/r2-sync-worker/src/index.ts`. Where an app class is absent from the patch, APK methods, DEX debug line numbers, and offsets prefixed `+` refer to the APK disassembly as cited by the evidence report. These are static observations, not live protocol captures.

## Catalog and home

**Verified in the inspected app build:** The home catalog flow calls a request helper and handles either JSON or parsed HTML. The HTML path reads `myui-panel` groups, section titles and “more” links, vod-list boxes, thumbnails, and detail labels. Category pages have a separate flow with title, filters, video list, and pagination fields. Local code also reorders home sections.

**References:** APK `data.repositories.MovieRepositoryImpl$getHomeMovieCatalogList$1.invokeSuspend` (`+0020`, `+0026`); `P/smali_classes3/sa/a.smali` (lines 291–551); APK `qa/j.<clinit>` (`+0009–001a`); APK `com.google.firebase.b.u(Document)` (debug lines 6–306); `P/smali_classes3/qa/m.smali` (lines 34 and 860ff); `P/smali_classes3/sa/a.smali` (lines 7–254) and APK `qa/a.<clinit>`.

**Unknown:** Current endpoint availability, a stable public schema, and whether a third-party browser client may call the routes. A parser supporting JSON and HTML is not evidence of a supported public API.

## Search

**Verified in the inspected app build:** Search text is passed through native-assisted query handling into a `vodsearch` request. The response can be JSON or HTML. The HTML parser reads `li.clearfix` rows and extracts detail href/encoded ID, artwork, title, tags, episode text, and cast text. These values identify detail pages; they are not resolved playable media addresses.

**References:** APK `presentation/screens/search/g.e` (`+0085`, debug line 134); `S/data/repositories/a.smali` (lines 405–490, 517–557, 565–713); APK `l8/t1.s(Document)` (debug lines 6–177); APK `qa/u.<clinit>`.

**Unknown:** Third-party access and stability of the route or markup.

## Details, episodes, and navigation

**Verified in the inspected app build:** A selected detail identifier is decoded and used to request JSON or HTML detail data. The HTML path reads detail and thumbnail elements and can use a cookie-aware helper. Its episode parser uses the first `myui-content__list` and maps each anchor to an encoded episode ID, label, and raw href. Detail data includes metadata and a playlist; episode models distinguish IDs and names. Previous/next IDs are used for player navigation.

**References:** `S/data/repositories/MovieRepositoryImpl$getMovieDetailsFlow$1.smali` (lines 223–620); APK `qa/n.<clinit>`, `qa/q.<clinit>`, and `kotlin.reflect.x.r(String, Document)` (debug lines 22–56 and 442–482); `S/presentation/screens/moviedetail/v.smali` (lines 9535 and 20326); `S/presentation/screens/moviedetail/i0.smali` (lines 882 and 1022); `P/duboku-v7.5-patch-notes.md` (line 356); `S/presentation/screens/videoPlayer/r.smali` (lines 1445 and 1724).

**Unknown:** Whether HTML pages always use the first list, whether these structures remain stable, and whether a browser client is allowed to reuse them.

## Playback URL resolution and renewal

**Verified in the inspected app build:** The player receives a movie/episode ID, requests a distinct playback page, and resolves either JSON `VideoAddress` data or HTML player markup. The HTML helper inspects scripts, history, playlist elements, signed/encoded URL metadata, and previous/next references. The selected address may be absolute or resolved relative to `https://vid.dbokutv.com`; the app then constructs a Media3 source. Request properties include user-agent/referrer/header handling, Cronet, and fallback transport. Some player request settings are read from Firebase Remote Config, but their live values and server enforcement were not established.

A refresh or selecting a new ID can run resolution again. The observed error handler can reprepare/seek after `BAD_DECRYPT` or retry the same player; it does not establish a fresh signed-URL request. UI refresh, ordinary player retry, and HLS playlist loading are distinct paths.

**References:** `S/presentation/screens/videoPlayer/p1.smali` (lines 193–588); APK `sa/e.a` (debug lines 3–79 and 221–711); APK `qa/d0.<clinit>` and `qa/f0.a`; `S/presentation/screens/videoPlayer/p0.smali` (lines 66–74, 1536–1800); APK `videoPlayer/i1.a` (`+0402–04c9`); APK `videoPlayer/s.k` (`+01c8–024e`); APK `videoPlayer/n0.B(PlaybackException)`.

**Unknown:** URL lifetime, scheduled renewal, same-ID refresh guarantees, and behavior for 401/403 or expired signatures. Progress snapshots retain page references, not a durable direct media grant. No quality ladder or manual rendition selection was established.

## Sony Android playback observation

The Sony session log identifies AndroidX Media3 1.10.0, an AVC decoder, adaptive maximum dimensions of 1280×546, HLS playlist parsing, and AAC decoding at 48 kHz stereo. The accompanying report records progress through the episode end. This is strong evidence that the tested Android session played an HLS source using AVC and AAC.

**References:** `cleanyourtv/work/sony-resume-20261231/playback-logcat.txt` (entries 17856, 17996, 18051, 18058, 18389, 18396, 18435); `cleanyourtv/work/sony-resume-20261231/REPORT.md` (lines 7–11), as cited by the owner evidence report.

No playlist or media sample was inspected. TS versus fMP4, codec profiles, other rendition sizes, alternate audio, subtitles, DASH, progressive MP4, and whether every title uses this path remain unknown. `BAD_DECRYPT`, an HTML encrypt field, or installed Widevine components alone do not prove content DRM. No title-specific key method, license exchange, CDM requirement, or DRM-free guarantee was observed.

## Browser authorization, CORS, and authentication unknowns

Public pages were inspected as text. Their successful display does not reveal the response headers needed by a script. No matching HAR or playlist files were found in checked workspace evidence, and no origin-specific service requests were made. **CORS status is unknown, not proven allowed or blocked**, for each of these resource groups:

- Catalog, search, detail, playback resolver, and artwork.
- Master and variant playlists, alternate audio, initialization resources, media segments, byte ranges, and redirect destinations.
- Caption playlists, subtitle files, and fonts.
- Encryption keys and DRM licenses, if applicable.

For script-based HLS playback, every fetched cross-origin resource and redirect must satisfy the browser’s CORS rules. Credentialed requests need an explicit allowed origin and credential support; requests that trigger preflight need a working preflight response. Native browser playback may have different behavior from JavaScript access to media bytes. Browser code also cannot freely reproduce native app referrer, cookie, or user-agent behavior. An iframe depends on provider framing policy, including CSP `frame-ancestors` and `X-Frame-Options`; a cross-origin frame does not expose playback progress or seek events without provider cooperation.

**Authentication and device dependence are unknown.** The app uses native-assisted query logic and configurable request metadata. Those facts do not prove account, IP, signature, cookie, or hardware binding, nor do they prove that none is required. The public app page’s lack of advertised member registration does not settle browser authorization. Android request behavior cannot be assumed reproducible by a browser.

**References:** `S/data/util/TTHp.smali` (lines 11–19 and 56–80); `S/DubokuTvApplication.smali` (lines 664–692); APK `ra/a.<init>` and `ta/e.<clinit>`; [hls.js CORS guidance](https://github.com/video-dev/hls.js#cors), [MDN `crossorigin`](https://developer.mozilla.org/en-US/docs/Web/HTML/Reference/Attributes/crossorigin), [MDN CORS](https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/CORS), [CSP `frame-ancestors`](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Content-Security-Policy/frame-ancestors), and [Encrypted Media Extensions](https://developer.mozilla.org/en-US/docs/Web/API/Encrypted_Media_Extensions_API).

## Existing family history sync over HTTPS

**Verified in repository code:** The owner family sync service exposes HTTPS `GET` and `PUT /v2/sync/{familyId}/{deviceId}` with bearer authentication and per-device JSON snapshots. A missing snapshot reads as empty records; a valid merged PUT returns 204. Schema version 2 permits up to 20 records and includes title/episode identifiers, page references, artwork, progress and duration, timestamps, and a clock version. Merge ordering uses UTC milliseconds, logical counter, then device ID. The Android client reads on startup/resume/history and uploads coalesced or urgent checkpoints. No WebSocket requirement or conditional GET was found in the inspected paths.

The browser onboarding path uses QR OAuth session polling and ticket claim. Claim returns family credentials. The inspected code does not show a general browser peer roster or `OPTIONS`/CORS handling for sync routes. Android LAN discovery is not available to a browser by implication, and existing TVs cannot be assumed to discover a browser snapshot. Cross-origin `Authorization` and `PUT` would require appropriate preflight support from the deployed service; deployment headers were not verified.

**References:** `W` (lines 226–275, 648–673, 882–909, 1060–1123); `P/CloudSyncClient.java` (lines 222–245, 456–457, 619–630, 709–750, 904, 931, 1020–1022); `P/CloudSnapshotMerger.java` (lines 70–85); `P/FamilyIdentity.java` (lines 163–184); `P/R2_SYNC_IMPLEMENTATION.md` (lines 5, 17–19, 68, 170).

This supports the feasibility of an HTTPS request/response history design, not a ready-to-use browser integration. A browser would need an authorized identity and secure credential handling, a distinct device identity, and an approved way for TVs and browser clients to discover or consume one another’s snapshots. A same-origin authenticated service with bounded polling/backoff and queued checkpoint writes is one possible design, subject to authorization and deployed service behavior.

## Public provider references and practical boundary

The evidence report recorded these public pages as text-only observations; playback was not attempted:

- [dbku.tv home](https://www.dbku.tv/) — public catalog, categories, and search input.
- [App page](https://www.dbku.tv/app/) — Android universal and TV v7.5 downloads, history feature, and no member registration advertised.
- [Privacy page](https://www.dbku.tv/app/privacy) — app privacy disclosures.
- [Example detail page](https://www.dbku.tv/voddetail/149832.html) — play action and 24 episode links in the observed snapshot.
- [Example episode page](https://www.dbku.tv/vodplay/149832-1-1.html) — first-party page with a shareable detail-page address.

The investigation found no documented third-party browser API, developer agreement, embed SDK, iframe permission, browser playback grant, or renewal specification in these public materials or targeted searches of `dbku.tv`, `duboku.tv`, and `dbokutv.com`. That absence does not prove that no partnership exists. The public web host and Android service must not be assumed interchangeable.

For embedded playback, obtain provider documentation covering authorization, approved origins, framing, player events, seek APIs, renewal, regions, ads, formats, and DRM, plus an authorized fixture covering all resource classes above. External provider links are the currently evidenced browser option; they do not provide automatic progress telemetry. Neither Android playback evidence nor a successful browser playback would establish third-party rights to copy or reuse provider content.
