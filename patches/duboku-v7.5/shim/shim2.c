/* libdubokushim.so — C 版：符号实现 + native 崩溃信号捕获（诊断）
 * 编译：clang --target=aarch64-linux-android21 -O2 -fPIC -shared
 * 链接：rust-lld（经包装脚本）；NEEDED libc.so 由空存根产生（加载时对真 bionic 解析）
 */
typedef unsigned int u32;
void dbg_ensure(void);
static void raw_exit_group(int code) __attribute__((noreturn));
typedef unsigned long size_t_;
typedef unsigned long long u64;

/* ---------------- 三个符号的本体实现（与 Rust 版等价） ---------------- */
static size_t_ dec(const char **p, const char *end, u32 *out) {
    const char *s = *p;
    unsigned char c = (unsigned char)*s;
    u32 cp; int n;
    if (c < 0x80) { cp = c; n = 0; }
    else if ((c & 0xE0) == 0xC0) { cp = c & 0x1F; n = 1; }
    else if ((c & 0xF0) == 0xE0) { cp = c & 0x0F; n = 2; }
    else if ((c & 0xF8) == 0xF0) { cp = c & 0x07; n = 3; }
    else return (size_t_)-1;
    if (s + n >= end && s + n != end - 1 + 1) { /* 边界在循环里逐字节判断 */ }
    for (int i = 1; i <= n; i++) {
        if (s + i >= end) return (size_t_)-1;
        unsigned char cc = (unsigned char)s[i];
        if ((cc & 0xC0) != 0x80) return (size_t_)-1;
        cp = (cp << 6) | (cc & 0x3F);
    }
    if (cp > 0x10FFFF || (cp >= 0xD800 && cp <= 0xDFFF)) return (size_t_)-1;
    if ((n == 1 && cp < 0x80) || (n == 2 && cp < 0x800) || (n == 3 && cp < 0x10000))
        return (size_t_)-1;
    *p = s + n + 1;
    *out = cp;
    return 0;
}

size_t_ mbsnrtowcs(u32 *dst, const char **src, size_t_ nmc, size_t_ len, void *ps) {
    (void)ps;
    const char *s; size_t_ count = 0;
    dbg_ensure();
    if (!src || !*src) return 0;
    s = *src;
    const char *end = s + nmc;
    while (s < end) {
        u32 cp; const char *t = s;
        if (dec(&t, end, &cp) == (size_t_)-1) { *src = s; return (size_t_)-1; }
        if (dst) {
            if (count == len) { *src = s; return count; }
            dst[count] = cp;
        }
        count++;
        s = t;
        if (cp == 0) { *src = 0; return count - 1; }
    }
    *src = s;
    return count;
}

static int enc(u32 cp, char *b) {
    if (cp < 0x80) { b[0] = (char)cp; return 1; }
    if (cp < 0x800) { b[0] = (char)(0xC0 | (cp >> 6)); b[1] = (char)(0x80 | (cp & 0x3F)); return 2; }
    if (cp < 0x10000) {
        b[0] = (char)(0xE0 | (cp >> 12)); b[1] = (char)(0x80 | ((cp >> 6) & 0x3F));
        b[2] = (char)(0x80 | (cp & 0x3F)); return 3;
    }
    b[0] = (char)(0xF0 | (cp >> 18)); b[1] = (char)(0x80 | ((cp >> 12) & 0x3F));
    b[2] = (char)(0x80 | ((cp >> 6) & 0x3F)); b[3] = (char)(0x80 | (cp & 0x3F));
    return 4;
}

size_t_ wcsnrtombs(char *dst, const u32 **src, size_t_ nwc, size_t_ len, void *ps) {
    (void)ps;
    dbg_ensure();
    if (!src || !*src) return 0;
    const u32 *ws = *src;
    size_t_ used = 0;
    for (size_t_ i = 0; i < nwc; i++) {
        u32 cp = ws[i];
        char tmp[4];
        if (cp > 0x10FFFF || (cp >= 0xD800 && cp <= 0xDFFF)) { *src = ws + i; return (size_t_)-1; }
        int n = enc(cp, tmp);
        if (dst) {
            if (used + (size_t_)n > len) { *src = ws + i; return used; }
            for (int k = 0; k < n; k++) dst[used + k] = tmp[k];
        }
        used += n;
        if (cp == 0) { *src = 0; return used - 1; }
    }
    *src = ws + nwc;
    return used;
}

