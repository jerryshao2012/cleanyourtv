.class public final Landroidx/work/impl/constraints/d;
.super Landroid/net/ConnectivityManager$NetworkCallback;
.source "r8-map-id-8ba8015df6390efac2340e8bc72cbaa0af05ae8dc58e92835996b10ae6d6a13d"


# static fields
.field public static final synthetic c:I


# instance fields
.field public final synthetic a:I

.field public final b:Ljava/lang/Object;


# direct methods
.method public constructor <init>(Landroidx/work/impl/constraints/e;)V
    .locals 1

    const/4 v0, 0x0

    iput v0, p0, Landroidx/work/impl/constraints/d;->a:I

    .line 2
    invoke-direct {p0}, Landroid/net/ConnectivityManager$NetworkCallback;-><init>()V

    .line 3
    iput-object p1, p0, Landroidx/work/impl/constraints/d;->b:Ljava/lang/Object;

    return-void
.end method

.method public synthetic constructor <init>(Ljava/lang/Object;I)V
    .locals 0

    .line 1
    iput p2, p0, Landroidx/work/impl/constraints/d;->a:I

    iput-object p1, p0, Landroidx/work/impl/constraints/d;->b:Ljava/lang/Object;

    invoke-direct {p0}, Landroid/net/ConnectivityManager$NetworkCallback;-><init>()V

    return-void
.end method


# virtual methods
.method public onAvailable(Landroid/net/Network;)V
    .locals 2

    .line 1
    iget v0, p0, Landroidx/work/impl/constraints/d;->a:I

    .line 2
    .line 3
    packed-switch v0, :pswitch_data_0

    .line 4
    .line 5
    .line 6
    invoke-super {p0, p1}, Landroid/net/ConnectivityManager$NetworkCallback;->onAvailable(Landroid/net/Network;)V

    .line 7
    .line 8
    .line 9
    return-void

    .line 10
    :pswitch_0
    iget-object v0, p0, Landroidx/work/impl/constraints/d;->b:Ljava/lang/Object;

    .line 11
    .line 12
    check-cast v0, Lj5/h;

    .line 13
    .line 14
    const/4 v1, 0x1

    .line 15
    invoke-static {v0, p1, v1}, Lj5/h;->c(Lj5/h;Landroid/net/Network;Z)V

    .line 16
    .line 17
    .line 18
    return-void

    .line 19
    :pswitch_data_0
    .packed-switch 0x3
        :pswitch_0
    .end packed-switch
.end method

