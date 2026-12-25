#!/bin/bash
# Builds the dive computer reader: libdivecomputer (LGPL 2.1, unmodified, pinned below) with glue.c, as one JavaScript
# file with the WebAssembly inside, then writes src/ble/reader.gen.ts. Runs in the emscripten/emsdk container:
#   docker run --rm -v "$PWD":/r emscripten/emsdk:6.0.0-or-newer bash /r/build.sh
set -eu
COMMIT=14f92934c0aedbba7a5aafe8915e8a96d944335c
command -v libtoolize >/dev/null && command -v autoreconf >/dev/null || { apt-get update -qq >/dev/null; apt-get install -y -qq autoconf automake libtool libtool-bin git >/dev/null 2>&1; }
W=/tmp/w; mkdir -p $W/lib; cd $W
[ -d src ] || { git clone --quiet https://github.com/libdivecomputer/libdivecomputer.git src; git -C src checkout --quiet $COMMIT; rm -rf src/.git; }
echo "$COMMIT" > src/revision
(cd src && autoreconf --install --force >/dev/null 2>&1)
(cd lib && emconfigure ../src/configure --host=wasm32-unknown-emscripten --disable-shared --enable-static --without-libusb --without-hidapi --without-bluez \
  --disable-examples --disable-doc --disable-pty CFLAGS="-Oz -include /r/sans_tiocgserial.h" >/dev/null && emmake make -j6 >/dev/null)
emcc /r/glue.c lib/src/.libs/libdivecomputer.a -Isrc/include -Ilib/include -Oz \
  -sMODULARIZE=1 -sEXPORT_NAME=createReader -sENVIRONMENT=web -sSINGLE_FILE=1 -sALLOW_MEMORY_GROWTH=1 -sFILESYSTEM=0 \
  -sEXPORTED_FUNCTIONS=_dl_download,_dl_list_ble,_dl_version,_malloc,_free -sEXPORTED_RUNTIME_METHODS=ccall,HEAPU8,UTF8ToString,stringToUTF8 \
  -sASYNCIFY=1 -sASYNCIFY_STACK_SIZE=65536 -o out.js
mkdir -p /r/out; cp out.js /r/out/reader.js; emcc --version | head -n 1 > /r/out/emcc.txt; chown -R 1001:1001 /r/out
ls -l /r/out
