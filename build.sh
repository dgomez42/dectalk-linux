#!/bin/bash
# Makes the drop-in ubuntu-latest.tar.gz: the official dectalk/dectalk 4.99 Linux release with its three
# US English files replaced by the restored US engine, built natively for Linux by dgomez42/dectalk.
# Needs: python3, curl, sha256sum. Output goes to ./out
set -e
cd "$(dirname "$0")"
mkdir -p out/fetch
get() {   # url sha256 file
  [ -f "$3" ] && echo "$2  $3" | sha256sum -c --quiet 2>/dev/null && return 0
  curl -fL --retry 3 -o "$3" "$1"
  echo "$2  $3" | sha256sum -c --quiet || { echo "checksum mismatch: $3"; exit 1; }
}
# The restored US English DECtalk 4.99 (Linux x86_64 build of dgomez42/dectalk), pinned by release and checksum
get https://github.com/dgomez42/dectalk/releases/download/v4.99-classic-4/dectalk-linux-x86_64.tar.gz \
    c9244d78378bc3ee75958a5b09c0e6bdb8b3d9e4b21be7b5eb096b2e1c970c65 out/fetch/dectalk-linux-x86_64.tar.gz
# The official 4.99 Linux release this replaces the US files in
get https://github.com/dectalk/dectalk/releases/download/2023-10-30/ubuntu-latest.tar.gz \
    185d94dbb5f51f6f866a4d4521b39eba486095753d21d398578cc573604e3b0c out/fetch/ubuntu-latest.tar.gz

# Drop-in tarball: the official release with only the 3 US files replaced
python3 - <<'P'
import tarfile, io, time
names = ['lib/libtts_us.so', 'dic/dtalk_us.dic', 'tools/say_demo_us']
new = {}
with tarfile.open('out/fetch/dectalk-linux-x86_64.tar.gz', 'r:gz') as r:
    for m in r:
        n = m.name[2:] if m.name.startswith('./') else m.name
        if n in names and m.isfile(): new['./' + n] = r.extractfile(m).read()
missing = [n for n in names if './' + n not in new]
if missing: raise SystemExit('not in the dgomez42/dectalk release: ' + ', '.join(missing))
for n, d in new.items(): open('out/' + n.split('/')[-1], 'wb').write(d)
now = int(time.time())
with tarfile.open('out/fetch/ubuntu-latest.tar.gz', 'r:gz') as a, tarfile.open('out/ubuntu-latest.tar.gz', 'w:gz', format=a.format) as b:
    for m in a:
        if m.name in new:
            d = new[m.name]; m.size = len(d); m.mtime = now; b.addfile(m, io.BytesIO(d))
        elif m.isfile(): b.addfile(m, a.extractfile(m))
        else: b.addfile(m)
P
gcc -O1 test/memtest.c -o out/memtest -ldl
cp test/test.sh out/test.sh; chmod +x out/test.sh
echo "Built out/ubuntu-latest.tar.gz (test with out/test.sh on x86_64 Linux)"
