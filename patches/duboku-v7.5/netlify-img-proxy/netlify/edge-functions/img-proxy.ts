const ALLOWED_HOST_SUFFIXES = [
  "iyf.tv",
  "tmdb.org",
  "dbokutv.com",
  "duboku.tv",
];

const MAX_REDIRECTS = 3;
const MAX_IMAGE_BYTES = 10 * 1024 * 1024; // 10 MiB
const DEFAULT_TIMEOUT_MS = 10_000;
const USER_AGENT =
  "Mozilla/5.0 (Linux; Android 11) AppleWebKit/537.36 Chrome/120.0.0.0 Safari/537.36";

function errorResponse(message: string, status: number): Response {
  return new Response(message, {
    status,
    headers: {
      "Content-Type": "text/plain; charset=utf-8",
      "X-Content-Type-Options": "nosniff",
      "Cache-Control": "no-store",
      "Netlify-CDN-Cache-Control": "no-store",
    },
  });
}

function parseIpv4Number(part: string): number | null {
  if (!part) return null;
  if (/^0x[0-9a-f]+$/i.test(part)) {
    const val = Number.parseInt(part.slice(2), 16);
    return Number.isSafeInteger(val) && val >= 0 ? val : null;
  }
  if (/^0[0-7]+$/.test(part)) {
    const val = Number.parseInt(part, 8);
    return Number.isSafeInteger(val) && val >= 0 ? val : null;
  }
  if (/^(0|[1-9][0-9]*)$/.test(part)) {
    const val = Number.parseInt(part, 10);
    return Number.isSafeInteger(val) && val >= 0 ? val : null;
  }
  return null;
}

/** Parses canonical or non-standard IPv4 (decimal, octal, hex, shorthand) into uint32. */
function parseIpv4(host: string): number | null {
  const parts = host.split(".");
  if (parts.length < 1 || parts.length > 4) return null;
  const nums: number[] = [];
  for (const part of parts) {
    const n = parseIpv4Number(part);
    if (n === null) return null;
    nums.push(n);
  }
  if (nums.length === 1) {
    return nums[0] <= 0xffffffff ? nums[0] >>> 0 : null;
  }
  for (let i = 0; i < nums.length - 1; i++) {
    if (nums[i] > 255) return null;
  }
  const lastLimit = Math.pow(256, 5 - nums.length) - 1;
  const last = nums[nums.length - 1];
  if (last > lastLimit) return null;
  let result = 0;
  for (let i = 0; i < nums.length - 1; i++) {
    result = (result + nums[i] * Math.pow(256, 3 - i)) >>> 0;
  }
  return (result + last) >>> 0;
}

export function isBlockedIpv4(ip: number): boolean {
  const a = (ip >>> 24) & 0xff;
  const b = (ip >>> 16) & 0xff;
  const c = (ip >>> 8) & 0xff;
  if (a === 0) return true; // 0.0.0.0/8
  if (a === 10) return true; // 10.0.0.0/8
  if (a === 100 && b >= 64 && b <= 127) return true; // 100.64.0.0/10 (CGNAT)
  if (a === 127) return true; // 127.0.0.0/8 (loopback)
  if (a === 169 && b === 254) return true; // 169.254.0.0/16 (link-local / metadata)
  if (a === 172 && b >= 16 && b <= 31) return true; // 172.16.0.0/12
  if (a === 192 && b === 0 && (c === 0 || c === 2)) return true; // 192.0.0.0/24, 192.0.2.0/24
  if (a === 192 && b === 168) return true; // 192.168.0.0/16
  if (a === 198 && (b === 18 || b === 19)) return true; // 198.18.0.0/15
  if (a === 198 && b === 51 && c === 100) return true; // 198.51.100.0/24
  if (a === 203 && b === 0 && c === 113) return true; // 203.0.113.0/24
  if (a >= 224) return true; // multicast (224/4) & reserved/broadcast (240/4)
  return false;
}

function parseIpv6Groups(raw: string): number[] | null {
  if (!raw || raw.includes("%")) return null;
  let input = raw;
  const lastColon = input.lastIndexOf(":");
  let tailGroups: number[] = [];
  if (lastColon >= 0 && input.slice(lastColon + 1).includes(".")) {
    const ipv4 = parseIpv4(input.slice(lastColon + 1));
    if (ipv4 === null) return null;
    tailGroups = [(ipv4 >>> 16) & 0xffff, ipv4 & 0xffff];
    input = input.slice(0, lastColon);
    if (input.endsWith(":")) input += ":"; // preserve leading "::" before IPv4
  }
  const halves = input.split("::");
  if (halves.length > 2) return null;
  const parsePart = (part: string): number[] | null => {
    if (!part) return [];
    const tokens = part.split(":");
    const out: number[] = [];
    for (const token of tokens) {
      if (!/^[0-9a-f]{1,4}$/i.test(token)) return null;
      out.push(Number.parseInt(token, 16));
    }
    return out;
  };
  const left = parsePart(halves[0]);
  const right = halves.length === 2 ? parsePart(halves[1]) : [];
  if (!left || !right) return null;
  const total = left.length + right.length + tailGroups.length;
  if (halves.length === 1) {
    if (total !== 8) return null;
    return [...left, ...tailGroups];
  }
  if (total > 7) return null;
  const zeros = new Array<number>(8 - total).fill(0);
  return [...left, ...zeros, ...right, ...tailGroups];
}

