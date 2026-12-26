# DECtalk 4.99 for Linux: restored US English

A drop-in replacement for the official DECtalk 4.99 Linux release
(`ubuntu-latest.tar.gz` from [dectalk/dectalk](https://github.com/dectalk/dectalk/releases/tag/2023-10-30)).
Only American English changes. Everything else in the archive is byte-for-byte the same.

## Download

[`ubuntu-latest.tar.gz`](https://github.com/dgomez42/dectalk-linux/releases/download/4.99-us-2/ubuntu-latest.tar.gz)

The SHA-256 checksum is next to it in the release as `ubuntu-latest.tar.gz.sha256`.

If your Dockerfile or script downloads the official release, change the URL and checksum. Nothing else
needs to change. The folders, file names, `say`, `lib/libtts.so` and `DECtalk.conf` are all the same.

## What's different

Three files are replaced:

| File | Now |
|------|-----|
| `lib/libtts_us.so` | The restored US engine |
| `dic/dtalk_us.dic` | The matching US dictionary |
| `tools/say_demo_us` | Rebuilt with the restored engine. It takes the same options as before. |

The restored engine has:

- the classic DECtalk 4.0-style intonation
- voice definitions from the DECtalk user manual
- working singing (every note exactly A = 440, smooth glides)
- smooth head size: every voice keeps its own loudness from head size 65 to 145, without clipping
- speaking rates from 20 to 960 words a minute: fast speech keeps its pitch and formants, slow speech
  glides instead of holding still, and sung notes keep their length at every rate
- fixes for crashes and squawks, for example `[:phoneme on][s<1,20>][s<1,20>]` and `[:dial:1234]`

The UK English, Spanish, Latin American Spanish, German and French engines and dictionaries are untouched.

## How it works

The three US files are the native Linux x86_64 build of [dgomez42/dectalk](https://github.com/dgomez42/dectalk)
(release `v4.99-classic-4`), the same source as its Windows `DECtalk.dll`. Earlier versions of this kit ran
the 32-bit Windows engine in a small x86 interpreter; the engine now builds natively, so that is no longer
needed.

`libtts_us.so` provides the full DECtalk API, so it works through the official multi-language
`libtts.so` loader and can also be linked directly, including callbacks with index marks and in-memory
output.

It needs glibc 2.38 or later (Ubuntu 24.04, Debian 13, Fedora 39 or newer). The official library needs 2.34.

## Building

On x86_64 Linux with gcc, python3 and curl (gcc only builds the test program):

```
./build.sh
```

The script downloads two inputs pinned by SHA-256: the dgomez42/dectalk Linux release and the official
release. It then makes `out/ubuntu-latest.tar.gz` with the three US files replaced. Publishing a release runs the same
script on GitHub Actions and attaches the tarball and its checksum. The tarball's checksum
differs from the published one only because of file timestamps.

## Testing

`out/test.sh` (from `test/test.sh`) runs on x86_64 Linux or in a `linux/amd64` container. It checks:

- the official `say` through `libtts.so`, and `say_demo_us`, produce the same output
- rates from 20 to 960 work, and sung notes keep their length at 450 words a minute
- in-memory output and index-mark callbacks work, both through `libtts.so` and when loading `libtts_us.so` directly
- the other languages still work
