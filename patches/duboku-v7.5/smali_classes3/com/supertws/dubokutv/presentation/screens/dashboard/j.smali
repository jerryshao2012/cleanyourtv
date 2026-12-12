.class public final synthetic Lcom/supertws/dubokutv/presentation/screens/dashboard/j;
.super Ljava/lang/Object;
.source "r8-map-id-8ba8015df6390efac2340e8bc72cbaa0af05ae8dc58e92835996b10ae6d6a13d"

# interfaces
.implements Lrb/k;


# instance fields
.field public final synthetic a:I

.field public final synthetic b:Lrb/n;

.field public final synthetic c:Landroid/content/Context;

.field public final synthetic d:Landroid/content/res/Resources;


# direct methods
.method public synthetic constructor <init>(Lrb/n;Landroid/content/Context;Landroid/content/res/Resources;I)V
    .locals 0

    .line 1
    iput p4, p0, Lcom/supertws/dubokutv/presentation/screens/dashboard/j;->a:I

    .line 2
    .line 3
    iput-object p1, p0, Lcom/supertws/dubokutv/presentation/screens/dashboard/j;->b:Lrb/n;

    .line 4
    .line 5
    iput-object p2, p0, Lcom/supertws/dubokutv/presentation/screens/dashboard/j;->c:Landroid/content/Context;

    .line 6
    .line 7
    iput-object p3, p0, Lcom/supertws/dubokutv/presentation/screens/dashboard/j;->d:Landroid/content/res/Resources;

    .line 8
    .line 9
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 10
    .line 11
    .line 12
    return-void
.end method