int __register_atfork(void (*a)(void), void (*b)(void), void (*c)(void), void *d) {
    (void)a; (void)b; (void)c; (void)d;
    dbg_ensure();
    return 0;
}


/* ---------------- native 崩溃信号捕获 ---------------- */
extern int sigaction(int, const void *, void *);
extern int open(const char *, int, ...);
extern long read(int, void *, unsigned long);
extern long write(int, const void *, size_t_);
extern int close(int);
extern void _exit(int) __attribute__((noreturn));

#define SIGILL_ 4
#define SIGABRT_ 6
#define SIGBUS_ 7
#define SIGFPE_ 8
#define SIGSEGV_ 11
#define SA_SIGINFO_ 0x4

/* bionic API 22 struct sigaction:
 *   ARM64 (LP64): sa_flags@0 (u32 + 4B pad), sa_sigaction@8, sa_mask@16, sa_restorer@24
 *   ARM32 (ILP32): sa_sigaction@0, sa_mask@4, sa_flags@8, sa_restorer@12
 * Verified against AOSP android-5.1.1_r38 bionic <signal.h> & <asm/signal.h>. */
#if defined(__aarch64__)
struct shim_sigaction {
    unsigned int sa_flags;
    void (*sa_sigaction)(int, void *, void *);
    unsigned long sa_mask;
    void (*sa_restorer)(void);
};
_Static_assert(__builtin_offsetof(struct shim_sigaction, sa_flags) == 0, "arm64 sa_flags offset");
_Static_assert(__builtin_offsetof(struct shim_sigaction, sa_sigaction) == 8, "arm64 sa_sigaction offset");
_Static_assert(__builtin_offsetof(struct shim_sigaction, sa_mask) == 16, "arm64 sa_mask offset");
_Static_assert(__builtin_offsetof(struct shim_sigaction, sa_restorer) == 24, "arm64 sa_restorer offset");
_Static_assert(sizeof(struct shim_sigaction) == 32, "arm64 sigaction size");
#elif defined(__arm__)
struct shim_sigaction {
    void (*sa_sigaction)(int, void *, void *);
    unsigned long sa_mask;
    unsigned long sa_flags;
    void (*sa_restorer)(void);
};
_Static_assert(__builtin_offsetof(struct shim_sigaction, sa_sigaction) == 0, "arm32 sa_sigaction offset");
_Static_assert(__builtin_offsetof(struct shim_sigaction, sa_mask) == 4, "arm32 sa_mask offset");
_Static_assert(__builtin_offsetof(struct shim_sigaction, sa_flags) == 8, "arm32 sa_flags offset");
_Static_assert(__builtin_offsetof(struct shim_sigaction, sa_restorer) == 12, "arm32 sa_restorer offset");
_Static_assert(sizeof(struct shim_sigaction) == 16, "arm32 sigaction size");
#endif

static const char *kPath = "/sdcard/duboku_crash.txt";
#define O_WRONLY_ 1
#define O_CREAT_ 0100
#define O_APPEND_ 02000

static void append(const char *buf, unsigned long n) {
    int fd = open(kPath, O_WRONLY_ | O_CREAT_ | O_APPEND_, 0666);
    if (fd < 0) return;
    write(fd, buf, n);
    close(fd);
}

static int hx(unsigned long long v, char *out) {
    static const char H[] = "0123456789abcdef";
    char t[16]; int i = 16, n = 0;
    if (v == 0) { out[0] = '0'; return 1; }
    while (v && i > 0) { t[--i] = H[v & 0xF]; v >>= 4; }
    while (i < 16) out[n++] = t[i++];
    return n;
}

static int decu(unsigned int v, char *out) {
    char t[12]; int i = 12, n = 0;
    if (v == 0) { out[0] = '0'; return 1; }
    while (v && i > 0) {
        unsigned int q = v / 10U;
        t[--i] = (char)('0' + (v - q * 10U));
        v = q;
    }
    while (i < 12) out[n++] = t[i++];
    return n;
}

