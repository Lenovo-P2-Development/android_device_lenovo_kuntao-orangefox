#!/usr/bin/env python3
"""Stage exact Kuntao recovery build inputs from an authorized local build."""
import argparse
import hashlib
from pathlib import Path
import shutil
import sys

def digest(path):
    with path.open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--kernel', required=True, type=Path,
                        help='Kuntao Image.gz-dtb from the matching kernel build')
    parser.add_argument('--vendor', required=True, type=Path,
                        help='Root of the matching extracted/built vendor partition')
    args = parser.parse_args()
    root = Path(__file__).resolve().parent
    work = []
    for line in (root / 'prebuilt.sha256').read_text().splitlines():
        expected, rel = line.split(None, 1)
        if rel == 'prebuilt/Image.gz-dtb':
            source = args.kernel
        else:
            assert rel.startswith('recovery/root/vendor/')
            source = args.vendor / rel.removeprefix('recovery/root/vendor/')
        dest = root / rel
        if not source.is_file():
            raise SystemExit(f'Missing required input: {source}')
        if digest(source) != expected:
            raise SystemExit(f'SHA256 mismatch: {source}')
        if dest.exists() and digest(dest) != expected:
            raise SystemExit(f'Existing input differs, not overwriting: {dest}')
        work.append((source, dest, rel))
    for source, dest, rel in work:
        if not dest.exists():
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(source, dest)
        dest.chmod(0o755 if rel.endswith('/qseecomd') else 0o644)
    print(f'PASS: {len(work)} verified recovery build inputs')

if __name__ == '__main__':
    main()
