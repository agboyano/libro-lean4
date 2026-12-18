Archivo de trabajo; no forma parte del libro.

# Revisión independiente del capítulo 6

Archivos revisados: `06-instalacion-y-entorno.md` (727 líneas), `F-soluciones-06.md` (215 líneas), `codigo/Cap06.lean`, `Cap06_Ejercicios.lean`, `Cap06_Soluciones.lean`. Contraste con `REGISTRO.md` (filas 6.1–6.7 y «Conocimientos que se asumen»), `E-unicode.md`, `26-mathlib.md` (26.2) y `codigo-mathlib/` (solo lectura).

Entorno de las comprobaciones: Linux, toolchain `leanprover/lean4:v4.36.0` (Lake 5.0.0-src+611c117), **elan 4.4.0** (`3cc76985a 2026-11-18`) y **sin toolchain por defecto configurada**. Proyectos de prueba en `/tmp/claude-1000/s/497971668716/scratchpad/rev06/`, creados con `lake +leanprover/lean4:v4.36.0 new …`. No se ha instalado ni desinstalado nada, no se ha tocado la toolchain por defecto ni se ha creado ningún proyecto con Mathlib. Lo no ejecutable se ha cotejado con: el código fuente de elan en la etiqueta `v4.5.0` (`elan_mode.rs`, `config.rs`, `self_update.rs`, `setup_mode.rs`, `toolchain.rs`, `notifications.rs`, `CHANGELOG.md`), el README de elan, el manual de la extensión (`vscode-lean4/manual/manual.md`), las páginas de versiones de `leanprover/lean4` y `leanprover/elan`, el historial de `lean-toolchain` de `leanprover-community/mathlib4`, y la fuente de la plantilla de lake que trae la propia toolchain (`src/lean/lake/Lake/CLI/Init.lean`).

**Balance:** ningún hallazgo grave. 2 medios (el momento en que elan descarga la toolchain, l. 101; PowerShell en Windows, l. 67) y 9 leves. Todas las salidas de `lake` y de `lean` que el capítulo y las soluciones muestran coinciden carácter a carácter con lo ejecutado, salvo los tiempos.

## Órdenes, archivos y salidas

Veredictos: **ejecutado** (reproducido en el directorio de prueba), **documentación** (cotejado con fuente o manual oficial), **no comprobable**.