#if defined(__aarch64__)
/* Freestanding bionic ARM64 (LP64) layout matching AOSP android-5.1.1_r38
 * <sys/ucontext.h> and <asm/sigcontext.h>. Note __reserved[4096] has 16-byte
 * alignment, inserting 8 bytes of padding after __padding[120] so uc_mcontext
 * starts at offset 176 (not 168). */
typedef struct {
    void *ss_sp;
    int ss_flags;
    unsigned long ss_size;
} shim_stack_t;

struct sigcontext {
    u64 fault_address;
    u64 regs[31];
    u64 sp;
    u64 pc;
    u64 pstate;
    unsigned char __reserved[4096] __attribute__((__aligned__(16)));
};

typedef struct ucontext {
    unsigned long uc_flags;
    struct ucontext *uc_link;
    shim_stack_t uc_stack;
    unsigned long uc_sigmask;
    char __padding[128 - sizeof(unsigned long)];
    struct sigcontext uc_mcontext;
} ucontext_t;

_Static_assert(__builtin_offsetof(ucontext_t, uc_mcontext) == 176, "arm64 uc_mcontext offset");
_Static_assert(__builtin_offsetof(ucontext_t, uc_mcontext.fault_address) == 176, "arm64 fault_address offset");
_Static_assert(__builtin_offsetof(ucontext_t, uc_mcontext.regs[30]) == 424, "arm64 lr offset");
_Static_assert(__builtin_offsetof(ucontext_t, uc_mcontext.sp) == 432, "arm64 sp offset");
_Static_assert(__builtin_offsetof(ucontext_t, uc_mcontext.pc) == 440, "arm64 pc offset");

#define UC_FAULT __builtin_offsetof(ucontext_t, uc_mcontext.fault_address)
#define UC_LR    __builtin_offsetof(ucontext_t, uc_mcontext.regs[30])
#define UC_SP    __builtin_offsetof(ucontext_t, uc_mcontext.sp)
#define UC_PC    __builtin_offsetof(ucontext_t, uc_mcontext.pc)
#elif defined(__arm__)
#  if defined(__has_include)
#    if __has_include(<ucontext.h>)
#      include <ucontext.h>
#      define SHIM_HAS_ARM_UCONTEXT 1
#    elif __has_include(<sys/ucontext.h>)
#      include <sys/ucontext.h>
#      define SHIM_HAS_ARM_UCONTEXT 1
#    endif
#  endif
#  if !defined(SHIM_HAS_ARM_UCONTEXT)
/* Freestanding bionic ARM32 (armeabi-v7a) layout matching AOSP <sys/ucontext.h>
 * and <asm/sigcontext.h> when compiling without NDK sysroot headers. */
typedef struct {
    void *ss_sp;
    int ss_flags;
    unsigned long ss_size;
} shim_stack_t;

struct sigcontext {
    unsigned long trap_no;
    unsigned long error_code;
    unsigned long oldmask;
    unsigned long arm_r0;
    unsigned long arm_r1;
    unsigned long arm_r2;
    unsigned long arm_r3;
    unsigned long arm_r4;
    unsigned long arm_r5;
    unsigned long arm_r6;
    unsigned long arm_r7;
    unsigned long arm_r8;
    unsigned long arm_r9;
    unsigned long arm_r10;
    unsigned long arm_fp;
    unsigned long arm_ip;
    unsigned long arm_sp;
    unsigned long arm_lr;
    unsigned long arm_pc;
    unsigned long arm_cpsr;
    unsigned long fault_address;
};

