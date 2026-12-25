# InDive dive computer reader

The part of the [InDive](https://indive.io) app that reads dives from dive computers over Bluetooth. It runs [libdivecomputer](https://github.com/libdivecomputer/libdivecomputer) as WebAssembly.

| File | What it is |
|---|---|
| `libdivecomputer/` | the library, unchanged, at commit 14f92934c0aedbba7a5aafe8915e8a96d944335c |
| `glue.c` | the code that connects it to the app, changed from [libdivecomputer-wasm](https://github.com/Yotcha-Ez/libdivecomputer-wasm) at 5f38262 (the file names our changes) |
| `build.sh` | builds both into one JavaScript file |
| `pack.mjs` | puts that file into the app |
| `reader.js` | the result, as in the app |

## License

GNU Lesser General Public License, version 2.1 or later: see `COPYING`. No warranty.

You can change the library or the code around it, build it again and use it. Questions: hello@indive.io
