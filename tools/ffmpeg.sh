#!/bin/bash
# FFmpeg para la consola: solo lo que lee la música (ATRAC3 y ATRAC3plus) y las películas (H.264) del juego. Lo llama
# compilar.ps1, con el bash de Git y dentro del entorno «store» de Visual Studio.
#   ffmpeg.sh <ffmpeg-7.1.5.tar.xz> <carpeta donde se compila> <carpeta de make.exe> <carpeta donde se deja>
set -e
codigo="$(cygpath -u "$1")"; obra="$(cygpath -u "$2")"; destino="$(cygpath -u "$4")"
PATH="$(cygpath -u "$3"):$PATH"
mkdir -p "$obra/src" "$destino"
cd "$obra"
tar -xJf "$codigo" -C src --strip-components=1

# La carpeta tiene que llamarse «src»: con ese nombre, configure escribe rutas relativas. Las otras serían las de bash, y
# make.exe es un programa de Windows y no las entiende.
src/configure \
    --toolchain=msvc --arch=x86_64 --target-os=win32 --enable-cross-compile --host-cc=cl.exe \
    --prefix=/ffmpeg \
    --extra-cflags="-MD -DWINAPI_FAMILY=WINAPI_FAMILY_APP -D_WIN32_WINNT=0x0A00" \
    --extra-ldflags="-APPCONTAINER WindowsApp.lib" \
    --enable-shared --disable-static --disable-programs --disable-doc \
    --disable-avdevice --disable-avformat --disable-avfilter --disable-swscale --disable-swresample \
    --disable-network --disable-autodetect --disable-everything \
    --enable-decoder=atrac3,atrac3p,h264 \
    --disable-x86asm --disable-debug

# CCDEP y HOSTCCDEP apuntan qué habría que rehacer si se tocara el código, y aquí no se toca. Con un make.exe de Windows
# fallan: por el camino se pierde una barra invertida.
make -j"$(nproc)" CCDEP= HOSTCCDEP=
make install DESTDIR=salida CCDEP= HOSTCCDEP=
cp -r salida/ffmpeg/bin salida/ffmpeg/include "$destino"
cp src/COPYING.LGPLv2.1 "$destino"        # lo último: si está esto, está todo
