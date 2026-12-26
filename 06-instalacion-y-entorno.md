# Capítulo 6. Instalación y entorno

> **Dónde estamos.** Empieza la Parte II, *Lean como lenguaje de programación* (capítulos 6 a 13). Del mapa de la [introducción](00-introduccion.md), se ocupa de la primera condición: un lenguaje total. Verás cómo consigue Lean que toda función cubra todos los casos (capítulo 8), termine (capítulo 9) y declare en su tipo los fallos y los efectos (capítulos 10 y 12). No se demuestra nada todavía, pero cada construcción llega con su lectura lógica. Al terminarla sabrás escribir programas completos en Lean.

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- decir qué papel tienen elan, la toolchain y lake, e instalar la versión exacta de Lean que usa este libro;
- explicar qué contiene el archivo `lean-toolchain` y por qué fija la versión de un proyecto;
- crear un proyecto con `lake new`, reconocer cada archivo de la plantilla, y construirlo y ejecutarlo con `lake build` y `lake exe`;
- usar `#eval` y `#check` en un archivo de Lean, y leer la respuesta de Lean tanto en el Infoview de VS Code como en la terminal;
- localizar en un mensaje de error el archivo, la línea, la columna y la causa.

## Prerrequisitos

Este capítulo abre la Parte II y casi no depende de la Parte I. Usa:

- el manejo básico de una terminal (cambiar de carpeta, ejecutar una orden, ver un archivo);
- la idea de *toolchain* y la versión fijada del libro, tal como las presenta el [prefacio](00-prefacio.md);
- del [capítulo 3](03-calculo-lambda.md), solo la forma de un juicio de tipado, «la expresión $e$ tiene tipo $\tau$», que se escribe $e : \tau$. Solo se usa en una observación de la sección 6.5.

No hace falta saber nada de Lean.

## Motivación: «en mi máquina funciona»

La Parte I te ha pedido comprobar ejemplos con mypy, pyright y tsc, y cada vez hemos tenido que decir con qué versión se habían comprobado. No era una formalidad. Un verificador de tipos cambia de una versión a otra, y un ejemplo que hoy pasa puede dar un aviso dentro de un año.

Con Lean el problema es más serio, por dos razones. La primera es la velocidad: Lean publica una versión nueva aproximadamente cada mes, y entre una y otra cambian nombres de funciones de la biblioteca, mensajes de error y, de vez en cuando, sintaxis. La segunda es lo que está en juego. Este libro promete que cada bloque de código compila y que cada mensaje de error que muestra es el que verás tú. Esa promesa solo se puede cumplir si los dos usamos exactamente el mismo Lean.

Así que la pregunta de este capítulo no es solo «¿cómo instalo Lean?». Es esta otra: ¿cómo consigo que un proyecto se construya con la misma versión en mi ordenador, en el tuyo y en el de quien lo abra dentro de dos años? La respuesta de Lean cabe en un archivo de una línea, y entender ese archivo es lo más importante del capítulo.

Todo el código de este libro compila con **Lean 4 versión 4.36.0**, publicada el 16 de noviembre de 2026. Las órdenes de este capítulo instalan esa versión y no otra.

## 6.1 Qué se instala: elan, la toolchain y lake

Hay tres piezas, y conviene no confundirlas.

> **Definición (Toolchain).** Una *toolchain* de Lean es el conjunto de herramientas de una versión concreta: el compilador `lean`, el sistema de construcción `lake` y la biblioteca que acompaña al lenguaje. Cada toolchain tiene un nombre. La de este libro se llama `leanprover/lean4:v4.36.0`.

El nombre tiene dos partes separadas por dos puntos. `leanprover/lean4` indica de dónde procede (el repositorio oficial de Lean 4) y `v4.36.0` es la versión.

**elan** es el gestor de versiones. No es Lean: es un programa pequeño que descarga toolchains, las guarda una al lado de otra y decide cuál se usa en cada momento. Puedes tener instaladas diez versiones de Lean a la vez sin que se estorben.

**lake** es el sistema de construcción y de proyectos. Crea proyectos nuevos, compila sus archivos en el orden correcto, descarga las bibliotecas de las que dependen y ejecuta los programas resultantes. Viene dentro de cada toolchain, así que no se instala aparte.

Si vienes de otros ecosistemas, estas equivalencias te orientarán. Son analogías aproximadas, no definiciones:

| Lean | Python | TypeScript / Node | Papel |
|---|---|---|---|
| elan | pyenv | nvm | Instala varias versiones y elige cuál se usa |
| `lean-toolchain` | `.python-version` | `.nvmrc` | Archivo que fija la versión de un proyecto |
| lake | pip más un sistema de construcción | npm | Crea, construye y ejecuta proyectos; gestiona dependencias |
| `lakefile.toml` | `pyproject.toml` | `package.json` | Configuración del proyecto |
| `lake-manifest.json` | un archivo de versiones bloqueadas | `package-lock.json` | Versiones exactas de las dependencias |

El orden de instalación sale de aquí: primero elan; con elan, la toolchain; y con la toolchain ya tienes `lean` y `lake`.

## 6.2 Instalar elan y fijar la versión

### Instalar elan

