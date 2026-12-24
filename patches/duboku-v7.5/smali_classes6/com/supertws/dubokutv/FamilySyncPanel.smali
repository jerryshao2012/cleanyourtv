.class public final Lcom/supertws/dubokutv/FamilySyncPanel;
.super Landroid/widget/ScrollView;
.source "FamilySyncPanel.java"


# instance fields
.field private accountLinked:Z

.field private activeAuthSessionId:Ljava/lang/String;

.field private authGeneration:J

.field private final authHandler:Landroid/os/Handler;

.field private authLinkButton:Landroid/widget/Button;

.field private final authLock:Ljava/lang/Object;

.field private authPollSecret:Ljava/lang/String;

.field private authPolling:Z

.field private authQr:Landroid/webkit/WebView;

.field private authSessionId:Ljava/lang/String;

.field private cloudSyncToggle:Landroid/widget/LinearLayout;

.field private cloudSyncValue:Landroid/widget/TextView;

.field private currentFamily:Landroid/widget/TextView;

.field private detached:Z

.field private final host:Landroid/app/Activity;

.field private lanSyncToggle:Landroid/widget/LinearLayout;

.field private lanSyncValue:Landroid/widget/TextView;

.field private linkedDisplayName:Ljava/lang/String;

.field private linkedProviders:Ljava/lang/String;

.field private linkedProvidersFamilyId:Ljava/lang/String;

.field private page:Landroid/widget/LinearLayout;

.field private providerRefreshGeneration:J

.field private volatile screen:I

.field private status:Landroid/widget/TextView;

.field private statusMessage:Ljava/lang/String;

.field private welcomeMessage:Landroid/widget/TextView;

.field private work:Ljava/util/concurrent/ExecutorService;


# direct methods
.method public static synthetic $r8$lambda$o2zt37ZJ7U-KCEAGH3auCDdux0c(Lcom/supertws/dubokutv/FamilySyncPanel;)V
    .locals 0

    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->pollAuth()V

    return-void
.end method

