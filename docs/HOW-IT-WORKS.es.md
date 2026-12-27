# Cómo funciona

*(English: [HOW-IT-WORKS.md](HOW-IT-WORKS.md))*

## El camino, guion por guion

| Guion | Qué hace |
|---|---|
| `preparar.ps1` | Baja Yakumo en un commit concreto, le aplica `patches/01-yakumo-uwp.patch` y pone en su sitio `src/uwp_app.cpp`. Trae lo que va en el paquete —SDL3, Dozen, `dxil.dll`, la letra y el código de FFmpeg— y aquello con lo que se compila: las cabeceras de Vulkan, glslang y GNU make |
| `compilar.ps1` | Compila Yakumo para el PC, sin ventana: es quien lee tu imagen de disco y quien traduce el código. Parte la imagen (`disco.py`) y traduce el juego (`codigo.py`). Después, para la consola, compila FFmpeg (`ffmpeg.sh`), la biblioteca que hace las veces de Vulkan y, por último, el juego |
| `empaquetar.ps1` | Pone en el manifiesto el nombre de tu certificado y la versión, dibuja las imágenes que falten (`mosaicos.py`), y empaqueta y firma |

Lo que comparten está en `comun.ps1`: dónde va cada cosa, cómo se encuentra Visual Studio y cómo deja cada paso su registro.

## Un juego de PSP que es C++

Yakumo no emula el procesador de la PSP. Lee el código del juego y lo vuelve a escribir en C++: unos 22 millones de líneas. Son dos
partes. El programa principal está siempre, y acaba dentro de `Yakumo.exe`. Las otras 355 piezas se turnan en unos pocos sitios de la
memoria, y cada una se convierte en una biblioteca, en `overlays`. Cuando el juego carga una, Yakumo pone la biblioteca que le
corresponde, que reconoce por su código.

Lo que no esté traducido no se pierde: Yakumo tiene también un intérprete, más lento, que lo ejecuta. Por eso las piezas tienen que
salir de **la misma imagen con la que se juega**. Una traducción del juego que toque el código de una pieza la convierte en otra.

## Vulkan, donde no lo hay

Yakumo dibuja con Vulkan y con nada más, y una app en una Xbox tiene Direct3D 12 y nada más. **Dozen**, una parte de Mesa, es un Vulkan
hecho encima de Direct3D 12, y el port entero cuelga de él. Para echarlo a andar allí hicieron falta cuatro cosas:

- **Alguien que le lleve las llamadas.** En un PC, los programas llaman a `vulkan-1.dll`, que es del sistema y busca el controlador. La
  consola no la tiene, y Dozen solo contesta como contesta un controlador. `src/vulkan/` hace un `vulkan-1.dll` con las 109 funciones que
  Yakumo llama por su nombre: cada una le pide a Dozen la de verdad la primera vez, y se la queda. Yakumo no nota nada.
- **`dxil.dll`**, de Microsoft. Dozen traduce cada sombreador para Direct3D 12, y hace que esta biblioteca lo compruebe. Sin ella, ni
  siquiera arranca.
- **Una ventana.** La SDL de la consola no sabe nada de Vulkan, así que el parche le pide la superficie directamente a Dozen. Dozen toma
  la ventana del hilo que lo llama, y solo la tiene uno: el que la consola le da al juego.
- **El orden correcto de los colores en la pantalla**, que es BGRA. Con RGBA, el controlador de la consola se rompe en cuanto se dibuja
  algo. Yakumo ya coge BGRA cuando se le ofrecen los dos, así que no hay nada que cambiar; queda escrito para quien porte otra cosa.

## La pantalla en negro

Con todo eso en su sitio el juego corría, a 30 fotogramas por segundo, y la pantalla estaba en negro. La primera idea fue que a una app
se le da poca memoria. Era falsa: registrarla como juego no cambió nada.

Era la profundidad. Yakumo pregunta qué formatos valen, y coge el primero. La consola dice que sí a `D32_SFLOAT`, y después una imagen
de ese formato pide **0 bytes**: no se le puede dar memoria, y no se dibuja nada. Ahora el parche hace una imagen de cada formato antes
de elegirlo, y coge el primero que sí pide memoria, `D24_UNORM_S8_UINT`. Y si no se puede crear aquello sobre lo que dibuja el juego, el
registro lo dice. Antes se callaba.

## Las bibliotecas y la letra, dentro de una app

Una app carga sus propias bibliotecas por su ruta dentro del paquete. Averiguar esa ruta con `std::filesystem::relative` pasa por una
llamada que la consola niega, así que se usaba la ruta entera, y no se cargaba ninguna de las 355 piezas: `error 87`.
`lexically_relative` solo mira el texto, y sirve.

La letra se abre con las llamadas que se le permiten a una app, `CreateFile2` y `CreateFileMappingFromApp`.

## FFmpeg, sin MSYS2