| Afirmación | Línea | Veredicto | ¿Se sostiene? |
|---|---|---|---|
| Lean 4.36.0 publicada el 16 de noviembre de 2026; versión nueva cada mes | 27, 31 | documentación (página de versiones de lean4) | Sí |
| Orden de instalación Linux/macOS `curl … elan-init.sh -sSf \| sh` | 64 | documentación (README de elan) | Sí |
| Órdenes de Windows; «(Símbolo del sistema o PowerShell)» | 67–73 | documentación | Las órdenes sí; el paréntesis **no** (hallazgo 2) |
| El instalador dice dónde instala, pide confirmación, usa `~/.elan` / `%USERPROFILE%\.elan`, añade `~/.elan/bin` al `PATH` | 75 | documentación (README y `self_update.rs`) | Sí |
| Instaladores por plataforma en la sección de versiones; `elan self uninstall` revierte los cambios | 77 | documentación | Sí |
| `elan --version` → `elan 4.5.0 (36ddaff58 2026-11-30)` | 86 | documentación: la versión 4.5.0 existe, con ese commit y esa fecha; formato ejecutado con 4.4.0 | Sí |
| El instalador deja `stable` por defecto | 91 | documentación (`setup_mode.rs`: `unwrap_or("stable")`) | Sí |
| `elan default …`: «La primera vez, elan descarga la toolchain […] y termina con esta línea» | 101 | documentación (fuente y CHANGELOG de elan) | **No** (hallazgo 1). El texto `info: default toolchain set to '…'` sí es correcto |
| `lean --version`, `lake --version` | 115–116 | ejecutado | Sí, idéntico |
| `elan show` fuera de proyecto: `… (default)` + línea de versión | 124–125 | documentación (`elan_mode.rs`: con una sola toolchain no hay cabeceras; etiqueta `(default)`); la segunda línea, ejecutada | Sí |
| `lean`/`lake` de `~/.elan/bin` son intermediarios; las toolchains están en `~/.elan/toolchains` | 128 | ejecutado (listado de carpetas) | Sí |
| Regla de `lean-toolchain` (carpeta actual o ascendientes; si no, la de por defecto; descarga si falta) | 142 | documentación (`config.rs`); la parte «por defecto» ejecutada (sin toolchain por defecto, `lean` fuera de proyecto da error) | Sí (omite `elan override`, simplificación aceptable) |
| `elan show` en proyecto: `(overridden by '…/lean-toolchain')` | 149–150 | ejecutado | Sí |
| ∀ arriba a la derecha; paleta; menú de órdenes | 177 | documentación (manual) | Sí |
| El proyecto creado desde el menú usa `leanprover/lean4:stable` | 179 | documentación (manual, literal) | Sí |
| El Infoview se abre solo; `Ctrl+Shift+Enter` | 185 | documentación | Sí |
| Barra naranja «en el margen» | 189 | documentación | Impreciso (hallazgo 7) |
| Subrayados rojo / naranja / azul | 190 | documentación (manual, literal) | Sí |
| El Infoview sigue al cursor; sección con todos los mensajes | 191 | documentación | Sí |
| Los cambios en un archivo importado no se propagan; `Ctrl+Shift+X` | 192 | documentación | Sí |
| La extensión sabe instalar elan y trae guía; por defecto `stable` | 171 | documentación (existen «Setup Guide» y «Setup: Install Elan»); el valor por defecto en ese camino, no comprobable | Verosímil |
| `lake new MiProyecto` no escribe nada | 208 | ejecutado | Sí con Git instalado; sin Git, no (hallazgo 3) |
| `cat lean-toolchain` | 216 | ejecutado | Sí |
| `lake +leanprover/lean4:v4.36.0 new MiProyecto` | 224 | ejecutado | Sí |
| Segunda vez: `error: package already initialized` | 229 | ejecutado | Sí |
| Árbol de archivos; repositorio Git vacío; `.gitignore` de una línea `/.lake` | 236–248 | ejecutado | Sí |
| `lakefile.toml`, `Basic.lean`, `MiProyecto.lean`, `Main.lean` | 253–301 | ejecutado | Sí, idénticos |
| Salida del primer `lake build` (11 pasos, dos líneas `info:`) | 318–327 | ejecutado | Sí |
| Manifiesto «casi vacío»; `.lake/build/bin/miproyecto`; `clang` en la toolchain | 332–337 | ejecutado | Sí (`"packages": []`) |
| Segundo `lake build`: solo `Build completed successfully (11 jobs).` | 342 | ejecutado | Sí |
| `lake exe miproyecto` → `Hello, world!`; construye antes si hace falta | 352–355 | ejecutado (también en un proyecto recién creado) | Sí |
| `lake exe MiProyecto` → `error: unknown executable MiProyecto` | 357 | ejecutado | Sí |
| Fuera de un proyecto: `error: [root]: no configuration file with a supported extension:` + los dos archivos | 359 | ejecutado | Sí |
| Ejemplo trabajado: seis pasos (falta el 7) y `Hello, mundo!` | 376–382 | ejecutado | Sí |
| `lean Pruebas.lean` → `3`, `"Hola, Lean"`, `1 + 2 : Nat`; `lake build` ignora `Pruebas.lean` | 410–417 | ejecutado | Sí |
| Todos los `#eval` y `#check` de 6.5, incluido `1 + 1 = 2 : Prop` | 428–488 | ejecutado (`lake lean Cap06.lean`) | Sí |
| Los tres errores y el `3` final | 505–511 | ejecutado | Sí, idéntico |
| `lake … new MiProyecto math` descarga Mathlib y, en esta versión, la caché | 547–560 | documentación: `Init.lean` (la plantilla `math` llama a `updateManifest`) y el `post_update` del `lakefile.lean` de Mathlib v4.36.0 (leído en `codigo-mathlib/.lake/packages/mathlib`) | Sí; coincide con 26.2 |
| `lean-toolchain` y `lakefile.toml` de la plantilla `math` | 567–591 | documentación (`mathTomlConfigFileContents` en `Init.lean`, literal) y `codigo-mathlib/lakefile.toml` | Sí; `codigo-mathlib/` solo difiere en la línea `weak.linter.mathlibStandardSet`, como explica 26.2 |
| Sin ejecutable ni `Main.lean` en la plantilla `math` | 595 | documentación (`Init.lean`) | Sí |
| `rev` se elige a partir de la toolchain; la etiqueta `v4.36.0` de Mathlib declara `leanprover/lean4:v4.36.0` | 604 | documentación (`mathRev` en `Init.lean`) y lectura de `codigo-mathlib/.lake/packages/mathlib/lean-toolchain` | Sí |
| El manifiesto anota la revisión de cada dependencia | 606 | lectura de `codigo-mathlib/lake-manifest.json` (9 paquetes) | Sí |
| `+leanprover-community/mathlib4:lean-toolchain` aparece en la documentación de la comunidad y toma el archivo de la rama principal | 613–616 | documentación (wiki de mathlib4 «Using mathlib4 as a dependency»; `toolchain.rs` lee `…/HEAD/lean-toolchain`) | Sí |
| El 11 de diciembre de 2026 esa rama decía `v4.37.0-rc2` | 618 | documentación (historial del archivo: rc2 desde el 3 de diciembre, 4.37.0 desde el 15) | Sí |
| Abreviaturas `\to`, `\and`, `\or`, `\not`, `\forall`, `\exists`, `\a`, `\b`, `\g`, `\r` | 630–636, 697; sol. 215 | cotejado con `E-unicode.md` | Sí |
| Sustitución automática, `Tab`, abreviaturas al pasar el ratón | 638 | documentación (manual) | Sí |
| Sol. 6.2: `lakefile.toml` de `Saludo` y de `hola-mundo`; `HolaMundo.lean`, `HolaMundo/Basic.lean`; `lake exe hola-mundo` | sol. 23–65 | ejecutado | Sí |
| Sol. 6.3, 6.4, 6.7 | sol. 71–92, 164–170 | ejecutado (`lake lean Cap06_Soluciones.lean`) | Sí |
| Sol. 6.5: salidas de `lake build` y `Hello, Ana!` | sol. 106–122 | ejecutado | Sí |
| Sol. 6.6: los tres mensajes | sol. 137–147 | ejecutado | Sí, con salto de línea final (hallazgo 5) |
| Sol. 6.7.2: JavaScript da `18446744073709552000` | sol. 173 | ejecutado (Node, Python) | Sí |
| Sol. 6.8: sin `import`, nada; con `import`, 14 pasos, `ℹ`, líneas `info:`; cada construcción repite los mensajes | sol. 181–205 | ejecutado (la repetición aparece como `ℹ [4/14] Replayed MiProyecto.Notas`) | Sí, idéntico |