function isBlockedIpv6(groups: number[]): boolean {
  const [g0, g1, g2, g3, g4, g5, g6, g7] = groups;
  const isAllZeroPrefix = g0 === 0 && g1 === 0 && g2 === 0 && g3 === 0 && g4 === 0;
  // :: (unspecified) and ::1 (loopback)
  if (isAllZeroPrefix && g5 === 0 && g6 === 0 && (g7 === 0 || g7 === 1)) return true;
  // ::ffff:0:0/96 (IPv4-mapped) and ::/96 (IPv4-compatible)
  if (isAllZeroPrefix && (g5 === 0xffff || g5 === 0)) {
    const embedded = (((g6 << 16) | g7) >>> 0);
    return isBlockedIpv4(embedded);
  }
  // 64:ff9b::/96 (NAT64 well-known prefix)
  if (g0 === 0x0064 && g1 === 0xff9b && g2 === 0 && g3 === 0 && g4 === 0 && g5 === 0) {
    const embedded = (((g6 << 16) | g7) >>> 0);
    return isBlockedIpv4(embedded);
  }
  // 2002::/16 (6to4)
  if (g0 === 0x2002) {
    const embedded = (((g1 << 16) | g2) >>> 0);
    return isBlockedIpv4(embedded);
  }
  // fc00::/7 (ULA), fe80::/10 (link-local), fec0::/10 (site-local), ff00::/8 (multicast)
  if ((g0 & 0xfe00) === 0xfc00) return true;
  if ((g0 & 0xffc0) === 0xfe80) return true;
  if ((g0 & 0xffc0) === 0xfec0) return true;
  if ((g0 & 0xff00) === 0xff00) return true;
  // 100::/64 (discard-only) and 2001:db8::/32 (documentation)
  if (g0 === 0x0100 && g1 === 0 && g2 === 0 && g3 === 0) return true;
  if (g0 === 0x2001 && g1 === 0x0db8) return true;
  return false;
}

export function isBlockedHost(rawHostname: string): boolean {
  const trimmed = rawHostname.trim().toLowerCase();
  if (!trimmed) return true;
  if (trimmed.startsWith("[") || trimmed.endsWith("]") || trimmed.includes(":")) {
    const bare = trimmed.startsWith("[") && trimmed.endsWith("]")
      ? trimmed.slice(1, -1)
      : trimmed;
    const groups = parseIpv6Groups(bare);
    return groups === null || isBlockedIpv6(groups);
  }
  const host = trimmed.replace(/\.+$/, "");
  if (!host || /[\s@\\/%]/.test(host)) return true;
  if (
    host === "localhost" ||
    host.endsWith(".localhost") ||
    host.endsWith(".local") ||
    host.endsWith(".internal") ||
    host.endsWith(".home.arpa") ||
    host === "metadata"
  ) {
    return true;
  }
  // Catch canonical and non-standard IPv4 encodings (decimal, hex, octal, shorthand)
  if (/^(0x[0-9a-f]+|[0-9]+)(\.(0x[0-9a-f]+|[0-9]+)){0,3}$/i.test(host)) {
    const ip = parseIpv4(host);
    return ip === null || isBlockedIpv4(ip);
  }
  return false;
}

export function isAllowedHost(rawHostname: string): boolean {
  const host = rawHostname.trim().toLowerCase().replace(/\.+$/, "");
  if (!host || isBlockedHost(host)) return false;
  return ALLOWED_HOST_SUFFIXES.some(
    (suffix) => host === suffix || host.endsWith(`.${suffix}`),
  );
}

export function validateTargetUrl(raw: string): { ok: true; url: URL } | { ok: false; status: number; message: string } {
  let target: URL;
  try {
    target = new URL(raw);
  } catch {
    return { ok: false, status: 400, message: "Invalid url" };
  }
  if (target.protocol !== "https:" && target.protocol !== "http:") {
    return { ok: false, status: 400, message: "Unsupported protocol" };
  }
  if (target.username || target.password) {
    return { ok: false, status: 400, message: "Credentials not allowed" };
  }
  if (target.port && target.port !== "80" && target.port !== "443") {
    return { ok: false, status: 403, message: "Blocked port" };
  }
  if (isBlockedHost(target.hostname) || !isAllowedHost(target.hostname)) {
    return { ok: false, status: 403, message: "Blocked host" };
  }
  return { ok: true, url: target };
}

function isAllowedImageContentType(rawHeader: string | null): string | null {
  if (!rawHeader) return null;
  const mime = rawHeader.split(";")[0].trim().toLowerCase();
  if (!mime.startsWith("image/")) return null;
  if (mime === "image/svg+xml" || mime.includes("svg") || mime.includes("xml") || mime.includes("html")) {
    return null;
  }
  return mime;
}