.method public onBlockedStatusChanged(Landroid/net/Network;Z)V
    .locals 7

    .line 1
    iget v0, p0, Landroidx/work/impl/constraints/d;->a:I

    .line 2
    .line 3
    packed-switch v0, :pswitch_data_0

    .line 4
    .line 5
    .line 6
    invoke-super {p0, p1, p2}, Landroid/net/ConnectivityManager$NetworkCallback;->onBlockedStatusChanged(Landroid/net/Network;Z)V

    .line 7
    .line 8
    .line 9
    return-void

    .line 10
    :pswitch_0
    const-string v0, "network"

    .line 11
    .line 12
    invoke-static {p1, v0}, Lkotlin/jvm/internal/g;->e(Ljava/lang/Object;Ljava/lang/String;)V

    .line 13
    .line 14
    .line 15
    iget-object v0, p0, Landroidx/work/impl/constraints/d;->b:Ljava/lang/Object;

    .line 16
    .line 17
    check-cast v0, Lo6/i;

    .line 18
    .line 19
    iget-object v0, v0, Lo6/i;->f:Landroid/net/ConnectivityManager;

    .line 20
    .line 21
    invoke-static {v0}, Lcom/supertws/dubokutv/DubokuCompat;->getActiveNetwork(Landroid/net/ConnectivityManager;)Landroid/net/Network;

    .line 22
    .line 23
    .line 24
    move-result-object v0

    .line 25
    invoke-virtual {p1, v0}, Ljava/lang/Object;->equals(Ljava/lang/Object;)Z

    .line 26
    .line 27
    .line 28
    move-result p1

    .line 29
    if-eqz p1, :cond_2

    .line 30
    .line 31
    invoke-static {}, Landroidx/work/v;->e()Landroidx/work/v;

    .line 32
    .line 33
    .line 34
    move-result-object p1

    .line 35
    sget-object v0, Lo6/g;->a:Ljava/lang/String;

    .line 36
    .line 37
    new-instance v1, Ljava/lang/StringBuilder;

    .line 38
    .line 39
    const-string v2, "Network blocked status changed: "

    .line 40
    .line 41
    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 42
    .line 43
    .line 44
    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    .line 45
    .line 46
    .line 47
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    .line 48
    .line 49
    .line 50
    move-result-object v1

    .line 51
    invoke-virtual {p1, v0, v1}, Landroidx/work/v;->a(Ljava/lang/String;Ljava/lang/String;)V

    .line 52
    .line 53
    .line 54
    iget-object p1, p0, Landroidx/work/impl/constraints/d;->b:Ljava/lang/Object;

    .line 55
    .line 56
    check-cast p1, Lo6/i;

    .line 57
    .line 58
    iget-object v0, p1, Lk5/v;->e:Ljava/lang/Object;

    .line 59
    .line 60
    if-nez v0, :cond_0

    .line 61
    .line 62
    invoke-virtual {p1}, Lo6/i;->c()Ljava/lang/Object;

    .line 63
    .line 64
    .line 65
    move-result-object v0

    .line 66
    :cond_0
    check-cast v0, Landroidx/work/impl/constraints/h;

    .line 67
    .line 68
    iget-object p1, p0, Landroidx/work/impl/constraints/d;->b:Ljava/lang/Object;

    .line 69
    .line 70
    check-cast p1, Lo6/i;

    .line 71
    .line 72
    iget-object v1, p1, Lo6/i;->g:Ljava/lang/Object;

    .line 73
    .line 74
    monitor-enter v1

    .line 75
    :try_start_0
    iget-boolean v2, p1, Lo6/i;->h:Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 76
    .line 77
    if-ne v2, p2, :cond_1

    .line 78
    .line 79
    monitor-exit v1

    .line 80
    goto :goto_0

    .line 81
    :cond_1
    :try_start_1
    iput-boolean p2, p1, Lo6/i;->h:Z
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 82
    .line 83
    monitor-exit v1

    .line 84
    iget-object p1, p0, Landroidx/work/impl/constraints/d;->b:Ljava/lang/Object;

    .line 85
    .line 86
    check-cast p1, Lo6/i;

    .line 87
    .line 88
    iget-boolean v2, v0, Landroidx/work/impl/constraints/h;->a:Z

    .line 89
    .line 90
    iget-boolean v3, v0, Landroidx/work/impl/constraints/h;->b:Z

    .line 91
    .line 92
    iget-boolean v4, v0, Landroidx/work/impl/constraints/h;->c:Z

    .line 93
    .line 94
    iget-boolean v5, v0, Landroidx/work/impl/constraints/h;->d:Z

    .line 95
    .line 96
    new-instance v1, Landroidx/work/impl/constraints/h;

    .line 97
    .line 98
    move v6, p2

    .line 99
    invoke-direct/range {v1 .. v6}, Landroidx/work/impl/constraints/h;-><init>(ZZZZZ)V

    .line 100
    .line 101
    .line 102
    invoke-virtual {p1, v1}, Lk5/v;->d(Ljava/lang/Object;)V

    .line 103
    .line 104
    .line 105
    goto :goto_0

    .line 106
    :catchall_0
    move-exception v0

    .line 107
    move-object p1, v0

    .line 108
    monitor-exit v1

    .line 109
    throw p1

    .line 110
    :cond_2
    :goto_0
    return-void

    .line 111
    :pswitch_data_0
    .packed-switch 0x2
        :pswitch_0
    .end packed-switch
.end method

