# Compilarlo e instalarlo

*(English: [INSTALL.md](INSTALL.md))*

De una carpeta vacía al juego en la consola. Los pasos 2, 3 y 5 se siguieron así, con las órdenes de esta página, antes de
publicarla. En un PC con 24 hilos y 64 GB de memoria, que además estaba haciendo otras cosas, tardaron una hora y cuarto, casi todo en el
paso 3. El paquete hecho ese día no se ha instalado en una consola: [lo que se comprobó, y lo que
no](HOW-IT-WORKS.es.md#cómo-se-ha-comprobado).

## 1. Lo que necesita el PC

| | |
|---|---|
| **Windows** | 10 u 11, de 64 bits, con 16 GB de memoria o más, y unos 7 GB libres en la unidad donde se compila |
| **[Git](https://git-scm.com/downloads/win)** | Cualquier versión reciente |
| **[Python](https://www.python.org/downloads/windows/)** | 3.8 o más nuevo |
| **[Visual Studio 2022](https://visualstudio.microsoft.com/vs/older-downloads/)** | Basta el Community, que es gratis. En su instalador: la carga de trabajo **Desarrollo para el escritorio con C++** (*Desktop development with C++*) y, en **Componentes individuales**, **Universal Windows Platform tools** (`Microsoft.VisualStudio.ComponentGroup.UWP.Support`), que su buscador encuentra por el nombre |
| **Tu propia copia del juego** | *Monster Hunter Portable 3rd HD Ver.*, la japonesa de PlayStation 3: la imagen de disco de PSP que lleva dentro, `NPJB-40001`, como archivo `.iso` de unos 1,3 GB. La del juego de PSP no sirve, ni una comprimida (`.cso`). Una traducción que solo cambie los textos, sí: en la consola se jugó con una |

Si falta algo, los guiones se paran enseguida y dicen qué.

**Todas las órdenes de esta página van en el mismo sitio:**

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Desde la carpeta que se crea para esto, `C:\mhp3rd`.

## 2. Bajarlo todo

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Estas líneas crean la carpeta, `C:\mhp3rd`, y entran en ella.

```powershell
mkdir C:\mhp3rd
cd C:\mhp3rd
git clone https://github.com/jajdp/mhp3rd-xbox
powershell -ExecutionPolicy Bypass -File mhp3rd-xbox\tools\preparar.ps1
```

La carpeta puede ser otra, siempre que su ruta sea corta y **no lleve espacios**.

`preparar.ps1` trae Yakumo, le aplica el parche, y trae las bibliotecas de la consola y aquello con lo que se compilan. Nada del
juego en sí: esa parte es tuya. Baja unos 80 MB, y tarda un par de minutos.

**Ha ido bien si** termina con una línea verde, `todo listo en C:\mhp3rd`. Si se corta a medias, vuelve a ejecutarlo: lo que ya está
se queda como está.

## 3. Compilar el juego, con tu imagen de disco

El código del juego no está en ninguno de esos proyectos: se lee de tu imagen de disco y se traduce aquí, en tu PC. Pon en la línea
la ruta de **tu** imagen:

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Desde `C:\mhp3rd` (escribe antes `cd C:\mhp3rd`).

```powershell
powershell -ExecutionPolicy Bypass -File mhp3rd-xbox\tools\compilar.ps1 -Disco 'D:\discs\Monster Hunter Portable 3rd HD.iso'
```

**Es largo**: más de una hora en ese mismo PC, casi todo en `compilar-8-juego`, porque el código del juego se convierte en unos 22
millones de líneas de C++. Compila un archivo a la vez por cada 4 GB de memoria del PC, así que con 16 GB pueden ser varias horas. Va con prioridad baja,
de modo que el PC se puede seguir usando, y se puede cortar: al ejecutarlo otra vez, sigue donde estaba. Tu imagen solo se lee.

**Ha ido bien si** termina con `listo: C:\mhp3rd\compilado\juego\bin\Yakumo.exe`, de unos 71 MB, y dice dónde ha dejado lo que
va a la consola en el paso 7.

## 4. El certificado

Una consola solo instala paquetes firmados, y la firma es tuya. **Una vez y nunca más**, crea un certificado:

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Desde cualquier carpeta.

```powershell
New-SelfSignedCertificate -Type Custom -Subject 'CN=My Xbox packages' -FriendlyName 'My Xbox packages' `
    -KeyUsage DigitalSignature -CertStoreLocation 'Cert:\CurrentUser\My' -NotAfter (Get-Date).AddYears(5) `
    -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3', '2.5.29.19={text}')
```

Se queda en tu usuario de Windows, y la consola no necesita una copia.

## 5. El paquete

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Desde `C:\mhp3rd` (escribe antes `cd C:\mhp3rd`).

```powershell
powershell -ExecutionPolicy Bypass -File mhp3rd-xbox\tools\empaquetar.ps1 -Version 1.0.0.0
```

**Ha ido bien si** termina con `listo: C:\mhp3rd\paquetes\MonsterHunterPortable3rd_1.0.0.0_x64.msix`, de unos 200 MB. Al lado
deja `Microsoft.VCLibs.x64.14.00.appx`, las bibliotecas de C++ de Microsoft, que la consola pide. Si ya tenías otros certificados
tuyos, se para y los enumera: elige uno con `-Certificado 'CN=My Xbox packages'`.

El paquete sale con unas imágenes sencillas: una M sobre un fondo oscuro. Para poner las tuyas, mira [ASSETS.es.md](ASSETS.es.md).

## 6. Instalarlo

La consola tiene que estar en **modo desarrollador** ([cómo se activa](https://learn.microsoft.com/es-es/windows/uwp/xbox-apps/devkit-activation)),
**con un perfil iniciado** y con su portal encendido: en **Dev Home**, pestaña **Home**, **Remote Access Settings**, marca
**Enable Xbox Device Portal** y pon un usuario y una contraseña. La dirección la enseña ahí el propio Dev Home.

1. En el PC, abre esa dirección en un navegador: `https://`, los números de la consola y `:11443` al final. El navegador avisa de
   que el sitio no es de confianza, porque el certificado es de la propia consola: sigue adelante y escribe ese usuario y esa
   contraseña.
2. En **Home**, dentro de **My games & apps**, pulsa **Add**.
3. Elige `C:\mhp3rd\paquetes\MonsterHunterPortable3rd_1.0.0.0_x64.msix` y pulsa **Next**.
4. Como dependencia, elige `C:\mhp3rd\paquetes\Microsoft.VCLibs.x64.14.00.appx`, y pulsa **Start**.
5. En la consola, en **Dev Home**, sobre **Monster Hunter Portable 3rd**, pulsa el botón **Ver**, elige **View details** y cambia su
   tipo de **App** a **Game**. A un juego se le da más memoria, y así es como se jugó.

**Ha ido bien si** **Monster Hunter Portable 3rd** aparece en Dev Home, como juego.

## 7. Darle tu copia del juego

1. En la consola, abre **Monster Hunter Portable 3rd** una vez. Todavía no tiene a qué jugar, y sale la pantalla de configuración de
   Yakumo. No hay nada que hacer en ella: esa primera vez es la que crea la carpeta del juego. Sal con el botón **Xbox**, que lo
   cierra.
2. En el portal, **File explorer** → **LocalAppData** → la carpeta que empieza por `MonsterHunterPortable3rd` → `LocalState`. Sube ahí
   los **doce archivos** de `C:\mhp3rd\paquetes\datos`, de uno en uno: elígelo, pulsa **Upload** y espera a que termine. ⚠ Tal cual, no
   dentro de un `.zip`: lo que descomprime la propia consola, el juego no lo puede leer.
3. Ábrelo otra vez. La primera, la pantalla se queda **en negro unos 15 segundos**, mientras junta las partes. Para eso la consola
   necesita 3 GB libres; después ocupa la mitad.

Va en partes porque la imagen ocupa 1,3 GB, y el portal rechaza archivos tan grandes. Los otros tres son la cuenta de las partes, el
programa principal del juego, sacado de tu imagen, y los ajustes con los que empieza.

**Ha ido bien si** salen los logos, y después la película de apertura, que se salta con **Menú**. Todo eso se queda allí: al
actualizar el juego no hay que volver a subirlo.

## 8. Jugar

| PSP | Mando de Xbox |
|---|---|
| ○, que es confirmar, atacar y hablar | **A** |
| ✕, que es volver y rodar | **B** |
| □ y △ | **X** e **Y** |
| L y R | **LB** y **RB**, y también **LT** y **RT** |
| START y SELECT | **Menú** y **Ver** |
| La palanca y la cruceta | La palanca izquierda y la cruceta |
| — | La palanca derecha mueve la cámara |
| — | **Las dos palancas hundidas a la vez** abren el menú de Yakumo |

El juego enseña en la pantalla los botones de la PSP, así que ○ es siempre **A**. En el menú de Yakumo, que está en inglés, están el
volumen, la resolución, lo que hace cada gatillo y, en **Video** → **Performance**, a cuántos fotogramas por segundo va.

⚠ **Salir con el botón Xbox cierra el juego**: es lo que hace el modo desarrollador. El juego no guarda solo, así que guarda antes, en
el propio juego: lo que no hubieras guardado se pierde.

Jugar con otros no funciona: el paquete no le pide la red a la consola.

## 9. Actualizarlo o quitarlo

**Un paquete nuevo**, con otras imágenes o porque esta receta ha cambiado: `git -C mhp3rd-xbox pull`, y después otra vez los pasos 2
(solo su última línea), 3 y 5, subiendo la versión cada vez: la consola no admite un paquete distinto con el mismo número, ni uno más
bajo. El paso 3 solo compila lo que haya cambiado. Se instala encima: las partidas, los ajustes y la imagen de disco se quedan. ⚠
Durante un rato el portal enseña las dos versiones: no toques la vieja, que se va sola, y quitarla se lleva tus partidas.

**Si cambias de imagen de disco**, por ejemplo por una traducida, haz con ella el paso 3, el paso 5 con una versión más alta, y sube
los diez archivos que empiezan por `disc.iso`, como en el paso 7. Las piezas de código que van en el paquete son las de la imagen con la
que se compiló.

**Tus partidas** son los cuatro archivos de `LocalState\ms0\PSP\SAVEDATA\ULJM05800`, en el formato de la PSP. El **File explorer** del
portal deja bajarlos. Al devolverlos, no cambia un archivo que ya esté: borra antes ese.

**Quitarlo de la consola**: en Dev Home, sobre el juego, el botón **Ver** y **Uninstall**. ⚠ Se lleva **tus partidas**.

**Del PC**: borra `C:\mhp3rd`, y el certificado si no lo usas para nada más: en `certmgr.msc`, dentro de **Personal**, y la copia que
Windows deja en **Entidades de certificación intermedias**.

## Cuando algo sale mal

| Lo que ves | Lo que es |
|---|---|
| `La carpeta … no sirve` | Su ruta es demasiado larga, o lleva un espacio o una tilde. Usa `C:\mhp3rd` |
| `La ruta de tu disco lleva tildes…` | Yakumo no sabe abrir una ruta con tildes, eñes o letras de otro alfabeto. Mueve la imagen a otra carpeta, por ejemplo a `C:\mhp3rd` |
| `A Visual Studio 2022 le falta: …` | Ese componente no está instalado: añádelo con el instalador de Visual Studio |
| `Falta Python 3.8 o más nuevo` | No hay Python, o es viejo. Un Windows nuevo trae un `python` que solo abre la Tienda: ese no vale |
| Falla un paso que empieza por `preparar-` | No hay conexión, o se ha cortado. Vuelve a ejecutarlo |
| `Quedó a medias …`, o `… no es el archivo que se esperaba` | La vez anterior se cortó justo ahí. Borra lo que nombra y vuelve a ejecutarlo |
| Falla `compilar-4-disco`, con `Setup failed: …` | Yakumo no admite esa imagen, y dice por qué, en inglés: es otra edición, está comprimida, es el disco de PlayStation 3 o le han cambiado el programa principal |
| Falla `compilar-8-juego`, y su registro habla de memoria (`C1060`, `C1002`) | El PC se ha quedado sin ella. Cierra lo que no uses y vuelve a ejecutarlo: sigue donde estaba |
| La consola rechaza el paquete, o lo instala y sigue siendo el de antes | La versión no ha subido: el paso 5 con un `-Version` más alto |
| `There is not enough space on the disk` la primera vez, y sitio hay | Una app nueva para la consola pasa antes por un espacio de 5 GB que comparten todas. Las actualizaciones no pasan por él. Así que haz un paquete pequeño, de 21 MB y con solo el programa, con la orden del paso 5, `-Version 0.1.0.0` y `-Semilla`; instala ese, y después el completo, encima |
| El juego está instalado, y al abrirlo no hace nada | No hay ningún perfil iniciado en la consola: pasa después de cada reinicio |
| Se cierra solo, o va lento | Mira en Dev Home que siga siendo **Game**, y no **App** (paso 6) |
| Falla la subida | El juego no se ha abierto todavía, y hasta entonces no existe su carpeta (paso 7). O ese archivo ya está allí: el portal no lo cambia, así que bórralo antes |
| Vuelve a salir la pantalla de configuración de Yakumo | Falta en `LocalState` alguno de los doce archivos, o se subieron dentro de un `.zip` (paso 7) |

Si lo que te pasa no está en la tabla, [avísanos](../README.es.md#algo-falla).

Lo que el juego cuenta de sí mismo está en `LocalState\yakumo.log`, que empieza de nuevo cada vez que se abre; el anterior queda como
`yakumo-previous.log`. La primera vez que encuentra las partes, dice `[uwp] disc image joined from 9 parts`.
