#
# Copyright 2026-2027 Scott Gigawatt
#
# SPDX-License-Identifier: Apache-2.0
#
# test-site-export.py: Verify that exporting and cleaning preserve operator files.
#

"""Exercise the exact site publisher against disposable local directories."""

from pathlib import Path
from subprocess import run
from sys import executable
from tempfile import TemporaryDirectory

SCRIPT = Path(__file__).resolve().parents[2] / "docker" / "publish-site.py"

with TemporaryDirectory() as directory:
    fixture = Path(directory)
    output = fixture / "output"
    source = fixture / "stage"
    output.mkdir()
    source.mkdir()
    (source / "index.html").write_text("<p>Staged</p>", encoding="utf-8")
    (source / "old.html").write_text("<p>Old</p>", encoding="utf-8")
    (output / "keep.txt").write_text("operator file", encoding="utf-8")

    # An unrelated, unmarked directory is rejected before any writes.
    failed = run([executable, SCRIPT, source, output], capture_output=True, check=False)
    assert failed.returncode != 0
    assert sorted(p.name for p in output.iterdir()) == ["keep.txt"]

    # A managed export replaces its own files and keeps unrelated additions.
    (output / "keep.txt").unlink()
    run([executable, SCRIPT, source, output], check=True)
    (output / "keep.txt").write_text("operator file", encoding="utf-8")
    (source / "old.html").unlink()
    run([executable, SCRIPT, source, output], check=True)
    assert not (output / "old.html").exists()

    run([executable, SCRIPT, "--clean", output], check=True)
    assert sorted(p.name for p in output.iterdir()) == ["keep.txt"]

    # Never follow a symlink into another directory or replace its target.
    (output / "keep.txt").unlink()
    run([executable, SCRIPT, source, output], check=True)
    outside = fixture / "outside.html"
    outside.write_text("untouched", encoding="utf-8")
    (output / "index.html").unlink()
    (output / "index.html").symlink_to(outside)
    failed = run([executable, SCRIPT, source, output], capture_output=True, check=False)
    assert failed.returncode != 0
    assert outside.read_text(encoding="utf-8") == "untouched"