.method public onCapabilitiesChanged(Landroid/net/Network;Landroid/net/NetworkCapabilities;)V
    .locals 3

    .line 1
    iget v0, p0, Landroidx/work/impl/constraints/d;->a:I

    .line 2
    .line 3
    packed-switch v0, :pswitch_data_0

    .line 4
    .line 5
    .line 6
    invoke-super {p0, p1, p2}, Landroid/net/ConnectivityManager$NetworkCallback;->onCapabilitiesChanged(Landroid/net/Network;Landroid/net/NetworkCapabilities;)V

    .line 7
    .line 8
    .line 9
    return-void

    .line 10
    :pswitch_0
    const-string v0, "network"

    .line 11
    .line 12
    invoke-static {p1, v0}, Lkotlin/jvm/internal/g;->e(Ljava/lang/Object;Ljava/lang/String;)V

    .line 13
    .line 14
    .line 15
    const-string p1, "capabilities"

    .line 16
    .line 17
    invoke-static {p2, p1}, Lkotlin/jvm/internal/g;->e(Ljava/lang/Object;Ljava/lang/String;)V

    .line 18
    .line 19
    .line 20
    invoke-static {}, Landroidx/work/v;->e()Landroidx/work/v;

    .line 21
    .line 22
    .line 23
    move-result-object p1

    .line 24
    sget-object v0, Lo6/g;->a:Ljava/lang/String;

    .line 25
    .line 26
    new-instance v1, Ljava/lang/StringBuilder;

    .line 27
    .line 28
    const-string v2, "Network capabilities changed: "

    .line 29
    .line 30
    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 31
    .line 32
    .line 33
    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    .line 34
    .line 35
    .line 36
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    .line 37
    .line 38
    .line 39
    move-result-object p2

    .line 40
    invoke-virtual {p1, v0, p2}, Landroidx/work/v;->a(Ljava/lang/String;Ljava/lang/String;)V

    .line 41
    .line 42
    .line 43
    iget-object p1, p0, Landroidx/work/impl/constraints/d;->b:Ljava/lang/Object;

    .line 44
    .line 45
    check-cast p1, Lo6/i;

    .line 46
    .line 47
    iget-object p2, p1, Lo6/i;->f:Landroid/net/ConnectivityManager;

    .line 48
    .line 49
    iget-boolean v0, p1, Lo6/i;->h:Z

    .line 50
    .line 51
    invoke-static {p2, v0}, Lo6/g;->a(Landroid/net/ConnectivityManager;Z)Landroidx/work/impl/constraints/h;

    .line 52
    .line 53
    .line 54
    move-result-object p2

    .line 55
    invoke-virtual {p1, p2}, Lk5/v;->d(Ljava/lang/Object;)V

    .line 56
    .line 57
    .line 58
    return-void

    .line 59
    :pswitch_1
    const-class v0, Lcom/google/ads/interactivemedia/v3/internal/b9;

    .line 60
    .line 61
    monitor-enter v0

    .line 62
    :try_start_0
    iget-object p1, p0, Landroidx/work/impl/constraints/d;->b:Ljava/lang/Object;

    .line 63
    .line 64
    check-cast p1, Lcom/google/ads/interactivemedia/v3/internal/b9;

    .line 65
    .line 66
    iput-object p2, p1, Lcom/google/ads/interactivemedia/v3/internal/b9;->a:Landroid/net/NetworkCapabilities;

    .line 67
    .line 68
    monitor-exit v0

    .line 69
    return-void

    .line 70
    :catchall_0
    move-exception p1

    .line 71
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 72
    throw p1

    .line 73
    :pswitch_2
    const-string v0, "network"

    .line 74
    .line 75
    invoke-static {p1, v0}, Lkotlin/jvm/internal/g;->e(Ljava/lang/Object;Ljava/lang/String;)V

    .line 76
    .line 77
    .line 78
    const-string p1, "networkCapabilities"

    .line 79
    .line 80
    invoke-static {p2, p1}, Lkotlin/jvm/internal/g;->e(Ljava/lang/Object;Ljava/lang/String;)V

    .line 81
    .line 82
    .line 83
    invoke-static {}, Landroidx/work/v;->e()Landroidx/work/v;

    .line 84
    .line 85
    .line 86
    move-result-object p1

    .line 87
    sget-object p2, Landroidx/work/impl/constraints/m;->a:Ljava/lang/String;

    .line 88
    .line 89
    const-string v0, "NetworkRequestConstraintController onCapabilitiesChanged callback"

    .line 90
    .line 91
    invoke-virtual {p1, p2, v0}, Landroidx/work/v;->a(Ljava/lang/String;Ljava/lang/String;)V

    .line 92
    .line 93
    .line 94
    iget-object p1, p0, Landroidx/work/impl/constraints/d;->b:Ljava/lang/Object;

    .line 95
    .line 96
    check-cast p1, Landroidx/work/impl/constraints/e;

    .line 97
    .line 98
    sget-object p2, Landroidx/work/impl/constraints/a;->a:Landroidx/work/impl/constraints/a;

    .line 99
    .line 100
    invoke-virtual {p1, p2}, Landroidx/work/impl/constraints/e;->invoke(Ljava/lang/Object;)Ljava/lang/Object;

    .line 101
    .line 102
    .line 103
    return-void

    .line 104
    nop

    .line 105
    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method public final onLost(Landroid/net/Network;)V
    .locals 6

    .line 1
    iget v0, p0, Landroidx/work/impl/constraints/d;->a:I

    .line 2
    .line 3
    packed-switch v0, :pswitch_data_0

    .line 4
    .line 5
    .line 6
    iget-object v0, p0, Landroidx/work/impl/constraints/d;->b:Ljava/lang/Object;

    .line 7
    .line 8
    check-cast v0, Lj5/h;

    .line 9
    .line 10
    const/4 v1, 0x0

    .line 11
    invoke-static {v0, p1, v1}, Lj5/h;->c(Lj5/h;Landroid/net/Network;Z)V

    .line 12
    .line 13
    .line 14
    return-void

    .line 15
    :pswitch_0
    const-string v0, "network"

    .line 16
    .line 17
    invoke-static {p1, v0}, Lkotlin/jvm/internal/g;->e(Ljava/lang/Object;Ljava/lang/String;)V

    .line 18
    .line 19
    .line 20
    invoke-static {}, Landroidx/work/v;->e()Landroidx/work/v;

    .line 21
    .line 22
    .line 23
    move-result-object p1

    .line 24
    sget-object v0, Lo6/g;->a:Ljava/lang/String;

    .line 25
    .line 26
    const-string v1, "Network connection lost"

    .line 27
    .line 28
    invoke-virtual {p1, v0, v1}, Landroidx/work/v;->a(Ljava/lang/String;Ljava/lang/String;)V

    .line 29
    .line 30
    .line 31
    iget-object p1, p0, Landroidx/work/impl/constraints/d;->b:Ljava/lang/Object;

    .line 32
    .line 33
    check-cast p1, Lo6/i;

    .line 34
    .line 35
    new-instance v0, Landroidx/work/impl/constraints/h;

    .line 36
    .line 37
    const/4 v4, 0x0

    .line 38
    const/4 v5, 0x0

    .line 39
    const/4 v1, 0x0

    .line 40
    const/4 v2, 0x0

    .line 41
    const/4 v3, 0x0

    .line 42
    invoke-direct/range {v0 .. v5}, Landroidx/work/impl/constraints/h;-><init>(ZZZZZ)V

    .line 43
    .line 44
    .line 45
    invoke-virtual {p1, v0}, Lk5/v;->d(Ljava/lang/Object;)V

    .line 46
    .line 47
    .line 48
    return-void

    .line 49
    :pswitch_1
    const-class v1, Lcom/google/ads/interactivemedia/v3/internal/b9;

    .line 50
    .line 51
    monitor-enter v1

    .line 52
    :try_start_0
    iget-object p1, p0, Landroidx/work/impl/constraints/d;->b:Ljava/lang/Object;

    .line 53
    .line 54
    check-cast p1, Lcom/google/ads/interactivemedia/v3/internal/b9;

    .line 55
    .line 56
    const/4 v0, 0x0

    .line 57
    iput-object v0, p1, Lcom/google/ads/interactivemedia/v3/internal/b9;->a:Landroid/net/NetworkCapabilities;

    .line 58
    .line 59
    monitor-exit v1

    .line 60
    return-void

    .line 61
    :catchall_0
    move-exception v0

    .line 62
    move-object p1, v0

    .line 63
    monitor-exit v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 64
    throw p1

    .line 65
    :pswitch_2
    const-string v0, "network"

    .line 66
    .line 67
    invoke-static {p1, v0}, Lkotlin/jvm/internal/g;->e(Ljava/lang/Object;Ljava/lang/String;)V

    .line 68
    .line 69
    .line 70
    invoke-static {}, Landroidx/work/v;->e()Landroidx/work/v;

    .line 71
    .line 72
    .line 73
    move-result-object p1

    .line 74
    sget-object v0, Landroidx/work/impl/constraints/m;->a:Ljava/lang/String;

    .line 75
    .line 76
    const-string v1, "NetworkRequestConstraintController onLost callback"

    .line 77
    .line 78
    invoke-virtual {p1, v0, v1}, Landroidx/work/v;->a(Ljava/lang/String;Ljava/lang/String;)V

    .line 79
    .line 80
    .line 81
    iget-object p1, p0, Landroidx/work/impl/constraints/d;->b:Ljava/lang/Object;

    .line 82
    .line 83
    check-cast p1, Landroidx/work/impl/constraints/e;

    .line 84
    .line 85
    new-instance v0, Landroidx/work/impl/constraints/b;

    .line 86
    .line 87
    const/4 v1, 0x7

    .line 88
    invoke-direct {v0, v1}, Landroidx/work/impl/constraints/b;-><init>(I)V

    .line 89
    .line 90
    .line 91
    invoke-virtual {p1, v0}, Landroidx/work/impl/constraints/e;->invoke(Ljava/lang/Object;)Ljava/lang/Object;

    .line 92
    .line 93
    .line 94
    return-void

    .line 95
    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method
