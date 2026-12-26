.class public final Landroidx/compose/animation/c;
.super Ljava/lang/Object;
.source "r8-map-id-8ba8015df6390efac2340e8bc72cbaa0af05ae8dc58e92835996b10ae6d6a13d"

# interfaces
.implements Landroidx/compose/runtime/h0;


# instance fields
.field public final synthetic a:I

.field public final synthetic b:Ljava/lang/Object;

.field public final synthetic c:Ljava/lang/Object;

.field public final synthetic d:Ljava/lang/Object;


# direct methods
.method public constructor <init>(Landroidx/compose/runtime/snapshots/SnapshotStateList;Landroidx/navigation/compose/o;Lk5/i;)V
    .locals 1

    const/4 v0, 0x2

    iput v0, p0, Landroidx/compose/animation/c;->a:I

    .line 2
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 3
    iput-object p2, p0, Landroidx/compose/animation/c;->c:Ljava/lang/Object;

    iput-object p3, p0, Landroidx/compose/animation/c;->d:Ljava/lang/Object;

    iput-object p1, p0, Landroidx/compose/animation/c;->b:Ljava/lang/Object;

    return-void
.end method

.method public synthetic constructor <init>(Ljava/lang/Object;ILjava/lang/Object;Ljava/lang/Object;)V
    .locals 0

    .line 1
    iput p2, p0, Landroidx/compose/animation/c;->a:I

    iput-object p1, p0, Landroidx/compose/animation/c;->b:Ljava/lang/Object;

    iput-object p3, p0, Landroidx/compose/animation/c;->c:Ljava/lang/Object;

    iput-object p4, p0, Landroidx/compose/animation/c;->d:Ljava/lang/Object;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public final a()V
    .locals 4

    .line 1
    iget v0, p0, Landroidx/compose/animation/c;->a:I

    .line 2
    .line 3
    packed-switch v0, :pswitch_data_0

    .line 4
    .line 5
    .line 6
    iget-object v0, p0, Landroidx/compose/animation/c;->b:Ljava/lang/Object;

    .line 7
    .line 8
    check-cast v0, Ls0/c;

    .line 9
    .line 10
    iget-object v1, v0, Ls0/c;->b:Landroidx/collection/r0;

    .line 11
    .line 12
    iget-object v2, p0, Landroidx/compose/animation/c;->c:Ljava/lang/Object;

    .line 13
    .line 14
    invoke-virtual {v1, v2}, Landroidx/collection/r0;->k(Ljava/lang/Object;)Ljava/lang/Object;

    .line 15
    .line 16
    .line 17
    move-result-object v1

    .line 18
    iget-object v3, p0, Landroidx/compose/animation/c;->d:Ljava/lang/Object;

    .line 19
    .line 20
    check-cast v3, Ls0/h;

    .line 21
    .line 22
    if-ne v1, v3, :cond_1

    .line 23
    .line 24
    iget-object v0, v0, Ls0/c;->a:Ljava/util/Map;

    .line 25
    .line 26
    invoke-virtual {v3}, Ls0/h;->c()Ljava/util/Map;

    .line 27
    .line 28
    .line 29
    move-result-object v1

    .line 30
    invoke-interface {v1}, Ljava/util/Map;->isEmpty()Z

    .line 31
    .line 32
    .line 33
    move-result v3

    .line 34
    if-eqz v3, :cond_0

    .line 35
    .line 36
    invoke-interface {v0, v2}, Ljava/util/Map;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 37
    .line 38
    .line 39
    goto :goto_0

    .line 40
    :cond_0
    invoke-interface {v0, v2, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 41
    .line 42
    .line 43
    :cond_1
    :goto_0
    return-void

    .line 44
    :pswitch_0
    iget-object v0, p0, Landroidx/compose/animation/c;->b:Ljava/lang/Object;

    .line 45
    .line 46
    check-cast v0, Landroidx/media3/exoplayer/ExoPlayer;

    .line 47
    invoke-static {v0}, Lcom/supertws/dubokutv/LanSyncManager;->unregisterActivePlayer(Ljava/lang/Object;)V

    .line 48
    iget-object v1, p0, Landroidx/compose/animation/c;->c:Ljava/lang/Object;

    .line 49
    .line 50
    check-cast v1, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/n0;

    .line 51
    .line 52
    check-cast v0, Landroidx/media3/exoplayer/h0;

    .line 53
    .line 54
    invoke-virtual {v0, v1}, Landroidx/media3/exoplayer/h0;->f0(Landroidx/media3/common/p0;)V

    .line 55
    .line 56
    .line 57
    iget-object v0, p0, Landroidx/compose/animation/c;->d:Ljava/lang/Object;

    .line 58
    .line 59
    check-cast v0, Landroid/app/Activity;

    .line 60
    .line 61
    invoke-virtual {v0}, Landroid/app/Activity;->getWindow()Landroid/view/Window;

    .line 62
    .line 63
    .line 64
    move-result-object v0

    .line 65
    const/16 v1, 0x80

    .line 66
    .line 67
    invoke-virtual {v0, v1}, Landroid/view/Window;->clearFlags(I)V

    .line 68
    .line 69
    .line 70
    return-void

    .line 71
    :pswitch_1
    iget-object v0, p0, Landroidx/compose/animation/c;->c:Ljava/lang/Object;

    .line 72
    .line 73
    check-cast v0, Landroidx/navigation/compose/o;

    .line 74
    .line 75
    iget-object v1, p0, Landroidx/compose/animation/c;->d:Ljava/lang/Object;

    .line 76
    .line 77
    check-cast v1, Lk5/i;

    .line 78
    .line 79
    invoke-virtual {v0}, Lk5/m0;->b()Lk5/l;

    .line 80
    .line 81
    .line 82
    move-result-object v0

    .line 83
    invoke-virtual {v0, v1}, Lk5/l;->c(Lk5/i;)V

    .line 84
    .line 85
    .line 86
    iget-object v0, p0, Landroidx/compose/animation/c;->b:Ljava/lang/Object;

    .line 87
    .line 88
    check-cast v0, Landroidx/compose/runtime/snapshots/SnapshotStateList;

    .line 89
    .line 90
    invoke-virtual {v0, v1}, Landroidx/compose/runtime/snapshots/SnapshotStateList;->remove(Ljava/lang/Object;)Z

    .line 91
    .line 92
    .line 93
    return-void

    .line 94
    :pswitch_2
    iget-object v0, p0, Landroidx/compose/animation/c;->b:Ljava/lang/Object;

    .line 95
    .line 96
    check-cast v0, Landroidx/lifecycle/g0;

    .line 97
    .line 98
    invoke-interface {v0}, Landroidx/lifecycle/g0;->getLifecycle()Landroidx/lifecycle/v;

    .line 99
    .line 100
    .line 101
    move-result-object v0

    .line 102
    iget-object v1, p0, Landroidx/compose/animation/c;->c:Ljava/lang/Object;

    .line 103
    .line 104
    check-cast v1, Landroidx/lifecycle/compose/c;

    .line 105
    .line 106
    invoke-virtual {v0, v1}, Landroidx/lifecycle/v;->c(Landroidx/lifecycle/f0;)V

    .line 107
    .line 108
    .line 109
    iget-object v0, p0, Landroidx/compose/animation/c;->d:Ljava/lang/Object;

    .line 110
    .line 111
    check-cast v0, Lkotlin/jvm/internal/Ref$ObjectRef;

    .line 112
    .line 113
    iget-object v0, v0, Lkotlin/jvm/internal/Ref$ObjectRef;->element:Ljava/lang/Object;

    .line 114
    .line 115
    check-cast v0, Landroidx/activity/compose/f;

    .line 116
    .line 117
    if-eqz v0, :cond_2

    .line 118
    .line 119
    invoke-virtual {v0}, Landroidx/activity/compose/f;->a()V

    .line 120
    .line 121
    .line 122
    :cond_2
    return-void

    .line 123
    :pswitch_3
    iget-object v0, p0, Landroidx/compose/animation/c;->b:Ljava/lang/Object;

    .line 124
    .line 125
    check-cast v0, Landroidx/compose/runtime/snapshots/SnapshotStateList;

    .line 126
    .line 127
    iget-object v1, p0, Landroidx/compose/animation/c;->c:Ljava/lang/Object;

    .line 128
    .line 129
    invoke-virtual {v0, v1}, Landroidx/compose/runtime/snapshots/SnapshotStateList;->remove(Ljava/lang/Object;)Z

    .line 130
    .line 131
    .line 132
    iget-object v0, p0, Landroidx/compose/animation/c;->d:Ljava/lang/Object;

    .line 133
    .line 134
    check-cast v0, Landroidx/compose/animation/l;

    .line 135
    .line 136
    iget-object v0, v0, Landroidx/compose/animation/l;->d:Landroidx/collection/r0;

    .line 137
    .line 138
    invoke-virtual {v0, v1}, Landroidx/collection/r0;->k(Ljava/lang/Object;)Ljava/lang/Object;

    .line 139
    .line 140
    .line 141
    return-void

    .line 142
    nop

    .line 143
    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_3
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method