typedef struct ucontext {
    unsigned long uc_flags;
    struct ucontext *uc_link;
    shim_stack_t uc_stack;
    struct sigcontext uc_mcontext;
} ucontext_t;
#  endif
_Static_assert(__builtin_offsetof(ucontext_t, uc_mcontext) == 20, "arm32 uc_mcontext offset");
_Static_assert(__builtin_offsetof(ucontext_t, uc_mcontext.arm_r0) == 32, "arm32 arm_r0 offset");
_Static_assert(__builtin_offsetof(ucontext_t, uc_mcontext.arm_sp) == 84, "arm32 arm_sp offset");
_Static_assert(__builtin_offsetof(ucontext_t, uc_mcontext.arm_lr) == 88, "arm32 arm_lr offset");
_Static_assert(__builtin_offsetof(ucontext_t, uc_mcontext.arm_pc) == 92, "arm32 arm_pc offset");
_Static_assert(__builtin_offsetof(ucontext_t, uc_mcontext.fault_address) == 100, "arm32 fault_address offset");
#endif

static void handler(int sig, void *si, void *ucv) {
    char line[640];
    unsigned long n = 0;
    unsigned char *uc = (unsigned char *)ucv;
    unsigned char *sip = (unsigned char *)si;
#define P(s) do { const char *_x = s; unsigned long _l = sizeof(s) - 1; \
    for (unsigned long _i = 0; _i < _l; _i++) line[n++] = _x[_i]; } while (0)
    P("NCRASH sig=0x");
    n += hx(sig, line + n);
#if defined(__arm__)
    const ucontext_t *arm_uc = (const ucontext_t *)ucv;
    P(" addr=");
    n += hx(sip ? *(const unsigned long *)(sip + 12) : 0UL, line + n);
    P(" pc=");
    n += hx(arm_uc ? arm_uc->uc_mcontext.arm_pc : 0UL, line + n);
    P(" lr=");
    n += hx(arm_uc ? arm_uc->uc_mcontext.arm_lr : 0UL, line + n);
    P(" sp=");
    n += hx(arm_uc ? arm_uc->uc_mcontext.arm_sp : 0UL, line + n);
    P(" r0=");
    n += hx(arm_uc ? arm_uc->uc_mcontext.arm_r0 : 0UL, line + n);
    P(" fault=");
    n += hx(arm_uc ? arm_uc->uc_mcontext.fault_address : 0UL, line + n);
    P("\nuc=");
    if (uc) {
        for (int i = 0; i < 26; i++)
            n += hx(*(const unsigned long *)(uc + i * 4), line + n);
    }
#elif defined(__aarch64__)
    P(" addr=");
    n += hx(sip ? *(const unsigned long long *)(sip + 16) : 0ULL, line + n);
    P(" pc=");
    n += hx(uc ? *(const unsigned long long *)(uc + UC_PC) : 0ULL, line + n);
    P(" lr=");
    n += hx(uc ? *(const unsigned long long *)(uc + UC_LR) : 0ULL, line + n);
    P(" sp=");
    n += hx(uc ? *(const unsigned long long *)(uc + UC_SP) : 0ULL, line + n);
    P(" fault=");
    n += hx(uc ? *(const unsigned long long *)(uc + UC_FAULT) : 0ULL, line + n);
    P("\nuc=");
    if (uc) {
        for (int i = 0; i < 24; i++)
            n += hx(*(const unsigned long long *)(uc + i * 8), line + n);
    }
#endif
    line[n++] = '\n';
    append(line, n);
    raw_exit_group(99);
}

static int try_install(int sig) {
    struct shim_sigaction a;
    a.sa_sigaction = &handler;
    a.sa_mask = 0;
    a.sa_flags = SA_SIGINFO_;
    a.sa_restorer = 0;
    return sigaction(sig, &a, 0) == 0 ? 1 : 0;
}

__attribute__((constructor))
static void dbg_ctor(void) { dbg_ensure(); }

void dbg_ensure(void) {
    static int done;
    if (done) return;
    done = 1;
    char line[64];
    unsigned long n = 0;
    const char *h = "NINIT ";
    while (*h) line[n++] = *h++;
    line[n++] = try_install(SIGILL_) ? '1' : '0';
    line[n++] = try_install(SIGABRT_) ? '1' : '0';
    line[n++] = try_install(SIGBUS_) ? '1' : '0';
    line[n++] = try_install(SIGFPE_) ? '1' : '0';
    line[n++] = try_install(SIGSEGV_) ? '1' : '0';
    line[n++] = '\n';
    append(line, n);
}
/* ---------------- exit/_exit 拦截（区分主动退出 vs SIGKILL） ---------------- */
static void raw_exit_group(int code) {
#if defined(__aarch64__)
    register long x8 __asm__("x8") = 94;
    register long x0 __asm__("x0") = code;
    __asm__ volatile("svc #0" : : "r"(x8), "r"(x0) : "memory");
#else
    register int r7 __asm__("r7") = 248;
    register int r0 __asm__("r0") = code;
    __asm__ volatile("svc #0" : : "r"(r7), "r"(r0) : "memory");
#endif
    for (;;) {}
}

