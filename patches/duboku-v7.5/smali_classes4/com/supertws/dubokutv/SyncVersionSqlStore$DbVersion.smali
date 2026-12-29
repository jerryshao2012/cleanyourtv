.class final Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;
.super Ljava/lang/Object;
.source "SyncVersionSqlStore.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/supertws/dubokutv/SyncVersionSqlStore;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "DbVersion"
.end annotation


# instance fields
.field final recordModifiedAt:J

.field final version:Lcom/supertws/dubokutv/SyncVersion;


# direct methods
.method constructor <init>(Lcom/supertws/dubokutv/SyncVersion;J)V
    .locals 0

    .line 106
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 107
    iput-object p1, p0, Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;->version:Lcom/supertws/dubokutv/SyncVersion;

    .line 108
    iput-wide p2, p0, Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;->recordModifiedAt:J

    .line 109
    return-void
.end method
