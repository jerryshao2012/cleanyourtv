.class final Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;
.super Lkotlin/coroutines/jvm/internal/SuspendLambda;
.source "r8-map-id-8ba8015df6390efac2340e8bc72cbaa0af05ae8dc58e92835996b10ae6d6a13d"

# interfaces
.implements Lrb/n;


# annotations
.annotation system Ldalvik/annotation/Signature;
    value = {
        "Lkotlin/coroutines/jvm/internal/SuspendLambda;",
        "Lrb/n;"
    }
.end annotation

.annotation runtime Llb/c;
    c = "com.supertws.dubokutv.presentation.screens.videoPlayer.TvVideoPlayerKt$TvVideoPlayer$7$1"
    f = "TvVideoPlayer.kt"
    l = {
        0x179,
        0x17b,
        0x18a
    }
    m = "invokeSuspend"
.end annotation


# instance fields
.field final synthetic $activity:Landroid/app/Activity;

.field final synthetic $exoPlayer:Landroidx/media3/exoplayer/ExoPlayer;

.field final synthetic $firstSaveRecordTime$delegate:Landroidx/compose/runtime/a1;

.field final synthetic $hasRemoveDuplicateRecords$delegate:Landroidx/compose/runtime/b1;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Landroidx/compose/runtime/b1;"
        }
    .end annotation
.end field

.field final synthetic $recordMode:Lcom/supertws/dubokutv/data/models/RecordModeSelection;

.field final synthetic $removeDuplicateRecords:Lrb/n;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Lrb/n;"
        }
    .end annotation
.end field

.field final synthetic $saveRecord:Lrb/n;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Lrb/n;"
        }
    .end annotation
.end field

.field final synthetic $videoAddress:Lqa/f0;

.field final synthetic $videoTimer$delegate:Landroidx/compose/runtime/a1;

.field label:I


# direct methods
.method public constructor <init>(Landroidx/media3/exoplayer/ExoPlayer;Lcom/supertws/dubokutv/data/models/RecordModeSelection;Lrb/n;Lqa/f0;Lrb/n;Landroid/app/Activity;Landroidx/compose/runtime/a1;Landroidx/compose/runtime/a1;Landroidx/compose/runtime/b1;Lkotlin/coroutines/c;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Landroidx/media3/exoplayer/ExoPlayer;",
            "Lcom/supertws/dubokutv/data/models/RecordModeSelection;",
            "Lrb/n;",
            "Lqa/f0;",
            "Lrb/n;",
            "Landroid/app/Activity;",
            "Landroidx/compose/runtime/a1;",
            "Landroidx/compose/runtime/a1;",
            "Landroidx/compose/runtime/b1;",
            "Lkotlin/coroutines/c;",
            ")V"
        }
    .end annotation

    .line 1
    iput-object p1, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$exoPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    .line 2
    .line 3
    iput-object p2, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$recordMode:Lcom/supertws/dubokutv/data/models/RecordModeSelection;

    .line 4
    .line 5
    iput-object p3, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$saveRecord:Lrb/n;

    .line 6
    .line 7
    iput-object p4, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$videoAddress:Lqa/f0;

    .line 8
    .line 9
    iput-object p5, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$removeDuplicateRecords:Lrb/n;

    .line 10
    .line 11
    iput-object p6, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$activity:Landroid/app/Activity;

    .line 12
    .line 13
    iput-object p7, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$videoTimer$delegate:Landroidx/compose/runtime/a1;

    .line 14
    .line 15
    iput-object p8, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$firstSaveRecordTime$delegate:Landroidx/compose/runtime/a1;

    .line 16
    .line 17
    iput-object p9, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$hasRemoveDuplicateRecords$delegate:Landroidx/compose/runtime/b1;

    .line 18
    .line 19
    const/4 p1, 0x2

    .line 20
    invoke-direct {p0, p1, p10}, Lkotlin/coroutines/jvm/internal/SuspendLambda;-><init>(ILkotlin/coroutines/c;)V

    .line 21
    .line 22
    .line 23
    return-void
.end method