void _exit(int code) {
    char line[64];
    unsigned long n = 0;
    const char *h = "NEXIT code=";
    while (*h) line[n++] = *h++;
    if (code < 0) { line[n++] = '-'; code = -code; }
    n += hx((unsigned long long)(unsigned)code, line + n);
    line[n++] = '\n';
    append(line, n);
    raw_exit_group(code);
}

void exit(int code) __attribute__((weak, alias("_exit")));

/* ---------------- kill/tgkill/abort 拦截（定位延迟自毁者） ---------------- */
extern int *__errno(void);
#define SIG_UNBLOCK_ 1

static int raw_getpid(void) {
#if defined(__aarch64__)
    register long x8 __asm__("x8") = 172; /* __NR_getpid */
    register long x0 __asm__("x0");
    __asm__ volatile("svc #0" : "=r"(x0) : "r"(x8) : "memory");
    return (int)x0;
#else
    register int r7 __asm__("r7") = 20; /* __NR_getpid arm32 */
    register int r0 __asm__("r0");
    __asm__ volatile("svc #0" : "=r"(r0) : "r"(r7) : "memory");
    return r0;
#endif
}

static int raw_gettid(void) {
#if defined(__aarch64__)
    register long x8 __asm__("x8") = 178; /* __NR_gettid */
    register long x0 __asm__("x0");
    __asm__ volatile("svc #0" : "=r"(x0) : "r"(x8) : "memory");
    return (int)x0;
#else
    register int r7 __asm__("r7") = 224; /* __NR_gettid arm32 */
    register int r0 __asm__("r0");
    __asm__ volatile("svc #0" : "=r"(r0) : "r"(r7) : "memory");
    return r0;
#endif
}

static long raw_tgkill(int tgid, int tid, int sig) {
#if defined(__aarch64__)
    register long x8 __asm__("x8") = 131; /* __NR_tgkill */
    register long x0 __asm__("x0") = tgid;
    register long x1 __asm__("x1") = tid;
    register long x2 __asm__("x2") = sig;
    __asm__ volatile("svc #0" : "+r"(x0) : "r"(x8), "r"(x1), "r"(x2) : "memory");
    return x0;
#else
    register int r7 __asm__("r7") = 268; /* __NR_tgkill arm32 */
    register int r0 __asm__("r0") = tgid;
    register int r1 __asm__("r1") = tid;
    register int r2 __asm__("r2") = sig;
    __asm__ volatile("svc #0" : "+r"(r0) : "r"(r7), "r"(r1), "r"(r2) : "memory");
    return (long)r0;
#endif
}

static void raw_unblock_sigabrt(void) {
    /* Linux kernel rt_sigprocmask takes an 8-byte little-endian sigset_t on both arm32 and arm64. */
    u64 mask = 1ULL << (SIGABRT_ - 1);
#if defined(__aarch64__)
    register long x8 __asm__("x8") = 135; /* __NR_rt_sigprocmask */
    register long x0 __asm__("x0") = SIG_UNBLOCK_;
    register long x1 __asm__("x1") = (long)&mask;
    register long x2 __asm__("x2") = 0;
    register long x3 __asm__("x3") = 8;
    __asm__ volatile("svc #0" : "+r"(x0) : "r"(x8), "r"(x1), "r"(x2), "r"(x3) : "memory");
#else
    register int r7 __asm__("r7") = 175; /* __NR_rt_sigprocmask arm32 */
    register int r0 __asm__("r0") = SIG_UNBLOCK_;
    register int r1 __asm__("r1") = (int)&mask;
    register int r2 __asm__("r2") = 0;
    register int r3 __asm__("r3") = 8;
    __asm__ volatile("svc #0" : "+r"(r0) : "r"(r7), "r"(r1), "r"(r2), "r"(r3) : "memory");
#endif
}

