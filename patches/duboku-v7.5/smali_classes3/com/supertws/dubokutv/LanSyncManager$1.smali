.class Lcom/supertws/dubokutv/LanSyncManager$1;
.super Ljava/lang/Object;
.source "LanSyncManager.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/supertws/dubokutv/LanSyncManager;->startReceiver()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/supertws/dubokutv/LanSyncManager;

.field final synthetic val$generation:J


# direct methods
.method constructor <init>(Lcom/supertws/dubokutv/LanSyncManager;J)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 177
    iput-object p1, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iput-wide p2, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->val$generation:J

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 12

    .line 180
    nop

    .line 181
    nop

    .line 183
    const/4 v0, 0x1

    const/4 v1, 0x0

    const/4 v2, 0x0

    :try_start_0
    new-instance v3, Ljava/net/DatagramSocket;

    const/16 v4, 0x2694

    invoke-direct {v3, v4}, Ljava/net/DatagramSocket;-><init>(I)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_1
    .catchall {:try_start_0 .. :try_end_0} :catchall_3

    .line 184
    :try_start_1
    iget-object v4, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v4
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0
    .catchall {:try_start_1 .. :try_end_1} :catchall_6

    .line 185
    :try_start_2
    iget-object v5, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-boolean v5, v5, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRunning:Z

    if-eqz v5, :cond_6

    iget-object v5, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-wide v5, v5, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverGeneration:J

    iget-wide v7, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->val$generation:J

    cmp-long v9, v5, v7

    if-eqz v9, :cond_0

    goto/16 :goto_2

    .line 188
    :cond_0
    iget-object v5, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iput-object v3, v5, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverSocket:Ljava/net/DatagramSocket;

    .line 189
    iget-object v5, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iput v2, v5, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRetryCount:I

    .line 190
    monitor-exit v4
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 191
    :try_start_3
    invoke-virtual {v3, v0}, Ljava/net/DatagramSocket;->setBroadcast(Z)V

    .line 192
    const/16 v4, 0x2000

    new-array v5, v4, [B

    .line 193
    const-string v6, "LanSyncManager"

    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    const-string v8, "LanSync UDP Receiver running on port 9876 [Device="

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    sget-object v8, Lcom/supertws/dubokutv/LanSyncManager;->sCurrentDeviceId:Ljava/lang/String;

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    const-string v8, "]"

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    invoke-static {v6, v7}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 194
    :goto_0
    iget-object v6, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-boolean v6, v6, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRunning:Z

    if-eqz v6, :cond_2

    iget-object v6, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-wide v6, v6, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverGeneration:J

    iget-wide v8, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->val$generation:J

    cmp-long v10, v6, v8

    if-nez v10, :cond_2

    .line 195
    new-instance v6, Ljava/net/DatagramPacket;

    invoke-direct {v6, v5, v4}, Ljava/net/DatagramPacket;-><init>([BI)V

    .line 196
    invoke-virtual {v3, v6}, Ljava/net/DatagramSocket;->receive(Ljava/net/DatagramPacket;)V

    .line 197
    new-instance v7, Ljava/lang/String;

    invoke-virtual {v6}, Ljava/net/DatagramPacket;->getData()[B

    move-result-object v8

    invoke-virtual {v6}, Ljava/net/DatagramPacket;->getLength()I

    move-result v9

    sget-object v10, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v7, v8, v2, v9, v10}, Ljava/lang/String;-><init>([BIILjava/nio/charset/Charset;)V

    .line 198
    iget-object v8, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    invoke-virtual {v6}, Ljava/net/DatagramPacket;->getAddress()Ljava/net/InetAddress;

    move-result-object v9

    if-eqz v9, :cond_1

    invoke-virtual {v6}, Ljava/net/DatagramPacket;->getAddress()Ljava/net/InetAddress;

    move-result-object v6

    invoke-virtual {v6}, Ljava/net/InetAddress;->getHostAddress()Ljava/lang/String;

    move-result-object v6

    goto :goto_1

    :cond_1
    move-object v6, v1

    :goto_1
    invoke-static {v8, v7, v6}, Lcom/supertws/dubokutv/LanSyncManager;->access$000(Lcom/supertws/dubokutv/LanSyncManager;Ljava/lang/String;Ljava/lang/String;)V
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_0
    .catchall {:try_start_3 .. :try_end_3} :catchall_6

    .line 199
    goto :goto_0

    .line 206
    :cond_2
    invoke-virtual {v3}, Ljava/net/DatagramSocket;->isClosed()Z

    move-result v0

    if-nez v0, :cond_3

    .line 207
    invoke-virtual {v3}, Ljava/net/DatagramSocket;->close()V

    .line 209
    :cond_3
    iget-object v0, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v0

    .line 210
    :try_start_4
    iget-object v4, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v4, v4, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverSocket:Ljava/net/DatagramSocket;

    if-ne v4, v3, :cond_4

    .line 211
    iget-object v3, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iput-object v1, v3, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverSocket:Ljava/net/DatagramSocket;

    .line 213
    :cond_4
    iget-object v1, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-wide v3, v1, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverGeneration:J

    iget-wide v5, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->val$generation:J

    cmp-long v1, v3, v5

    if-nez v1, :cond_5

    .line 214
    iget-object v1, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iput-boolean v2, v1, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRunning:Z

    .line 215
    nop

    .line 219
    :cond_5
    monitor-exit v0

    goto/16 :goto_6

    :catchall_0
    move-exception v1

    monitor-exit v0
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    throw v1

    .line 186
    :cond_6
    :goto_2
    :try_start_5
    monitor-exit v4
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    .line 206
    invoke-virtual {v3}, Ljava/net/DatagramSocket;->isClosed()Z

    move-result v0

    if-nez v0, :cond_7

    .line 207
    invoke-virtual {v3}, Ljava/net/DatagramSocket;->close()V

    .line 209
    :cond_7
    iget-object v5, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v5

    .line 210
    :try_start_6
    iget-object v0, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v0, v0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverSocket:Ljava/net/DatagramSocket;

    if-ne v0, v3, :cond_8

    .line 211
    iget-object v0, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverSocket:Ljava/net/DatagramSocket;

    .line 213
    :cond_8
    iget-object v0, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-wide v0, v0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverGeneration:J

    iget-wide v3, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->val$generation:J

    cmp-long v6, v0, v3

    if-nez v6, :cond_9

    .line 214
    iget-object v0, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iput-boolean v2, v0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRunning:Z

    .line 215
    nop

    .line 219
    :cond_9
    monitor-exit v5

    .line 186
    return-void

    .line 219
    :catchall_1
    move-exception v0

    monitor-exit v5
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_1

    throw v0

    .line 190
    :catchall_2
    move-exception v5

    :try_start_7
    monitor-exit v4
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_2

    :try_start_8
    throw v5
    :try_end_8
    .catch Ljava/lang/Exception; {:try_start_8 .. :try_end_8} :catch_0
    .catchall {:try_start_8 .. :try_end_8} :catchall_6

    .line 200
    :catch_0
    move-exception v4

    goto :goto_4

    .line 206
    :catchall_3
    move-exception v0

    move-object v4, v1

    :goto_3
    const/4 v3, 0x0

    goto/16 :goto_7

    .line 200
    :catch_1
    move-exception v4

    move-object v3, v1

    .line 201
    :goto_4
    :try_start_9
    iget-object v5, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-boolean v5, v5, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRunning:Z

    if-eqz v5, :cond_a

    iget-object v5, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-wide v5, v5, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverGeneration:J

    iget-wide v7, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->val$generation:J
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_6

    cmp-long v9, v5, v7

    if-nez v9, :cond_a

    .line 202
    goto :goto_5

    .line 204
    :cond_a
    const/4 v0, 0x0

    :goto_5
    :try_start_a
    const-string v5, "LanSyncManager"

    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "Receiver stopped: "

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v4}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v6, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-static {v5, v4}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_5

    .line 206
    if-eqz v3, :cond_b

    invoke-virtual {v3}, Ljava/net/DatagramSocket;->isClosed()Z

    move-result v4

    if-nez v4, :cond_b

    .line 207
    invoke-virtual {v3}, Ljava/net/DatagramSocket;->close()V

    .line 209
    :cond_b
    iget-object v4, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v4

    .line 210
    :try_start_b
    iget-object v5, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v5, v5, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverSocket:Ljava/net/DatagramSocket;

    if-ne v5, v3, :cond_c

    .line 211
    iget-object v3, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iput-object v1, v3, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverSocket:Ljava/net/DatagramSocket;

    .line 213
    :cond_c
    iget-object v1, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-wide v5, v1, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverGeneration:J

    iget-wide v7, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->val$generation:J

    cmp-long v1, v5, v7

    if-nez v1, :cond_d

    .line 214
    iget-object v1, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iput-boolean v2, v1, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRunning:Z

    .line 215
    if-eqz v0, :cond_d

    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v0

    if-eqz v0, :cond_d

    .line 216
    iget-object v0, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    invoke-virtual {v0}, Lcom/supertws/dubokutv/LanSyncManager;->scheduleReceiverRestartLocked()V

    .line 219
    :cond_d
    monitor-exit v4

    .line 220
    :goto_6
    nop

    .line 221
    return-void

    .line 219
    :catchall_4
    move-exception v0

    monitor-exit v4
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_4

    throw v0

    .line 206
    :catchall_5
    move-exception v4

    move-object v11, v3

    move v3, v0

    move-object v0, v4

    move-object v4, v11

    goto :goto_7

    :catchall_6
    move-exception v0

    move-object v4, v3

    goto :goto_3

    :goto_7
    if-eqz v4, :cond_e

    invoke-virtual {v4}, Ljava/net/DatagramSocket;->isClosed()Z

    move-result v5

    if-nez v5, :cond_e

    .line 207
    invoke-virtual {v4}, Ljava/net/DatagramSocket;->close()V

    .line 209
    :cond_e
    iget-object v5, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v5

    .line 210
    :try_start_c
    iget-object v6, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v6, v6, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverSocket:Ljava/net/DatagramSocket;

    if-ne v6, v4, :cond_f

    .line 211
    iget-object v4, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iput-object v1, v4, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverSocket:Ljava/net/DatagramSocket;

    .line 213
    :cond_f
    iget-object v1, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-wide v6, v1, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverGeneration:J

    iget-wide v8, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->val$generation:J

    cmp-long v1, v6, v8

    if-nez v1, :cond_10

    .line 214
    iget-object v1, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iput-boolean v2, v1, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRunning:Z

    .line 215
    if-eqz v3, :cond_10

    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v1

    if-eqz v1, :cond_10

    .line 216
    iget-object v1, p0, Lcom/supertws/dubokutv/LanSyncManager$1;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    invoke-virtual {v1}, Lcom/supertws/dubokutv/LanSyncManager;->scheduleReceiverRestartLocked()V

    .line 219
    :cond_10
    monitor-exit v5
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_7

    .line 220
    throw v0

    .line 219
    :catchall_7
    move-exception v0

    :try_start_d
    monitor-exit v5
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_7

    throw v0
.end method