# virtual methods
.method public final create(Ljava/lang/Object;Lkotlin/coroutines/c;)Lkotlin/coroutines/c;
    .locals 11
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/Object;",
            "Lkotlin/coroutines/c;",
            ")",
            "Lkotlin/coroutines/c;"
        }
    .end annotation

    .line 1
    new-instance v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;

    .line 2
    .line 3
    iget-object v1, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$exoPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    .line 4
    .line 5
    iget-object v2, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$recordMode:Lcom/supertws/dubokutv/data/models/RecordModeSelection;

    .line 6
    .line 7
    iget-object v3, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$saveRecord:Lrb/n;

    .line 8
    .line 9
    iget-object v4, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$videoAddress:Lqa/f0;

    .line 10
    .line 11
    iget-object v5, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$removeDuplicateRecords:Lrb/n;

    .line 12
    .line 13
    iget-object v6, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$activity:Landroid/app/Activity;

    .line 14
    .line 15
    iget-object v7, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$videoTimer$delegate:Landroidx/compose/runtime/a1;

    .line 16
    .line 17
    iget-object v8, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$firstSaveRecordTime$delegate:Landroidx/compose/runtime/a1;

    .line 18
    .line 19
    iget-object v9, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$hasRemoveDuplicateRecords$delegate:Landroidx/compose/runtime/b1;

    .line 20
    .line 21
    move-object v10, p2

    .line 22
    invoke-direct/range {v0 .. v10}, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;-><init>(Landroidx/media3/exoplayer/ExoPlayer;Lcom/supertws/dubokutv/data/models/RecordModeSelection;Lrb/n;Lqa/f0;Lrb/n;Landroid/app/Activity;Landroidx/compose/runtime/a1;Landroidx/compose/runtime/a1;Landroidx/compose/runtime/b1;Lkotlin/coroutines/c;)V

    .line 23
    .line 24
    .line 25
    return-object v0
.end method

