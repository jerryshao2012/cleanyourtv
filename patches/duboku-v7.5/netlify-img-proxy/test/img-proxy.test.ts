function assertEquals<T>(actual: T, expected: T, message?: string): void {
  if (!Object.is(actual, expected)) {
    throw new Error(`${message ? message + ": " : ""}expected ${String(expected)}, got ${String(actual)}`);
  }
}
import {
  handleImageProxy,
  isAllowedHost,
  isBlockedHost,
  validateTargetUrl,
} from "../netlify/edge-functions/img-proxy.ts";

function proxyReq(targetUrl: string, method = "GET"): Request {
  return new Request(
    `https://cleanyourtv-img-proxy.netlify.app/img?url=${encodeURIComponent(targetUrl)}`,
    { method },
  );
}

Deno.test("blocks IPv4 private, loopback, CGNAT, link-local, zero, and non-standard encodings", () => {
  const blocked = [
    "localhost",
    "foo.localhost",
    "printer.local",
    "metadata.google.internal",
    "127.0.0.1",
    "127.1",
    "2130706433", // 127.0.0.1 decimal
    "0x7f.0.0.1",
    "0177.0.0.1",
    "10.0.0.1",
    "100.64.0.1",
    "100.127.255.254",
    "169.254.169.254",
    "172.16.0.1",
    "172.31.255.254",
    "192.168.1.1",
    "0.0.0.0",
    "0",
    "224.0.0.1",
    "255.255.255.255",
  ];
  for (const host of blocked) {
    assertEquals(isBlockedHost(host), true, `Expected blocked: ${host}`);
    assertEquals(isAllowedHost(host), false, `Expected not allowed: ${host}`);
  }
});

Deno.test("blocks IPv6 unspecified, loopback, ULA, link-local, multicast, and IPv4-mapped private forms", () => {
  const blocked = [
    "[::]",
    "[::1]",
    "[0:0:0:0:0:0:0:1]",
    "[fc00::1]",
    "[fd12:3456:789a::1]",
    "[fe80::1]",
    "[ff02::1]",
    "[::ffff:127.0.0.1]",
    "[::ffff:7f00:1]",
    "[::ffff:169.254.169.254]",
    "[::ffff:10.0.0.1]",
    "[::ffff:100.64.0.1]",
    "[64:ff9b::10.0.0.1]",
    "[2002:7f00:0001::]",
  ];
  for (const host of blocked) {
    assertEquals(isBlockedHost(host), true, `Expected blocked IPv6: ${host}`);
    assertEquals(validateTargetUrl(`http://${host}/a.jpg`).ok, false, `Expected URL rejected: ${host}`);
  }
});

Deno.test("enforces explicit host allowlist aligned with DubokuCompat", () => {
  for (const ok of [
    "https://image.tmdb.org/t/p/w500/abc.jpg",
    "https://static.iyf.tv/poster.webp",
    "https://pic.dbokutv.com/img.png",
    "https://www.duboku.tv/logo.jpg",
  ]) {
    assertEquals(validateTargetUrl(ok).ok, true, `Expected allowed: ${ok}`);
  }
  for (const bad of [
    "https://evil.example.org/pic.jpg",
    "https://tmdb.org.evil.com/pic.jpg",
    "https://evil-iyf.tv/pic.jpg",
    "https://1.1.1.1/pic.jpg",
    "https://image.tmdb.org:8443/pic.jpg",
    "https://user:pass@image.tmdb.org/pic.jpg",
    "ftp://image.tmdb.org/pic.jpg",
  ]) {
    assertEquals(validateTargetUrl(bad).ok, false, `Expected rejected: ${bad}`);
  }
});

Deno.test("blocks redirects to internal/disallowed hosts and enforces max hop limit", async () => {
  // Redirect to internal metadata IP
  let calls = 0;
  const ssrfRedirectFetch = (async () => {
    calls++;
    return new Response(null, {
      status: 302,
      headers: { Location: "http://169.254.169.254/latest/meta-data/" },
    });
  }) as typeof fetch;
  const res1 = await handleImageProxy(
    proxyReq("https://image.tmdb.org/t/p/w500/a.jpg"),
    ssrfRedirectFetch,
  );
  assertEquals(res1.status, 403);
  assertEquals(res1.headers.get("cache-control"), "no-store");
  assertEquals(res1.headers.get("x-content-type-options"), "nosniff");
  assertEquals(calls, 1);

  // Redirect to non-allowlisted external host
  const openRedirectFetch = (async () =>
    new Response(null, { status: 301, headers: { Location: "https://evil.example.org/x.jpg" } })) as typeof fetch;
  const res2 = await handleImageProxy(
    proxyReq("https://image.tmdb.org/t/p/w500/a.jpg"),
    openRedirectFetch,
  );
  assertEquals(res2.status, 403);
  assertEquals(res2.headers.get("cache-control"), "no-store");

  // Allowed redirect hop succeeds
  let hop = 0;
  const okRedirectFetch = (async (input: string | URL | Request) => {
    hop++;
    if (hop === 1) {
      assertEquals(String(input), "https://static.iyf.tv/old.jpg");
      return new Response(null, { status: 302, headers: { Location: "https://pic.dbokutv.com/new.jpg" } });
    }
    assertEquals(String(input), "https://pic.dbokutv.com/new.jpg");
    return new Response(new Uint8Array([0xff, 0xd8, 0xff]), {
      status: 200,
      headers: { "Content-Type": "image/jpeg" },
    });
  }) as typeof fetch;
  const res3 = await handleImageProxy(proxyReq("https://static.iyf.tv/old.jpg"), okRedirectFetch);
  assertEquals(res3.status, 200);
  assertEquals(res3.headers.get("content-type"), "image/jpeg");
  assertEquals(res3.headers.get("x-content-type-options"), "nosniff");
  assertEquals(res3.headers.get("cache-control"), "public, max-age=604800");
  await res3.arrayBuffer();

  // Redirect loop exceeds max 3 hops
  let loopCalls = 0;
  const loopFetch = (async () => {
    loopCalls++;
    return new Response(null, {
      status: 302,
      headers: { Location: `https://image.tmdb.org/hop/${loopCalls}.jpg` },
    });
  }) as typeof fetch;
  const res4 = await handleImageProxy(proxyReq("https://image.tmdb.org/start.jpg"), loopFetch);
  assertEquals(res4.status, 502);
  assertEquals(res4.headers.get("cache-control"), "no-store");
  assertEquals(loopCalls, 4);
});