# virtual methods
.method public final invoke(Ljava/lang/Object;)Ljava/lang/Object;
    .locals 5

    .line 1
    iget v0, p0, Lcom/supertws/dubokutv/presentation/screens/dashboard/j;->a:I

    .line 2
    .line 3
    check-cast p1, Lqa/t;

    .line 4
    .line 5
    packed-switch v0, :pswitch_data_0

    .line 6
    .line 7
    .line 8
    const-string v0, "movieRecord"

    .line 9
    .line 10
    invoke-static {p1, v0}, Lkotlin/jvm/internal/g;->e(Ljava/lang/Object;Ljava/lang/String;)V

    .line 11
    .line 12
    .line 13
    iget-object v0, p1, Lqa/t;->a:Ljava/lang/String;

    .line 14
    .line 15
    iget v1, p1, Lqa/t;->e:F

    .line 16
    .line 17
    float-to-double v1, v1

    .line 18
    const-wide v3, 0x3fefae147ae147aeL    # 0.99

    .line 19
    .line 20
    .line 21
    .line 22
    .line 23
    cmpl-double v1, v1, v3

    .line 24
    .line 25
    iget-object v2, p0, Lcom/supertws/dubokutv/presentation/screens/dashboard/j;->b:Lrb/n;

    .line 26
    .line 27
    if-ltz v1, :cond_0

    .line 28
    .line 29
    const-wide/16 v3, 0x0

    .line 30
    .line 31
    invoke-static {v3, v4}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    .line 32
    .line 33
    .line 34
    move-result-object p1

    .line 35
    invoke-interface {v2, v0, p1}, Lrb/n;->invoke(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 36
    .line 37
    .line 38
    const-string p1, "\u81ea\u52a8\u64ad\u653e\u4e0b\u4e00\u96c6"

    .line 47
    const/4 v0, 0x0

    .line 48
    iget-object v1, p0, Lcom/supertws/dubokutv/presentation/screens/dashboard/j;->c:Landroid/content/Context;

    .line 49
    .line 50
    invoke-static {v1, p1, v0}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    .line 51
    .line 52
    .line 53
    move-result-object p1

    .line 54
    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    .line 55
    .line 56
    .line 57
    goto :goto_0

    .line 58
    :cond_0
    iget-wide v3, p1, Lqa/t;->g:J

    .line 59
    .line 60
    invoke-static {v3, v4}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    .line 61
    .line 62
    .line 63
    move-result-object p1

    .line 64
    invoke-interface {v2, v0, p1}, Lrb/n;->invoke(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 65
    .line 66
    .line 67
    :goto_0
    sget-object p1, Lkotlin/w;->a:Lkotlin/w;

    .line 68
    .line 69
    return-object p1

    .line 70
    :pswitch_0
    const-string v0, "movieRecord"

    .line 71
    .line 72
    invoke-static {p1, v0}, Lkotlin/jvm/internal/g;->e(Ljava/lang/Object;Ljava/lang/String;)V

    .line 73
    .line 74
    .line 75
    iget-object v0, p1, Lqa/t;->a:Ljava/lang/String;

    .line 76
    .line 77
    iget v1, p1, Lqa/t;->e:F

    .line 78
    .line 79
    float-to-double v1, v1

    .line 80
    const-wide v3, 0x3fefae147ae147aeL    # 0.99

    .line 81
    .line 82
    .line 83
    .line 84
    .line 85
    cmpl-double v1, v1, v3

    .line 86
    .line 87
    iget-object v2, p0, Lcom/supertws/dubokutv/presentation/screens/dashboard/j;->b:Lrb/n;

    .line 88
    .line 89
    if-ltz v1, :cond_1

    .line 90
    .line 91
    const-wide/16 v3, 0x0

    .line 92
    .line 93
    invoke-static {v3, v4}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    .line 94
    .line 95
    .line 96
    move-result-object p1

    .line 97
    invoke-interface {v2, v0, p1}, Lrb/n;->invoke(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 98
    .line 99
    .line 100
    const-string p1, "\u81ea\u52a8\u64ad\u653e\u4e0b\u4e00\u96c6"

    .line 109
    const/4 v0, 0x0

    .line 110
    iget-object v1, p0, Lcom/supertws/dubokutv/presentation/screens/dashboard/j;->c:Landroid/content/Context;

    .line 111
    .line 112
    invoke-static {v1, p1, v0}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    .line 113
    .line 114
    .line 115
    move-result-object p1

    .line 116
    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    .line 117
    .line 118
    .line 119
    goto :goto_1

    .line 120
    :cond_1
    iget-wide v3, p1, Lqa/t;->g:J

    .line 121
    .line 122
    invoke-static {v3, v4}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    .line 123
    .line 124
    .line 125
    move-result-object p1

    .line 126
    invoke-interface {v2, v0, p1}, Lrb/n;->invoke(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 127
    .line 128
    .line 129
    :goto_1
    sget-object p1, Lkotlin/w;->a:Lkotlin/w;

    .line 130
    .line 131
    return-object p1

    .line 132
    :pswitch_1
    const-string v0, "movieRecord"

    .line 133
    .line 134
    invoke-static {p1, v0}, Lkotlin/jvm/internal/g;->e(Ljava/lang/Object;Ljava/lang/String;)V

    .line 135
    .line 136
    .line 137
    iget-object v0, p1, Lqa/t;->a:Ljava/lang/String;

    .line 138
    .line 139
    iget v1, p1, Lqa/t;->e:F

    .line 140
    .line 141
    float-to-double v1, v1

    .line 142
    const-wide v3, 0x3fefae147ae147aeL    # 0.99

    .line 143
    .line 144
    .line 145
    .line 146
    .line 147
    cmpl-double v1, v1, v3

    .line 148
    .line 149
    iget-object v2, p0, Lcom/supertws/dubokutv/presentation/screens/dashboard/j;->b:Lrb/n;

    .line 150
    .line 151
    if-ltz v1, :cond_2

    .line 152
    .line 153
    const-wide/16 v3, 0x0

    .line 154
    .line 155
    invoke-static {v3, v4}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    .line 156
    .line 157
    .line 158
    move-result-object p1

    .line 159
    invoke-interface {v2, v0, p1}, Lrb/n;->invoke(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 160
    .line 161
    .line 162
    const-string p1, "\u81ea\u52a8\u64ad\u653e\u4e0b\u4e00\u96c6"

    .line 171
    const/4 v0, 0x0

    .line 172
    iget-object v1, p0, Lcom/supertws/dubokutv/presentation/screens/dashboard/j;->c:Landroid/content/Context;

    .line 173
    .line 174
    invoke-static {v1, p1, v0}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    .line 175
    .line 176
    .line 177
    move-result-object p1

    .line 178
    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    .line 179
    .line 180
    .line 181
    goto :goto_2

    .line 182
    :cond_2
    iget-wide v3, p1, Lqa/t;->g:J

    .line 183
    .line 184
    invoke-static {v3, v4}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    .line 185
    .line 186
    .line 187
    move-result-object p1

    .line 188
    invoke-interface {v2, v0, p1}, Lrb/n;->invoke(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 189
    .line 190
    .line 191
    :goto_2
    sget-object p1, Lkotlin/w;->a:Lkotlin/w;

    .line 192
    .line 193
    return-object p1

    .line 194
    nop

    .line 195
    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method