static void reset_sigabrt_default(void) {
    struct shim_sigaction dfl;
    dfl.sa_sigaction = 0; /* SIG_DFL */
    dfl.sa_mask = 0;
    dfl.sa_flags = 0;
    dfl.sa_restorer = 0;
    sigaction(SIGABRT_, &dfl, 0);
}

static int syscall_result(long ret) {
    if (ret < 0 && ret >= -4095L) {
        *__errno() = (int)(-ret);
        return -1;
    }
    return (int)ret;
}

static int read_comm(char *out, int cap) {
    /* /proc/self/task/<decimal-tid>/comm (or /proc/self/comm when tid <= 0) */
    char path[64];
    int tid = raw_gettid();
    int fd, n, i = 0;
    n = 0;
    if (tid <= 0) {
        const char *fallback = "/proc/self/comm";
        while (fallback[i]) path[n++] = fallback[i++];
        path[n] = 0;
    } else {
        const char *p1 = "/proc/self/task/";
        const char *p2 = "/comm";
        while (p1[i]) path[n++] = p1[i++];
        n += decu((unsigned int)tid, path + n);
        i = 0;
        while (p2[i]) path[n++] = p2[i++];
        path[n] = 0;
    }
    fd = open(path, 0 /*O_RDONLY*/, 0);
    if (fd < 0) { out[0] = '?'; out[1] = 0; return 1; }
    {
        int k = 0;
        char b[64];
        long r = read(fd, b, 63);
        close(fd);
        if (r < 0) r = 0;
        b[r] = 0;
        while (k < r && k < cap - 1 && b[k] >= 32) { out[k] = b[k]; k++; }
        out[k] = 0;
        return k;
    }
}

static void log_kill(const char *what, int a, int b_) {
    char line[160];
    char comm[64];
    unsigned long n = 0;
    int cl;
    const char *h;
    n = 0;
    h = what;
    while (*h) line[n++] = *h++;
    line[n++] = ' ';
    n += hx(a, line + n);
    line[n++] = ' ';
    n += hx(b_, line + n);
    cl = read_comm(comm, sizeof(comm));
    line[n++] = ' ';
    for (int i = 0; i < cl; i++) line[n++] = comm[i];
    line[n++] = '\n';
    append(line, n);
}

int kill(int pid, int sig) {
    int saved_errno = *__errno();
    long ret;
    log_kill("NKILL", pid, sig);
    *__errno() = saved_errno;
#if defined(__aarch64__)
    {
        register long x8 __asm__("x8") = 129; /* __NR_kill */
        register long x0 __asm__("x0") = pid;
        register long x1 __asm__("x1") = sig;
        __asm__ volatile("svc #0" : "+r"(x0) : "r"(x8), "r"(x1) : "memory");
        ret = x0;
    }
#else
    {
        register int r7 __asm__("r7") = 37; /* __NR_kill arm32 */
        register int r0 __asm__("r0") = pid;
        register int r1 __asm__("r1") = sig;
        __asm__ volatile("svc #0" : "+r"(r0) : "r"(r7), "r"(r1) : "memory");
        ret = (long)r0;
    }
#endif
    return syscall_result(ret);
}

int tgkill(int tgid, int tid, int sig) {
    int saved_errno = *__errno();
    log_kill("NTGKILL", tid, sig);
    *__errno() = saved_errno;
    return syscall_result(raw_tgkill(tgid, tid, sig));
}

void abort(void) {
    int pid = raw_getpid();
    int tid = raw_gettid();
    log_kill("NABORT", 0, SIGABRT_);
    raw_unblock_sigabrt();
    raw_tgkill(pid, tid, SIGABRT_);
    /* If SIGABRT was ignored or a custom handler returned, reset to SIG_DFL and re-raise. */
    reset_sigabrt_default();
    raw_unblock_sigabrt();
    raw_tgkill(pid, tid, SIGABRT_);
    __builtin_trap();
    raw_exit_group(134);
}