### Hallazgos

1. **L. 101–105.** «La primera vez, elan descarga la toolchain, cosa que puede llevar unos minutos, y termina con esta línea: `info: default toolchain set to 'leanprover/lean4:v4.36.0'`».
   Problema: desde elan 4.0 `elan default` no descarga nada. La función `default_` de `elan_mode.rs` (v4.5.0) solo valida el nombre y lo guarda, y el CHANGELOG lo dice: «The configured default toolchain name is stored unresolved (and not immediately installed) but is resolved before every use». La orden responde al instante; la descarga de varios minutos ocurre en la orden *siguiente*, `lean --version` (l. 110), cuya salida mostrada (l. 115–116) tampoco incluye las líneas de descarga. El lector verá justo lo contrario de lo descrito, en el primer minuto de uso. La intuición de la l. 128 («la descarga si no la tienes») sí describe el comportamiento real.
   Corrección propuesta: l. 101: «elan anota la elección y responde enseguida con esta línea:». Y tras la l. 107: «La primera vez que uses `lean` o `lake`, elan descarga la toolchain, cosa que puede llevar unos minutos y muestra antes varias líneas de progreso. Después responden así:».
   Severidad: **media**. Veredicto: documentación (fuente y CHANGELOG); no ejecutado, porque exigiría cambiar la toolchain por defecto.