La música del juego es ATRAC3 y ATRAC3plus, y sus películas, H.264. Yakumo las lee con FFmpeg, y nadie publica FFmpeg compilado para la
consola. `tools/ffmpeg.sh` lo compila, con esos tres decodificadores y nada más, en unos dos minutos.

Lo normal es hacerlo con MSYS2. Aquí basta el bash que viene con Git, junto con GNU make, que se compila con Visual Studio. Para quien
necesite un FFmpeg para otra cosa, esto es lo que tiene que estar bien:

- el entorno `store` de Visual Studio, con `-DWINAPI_FAMILY=WINAPI_FAMILY_APP` al compilar y `-APPCONTAINER WindowsApp.lib` al enlazar;
- `--host-cc=cl.exe`: si no, `configure` busca un `gcc`;
- el código en una carpeta que se llame `src`, y no de otro modo. Con ese nombre, `configure` escribe rutas relativas; con cualquier otro
  escribe las que usa bash, `/c/…`, y un `make.exe` de Windows no las entiende;
- `make CCDEP= HOSTCCDEP=`. Esas dos apuntan qué hay que volver a compilar cuando cambia el código. Entre ese `make.exe` y bash se pierde
  una barra invertida, y fallan.

En el paquete va como dos bibliotecas aparte, con su licencia y la dirección de su código.

## Lo que añade este repositorio

- **`src/uwp_app.cpp`**, la entrada. En la consola un programa no empieza como en el PC: el sistema crea la ventana y se la entrega. SDL
  se encarga de ese baile, y el juego corre en ese mismo hilo. Este archivo le dice a Yakumo que su carpeta es `LocalState`, el único
  sitio donde una app puede escribir; junta la imagen de disco, si está en partes; y deja en `yakumo.log` todo lo que dice Yakumo y, si
  algo se rompe, dónde. Lo que en un PC sería una variable de entorno para Yakumo va en `LocalState\entorno.txt`, un `NOMBRE=valor` por
  línea.
- **`src/vulkan/`**, la biblioteca que hace las veces de Vulkan, y **`src/sdl3/`**, que le dice a CMake dónde está SDL.
- **`package/settings.ini`**, los ajustes con los que empieza el juego: **A** es ○, pantalla completa, el doble de la resolución de la PSP
  y sin ratón.
- **`tools/`** y el resto de **`package/`**: los guiones y el manifiesto.

Los cambios en Yakumo son un solo parche, sobre seis de sus archivos, y casi todo va detrás de `MHP3RD_UWP`, así que sigue compilando
para el PC.

## La imagen de disco en partes

El `.iso` ocupa 1,3 GB, y el portal de la consola responde con un error 500, sin decir por qué. En partes de 150 MB los acepta. Las hace
`disco.py`; el juego las junta la primera vez que las encuentra, y las borra solo si los tamaños cuadran.

## Lo que no hace

- **No aguanta salir a Home.** En modo desarrollador la consola cierra la app, y al volver empieza de nuevo.
- **Jugar con otros.** Yakumo sabe, pero el paquete no le pide la red a la consola.
- **Lo que ofrece el menú de Yakumo y nadie ha probado en la consola**: otras resoluciones, más fotogramas por segundo y paquetes de
  texturas. Sus mods, sí: allí se jugó una traducción hecha como mod, en `LocalState\mods`.

Antes que el juego fue a la consola una app pequeña que solo probaba Dozen. Está en la versión 1.0.3 de este repositorio, en `src/dozen/`.

## Cómo se ha comprobado

El 2026-12-27 se siguieron los pasos 2, 3 y 5 de [INSTALL.es.md](INSTALL.es.md) desde una carpeta vacía, con las órdenes de esa página y
en una ventana que solo conocía Windows, Git, Python y Visual Studio:

- **Bajar, compilar, empaquetar y firmar.** Tardó una hora y cuarto, en un PC con 24 hilos y 64 GB de memoria que además estaba
  haciendo otras cosas. Ejecutar otra vez los guiones no cambia nada: pasan por lo que ya está hecho, en un minuto.
- **Lo que va en el paquete, frente al que estuvo en la consola.** SDL3, Dozen, `dxil.dll` y la letra son, byte a byte, los mismos archivos. El C++ del
  juego también es el mismo, sus 3.028 archivos. Ya compilados, FFmpeg y 353 de las 355 piezas que el juego carga por turnos tienen un
  código idéntico; en cada una de las otras dos cambia una sola función; y `Yakumo.exe` sale del mismo tamaño, con el 95 % de su código
  idéntico. Es cosa de Visual Studio: un parche posterior (compilador 19.44.35230, y no 19.44.35228) compila un poco distinto el mismo
  código fuente.

**El paquete hecho ese día no se ha instalado en una consola.** Se comparó con el que estuvo allí el 2026-09-28, con música y películas,
que se hizo con el mismo código y los guiones de la versión 1.0.3.
