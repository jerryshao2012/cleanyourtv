import re
import sqlite3
import unittest
from pathlib import Path


class PlaybackWriteOrderTest(unittest.TestCase):
    def test_queued_older_playback_cannot_replace_newer_remote(self):
        smali = (Path(__file__).resolve().parents[1] / 'smali/androidx/work/impl/model/b.smali').read_text()
        sql = re.search(r'const-string v0, "(INSERT OR REPLACE INTO `records`[^\"]+)"', smali).group(1)
        db = sqlite3.connect(':memory:')
        self.addCleanup(db.close)
        db.execute('CREATE TABLE records (id TEXT PRIMARY KEY, name TEXT, episode TEXT, progressInMillis INTEGER, durationInMillis INTEGER, createdAt INTEGER, modifiedAt INTEGER, videoPageUrl TEXT, detailPageUrl TEXT, posterUrl TEXT)')
        row = ('id', 'show', '28', 2000, 10000, 1, 200, '', 'detail', '')
        db.execute(sql, row)
        db.execute(sql, ('id', 'show', '47', 1000, 10000, 1, 100, '', 'detail', ''))
        self.assertEqual(db.execute('SELECT episode, modifiedAt FROM records').fetchone(), ('28', 200))
        db.execute(sql, ('other-id', 'show', '47', 1000, 10000, 1, 100, '', 'detail', ''))
        self.assertEqual(db.execute('SELECT count(*) FROM records').fetchone(), (1,))
        db.execute(sql, ('id', 'show', '47', 1000, 10000, 1, 300, '', 'detail', ''))
        self.assertEqual(db.execute('SELECT episode, modifiedAt FROM records').fetchone(), ('47', 300))


    def test_room_transaction_and_pause_compare_and_set(self):
        patch = Path(__file__).resolve().parents[1]
        pkg = patch / 'smali_classes3/com/supertws/dubokutv'
        adapter = (patch / 'smali/androidx/work/impl/model/b.smali').read_text()
        write = (pkg / 'PlaybackWrite.smali').read_text()
        save = next(pkg.glob('presentation/screens/videoPlayer/*saveRecord*2.smali')).read_text()
        insert = re.search(r'"(INSERT OR REPLACE INTO `records`[^"]+)"', adapter).group(1)
        cleanup = re.search(r'"(DELETE FROM records[^"]+)"', write).group(1)
        self.assertRegex(write, r'(?s)room/z;->f.*room/util/a;->i.*if-eqz v0, :done.*DELETE FROM records.*:done.*Integer;->valueOf')
        self.assertRegex(save, r'(?s)PlaybackWrite;-><init>.*room/util/a;->m.*:goto_2\s+check-cast p1, Ljava/lang/Integer;.*if-gtz v1, :committed\s+return-object v3\s+:committed.*->onPlaybackSaveCommitted')
        db = sqlite3.connect(':memory:')
        self.addCleanup(db.close)
        db.execute('CREATE TABLE records (id TEXT PRIMARY KEY, name TEXT, episode TEXT CHECK(episode != "bad"), progressInMillis INTEGER, durationInMillis INTEGER, createdAt INTEGER, modifiedAt INTEGER, videoPageUrl TEXT, detailPageUrl TEXT, posterUrl TEXT)')

        def commit(key, episode, modified):
            with db:
                db.execute(insert, (key, 'show', episode, 30000, 100000, 1, modified, '', 'detail', ''))
                changed = db.execute('SELECT changes()').fetchone()[0]
                if changed:
                    db.execute(cleanup, (key, 'show', 'detail', modified))
                return changed

        self.assertEqual(commit('id', '28', 200), 1)
        for key in ('id', 'other'):
            self.assertEqual(commit(key, '47', 100), 0)
            self.assertEqual(commit(key, '47', 200), 0)
        db.execute(insert, ('alias', 'alias', '47', 90000, 100000, 1, 200, '', 'detail', ''))
        self.assertEqual(db.execute('SELECT changes()').fetchone(), (0,))
        with self.assertRaises(sqlite3.IntegrityError):
            commit('other', 'bad', 300)
        db.execute("CREATE TRIGGER fail BEFORE DELETE ON records BEGIN SELECT RAISE(ABORT,'fail'); END")
        with self.assertRaises(sqlite3.IntegrityError):
            commit('other', '47', 300)
        db.execute('DROP TRIGGER fail')
        self.assertEqual(db.execute('SELECT id, modifiedAt FROM records').fetchall(), [('id', 200)])
        self.assertEqual(commit('other', '47', 300), 1)
        self.assertEqual(db.execute('SELECT id FROM records').fetchall(), [('other',)])
        where = re.search(r'db.update\("records", values, "([^"]+)"', (patch / 'LanSyncManager.java').read_text()).group(1)
        for episode, version in [('28', 300), ('47', 200)]:
            self.assertEqual(db.execute('UPDATE records SET progressInMillis=90000 WHERE ' + where,
                                        ('other', 'show', episode, version)).rowcount, 0)
        self.assertEqual(db.execute('SELECT progressInMillis FROM records').fetchone(), (30000,))
        db.execute(insert, ('other', 'show', '47', 10000, 100000, 1, 301, '', 'detail', ''))
        self.assertEqual(db.execute('SELECT progressInMillis FROM records').fetchall(), [(10000,)])
        self.assertRegex(write, r'(?s)RoomClock;->next.*room/z;->f.*if-eqz v0, :done.*RoomClock;->write.*:done')
        for player in ('TvVideoPlayerKt$TvVideoPlayer$7$1', 'VideoPlayerKt$VideoPlayer$6$1'):
            self.assertIn('LanSyncManager;->nextPlaybackRevision()J',
                          (pkg / 'presentation/screens/videoPlayer' / (player + '.smali')).read_text())


if __name__ == '__main__':
    unittest.main()