2. **L. 67.** «En Windows, en una terminal (Símbolo del sistema o PowerShell):».
   Problema: el capítulo dice (l. 61) que da las órdenes de la documentación oficial, pero el README de elan dice «Command Prompt or PowerShell ≥ version 7.4.1». La restricción importa: el PowerShell que trae Windows es el 5.1, donde `curl` es un alias de `Invoke-WebRequest` y `curl -O --location …` falla. Además el bloque está etiquetado `bash`.
   Corrección propuesta: «En Windows, en el Símbolo del sistema (`cmd`); en PowerShell solo funcionan a partir de la versión 7.4.1:». Etiquetar el bloque como `text`.
   Severidad: **media**. Veredicto: documentación (README); el fallo en PowerShell 5.1 no se ha ejecutado (no hay Windows).

3. **L. 208.** «La orden no escribe nada en pantalla.» (y l. 248, «lake ha convertido la carpeta en un repositorio de Git vacío»).
   Problema: solo es cierto si Git está instalado, y el capítulo no pide Git hasta la l. 538 (sección 6.6, «para más adelante»). Ejecutado sin `git` en el `PATH`, `lake new` crea el proyecto pero escribe:
   ```text
   info: stderr:
   could not execute external process 'git'
   error: external command 'git' exited with code 255
   warning: failed to initialize git repository
   ```
   Un lector de Windows sin Git ve la palabra `error` en su primera orden de lake.
   Corrección propuesta: añadir tras la l. 208: «(Si no tienes instalado Git, el sistema de control de versiones, lake avisa de que no ha podido crear el repositorio, `warning: failed to initialize git repository`. El proyecto se crea igual y sirve para todo este capítulo.)».
   Severidad: leve. Veredicto: ejecutado.

4. **Sol. l. 40–48 (ejercicio 6.2).** El bloque de órdenes contiene `lake build` y `lake exe saludo`, y la salida mostrada es solo `Hello, world!`.
   Problema: `lake build` en un proyecto recién creado escribe las diez líneas de construcción de la l. 318 del capítulo; la salida mostrada es la de la última orden únicamente.
   Corrección propuesta: «Tras las líneas de construcción, la última orden escribe:» antes del bloque de salida.
   Severidad: leve. Veredicto: ejecutado.

5. **Sol. l. 147 y 152 (ejercicio 6.6).** «`Pruebas.lean:4:0: error: unexpected end of input…`» / «**Línea 4, columna 0**. El archivo solo tiene tres líneas: la posición señalada es el final del archivo.»
   Problema: la posición depende de que el archivo termine en salto de línea. Con las mismas tres líneas sin salto final (lo que hace VS Code por omisión al pegar tres líneas), Lean responde `Pruebas.lean:3:12: error: unexpected end of input; expected ')', ',' or ':'`. El lector puede ver una posición distinta de la que la solución le pide identificar.
   Corrección propuesta: añadir en el punto 3: «Si tu archivo no termina con un salto de línea, verás `3:12`, que es el mismo sitio: el final del archivo.»
   Severidad: leve. Veredicto: ejecutado (ambas variantes).

6. **L. 86 y sol. l. 3.** «`elan 4.5.0 (36ddaff58 2026-11-30)`» / «Las salidas de terminal que se muestran se obtuvieron con elan 4.5.0».
   No es un defecto del texto (la versión existe con ese commit y fecha), pero conviene que conste: la máquina en la que se revisa tiene elan 4.4.0 y ninguna toolchain por defecto, de modo que las salidas con `(default)` (l. 124, sol. l. 12) no se han podido reproducir aquí; se sostienen por el código fuente de elan. Sin corrección. Severidad: ninguna (nota).

7. **L. 189.** «una barra naranja marca en el margen la parte del archivo que aún no ha terminado».
   Problema: el manual dice que el progreso «is displayed using an orange bar on the right side of the editor as part of the scroll bar». «En el margen» sugiere el margen izquierdo, junto a los números de línea.
   Corrección propuesta: «una barra naranja, a la derecha del editor, junto a la barra de desplazamiento, marca la parte…».
   Severidad: leve. Veredicto: documentación.