Deno.test("rejects SVG and non-image responses, enforces size cap and timeout, and sets no-store on errors", async () => {
  // SVG rejected (XSS prevention)
  const svgFetch = (async () =>
    new Response("<svg onload=alert(1)/>", {
      status: 200,
      headers: { "Content-Type": "image/svg+xml; charset=utf-8" },
    })) as typeof fetch;
  const resSvg = await handleImageProxy(proxyReq("https://image.tmdb.org/x.svg"), svgFetch);
  assertEquals(resSvg.status, 415);
  assertEquals(resSvg.headers.get("cache-control"), "no-store");
  assertEquals(resSvg.headers.get("x-content-type-options"), "nosniff");

  // HTML rejected
  const htmlFetch = (async () =>
    new Response("<html>bad</html>", {
      status: 200,
      headers: { "Content-Type": "text/html" },
    })) as typeof fetch;
  const resHtml = await handleImageProxy(proxyReq("https://image.tmdb.org/x.jpg"), htmlFetch);
  assertEquals(resHtml.status, 415);
  assertEquals(resHtml.headers.get("cache-control"), "no-store");

  // Upstream 404 never cached
  const notFoundFetch = (async () => new Response("nope", { status: 404 })) as typeof fetch;
  const res404 = await handleImageProxy(proxyReq("https://image.tmdb.org/missing.jpg"), notFoundFetch);
  assertEquals(res404.status, 404);
  assertEquals(res404.headers.get("cache-control"), "no-store");

  // Response size cap enforced
  const bigFetch = (async () =>
    new Response(new Uint8Array(1024), {
      status: 200,
      headers: { "Content-Type": "image/png" },
    })) as typeof fetch;
  const resBig = await handleImageProxy(proxyReq("https://image.tmdb.org/big.png"), bigFetch, { maxBytes: 100 });
  assertEquals(resBig.status, 413);
  assertEquals(resBig.headers.get("cache-control"), "no-store");

  // Timeout enforced
  const slowFetch = (async (_input: string | URL | Request, init?: RequestInit) => {
    return await new Promise<Response>((_resolve, reject) => {
      init?.signal?.addEventListener("abort", () => reject(new DOMException("Aborted", "AbortError")));
    });
  }) as typeof fetch;
  const resTimeout = await handleImageProxy(proxyReq("https://image.tmdb.org/slow.png"), slowFetch, { timeoutMs: 25 });
  assertEquals(resTimeout.status, 504);
  assertEquals(resTimeout.headers.get("cache-control"), "no-store");
});

Deno.test("does not cache empty or partial images as complete GET responses", async () => {
  for (const [status, body] of [[200, ""], [204, null], [206, "partial"]] as const) {
    const upstream = (async () => new Response(body, {
      status, headers: { "Content-Type": "image/jpeg" },
    })) as typeof fetch;
    const response = await handleImageProxy(proxyReq("https://image.tmdb.org/x.jpg"), upstream);
    assertEquals(response.status, 502);
    assertEquals(response.headers.get("cache-control"), "no-store");
  }
});

Deno.test("keeps complete GET and bodyless HEAD image responses cacheable", async () => {
  for (const method of ["GET", "HEAD"]) {
    const body = method === "GET" ? "image bytes" : null;
    const upstream = (async () => new Response(body, {
      status: 200, headers: { "Content-Type": "image/jpeg" },
    })) as typeof fetch;
    const response = await handleImageProxy(proxyReq("https://image.tmdb.org/x.jpg", method), upstream);
    assertEquals(response.status, 200);
    assertEquals(response.headers.get("cache-control"), "public, max-age=604800");
    assertEquals(await response.text(), body ?? "");
  }
});