Las órdenes siguientes son las que da la documentación oficial de elan, en [github.com/leanprover/elan](https://github.com/leanprover/elan). En Linux y macOS, en una terminal:

```bash
curl https://elan.lean-lang.org/elan-init.sh -sSf | sh
```

En Windows, en el Símbolo del sistema (`cmd`); en PowerShell solo funcionan a partir de la versión 7.4.1, que no es la que trae Windows:

```bash
curl -O --location https://elan.lean-lang.org/elan-init.ps1
powershell -ExecutionPolicy Bypass -f elan-init.ps1
del elan-init.ps1
```

En ambos casos se descarga un guion de instalación (`elan-init.sh` o `elan-init.ps1`) y se ejecuta. El instalador indica dónde va a instalar elan y pide confirmación antes de continuar. Por defecto usa la carpeta `.elan` de tu carpeta personal (`~/.elan`, o `%USERPROFILE%\.elan` en Windows) y añade `~/.elan/bin` a la variable `PATH`, que es la lista de carpetas donde la terminal busca los programas.

Si prefieres no ejecutar un guion descargado, la misma página ofrece un instalador para cada plataforma en su sección de versiones publicadas. Y si algún día quieres deshacerlo todo, `elan self uninstall` desinstala elan y revierte esos cambios.

Cierra la terminal y abre otra, para que el cambio de `PATH` tenga efecto, y comprueba que elan responde:

```bash
elan --version
```

```text
elan 4.5.0 (36ddaff58 2026-11-30)
```

Esta es la versión de elan con la que se ha escrito el capítulo. La tuya puede ser posterior: no importa, porque elan solo elige y descarga; quien compila es la toolchain.

> **Advertencia (el instalador no instala la versión del libro).** Si aceptas las opciones por defecto, el instalador deja como toolchain por defecto `stable`, que significa «la última versión estable que exista el día que la uses». Es una buena opción para el uso general y una mala opción para seguir un libro: dentro de unos meses `stable` será una versión posterior a la 4.36.0. El paso siguiente lo corrige.

### La toolchain del libro

Pide a elan que la toolchain por defecto sea la del libro:

```bash
elan default leanprover/lean4:v4.36.0
```

elan anota la elección y responde enseguida con esta línea:

```text
info: default toolchain set to 'leanprover/lean4:v4.36.0'
```

Ahora ya existen las órdenes `lean` y `lake`. La primera vez que uses una de ellas, elan descarga la toolchain, cosa que puede llevar unos minutos y muestra antes varias líneas de progreso. Compruébalo:

```bash
lean --version
lake --version
```

```text
Lean (version 4.36.0, x86_64-unknown-linux-gnu, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, Release)
Lake version 5.0.0-src+611c117 (Lean version 4.36.0)
```

La parte `x86_64-unknown-linux-gnu` describe la plataforma y será distinta en macOS o en Windows. Lo que debe coincidir es `version 4.36.0`. Fíjate también en que lake tiene su propia numeración (5.0.0), pero dice entre paréntesis a qué versión de Lean pertenece.

La orden `elan show` resume la situación. Con una sola toolchain instalada responde:

```text
leanprover/lean4:v4.36.0 (default)
Lean (version 4.36.0, x86_64-unknown-linux-gnu, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, Release)
```

> **Intuición (qué hay en `~/.elan/bin`).** Los programas `lean` y `lake` que ha encontrado tu terminal no son el compilador ni el sistema de construcción. Son intermediarios de elan. Cada vez que escribes `lean`, el intermediario averigua qué toolchain corresponde a la carpeta en la que estás, la descarga si no la tienes y le pasa la orden al `lean` auténtico, que está guardado en `~/.elan/toolchains`. Por eso una misma orden puede ejecutar versiones distintas en carpetas distintas.

### El archivo `lean-toolchain`

¿Cómo «averigua» el intermediario qué toolchain corresponde a una carpeta? Mirando un archivo.

> **Definición (`lean-toolchain`).** `lean-toolchain` es un archivo de texto situado en la carpeta raíz de un proyecto de Lean. Contiene una sola línea: el nombre de la toolchain con la que debe construirse el proyecto.

Para todos los proyectos de este libro, su contenido es:

```text
leanprover/lean4:v4.36.0
```

La regla que sigue elan es sencilla. Si la carpeta actual, o alguna de las carpetas que la contienen, tiene un archivo `lean-toolchain`, se usa la toolchain que diga ese archivo. Si no lo hay, se usa la toolchain por defecto. Y si la toolchain pedida no está instalada, elan la descarga en ese momento.

Esta es la respuesta a la pregunta de la motivación. El archivo `lean-toolchain` viaja con el proyecto: se guarda junto al código. Quien descargue el proyecto dentro de dos años y escriba `lake build` obtendrá, sin hacer nada especial, la toolchain 4.36.0, aunque su versión por defecto sea otra. La versión deja de ser una propiedad de la máquina y pasa a ser una propiedad del proyecto.

Podrás verlo en acción en la sección 6.4. Dentro de un proyecto, `elan show` ya no dice `(default)`, sino que indica qué archivo ha decidido la versión:

```text
leanprover/lean4:v4.36.0 (overridden by '/home/ana/MiProyecto/lean-toolchain')
Lean (version 4.36.0, x86_64-unknown-linux-gnu, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, Release)
```

(La ruta, claro, será la de tu proyecto.)

> **Advertencia (usa exactamente esta versión).** Lean evoluciona deprisa: aparece una versión menor aproximadamente cada mes. Los ejemplos del libro están comprobados con la 4.36.0 y solo con ella. Si un ejemplo no te funciona, lo primero que debes mirar es `lean --version` *desde la carpeta del proyecto*. Y no «actualices» el archivo `lean-toolchain` de un proyecto del libro por tu cuenta: con él cambiarías, sin notarlo, el lenguaje en el que está escrito todo lo demás.

## 6.3 VS Code, la extensión y el Infoview

Lean se puede usar desde la terminal, y en este capítulo lo haremos. Pero no está pensado para eso. Está pensado para usarse dentro de un editor que hable con Lean mientras escribes: cada vez que cambias una línea, Lean vuelve a comprobar el archivo y el editor te enseña el resultado. Cuando lleguemos a las demostraciones, en la Parte IV, esa conversación continua será imprescindible. Conviene acostumbrarse desde ahora.

El editor con mejor soporte es Visual Studio Code (VS Code), con la extensión oficial, que se llama **Lean 4** y está publicada por `leanprover`.

Esta sección describe la extensión a partir de su manual. A diferencia del resto del capítulo, no se ha podido comprobar en el entorno en el que se compiló el libro, que no tiene interfaz gráfica; por eso no cita textos de ventanas ni incluye capturas. Los nombres de las órdenes y los atajos de teclado son los del manual de la extensión.

### Instalación

1. Instala VS Code desde su página oficial, [code.visualstudio.com](https://code.visualstudio.com).
2. Abre la vista de extensiones, busca «Lean 4» e instala la extensión cuyo autor es `leanprover`.
3. Si ya has instalado elan como en la sección 6.2, no hay nada más que hacer: la extensión usa el mismo elan y las mismas toolchains que la terminal.

La extensión también sabe instalar elan por sí misma y trae una guía de instalación. Si eliges ese camino, recuerda la advertencia de la sección anterior: la versión por defecto será `stable`, y tendrás que ejecutar `elan default leanprover/lean4:v4.36.0` igualmente.

### Abrir un proyecto, no un archivo

Hay una costumbre que ahorra muchos problemas: abre siempre **la carpeta del proyecto** (la que contiene `lean-toolchain`), con la opción de VS Code para abrir una carpeta, y no un archivo `.lean` suelto. Así la extensión sabe a qué proyecto pertenece cada archivo, qué toolchain le corresponde y dónde están las bibliotecas de las que depende.

Cuando hay un documento abierto, la extensión añade un símbolo ∀ en la esquina superior derecha del editor. Al pulsarlo se despliega el menú de órdenes de la extensión. Las mismas órdenes están en la paleta de órdenes de VS Code (`Ctrl+Shift+P`, o `Cmd+Shift+P` en macOS), escribiendo «Lean 4».

> **Advertencia (no crees los proyectos del libro desde el menú).** Ese menú tiene una orden para crear un proyecto nuevo. Según el manual de la extensión, el proyecto que crea usa la versión `leanprover/lean4:stable`, es decir, la última estable de ese día. Para este libro, crea los proyectos desde la terminal, como se explica en la sección 6.4, y ábrelos después con VS Code.

### El Infoview

> **Definición (Infoview).** El *Infoview* es un panel que la extensión abre junto al editor cuando hay un archivo de Lean abierto. Muestra lo que Lean tiene que decir sobre el punto del archivo donde está el cursor: resultados, avisos, errores y, más adelante, el estado de una demostración.

El Infoview se abre solo al abrir un archivo de Lean. Se puede ocultar y volver a mostrar con `Ctrl+Shift+Enter` (`Cmd+Shift+Enter` en macOS).

Lo que necesitas saber de él por ahora:

- **Lean procesa el archivo de arriba abajo**, y vuelve a procesarlo desde el punto del cambio cada vez que lo modificas. Mientras trabaja, una barra naranja, a la derecha del editor, junto a la barra de desplazamiento, marca la parte del archivo que aún no ha terminado.
- **Los mensajes aparecen subrayados en el código.** Un subrayado ondulado rojo es un error; uno naranja, un aviso; uno azul, información. Las órdenes `#eval` y `#check` de la sección 6.5 producen mensajes de información, así que aparecen subrayadas en azul.
- **El Infoview sigue al cursor.** Al poner el cursor en una línea que tiene un mensaje, este aparece en la sección de mensajes del Infoview. Otra sección reúne todos los mensajes del archivo. También puedes dejar el ratón quieto sobre un subrayado para ver el mensaje en una ventana emergente.
- **Los cambios en otro archivo no se propagan solos.** Si el archivo que estás viendo importa otro y modificas ese otro, Lean no recompila automáticamente. Hay que pedirlo con la orden de reiniciar el archivo (`Ctrl+Shift+X`, o `Cmd+Shift+X`).

El Infoview tiene más secciones, que irán cobrando sentido a lo largo del libro. La más importante, la que muestra qué falta por demostrar en cada punto de una prueba, es la protagonista del capítulo 19.

Si no puedes o no quieres usar VS Code, todo lo que hace este libro hasta la Parte III se puede seguir con cualquier editor de texto y la terminal. A partir de la Parte IV, trabajar sin Infoview es posible pero muy incómodo.

## 6.4 El primer proyecto con `lake new`

### Crear el proyecto

Sitúate en la carpeta donde guardes tus proyectos y ejecuta:

```bash
lake new MiProyecto
```

La orden no escribe nada en pantalla. (Si no tienes instalado Git, el sistema de control de versiones, lake avisa de que no ha podido crear el repositorio, `warning: failed to initialize git repository`. El proyecto se crea igual y sirve para todo este capítulo.) Crea una carpeta `MiProyecto` con un proyecto completo dentro. Entra en ella y mira qué versión ha quedado fijada:

```bash
cd MiProyecto
cat lean-toolchain
```

```text
leanprover/lean4:v4.36.0
```

(En el Símbolo del sistema de Windows, usa `type` en lugar de `cat`.)

lake ha escrito en `lean-toolchain` la toolchain con la que se ha ejecutado, que es tu toolchain por defecto. Si no estás seguro de cuál es, o quieres que la orden no dependa de ello, puedes elegir la toolchain en la propia orden:

```bash
lake +leanprover/lean4:v4.36.0 new MiProyecto
```

El signo `+` seguido del nombre de una toolchain, justo detrás de `lake` o de `lean`, le dice al intermediario de elan qué versión usar en esa ejecución, pase lo que pase con la versión por defecto. Es la forma más segura de crear un proyecto para este libro.

> **Advertencia (carpeta ya existente).** Si ejecutas `lake new MiProyecto` dos veces en el mismo sitio, la segunda falla con el mensaje `error: package already initialized`. No es grave: la carpeta ya contiene un proyecto. Bórrala o elige otro nombre.

### Anatomía de la plantilla

Estos son los archivos que ha creado lake:

```text
MiProyecto/
├── .github/workflows/lean_action_ci.yml
├── .gitignore
├── Main.lean
├── MiProyecto.lean
├── MiProyecto/
│   └── Basic.lean
├── README.md
├── lakefile.toml
└── lean-toolchain
```

Además, lake ha convertido la carpeta en un repositorio de Git vacío. El archivo de `.github` sirve para que GitHub compile el proyecto automáticamente si lo subes allí; puedes ignorarlo. `.gitignore` contiene una sola línea, `/.lake`, que excluye del repositorio la carpeta donde lake guarda lo que compila.

Lo que importa es que la plantilla por defecto contiene dos cosas: una **biblioteca** y un **ejecutable**. Una biblioteca es código pensado para que otro código lo use. Un ejecutable es un programa que se lanza desde la terminal. La configuración que lo establece está en `lakefile.toml`:

```toml
name = "MiProyecto"
version = "0.1.0"
defaultTargets = ["miproyecto"]

[[lean_lib]]
name = "MiProyecto"

[[lean_exe]]
name = "miproyecto"
root = "Main"
```

El formato es TOML, el mismo de `pyproject.toml`. Línea a línea:

- `name` y `version` son el nombre y la versión del proyecto, que lake llama *paquete* (package).
- `[[lean_lib]]` declara una biblioteca llamada `MiProyecto`. Su código empieza en el archivo `MiProyecto.lean`.
- `[[lean_exe]]` declara un ejecutable llamado `miproyecto`, **en minúsculas**. `root = "Main"` indica que su punto de partida es el archivo `Main.lean`.
- `defaultTargets` enumera lo que se construye cuando no se pide nada concreto: aquí, el ejecutable. Un *objetivo* (target) es cualquier cosa que lake sabe construir.

Quédate con un detalle que suele causar un tropiezo el primer día: la biblioteca se llama `MiProyecto` y el ejecutable se llama `miproyecto`. La plantilla pone al ejecutable el nombre del proyecto en minúsculas.

Veamos ahora los tres archivos de Lean. Todavía no hemos explicado nada del lenguaje, así que los leeremos por encima, con una frase por cada elemento. Todo lo que aparece aquí se explica de verdad en los capítulos siguientes.

El más sencillo es `MiProyecto/Basic.lean`, con una sola línea:

```lean
def hello := "world"
```

`def` introduce una definición: da el nombre `hello` a lo que hay a la derecha de `:=`, que es la cadena de texto `"world"`. El [capítulo 7](07-expresiones-y-funciones.md) explica `def` a fondo.

El archivo `MiProyecto.lean`, en la raíz, es el punto de entrada de la biblioteca:

```lean
-- This module serves as the root of the `MiProyecto` library.
-- Import modules here that should be built as part of the library.
import MiProyecto.Basic
```

Las dos primeras líneas son comentarios: en Lean, todo lo que sigue a dos guiones `--` hasta el final de la línea se ignora. La tercera, `import MiProyecto.Basic`, pone a disposición de este archivo todo lo definido en `MiProyecto/Basic.lean`. Observa la correspondencia entre el nombre y la ruta: el punto de `MiProyecto.Basic` hace el papel de la barra de `MiProyecto/Basic.lean`. Cada archivo `.lean` es un *módulo* (module), y su nombre es su ruta con puntos en vez de barras y sin la extensión.

Y este es `Main.lean`, el programa:

```lean
import MiProyecto

def main : IO Unit :=
  IO.println s!"Hello, {hello}!"
```

La primera línea importa la biblioteca, y con ella la definición de `hello`. El resto define `main`.

> **Nuevo concepto (`main`, por ahora una caja negra).** `main` es el punto de entrada del ejecutable: lo que se ejecuta al lanzar el programa. Su definición tiene una forma que aún no podemos explicar. La anotación `: IO Unit` es el tipo de `main`, y dice, a grandes rasgos, que `main` es una acción que puede tener efectos sobre el mundo exterior, como escribir en la pantalla, y que no produce ningún resultado útil. `IO.println` escribe una línea de texto. Hasta el [capítulo 12](12-efectos.md), donde se explica qué es `IO` y por qué aparece en el tipo, no modificaremos `main`: nos basta saber que es lo que se ejecuta.

Lo único que queda por descifrar es `s!"Hello, {hello}!"`. Es una cadena con huecos: el texto entre llaves se sustituye por el valor de `hello`. Es lo mismo que `f"Hello, {hello}!"` en Python o que `` `Hello, ${hello}!` `` en TypeScript. Como `hello` vale `"world"`, el programa debería escribir `Hello, world!`.

### Construir y ejecutar

Desde la carpeta del proyecto:

```bash
lake build
```

```text
info: MiProyecto: no previous manifest, creating one from scratch
info: toolchain not updated; already up-to-date
✔ [2/11] Built MiProyecto.Basic (158ms)
✔ [4/11] Built MiProyecto.Basic:c.o (37ms)
✔ [5/11] Built MiProyecto (148ms)
✔ [7/11] Built MiProyecto:c.o (35ms)
✔ [8/11] Built Main (162ms)
✔ [10/11] Built Main:c.o (50ms)
✔ [11/11] Built miproyecto:exe (157ms)
Build completed successfully (11 jobs).
```

Los tiempos entre paréntesis variarán en tu máquina. La salida merece una lectura atenta, porque cuenta lo que ha pasado:

- Las dos primeras líneas solo aparecen la primera vez. lake crea el archivo `lake-manifest.json`, el *manifiesto*, donde anota las versiones exactas de las bibliotecas de las que depende el proyecto. Este proyecto no depende de ninguna, así que el manifiesto está casi vacío.
- lake compila los módulos en orden de dependencia: primero `MiProyecto.Basic`, después `MiProyecto`, que lo importa, y por último `Main`, que importa `MiProyecto`.
- Las líneas que terminan en `:c.o` delatan cómo se obtiene el programa. Lean traduce cada módulo al lenguaje C y compila ese C a código nativo. No necesitas instalar un compilador de C: la toolchain incluye uno (`clang`) y es el que usa lake.
- La última línea de trabajo, `miproyecto:exe`, enlaza todo en un ejecutable.

Todo lo generado está en la carpeta `.lake/build`. El ejecutable, en concreto, es `.lake/build/bin/miproyecto`.

Si repites la orden sin haber cambiado nada, lake se da cuenta y no recompila:

```text
Build completed successfully (11 jobs).
```

Para ejecutar el programa:

```bash
lake exe miproyecto
```

```text
Hello, world!
```

`lake exe` construye antes lo que haga falta. Si lanzas `lake exe miproyecto` en un proyecto recién creado, sin `lake build` previo, verás primero las líneas de construcción y después el saludo.

> **Advertencia (el nombre del ejecutable va en minúsculas).** Si escribes `lake exe MiProyecto`, con las mayúsculas del nombre del proyecto, lake responde `error: unknown executable MiProyecto`. El ejecutable se llama `miproyecto`, como dice la línea `name` de la sección `[[lean_exe]]` de `lakefile.toml`. Ante la duda, mira ese archivo.

> **Advertencia (lake fuera de un proyecto).** `lake build` y `lake exe` solo funcionan dentro de la carpeta de un proyecto. Fuera de ella, lake se queja de que no encuentra el archivo de configuración: el mensaje empieza por `error: [root]: no configuration file with a supported extension:` y a continuación enumera los archivos que ha buscado, `lakefile.lean` y `lakefile.toml`. El remedio es entrar en la carpeta con `cd`.

### Ejemplo trabajado: cambiar el saludo

> **Ejemplo.** Vamos a cambiar lo que escribe el programa sin tocar `main`. Abre `MiProyecto/Basic.lean` y sustituye la cadena `"world"` por `"mundo"`:

```lean
def hello := "mundo"
```

Guarda el archivo y lanza el programa:

```bash
lake exe miproyecto
```

```text
✔ [2/11] Built MiProyecto.Basic (186ms)
✔ [4/11] Built MiProyecto.Basic:c.o (44ms)
✔ [5/11] Built MiProyecto (186ms)
✔ [8/11] Built Main (199ms)
✔ [10/11] Built Main:c.o (63ms)
✔ [11/11] Built miproyecto:exe (203ms)
Hello, mundo!
```

lake ha detectado que `Basic.lean` ha cambiado y ha reconstruido ese módulo y los que dependen de él, directa o indirectamente: `MiProyecto` y `Main`. (Si comparas con la primera construcción, falta el paso 7: lake no repite los pasos cuyo resultado no cambiaría.) Después ha vuelto a enlazar el ejecutable y lo ha lanzado.

El ejemplo es pequeño, pero contiene el ciclo completo de trabajo con un programa de Lean: editar, construir, ejecutar. También muestra para qué sirve la separación de la plantilla. El ejecutable es una capa fina, `Main.lean`, que se limita a usar lo que define la biblioteca. Casi todo el código que escribirás irá en la biblioteca.

## 6.5 Primeros pasos: `#eval` y `#check`

Construir un ejecutable cada vez que queremos probar algo sería muy lento. Lean ofrece una forma mucho más directa de experimentar: órdenes que se escriben en el propio archivo y a las que Lean responde en el momento.

### Un archivo para experimentar

Crea en la carpeta del proyecto, junto a `Main.lean`, un archivo llamado `Pruebas.lean` con este contenido:

```lean
#eval 1 + 2
#eval "Hola, " ++ "Lean"
#check 1 + 2
```

Si lo has creado en VS Code, las tres órdenes aparecerán subrayadas en azul, y al poner el cursor en cada línea el Infoview mostrará la respuesta de Lean. Si trabajas en la terminal, pásale el archivo a `lean`:

```bash
lean Pruebas.lean
```

```text
3
"Hola, Lean"
1 + 2 : Nat
```

Hay una respuesta por cada orden, en el mismo orden. Las respuestas son las mismas en la terminal y en el Infoview.

`Pruebas.lean` no forma parte ni de la biblioteca ni del ejecutable: ningún archivo lo importa y `lakefile.toml` no lo menciona, de modo que `lake build` lo ignora. Es un cuaderno de pruebas. Está dentro de la carpeta del proyecto para que le corresponda la toolchain que fija `lean-toolchain`.

### `#eval`: calcular

La orden `#eval`, seguida de una expresión, le pide a Lean que la **evalúe**, es decir, que calcule su valor, y que lo muestre. Es lo más parecido que tiene Lean a escribir una línea en el intérprete interactivo de Python o en la consola de Node.

Las órdenes que empiezan por `#` no definen nada ni forman parte del programa. Son preguntas que le haces a Lean mientras escribes. Puedes poner tantas como quieras, en cualquier punto del archivo.

De ahora en adelante, el libro escribirá la respuesta de Lean como un comentario al final de la línea. Sustituye el contenido de `Pruebas.lean` por este y comprueba que obtienes lo mismo:

```lean
#eval 1 + 2                 -- 3
#eval 2 * (3 + 4)           -- 14
#eval 2 ^ 10                -- 1024
#eval "Hola, " ++ "Lean"    -- "Hola, Lean"
#eval "Lean".length         -- 4
```

Algunas notas sobre lo que aparece:

- `+` y `*` son la suma y el producto, con la precedencia habitual. Los paréntesis agrupan. `^` es la potencia.
- Las cadenas de texto van entre comillas dobles. `++` las concatena. En Python y en TypeScript eso se hace con `+`, pero en Lean `+` se reserva para sumar.
- `"Lean".length` es la longitud de la cadena. La notación con punto se lee igual que el acceso a un método o a una propiedad en Python o TypeScript: «la longitud de `"Lean"`». Qué significa exactamente ese punto se explica en los capítulos 7 y 8.
- Lean muestra las cadenas con sus comillas, igual que el intérprete de Python.

La división trae una sorpresa para quien viene de TypeScript:

```lean
#eval 7 / 2    -- 3
#eval 7 % 2    -- 1
```

Un número escrito sin punto decimal, como `7`, es para Lean un número natural mientras nada indique otra cosa. Entre naturales, `/` es la división entera, que descarta el resto, y `%` es el resto. Es el comportamiento de `7 // 2` y `7 % 2` en Python. En TypeScript, `7 / 2` da `3.5`. El capítulo 7 explica los tipos numéricos de Lean y cómo obtener ese `3.5`.

### `#check`: preguntar por el tipo

La orden `#check`, seguida de una expresión, le pide a Lean que diga **qué tipo tiene**, sin calcular su valor:

```lean
#check 1 + 2                -- 1 + 2 : Nat
#check "Hola, " ++ "Lean"   -- "Hola, " ++ "Lean" : String
#check "Lean".length        -- "Lean".length : Nat
#check 2.5                  -- 2.5 : Float
```

La respuesta tiene siempre la forma «expresión `:` tipo». Los dos puntos se leen «tiene tipo». Los tres tipos que aparecen aquí son `Nat`, el de los números naturales (0, 1, 2…); `String`, el de las cadenas de texto; y `Float`, el de los números en coma flotante. El capítulo 7 los estudia con calma, junto con los demás tipos básicos.

Fíjate en que `#check 1 + 2` no responde `3 : Nat`. `#check` no evalúa nada: repite la expresión tal como la escribiste y le añade su tipo. `#eval` responde a «¿cuánto vale?» y `#check`, a «¿de qué tipo es?». Son preguntas distintas, y la segunda se puede contestar sin ejecutar nada. Es lo mismo que hacen mypy o tsc: comprobar los tipos de un programa sin ejecutarlo.

La respuesta de `#check` debería resultarte familiar por otro motivo. `1 + 2 : Nat` es, literalmente, un juicio de tipado como los del capítulo 3: afirma que la expresión `1 + 2` tiene el tipo `Nat`. En la Parte I escribíamos esos juicios a mano y los justificábamos con reglas. Aquí es Lean quien aplica las reglas, y `#check` es la manera de preguntarle a qué conclusión ha llegado.

> **Nuevo concepto (`#eval` y `#check`).** `#eval e` calcula el valor de la expresión `e` y lo muestra. `#check e` muestra el tipo de `e` sin calcularla. Ninguna de las dos órdenes altera el programa. Son las dos herramientas con las que explorarás Lean durante todo el libro: cuando no sepas qué hace algo, evalúalo; cuando no sepas qué es, pregunta por su tipo.

> **Para profundizar.** Esta nota adelanta una idea de la Parte III y puedes saltártela. Añade a `Pruebas.lean` la línea siguiente:

```lean
#check 1 + 1 = 2    -- 1 + 1 = 2 : Prop
```

Lean acepta `1 + 1 = 2` como una expresión más y le asigna un tipo, `Prop`, que es el tipo de las proposiciones. En Lean, un enunciado matemático no es un comentario ni una anotación externa al programa: es una expresión del lenguaje, con su tipo, igual que `1 + 2`. Observa que `#check` no ha dicho si el enunciado es cierto. Solo ha dicho que es un enunciado bien formado. Demostrarlo será construir algo cuyo tipo sea `1 + 1 = 2`, y eso es la correspondencia de Curry-Howard de la Parte I puesta a trabajar. Llegaremos a ello en el capítulo 14.

### Comentarios

Ya has visto los comentarios de línea, que empiezan con dos guiones. Lean tiene también comentarios de bloque, entre `/-` y `-/`:

```lean
-- Un comentario de línea empieza con dos guiones.
#eval 1 + 2    -- también puede ir al final de una línea

/- Un comentario de bloque
   puede ocupar varias líneas. -/
#eval "Lean" ++ " " ++ "4"    -- "Lean 4"
```

### Cómo leer un mensaje de error

Tarde o temprano escribirás algo que Lean no acepte. Mejor que ocurra ahora, a propósito. El siguiente archivo está mal en tres sitios. Sustituye el contenido de `Pruebas.lean` por estas cuatro líneas:

```lean
#eval "uno" + 2
#eval 1 + dos
#eval 2 +
#eval 3
```

Esta es la respuesta de `lean Pruebas.lean`:

```text
Pruebas.lean:1:6: error(lean.synthInstanceFailed): failed to synthesize instance of type class
  HAdd String Nat ?m.1

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
Pruebas.lean:2:10: error(lean.unknownIdentifier): Unknown identifier `dos`
Pruebas.lean:3:9: error: unexpected token '#eval'; expected term
3
```

Cada mensaje empieza con la misma cabecera: **archivo, línea y columna**, separados por dos puntos, y después la gravedad (`error`), a veces con un nombre entre paréntesis que identifica la clase de error. Las líneas se numeran desde 1 y las columnas desde 0, de modo que `1:6` es la línea 1, séptimo carácter, justo donde empieza `"uno"`. En VS Code no hace falta contar: el subrayado rojo está en ese punto y el Infoview muestra el mismo texto.

Veamos los tres errores, del más claro al más oscuro.

**El segundo** es el más fácil: `Unknown identifier` seguido de `dos`. Un *identificador* (identifier) es un nombre. Lean ha encontrado el nombre `dos` y no sabe a qué se refiere, porque nadie lo ha definido. Es el mensaje que verás cuando te equivoques al teclear un nombre, o cuando olvides las comillas de una cadena.

**El tercero** es un error de sintaxis. A `#eval 2 +` le falta el segundo sumando. Lean siguió leyendo en busca de él, se encontró con el `#eval` de la línea siguiente y protestó: `unexpected token '#eval'; expected term`. Un *token* es una unidad del texto (una palabra, un número, un símbolo) y un *término* (term) es, en el vocabulario de Lean, una expresión. La traducción es: «esperaba una expresión y me he encontrado un `#eval`». Hay una lección aquí: en los errores de sintaxis, el mensaje nombra lo que Lean encontró *después* del sitio donde está el problema.

**El primero** es el más frecuente y el menos legible. Hemos intentado sumar una cadena y un número. El mensaje dice que Lean no ha podido «sintetizar una instancia» de algo llamado `HAdd String Nat`. No tenemos aún el vocabulario para entenderlo del todo, porque habla de las clases de tipos del capítulo 11, pero se puede leer así: `HAdd` es el nombre interno de la suma, y `HAdd String Nat` es «sumar un `String` con un `Nat`». Lean ha buscado una manera de hacer esa suma y no existe ninguna. El `?m.1` del final es un hueco: el tipo del resultado, que Lean no llegó a determinar. Las líneas que empiezan por `Hint:` son sugerencias para investigar el fallo; por ahora puedes ignorarlas.

> **Advertencia (tres mensajes que verás a menudo).**
>
> - `Unknown identifier`: un nombre mal escrito o sin definir.
> - `unexpected token …; expected …`: un error de sintaxis. Mira lo que hay justo antes del punto señalado.
> - `failed to synthesize instance of type class`, seguido de una línea como `HAdd String Nat ?m.1`: has usado una operación con tipos para los que no está definida. Los tipos implicados están en esa segunda línea.
>
> Los mensajes de Lean están en inglés y no se pueden traducir. A lo largo del libro iremos explicando los más habituales a medida que aparezcan.

Por último, mira la cuarta línea de la respuesta: un `3` solitario. Es el resultado del último `#eval 3`, que está bien. Lean no se detiene en el primer error. Procesa el archivo orden a orden y, cuando una falla, la deja atrás y continúa con la siguiente. Por eso en un archivo largo puedes tener un error en la línea 10 y seguir viendo resultados correctos en la línea 200.

## 6.6 Un proyecto con Mathlib, para más adelante

Las Partes I a VI de este libro usan solo lo que trae la toolchain, sin ninguna biblioteca externa. El capítulo 26 es la excepción: presenta Mathlib, la gran biblioteca de matemáticas de la comunidad de Lean. No vas a necesitarla hasta entonces, y puedes dejar esta sección para ese momento. La incluimos aquí porque la creación de un proyecto con Mathlib es el caso en que fijar bien la versión importa más y en el que es más fácil equivocarse.

Mathlib no forma parte de la toolchain. Es una *dependencia* (dependency): una biblioteca externa que lake descarga para el proyecto. Para descargarla hace falta tener instalado Git, el sistema de control de versiones.

Lo que describe esta sección se ejecutó al preparar el capítulo 26, cuyo código vive en un proyecto creado con la misma plantilla (`codigo-mathlib/`; allí con `lake init`, que es lo mismo desde una carpeta ya creada). La sección 26.2 muestra la salida real de las órdenes y el tamaño de lo que descargan.

### Crear el proyecto

La orden es la misma de la sección 6.4, con una palabra más al final. Esa palabra, `math`, es el nombre de otra plantilla:

```bash
lake +leanprover/lean4:v4.36.0 new MiProyecto math
```

Esta vez el `+leanprover/lean4:v4.36.0` no es opcional. La toolchain con la que se ejecuta lake decide qué versión de Mathlib queda fijada, como veremos enseguida.

lake crea los archivos del proyecto y, a continuación, descarga Mathlib y las bibliotecas de las que depende Mathlib. Las guarda en la carpeta `.lake/packages` del proyecto. Es una descarga grande: con la caché, varios gigas.

La caché se trae, cuando hace falta pedirla, con esta orden:

```bash
lake exe cache get
```

Mathlib es una biblioteca enorme, y compilarla entera en un ordenador personal lleva mucho tiempo. Para evitarlo, el proyecto Mathlib publica los archivos ya compilados de cada versión. `cache` es un ejecutable que viene con Mathlib, y `cache get` descarga los archivos compilados que corresponden exactamente a la versión del proyecto. Con Mathlib `v4.36.0` no hace falta darla tras crear el proyecto: la descarga de la caché se lanza sola al terminar de traer Mathlib, siempre que la toolchain coincida, y así ocurrió al crear el del capítulo 26. Aun así, `lake exe cache get` es la orden que debes recordar: es la que se usa cuando alguien clona un proyecto ya existente, y la que arregla la situación si un `lake build` empieza inesperadamente a compilar Mathlib entera.

### Qué queda escrito, y por qué importa

Veamos qué archivos crea la plantilla y qué contienen. El archivo `lean-toolchain` dice:

```text
leanprover/lean4:v4.36.0
```

Y este es `lakefile.toml`:

```toml
name = "MiProyecto"
version = "0.1.0"
keywords = ["math"]
defaultTargets = ["MiProyecto"]

[leanOptions]
pp.unicode.fun = true # pretty-prints `fun a ↦ b`
relaxedAutoImplicit = false
weak.linter.mathlibStandardSet = true
maxSynthPendingDepth = 3

[[require]]
name = "mathlib"
scope = "leanprover-community"
rev = "v4.36.0"

[[lean_lib]]
name = "MiProyecto"
```

Compáralo con el de la sección 6.4. Hay tres diferencias:

- **No hay ejecutable.** La plantilla `math` solo crea una biblioteca, y por eso `defaultTargets` nombra la biblioteca. Tampoco hay `Main.lean`.
- **`[leanOptions]`** ajusta varias opciones de Lean al estilo que usa Mathlib. No hace falta entenderlas.
- **`[[require]]`** declara la dependencia, y es la parte importante. `name` y `scope` identifican el paquete: `mathlib`, del grupo `leanprover-community`. Y `rev = "v4.36.0"` fija la *revisión* (revision), es decir, la versión exacta de Mathlib que se usará. `v4.36.0` es una etiqueta del repositorio de Mathlib: la que la comunidad pone a la versión de Mathlib compatible con Lean 4.36.0.

La versión del proyecto queda fijada, por tanto, en dos sitios, y los dos son necesarios:

1. `lean-toolchain` fija la versión de **Lean**: `leanprover/lean4:v4.36.0`.
2. `rev` en `lakefile.toml` fija la versión de **Mathlib**: `v4.36.0`.

Los dos valores los ha escrito lake a partir de una sola cosa: la toolchain con la que lo ejecutaste. Con `+leanprover/lean4:v4.36.0`, lake anota esa toolchain en `lean-toolchain` y elige como `rev` la etiqueta de Mathlib del mismo nombre. Cada versión de Mathlib funciona con una única versión de Lean, y la etiqueta `v4.36.0` de Mathlib declara en su propio `lean-toolchain` precisamente `leanprover/lean4:v4.36.0`. Las dos piezas encajan.

Cuando lake descarga las dependencias, anota además en `lake-manifest.json` la revisión exacta de cada una, incluidas las bibliotecas de las que depende Mathlib. Ese archivo también viaja con el proyecto.

### La orden que no debes usar para este libro

En la documentación de la comunidad y en muchos tutoriales encontrarás esta otra orden para crear un proyecto con Mathlib:

```bash
lake +leanprover-community/mathlib4:lean-toolchain new MiProyecto math
```

La diferencia está en lo que sigue al `+`. En lugar de nombrar una versión, `leanprover-community/mathlib4:lean-toolchain` significa: «usa la toolchain que diga el archivo `lean-toolchain` de la rama principal del repositorio de Mathlib».

> **Advertencia (esa orden no reproduce los ejemplos del libro).** La rama principal de Mathlib cambia todos los días y sigue de cerca las versiones más recientes de Lean, incluidas las versiones candidatas, que aún no son definitivas. La orden anterior toma la toolchain que tenga esa rama **el día que la ejecutas**. El 11 de diciembre de 2026, cuando se escribió este capítulo, el archivo `lean-toolchain` de esa rama decía `leanprover/lean4:v4.37.0-rc2`: menos de un mes después de publicarse la 4.36.0, la orden ya habría creado un proyecto con otra versión de Lean. Es una orden razonable para empezar un proyecto propio con lo último. No sirve para seguir un libro, ni para reproducir un resultado: dos personas que la ejecuten con una semana de diferencia obtienen proyectos distintos. Para este libro, usa siempre la orden con `+leanprover/lean4:v4.36.0`.

La moraleja es la misma del principio del capítulo. Una orden que dice «lo último» produce resultados que dependen del día. Una orden que nombra una versión produce siempre lo mismo.

## 6.7 Escribir símbolos Unicode

El código de Lean usa símbolos que no están en el teclado: `→`, `∀`, `∧`, `α`, `⟨`, `⟩` y bastantes más. Ya los conoces de la Parte I, donde los escribíamos como notación matemática. En Lean forman parte del código fuente.

En VS Code, la extensión de Lean los escribe por ti. Dentro de un archivo `.lean`, teclea una barra invertida seguida de una abreviatura, y la extensión la sustituye por el símbolo. Por ejemplo:

| Tecleas | Obtienes |
|---|---|
| `\to` | `→` |
| `\and` | `∧` |
| `\or` | `∨` |
| `\not` | `¬` |
| `\forall` | `∀` |
| `\exists` | `∃` |
| `\a` | `α` |

La sustitución ocurre en cuanto la abreviatura está completa y no puede confundirse con el principio de otra más larga. Si no ocurre sola, la tecla `Tab` la fuerza. Y a la inversa: al dejar el ratón sobre un símbolo del código, la extensión muestra con qué abreviaturas se escribe.

Hasta el capítulo 7 no vas a necesitar ningún símbolo, y cada capítulo indicará cómo se escribe cada símbolo nuevo la primera vez que aparezca. La tabla completa, con las alternativas en texto plano que admite Lean para algunos de ellos, está en el [Apéndice E](E-unicode.md).

## Ejercicios

Los ejercicios de este capítulo son de manejo del entorno. Hazlos todos con el teclado delante: el objetivo es que crear un proyecto, construirlo y preguntarle cosas a Lean deje de requerir atención. Las soluciones están en [F-soluciones-06.md](F-soluciones-06.md), y los ejercicios con código, en `codigo/Cap06_Ejercicios.lean`.

**Ejercicio 6.1 (★).** Ejecuta `elan --version`, `lean --version`, `lake --version` y `elan show` dos veces: una desde tu carpeta personal y otra desde la carpeta `MiProyecto`. ¿Qué líneas cambian? ¿Cómo sabes, mirando solo la salida de `elan show`, si la versión la ha decidido un archivo `lean-toolchain` o la toolchain por defecto?

**Ejercicio 6.2 (★).** Sin ejecutar nada todavía, predice qué archivos creará `lake +leanprover/lean4:v4.36.0 new Saludo` y con qué orden se lanzará su ejecutable. Después créalo, constrúyelo y ejecútalo. Por último, predice y comprueba lo mismo para un proyecto llamado `hola-mundo`: ¿cómo se llaman su biblioteca y su ejecutable? Pista: mira `lakefile.toml`.

**Ejercicio 6.3 (★).** Predice la respuesta de Lean a cada orden antes de comprobarla.

```lean
#eval 2 + 3 * 4
#eval (2 + 3) * 4
#eval 17 / 5
#eval 17 % 5
#eval "ja" ++ "ja" ++ "ja"
#eval ("ja" ++ "ja" ++ "ja").length
```

**Ejercicio 6.4 (★).** Predice la respuesta de Lean a cada orden antes de comprobarla. Recuerda que `#check` no evalúa.

```lean
#check 42
#check "42"
#check 42 + 1
#check "42" ++ "1"
#check "42".length + 1
#check 3.14
#check "3.14".length
```

**Ejercicio 6.5 (★★).** En `MiProyecto`, cambia `MiProyecto/Basic.lean` para que el programa te salude por tu nombre, sin tocar `Main.lean`. Ejecuta `lake build` y anota qué pasos aparecen en la salida. Ejecuta `lake build` otra vez sin cambiar nada: ¿qué aparece ahora? Explica la diferencia.

**Ejercicio 6.6 (★★).** Cada una de estas tres líneas produce un error. Ponlas en `Pruebas.lean`, lee los tres mensajes y, para cada uno, indica la línea y la columna que señala, explica con tus palabras qué le pasa a Lean y corrige la línea.

```lean
#eval "Lean" ++ 4
#eval "Lean".lenght
#eval (1 + 2
```

**Ejercicio 6.7 (★★).** Usa `#eval` como calculadora:

1. ¿Cuántos segundos tiene un año bisiesto?
2. Calcula $2^{64}$. Calcula lo mismo en la consola de Node o del navegador con `2 ** 64` y en Python con `2 ** 64`. ¿Cuál de los tres resultados es distinto, y por qué?
3. Comprueba con un ejemplo que la longitud de una concatenación es la suma de las longitudes.
4. Comprueba que `7 / 2 * 2 + 7 % 2` vale `7`. ¿Qué propiedad de la división entera estás comprobando?

**Ejercicio 6.8 (★★★).** Vas a añadir un módulo a la biblioteca.

1. Crea el archivo `MiProyecto/Notas.lean` con dos líneas: `#eval 6 * 7` y `#check "seis por siete"`.
2. Ejecuta `lake build`. ¿Aparece algo sobre `Notas`? ¿Por qué?
3. Añade la línea `import MiProyecto.Notas` al final de `MiProyecto.lean` y ejecuta `lake build` de nuevo. ¿Qué aparece ahora? ¿Dónde han ido a parar las respuestas de `#eval` y `#check`?
4. A partir de lo observado, explica con una frase qué módulos construye `lake build`.

**Ejercicio 6.9 (★).** Solo para VS Code. En `Pruebas.lean`, escribe un comentario que contenga el texto `α → β ∧ γ` usando las abreviaturas de la sección 6.7. La abreviatura de `β` es `\b` y la de `γ` es `\g`. Después deja el ratón sobre el símbolo `→`: ¿qué abreviaturas te ofrece la extensión para escribirlo?

## Resumen

- Una toolchain es una versión concreta de Lean con todas sus herramientas. La de este libro es `leanprover/lean4:v4.36.0`. Lean publica una versión nueva aproximadamente cada mes, así que usar exactamente esa es la única forma de reproducir los ejemplos.
- elan instala toolchains y elige cuál se usa. Las órdenes `lean` y `lake` de la terminal son intermediarios de elan. El instalador deja por defecto `stable`; `elan default leanprover/lean4:v4.36.0` lo cambia a la versión del libro.
- El archivo `lean-toolchain`, de una línea, fija la toolchain de un proyecto. Como viaja con el proyecto, la versión no depende de la máquina.
- lake crea, construye y ejecuta proyectos. `lake new MiProyecto` genera una biblioteca (`MiProyecto`) y un ejecutable (`miproyecto`, en minúsculas), configurados en `lakefile.toml`. `lake build` construye y `lake exe miproyecto` ejecuta.
- `main` es el punto de entrada del ejecutable. Hasta el capítulo 12 es una caja negra.
- En VS Code, la extensión Lean 4 comprueba el archivo mientras escribes y muestra las respuestas de Lean en el Infoview. Conviene abrir siempre la carpeta del proyecto.
- `#eval e` calcula y muestra el valor de `e`. `#check e` muestra su tipo, con la forma `e : tipo`, sin calcularlo. La respuesta de `#check` es un juicio de tipado.
- Un mensaje de error empieza por archivo, línea y columna. Lean no se detiene en el primer error: sigue con la orden siguiente.
- Un proyecto con Mathlib se crea con `lake +leanprover/lean4:v4.36.0 new MiProyecto math`, que en esta versión descarga también la caché; `lake exe cache get` la trae a mano cuando haga falta. Su versión queda fijada en dos sitios: `lean-toolchain` (Lean) y `rev = "v4.36.0"` en `lakefile.toml` (Mathlib).
- La orden con `+leanprover-community/mathlib4:lean-toolchain` toma la versión que tenga Mathlib ese día, y por eso no sirve para reproducir este libro.

## Conceptos introducidos

- Toolchain; nombre de una toolchain, `leanprover/lean4:v4.36.0` (sección 6.1)
- elan: gestor de versiones; `elan default`, `elan show`; toolchain por defecto; intermediarios `lean` y `lake`; selección con `+toolchain` (secciones 6.1, 6.2 y 6.4)
- Archivo `lean-toolchain` (sección 6.2)
- VS Code con la extensión Lean 4; Infoview; subrayados de error, aviso e información (sección 6.3)
- lake: sistema de construcción y de proyectos; paquete (package); `lake new`, `lake build`, `lake exe` (sección 6.4)
- `lakefile.toml`: `[[lean_lib]]`, `[[lean_exe]]`, `defaultTargets`; biblioteca y ejecutable; objetivo (target); manifiesto `lake-manifest.json`; carpeta `.lake` (sección 6.4)
- Módulo (module) como archivo `.lean`, e `import`, con una explicación mínima; el desarrollo está en el capítulo 7 (sección 6.4)
- `main` como punto de entrada del ejecutable, tratado como caja negra hasta el capítulo 12 (sección 6.4)
- `#eval` y `#check`; forma `e : tipo` de la respuesta de `#check` (sección 6.5)
- Comentarios `--` y `/- … -/` (secciones 6.4 y 6.5)
- Operadores `+`, `*`, `^`, `/`, `%` sobre números naturales y `++` sobre cadenas; `.length`; los nombres `Nat`, `String` y `Float`, solo como nombres de tipos (sección 6.5)
- Anatomía de un mensaje de error: archivo, línea, columna; `Unknown identifier`, `unexpected token`, `failed to synthesize instance` (sección 6.5)
- Dependencia (dependency); plantilla `math`; `[[require]]` y `rev`; `lake exe cache get` (sección 6.6)
- Abreviaturas Unicode del editor: `\to`, `\and`, `\forall`… (sección 6.7)
