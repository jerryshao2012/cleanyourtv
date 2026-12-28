.class public final Lcom/supertws/dubokutv/DubokuCompat;
.super Ljava/lang/Object;
.source "DubokuCompat.java"


# static fields
.field private static final DEFAULT_CF_IPS:[[B

.field private static final DEFAULT_TMDB_IPS:[[B

.field private static sCacheFile:Ljava/io/File;

.field private static final sCacheProps:Ljava/util/Properties;

.field private static sDnsCounter:I

.field private static final sLock:Ljava/lang/Object;

.field private static sPropsLoaded:Z


# direct methods
.method static constructor <clinit>()V
    .locals 8

    .line 26
    const/4 v0, 0x0

    sput v0, Lcom/supertws/dubokutv/DubokuCompat;->sDnsCounter:I

    .line 27
    const/4 v1, 0x0

    sput-object v1, Lcom/supertws/dubokutv/DubokuCompat;->sCacheFile:Ljava/io/File;

    .line 28
    new-instance v1, Ljava/util/Properties;

    invoke-direct {v1}, Ljava/util/Properties;-><init>()V

    sput-object v1, Lcom/supertws/dubokutv/DubokuCompat;->sCacheProps:Ljava/util/Properties;

    .line 29
    new-instance v1, Ljava/lang/Object;

    invoke-direct {v1}, Ljava/lang/Object;-><init>()V

    sput-object v1, Lcom/supertws/dubokutv/DubokuCompat;->sLock:Ljava/lang/Object;

    .line 30
    sput-boolean v0, Lcom/supertws/dubokutv/DubokuCompat;->sPropsLoaded:Z

    .line 33
    const/4 v1, 0x6

    new-array v1, v1, [[B

    const/4 v2, 0x4

    new-array v3, v2, [B

    fill-array-data v3, :array_0

    aput-object v3, v1, v0

    new-array v3, v2, [B

    fill-array-data v3, :array_1

    const/4 v4, 0x1

    aput-object v3, v1, v4

    new-array v3, v2, [B

    fill-array-data v3, :array_2

    const/4 v5, 0x2

    aput-object v3, v1, v5

    new-array v3, v2, [B

    fill-array-data v3, :array_3

    const/4 v6, 0x3

    aput-object v3, v1, v6

    new-array v3, v2, [B

    fill-array-data v3, :array_4

    aput-object v3, v1, v2

    new-array v3, v2, [B

    fill-array-data v3, :array_5

    const/4 v7, 0x5

    aput-object v3, v1, v7

    sput-object v1, Lcom/supertws/dubokutv/DubokuCompat;->DEFAULT_CF_IPS:[[B

    .line 42
    new-array v1, v2, [[B

    new-array v3, v2, [B

    fill-array-data v3, :array_6

    aput-object v3, v1, v0

    new-array v0, v2, [B

    fill-array-data v0, :array_7

    aput-object v0, v1, v4

    new-array v0, v2, [B

    fill-array-data v0, :array_8

    aput-object v0, v1, v5

    new-array v0, v2, [B

    fill-array-data v0, :array_9

    aput-object v0, v1, v6

    sput-object v1, Lcom/supertws/dubokutv/DubokuCompat;->DEFAULT_TMDB_IPS:[[B

    return-void

    nop

    :array_0
    .array-data 1
        0x68t
        0x10t
        -0x7bt
        -0x1bt
    .end array-data

    :array_1
    .array-data 1
        0x68t
        0x10t
        -0x7ct
        -0x1bt
    .end array-data

    :array_2
    .array-data 1
        0x68t
        0x12t
        0x2t
        -0x5ft
    .end array-data

    :array_3
    .array-data 1
        0x68t
        0x13t
        0x2ct
        0xat
    .end array-data

    :array_4
    .array-data 1
        -0x5et
        -0x61t
        -0x79t
        0x2at
    .end array-data

    :array_5
    .array-data 1
        0x68t
        0x11t
        0x18t
        0xet
    .end array-data

    :array_6
    .array-data 1
        -0x71t
        -0xct
        0x32t
        0x53t
    .end array-data

    :array_7
    .array-data 1
        -0x71t
        -0xct
        0x32t
        0x58t
    .end array-data

    :array_8
    .array-data 1
        -0x71t
        -0xct
        0x32t
        -0x2ct
    .end array-data

    :array_9
    .array-data 1
        -0x57t
        -0x6at
        -0x7t
        -0x5ct
    .end array-data
.end method

.method private constructor <init>()V
    .locals 0

    .line 767
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 768
    return-void
.end method

.method private static applySchemeCompat(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    .line 352
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1a

    if-ge v0, v1, :cond_0

    if-eqz p0, :cond_0

    const-string v0, "https://"

    invoke-virtual {p0, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 353
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "http://"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const/16 v1, 0x8

    invoke-virtual {p0, v1}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 355
    :cond_0
    return-object p0
.end method

.method public static createAudioTrack(Landroid/media/AudioAttributes;IIIIII)Landroid/media/AudioTrack;
    .locals 9

    .line 259
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x17

    if-lt v0, v1, :cond_0

    .line 260
    new-instance v0, Landroid/media/AudioFormat$Builder;

    invoke-direct {v0}, Landroid/media/AudioFormat$Builder;-><init>()V

    .line 261
    invoke-virtual {v0, p1}, Landroid/media/AudioFormat$Builder;->setSampleRate(I)Landroid/media/AudioFormat$Builder;

    move-result-object p1

    .line 262
    invoke-virtual {p1, p2}, Landroid/media/AudioFormat$Builder;->setChannelMask(I)Landroid/media/AudioFormat$Builder;

    move-result-object p1

    .line 263
    invoke-virtual {p1, p3}, Landroid/media/AudioFormat$Builder;->setEncoding(I)Landroid/media/AudioFormat$Builder;

    move-result-object p1

    .line 264
    invoke-virtual {p1}, Landroid/media/AudioFormat$Builder;->build()Landroid/media/AudioFormat;

    move-result-object p1

    .line 265
    new-instance p2, Landroid/media/AudioTrack$Builder;

    invoke-direct {p2}, Landroid/media/AudioTrack$Builder;-><init>()V

    .line 266
    invoke-virtual {p2, p0}, Landroid/media/AudioTrack$Builder;->setAudioAttributes(Landroid/media/AudioAttributes;)Landroid/media/AudioTrack$Builder;

    move-result-object p0

    .line 267
    invoke-virtual {p0, p1}, Landroid/media/AudioTrack$Builder;->setAudioFormat(Landroid/media/AudioFormat;)Landroid/media/AudioTrack$Builder;

    move-result-object p0

    .line 268
    invoke-virtual {p0, p6}, Landroid/media/AudioTrack$Builder;->setTransferMode(I)Landroid/media/AudioTrack$Builder;

    move-result-object p0

    .line 269
    invoke-virtual {p0, p4}, Landroid/media/AudioTrack$Builder;->setBufferSizeInBytes(I)Landroid/media/AudioTrack$Builder;

    move-result-object p0

    .line 270
    invoke-virtual {p0, p5}, Landroid/media/AudioTrack$Builder;->setSessionId(I)Landroid/media/AudioTrack$Builder;

    move-result-object p0

    .line 271
    invoke-virtual {p0}, Landroid/media/AudioTrack$Builder;->build()Landroid/media/AudioTrack;

    move-result-object p0

    .line 265
    return-object p0

    .line 273
    :cond_0
    if-eqz p0, :cond_1

    invoke-virtual {p0}, Landroid/media/AudioAttributes;->getUsage()I

    move-result p0

    goto :goto_0

    :cond_1
    const/4 p0, 0x1

    .line 274
    :goto_0
    nop

    .line 275
    const/4 v0, 0x4

    if-ne p0, v0, :cond_2

    .line 276
    const/4 v2, 0x4

    goto :goto_1

    .line 277
    :cond_2
    const/4 v0, 0x6

    const/4 v1, 0x2

    if-ne p0, v0, :cond_3

    .line 278
    const/4 v2, 0x2

    goto :goto_1

    .line 279
    :cond_3
    const/4 v0, 0x5

    if-ne p0, v0, :cond_4

    .line 280
    const/4 v2, 0x5

    goto :goto_1

    .line 281
    :cond_4
    if-ne p0, v1, :cond_5

    .line 282
    const/4 v0, 0x0

    const/4 v2, 0x0

    goto :goto_1

    .line 281
    :cond_5
    const/4 v0, 0x3

    const/4 v2, 0x3

    .line 284
    :goto_1
    new-instance p0, Landroid/media/AudioTrack;

    move-object v1, p0

    move v3, p1

    move v4, p2

    move v5, p3

    move v6, p4

    move v7, p6

    move v8, p5

    invoke-direct/range {v1 .. v8}, Landroid/media/AudioTrack;-><init>(IIIIIII)V

    return-object p0
.end method

.method public static enableTls12(Ljavax/net/ssl/SSLSocket;)V
    .locals 7

    .line 715
    const-string v0, "TLSv1.1"

    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v2, 0x1a

    if-ge v1, v2, :cond_6

    .line 717
    :try_start_0
    invoke-virtual {p0}, Ljavax/net/ssl/SSLSocket;->getSupportedProtocols()[Ljava/lang/String;

    move-result-object v1

    .line 718
    if-eqz v1, :cond_5

    .line 719
    nop

    .line 720
    array-length v2, v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    const/4 v3, 0x0

    const/4 v4, 0x0

    :goto_0
    const-string v5, "TLSv1.2"

    if-ge v4, v2, :cond_1

    :try_start_1
    aget-object v6, v1, v4

    .line 721
    invoke-virtual {v5, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    if-eqz v6, :cond_0

    .line 722
    nop

    .line 723
    const/4 v1, 0x1

    goto :goto_1

    .line 720
    :cond_0
    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    :cond_1
    const/4 v1, 0x0

    .line 726
    :goto_1
    if-eqz v1, :cond_5

    .line 727
    invoke-virtual {p0}, Ljavax/net/ssl/SSLSocket;->getEnabledProtocols()[Ljava/lang/String;

    move-result-object v1

    .line 728
    new-instance v2, Ljava/util/ArrayList;

    invoke-direct {v2}, Ljava/util/ArrayList;-><init>()V

    .line 729
    if-eqz v1, :cond_2

    .line 730
    invoke-static {v1}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v1

    invoke-interface {v2, v1}, Ljava/util/List;->addAll(Ljava/util/Collection;)Z

    .line 732
    :cond_2
    invoke-interface {v2, v5}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_3

    .line 733
    invoke-interface {v2, v5}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 735
    :cond_3
    invoke-interface {v2, v0}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_4

    .line 736
    invoke-interface {v2, v0}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 738
    :cond_4
    new-array v0, v3, [Ljava/lang/String;

    invoke-interface {v2, v0}, Ljava/util/List;->toArray([Ljava/lang/Object;)[Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Ljava/lang/String;

    invoke-virtual {p0, v0}, Ljavax/net/ssl/SSLSocket;->setEnabledProtocols([Ljava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 742
    :cond_5
    goto :goto_2

    .line 741
    :catchall_0
    move-exception p0

    .line 744
    :cond_6
    :goto_2
    return-void
.end method

.method public static evictHost(Ljava/lang/String;)V
    .locals 3

    .line 168
    if-nez p0, :cond_0

    return-void

    .line 169
    :cond_0
    sget-object v0, Lcom/supertws/dubokutv/DubokuCompat;->sLock:Ljava/lang/Object;

    monitor-enter v0

    .line 170
    nop

    .line 171
    :try_start_0
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "dns."

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    .line 172
    sget-object v1, Lcom/supertws/dubokutv/DubokuCompat;->sCacheProps:Ljava/util/Properties;

    invoke-virtual {v1, p0}, Ljava/util/Properties;->containsKey(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_1

    .line 173
    invoke-virtual {v1, p0}, Ljava/util/Properties;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 174
    const/4 p0, 0x1

    goto :goto_0

    .line 172
    :cond_1
    const/4 p0, 0x0

    .line 176
    :goto_0
    if-eqz p0, :cond_2

    .line 177
    invoke-static {}, Lcom/supertws/dubokutv/DubokuCompat;->savePropsLocked()V

    .line 179
    :cond_2
    monitor-exit v0

    .line 180
    return-void

    .line 179
    :catchall_0
    move-exception p0

    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw p0
.end method

.method public static executeImageRequest(Lokhttp3/z;Lokhttp3/c0;Ljava/lang/String;)Lokhttp3/i0;
    .locals 12
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 389
    nop

    .line 390
    nop

    .line 391
    nop

    .line 394
    const/4 v0, 0x0

    move-object v2, p2

    const/4 v1, 0x0

    :goto_0
    const/4 v3, 0x3

    const/16 v4, 0x130

    const/4 v5, 0x0

    if-ge v1, v3, :cond_a

    .line 396
    nop

    .line 397
    if-eqz v2, :cond_0

    :try_start_0
    invoke-virtual {v2, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_0

    .line 398
    invoke-virtual {p1}, Lokhttp3/c0;->b()Lokhttp3/b0;

    move-result-object v3

    .line 399
    invoke-virtual {v3, v2}, Lokhttp3/b0;->f(Ljava/lang/String;)V

    .line 400
    invoke-virtual {v3}, Lokhttp3/b0;->b()Lokhttp3/c0;

    move-result-object v3

    goto :goto_1

    .line 402
    :cond_0
    move-object v3, p1

    :goto_1
    invoke-virtual {p0, v3}, Lokhttp3/z;->a(Lokhttp3/c0;)Lokhttp3/internal/connection/i;

    move-result-object v3

    invoke-static {v3}, Lcom/google/firebase/perf/network/FirebasePerfOkHttpClient;->execute(Lokhttp3/i;)Lokhttp3/i0;

    move-result-object v3

    .line 403
    invoke-virtual {v3}, Lokhttp3/i0;->i()Z

    move-result v6

    if-nez v6, :cond_8

    iget v6, v3, Lokhttp3/i0;->d:I

    if-ne v6, v4, :cond_1

    goto/16 :goto_4

    .line 407
    :cond_1
    iget v6, v3, Lokhttp3/i0;->d:I

    const/16 v7, 0x12d

    if-eq v6, v7, :cond_2

    iget v6, v3, Lokhttp3/i0;->d:I

    const/16 v7, 0x12e

    if-eq v6, v7, :cond_2

    iget v6, v3, Lokhttp3/i0;->d:I

    const/16 v7, 0x133

    if-eq v6, v7, :cond_2

    iget v6, v3, Lokhttp3/i0;->d:I

    const/16 v7, 0x134

    if-ne v6, v7, :cond_5

    .line 408
    :cond_2
    iget-object v6, v3, Lokhttp3/i0;->g:Lokhttp3/s;

    if-eqz v6, :cond_3

    iget-object v6, v3, Lokhttp3/i0;->g:Lokhttp3/s;

    const-string v7, "Location"

    invoke-virtual {v6, v7}, Lokhttp3/s;->a(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    goto :goto_2

    :cond_3
    move-object v6, v5

    .line 409
    :goto_2
    invoke-static {v2, v6}, Lcom/supertws/dubokutv/DubokuCompat;->resolveRedirectUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    .line 410
    if-eqz v6, :cond_5

    .line 411
    iget v7, v3, Lokhttp3/i0;->d:I

    invoke-static {v2, v7}, Lcom/supertws/dubokutv/DubokuCompat;->logImageHttpCode(Ljava/lang/String;I)V

    .line 412
    iget-object v7, v3, Lokhttp3/i0;->i:Lokhttp3/l0;
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/IllegalArgumentException; {:try_start_0 .. :try_end_0} :catch_0

    if-eqz v7, :cond_4

    .line 413
    :try_start_1
    iget-object v3, v3, Lokhttp3/i0;->i:Lokhttp3/l0;

    invoke-virtual {v3}, Lokhttp3/l0;->close()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto :goto_3

    :catchall_0
    move-exception v3

    .line 415
    :cond_4
    :goto_3
    :try_start_2
    invoke-static {v6}, Lcom/supertws/dubokutv/DubokuCompat;->applySchemeCompat(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 416
    nop

    .line 394
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 420
    :cond_5
    iget v1, v3, Lokhttp3/i0;->d:I

    const/16 v6, 0x193

    if-eq v1, v6, :cond_6

    iget v1, v3, Lokhttp3/i0;->d:I

    const/16 v6, 0x1c3

    if-ne v1, v6, :cond_7

    :cond_6
    invoke-static {}, Lcom/supertws/dubokutv/DubokuCompat;->isChinaEnvironment()Z

    move-result v1

    if-eqz v1, :cond_7

    .line 421
    invoke-static {v2}, Lcom/supertws/dubokutv/DubokuCompat;->extractHost(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 422
    if-eqz v1, :cond_7

    .line 423
    invoke-static {v1}, Lcom/supertws/dubokutv/DubokuCompat;->markProxyHost(Ljava/lang/String;)V

    .line 426
    :cond_7
    iget v1, v3, Lokhttp3/i0;->d:I

    invoke-static {v2, v1}, Lcom/supertws/dubokutv/DubokuCompat;->logImageHttpCode(Ljava/lang/String;I)V
    :try_end_2
    .catch Ljava/io/IOException; {:try_start_2 .. :try_end_2} :catch_1
    .catch Ljava/lang/IllegalArgumentException; {:try_start_2 .. :try_end_2} :catch_0

    .line 427
    nop

    .line 428
    move-object v2, v5

    goto :goto_5

    .line 404
    :cond_8
    :goto_4
    return-object v3

    .line 437
    :catch_0
    move-exception v1

    .line 438
    invoke-static {v2, v1}, Lcom/supertws/dubokutv/DubokuCompat;->logImageError(Ljava/lang/String;Ljava/lang/Throwable;)V

    .line 439
    new-instance v2, Ljava/io/IOException;

    invoke-direct {v2, v1}, Ljava/io/IOException;-><init>(Ljava/lang/Throwable;)V

    .line 440
    move-object v3, v5

    goto :goto_5

    .line 429
    :catch_1
    move-exception v1

    .line 430
    invoke-static {v2, v1}, Lcom/supertws/dubokutv/DubokuCompat;->logImageError(Ljava/lang/String;Ljava/lang/Throwable;)V

    .line 431
    nop

    .line 432
    invoke-static {v2}, Lcom/supertws/dubokutv/DubokuCompat;->extractHost(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 433
    if-eqz v2, :cond_9

    .line 434
    invoke-static {v2}, Lcom/supertws/dubokutv/DubokuCompat;->evictHost(Ljava/lang/String;)V

    .line 436
    :cond_9
    move-object v2, v1

    move-object v3, v5

    goto :goto_5

    .line 394
    :cond_a
    move-object v2, v5

    move-object v3, v2

    .line 445
    :goto_5
    if-eqz p2, :cond_15

    .line 446
    nop

    .line 447
    invoke-static {p2}, Lcom/supertws/dubokutv/DubokuCompat;->extractHost(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 448
    const-string v6, "UTF-8"

    if-eqz v1, :cond_e

    const-string v7, "cleanyourtv-img-proxy.netlify.app"

    invoke-virtual {v1, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-nez v7, :cond_b

    .line 449
    const-string v7, "wsrv.nl"

    invoke-virtual {v1, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-nez v7, :cond_b

    const-string v7, ".wsrv.nl"

    invoke-virtual {v1, v7}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v7

    if-nez v7, :cond_b

    .line 450
    const-string v7, "weserv.nl"

    invoke-virtual {v1, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-nez v7, :cond_b

    const-string v7, ".weserv.nl"

    invoke-virtual {v1, v7}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_e

    .line 451
    :cond_b
    const/16 v1, 0x3f

    invoke-virtual {p2, v1}, Ljava/lang/String;->indexOf(I)I

    move-result v1

    .line 452
    if-ltz v1, :cond_e

    .line 453
    add-int/lit8 v1, v1, 0x1

    invoke-virtual {p2, v1}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v1

    .line 454
    const-string v7, "&"

    invoke-virtual {v1, v7}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v1

    array-length v7, v1

    const/4 v8, 0x0

    :goto_6
    if-ge v8, v7, :cond_e

    aget-object v9, v1, v8

    .line 455
    const-string v10, "url="

    invoke-virtual {v9, v10}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v10

    if-eqz v10, :cond_d

    .line 457
    const/4 v1, 0x4

    :try_start_3
    invoke-virtual {v9, v1}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v1

    invoke-static {v1, v6}, Ljava/net/URLDecoder;->decode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 458
    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v7
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    if-nez v7, :cond_c

    .line 459
    goto :goto_7

    .line 458
    :cond_c
    move-object v1, p2

    .line 461
    :goto_7
    goto :goto_9

    :catchall_1
    move-exception v1

    .line 462
    goto :goto_8

    .line 454
    :cond_d
    add-int/lit8 v8, v8, 0x1

    goto :goto_6

    .line 469
    :cond_e
    :goto_8
    move-object v1, p2

    :goto_9
    :try_start_4
    invoke-static {v1, v6}, Ljava/net/URLEncoder;->encode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    .line 472
    goto :goto_a

    .line 470
    :catchall_2
    move-exception v6

    .line 471
    move-object v6, v1

    .line 473
    :goto_a
    invoke-static {}, Lcom/supertws/dubokutv/DubokuCompat;->isChinaEnvironment()Z

    move-result v7

    const-string v8, "https://cleanyourtv-img-proxy.netlify.app/img?url="

    if-eqz v7, :cond_f

    .line 474
    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    filled-new-array {v6}, [Ljava/lang/String;

    move-result-object v6

    goto :goto_b

    .line 475
    :cond_f
    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    const-string v9, "https://wsrv.nl/?url="

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    const-string v10, "https://images.weserv.nl/?url="

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    invoke-virtual {v9, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    filled-new-array {v7, v8, v6}, [Ljava/lang/String;

    move-result-object v6

    .line 480
    :goto_b
    array-length v7, v6

    :goto_c
    if-ge v0, v7, :cond_15

    aget-object v8, v6, v0

    .line 481
    invoke-static {v8}, Lcom/supertws/dubokutv/DubokuCompat;->applySchemeCompat(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    .line 482
    invoke-virtual {v8, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_10

    .line 483
    goto :goto_f

    .line 485
    :cond_10
    if-eqz v3, :cond_11

    iget-object v9, v3, Lokhttp3/i0;->i:Lokhttp3/l0;

    if-eqz v9, :cond_11

    .line 487
    :try_start_5
    iget-object v3, v3, Lokhttp3/i0;->i:Lokhttp3/l0;

    invoke-virtual {v3}, Lokhttp3/l0;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_3

    .line 489
    goto :goto_d

    .line 488
    :catchall_3
    move-exception v3

    .line 490
    :goto_d
    move-object v3, v5

    .line 493
    :cond_11
    :try_start_6
    invoke-virtual {p1}, Lokhttp3/c0;->b()Lokhttp3/b0;

    move-result-object v9

    .line 494
    invoke-virtual {v9, v8}, Lokhttp3/b0;->f(Ljava/lang/String;)V

    .line 495
    invoke-virtual {v9}, Lokhttp3/b0;->b()Lokhttp3/c0;

    move-result-object v9

    invoke-virtual {p0, v9}, Lokhttp3/z;->a(Lokhttp3/c0;)Lokhttp3/internal/connection/i;

    move-result-object v9

    invoke-static {v9}, Lcom/google/firebase/perf/network/FirebasePerfOkHttpClient;->execute(Lokhttp3/i;)Lokhttp3/i0;

    move-result-object v9

    .line 496
    invoke-virtual {v9}, Lokhttp3/i0;->i()Z

    move-result v10

    if-nez v10, :cond_13

    iget v10, v9, Lokhttp3/i0;->d:I

    if-ne v10, v4, :cond_12

    goto :goto_e

    .line 504
    :cond_12
    iget v10, v9, Lokhttp3/i0;->d:I

    invoke-static {v8, v10}, Lcom/supertws/dubokutv/DubokuCompat;->logImageHttpCode(Ljava/lang/String;I)V

    .line 505
    nop

    .line 512
    move-object v3, v9

    goto :goto_f

    .line 497
    :cond_13
    :goto_e
    invoke-static {v1}, Lcom/supertws/dubokutv/DubokuCompat;->extractHost(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 498
    if-eqz v2, :cond_14

    .line 499
    invoke-static {v2}, Lcom/supertws/dubokutv/DubokuCompat;->markProxyHost(Ljava/lang/String;)V

    .line 501
    :cond_14
    const-string v2, "DubokuImg"

    new-instance v10, Ljava/lang/StringBuilder;

    invoke-direct {v10}, Ljava/lang/StringBuilder;-><init>()V

    const-string v11, "RETRY_OK "

    invoke-virtual {v10, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v10

    invoke-virtual {v10, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v10

    invoke-virtual {v10}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v10

    invoke-static {v2, v10}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_6
    .catch Ljava/io/IOException; {:try_start_6 .. :try_end_6} :catch_3
    .catch Ljava/lang/IllegalArgumentException; {:try_start_6 .. :try_end_6} :catch_2

    .line 502
    return-object v9

    .line 509
    :catch_2
    move-exception v2

    .line 510
    invoke-static {v8, v2}, Lcom/supertws/dubokutv/DubokuCompat;->logImageError(Ljava/lang/String;Ljava/lang/Throwable;)V

    .line 511
    new-instance v8, Ljava/io/IOException;

    invoke-direct {v8, v2}, Ljava/io/IOException;-><init>(Ljava/lang/Throwable;)V

    move-object v2, v8

    goto :goto_f

    .line 506
    :catch_3
    move-exception v2

    .line 507
    invoke-static {v8, v2}, Lcom/supertws/dubokutv/DubokuCompat;->logImageError(Ljava/lang/String;Ljava/lang/Throwable;)V

    .line 508
    nop

    .line 512
    nop

    .line 480
    :goto_f
    add-int/lit8 v0, v0, 0x1

    goto :goto_c

    .line 516
    :cond_15
    if-eqz v3, :cond_16

    .line 517
    return-object v3

    .line 519
    :cond_16
    if-nez v2, :cond_17

    .line 522
    invoke-virtual {p0, p1}, Lokhttp3/z;->a(Lokhttp3/c0;)Lokhttp3/internal/connection/i;

    move-result-object p0

    invoke-static {p0}, Lcom/google/firebase/perf/network/FirebasePerfOkHttpClient;->execute(Lokhttp3/i;)Lokhttp3/i0;

    move-result-object p0

    return-object p0

    .line 520
    :cond_17
    throw v2
.end method

.method private static extractHost(Ljava/lang/String;)Ljava/lang/String;
    .locals 6

    .line 325
    const/4 v0, 0x0

    if-nez p0, :cond_0

    return-object v0

    .line 327
    :cond_0
    :try_start_0
    const-string v1, "://"

    invoke-virtual {p0, v1}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v1

    .line 328
    if-gez v1, :cond_1

    return-object v0

    .line 329
    :cond_1
    add-int/lit8 v1, v1, 0x3

    .line 330
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v2

    .line 331
    move v3, v1

    :goto_0
    if-ge v3, v2, :cond_4

    .line 332
    invoke-virtual {p0, v3}, Ljava/lang/String;->charAt(I)C

    move-result v4

    .line 333
    const/16 v5, 0x2f

    if-eq v4, v5, :cond_3

    const/16 v5, 0x3f

    if-eq v4, v5, :cond_3

    const/16 v5, 0x23

    if-ne v4, v5, :cond_2

    goto :goto_1

    .line 331
    :cond_2
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 334
    :cond_3
    :goto_1
    nop

    .line 335
    move v2, v3

    .line 338
    :cond_4
    add-int/lit8 v3, v2, -0x1

    const/16 v4, 0x40

    invoke-virtual {p0, v4, v3}, Ljava/lang/String;->lastIndexOf(II)I

    move-result v3

    .line 339
    if-lt v3, v1, :cond_5

    add-int/lit8 v1, v3, 0x1

    .line 340
    :cond_5
    const/16 v3, 0x3a

    invoke-virtual {p0, v3, v1}, Ljava/lang/String;->indexOf(II)I

    move-result v3

    .line 341
    if-ltz v3, :cond_6

    if-ge v3, v2, :cond_6

    .line 342
    move v2, v3

    .line 344
    :cond_6
    if-gt v2, v1, :cond_7

    return-object v0

    .line 345
    :cond_7
    invoke-virtual {p0, v1, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    sget-object v1, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {p0, v1}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object p0

    .line 346
    :catchall_0
    move-exception p0

    .line 347
    return-object v0
.end method

.method public static fixImageUrl(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    .line 296
    invoke-static {p0}, Lcom/supertws/dubokutv/DubokuCompat;->rewriteChinaImageUrl(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 297
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1a

    if-ge v0, v1, :cond_0

    .line 298
    if-eqz p0, :cond_0

    const-string v0, "https://"

    invoke-virtual {p0, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 299
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "http://"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const/16 v1, 0x8

    invoke-virtual {p0, v1}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 302
    :cond_0
    return-object p0
.end method

.method public static getActiveNetwork(Landroid/net/ConnectivityManager;)Landroid/net/Network;
    .locals 2

    .line 240
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x17

    if-lt v0, v1, :cond_0

    .line 241
    invoke-virtual {p0}, Landroid/net/ConnectivityManager;->getActiveNetwork()Landroid/net/Network;

    move-result-object p0

    return-object p0

    .line 243
    :cond_0
    const/4 p0, 0x0

    return-object p0
.end method

.method private static getCachedAddresses(Ljava/lang/String;)[Ljava/net/InetAddress;
    .locals 8

    .line 593
    sget-object v0, Lcom/supertws/dubokutv/DubokuCompat;->sLock:Ljava/lang/Object;

    monitor-enter v0

    .line 594
    :try_start_0
    sget-object v1, Lcom/supertws/dubokutv/DubokuCompat;->sCacheProps:Ljava/util/Properties;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "dns."

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/util/Properties;->getProperty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 595
    if-eqz v1, :cond_3

    .line 596
    const/16 v2, 0x7c

    invoke-virtual {v1, v2}, Ljava/lang/String;->indexOf(I)I

    move-result v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    .line 597
    if-lez v2, :cond_3

    .line 599
    add-int/lit8 v3, v2, 0x1

    :try_start_1
    invoke-virtual {v1, v3}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide v3

    .line 601
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v5

    sub-long/2addr v5, v3

    const-wide/32 v3, 0x5265c00

    cmp-long v7, v5, v3

    if-gez v7, :cond_2

    .line 602
    const/4 v3, 0x0

    invoke-virtual {v1, v3, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v1

    const-string v2, ","

    invoke-virtual {v1, v2}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v1

    .line 603
    new-instance v2, Ljava/util/ArrayList;

    invoke-direct {v2}, Ljava/util/ArrayList;-><init>()V

    .line 604
    array-length v4, v1

    const/4 v5, 0x0

    :goto_0
    if-ge v5, v4, :cond_1

    aget-object v6, v1, v5

    .line 605
    invoke-virtual {v6}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v6

    invoke-static {v6}, Lcom/supertws/dubokutv/DubokuCompat;->parseIpv4Bytes(Ljava/lang/String;)[B

    move-result-object v6

    .line 606
    if-eqz v6, :cond_0

    .line 607
    invoke-static {p0, v6}, Ljava/net/InetAddress;->getByAddress(Ljava/lang/String;[B)Ljava/net/InetAddress;

    move-result-object v6

    invoke-interface {v2, v6}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 604
    :cond_0
    add-int/lit8 v5, v5, 0x1

    goto :goto_0

    .line 610
    :cond_1
    invoke-interface {v2}, Ljava/util/List;->isEmpty()Z

    move-result p0

    if-nez p0, :cond_2

    .line 611
    new-array p0, v3, [Ljava/net/InetAddress;

    invoke-interface {v2, p0}, Ljava/util/List;->toArray([Ljava/lang/Object;)[Ljava/lang/Object;

    move-result-object p0

    check-cast p0, [Ljava/net/InetAddress;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    :try_start_2
    monitor-exit v0

    return-object p0

    .line 614
    :catchall_0
    move-exception p0

    :cond_2
    nop

    .line 617
    :cond_3
    monitor-exit v0

    .line 618
    const/4 p0, 0x0

    return-object p0

    .line 617
    :catchall_1
    move-exception p0

    monitor-exit v0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    throw p0
.end method

.method public static getColor(Landroid/content/res/Resources;ILandroid/content/res/Resources$Theme;)I
    .locals 2

    .line 233
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x17

    if-lt v0, v1, :cond_0

    .line 234
    invoke-virtual {p0, p1, p2}, Landroid/content/res/Resources;->getColor(ILandroid/content/res/Resources$Theme;)I

    move-result p0

    return p0

    .line 236
    :cond_0
    invoke-virtual {p0, p1}, Landroid/content/res/Resources;->getColor(I)I

    move-result p0

    return p0
.end method

.method public static getDisplayModeSize(Landroid/view/Display;)Landroid/graphics/Point;
    .locals 2

    .line 247
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x17

    if-lt v0, v1, :cond_0

    .line 248
    invoke-virtual {p0}, Landroid/view/Display;->getMode()Landroid/view/Display$Mode;

    move-result-object p0

    .line 249
    new-instance v0, Landroid/graphics/Point;

    invoke-virtual {p0}, Landroid/view/Display$Mode;->getPhysicalWidth()I

    move-result v1

    invoke-virtual {p0}, Landroid/view/Display$Mode;->getPhysicalHeight()I

    move-result p0

    invoke-direct {v0, v1, p0}, Landroid/graphics/Point;-><init>(II)V

    return-object v0

    .line 251
    :cond_0
    new-instance v0, Landroid/graphics/Point;

    invoke-direct {v0}, Landroid/graphics/Point;-><init>()V

    .line 252
    invoke-virtual {p0, v0}, Landroid/view/Display;->getRealSize(Landroid/graphics/Point;)V

    .line 253
    return-object v0
.end method

.method public static getDrawable(Landroid/content/res/Resources;ILandroid/content/res/Resources$Theme;)Landroid/graphics/drawable/Drawable;
    .locals 2

    .line 226
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x17

    if-lt v0, v1, :cond_0

    .line 227
    invoke-virtual {p0, p1, p2}, Landroid/content/res/Resources;->getDrawable(ILandroid/content/res/Resources$Theme;)Landroid/graphics/drawable/Drawable;

    move-result-object p0

    return-object p0

    .line 229
    :cond_0
    invoke-virtual {p0, p1}, Landroid/content/res/Resources;->getDrawable(I)Landroid/graphics/drawable/Drawable;

    move-result-object p0

    return-object p0
.end method

.method private static getSeedAddresses(Ljava/lang/String;[[B)[Ljava/net/InetAddress;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/net/UnknownHostException;
        }
    .end annotation

    .line 697
    array-length v0, p1

    new-array v0, v0, [Ljava/net/InetAddress;

    .line 698
    const/4 v1, 0x0

    :goto_0
    array-length v2, p1

    if-ge v1, v2, :cond_0

    .line 699
    aget-object v2, p1, v1

    invoke-static {p0, v2}, Ljava/net/InetAddress;->getByAddress(Ljava/lang/String;[B)Ljava/net/InetAddress;

    move-result-object v2

    aput-object v2, v0, v1

    .line 698
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 701
    :cond_0
    return-object v0
.end method

.method public static init(Landroid/content/Context;)V
    .locals 3

    .line 50
    if-nez p0, :cond_0

    return-void

    .line 51
    :cond_0
    sget-object v0, Lcom/supertws/dubokutv/DubokuCompat;->sLock:Ljava/lang/Object;

    monitor-enter v0

    .line 53
    :try_start_0
    invoke-virtual {p0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;

    move-result-object p0

    .line 54
    if-eqz p0, :cond_1

    .line 55
    new-instance v1, Ljava/io/File;

    const-string v2, "duboku_net_cache.properties"

    invoke-direct {v1, p0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    sput-object v1, Lcom/supertws/dubokutv/DubokuCompat;->sCacheFile:Ljava/io/File;

    .line 56
    invoke-static {}, Lcom/supertws/dubokutv/DubokuCompat;->loadPropsLocked()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 60
    :cond_1
    goto :goto_0

    .line 58
    :catchall_0
    move-exception p0

    .line 59
    :try_start_1
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "init failed: "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Lcom/supertws/dubokutv/DubokuCompat;->logWarn(Ljava/lang/String;)V

    .line 61
    :goto_0
    monitor-exit v0

    .line 62
    return-void

    .line 61
    :catchall_1
    move-exception p0

    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    throw p0
.end method

.method public static isChinaEnvironment()Z
    .locals 3

    .line 527
    :try_start_0
    invoke-static {}, Ljava/util/TimeZone;->getDefault()Ljava/util/TimeZone;

    move-result-object v0

    invoke-virtual {v0}, Ljava/util/TimeZone;->getID()Ljava/lang/String;

    move-result-object v0

    .line 528
    const/4 v1, 0x1

    if-eqz v0, :cond_1

    const-string v2, "Shanghai"

    invoke-virtual {v0, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v2

    if-nez v2, :cond_0

    const-string v2, "Chongqing"

    invoke-virtual {v0, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v2

    if-nez v2, :cond_0

    const-string v2, "Harbin"

    invoke-virtual {v0, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v2

    if-nez v2, :cond_0

    const-string v2, "Urumqi"

    invoke-virtual {v0, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v2

    if-nez v2, :cond_0

    const-string v2, "Asia/Beijing"

    invoke-virtual {v0, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v2

    if-nez v2, :cond_0

    const-string v2, "PRC"

    invoke-virtual {v0, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v2

    if-nez v2, :cond_0

    const-string v2, "GMT+08:00"

    invoke-virtual {v0, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v2

    if-nez v2, :cond_0

    const-string v2, "GMT+8"

    invoke-virtual {v0, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v0

    if-eqz v0, :cond_1

    .line 529
    :cond_0
    return v1

    .line 531
    :cond_1
    invoke-static {}, Ljava/util/Locale;->getDefault()Ljava/util/Locale;

    move-result-object v0

    invoke-virtual {v0}, Ljava/util/Locale;->getCountry()Ljava/lang/String;

    move-result-object v0

    .line 532
    if-eqz v0, :cond_2

    const-string v2, "CN"

    invoke-virtual {v2, v0}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz v0, :cond_2

    .line 533
    return v1

    .line 537
    :cond_2
    goto :goto_0

    .line 535
    :catchall_0
    move-exception v0

    .line 538
    :goto_0
    const/4 v0, 0x0

    return v0
.end method

.method public static isProxyHost(Ljava/lang/String;)Z
    .locals 7

    .line 206
    const/4 v0, 0x0

    if-nez p0, :cond_0

    return v0

    .line 207
    :cond_0
    sget-object v1, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {p0, v1}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object p0

    .line 208
    const-string v1, "iyf.tv"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    const/4 v2, 0x1

    if-nez v1, :cond_4

    const-string v1, ".iyf.tv"

    invoke-virtual {p0, v1}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_4

    const-string v1, "tmdb.org"

    .line 209
    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_4

    const-string v1, ".tmdb.org"

    invoke-virtual {p0, v1}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_1

    goto :goto_0

    .line 210
    :cond_1
    sget-object v1, Lcom/supertws/dubokutv/DubokuCompat;->sLock:Ljava/lang/Object;

    monitor-enter v1

    .line 211
    :try_start_0
    sget-object v3, Lcom/supertws/dubokutv/DubokuCompat;->sCacheProps:Ljava/util/Properties;

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "proxy."

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v3, p0}, Ljava/util/Properties;->getProperty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    .line 212
    if-eqz p0, :cond_3

    .line 214
    :try_start_1
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide v3

    .line 216
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v5
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    sub-long/2addr v5, v3

    const-wide/32 v3, 0x240c8400

    cmp-long p0, v5, v3

    if-gez p0, :cond_2

    .line 217
    :try_start_2
    monitor-exit v1

    return v2

    .line 219
    :catchall_0
    move-exception p0

    :cond_2
    nop

    .line 221
    :cond_3
    monitor-exit v1

    .line 222
    return v0

    .line 221
    :catchall_1
    move-exception p0

    monitor-exit v1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    throw p0

    .line 209
    :cond_4
    :goto_0
    return v2
.end method

.method private static loadPropsLocked()V
    .locals 4

    .line 65
    sget-boolean v0, Lcom/supertws/dubokutv/DubokuCompat;->sPropsLoaded:Z

    const/4 v1, 0x1

    if-nez v0, :cond_4

    sget-object v0, Lcom/supertws/dubokutv/DubokuCompat;->sCacheFile:Ljava/io/File;

    if-eqz v0, :cond_4

    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v0

    if-nez v0, :cond_0

    goto :goto_3

    .line 69
    :cond_0
    nop

    .line 71
    const/4 v0, 0x0

    :try_start_0
    new-instance v2, Ljava/io/FileInputStream;

    sget-object v3, Lcom/supertws/dubokutv/DubokuCompat;->sCacheFile:Ljava/io/File;

    invoke-direct {v2, v3}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 72
    :try_start_1
    sget-object v0, Lcom/supertws/dubokutv/DubokuCompat;->sCacheProps:Ljava/util/Properties;

    invoke-virtual {v0, v2}, Ljava/util/Properties;->load(Ljava/io/InputStream;)V

    .line 73
    sput-boolean v1, Lcom/supertws/dubokutv/DubokuCompat;->sPropsLoaded:Z

    .line 74
    invoke-static {}, Lcom/supertws/dubokutv/DubokuCompat;->pruneStaleLocked()Z

    move-result v0

    if-eqz v0, :cond_1

    .line 75
    invoke-static {}, Lcom/supertws/dubokutv/DubokuCompat;->savePropsLocked()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 80
    :cond_1
    nop

    .line 81
    :try_start_2
    invoke-virtual {v2}, Ljava/io/FileInputStream;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    goto :goto_1

    :catchall_0
    move-exception v0

    goto :goto_1

    .line 77
    :catchall_1
    move-exception v0

    goto :goto_0

    :catchall_2
    move-exception v1

    move-object v2, v0

    move-object v0, v1

    .line 78
    :goto_0
    :try_start_3
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "loadProps failed: "

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lcom/supertws/dubokutv/DubokuCompat;->logWarn(Ljava/lang/String;)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_3

    .line 80
    if-eqz v2, :cond_2

    .line 81
    :try_start_4
    invoke-virtual {v2}, Ljava/io/FileInputStream;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    .line 84
    :cond_2
    :goto_1
    return-void

    .line 80
    :catchall_3
    move-exception v0

    if-eqz v2, :cond_3

    .line 81
    :try_start_5
    invoke-virtual {v2}, Ljava/io/FileInputStream;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_4

    goto :goto_2

    :catchall_4
    move-exception v1

    .line 83
    :cond_3
    :goto_2
    throw v0

    .line 66
    :cond_4
    :goto_3
    sput-boolean v1, Lcom/supertws/dubokutv/DubokuCompat;->sPropsLoaded:Z

    .line 67
    return-void
.end method

.method public static logImageError(Ljava/lang/String;Ljava/lang/Throwable;)V
    .locals 3

    .line 748
    :try_start_0
    const-string v0, "DubokuImg"

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "FAIL url="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v1, " err="

    invoke-virtual {p0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v0, p0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 750
    goto :goto_0

    .line 749
    :catchall_0
    move-exception p0

    .line 751
    :goto_0
    return-void
.end method

.method public static logImageHttpCode(Ljava/lang/String;I)V
    .locals 3

    .line 755
    :try_start_0
    const-string v0, "DubokuImg"

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "HTTP "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v1, " url="

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v0, p0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 757
    goto :goto_0

    .line 756
    :catchall_0
    move-exception p0

    .line 758
    :goto_0
    return-void
.end method

.method private static logWarn(Ljava/lang/String;)V
    .locals 1

    .line 762
    :try_start_0
    const-string v0, "DubokuCompat"

    invoke-static {v0, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 764
    goto :goto_0

    .line 763
    :catchall_0
    move-exception p0

    .line 765
    :goto_0
    return-void
.end method

.method public static markProxyHost(Ljava/lang/String;)V
    .locals 8

    .line 183
    if-eqz p0, :cond_5

    invoke-virtual {p0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    goto/16 :goto_1

    .line 184
    :cond_0
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {p0, v0}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object p0

    .line 185
    const-string v0, "iyf.tv"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_4

    const-string v0, ".iyf.tv"

    invoke-virtual {p0, v0}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_4

    const-string v0, "tmdb.org"

    .line 186
    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_4

    const-string v0, ".tmdb.org"

    invoke-virtual {p0, v0}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_1

    goto :goto_0

    .line 187
    :cond_1
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    .line 188
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "proxy."

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    .line 189
    sget-object v2, Lcom/supertws/dubokutv/DubokuCompat;->sLock:Ljava/lang/Object;

    monitor-enter v2

    .line 190
    :try_start_0
    sget-object v3, Lcom/supertws/dubokutv/DubokuCompat;->sCacheProps:Ljava/util/Properties;

    invoke-virtual {v3, p0}, Ljava/util/Properties;->getProperty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    .line 191
    if-eqz v3, :cond_3

    .line 193
    :try_start_1
    invoke-virtual {v3}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide v3
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 194
    sub-long v3, v0, v3

    const-wide/16 v5, 0x0

    cmp-long v7, v3, v5

    if-ltz v7, :cond_2

    const-wide/32 v5, 0x5265c00

    cmp-long v7, v3, v5

    if-gez v7, :cond_2

    .line 195
    :try_start_2
    monitor-exit v2

    return-void

    .line 197
    :catchall_0
    move-exception v3

    :cond_2
    nop

    .line 199
    :cond_3
    sget-object v3, Lcom/supertws/dubokutv/DubokuCompat;->sCacheProps:Ljava/util/Properties;

    invoke-static {v0, v1}, Ljava/lang/String;->valueOf(J)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v3, p0, v0}, Ljava/util/Properties;->setProperty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    .line 200
    invoke-static {}, Lcom/supertws/dubokutv/DubokuCompat;->pruneStaleLocked()Z

    .line 201
    invoke-static {}, Lcom/supertws/dubokutv/DubokuCompat;->savePropsLocked()V

    .line 202
    monitor-exit v2

    .line 203
    return-void

    .line 202
    :catchall_1
    move-exception p0

    monitor-exit v2
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    throw p0

    .line 186
    :cond_4
    :goto_0
    return-void

    .line 183
    :cond_5
    :goto_1
    return-void
.end method

.method private static parseIpv4Bytes(Ljava/lang/String;)[B
    .locals 6

    .line 680
    const/4 v0, 0x0

    if-nez p0, :cond_0

    return-object v0

    .line 681
    :cond_0
    const-string v1, "\\."

    invoke-virtual {p0, v1}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object p0

    .line 682
    array-length v1, p0

    const/4 v2, 0x4

    if-eq v1, v2, :cond_1

    return-object v0

    .line 684
    :cond_1
    :try_start_0
    new-array v1, v2, [B

    .line 685
    const/4 v3, 0x0

    :goto_0
    if-ge v3, v2, :cond_4

    .line 686
    aget-object v4, p0, v3

    invoke-static {v4}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v4

    .line 687
    if-ltz v4, :cond_3

    const/16 v5, 0xff

    if-le v4, v5, :cond_2

    goto :goto_1

    .line 688
    :cond_2
    int-to-byte v4, v4

    aput-byte v4, v1, v3
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 685
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 687
    :cond_3
    :goto_1
    return-object v0

    .line 690
    :cond_4
    return-object v1

    .line 691
    :catchall_0
    move-exception p0

    .line 692
    return-object v0
.end method

.method private static pruneStaleLocked()Z
    .locals 12

    .line 102
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    .line 103
    nop

    .line 104
    nop

    .line 105
    nop

    .line 106
    sget-object v2, Lcom/supertws/dubokutv/DubokuCompat;->sCacheProps:Ljava/util/Properties;

    invoke-virtual {v2}, Ljava/util/Properties;->propertyNames()Ljava/util/Enumeration;

    move-result-object v2

    .line 107
    new-instance v3, Ljava/util/ArrayList;

    invoke-direct {v3}, Ljava/util/ArrayList;-><init>()V

    .line 108
    :goto_0
    invoke-interface {v2}, Ljava/util/Enumeration;->hasMoreElements()Z

    move-result v4

    const/16 v5, 0x7c

    if-eqz v4, :cond_4

    .line 109
    invoke-interface {v2}, Ljava/util/Enumeration;->nextElement()Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Ljava/lang/String;

    .line 110
    sget-object v6, Lcom/supertws/dubokutv/DubokuCompat;->sCacheProps:Ljava/util/Properties;

    invoke-virtual {v6, v4}, Ljava/util/Properties;->getProperty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    .line 111
    if-eqz v6, :cond_3

    .line 112
    invoke-virtual {v6, v5}, Ljava/lang/String;->indexOf(I)I

    move-result v5

    .line 113
    if-ltz v5, :cond_1

    .line 115
    add-int/lit8 v5, v5, 0x1

    :try_start_0
    invoke-virtual {v6, v5}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v5

    invoke-static {v5}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide v5

    .line 116
    sub-long v5, v0, v5

    const-wide/32 v7, 0x48190800

    cmp-long v9, v5, v7

    if-lez v9, :cond_0

    .line 117
    invoke-interface {v3, v4}, Ljava/util/List;->add(Ljava/lang/Object;)Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_1

    .line 119
    :catchall_0
    move-exception v5

    .line 120
    invoke-interface {v3, v4}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 121
    :cond_0
    :goto_1
    goto :goto_2

    .line 122
    :cond_1
    const-string v5, "proxy."

    invoke-virtual {v4, v5}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_3

    .line 124
    :try_start_1
    invoke-virtual {v6}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v5

    invoke-static {v5}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide v5

    .line 125
    sub-long v5, v0, v5

    const-wide/32 v7, 0x240c8400

    cmp-long v9, v5, v7

    if-lez v9, :cond_2

    .line 126
    invoke-interface {v3, v4}, Ljava/util/List;->add(Ljava/lang/Object;)Z
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 130
    :cond_2
    goto :goto_2

    .line 128
    :catchall_1
    move-exception v5

    .line 129
    invoke-interface {v3, v4}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 133
    :cond_3
    :goto_2
    goto :goto_0

    .line 134
    :cond_4
    invoke-interface {v3}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    const/4 v1, 0x0

    :goto_3
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    const/4 v3, 0x1

    if-eqz v2, :cond_5

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/String;

    .line 135
    sget-object v2, Lcom/supertws/dubokutv/DubokuCompat;->sCacheProps:Ljava/util/Properties;

    invoke-virtual {v2, v1}, Ljava/util/Properties;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 136
    nop

    .line 137
    const/4 v1, 0x1

    goto :goto_3

    .line 139
    :cond_5
    :goto_4
    sget-object v0, Lcom/supertws/dubokutv/DubokuCompat;->sCacheProps:Ljava/util/Properties;

    invoke-virtual {v0}, Ljava/util/Properties;->size()I

    move-result v2

    const/16 v4, 0x40

    if-le v2, v4, :cond_c

    .line 140
    nop

    .line 141
    nop

    .line 142
    invoke-virtual {v0}, Ljava/util/Properties;->propertyNames()Ljava/util/Enumeration;

    move-result-object v0

    const/4 v2, 0x0

    const-wide v6, 0x7fffffffffffffffL

    .line 143
    :goto_5
    invoke-interface {v0}, Ljava/util/Enumeration;->hasMoreElements()Z

    move-result v4

    if-eqz v4, :cond_a

    .line 144
    invoke-interface {v0}, Ljava/util/Enumeration;->nextElement()Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Ljava/lang/String;

    .line 145
    sget-object v8, Lcom/supertws/dubokutv/DubokuCompat;->sCacheProps:Ljava/util/Properties;

    invoke-virtual {v8, v4}, Ljava/util/Properties;->getProperty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    .line 146
    nop

    .line 147
    const-wide/16 v9, 0x0

    if-eqz v8, :cond_7

    .line 148
    invoke-virtual {v8, v5}, Ljava/lang/String;->indexOf(I)I

    move-result v11

    .line 150
    if-ltz v11, :cond_6

    add-int/lit8 v11, v11, 0x1

    :try_start_2
    invoke-virtual {v8, v11}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v8

    goto :goto_6

    .line 151
    :catchall_2
    move-exception v8

    goto :goto_7

    .line 150
    :cond_6
    :goto_6
    invoke-virtual {v8}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v8

    invoke-static {v8}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide v9
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 153
    goto :goto_8

    .line 152
    :goto_7
    nop

    .line 155
    :cond_7
    :goto_8
    if-eqz v2, :cond_8

    cmp-long v8, v9, v6

    if-gez v8, :cond_9

    .line 156
    :cond_8
    nop

    .line 157
    move-object v2, v4

    move-wide v6, v9

    .line 159
    :cond_9
    goto :goto_5

    .line 160
    :cond_a
    if-nez v2, :cond_b

    goto :goto_9

    .line 161
    :cond_b
    sget-object v0, Lcom/supertws/dubokutv/DubokuCompat;->sCacheProps:Ljava/util/Properties;

    invoke-virtual {v0, v2}, Ljava/util/Properties;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 162
    nop

    .line 163
    const/4 v1, 0x1

    goto :goto_4

    .line 164
    :cond_c
    :goto_9
    return v1
.end method

.method private static putCachedAddresses(Ljava/lang/String;[Ljava/net/InetAddress;)V
    .locals 4

    .line 622
    if-eqz p0, :cond_3

    if-eqz p1, :cond_3

    array-length v0, p1

    if-nez v0, :cond_0

    goto :goto_1

    .line 623
    :cond_0
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    .line 624
    const/4 v1, 0x0

    :goto_0
    array-length v2, p1

    if-ge v1, v2, :cond_2

    .line 625
    if-lez v1, :cond_1

    const/16 v2, 0x2c

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    .line 626
    :cond_1
    aget-object v2, p1, v1

    invoke-virtual {v2}, Ljava/net/InetAddress;->getHostAddress()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 624
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 628
    :cond_2
    const/16 p1, 0x7c

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v1

    invoke-virtual {p1, v1, v2}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    .line 629
    sget-object p1, Lcom/supertws/dubokutv/DubokuCompat;->sLock:Ljava/lang/Object;

    monitor-enter p1

    .line 630
    :try_start_0
    sget-object v1, Lcom/supertws/dubokutv/DubokuCompat;->sCacheProps:Ljava/util/Properties;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "dns."

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, p0, v0}, Ljava/util/Properties;->setProperty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    .line 631
    invoke-static {}, Lcom/supertws/dubokutv/DubokuCompat;->pruneStaleLocked()Z

    .line 632
    invoke-static {}, Lcom/supertws/dubokutv/DubokuCompat;->savePropsLocked()V

    .line 633
    monitor-exit p1

    .line 634
    return-void

    .line 633
    :catchall_0
    move-exception p0

    monitor-exit p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw p0

    .line 622
    :cond_3
    :goto_1
    return-void
.end method

.method private static queryHttpDns(Ljava/lang/String;)[Ljava/net/InetAddress;
    .locals 8

    .line 637
    nop

    .line 639
    const/4 v0, 0x0

    :try_start_0
    new-instance v1, Ljava/net/URL;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "http://119.29.29.29/d?dn="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    .line 640
    invoke-virtual {v1}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v1

    check-cast v1, Ljava/net/HttpURLConnection;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_7

    .line 641
    const/16 v2, 0x5dc

    :try_start_1
    invoke-virtual {v1, v2}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    .line 642
    invoke-virtual {v1, v2}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    .line 643
    const/4 v2, 0x0

    invoke-virtual {v1, v2}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    .line 644
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v3
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_6

    const/16 v4, 0xc8

    if-ne v3, v4, :cond_4

    .line 645
    nop

    .line 648
    :try_start_2
    new-instance v3, Ljava/io/BufferedReader;

    new-instance v4, Ljava/io/InputStreamReader;

    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v5

    invoke-direct {v4, v5}, Ljava/io/InputStreamReader;-><init>(Ljava/io/InputStream;)V

    invoke-direct {v3, v4}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_3

    .line 649
    :try_start_3
    invoke-virtual {v3}, Ljava/io/BufferedReader;->readLine()Ljava/lang/String;

    move-result-object v4
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    .line 651
    nop

    .line 652
    :try_start_4
    invoke-virtual {v3}, Ljava/io/BufferedReader;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    goto :goto_0

    :catchall_0
    move-exception v3

    .line 655
    :goto_0
    if-eqz v4, :cond_4

    :try_start_5
    invoke-virtual {v4}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z

    move-result v3

    if-nez v3, :cond_4

    .line 656
    invoke-virtual {v4}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v3

    const-string v4, ";"

    invoke-virtual {v3, v4}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v3

    .line 657
    new-instance v4, Ljava/util/ArrayList;

    invoke-direct {v4}, Ljava/util/ArrayList;-><init>()V

    .line 658
    array-length v5, v3

    const/4 v6, 0x0

    :goto_1
    if-ge v6, v5, :cond_1

    aget-object v7, v3, v6

    .line 659
    invoke-virtual {v7}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v7

    invoke-static {v7}, Lcom/supertws/dubokutv/DubokuCompat;->parseIpv4Bytes(Ljava/lang/String;)[B

    move-result-object v7

    .line 660
    if-eqz v7, :cond_0

    .line 661
    invoke-static {p0, v7}, Ljava/net/InetAddress;->getByAddress(Ljava/lang/String;[B)Ljava/net/InetAddress;

    move-result-object v7

    invoke-interface {v4, v7}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 658
    :cond_0
    add-int/lit8 v6, v6, 0x1

    goto :goto_1

    .line 664
    :cond_1
    invoke-interface {v4}, Ljava/util/List;->isEmpty()Z

    move-result v3

    if-nez v3, :cond_4

    .line 665
    new-array v2, v2, [Ljava/net/InetAddress;

    invoke-interface {v4, v2}, Ljava/util/List;->toArray([Ljava/lang/Object;)[Ljava/lang/Object;

    move-result-object v2

    check-cast v2, [Ljava/net/InetAddress;
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_6

    .line 672
    if-eqz v1, :cond_2

    .line 673
    :try_start_6
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_1

    goto :goto_2

    :catchall_1
    move-exception p0

    .line 665
    :cond_2
    :goto_2
    return-object v2

    .line 651
    :catchall_2
    move-exception v2

    goto :goto_3

    :catchall_3
    move-exception v2

    move-object v3, v0

    :goto_3
    if-eqz v3, :cond_3

    .line 652
    :try_start_7
    invoke-virtual {v3}, Ljava/io/BufferedReader;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_4

    goto :goto_4

    :catchall_4
    move-exception v3

    .line 654
    :cond_3
    :goto_4
    :try_start_8
    throw v2
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_6

    .line 672
    :cond_4
    if-eqz v1, :cond_5

    .line 673
    :try_start_9
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_5

    goto :goto_6

    :catchall_5
    move-exception p0

    goto :goto_6

    .line 669
    :catchall_6
    move-exception v2

    goto :goto_5

    :catchall_7
    move-exception v2

    move-object v1, v0

    .line 670
    :goto_5
    :try_start_a
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "queryHttpDns failed for "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v3, ": "

    invoke-virtual {p0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Lcom/supertws/dubokutv/DubokuCompat;->logWarn(Ljava/lang/String;)V
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_8

    .line 672
    if-eqz v1, :cond_5

    .line 673
    :try_start_b
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_5

    .line 676
    :cond_5
    :goto_6
    return-object v0

    .line 672
    :catchall_8
    move-exception p0

    if-eqz v1, :cond_6

    .line 673
    :try_start_c
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_9

    goto :goto_7

    :catchall_9
    move-exception v0

    .line 675
    :cond_6
    :goto_7
    throw p0
.end method

.method public static resolveHost(Ljava/lang/String;)[Ljava/net/InetAddress;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/net/UnknownHostException;
        }
    .end annotation

    .line 542
    if-eqz p0, :cond_b

    invoke-virtual {p0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_b

    .line 546
    const-string v0, ".dbokutv.com"

    invoke-virtual {p0, v0}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v0

    const/4 v1, 0x0

    const/4 v2, 0x1

    if-nez v0, :cond_1

    const-string v0, "dbokutv.com"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_1

    .line 547
    const-string v0, ".duboku.tv"

    invoke-virtual {p0, v0}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_1

    const-string v0, "duboku.tv"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_1

    .line 548
    const-string v0, "wsrv.nl"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_1

    const-string v0, ".wsrv.nl"

    invoke-virtual {p0, v0}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_1

    .line 549
    const-string v0, ".weserv.nl"

    invoke-virtual {p0, v0}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_1

    const-string v0, ".iyf.tv"

    invoke-virtual {p0, v0}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    goto :goto_1

    :cond_1
    :goto_0
    const/4 v0, 0x1

    .line 550
    :goto_1
    const-string v3, "image.tmdb.org"

    invoke-virtual {p0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_2

    const-string v3, ".tmdb.org"

    invoke-virtual {p0, v3}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v3

    if-eqz v3, :cond_3

    :cond_2
    const/4 v1, 0x1

    .line 552
    :cond_3
    invoke-static {}, Lcom/supertws/dubokutv/DubokuCompat;->isChinaEnvironment()Z

    move-result v2

    if-eqz v2, :cond_7

    .line 554
    invoke-static {p0}, Lcom/supertws/dubokutv/DubokuCompat;->getCachedAddresses(Ljava/lang/String;)[Ljava/net/InetAddress;

    move-result-object v2

    .line 555
    if-eqz v2, :cond_4

    array-length v3, v2

    if-lez v3, :cond_4

    .line 556
    invoke-static {v2}, Lcom/supertws/dubokutv/DubokuCompat;->rotate([Ljava/net/InetAddress;)[Ljava/net/InetAddress;

    move-result-object p0

    return-object p0

    .line 560
    :cond_4
    invoke-static {p0}, Lcom/supertws/dubokutv/DubokuCompat;->queryHttpDns(Ljava/lang/String;)[Ljava/net/InetAddress;

    move-result-object v2

    .line 561
    if-eqz v2, :cond_5

    array-length v3, v2

    if-lez v3, :cond_5

    .line 562
    invoke-static {p0, v2}, Lcom/supertws/dubokutv/DubokuCompat;->putCachedAddresses(Ljava/lang/String;[Ljava/net/InetAddress;)V

    .line 563
    invoke-static {v2}, Lcom/supertws/dubokutv/DubokuCompat;->rotate([Ljava/net/InetAddress;)[Ljava/net/InetAddress;

    move-result-object p0

    return-object p0

    .line 567
    :cond_5
    if-eqz v0, :cond_6

    .line 568
    sget-object v0, Lcom/supertws/dubokutv/DubokuCompat;->DEFAULT_CF_IPS:[[B

    invoke-static {p0, v0}, Lcom/supertws/dubokutv/DubokuCompat;->getSeedAddresses(Ljava/lang/String;[[B)[Ljava/net/InetAddress;

    move-result-object p0

    invoke-static {p0}, Lcom/supertws/dubokutv/DubokuCompat;->rotate([Ljava/net/InetAddress;)[Ljava/net/InetAddress;

    move-result-object p0

    return-object p0

    .line 570
    :cond_6
    if-eqz v1, :cond_7

    .line 571
    sget-object v0, Lcom/supertws/dubokutv/DubokuCompat;->DEFAULT_TMDB_IPS:[[B

    invoke-static {p0, v0}, Lcom/supertws/dubokutv/DubokuCompat;->getSeedAddresses(Ljava/lang/String;[[B)[Ljava/net/InetAddress;

    move-result-object p0

    invoke-static {p0}, Lcom/supertws/dubokutv/DubokuCompat;->rotate([Ljava/net/InetAddress;)[Ljava/net/InetAddress;

    move-result-object p0

    return-object p0

    .line 577
    :cond_7
    :try_start_0
    invoke-static {p0}, Ljava/net/InetAddress;->getAllByName(Ljava/lang/String;)[Ljava/net/InetAddress;

    move-result-object v2

    .line 578
    if-eqz v2, :cond_8

    array-length v3, v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-lez v3, :cond_8

    .line 579
    return-object v2

    .line 581
    :catchall_0
    move-exception v2

    :cond_8
    nop

    .line 583
    if-eqz v0, :cond_9

    .line 584
    sget-object v0, Lcom/supertws/dubokutv/DubokuCompat;->DEFAULT_CF_IPS:[[B

    invoke-static {p0, v0}, Lcom/supertws/dubokutv/DubokuCompat;->getSeedAddresses(Ljava/lang/String;[[B)[Ljava/net/InetAddress;

    move-result-object p0

    invoke-static {p0}, Lcom/supertws/dubokutv/DubokuCompat;->rotate([Ljava/net/InetAddress;)[Ljava/net/InetAddress;

    move-result-object p0

    return-object p0

    .line 586
    :cond_9
    if-eqz v1, :cond_a

    .line 587
    sget-object v0, Lcom/supertws/dubokutv/DubokuCompat;->DEFAULT_TMDB_IPS:[[B

    invoke-static {p0, v0}, Lcom/supertws/dubokutv/DubokuCompat;->getSeedAddresses(Ljava/lang/String;[[B)[Ljava/net/InetAddress;

    move-result-object p0

    invoke-static {p0}, Lcom/supertws/dubokutv/DubokuCompat;->rotate([Ljava/net/InetAddress;)[Ljava/net/InetAddress;

    move-result-object p0

    return-object p0

    .line 589
    :cond_a
    new-instance v0, Ljava/net/UnknownHostException;

    invoke-direct {v0, p0}, Ljava/net/UnknownHostException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 543
    :cond_b
    new-instance p0, Ljava/net/UnknownHostException;

    const-string v0, "Empty host"

    invoke-direct {p0, v0}, Ljava/net/UnknownHostException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private static resolveRedirectUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 8

    .line 359
    const/4 v0, 0x0

    if-eqz p0, :cond_a

    if-nez p1, :cond_0

    goto/16 :goto_3

    .line 360
    :cond_0
    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p1

    .line 361
    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_1

    return-object v0

    .line 362
    :cond_1
    const/4 v1, 0x0

    const/4 v2, 0x0

    :goto_0
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v3

    const-string v4, "https"

    const-string v5, "http"

    if-ge v2, v3, :cond_6

    .line 363
    invoke-virtual {p1, v2}, Ljava/lang/String;->charAt(I)C

    move-result v3

    .line 364
    const/16 v6, 0x2f

    if-eq v3, v6, :cond_6

    const/16 v7, 0x3f

    if-eq v3, v7, :cond_6

    const/16 v7, 0x23

    if-ne v3, v7, :cond_2

    goto :goto_1

    .line 365
    :cond_2
    const/16 v7, 0x3a

    if-ne v3, v7, :cond_5

    .line 366
    invoke-virtual {p1, v1, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v1

    .line 367
    invoke-virtual {v5, v1}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v3

    if-nez v3, :cond_3

    invoke-virtual {v4, v1}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_4

    .line 368
    :cond_3
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v1

    add-int/lit8 v3, v2, 0x2

    if-le v1, v3, :cond_4

    add-int/lit8 v2, v2, 0x1

    invoke-virtual {p1, v2}, Ljava/lang/String;->charAt(I)C

    move-result v1

    if-ne v1, v6, :cond_4

    invoke-virtual {p1, v3}, Ljava/lang/String;->charAt(I)C

    move-result v1

    if-eq v1, v6, :cond_6

    .line 369
    :cond_4
    return-object v0

    .line 362
    :cond_5
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 375
    :cond_6
    :goto_1
    :try_start_0
    new-instance v1, Ljava/net/URL;

    new-instance v2, Ljava/net/URL;

    invoke-direct {v2, p0}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    invoke-direct {v1, v2, p1}, Ljava/net/URL;-><init>(Ljava/net/URL;Ljava/lang/String;)V

    .line 376
    invoke-virtual {v1}, Ljava/net/URL;->getProtocol()Ljava/lang/String;

    move-result-object p0

    .line 377
    invoke-virtual {v1}, Ljava/net/URL;->getHost()Ljava/lang/String;

    move-result-object p1

    .line 378
    invoke-virtual {v5, p0}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v2

    if-nez v2, :cond_7

    invoke-virtual {v4, p0}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result p0

    if-eqz p0, :cond_9

    :cond_7
    if-eqz p1, :cond_9

    .line 379
    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result p0

    if-eqz p0, :cond_8

    goto :goto_2

    .line 382
    :cond_8
    invoke-virtual {v1}, Ljava/net/URL;->toString()Ljava/lang/String;

    move-result-object p0
    :try_end_0
    .catch Ljava/net/MalformedURLException; {:try_start_0 .. :try_end_0} :catch_0

    return-object p0

    .line 380
    :cond_9
    :goto_2
    return-object v0

    .line 383
    :catch_0
    move-exception p0

    .line 384
    return-object v0

    .line 359
    :cond_a
    :goto_3
    return-object v0
.end method

.method public static rewriteChinaImageUrl(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    .line 306
    if-eqz p0, :cond_0

    invoke-static {}, Lcom/supertws/dubokutv/DubokuCompat;->isChinaEnvironment()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 307
    invoke-static {p0}, Lcom/supertws/dubokutv/DubokuCompat;->extractHost(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 308
    if-eqz v0, :cond_0

    .line 309
    const-string v1, "cleanyourtv-img-proxy.netlify.app"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_0

    .line 310
    const-string v1, "wsrv.nl"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_0

    const-string v1, ".wsrv.nl"

    invoke-virtual {v0, v1}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_0

    .line 311
    const-string v1, "weserv.nl"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_0

    const-string v1, ".weserv.nl"

    invoke-virtual {v0, v1}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_0

    .line 312
    invoke-static {v0}, Lcom/supertws/dubokutv/DubokuCompat;->isProxyHost(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 314
    :try_start_0
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "https://cleanyourtv-img-proxy.netlify.app/img?url="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, "UTF-8"

    .line 315
    invoke-static {p0, v1}, Ljava/net/URLEncoder;->encode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 314
    return-object p0

    .line 316
    :catchall_0
    move-exception v0

    .line 317
    return-object p0

    .line 321
    :cond_0
    return-object p0
.end method

.method private static rotate([Ljava/net/InetAddress;)[Ljava/net/InetAddress;
    .locals 5

    .line 705
    if-eqz p0, :cond_2

    array-length v0, p0

    const/4 v1, 0x1

    if-gt v0, v1, :cond_0

    goto :goto_1

    .line 706
    :cond_0
    sget v0, Lcom/supertws/dubokutv/DubokuCompat;->sDnsCounter:I

    add-int/lit8 v1, v0, 0x1

    sput v1, Lcom/supertws/dubokutv/DubokuCompat;->sDnsCounter:I

    const v1, 0x7fffffff

    and-int/2addr v0, v1

    array-length v1, p0

    rem-int/2addr v0, v1

    .line 707
    array-length v1, p0

    new-array v1, v1, [Ljava/net/InetAddress;

    .line 708
    const/4 v2, 0x0

    :goto_0
    array-length v3, p0

    if-ge v2, v3, :cond_1

    .line 709
    add-int v3, v2, v0

    array-length v4, p0

    rem-int/2addr v3, v4

    aget-object v3, p0, v3

    aput-object v3, v1, v2

    .line 708
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 711
    :cond_1
    return-object v1

    .line 705
    :cond_2
    :goto_1
    return-object p0
.end method

.method private static savePropsLocked()V
    .locals 5

    .line 87
    sget-object v0, Lcom/supertws/dubokutv/DubokuCompat;->sCacheFile:Ljava/io/File;

    if-nez v0, :cond_0

    return-void

    .line 88
    :cond_0
    nop

    .line 90
    const/4 v0, 0x0

    :try_start_0
    new-instance v1, Ljava/io/FileOutputStream;

    sget-object v2, Lcom/supertws/dubokutv/DubokuCompat;->sCacheFile:Ljava/io/File;

    invoke-direct {v1, v2}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 91
    :try_start_1
    sget-object v0, Lcom/supertws/dubokutv/DubokuCompat;->sCacheProps:Ljava/util/Properties;

    const-string v2, "Duboku Network Cache"

    invoke-virtual {v0, v1, v2}, Ljava/util/Properties;->store(Ljava/io/OutputStream;Ljava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 95
    nop

    .line 96
    :try_start_2
    invoke-virtual {v1}, Ljava/io/FileOutputStream;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    goto :goto_1

    :catchall_0
    move-exception v0

    goto :goto_1

    .line 92
    :catchall_1
    move-exception v0

    goto :goto_0

    :catchall_2
    move-exception v1

    move-object v4, v1

    move-object v1, v0

    move-object v0, v4

    .line 93
    :goto_0
    :try_start_3
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "saveProps failed: "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lcom/supertws/dubokutv/DubokuCompat;->logWarn(Ljava/lang/String;)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_3

    .line 95
    if-eqz v1, :cond_1

    .line 96
    :try_start_4
    invoke-virtual {v1}, Ljava/io/FileOutputStream;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    .line 99
    :cond_1
    :goto_1
    return-void

    .line 95
    :catchall_3
    move-exception v0

    if-eqz v1, :cond_2

    .line 96
    :try_start_5
    invoke-virtual {v1}, Ljava/io/FileOutputStream;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_4

    goto :goto_2

    :catchall_4
    move-exception v1

    .line 98
    :cond_2
    :goto_2
    throw v0
.end method

.method public static writeAudioTrack(Landroid/media/AudioTrack;Ljava/nio/ByteBuffer;II)I
    .locals 2

    .line 289
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x17

    if-ge v0, v1, :cond_0

    .line 290
    const/4 p3, 0x0

    .line 292
    :cond_0
    invoke-virtual {p0, p1, p2, p3}, Landroid/media/AudioTrack;->write(Ljava/nio/ByteBuffer;II)I

    move-result p0

    return p0
.end method