.method public bridge synthetic invoke(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;
    .locals 0

    .line 1
    check-cast p1, Lkotlinx/coroutines/x;

    check-cast p2, Lkotlin/coroutines/c;

    invoke-virtual {p0, p1, p2}, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->invoke(Lkotlinx/coroutines/x;Lkotlin/coroutines/c;)Ljava/lang/Object;

    move-result-object p1

    return-object p1
.end method

.method public final invoke(Lkotlinx/coroutines/x;Lkotlin/coroutines/c;)Ljava/lang/Object;
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lkotlinx/coroutines/x;",
            "Lkotlin/coroutines/c;",
            ")",
            "Ljava/lang/Object;"
        }
    .end annotation

    .line 2
    invoke-virtual {p0, p1, p2}, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->create(Ljava/lang/Object;Lkotlin/coroutines/c;)Lkotlin/coroutines/c;

    move-result-object p1

    check-cast p1, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;

    sget-object p2, Lkotlin/w;->a:Lkotlin/w;

    invoke-virtual {p1, p2}, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->invokeSuspend(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    return-object p1
.end method

.method public final invokeSuspend(Ljava/lang/Object;)Ljava/lang/Object;
    .locals 22

    .line 1
    move-object/from16 v0, p0

    .line 2
    .line 3
    sget-object v1, Lkotlin/coroutines/intrinsics/CoroutineSingletons;->COROUTINE_SUSPENDED:Lkotlin/coroutines/intrinsics/CoroutineSingletons;

    .line 4
    .line 5
    iget v2, v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->label:I

    .line 6
    .line 7
    const/4 v3, 0x3

    .line 8
    const/4 v4, 0x2

    .line 9
    const/4 v5, 0x1

    .line 10
    if-eqz v2, :cond_3

    .line 11
    .line 12
    if-eq v2, v5, :cond_2

    .line 13
    .line 14
    if-eq v2, v4, :cond_1

    .line 15
    .line 16
    if-ne v2, v3, :cond_0

    .line 17
    .line 18
    invoke-static/range {p1 .. p1}, Lkotlin/l;->b(Ljava/lang/Object;)V

    .line 19
    .line 20
    .line 21
    goto/16 :goto_4

    .line 22
    .line 23
    :cond_0
    new-instance v1, Ljava/lang/IllegalStateException;

    .line 24
    .line 25
    const-string v2, "call to \'resume\' before \'invoke\' with coroutine"

    .line 26
    .line 27
    invoke-direct {v1, v2}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    .line 28
    .line 29
    .line 30
    throw v1

    .line 31
    :cond_1
    invoke-static/range {p1 .. p1}, Lkotlin/l;->b(Ljava/lang/Object;)V

    .line 32
    .line 33
    .line 34
    goto :goto_2

    .line 35
    :cond_2
    invoke-static/range {p1 .. p1}, Lkotlin/l;->b(Ljava/lang/Object;)V

    .line 36
    .line 37
    .line 38
    goto :goto_1

    .line 39
    :cond_3
    invoke-static/range {p1 .. p1}, Lkotlin/l;->b(Ljava/lang/Object;)V

    .line 40
    .line 41
    .line 42
    :goto_0
    iput v5, v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->label:I

    .line 43
    .line 44
    const-wide/16 v6, 0x1388

    .line 45
    .line 46
    invoke-static {v6, v7, v0}, Lkotlinx/coroutines/z;->l(JLkotlin/coroutines/c;)Ljava/lang/Object;

    .line 47
    .line 48
    .line 49
    move-result-object v2

    .line 50
    if-ne v2, v1, :cond_4

    .line 51
    .line 52
    goto/16 :goto_3

    .line 53
    .line 54
    :cond_4
    :goto_1
    iget-object v2, v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$exoPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    .line 55
    .line 56
    check-cast v2, Landroidx/media3/exoplayer/h0;

    .line 57
    .line 58
    invoke-virtual {v2}, Landroidx/media3/exoplayer/h0;->R()J

    .line 59
    .line 60
    .line 61
    move-result-wide v6

    .line 62
    const-wide/16 v8, 0x0

    .line 63
    .line 64
    cmp-long v2, v6, v8

    .line 65
    .line 66
    if-lez v2, :cond_7

    .line 67
    .line 68
    iget-object v2, v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$recordMode:Lcom/supertws/dubokutv/data/models/RecordModeSelection;

    .line 69
    .line 70
    sget-object v6, Lcom/supertws/dubokutv/data/models/RecordModeSelection;->Never:Lcom/supertws/dubokutv/data/models/RecordModeSelection;

    .line 71
    .line 72
    if-eq v2, v6, :cond_7

    .line 73
    .line 74
    iget-object v2, v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$saveRecord:Lrb/n;

    .line 75
    .line 76
    iget-object v6, v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$videoAddress:Lqa/f0;

    .line 77
    .line 78
    iget-object v8, v6, Lqa/f0;->f:Ljava/lang/String;

    .line 79
    .line 80
    iget-object v9, v6, Lqa/f0;->b:Ljava/lang/String;

    .line 81
    .line 82
    iget-object v10, v6, Lqa/f0;->c:Ljava/lang/String;

    .line 83
    .line 84
    iget-object v6, v6, Lqa/f0;->h:Ljava/lang/String;

    .line 85
    .line 86
    iget-object v7, v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$videoTimer$delegate:Landroidx/compose/runtime/a1;

    .line 87
    .line 88
    check-cast v7, Landroidx/compose/runtime/r2;

    .line 89
    .line 90
    invoke-virtual {v7}, Landroidx/compose/runtime/r2;->h()J

    .line 91
    .line 92
    .line 93
    move-result-wide v11

    .line 94
    iget-object v7, v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$exoPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    .line 95
    .line 96
    check-cast v7, Landroidx/media3/exoplayer/h0;

    .line 97
    .line 98
    invoke-virtual {v7}, Landroidx/media3/exoplayer/h0;->R()J

    .line 99
    .line 100
    .line 101
    move-result-wide v13

    .line 102
    iget-object v7, v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$videoAddress:Lqa/f0;

    .line 103
    .line 104
    iget-object v15, v7, Lqa/f0;->g:Ljava/lang/String;

    .line 105
    .line 106
    iget-object v7, v7, Lqa/f0;->d:Ljava/lang/String;

    .line 107
    .line 108
    iget-object v5, v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$firstSaveRecordTime$delegate:Landroidx/compose/runtime/a1;

    .line 109
    .line 110
    check-cast v5, Landroidx/compose/runtime/r2;

    .line 111
    .line 112
    invoke-virtual {v5}, Landroidx/compose/runtime/r2;->h()J

    .line 113
    .line 114
    .line 115
    move-result-wide v16

    .line 116
    move-object/from16 v20, v15

    .line 117
    .line 118
    move-wide/from16 v15, v16

    .line 119
    .line 120
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->nextPlaybackRevision()J

    .line 121
    .line 122
    .line 123
    move-result-wide v17

    .line 124
    move-object/from16 v21, v7

    .line 125
    .line 126
    new-instance v7, Lpa/c;

    .line 127
    .line 128
    move-object/from16 v19, v6

    .line 129
    .line 130
    invoke-direct/range {v7 .. v21}, Lpa/c;-><init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;JJJJLjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 131
    .line 132
    .line 133
    iput v4, v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->label:I

    .line 134
    .line 135
    invoke-interface {v2, v7, v0}, Lrb/n;->invoke(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 136
    .line 137
    .line 138
    move-result-object v2

    .line 139
    if-ne v2, v1, :cond_5

    .line 140
    .line 141
    goto :goto_3

    .line 142
    :cond_5
    :goto_2
    iget-object v2, v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$hasRemoveDuplicateRecords$delegate:Landroidx/compose/runtime/b1;

    .line 143
    .line 144
    invoke-interface {v2}, Landroidx/compose/runtime/a3;->getValue()Ljava/lang/Object;

    .line 145
    .line 146
    .line 147
    move-result-object v2

    .line 148
    check-cast v2, Ljava/lang/Boolean;

    .line 149
    .line 150
    invoke-virtual {v2}, Ljava/lang/Boolean;->booleanValue()Z

    .line 151
    .line 152
    .line 153
    move-result v2

    .line 154
    if-nez v2, :cond_7

    .line 155
    .line 156
    iget-object v2, v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$recordMode:Lcom/supertws/dubokutv/data/models/RecordModeSelection;

    .line 157
    .line 158
    sget-object v5, Lcom/supertws/dubokutv/data/models/RecordModeSelection;->Latest:Lcom/supertws/dubokutv/data/models/RecordModeSelection;

    .line 159
    .line 160
    if-ne v2, v5, :cond_7

    .line 161
    .line 162
    iget-object v2, v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$removeDuplicateRecords:Lrb/n;

    .line 163
    .line 164
    iget-object v5, v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$videoAddress:Lqa/f0;

    .line 165
    .line 166
    iget-object v5, v5, Lqa/f0;->b:Ljava/lang/String;

    .line 167
    .line 168
    iput v3, v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->label:I

    .line 169
    .line 170
    invoke-interface {v2, v5, v0}, Lrb/n;->invoke(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 171
    .line 172
    .line 173
    move-result-object v2

    .line 174
    if-ne v2, v1, :cond_6

    .line 175
    .line 176
    :goto_3
    return-object v1

    .line 177
    :cond_6
    :goto_4
    iget-object v2, v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$hasRemoveDuplicateRecords$delegate:Landroidx/compose/runtime/b1;

    .line 178
    .line 179
    sget-object v5, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;

    .line 180
    .line 181
    invoke-interface {v2, v5}, Landroidx/compose/runtime/b1;->setValue(Ljava/lang/Object;)V

    .line 182
    .line 183
    .line 184
    :cond_7
    iget-object v2, v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$exoPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    .line 185
    .line 186
    check-cast v2, Landroidx/compose/foundation/layout/s0;

    .line 187
    .line 188
    invoke-virtual {v2}, Landroidx/compose/foundation/layout/s0;->m()Z

    .line 189
    .line 190
    .line 191
    move-result v2

    .line 192
    const/16 v5, 0x80

    .line 193
    .line 194
    if-eqz v2, :cond_8

    .line 195
    .line 196
    iget-object v2, v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$activity:Landroid/app/Activity;

    .line 197
    .line 198
    invoke-virtual {v2}, Landroid/app/Activity;->getWindow()Landroid/view/Window;

    .line 199
    .line 200
    .line 201
    move-result-object v2

    .line 202
    invoke-virtual {v2, v5}, Landroid/view/Window;->addFlags(I)V

    .line 203
    .line 204
    .line 205
    goto :goto_5

    .line 206
    :cond_8
    iget-object v2, v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/TvVideoPlayerKt$TvVideoPlayer$7$1;->$activity:Landroid/app/Activity;

    .line 207
    .line 208
    invoke-virtual {v2}, Landroid/app/Activity;->getWindow()Landroid/view/Window;

    .line 209
    .line 210
    .line 211
    move-result-object v2

    .line 212
    invoke-virtual {v2, v5}, Landroid/view/Window;->clearFlags(I)V

    .line 213
    .line 214
    .line 215
    :goto_5
    const/4 v5, 0x1

    .line 216
    goto/16 :goto_0
.end method
