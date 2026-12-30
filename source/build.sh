#!/bin/bash
# Builds the port for the RK3326 (32-bit ARM) on a Linux PC with git and Docker.
# The program ends up in source/work/build/rk3326/mvc2. No game disc is needed to build.
set -e
cd "$(dirname "$(readlink -f "$0")")"
UPSTREAM=https://github.com/g-guthrie/mvc2-port-and-decomp
COMMIT=efcb017d5

if [ "$1" = --inside ]; then   # in the container, the source is in /src
  if ! command -v arm-linux-gnueabihf-ld >/dev/null || [ ! -e /usr/lib/arm-linux-gnueabihf/libSDL2-2.0.so.0 ]; then
    dpkg --add-architecture armhf; apt-get update -qq
    DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends clang lld llvm cmake ninja-build python3 python3-pyelftools \
      perl git wasi-libc gcc-arm-linux-gnueabihf libc6-dev-armhf-cross libsdl2-dev:armhf
  fi
  cmake -S /src/port -B /src/build/rk3326 -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_TOOLCHAIN_FILE=/src/port/cmake/armhf-clang.cmake
  ninja -C /src/build/rk3326 mvc2
  [ -z "$OWNER" ] || chown -R "$OWNER" /src/build
  exit
fi

if [ ! -d work ]; then
  git clone "$UPSTREAM" work
  git -C work checkout -q "$COMMIT"
  git -C work apply --index ../rk3326.patch
fi
docker run --rm -e OWNER="$(id -u):$(id -g)" -v "$PWD/work:/src" -v "$PWD/build.sh:/build.sh:ro" debian:trixie bash /build.sh --inside
ls -la work/build/rk3326/mvc2