async function readBoundedBytes(response: Response, maxBytes: number): Promise<Uint8Array | null> {
  const declared = Number(response.headers.get("content-length"));
  if (Number.isFinite(declared) && declared > maxBytes) {
    try { await response.body?.cancel(); } catch { /* ignore */ }
    return null;
  }
  if (!response.body) return new Uint8Array(0);
  const reader = response.body.getReader();
  const chunks: Uint8Array[] = [];
  let total = 0;
  try {
    while (true) {
      const { done, value } = await reader.read();
      if (done) break;
      total += value.byteLength;
      if (total > maxBytes) {
        try { await reader.cancel(); } catch { /* ignore */ }
        return null;
      }
      chunks.push(value);
    }
  } finally {
    reader.releaseLock();
  }
  const merged = new Uint8Array(total);
  let offset = 0;
  for (const chunk of chunks) {
    merged.set(chunk, offset);
    offset += chunk.byteLength;
  }
  return merged;
}

export async function handleImageProxy(
  request: Request,
  fetcher: typeof fetch = fetch,
  options: { timeoutMs?: number; maxBytes?: number } = {},
): Promise<Response> {
  if (request.method !== "GET" && request.method !== "HEAD") {
    return errorResponse("Method not allowed", 405);
  }
  const raw = new URL(request.url).searchParams.get("url");
  if (!raw) return errorResponse("Missing url", 400);

  const initial = validateTargetUrl(raw);
  if (!initial.ok) return errorResponse(initial.message, initial.status);

  const timeoutMs = options.timeoutMs ?? DEFAULT_TIMEOUT_MS;
  const maxBytes = options.maxBytes ?? MAX_IMAGE_BYTES;
  let currentUrl = initial.url;

  for (let hop = 0; hop <= MAX_REDIRECTS; hop++) {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), timeoutMs);
    let upstream: Response;
    try {
      upstream = await fetcher(currentUrl.toString(), {
        method: request.method,
        headers: { "User-Agent": USER_AGENT },
        redirect: "manual",
        signal: controller.signal,
      });
    } catch (err) {
      clearTimeout(timer);
      if (err instanceof DOMException && err.name === "AbortError") {
        return errorResponse("Upstream timeout", 504);
      }
      return errorResponse("Upstream fetch failed", 502);
    }

    if (upstream.status >= 300 && upstream.status < 400) {
      clearTimeout(timer);
      try { await upstream.body?.cancel(); } catch { /* ignore */ }
      if (hop >= MAX_REDIRECTS) {
        return errorResponse("Too many redirects", 502);
      }
      const location = upstream.headers.get("location");
      if (!location) {
        return errorResponse("Invalid redirect", 502);
      }
      let nextUrl: URL;
      try {
        nextUrl = new URL(location, currentUrl);
      } catch {
        return errorResponse("Invalid redirect", 502);
      }
      const validated = validateTargetUrl(nextUrl.toString());
      if (!validated.ok) {
        return errorResponse("Blocked redirect target", 403);
      }
      currentUrl = validated.url;
      continue;
    }

    if (upstream.status !== 200) {
      clearTimeout(timer);
      try { await upstream.body?.cancel(); } catch { /* ignore */ }
      return errorResponse("Upstream error", upstream.ok ? 502 : upstream.status);
    }

    const safeMime = isAllowedImageContentType(upstream.headers.get("content-type"));
    if (!safeMime) {
      clearTimeout(timer);
      try { await upstream.body?.cancel(); } catch { /* ignore */ }
      return errorResponse("Not a supported image", 415);
    }

    if (request.method === "HEAD") {
      clearTimeout(timer);
      try { await upstream.body?.cancel(); } catch { /* ignore */ }
      return new Response(null, {
        status: 200,
        headers: {
          "Content-Type": safeMime,
          "X-Content-Type-Options": "nosniff",
          "Cache-Control": "public, max-age=604800",
          "Netlify-CDN-Cache-Control": "public, max-age=604800, durable",
        },
      });
    }

    let bytes: Uint8Array | null;
    try {
      bytes = await readBoundedBytes(upstream, maxBytes);
    } catch (err) {
      clearTimeout(timer);
      if (err instanceof DOMException && err.name === "AbortError") {
        return errorResponse("Upstream timeout", 504);
      }
      return errorResponse("Upstream read failed", 502);
    }
    clearTimeout(timer);
    if (bytes === null) {
      return errorResponse("Image too large", 413);
    }

    if (bytes.byteLength === 0) return errorResponse("Empty image", 502);

    return new Response(bytes as BodyInit, {
      status: 200,
      headers: {
        "Content-Type": safeMime,
        "X-Content-Type-Options": "nosniff",
        "Cache-Control": "public, max-age=604800",
        "Netlify-CDN-Cache-Control": "public, max-age=604800, durable",
      },
    });
  }

  return errorResponse("Too many redirects", 502);
}

export default (request: Request) => handleImageProxy(request);
