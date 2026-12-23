.class public final synthetic Lcom/supertws/dubokutv/ProgressSyncJobService$$ExternalSyntheticLambda0;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Lcom/supertws/dubokutv/ProgressSyncJobService;

.field public final synthetic f$1:J

.field public final synthetic f$2:[Z

.field public final synthetic f$3:Landroid/content/Context;

.field public final synthetic f$4:Landroid/app/job/JobParameters;


# direct methods
.method public synthetic constructor <init>(Lcom/supertws/dubokutv/ProgressSyncJobService;J[ZLandroid/content/Context;Landroid/app/job/JobParameters;)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/supertws/dubokutv/ProgressSyncJobService$$ExternalSyntheticLambda0;->f$0:Lcom/supertws/dubokutv/ProgressSyncJobService;

    iput-wide p2, p0, Lcom/supertws/dubokutv/ProgressSyncJobService$$ExternalSyntheticLambda0;->f$1:J

    iput-object p4, p0, Lcom/supertws/dubokutv/ProgressSyncJobService$$ExternalSyntheticLambda0;->f$2:[Z

    iput-object p5, p0, Lcom/supertws/dubokutv/ProgressSyncJobService$$ExternalSyntheticLambda0;->f$3:Landroid/content/Context;

    iput-object p6, p0, Lcom/supertws/dubokutv/ProgressSyncJobService$$ExternalSyntheticLambda0;->f$4:Landroid/app/job/JobParameters;

    return-void
.end method


# virtual methods
.method public final run()V
    .locals 6

    iget-object v0, p0, Lcom/supertws/dubokutv/ProgressSyncJobService$$ExternalSyntheticLambda0;->f$0:Lcom/supertws/dubokutv/ProgressSyncJobService;

    iget-wide v1, p0, Lcom/supertws/dubokutv/ProgressSyncJobService$$ExternalSyntheticLambda0;->f$1:J

    iget-object v3, p0, Lcom/supertws/dubokutv/ProgressSyncJobService$$ExternalSyntheticLambda0;->f$2:[Z

    iget-object v4, p0, Lcom/supertws/dubokutv/ProgressSyncJobService$$ExternalSyntheticLambda0;->f$3:Landroid/content/Context;

    iget-object v5, p0, Lcom/supertws/dubokutv/ProgressSyncJobService$$ExternalSyntheticLambda0;->f$4:Landroid/app/job/JobParameters;

    invoke-virtual/range {v0 .. v5}, Lcom/supertws/dubokutv/ProgressSyncJobService;->lambda$onStartJob$0$com-supertws-dubokutv-ProgressSyncJobService(J[ZLandroid/content/Context;Landroid/app/job/JobParameters;)V

    return-void
.end method
