#!/usr/bin/env python3
import re
import sys
from pathlib import Path

path = Path(sys.argv[1])
source = path.read_text()
marker = ".method public final G(Z)V\n    .locals 1\n"
method_start = source.find(marker)
if method_start < 0 or source.find(marker, method_start + len(marker)) >= 0:
    raise SystemExit(f"Unexpected n0.smali layout: {path}")
method_end = source.find(".end method", method_start)
if method_end < 0:
    raise SystemExit(f"Unexpected n0.smali layout: {path}")
body_start = method_start + len(marker)
body = source[body_start:method_end]
hook_pattern = re.compile(
    r"(?ms)^    if-nez p1, (?P<done>:cond_[\w$]+)\n"
    r".*?^    iget-object v0, p0, [^\n]+->y:Landroidx/media3/exoplayer/ExoPlayer;\n"
    r".*?^    check-cast v0, Landroidx/media3/exoplayer/h0;\n"
    r".*?^    invoke-virtual \{v0\}, Landroidx/media3/exoplayer/h0;->S\(\)Z\n"
    r".*?^    move-result v0\n"
    r".*?^    if-nez v0, (?P=done)\n"
    r".*?^    const/4 v0, 0x0\n"
    r".*?^    invoke-static \{v0\}, Lcom/supertws/dubokutv/LanSyncManager;->onActivityPause\(Landroid/app/Activity;\)V\n"
    r"(?:(?:[ \t]*\n)*(?:    \.line \d+\n(?:[ \t]*\n)*)?    (?P=done)\n)?"
)
hook = """.method public final G(Z)V
    .locals 1
    if-nez p1, :cond_sync_pause_done
    iget-object v0, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/n0;->y:Landroidx/media3/exoplayer/ExoPlayer;
    check-cast v0, Landroidx/media3/exoplayer/h0;
    invoke-virtual {v0}, Landroidx/media3/exoplayer/h0;->S()Z
    move-result v0
    if-nez v0, :cond_sync_pause_done
    const/4 v0, 0x0
    invoke-static {v0}, Lcom/supertws/dubokutv/LanSyncManager;->onActivityPause(Landroid/app/Activity;)V
    :cond_sync_pause_done
"""
clean_body, removed = hook_pattern.subn("", body)
if removed == 0 and "LanSyncManager;->onActivityPause(Landroid/app/Activity;)V" in body:
    raise SystemExit(f"Unrecognized pause hook in n0.smali: {path}")
updated = source[:method_start] + hook + clean_body + source[method_end:]

state_marker = ".method public final i(I)V\n    .locals 6\n"
state_start = updated.find(state_marker)
if state_start < 0 or updated.find(state_marker, state_start + len(state_marker)) >= 0:
    raise SystemExit(f"Unexpected n0.smali i(I)V layout: {path}")
state_end = updated.find(".end method", state_start)
if state_end < 0:
    raise SystemExit(f"Unexpected n0.smali i(I)V layout: {path}")
state_body_start = state_start + len(state_marker)
state_body = updated[state_body_start:state_end]
resume_pattern = re.compile(
    r"(?ms)^    const/4 v0, 0x3\n"
    r"(?:(?:[ \t]*\n)*^    if-eq p1, v0, (?P<check>:cond_[\w$]+)\n"
    r"(?:[ \t]*\n)*^    const/4 v0, 0x4\n"
    r"(?:[ \t]*\n)*^    if-ne p1, v0, (?P<done>:cond_[\w$]+)\n"
    r"(?:[ \t]*\n)*^    (?P=check)\n"
    r".*?^    invoke-static \{v0, v1, v2, v3\}, Lcom/supertws/dubokutv/LanSyncManager;->maybeAutoNextOnResume\(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;\)Z\n"
    r".*?^    return-void\n"
    r"(?:(?:[ \t]*\n)*(?:    \.line \d+\n(?:[ \t]*\n)*)?    (?P=done)\n)?"
    r"|(?:[ \t]*\n)*^    if-ne p1, v0, (?P<done_legacy>:cond_[\w$]+)\n"
    r".*?^    invoke-static \{v0, v1, v2, v3\}, Lcom/supertws/dubokutv/LanSyncManager;->maybeAutoNextOnResume\(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;\)Z\n"
    r".*?^    return-void\n"
    r"(?:(?:[ \t]*\n)*(?:    \.line \d+\n(?:[ \t]*\n)*)?    (?P=done_legacy)\n)?)"
)
resume_hook = """.method public final i(I)V
    .locals 6
    const/4 v0, 0x3
    if-eq p1, v0, :cond_sync_resume_check
    const/4 v0, 0x4
    if-ne p1, v0, :cond_sync_resume_done
    :cond_sync_resume_check
    iget-object v0, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/n0;->y:Landroidx/media3/exoplayer/ExoPlayer;
    iget-object v1, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/n0;->c:Lqa/f0;
    iget-object v2, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/n0;->b:Lcom/supertws/dubokutv/data/models/PlayModeSelection;
    iget-object v3, p0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/n0;->d:Lrb/k;
    invoke-static {v0, v1, v2, v3}, Lcom/supertws/dubokutv/LanSyncManager;->maybeAutoNextOnResume(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;)Z
    move-result v0
    if-eqz v0, :cond_sync_resume_done
    return-void
    :cond_sync_resume_done
"""
clean_state_body, removed_resume = resume_pattern.subn("", state_body)
if removed_resume == 0 and "LanSyncManager;->maybeAutoNextOnResume(" in state_body:
    raise SystemExit(f"Unrecognized resume hook in n0.smali: {path}")
updated = updated[:state_start] + resume_hook + clean_state_body + updated[state_end:]
path.write_text(updated)