## Regla de exposición

Comprobado: las dieciséis filas que `REGISTRO.md` atribuye al capítulo (6.1–6.7) están explicadas en la sección que indica el registro. (La fila de lake dice 6.4 y lake se presenta ya en 6.1, l. 43; sin consecuencias.) `main`, `IO Unit`, `IO.println`, `def`, `:=` y `s!"…"` se leen con una frase cada uno y no se reutilizan, como exige la fila «(mínimo)». Identificador, token y término se definen en el punto de uso (l. 518–520).

Referencias cruzadas abiertas y correctas: prefacio (toolchain y fecha, l. 38–48 del prefacio); 6.2, 6.4, 6.5, 6.7 internas; capítulo 3 (juicio de tipado); capítulo 7 (`def` en 7.2, notación de punto en 7.1, tipos básicos en 7.7 —incluida la «promesa del capítulo 6» sobre `3.5`, l. 663 del capítulo 7—, `import` en 7.8); capítulo 8 (proyecciones, 8.1); capítulos 11, 12, 14 y 19 (este último cita 6.3 en sus prerrequisitos); sección 26.2; Apéndice E. Las partes citadas (III, IV, V) corresponden a los capítulos que se les atribuyen en `PLAN.md`.

Menciones hacia delante, todas señaladas y por tanto aceptables: «estado de una demostración» (l. 183, «más adelante»; l. 194, capítulo 19); clases de tipos y `HAdd` (l. 522, «no tenemos aún el vocabulario […] capítulo 11»); `Prop` (l. 470–476, caja «Para profundizar», remite al capítulo 14); `IO` (l. 305, capítulo 12); Mathlib (6.6, capítulo 26). Los símbolos de la l. 624 (`→`, `∀`, `∧`, `α`, `⟨`, `⟩`) aparecen todos en la Parte I (`α` y `⟨ ⟩` en el capítulo 3).

Hallazgos:

8. **L. 144, 248, 560, 597, 616.** «se guarda en el mismo repositorio que el código» / «lake ha convertido la carpeta en un repositorio de Git vacío» / «cuando alguien clona un proyecto» / «una etiqueta del repositorio de Mathlib» / «la rama principal del repositorio».
   Problema: Git no figura en «Conocimientos que se asumen» ni en los capítulos 1–5, y la única glosa («Git, el sistema de control de versiones») está en la l. 538, después de los dos primeros usos. «Clonar», «rama» y «etiqueta» no se glosan en ningún sitio.
   Corrección propuesta: mover la glosa a la l. 248 («un repositorio de Git, el sistema de control de versiones, vacío»), y en la l. 144 escribir «se guarda junto al código». En 6.6 basta una frase: «En Git, una *etiqueta* es un nombre fijo para una versión concreta; una *rama*, una línea de trabajo que sigue cambiando; *clonar* es descargar una copia del repositorio». Alternativa: añadir «nociones de Git» a los conocimientos asumidos del registro.
   Severidad: leve. Comprobado a mano (búsqueda de «Git» y «repositorio» en el prefacio y en 01–05: sin resultados).

9. **L. 19.** «la forma de un juicio de tipado […] Aparece en un único comentario de la sección 6.5.»
   Problema: no aparece en ningún comentario. Aparece en un párrafo de texto (l. 466), en el resumen (l. 707) y en la lista de conceptos (l. 722). Además, en este capítulo «comentario» pasa a ser un término técnico (`--`), lo que hace la frase equívoca.
   Corrección propuesta: «Solo se usa en una observación de la sección 6.5.»
   Severidad: leve. Comprobado a mano.

## Afirmaciones técnicas dudosas

Comprobado y correcto, además de la tabla: columnas desde 0 y `1:6` como inicio de `"uno"` (l. 514); `3:9` es el final de `#eval 2 +` (l. 520); `/` y `%` sobre naturales (l. 449); la explicación del ejemplo trabajado (l. 385: `Main` se recompila porque su C generado incorpora la cadena, comprobado en `.lake/build/ir/Main.c`; el paso 7 falta porque el C de `MiProyecto` no cambia); el ejecutable en minúsculas (l. 272: `pkgNameStr.toLower` en `Init.lean`).