.method public static synthetic $r8$lambda$u4KPmfJHoCKHiS-rcC4UmUzSFUI(Lcom/supertws/dubokutv/FamilySyncPanel;)V
    .locals 0

    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->startAuth()V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;)V
    .locals 2

    .line 51
    invoke-direct {p0, p1}, Landroid/widget/ScrollView;-><init>(Landroid/content/Context;)V

    .line 31
    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authHandler:Landroid/os/Handler;

    .line 37
    const-string v0, ""

    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->statusMessage:Ljava/lang/String;

    .line 38
    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->linkedProviders:Ljava/lang/String;

    .line 39
    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->linkedDisplayName:Ljava/lang/String;

    .line 40
    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->linkedProvidersFamilyId:Ljava/lang/String;

    .line 42
    new-instance v1, Ljava/lang/Object;

    invoke-direct {v1}, Ljava/lang/Object;-><init>()V

    iput-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLock:Ljava/lang/Object;

    .line 45
    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->activeAuthSessionId:Ljava/lang/String;

    .line 46
    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authSessionId:Ljava/lang/String;

    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authPollSecret:Ljava/lang/String;

    .line 52
    nop

    .line 53
    :goto_0
    instance-of v0, p1, Landroid/app/Activity;

    if-nez v0, :cond_0

    instance-of v1, p1, Landroid/content/ContextWrapper;

    if-eqz v1, :cond_0

    check-cast p1, Landroid/content/ContextWrapper;

    invoke-virtual {p1}, Landroid/content/ContextWrapper;->getBaseContext()Landroid/content/Context;

    move-result-object p1

    goto :goto_0

    .line 54
    :cond_0
    if-eqz v0, :cond_1

    .line 55
    check-cast p1, Landroid/app/Activity;

    iput-object p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    .line 56
    invoke-virtual {p1}, Landroid/app/Activity;->getApplicationContext()Landroid/content/Context;

    move-result-object v0

    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->initialize(Landroid/content/Context;)V

    .line 57
    const/4 v0, 0x1

    invoke-virtual {p0, v0}, Lcom/supertws/dubokutv/FamilySyncPanel;->setFillViewport(Z)V

    .line 58
    invoke-virtual {p0, v0}, Lcom/supertws/dubokutv/FamilySyncPanel;->setFocusable(Z)V

    .line 59
    invoke-virtual {p0, v0}, Lcom/supertws/dubokutv/FamilySyncPanel;->setFocusableInTouchMode(Z)V

    .line 60
    const/high16 v1, 0x40000

    invoke-virtual {p0, v1}, Lcom/supertws/dubokutv/FamilySyncPanel;->setDescendantFocusability(I)V

    .line 61
    const/4 v1, 0x0

    invoke-virtual {p0, v1}, Lcom/supertws/dubokutv/FamilySyncPanel;->setBackgroundColor(I)V

    .line 62
    new-instance v1, Landroid/widget/LinearLayout;

    invoke-direct {v1, p1}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    iput-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->page:Landroid/widget/LinearLayout;

    .line 63
    invoke-virtual {v1, v0}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 64
    iget-object p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->page:Landroid/widget/LinearLayout;

    const/16 v0, 0x90

    const/16 v1, 0x14

    invoke-virtual {p1, v0, v1, v0, v1}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 65
    iget-object p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->page:Landroid/widget/LinearLayout;

    invoke-virtual {p0, p1}, Lcom/supertws/dubokutv/FamilySyncPanel;->addView(Landroid/view/View;)V

    .line 66
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->showHome()V

    .line 67
    return-void

    .line 54
    :cond_1
    new-instance p1, Ljava/lang/IllegalArgumentException;

    const-string v0, "Family panel requires an Activity context"

    invoke-direct {p1, v0}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private actionRow(Ljava/lang/String;Ljava/lang/Runnable;)Landroid/widget/Button;
    .locals 3

    .line 149
    invoke-direct {p0, p1}, Lcom/supertws/dubokutv/FamilySyncPanel;->button(Ljava/lang/String;)Landroid/widget/Button;

    move-result-object p1

    .line 150
    new-instance v0, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v1, -0x1

    const/4 v2, -0x2

    invoke-direct {v0, v1, v2}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 151
    const/16 v1, 0xc

    iput v1, v0, Landroid/widget/LinearLayout$LayoutParams;->bottomMargin:I

    .line 152
    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->page:Landroid/widget/LinearLayout;

    invoke-virtual {v1, p1, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 153
    new-instance v0, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda14;

    invoke-direct {v0, p2}, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda14;-><init>(Ljava/lang/Runnable;)V

    invoke-virtual {p1, v0}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 154
    return-object p1
.end method

.method private addStatus()V
    .locals 3

    .line 139
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->statusMessage:Ljava/lang/String;

    const/16 v1, 0x10

    const/4 v2, 0x0

    invoke-direct {p0, v0, v1, v2}, Lcom/supertws/dubokutv/FamilySyncPanel;->text(Ljava/lang/String;IZ)Landroid/widget/TextView;

    move-result-object v0

    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->status:Landroid/widget/TextView;

    .line 140
    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->page:Landroid/widget/LinearLayout;

    invoke-virtual {v1, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 141
    return-void
.end method

.method private busy(Ljava/lang/String;)V
    .locals 0

    .line 487
    invoke-direct {p0, p1}, Lcom/supertws/dubokutv/FamilySyncPanel;->setStatus(Ljava/lang/String;)V

    return-void
.end method

.method private button(Ljava/lang/String;)Landroid/widget/Button;
    .locals 4

    .line 80
    new-instance v0, Landroid/widget/Button;

    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-direct {v0, v1}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    .line 81
    invoke-virtual {v0, p1}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    .line 82
    const/4 p1, 0x1

    invoke-virtual {v0, p1}, Landroid/widget/Button;->setFocusable(Z)V

    .line 83
    invoke-virtual {v0, p1}, Landroid/widget/Button;->setFocusableInTouchMode(Z)V

    .line 84
    const/high16 p1, 0x41800000    # 16.0f

    invoke-virtual {v0, p1}, Landroid/widget/Button;->setTextSize(F)V

    .line 85
    iget-object p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-virtual {p1}, Landroid/app/Activity;->getResources()Landroid/content/res/Resources;

    move-result-object p1

    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-virtual {v1}, Landroid/app/Activity;->getPackageName()Ljava/lang/String;

    move-result-object v1

    const-string v2, "family_sync_button_text"

    const-string v3, "color"

    invoke-virtual {p1, v2, v3, v1}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I

    move-result p1

    .line 86
    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-virtual {v1}, Landroid/app/Activity;->getResources()Landroid/content/res/Resources;

    move-result-object v1

    invoke-virtual {v1, p1}, Landroid/content/res/Resources;->getColorStateList(I)Landroid/content/res/ColorStateList;

    move-result-object p1

    invoke-virtual {v0, p1}, Landroid/widget/Button;->setTextColor(Landroid/content/res/ColorStateList;)V

    .line 87
    iget-object p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-virtual {p1}, Landroid/app/Activity;->getResources()Landroid/content/res/Resources;

    move-result-object p1

    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-virtual {v1}, Landroid/app/Activity;->getPackageName()Ljava/lang/String;

    move-result-object v1

    const-string v2, "family_sync_button_focus"

    const-string v3, "drawable"

    invoke-virtual {p1, v2, v3, v1}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I

    move-result p1

    invoke-virtual {v0, p1}, Landroid/widget/Button;->setBackgroundResource(I)V

    .line 88
    return-object v0
.end method

.method private cancelAuthSessionAsync(Ljava/lang/String;Ljava/lang/String;)V
    .locals 2

    .line 228
    if-eqz p1, :cond_1

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 229
    :cond_0
    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda17;

    invoke-direct {v1, p1, p2}, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda17;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    const-string p1, "FamilyAuth-Cancel"

    invoke-direct {v0, v1, p1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 232
    const/4 p1, 0x1

    invoke-virtual {v0, p1}, Ljava/lang/Thread;->setDaemon(Z)V

    .line 233
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    .line 234
    return-void

    .line 228
    :cond_1
    :goto_0
    return-void
.end method

.method private isAuthGenerationActive(J)Z
    .locals 4

    .line 199
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLock:Ljava/lang/Object;

    monitor-enter v0

    .line 200
    :try_start_0
    iget v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->screen:I

    const/4 v2, 0x6

    if-ne v1, v2, :cond_0

    iget-wide v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authGeneration:J

    cmp-long v3, v1, p1

    if-nez v3, :cond_0

    const/4 p1, 0x1

    goto :goto_0

    :cond_0
    const/4 p1, 0x0

    :goto_0
    monitor-exit v0

    return p1

    .line 201
    :catchall_0
    move-exception p1

    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw p1
.end method

.method private isAuthSessionActive(JLjava/lang/String;)Z
    .locals 4

    .line 205
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLock:Ljava/lang/Object;

    monitor-enter v0

    .line 206
    :try_start_0
    iget v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->screen:I

    const/4 v2, 0x6

    if-ne v1, v2, :cond_0

    iget-wide v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authGeneration:J

    cmp-long v3, v1, p1

    if-nez v3, :cond_0

    if-eqz p3, :cond_0

    .line 207
    invoke-virtual {p3}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    if-nez p1, :cond_0

    iget-object p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->activeAuthSessionId:Ljava/lang/String;

    .line 208
    invoke-virtual {p3, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_0

    const/4 p1, 0x1

    goto :goto_0

    :cond_0
    const/4 p1, 0x0

    :goto_0
    monitor-exit v0

    .line 206
    return p1

    .line 209
    :catchall_0
    move-exception p1

    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw p1
.end method

.method static synthetic lambda$actionRow$1(Ljava/lang/Runnable;Landroid/view/View;)V
    .locals 0

    .line 153
    invoke-interface {p0}, Ljava/lang/Runnable;->run()V

    return-void
.end method

.method static synthetic lambda$cancelAuthSessionAsync$4(Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    .line 230
    :try_start_0
    invoke-static {p0, p1}, Lcom/supertws/dubokutv/FamilyAuthClient;->cancel(Ljava/lang/String;Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    :catch_0
    move-exception p0

    .line 231
    :goto_0
    return-void
.end method

.method static synthetic lambda$syncToggleRow$0(Landroid/widget/TextView;Landroid/widget/TextView;Landroid/view/View;Z)V
    .locals 0

    .line 110
    if-eqz p3, :cond_0

    const/high16 p2, -0x1000000

    goto :goto_0

    :cond_0
    const/4 p2, -0x1

    .line 111
    :goto_0
    invoke-virtual {p0, p2}, Landroid/widget/TextView;->setTextColor(I)V

    .line 112
    invoke-virtual {p1, p2}, Landroid/widget/TextView;->setTextColor(I)V

    .line 113
    return-void
.end method

.method private pollAuth()V
    .locals 8

    .line 300
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLock:Ljava/lang/Object;

    monitor-enter v0

    .line 301
    :try_start_0
    iget-boolean v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authPolling:Z

    if-eqz v1, :cond_1

    iget v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->screen:I

    const/4 v2, 0x6

    if-ne v1, v2, :cond_1

    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authSessionId:Ljava/lang/String;

    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_0

    goto :goto_0

    .line 302
    :cond_0
    iget-wide v4, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authGeneration:J

    .line 303
    iget-object v6, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authSessionId:Ljava/lang/String;

    .line 304
    iget-object v7, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authPollSecret:Ljava/lang/String;

    .line 305
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 306
    new-instance v0, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda16;

    move-object v2, v0

    move-object v3, p0

    invoke-direct/range {v2 .. v7}, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda16;-><init>(Lcom/supertws/dubokutv/FamilySyncPanel;JLjava/lang/String;Ljava/lang/String;)V

    invoke-direct {p0, v0}, Lcom/supertws/dubokutv/FamilySyncPanel;->submitWork(Ljava/lang/Runnable;)V

    .line 373
    return-void

    .line 301
    :cond_1
    :goto_0
    :try_start_1
    monitor-exit v0

    return-void

    .line 305
    :catchall_0
    move-exception v1

    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v1
.end method

.method private refreshLinkedProviders()V
    .locals 7

    .line 422
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-static {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v5

    .line 423
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-static {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familySecret()Ljava/lang/String;

    move-result-object v6

    .line 425
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLock:Ljava/lang/Object;

    monitor-enter v0

    .line 426
    :try_start_0
    iget-wide v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->providerRefreshGeneration:J

    const-wide/16 v3, 0x1

    add-long/2addr v3, v1

    iput-wide v3, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->providerRefreshGeneration:J

    .line 427
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 428
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->linkedProvidersFamilyId:Ljava/lang/String;

    invoke-virtual {v5, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    .line 429
    iput-object v5, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->linkedProvidersFamilyId:Ljava/lang/String;

    .line 430
    const-string v0, ""

    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->linkedProviders:Ljava/lang/String;

    .line 431
    const-string v0, ""

    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->linkedDisplayName:Ljava/lang/String;

    .line 432
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->updateWelcomeMessage()V

    .line 433
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->updateAuthLinkButton()V

    .line 435
    :cond_0
    new-instance v0, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda4;

    move-object v1, v0

    move-object v2, p0

    invoke-direct/range {v1 .. v6}, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda4;-><init>(Lcom/supertws/dubokutv/FamilySyncPanel;JLjava/lang/String;Ljava/lang/String;)V

    invoke-direct {p0, v0}, Lcom/supertws/dubokutv/FamilySyncPanel;->submitWork(Ljava/lang/Runnable;)V

    .line 475
    return-void

    .line 427
    :catchall_0
    move-exception v1

    :try_start_1
    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v1
.end method

.method private rememberLinkedProvider(Ljava/lang/String;)V
    .locals 7

    .line 414
    const-string v0, "google"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    const-string v2, "github"

    if-nez v1, :cond_0

    invoke-virtual {v2, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_0

    return-void

    .line 415
    :cond_0
    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->linkedProviders:Ljava/lang/String;

    const-string v3, "Google"

    invoke-virtual {v1, v3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    const/4 v4, 0x0

    const/4 v5, 0x1

    if-nez v1, :cond_2

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1

    goto :goto_0

    :cond_1
    const/4 v0, 0x0

    goto :goto_1

    :cond_2
    :goto_0
    const/4 v0, 0x1

    .line 416
    :goto_1
    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->linkedProviders:Ljava/lang/String;

    const-string v6, "GitHub"

    invoke-virtual {v1, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_3

    invoke-virtual {v2, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_4

    :cond_3
    const/4 v4, 0x1

    .line 417
    :cond_4
    if-eqz v0, :cond_5

    if-eqz v4, :cond_5

    const-string v3, "Google \u548c GitHub"

    goto :goto_2

    :cond_5
    if-eqz v0, :cond_6

    goto :goto_2

    :cond_6
    move-object v3, v6

    :goto_2
    iput-object v3, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->linkedProviders:Ljava/lang/String;

    .line 418
    iget-object p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-static {p1}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object p1

    invoke-virtual {p1}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object p1

    iput-object p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->linkedProvidersFamilyId:Ljava/lang/String;

    .line 419
    return-void
.end method

.method private resetPage()V
    .locals 1

    .line 118
    const/4 v0, 0x1

    invoke-direct {p0, v0}, Lcom/supertws/dubokutv/FamilySyncPanel;->stopAuthPolling(Z)V

    .line 119
    const/4 v0, 0x0

    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->status:Landroid/widget/TextView;

    .line 120
    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->welcomeMessage:Landroid/widget/TextView;

    .line 121
    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->cloudSyncToggle:Landroid/widget/LinearLayout;

    .line 122
    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->lanSyncToggle:Landroid/widget/LinearLayout;

    .line 123
    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->cloudSyncValue:Landroid/widget/TextView;

    .line 124
    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->lanSyncValue:Landroid/widget/TextView;

    .line 125
    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLinkButton:Landroid/widget/Button;

    .line 126
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->page:Landroid/widget/LinearLayout;

    invoke-virtual {v0}, Landroid/widget/LinearLayout;->removeAllViews()V

    .line 127
    const/4 v0, 0x0

    invoke-virtual {p0, v0, v0}, Lcom/supertws/dubokutv/FamilySyncPanel;->scrollTo(II)V

    .line 128
    return-void
.end method

.method private returnFromAuth()V
    .locals 3

    .line 397
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->statusMessage:Ljava/lang/String;

    const-string v1, "\u5df2\u8fde\u63a5\u5bb6\u5ead\u540c\u6b65"

    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v0

    .line 398
    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->statusMessage:Ljava/lang/String;

    const-string v2, "\u626b\u7801\u767b\u5f55\u5df2"

    invoke-virtual {v1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    .line 399
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->showHome()V

    .line 400
    if-nez v0, :cond_0

    if-nez v1, :cond_0

    const-string v0, "\u5df2\u9000\u51fa\u624b\u673a\u626b\u7801\u767b\u5f55\u3002"

    invoke-direct {p0, v0}, Lcom/supertws/dubokutv/FamilySyncPanel;->setStatus(Ljava/lang/String;)V

    .line 401
    :cond_0
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLinkButton:Landroid/widget/Button;

    if-eqz v0, :cond_1

    invoke-virtual {v0}, Landroid/widget/Button;->requestFocus()Z

    .line 402
    :cond_1
    return-void
.end method

.method private setStatus(Ljava/lang/String;)V
    .locals 1

    .line 144
    iput-object p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->statusMessage:Ljava/lang/String;

    .line 145
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->status:Landroid/widget/TextView;

    if-eqz v0, :cond_0

    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 146
    :cond_0
    return-void
.end method

.method private showAuth()V
    .locals 5

    .line 277
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLock:Ljava/lang/Object;

    monitor-enter v0

    .line 278
    const/4 v1, 0x6

    :try_start_0
    iput v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->screen:I

    .line 279
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 280
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->resetPage()V

    .line 281
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->page:Landroid/widget/LinearLayout;

    const-string v1, "\u624b\u673a\u626b\u7801\u5173\u8054\u8d26\u53f7"

    const/16 v2, 0x18

    const/4 v3, 0x1

    invoke-direct {p0, v1, v2, v3}, Lcom/supertws/dubokutv/FamilySyncPanel;->text(Ljava/lang/String;IZ)Landroid/widget/TextView;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 282
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->page:Landroid/widget/LinearLayout;

    const-string v1, "\u626b\u63cf\u4e8c\u7ef4\u7801\u540e\u5728\u624b\u673a\u4e0a\u9009\u62e9 Google \u6216 GitHub\u3002\u5df2\u6709\u8d26\u53f7\u4f1a\u81ea\u52a8\u52a0\u5165\u8be5\u8d26\u53f7\u7684\u5bb6\u5ead\uff1b\u9996\u6b21\u767b\u5f55\u5c06\u5efa\u7acb\u5bb6\u5ead\u3002"

    const/16 v2, 0x10

    const/4 v3, 0x0

    invoke-direct {p0, v1, v2, v3}, Lcom/supertws/dubokutv/FamilySyncPanel;->text(Ljava/lang/String;IZ)Landroid/widget/TextView;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 283
    new-instance v0, Landroid/webkit/WebView;

    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-direct {v0, v1}, Landroid/webkit/WebView;-><init>(Landroid/content/Context;)V

    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authQr:Landroid/webkit/WebView;

    .line 284
    invoke-virtual {v0}, Landroid/webkit/WebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object v0

    .line 285
    invoke-virtual {v0, v3}, Landroid/webkit/WebSettings;->setJavaScriptEnabled(Z)V

    .line 286
    invoke-virtual {v0, v3}, Landroid/webkit/WebSettings;->setDomStorageEnabled(Z)V

    .line 287
    invoke-virtual {v0, v3}, Landroid/webkit/WebSettings;->setAllowFileAccess(Z)V

    .line 288
    invoke-virtual {v0, v3}, Landroid/webkit/WebSettings;->setSupportZoom(Z)V

    .line 289
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authQr:Landroid/webkit/WebView;

    invoke-virtual {v0, v3}, Landroid/webkit/WebView;->setFocusable(Z)V

    .line 290
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authQr:Landroid/webkit/WebView;

    invoke-virtual {v0, v3}, Landroid/webkit/WebView;->setFocusableInTouchMode(Z)V

    .line 291
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->page:Landroid/widget/LinearLayout;

    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authQr:Landroid/webkit/WebView;

    new-instance v2, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v3, -0x1

    const/16 v4, 0x168

    invoke-direct {v2, v3, v4}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v1, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 292
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->addStatus()V

    .line 293
    invoke-virtual {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->requestFocus()Z

    .line 294
    return-void

    .line 279
    :catchall_0
    move-exception v1

    :try_start_1
    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v1
.end method

.method private showError(Ljava/lang/String;Ljava/lang/Exception;)V
    .locals 2

    .line 513
    invoke-virtual {p2}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    if-nez v0, :cond_0

    invoke-virtual {p2}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object p2

    goto :goto_0

    :cond_0
    invoke-virtual {p2}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p2

    .line 514
    :goto_0
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    new-instance v1, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda0;

    invoke-direct {v1, p0, p1, p2}, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda0;-><init>(Lcom/supertws/dubokutv/FamilySyncPanel;Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 515
    return-void
.end method

.method private showHome()V
    .locals 6

    .line 158
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLock:Ljava/lang/Object;

    monitor-enter v0

    .line 159
    const/4 v1, 0x0

    :try_start_0
    iput v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->screen:I

    .line 160
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 161
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->resetPage()V

    .line 162
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->page:Landroid/widget/LinearLayout;

    const-string v2, "\u5bb6\u5ead"

    const/16 v3, 0x1c

    invoke-direct {p0, v2, v3, v1}, Lcom/supertws/dubokutv/FamilySyncPanel;->text(Ljava/lang/String;IZ)Landroid/widget/TextView;

    move-result-object v2

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 163
    const-string v0, ""

    const/16 v2, 0x12

    invoke-direct {p0, v0, v2, v1}, Lcom/supertws/dubokutv/FamilySyncPanel;->text(Ljava/lang/String;IZ)Landroid/widget/TextView;

    move-result-object v0

    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->welcomeMessage:Landroid/widget/TextView;

    .line 164
    iget-object v2, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->page:Landroid/widget/LinearLayout;

    invoke-virtual {v2, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 165
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->updateWelcomeMessage()V

    .line 166
    const-string v0, "\u5173\u8054 Google / GitHub \u8d26\u53f7\uff08\u624b\u673a\u626b\u7801\uff09"

    new-instance v2, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda10;

    invoke-direct {v2, p0}, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda10;-><init>(Lcom/supertws/dubokutv/FamilySyncPanel;)V

    invoke-direct {p0, v0, v2}, Lcom/supertws/dubokutv/FamilySyncPanel;->actionRow(Ljava/lang/String;Ljava/lang/Runnable;)Landroid/widget/Button;

    move-result-object v0

    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLinkButton:Landroid/widget/Button;

    .line 167
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->updateAuthLinkButton()V

    .line 168
    const-string v0, "\u4e91\u7aef\u540c\u6b65"

    const/4 v2, 0x1

    invoke-direct {p0, v0, v2}, Lcom/supertws/dubokutv/FamilySyncPanel;->syncToggleRow(Ljava/lang/String;Z)Landroid/widget/LinearLayout;

    move-result-object v0

    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->cloudSyncToggle:Landroid/widget/LinearLayout;

    .line 169
    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setEnabled(Z)V

    .line 170
    new-instance v0, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v2, -0x1

    const/4 v3, -0x2

    invoke-direct {v0, v2, v3}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 171
    const/16 v4, 0x10

    iput v4, v0, Landroid/widget/LinearLayout$LayoutParams;->bottomMargin:I

    .line 172
    iget-object v4, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->cloudSyncToggle:Landroid/widget/LinearLayout;

    new-instance v5, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda11;

    invoke-direct {v5, p0}, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda11;-><init>(Lcom/supertws/dubokutv/FamilySyncPanel;)V

    invoke-virtual {v4, v5}, Landroid/widget/LinearLayout;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 180
    const-string v4, "\u5c40\u57df\u7f51\u7edc\u540c\u6b65"

    invoke-direct {p0, v4, v1}, Lcom/supertws/dubokutv/FamilySyncPanel;->syncToggleRow(Ljava/lang/String;Z)Landroid/widget/LinearLayout;

    move-result-object v4

    iput-object v4, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->lanSyncToggle:Landroid/widget/LinearLayout;

    .line 181
    invoke-virtual {v4, v1}, Landroid/widget/LinearLayout;->setEnabled(Z)V

    .line 182
    iget-object v4, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->lanSyncToggle:Landroid/widget/LinearLayout;

    new-instance v5, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda12;

    invoke-direct {v5, p0}, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda12;-><init>(Lcom/supertws/dubokutv/FamilySyncPanel;)V

    invoke-virtual {v4, v5}, Landroid/widget/LinearLayout;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 189
    iget-object v4, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->page:Landroid/widget/LinearLayout;

    iget-object v5, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->cloudSyncToggle:Landroid/widget/LinearLayout;

    invoke-virtual {v4, v5, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 190
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->page:Landroid/widget/LinearLayout;

    iget-object v4, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->lanSyncToggle:Landroid/widget/LinearLayout;

    new-instance v5, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v5, v2, v3}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v4, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 191
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "\u5f53\u524d\u5bb6\u5ead\uff1a"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v2, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-static {v2}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v2

    invoke-virtual {v2}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const/16 v2, 0xf

    invoke-direct {p0, v0, v2, v1}, Lcom/supertws/dubokutv/FamilySyncPanel;->text(Ljava/lang/String;IZ)Landroid/widget/TextView;

    move-result-object v0

    iput-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->currentFamily:Landroid/widget/TextView;

    .line 192
    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->page:Landroid/widget/LinearLayout;

    invoke-virtual {v1, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 193
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->refreshLinkedProviders()V

    .line 194
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->addStatus()V

    .line 195
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->updateCloudSyncToggle()V

    .line 196
    return-void

    .line 160
    :catchall_0
    move-exception v1

    :try_start_1
    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v1
.end method

.method private startAuth()V
    .locals 7

    .line 237
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->showAuth()V

    .line 239
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLock:Ljava/lang/Object;

    monitor-enter v0

    .line 240
    :try_start_0
    iget-wide v3, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authGeneration:J

    .line 241
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 242
    const-string v0, "\u6b63\u5728\u521b\u5efa\u624b\u673a\u626b\u7801\u767b\u5f55\u2026"

    invoke-direct {p0, v0}, Lcom/supertws/dubokutv/FamilySyncPanel;->setStatus(Ljava/lang/String;)V

    .line 243
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-static {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v5

    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-static {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familySecret()Ljava/lang/String;

    move-result-object v6

    .line 244
    new-instance v0, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda9;

    move-object v1, v0

    move-object v2, p0

    invoke-direct/range {v1 .. v6}, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda9;-><init>(Lcom/supertws/dubokutv/FamilySyncPanel;JLjava/lang/String;Ljava/lang/String;)V

    invoke-direct {p0, v0}, Lcom/supertws/dubokutv/FamilySyncPanel;->submitWork(Ljava/lang/Runnable;)V

    .line 274
    return-void

    .line 241
    :catchall_0
    move-exception v1

    :try_start_1
    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v1
.end method

.method private stopAuthPolling(Z)V
    .locals 5

    .line 379
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLock:Ljava/lang/Object;

    monitor-enter v0

    .line 380
    :try_start_0
    iget-wide v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authGeneration:J

    const-wide/16 v3, 0x1

    add-long/2addr v1, v3

    iput-wide v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authGeneration:J

    .line 381
    iget-boolean v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authPolling:Z

    .line 382
    const/4 v2, 0x0

    iput-boolean v2, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authPolling:Z

    .line 383
    iget-object v2, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authSessionId:Ljava/lang/String;

    .line 384
    iget-object v3, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authPollSecret:Ljava/lang/String;

    .line 385
    const-string v4, ""

    iput-object v4, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authSessionId:Ljava/lang/String;

    .line 386
    const-string v4, ""

    iput-object v4, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authPollSecret:Ljava/lang/String;

    .line 387
    const-string v4, ""

    iput-object v4, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->activeAuthSessionId:Ljava/lang/String;

    .line 388
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 389
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authHandler:Landroid/os/Handler;

    const/4 v4, 0x0

    invoke-virtual {v0, v4}, Landroid/os/Handler;->removeCallbacksAndMessages(Ljava/lang/Object;)V

    .line 390
    if-eqz p1, :cond_0

    if-eqz v1, :cond_0

    invoke-virtual {v2}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    if-nez p1, :cond_0

    .line 391
    invoke-direct {p0, v2, v3}, Lcom/supertws/dubokutv/FamilySyncPanel;->cancelAuthSessionAsync(Ljava/lang/String;Ljava/lang/String;)V

    .line 393
    :cond_0
    iget-object p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authQr:Landroid/webkit/WebView;

    if-eqz p1, :cond_1

    invoke-virtual {p1}, Landroid/webkit/WebView;->destroy()V

    iput-object v4, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authQr:Landroid/webkit/WebView;

    .line 394
    :cond_1
    return-void

    .line 388
    :catchall_0
    move-exception p1

    :try_start_1
    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method

.method private submitWork(Ljava/lang/Runnable;)V
    .locals 2

    .line 213
    if-nez p1, :cond_0

    return-void

    .line 215
    :cond_0
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLock:Ljava/lang/Object;

    monitor-enter v0

    .line 216
    :try_start_0
    iget-boolean v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->detached:Z

    if-eqz v1, :cond_1

    monitor-exit v0

    return-void

    .line 217
    :cond_1
    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->work:Ljava/util/concurrent/ExecutorService;

    if-eqz v1, :cond_2

    invoke-interface {v1}, Ljava/util/concurrent/ExecutorService;->isShutdown()Z

    move-result v1

    if-eqz v1, :cond_3

    .line 218
    :cond_2
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object v1

    iput-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->work:Ljava/util/concurrent/ExecutorService;

    .line 220
    :cond_3
    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->work:Ljava/util/concurrent/ExecutorService;

    .line 221
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 223
    :try_start_1
    invoke-interface {v1, p1}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V
    :try_end_1
    .catch Ljava/util/concurrent/RejectedExecutionException; {:try_start_1 .. :try_end_1} :catch_0

    .line 224
    :goto_0
    goto :goto_1

    :catch_0
    move-exception p1

    goto :goto_0

    .line 225
    :goto_1
    return-void

    .line 221
    :catchall_0
    move-exception p1

    :try_start_2
    monitor-exit v0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    throw p1
.end method

.method private syncToggleRow(Ljava/lang/String;Z)Landroid/widget/LinearLayout;
    .locals 7

    .line 92
    new-instance v0, Landroid/widget/LinearLayout;

    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-direct {v0, v1}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 93
    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 94
    const/16 v2, 0x10

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 95
    const/16 v3, 0x18

    const/16 v4, 0x14

    invoke-virtual {v0, v3, v4, v3, v4}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 96
    const/16 v3, 0x60

    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->setMinimumHeight(I)V

    .line 97
    const/4 v3, 0x1

    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->setFocusable(Z)V

    .line 98
    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->setFocusableInTouchMode(Z)V

    .line 99
    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->setClickable(Z)V

    .line 100
    iget-object v3, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-virtual {v3}, Landroid/app/Activity;->getResources()Landroid/content/res/Resources;

    move-result-object v3

    iget-object v4, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-virtual {v4}, Landroid/app/Activity;->getPackageName()Ljava/lang/String;

    move-result-object v4

    const-string v5, "family_sync_button_focus"

    const-string v6, "drawable"

    invoke-virtual {v3, v5, v6, v4}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I

    move-result v3

    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->setBackgroundResource(I)V

    .line 102
    invoke-direct {p0, p1, v2, v1}, Lcom/supertws/dubokutv/FamilySyncPanel;->text(Ljava/lang/String;IZ)Landroid/widget/TextView;

    move-result-object p1

    .line 103
    invoke-virtual {p1, v1, v1, v1, v1}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 104
    const-string v3, ""

    invoke-direct {p0, v3, v2, v1}, Lcom/supertws/dubokutv/FamilySyncPanel;->text(Ljava/lang/String;IZ)Landroid/widget/TextView;

    move-result-object v2

    .line 105
    invoke-virtual {v2, v1, v1, v1, v1}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 106
    if-eqz p2, :cond_0

    iput-object v2, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->cloudSyncValue:Landroid/widget/TextView;

    goto :goto_0

    :cond_0
    iput-object v2, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->lanSyncValue:Landroid/widget/TextView;

    .line 107
    :goto_0
    new-instance p2, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v3, 0x3f800000    # 1.0f

    const/4 v4, -0x2

    invoke-direct {p2, v1, v4, v3}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, p1, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 108
    new-instance p2, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {p2, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v2, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 109
    new-instance p2, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda7;

    invoke-direct {p2, p1, v2}, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda7;-><init>(Landroid/widget/TextView;Landroid/widget/TextView;)V

    invoke-virtual {v0, p2}, Landroid/widget/LinearLayout;->setOnFocusChangeListener(Landroid/view/View$OnFocusChangeListener;)V

    .line 114
    return-object v0
.end method

.method private text(Ljava/lang/String;IZ)Landroid/widget/TextView;
    .locals 2

    .line 70
    new-instance v0, Landroid/widget/TextView;

    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-direct {v0, v1}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 71
    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 72
    const/4 p1, -0x1

    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setTextColor(I)V

    .line 73
    int-to-float p1, p2

    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setTextSize(F)V

    .line 74
    const/4 p1, 0x0

    const/16 p2, 0x8

    invoke-virtual {v0, p1, p2, p1, p2}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 75
    if-eqz p3, :cond_0

    sget-object p1, Landroid/graphics/Typeface;->DEFAULT:Landroid/graphics/Typeface;

    const/4 p2, 0x1

    invoke-virtual {v0, p1, p2}, Landroid/widget/TextView;->setTypeface(Landroid/graphics/Typeface;I)V

    .line 76
    :cond_0
    return-object v0
.end method

.method private updateAuthLinkButton()V
    .locals 3

    .line 405
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLinkButton:Landroid/widget/Button;

    if-nez v0, :cond_0

    return-void

    .line 406
    :cond_0
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->linkedProviders:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_1

    const-string v0, "\u5173\u8054 Google / GitHub \u8d26\u53f7\uff08\u624b\u673a\u626b\u7801\uff09"

    goto :goto_0

    :cond_1
    const-string v0, "\u7ee7\u7eed\u4f7f\u7528 Google / GitHub \u6dfb\u52a0\u7535\u89c6"

    .line 407
    :goto_0
    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLinkButton:Landroid/widget/Button;

    invoke-virtual {v1, v0}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    .line 408
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLinkButton:Landroid/widget/Button;

    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/widget/Button;->setSingleLine(Z)V

    .line 409
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLinkButton:Landroid/widget/Button;

    sget-object v2, Landroid/text/TextUtils$TruncateAt;->END:Landroid/text/TextUtils$TruncateAt;

    invoke-virtual {v0, v2}, Landroid/widget/Button;->setEllipsize(Landroid/text/TextUtils$TruncateAt;)V

    .line 410
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLinkButton:Landroid/widget/Button;

    invoke-virtual {v0, v1}, Landroid/widget/Button;->setEnabled(Z)V

    .line 411
    return-void
.end method

.method private updateCloudSyncToggle()V
    .locals 5

    .line 518
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-static {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v0

    .line 519
    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->cloudSyncValue:Landroid/widget/TextView;

    const-string v2, "\u5df2\u5f00\u542f"

    const-string v3, "\u5df2\u5173\u95ed"

    if-eqz v1, :cond_1

    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->isCloudSyncEnabled()Z

    move-result v4

    if-eqz v4, :cond_0

    move-object v4, v2

    goto :goto_0

    :cond_0
    move-object v4, v3

    :goto_0
    invoke-virtual {v1, v4}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 520
    :cond_1
    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->lanSyncValue:Landroid/widget/TextView;

    if-eqz v1, :cond_3

    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->isLanSyncEnabled()Z

    move-result v0

    if-eqz v0, :cond_2

    goto :goto_1

    :cond_2
    move-object v2, v3

    :goto_1
    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 521
    :cond_3
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->cloudSyncToggle:Landroid/widget/LinearLayout;

    if-eqz v0, :cond_4

    iget-boolean v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->accountLinked:Z

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setEnabled(Z)V

    .line 522
    :cond_4
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->lanSyncToggle:Landroid/widget/LinearLayout;

    if-eqz v0, :cond_5

    iget-boolean v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->accountLinked:Z

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setEnabled(Z)V

    .line 523
    :cond_5
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLinkButton:Landroid/widget/Button;

    if-eqz v0, :cond_6

    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/widget/Button;->setEnabled(Z)V

    .line 524
    :cond_6
    return-void
.end method

.method private updateWelcomeMessage()V
    .locals 3

    .line 527
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->welcomeMessage:Landroid/widget/TextView;

    if-eqz v0, :cond_1

    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->linkedDisplayName:Ljava/lang/String;

    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_0

    const-string v1, ""

    goto :goto_0

    :cond_0
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "\u6b22\u8fce\uff0c"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->linkedDisplayName:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "\uff01"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    :goto_0
    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 528
    :cond_1
    return-void
.end method


# virtual methods
.method public dispatchKeyEvent(Landroid/view/KeyEvent;)Z
    .locals 2

    .line 478
    invoke-virtual {p1}, Landroid/view/KeyEvent;->getAction()I

    move-result v0

    if-nez v0, :cond_2

    invoke-virtual {p1}, Landroid/view/KeyEvent;->getKeyCode()I

    move-result v0

    const/4 v1, 0x4

    if-ne v0, v1, :cond_2

    .line 479
    iget v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->screen:I

    const/4 v1, 0x6

    if-ne v0, v1, :cond_0

    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->returnFromAuth()V

    goto :goto_0

    .line 480
    :cond_0
    iget v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->screen:I

    if-eqz v0, :cond_1

    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->showHome()V

    .line 482
    :goto_0
    const/4 p1, 0x1

    return p1

    .line 481
    :cond_1
    invoke-super {p0, p1}, Landroid/widget/ScrollView;->dispatchKeyEvent(Landroid/view/KeyEvent;)Z

    move-result p1

    return p1

    .line 484
    :cond_2
    invoke-super {p0, p1}, Landroid/widget/ScrollView;->dispatchKeyEvent(Landroid/view/KeyEvent;)Z

    move-result p1

    return p1
.end method

.method synthetic lambda$pollAuth$10$com-supertws-dubokutv-FamilySyncPanel(JLjava/lang/String;Ljava/lang/String;Lorg/json/JSONObject;)V
    .locals 9

    .line 312
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLock:Ljava/lang/Object;

    monitor-enter v0

    .line 313
    :try_start_0
    iget-boolean v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authPolling:Z

    if-eqz v1, :cond_a

    iget v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->screen:I

    const/4 v2, 0x6

    if-ne v1, v2, :cond_a

    iget-wide v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authGeneration:J

    cmp-long v3, v1, p1

    if-nez v3, :cond_a

    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authSessionId:Ljava/lang/String;

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_0

    goto/16 :goto_4

    .line 314
    :cond_0
    const-string v1, "linked"

    invoke-virtual {v1, p4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    const/4 v2, 0x0

    if-eqz v1, :cond_1

    .line 315
    iput-boolean v2, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authPolling:Z

    goto :goto_0

    .line 316
    :cond_1
    const-string v1, "expired"

    invoke-virtual {v1, p4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_2

    const-string v1, "cancelled"

    invoke-virtual {v1, p4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_3

    .line 317
    :cond_2
    iput-boolean v2, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authPolling:Z

    .line 318
    const-string v1, ""

    iput-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->activeAuthSessionId:Ljava/lang/String;

    .line 320
    :cond_3
    :goto_0
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 321
    const-string v0, "linked"

    invoke-virtual {v0, p4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_5

    .line 322
    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authQr:Landroid/webkit/WebView;

    if-eqz v1, :cond_4

    const/4 v2, 0x0

    const-string v3, "<html><body style=\'font:24px sans-serif;text-align:center;padding:4em\'>\u8d26\u53f7\u5df2\u5173\u8054</body></html>"

    const-string v4, "text/html"

    const-string v5, "UTF-8"

    const/4 v6, 0x0

    invoke-virtual/range {v1 .. v6}, Landroid/webkit/WebView;->loadDataWithBaseURL(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 323
    :cond_4
    const-string p4, "provider"

    const-string v0, "provider"

    invoke-virtual {p5, p4, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    .line 324
    const-string p4, "displayName"

    const-string v0, ""

    invoke-virtual {p5, p4, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p4

    invoke-virtual {p4}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v7

    .line 325
    const-string p4, "familyTicket"

    const-string v0, ""

    invoke-virtual {p5, p4, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    .line 326
    const-string p4, "\u6b63\u5728\u8fde\u63a5\u8be5\u8d26\u53f7\u7684\u5bb6\u5ead\u2026"

    invoke-direct {p0, p4}, Lcom/supertws/dubokutv/FamilySyncPanel;->busy(Ljava/lang/String;)V

    .line 327
    new-instance p4, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda15;

    move-object v1, p4

    move-object v2, p0

    move-wide v3, p1

    move-object v5, p3

    invoke-direct/range {v1 .. v8}, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda15;-><init>(Lcom/supertws/dubokutv/FamilySyncPanel;JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    invoke-direct {p0, p4}, Lcom/supertws/dubokutv/FamilySyncPanel;->submitWork(Ljava/lang/Runnable;)V

    .line 364
    goto :goto_3

    :cond_5
    const-string p1, "expired"

    invoke-virtual {p1, p4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-nez p1, :cond_7

    const-string p1, "cancelled"

    invoke-virtual {p1, p4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_6

    goto :goto_1

    .line 367
    :cond_6
    iget-object p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authHandler:Landroid/os/Handler;

    new-instance p2, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda3;

    invoke-direct {p2, p0}, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda3;-><init>(Lcom/supertws/dubokutv/FamilySyncPanel;)V

    const-wide/16 p3, 0x7d0

    invoke-virtual {p1, p2, p3, p4}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    goto :goto_3

    .line 365
    :cond_7
    :goto_1
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authQr:Landroid/webkit/WebView;

    if-eqz v0, :cond_8

    const/4 v1, 0x0

    const-string v2, "<html><body style=\'font:24px sans-serif;text-align:center;padding:4em\'>\u6b64\u767b\u5f55\u7801\u5df2\u5931\u6548</body></html>"

    const-string v3, "text/html"

    const-string v4, "UTF-8"

    const/4 v5, 0x0

    invoke-virtual/range {v0 .. v5}, Landroid/webkit/WebView;->loadDataWithBaseURL(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 366
    :cond_8
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p2, "\u626b\u7801\u767b\u5f55\u5df2"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, "expired"

    invoke-virtual {p2, p4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    if-eqz p2, :cond_9

    const-string p2, "\u8fc7\u671f"

    goto :goto_2

    :cond_9
    const-string p2, "\u53d6\u6d88"

    :goto_2
    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, "\uff0c\u8bf7\u8fd4\u56de\u540e\u91cd\u65b0\u5f00\u59cb\u3002"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/supertws/dubokutv/FamilySyncPanel;->busy(Ljava/lang/String;)V

    .line 368
    :goto_3
    return-void

    .line 313
    :cond_a
    :goto_4
    :try_start_1
    monitor-exit v0

    return-void

    .line 320
    :catchall_0
    move-exception p1

    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method

.method synthetic lambda$pollAuth$11$com-supertws-dubokutv-FamilySyncPanel(JLjava/lang/String;)V
    .locals 2

    .line 370
    iget-boolean v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authPolling:Z

    if-eqz v0, :cond_0

    invoke-direct {p0, p1, p2, p3}, Lcom/supertws/dubokutv/FamilySyncPanel;->isAuthSessionActive(JLjava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_0

    iget-object p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authHandler:Landroid/os/Handler;

    new-instance p2, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda3;

    invoke-direct {p2, p0}, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda3;-><init>(Lcom/supertws/dubokutv/FamilySyncPanel;)V

    const-wide/16 v0, 0x1388

    invoke-virtual {p1, p2, v0, v1}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    :cond_0
    return-void
.end method

.method synthetic lambda$pollAuth$12$com-supertws-dubokutv-FamilySyncPanel(JLjava/lang/String;Ljava/lang/String;)V
    .locals 8

    .line 308
    :try_start_0
    invoke-direct {p0, p1, p2, p3}, Lcom/supertws/dubokutv/FamilySyncPanel;->isAuthSessionActive(JLjava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_0

    return-void

    .line 309
    :cond_0
    invoke-static {p3, p4}, Lcom/supertws/dubokutv/FamilyAuthClient;->status(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v7

    .line 310
    const-string p4, "status"

    const-string v0, "pending"

    invoke-virtual {v7, p4, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    .line 311
    iget-object p4, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    new-instance v0, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda5;

    move-object v1, v0

    move-object v2, p0

    move-wide v3, p1

    move-object v5, p3

    invoke-direct/range {v1 .. v7}, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda5;-><init>(Lcom/supertws/dubokutv/FamilySyncPanel;JLjava/lang/String;Ljava/lang/String;Lorg/json/JSONObject;)V

    invoke-virtual {p4, v0}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 371
    goto :goto_0

    .line 369
    :catch_0
    move-exception p4

    .line 370
    iget-object p4, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    new-instance v0, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda6;

    invoke-direct {v0, p0, p1, p2, p3}, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda6;-><init>(Lcom/supertws/dubokutv/FamilySyncPanel;JLjava/lang/String;)V

    invoke-virtual {p4, v0}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 372
    :goto_0
    return-void
.end method

.method synthetic lambda$pollAuth$7$com-supertws-dubokutv-FamilySyncPanel(JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 4

    .line 347
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLock:Ljava/lang/Object;

    monitor-enter v0

    .line 348
    :try_start_0
    iget v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->screen:I

    const/4 v2, 0x6

    if-ne v1, v2, :cond_2

    iget-wide v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authGeneration:J

    cmp-long v3, v1, p1

    if-nez v3, :cond_2

    iget-object p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authSessionId:Ljava/lang/String;

    invoke-virtual {p3, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-nez p1, :cond_0

    goto :goto_1

    .line 349
    :cond_0
    iget-wide p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->providerRefreshGeneration:J

    const-wide/16 v1, 0x1

    add-long/2addr p1, v1

    iput-wide p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->providerRefreshGeneration:J

    .line 350
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 351
    const/4 p1, 0x1

    iput-boolean p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->accountLinked:Z

    .line 352
    iput-object p4, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->linkedDisplayName:Ljava/lang/String;

    .line 353
    invoke-direct {p0, p5}, Lcom/supertws/dubokutv/FamilySyncPanel;->rememberLinkedProvider(Ljava/lang/String;)V

    .line 354
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->updateWelcomeMessage()V

    .line 355
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->updateCloudSyncToggle()V

    .line 356
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p4}, Ljava/lang/String;->isEmpty()Z

    move-result p2

    if-eqz p2, :cond_1

    const-string p2, ""

    goto :goto_0

    :cond_1
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string p3, "\u6b22\u8fce\uff0c"

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string p3, "\uff01"

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    :goto_0
    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, "\u5df2\u8fde\u63a5\u5bb6\u5ead\u540c\u6b65\u3002\u6309\u8fd4\u56de\u56de\u5230\u5bb6\u5ead\u8bbe\u7f6e\u3002"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/supertws/dubokutv/FamilySyncPanel;->busy(Ljava/lang/String;)V

    .line 357
    return-void

    .line 348
    :cond_2
    :goto_1
    :try_start_1
    monitor-exit v0

    return-void

    .line 350
    :catchall_0
    move-exception p1

    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method

.method synthetic lambda$pollAuth$8$com-supertws-dubokutv-FamilySyncPanel(JLjava/lang/String;Ljava/lang/Exception;)V
    .locals 0

    .line 360
    invoke-direct {p0, p1, p2, p3}, Lcom/supertws/dubokutv/FamilySyncPanel;->isAuthSessionActive(JLjava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_0

    const-string p1, "\u8fde\u63a5\u5bb6\u5ead"

    invoke-direct {p0, p1, p4}, Lcom/supertws/dubokutv/FamilySyncPanel;->showError(Ljava/lang/String;Ljava/lang/Exception;)V

    .line 361
    :cond_0
    return-void
.end method

.method synthetic lambda$pollAuth$9$com-supertws-dubokutv-FamilySyncPanel(JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 8

    .line 329
    :try_start_0
    invoke-direct {p0, p1, p2, p3}, Lcom/supertws/dubokutv/FamilySyncPanel;->isAuthSessionActive(JLjava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_0

    return-void

    .line 330
    :cond_0
    invoke-static {p3, p4}, Lcom/supertws/dubokutv/FamilyAuthClient;->claimFamily(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p4

    .line 331
    const-string v0, "familyId"

    invoke-virtual {p4, v0}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 332
    const-string v1, "familySecret"

    invoke-virtual {p4, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p4

    .line 333
    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLock:Ljava/lang/Object;

    monitor-enter v1
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 334
    :try_start_1
    iget v2, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->screen:I

    const/4 v3, 0x6

    if-ne v2, v3, :cond_2

    iget-wide v2, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authGeneration:J

    cmp-long v4, v2, p1

    if-nez v4, :cond_2

    iget-object v2, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->activeAuthSessionId:Ljava/lang/String;

    invoke-virtual {p3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-nez v2, :cond_1

    goto :goto_0

    .line 335
    :cond_1
    const-string v2, ""

    iput-object v2, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->activeAuthSessionId:Ljava/lang/String;

    .line 336
    iget-object v2, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-static {v2}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v2

    .line 337
    invoke-virtual {v2, v0, p4}, Lcom/supertws/dubokutv/FamilyIdentity;->adoptSignedInFamily(Ljava/lang/String;Ljava/lang/String;)V

    .line 338
    const/4 p4, 0x1

    invoke-virtual {v2, p4}, Lcom/supertws/dubokutv/FamilyIdentity;->setCloudSyncEnabled(Z)V

    .line 339
    invoke-virtual {v2, p4}, Lcom/supertws/dubokutv/FamilyIdentity;->setLanSyncEnabled(Z)V

    .line 340
    monitor-exit v1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 344
    :try_start_2
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->cancelPendingCloudSync()V

    .line 345
    iget-object p4, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-virtual {p4}, Landroid/app/Activity;->getApplicationContext()Landroid/content/Context;

    move-result-object p4

    invoke-static {p4}, Lcom/supertws/dubokutv/CloudSyncClient;->fetchOnHistory(Landroid/content/Context;)V

    .line 346
    iget-object p4, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    new-instance v7, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda1;

    move-object v0, v7

    move-object v1, p0

    move-wide v2, p1

    move-object v4, p3

    move-object v5, p5

    move-object v6, p6

    invoke-direct/range {v0 .. v6}, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda1;-><init>(Lcom/supertws/dubokutv/FamilySyncPanel;JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {p4, v7}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0

    .line 362
    goto :goto_1

    .line 334
    :cond_2
    :goto_0
    :try_start_3
    monitor-exit v1

    return-void

    .line 340
    :catchall_0
    move-exception p4

    monitor-exit v1
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    :try_start_4
    throw p4
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_0

    .line 358
    :catch_0
    move-exception p4

    move-object v5, p4

    .line 359
    invoke-direct {p0, p1, p2, p3}, Lcom/supertws/dubokutv/FamilySyncPanel;->isAuthSessionActive(JLjava/lang/String;)Z

    move-result p4

    if-eqz p4, :cond_3

    iget-object p4, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    new-instance p5, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda2;

    move-object v0, p5

    move-object v1, p0

    move-wide v2, p1

    move-object v4, p3

    invoke-direct/range {v0 .. v5}, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda2;-><init>(Lcom/supertws/dubokutv/FamilySyncPanel;JLjava/lang/String;Ljava/lang/Exception;)V

    invoke-virtual {p4, p5}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 363
    :cond_3
    :goto_1
    return-void
.end method

.method synthetic lambda$refreshLinkedProviders$13$com-supertws-dubokutv-FamilySyncPanel(JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 4

    .line 460
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLock:Ljava/lang/Object;

    monitor-enter v0

    .line 461
    :try_start_0
    iget-boolean v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->detached:Z

    if-nez v1, :cond_3

    iget v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->screen:I

    if-nez v1, :cond_3

    iget-wide v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->providerRefreshGeneration:J

    cmp-long v3, p1, v1

    if-eqz v3, :cond_0

    goto :goto_0

    .line 462
    :cond_0
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 463
    iget-object p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-static {p1}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object p1

    invoke-virtual {p1}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p3, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_2

    .line 464
    invoke-virtual {p4}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    xor-int/lit8 p1, p1, 0x1

    iput-boolean p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->accountLinked:Z

    .line 465
    if-eqz p1, :cond_1

    iget-object p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-static {p1}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object p1

    iget-object p2, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-virtual {p2}, Landroid/app/Activity;->getApplicationContext()Landroid/content/Context;

    move-result-object p2

    invoke-virtual {p1, p2}, Lcom/supertws/dubokutv/FamilyIdentity;->enableSyncDefaultsIfUnset(Landroid/content/Context;)V

    .line 466
    :cond_1
    iput-object p4, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->linkedProviders:Ljava/lang/String;

    .line 467
    iput-object p5, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->linkedDisplayName:Ljava/lang/String;

    .line 468
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->updateWelcomeMessage()V

    .line 469
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->updateAuthLinkButton()V

    .line 470
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->updateCloudSyncToggle()V

    .line 472
    :cond_2
    return-void

    .line 461
    :cond_3
    :goto_0
    :try_start_1
    monitor-exit v0

    return-void

    .line 462
    :catchall_0
    move-exception p1

    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method

.method synthetic lambda$refreshLinkedProviders$14$com-supertws-dubokutv-FamilySyncPanel(JLjava/lang/String;Ljava/lang/String;)V
    .locals 9

    .line 436
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLock:Ljava/lang/Object;

    monitor-enter v0

    .line 437
    :try_start_0
    iget-boolean v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->detached:Z

    if-nez v1, :cond_9

    iget-wide v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->providerRefreshGeneration:J

    cmp-long v3, p1, v1

    if-eqz v3, :cond_0

    goto/16 :goto_6

    .line 438
    :cond_0
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 440
    :try_start_1
    invoke-static {p3, p4}, Lcom/supertws/dubokutv/FamilyAuthClient;->accounts(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p4

    .line 441
    const-string v0, "accounts"

    invoke-virtual {p4, v0}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v0

    const-string v1, "providers"

    invoke-virtual {p4, v1}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object p4

    .line 442
    nop

    .line 443
    const-string v1, ""

    .line 444
    const/4 v2, 0x0

    if-eqz v0, :cond_4

    const/4 v3, 0x0

    const/4 v4, 0x0

    const/4 v5, 0x0

    :goto_0
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v6

    if-ge v3, v6, :cond_3

    .line 445
    invoke-virtual {v0, v3}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v6

    .line 446
    if-nez v6, :cond_1

    goto :goto_1

    .line 447
    :cond_1
    const-string v7, "provider"

    const-string v8, ""

    invoke-virtual {v6, v7, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    .line 448
    const-string v8, "google"

    invoke-virtual {v8, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    or-int/2addr v4, v8

    .line 449
    const-string v8, "github"

    invoke-virtual {v8, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    or-int/2addr v5, v7

    .line 450
    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v7

    if-eqz v7, :cond_2

    const-string v1, "displayName"

    const-string v7, ""

    invoke-virtual {v6, v1, v7}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    .line 444
    :cond_2
    :goto_1
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    :cond_3
    move-object v6, v1

    goto :goto_2

    :cond_4
    move-object v6, v1

    const/4 v4, 0x0

    const/4 v5, 0x0

    .line 452
    :goto_2
    if-nez v0, :cond_5

    if-eqz p4, :cond_5

    :goto_3
    invoke-virtual {p4}, Lorg/json/JSONArray;->length()I

    move-result v0

    if-ge v2, v0, :cond_5

    .line 453
    const-string v0, ""

    invoke-virtual {p4, v2, v0}, Lorg/json/JSONArray;->optString(ILjava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 454
    const-string v1, "google"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    or-int/2addr v4, v1

    .line 455
    const-string v1, "github"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    or-int/2addr v5, v0

    .line 452
    add-int/lit8 v2, v2, 0x1

    goto :goto_3

    .line 457
    :cond_5
    if-eqz v4, :cond_6

    if-eqz v5, :cond_6

    const-string p4, "Google \u548c GitHub"

    goto :goto_4

    :cond_6
    if-eqz v4, :cond_7

    const-string p4, "Google"

    goto :goto_4

    :cond_7
    if-eqz v5, :cond_8

    const-string p4, "GitHub"

    goto :goto_4

    :cond_8
    const-string p4, ""

    :goto_4
    move-object v5, p4

    .line 458
    nop

    .line 459
    iget-object p4, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    new-instance v7, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda13;

    move-object v0, v7

    move-object v1, p0

    move-wide v2, p1

    move-object v4, p3

    invoke-direct/range {v0 .. v6}, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda13;-><init>(Lcom/supertws/dubokutv/FamilySyncPanel;JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {p4, v7}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0

    goto :goto_5

    .line 473
    :catch_0
    move-exception p1

    :goto_5
    nop

    .line 474
    return-void

    .line 437
    :cond_9
    :goto_6
    :try_start_2
    monitor-exit v0

    return-void

    .line 438
    :catchall_0
    move-exception p1

    monitor-exit v0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    throw p1
.end method

.method synthetic lambda$showError$15$com-supertws-dubokutv-FamilySyncPanel(Ljava/lang/String;Ljava/lang/String;)V
    .locals 1

    .line 514
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, "\u5931\u8d25\uff1a"

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/supertws/dubokutv/FamilySyncPanel;->busy(Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$showHome$2$com-supertws-dubokutv-FamilySyncPanel(Landroid/view/View;)V
    .locals 1

    .line 173
    iget-object p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-static {p1}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object p1

    .line 174
    invoke-virtual {p1}, Lcom/supertws/dubokutv/FamilyIdentity;->isCloudSyncEnabled()Z

    move-result v0

    .line 175
    xor-int/lit8 v0, v0, 0x1

    invoke-virtual {p1, v0}, Lcom/supertws/dubokutv/FamilyIdentity;->setCloudSyncEnabled(Z)V

    .line 176
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->updateCloudSyncToggle()V

    .line 177
    if-eqz v0, :cond_0

    iget-object p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-virtual {p1}, Landroid/app/Activity;->getApplicationContext()Landroid/content/Context;

    move-result-object p1

    invoke-static {p1}, Lcom/supertws/dubokutv/CloudSyncClient;->fetchOnHistory(Landroid/content/Context;)V

    .line 178
    :cond_0
    if-eqz v0, :cond_1

    const-string p1, "\u5df2\u5f00\u542f\u5bb6\u5ead\u4e91\u7aef\u540c\u6b65"

    goto :goto_0

    :cond_1
    const-string p1, "\u5df2\u5173\u95ed\u4e91\u7aef\u540c\u6b65\uff08\u4ec5\u4fdd\u7559\u5c40\u57df\u7f51\u540c\u6b65\uff09"

    :goto_0
    invoke-direct {p0, p1}, Lcom/supertws/dubokutv/FamilySyncPanel;->setStatus(Ljava/lang/String;)V

    .line 179
    return-void
.end method

.method synthetic lambda$showHome$3$com-supertws-dubokutv-FamilySyncPanel(Landroid/view/View;)V
    .locals 1

    .line 183
    iget-object p1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    invoke-static {p1}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object p1

    .line 184
    invoke-virtual {p1}, Lcom/supertws/dubokutv/FamilyIdentity;->isLanSyncEnabled()Z

    move-result v0

    .line 185
    xor-int/lit8 v0, v0, 0x1

    invoke-virtual {p1, v0}, Lcom/supertws/dubokutv/FamilyIdentity;->setLanSyncEnabled(Z)V

    .line 186
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->updateCloudSyncToggle()V

    .line 187
    if-eqz v0, :cond_0

    const-string p1, "\u5df2\u5f00\u542f\u5c40\u57df\u7f51\u7edc\u540c\u6b65"

    goto :goto_0

    :cond_0
    const-string p1, "\u5df2\u5173\u95ed\u5c40\u57df\u7f51\u7edc\u540c\u6b65\uff08\u4ec5\u4f5c\u4e3a\u672c\u5730\u64ad\u653e\u5668\uff09"

    :goto_0
    invoke-direct {p0, p1}, Lcom/supertws/dubokutv/FamilySyncPanel;->setStatus(Ljava/lang/String;)V

    .line 188
    return-void
.end method

.method synthetic lambda$startAuth$5$com-supertws-dubokutv-FamilySyncPanel(JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 6

    .line 252
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLock:Ljava/lang/Object;

    monitor-enter v0

    .line 253
    :try_start_0
    iget v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->screen:I

    const/4 v2, 0x6

    const/4 v3, 0x1

    if-ne v1, v2, :cond_0

    iget-wide v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authGeneration:J

    cmp-long v4, v1, p1

    if-nez v4, :cond_0

    const/4 p1, 0x1

    goto :goto_0

    :cond_0
    const/4 p1, 0x0

    .line 254
    :goto_0
    if-eqz p1, :cond_1

    .line 255
    iput-object p3, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authSessionId:Ljava/lang/String;

    .line 256
    iput-object p4, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authPollSecret:Ljava/lang/String;

    .line 257
    iput-object p3, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->activeAuthSessionId:Ljava/lang/String;

    .line 258
    iput-boolean v3, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authPolling:Z

    .line 260
    :cond_1
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 261
    if-nez p1, :cond_2

    .line 262
    invoke-direct {p0, p3, p4}, Lcom/supertws/dubokutv/FamilySyncPanel;->cancelAuthSessionAsync(Ljava/lang/String;Ljava/lang/String;)V

    .line 263
    return-void

    .line 265
    :cond_2
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p2, "<!doctype html><html><meta name=viewport content=\'width=device-width,initial-scale=1\'><body style=\'margin:0;background:#fff;text-align:center;font:16px sans-serif\'><img alt=\'Scan with your phone to link Google or GitHub\' style=\'display:block;width:180px;height:180px;margin:auto\' src=\'"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, p5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, "\'></body></html>"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    .line 266
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authQr:Landroid/webkit/WebView;

    const-string v1, "https://cleantv-r2-sync.jerry-shao.workers.dev/"

    const-string v3, "text/html"

    const-string v4, "UTF-8"

    const/4 v5, 0x0

    invoke-virtual/range {v0 .. v5}, Landroid/webkit/WebView;->loadDataWithBaseURL(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 267
    const-string p1, "\u8bf7\u7528\u624b\u673a\u626b\u63cf\u4e8c\u7ef4\u7801\u5e76\u5b8c\u6210\u767b\u5f55\uff1b\u6b64\u7801\u4e94\u5206\u949f\u540e\u5931\u6548\u3002"

    invoke-direct {p0, p1}, Lcom/supertws/dubokutv/FamilySyncPanel;->busy(Ljava/lang/String;)V

    .line 268
    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->pollAuth()V

    .line 269
    return-void

    .line 260
    :catchall_0
    move-exception p1

    :try_start_1
    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method

.method synthetic lambda$startAuth$6$com-supertws-dubokutv-FamilySyncPanel(JLjava/lang/String;Ljava/lang/String;)V
    .locals 7

    .line 246
    :try_start_0
    invoke-direct {p0, p1, p2}, Lcom/supertws/dubokutv/FamilySyncPanel;->isAuthGenerationActive(J)Z

    move-result v0

    if-nez v0, :cond_0

    return-void

    .line 247
    :cond_0
    invoke-static {p3, p4}, Lcom/supertws/dubokutv/FamilyAuthClient;->create(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p3

    .line 248
    const-string p4, "sessionId"

    invoke-virtual {p3, p4}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    const-string p4, "pollSecret"

    invoke-virtual {p3, p4}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 249
    invoke-static {v4}, Lcom/supertws/dubokutv/FamilyAuthClient;->qrImageDataUri(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    .line 250
    iget-object p3, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->host:Landroid/app/Activity;

    new-instance p4, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda8;

    move-object v0, p4

    move-object v1, p0

    move-wide v2, p1

    invoke-direct/range {v0 .. v6}, Lcom/supertws/dubokutv/FamilySyncPanel$$ExternalSyntheticLambda8;-><init>(Lcom/supertws/dubokutv/FamilySyncPanel;JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {p3, p4}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 272
    goto :goto_0

    .line 270
    :catch_0
    move-exception p3

    .line 271
    invoke-direct {p0, p1, p2}, Lcom/supertws/dubokutv/FamilySyncPanel;->isAuthGenerationActive(J)Z

    move-result p1

    if-eqz p1, :cond_1

    const-string p1, "\u521b\u5efa\u626b\u7801\u767b\u5f55"

    invoke-direct {p0, p1, p3}, Lcom/supertws/dubokutv/FamilySyncPanel;->showError(Ljava/lang/String;Ljava/lang/Exception;)V

    .line 273
    :cond_1
    :goto_0
    return-void
.end method

.method protected onAttachedToWindow()V
    .locals 3

    .line 490
    invoke-super {p0}, Landroid/widget/ScrollView;->onAttachedToWindow()V

    .line 492
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLock:Ljava/lang/Object;

    monitor-enter v0

    .line 493
    const/4 v1, 0x0

    :try_start_0
    iput-boolean v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->detached:Z

    .line 494
    iget v2, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->screen:I

    if-nez v2, :cond_0

    const/4 v1, 0x1

    .line 495
    :cond_0
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 496
    if-eqz v1, :cond_1

    invoke-direct {p0}, Lcom/supertws/dubokutv/FamilySyncPanel;->refreshLinkedProviders()V

    .line 497
    :cond_1
    return-void

    .line 495
    :catchall_0
    move-exception v1

    :try_start_1
    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v1
.end method

.method protected onDetachedFromWindow()V
    .locals 6

    .line 500
    const/4 v0, 0x1

    invoke-direct {p0, v0}, Lcom/supertws/dubokutv/FamilySyncPanel;->stopAuthPolling(Z)V

    .line 502
    iget-object v1, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLock:Ljava/lang/Object;

    monitor-enter v1

    .line 503
    :try_start_0
    iput-boolean v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->detached:Z

    .line 504
    iget-wide v2, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->providerRefreshGeneration:J

    const-wide/16 v4, 0x1

    add-long/2addr v2, v4

    iput-wide v2, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->providerRefreshGeneration:J

    .line 505
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->work:Ljava/util/concurrent/ExecutorService;

    .line 506
    const/4 v2, 0x0

    iput-object v2, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->work:Ljava/util/concurrent/ExecutorService;

    .line 507
    monitor-exit v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 508
    if-eqz v0, :cond_0

    invoke-interface {v0}, Ljava/util/concurrent/ExecutorService;->shutdownNow()Ljava/util/List;

    .line 509
    :cond_0
    invoke-super {p0}, Landroid/widget/ScrollView;->onDetachedFromWindow()V

    .line 510
    return-void

    .line 507
    :catchall_0
    move-exception v0

    :try_start_1
    monitor-exit v1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v0
.end method

.method protected onRequestFocusInDescendants(ILandroid/graphics/Rect;)Z
    .locals 1

    .line 131
    iget v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->screen:I

    if-nez v0, :cond_1

    .line 132
    iget-boolean v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->accountLinked:Z

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->cloudSyncToggle:Landroid/widget/LinearLayout;

    if-eqz v0, :cond_0

    goto :goto_0

    :cond_0
    iget-object v0, p0, Lcom/supertws/dubokutv/FamilySyncPanel;->authLinkButton:Landroid/widget/Button;

    .line 133
    :goto_0
    if-eqz v0, :cond_1

    invoke-virtual {v0, p1, p2}, Landroid/view/View;->requestFocus(ILandroid/graphics/Rect;)Z

    move-result p1

    return p1

    .line 135
    :cond_1
    invoke-super {p0, p1, p2}, Landroid/widget/ScrollView;->onRequestFocusInDescendants(ILandroid/graphics/Rect;)Z

    move-result p1

    return p1
.end method
