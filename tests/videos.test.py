#!/usr/bin/python3
"""My Videos scanner (bin/om-pg-videos): PYTHONDONTWRITEBYTECODE=1 python3 tests/videos.test.py"""

from contextlib import redirect_stdout
import importlib.machinery
import importlib.util
import io
import json
import os
import pathlib
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
loader = importlib.machinery.SourceFileLoader("om_pg_videos", os.path.join(ROOT, "bin", "om-pg-videos"))
spec = importlib.util.spec_from_loader("om_pg_videos", loader)
mod = importlib.util.module_from_spec(spec)
loader.exec_module(mod)

failures = 0


def check(name, ok, detail=""):
    global failures
    print(("ok   " if ok else "FAIL ") + name + ("" if ok or not detail else " (%s)" % (detail,)))
    if not ok:
        failures += 1


with tempfile.TemporaryDirectory() as tmp:
    root = pathlib.Path(tmp)
    folder_a = root / "folder-a"
    folder_b = root / "folder-b"
    cache = root / "cache"
    folder_a.mkdir()
    folder_b.mkdir()
    cache.mkdir()

    # Existing cached video in folder A
    vid_a = folder_a / "clip-a.mp4"
    vid_a.write_bytes(b"\x00" * 2048)
    st_a = vid_a.stat()
    thumb_a = cache / "thumbs" / "a.jpg"
    thumb_a.parent.mkdir(parents=True, exist_ok=True)
    thumb_a.write_bytes(b"jpg")
    known_file = cache / "videos.json"
    known_file.write_text(json.dumps({
        str(vid_a): {"size": st_a.st_size, "mtime": int(st_a.st_mtime), "duration": 42, "thumb": str(thumb_a)}
    }))

    # 12 videos in folder B so the mid-scan save at n == 9 triggers before completion
    for i in range(12):
        (folder_b / f"clip-{i:02d}.mp4").write_bytes(b"\x00" * 2048)

    class StopMidScan(Exception):
        pass

    orig_save = mod.save
    orig_dur = mod.duration_of
    orig_thumb = mod.thumb_of
    saves = 0

    def spy_save(path, data):
        global saves
        saves += 1
        orig_save(path, data)
        if saves == 1:
            raise StopMidScan()

    def fake_thumb(path, out):
        out.write_bytes(b"jpg")
        return str(out)

    mod.save = spy_save
    mod.duration_of = lambda path: 10
    mod.thumb_of = fake_thumb
    argv = sys.argv
    sys.argv = ["om-pg-videos", str(folder_b), str(cache)]
    try:
        try:
            with redirect_stdout(io.StringIO()):
                mod.main()
        except StopMidScan:
            pass
    finally:
        sys.argv = argv
        mod.save = orig_save
        mod.duration_of = orig_dur
        mod.thumb_of = orig_thumb

    saved = json.loads(known_file.read_text())
    check("mid-scan save happened", saves == 1, saves)
    check("mid-scan save keeps other folder's cached video", str(vid_a) in saved, list(saved.keys())[:3])
    check("other folder's cached metadata stays intact",
          saved.get(str(vid_a), {}).get("duration") == 42 and saved.get(str(vid_a), {}).get("thumb") == str(thumb_a),
          saved.get(str(vid_a)))

print("\n%d failed" % failures if failures else "\nall good")
sys.exit(1 if failures else 0)