10. **L. 709 (Resumen) frente a l. 560.** «Un proyecto con Mathlib se crea con `lake +leanprover/lean4:v4.36.0 new MiProyecto math` seguido de `lake exe cache get`.» / «Con Mathlib `v4.36.0` no hace falta darla tras crear el proyecto: la descarga de la caché se lanza sola».
    Problema: el resumen presenta como paso necesario lo que la sección (y 26.2) dice que no hace falta. Es inocuo (la orden repetida no descarga nada), pero el resumen contradice al texto. La misma tensión está en la l. 554, que anuncia «La caché se trae con esta orden» antes de decir que no hay que darla.
    Corrección propuesta: l. 709: «…se crea con `lake +leanprover/lean4:v4.36.0 new MiProyecto math`, que en esta versión descarga también la caché; `lake exe cache get` la trae a mano cuando haga falta.» L. 554: «La caché se trae, cuando hace falta pedirla, con esta orden:».
    Severidad: leve. Veredicto: documentación (gancho `post_update` de Mathlib v4.36.0) y 26.2.

Sin más hallazgos en esta categoría.

## Código y ejercicios

`lake lean Cap06.lean`, `lake lean Cap06_Ejercicios.lean` y `lake lean Cap06_Soluciones.lean` terminan sin errores, y cada respuesta coincide con el comentario que la acompaña y con el capítulo. Los bloques de `Cap06.lean` reproducen los del capítulo; los archivos de la plantilla que se citan comentados coinciden con los que genera `lake new`. Los errores esperados anotados en `Cap06.lean` y `Cap06_Soluciones.lean` son los que imprime Lean 4.36.0.

Coherencia 6.6 / 26.2: sin contradicciones. `lake new` (6.6) frente a `lake init` (26.2) está explicado en ambos lados (l. 540 y 26.2, l. 63); el `lakefile.toml` de 6.6 es el literal de la plantilla y 26.2 explica la única línea que `codigo-mathlib/` ha quitado; ambos dicen que la caché se descarga sola al crear el proyecto y que `lake exe cache get` queda para proyectos recibidos o descargas interrumpidas; «varios gigas» (6.6) casa con los 7,3 GB de 26.2.

11. **`codigo/Cap06_Ejercicios.lean`, l. 25–26, frente al ejercicio 6.6 (l. 675).** «Las tres líneas dan error; por eso están comentadas. Descoméntalas de una en una.» / «Ponlas en `Pruebas.lean`, lee los tres mensajes y, para cada uno, indica la línea y la columna que señala».
    Problema: son dos procedimientos distintos. Quien siga el archivo de ejercicios verá otro nombre de archivo y otras líneas (28, 29 y, para el paréntesis, el final de ese archivo) que no coinciden con las de la solución (`Pruebas.lean:1:16`, `2:13`, `4:0`).
    Corrección propuesta: sustituir el comentario del archivo por «Las tres líneas dan error; por eso están comentadas. Cópialas a `Pruebas.lean`, como pide el enunciado: las posiciones de la solución se refieren a ese archivo.»
    Severidad: leve. Comprobado a mano.

Los ejercicios 6.1–6.5 y 6.7–6.9 no son ambiguos y sus soluciones responden a lo que se pregunta. El 6.1 presupone que se ha ejecutado `elan default` (la solución lo advierte en su último párrafo). La solución 6.9 declara que no se ha comprobado en VS Code; sus abreviaturas coinciden con `E-unicode.md`.

## Otros

- **L. 305.** «como la función `main` de C o de Java»: C y Java no están entre los conocimientos asumidos (Python y TypeScript). Es una analogía prescindible; bastaría «lo que se ejecuta al lanzar el programa». Leve.
- En `codigo/` hay dos archivos sin seguimiento, `RevTmp09.lean` y `RevTmp10.lean`, que no son de esta revisión; no se han tocado.
