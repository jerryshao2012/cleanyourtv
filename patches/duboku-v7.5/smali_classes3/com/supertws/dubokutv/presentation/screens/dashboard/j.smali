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
    iget-object v2, p0, Lcom/supertws/dubokutv/presentation/screens/dashboard/j;->b:Lrb/n;

    .line 16
    .line 17
    iget-wide v3, p1, Lqa/t;->g:J

    .line 18
    .line 19
    invoke-static {v3, v4}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    .line 20
    .line 21
    .line 22
    move-result-object p1

    .line 23
    invoke-interface {v2, v0, p1}, Lrb/n;->invoke(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 24
    .line 25
    .line 26
    sget-object p1, Lkotlin/w;->a:Lkotlin/w;

    .line 27
    .line 28
    return-object p1

    .line 29
    :pswitch_0
    const-string v0, "movieRecord"

    .line 30
    .line 31
    invoke-static {p1, v0}, Lkotlin/jvm/internal/g;->e(Ljava/lang/Object;Ljava/lang/String;)V

    .line 32
    .line 33
    .line 34
    iget-object v0, p1, Lqa/t;->a:Ljava/lang/String;

    .line 35
    .line 36
    iget-object v2, p0, Lcom/supertws/dubokutv/presentation/screens/dashboard/j;->b:Lrb/n;

    .line 37
    .line 38
    iget-wide v3, p1, Lqa/t;->g:J

    .line 39
    .line 40
    invoke-static {v3, v4}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    .line 41
    .line 42
    .line 43
    move-result-object p1

    .line 44
    invoke-interface {v2, v0, p1}, Lrb/n;->invoke(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 45
    .line 46
    .line 47
    sget-object p1, Lkotlin/w;->a:Lkotlin/w;

    .line 48
    .line 49
    return-object p1

    .line 50
    :pswitch_1
    const-string v0, "movieRecord"

    .line 51
    .line 52
    invoke-static {p1, v0}, Lkotlin/jvm/internal/g;->e(Ljava/lang/Object;Ljava/lang/String;)V

    .line 53
    .line 54
    .line 55
    iget-object v0, p1, Lqa/t;->a:Ljava/lang/String;

    .line 56
    .line 57
    iget-object v2, p0, Lcom/supertws/dubokutv/presentation/screens/dashboard/j;->b:Lrb/n;

    .line 58
    .line 59
    iget-wide v3, p1, Lqa/t;->g:J

    .line 60
    .line 61
    invoke-static {v3, v4}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    .line 62
    .line 63
    .line 64
    move-result-object p1

    .line 65
    invoke-interface {v2, v0, p1}, Lrb/n;->invoke(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 66
    .line 67
    .line 68
    sget-object p1, Lkotlin/w;->a:Lkotlin/w;

    .line 69
    .line 70
    return-object p1

    .line 71
    nop

    .line 72
    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method
