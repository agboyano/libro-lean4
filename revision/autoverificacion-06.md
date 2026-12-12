# Autoverificación — Capítulo 6 (Instalación y entorno)

Archivo de trabajo; no forma parte del libro.

Entorno de la verificación: Linux x86_64, elan 4.5.0 (36ddaff58 2026-11-30), toolchain `leanprover/lean4:v4.36.0` (Lean 4.36.0, commit 611c117; Lake 5.0.0-src+611c117). Sin interfaz gráfica. Red: github.com accesible; `reservoir.lean-lang.org` y `release.lean-lang.org` no.

## 1. Orden de exposición

Términos, símbolos y órdenes nuevos, y dónde se explican:

| Elemento | Sección |
|---|---|
| toolchain, nombre `leanprover/lean4:v4.36.0` | 6.1 (caja Definición) |
| elan, lake (qué son) | 6.1 |
| `PATH` | 6.2, misma frase |
| `elan-init.sh`, `elan-init.ps1`, `elan self uninstall`, `elan --version` | 6.2 |
| `stable` (canal) | 6.2, Advertencia |
| `elan default`, `lean --version`, `lake --version`, `elan show` | 6.2 |
| intermediarios de elan; `~/.elan/toolchains` | 6.2, caja Intuición |
| `lean-toolchain` | 6.2 (caja Definición) |
| extensión Lean 4, menú ∀, paleta de órdenes | 6.3 |
| Infoview, subrayados, barra naranja, reinicio de archivo | 6.3 |
| `lake new`, `+toolchain` | 6.4 |
| biblioteca, ejecutable | 6.4, antes de `lakefile.toml` |
| `lakefile.toml`, TOML, paquete, `[[lean_lib]]`, `[[lean_exe]]`, `root`, `defaultTargets`, objetivo | 6.4, lista bajo el bloque |
| `def`, `:=` (mínimo) | 6.4, bajo `Basic.lean` |
| comentario `--`; `import`; módulo | 6.4, bajo `MiProyecto.lean` |
| `main`, `: IO Unit`, `IO.println` (caja negra) | 6.4, caja Nuevo concepto, justo bajo `Main.lean` |
| `s!"…{…}"` | 6.4, párrafo siguiente |
| `lake build`, manifiesto, `:c.o`, `.lake/build` | 6.4 |
| `lake exe` | 6.4 |
| `#eval` | 6.5 |
| `+`, `*`, `^`, paréntesis, `++`, `.length` | 6.5, lista bajo el bloque |
| `/`, `%` sobre naturales | 6.5 |
| `#check`, forma `e : tipo`, `Nat`, `String`, `Float` | 6.5 |
| `=` y `Prop` | 6.5, solo en «Para profundizar», explicados en la frase siguiente; no se registran |
| `/- … -/` | 6.5 |
| cabecera `archivo:línea:columna`, identificador, token, término, `HAdd`, `?m.1`, `Hint:` | 6.5 |
| dependencia, plantilla `math`, `lake exe cache get`, `[leanOptions]`, `[[require]]`, `scope`, `rev`, revisión, etiqueta | 6.6 |
| `leanprover-community/mathlib4:lean-toolchain` | 6.6 |
| abreviaturas `\to`, `\and`, `\or`, `\not`, `\forall`, `\exists`, `\a` | 6.7 |

Del registro se toman: «toolchain» y la versión fijada (prefacio); verificador de tipos, mypy, tsc (1.1). De la Parte I en curso se usa solo «juicio de tipado $e : \tau$» (3.4, planificado), en un párrafo de 6.5 y en los prerrequisitos.

Dudas honestas:

- En 6.5 el mensaje de error real habla de «type class» e «instance» (capítulo 11). No se puede evitar sin falsear el mensaje; se da una lectura suficiente y se remite al 11.
- Los símbolos `→ ∀ ∧ α ⟨ ⟩` de 6.7 no se explican como sintaxis de Lean (solo como caracteres que hay que saber teclear). El ejercicio 6.9 los usa dentro de un comentario.
- La tabla de 6.1 nombra `lakefile.toml` y `lake-manifest.json` antes de explicarlos (6.4); la propia fila dice su papel.

## 2. Lean

Ejecutado, con Lean 4.36.0:

- `lean Cap06.lean`, `lean Cap06_Ejercicios.lean`, `lean Cap06_Soluciones.lean`: los tres con código de salida 0.
- `lake build` en `codigo/` (roots `Cap04`, `Cap06`, `Cap06_Ejercicios`, `Cap06_Soluciones`): `Build completed successfully (10 jobs).`
- Script de comprobación (en el directorio temporal): los 14 bloques `lean` del capítulo y los 6 de las soluciones aparecen literalmente en `Cap06.lean` / `Cap06_Ejercicios.lean` / `Cap06_Soluciones.lean` (descomentados o comentados). Las 13 + 21 salidas anotadas como comentario coinciden con la salida real de `lean`: 0 discrepancias.
- Mensajes de error (6.5 y ejercicio 6.6): copiados de `lean Pruebas.lean` dentro de un proyecto creado con `lake new`. En los archivos de código van comentados bajo `ERROR ESPERADO`.

Ejecutado en el directorio temporal, y de ahí salen todos los bloques `text` y `toml`:

- `elan --version`, `elan default leanprover/lean4:v4.36.0` (con la toolchain ya instalada), `lean --version`, `lake --version`, `elan show` dentro y fuera de un proyecto, `lean +leanprover/lean4:v4.36.0 --version`.
- `lake new MiProyecto` y `lake +leanprover/lean4:v4.36.0 new MiProyecto`: contenido de `lean-toolchain`, `lakefile.toml`, `Main.lean`, `MiProyecto.lean`, `MiProyecto/Basic.lean`, `.gitignore`; lista de archivos; repositorio Git sin commits.
- `lake build` (primera y segunda vez), `lake exe miproyecto`, `lake exe MiProyecto` (error), `lake new` sobre carpeta existente (error), `lake build` fuera de un proyecto (error), reconstrucción tras editar `Basic.lean`, módulo `Notas` con y sin `import` (ejercicio 6.8), `lake new Saludo`, `lake new hola-mundo`.
- `lake build -v`: el compilador de C que usa lake es el `clang` de la toolchain.
- `lake +leanprover/lean4:v4.36.0 new MiProyecto math`: crea los archivos; `lean-toolchain` contiene `leanprover/lean4:v4.36.0` y `lakefile.toml` contiene `rev = "v4.36.0"` (confirmado lo que dice el encargo). La plantilla no tiene ejecutable ni `Main.lean`.
- `git ls-remote` sobre mathlib4: la etiqueta `v4.36.0` existe (fc4f59e); su `lean-toolchain` es `leanprover/lean4:v4.36.0`; su `lakefile.lean` tiene `fixedToolchain := true` y un `post_update` que lanza `cache get`. El `lean-toolchain` de `master` el 11-12-2026 es `leanprover/lean4:v4.37.0-rc2` (dato citado en la advertencia de 6.6).

**No ejecutado** (se describe sin mostrar salida):

- Instalación de elan en Linux/macOS/Windows. Las órdenes están copiadas del `README.md` del repositorio `leanprover/elan` (clonado; versión 4.5.0). Que el instalador deja `stable` por defecto sale del código fuente (`setup_mode.rs`).
- La descarga de una toolchain por `elan default` o por un `lean-toolchain` que nombre una versión no instalada: aquí la toolchain ya estaba y no hay acceso al servidor de descargas. El texto solo afirma que la descarga ocurre.
- VS Code, la extensión y el Infoview (sección 6.3, parte de 6.7 y ejercicio 6.9). Descritos a partir del manual y del `package.json` de `leanprover/vscode-lean4` (0.0.246) y de su tabla de abreviaturas. El capítulo lo dice expresamente y no cita textos de interfaz ni capturas.
- La resolución de dependencias de la plantilla `math`: aquí falla en la consulta a Reservoir (`reservoir.lean-lang.org`, bloqueado). No se ha visto la descarga de Mathlib, el `lake-manifest.json` resultante ni `lake exe cache get`. El capítulo lo avisa al principio de 6.6.
- `lake +leanprover-community/mathlib4:lean-toolchain new MiProyecto math`: exigiría instalar otra toolchain. Lo que se afirma de ella es lo que dice el encargo más el dato de `master`.

Ediciones de salidas reales: (a) en 6.2, la ruta de `elan show` dentro de un proyecto se ha sustituido por `/home/ana/MiProyecto/lean-toolchain` y el texto dice que la ruta será la del lector; (b) el árbol de archivos de 6.4 está dibujado a mano a partir de `find`; (c) del error de `lake build` fuera de un proyecto solo se cita la primera línea.

`-- VERIFICAR:`: ninguno. `sorry`: ninguno (ni en el capítulo ni en los ejercicios, como pedía el encargo de este capítulo; `Cap06_Ejercicios.lean` no tiene huecos, solo órdenes cuya respuesta hay que predecir). Nombres de biblioteca usados: `String.length` (vía `"…".length`), y los de la plantilla (`IO.println`); todos compilan.

## 3. Python y TypeScript

No hay bloques de Python ni de TypeScript, y por tanto no hay `cap06.py` ni `cap06.ts`. Las comparaciones son en prosa. Los dos datos concretos se comprobaron: `2 ** 64` da `18446744073709552000` en Node y `18446744073709551616` en Python 3.13; `7 // 2` es `3` en Python y `7 / 2` es `3.5` en JavaScript.

## 4. Elementos obligatorios

- Motivación: «en mi máquina funciona», antes de 6.1.
- Ejemplo trabajado completo: «cambiar el saludo» (6.4), con edición, construcción y ejecución; y el archivo con tres errores de 6.5.
- Advertencias de errores comunes: instalador con `stable` (6.2); usar exactamente la versión (6.2); no crear proyectos desde el menú (6.3); carpeta ya existente, ejecutable en minúsculas y lake fuera de un proyecto (6.4); tres mensajes frecuentes (6.5); la orden de la comunidad (6.6).
- Ejercicios: 9 (6.1–6.9), de ★ a ★★★, con solución en `F-soluciones-06.md`.

## 5. Analogías y resultados formales

Analogías, marcadas como tales: la tabla de equivalencias con pyenv/nvm/npm («analogías aproximadas, no definiciones»); `main` «como la función `main` de C o de Java»; `s!` frente a f-strings y plantillas; `#eval` como línea del intérprete; `#check` como lo que hacen mypy y tsc.

Afirmación con contenido formal: la respuesta de `#check` es un juicio de tipado $e : \tau$ (6.5). No hay teoremas. La caja «Para profundizar» sobre `1 + 1 = 2 : Prop` es un adelanto declarado y prescindible.

## 6. Pasaje más difícil

La lectura del mensaje `failed to synthesize instance of type class / HAdd String Nat ?m.1` (6.5): usa vocabulario del capítulo 11. Se da una traducción operativa («no existe manera de sumar un `String` con un `Nat`; los tipos implicados están en la segunda línea») que basta para arreglar el error. El segundo candidato es 6.6 (dos sitios donde se fija la versión); es comprensible sin fuentes externas, pero el lector no puede practicarlo hasta el capítulo 26.

## 7. Markdown

Comprobado con script: un solo `#`; sin saltos de nivel; todos los bloques cerrados y etiquetados (`lean`, `bash`, `text`, `toml`); sin HTML (los dos enlaces a URL externas están en forma `[texto](url)`). Enlaces relativos a archivos que aún no existen: `03-calculo-lambda.md`, `07-expresiones-y-funciones.md`, `12-efectos.md`, `E-unicode.md` (nombres de PLAN.md). Extensión: unas 7.200 palabras sin contar código.

Nota de formato: las cajas «Ejemplo» (6.4) y «Para profundizar» (6.5) tienen el primer párrafo en la cita y los bloques de código fuera de ella, para que el script de coincidencia literal los encuentre.

## 8. `#eval` y `main`

Todos los `#eval` y `#check` del texto llevan su salida como comentario, salvo dos casos deliberados: el primer `Pruebas.lean` (su salida se muestra en un bloque `text` justo debajo, antes de introducir la convención) y el archivo con errores. El programa con `main` es el de la plantilla; las órdenes para construirlo y ejecutarlo (`lake build`, `lake exe miproyecto`) están en 6.4 con su salida real.

## Desviaciones del plan y avisos para capítulos posteriores

- **Adelantos respecto al plan** (todos con explicación mínima, reflejados en REGISTRO.md): comentarios `--` y `/- -/`; módulo e `import` (el plan los pone en 7.8); operadores `+ * ^ / % ++` y `.length`; los nombres `Nat`, `String`, `Float`. El capítulo 7 puede darlos por vistos, pero debe explicarlos de verdad: aquí solo hay una frase por cada uno.
- **`def`, `:=`, `s!"…"`, `IO Unit`, `IO.println`** aparecen en la plantilla y se leen con una frase. No están registrados como sabidos.
- **`main` no se modifica** en el capítulo ni en los ejercicios (C6): el saludo se cambia editando `hello` en `Basic.lean`.
- **Sin `sorry`** (C2 intacta: llega en el 7).
- **Capítulo 7:** el lector tiene un `Pruebas.lean` en la raíz de `MiProyecto` y sabe ejecutar `lean Pruebas.lean`. Sabe que `7 / 2` es `3`, pero no por qué un literal es `Nat`; el texto promete que el 7 explica los tipos numéricos y cómo obtener `3.5`. No se ha mostrado la resta.
- **Capítulo 12:** el lector ha visto que `lake build` produce pasos `:c.o` y que la toolchain trae `clang` (base para «compila a nativo vía C»). `lake exe` construye antes de ejecutar.
- **Capítulo 26:** en este entorno, `lake new … math` y `lake update` fallan porque la dependencia se resuelve por Reservoir (`scope = "leanprover-community"`), que está bloqueado. Para compilar el capítulo 26 aquí habrá que cambiar en `codigo-mathlib/lakefile.toml` la dependencia a `git = "https://github.com/leanprover-community/mathlib4"` con `rev = "v4.36.0"`, y la caché (`lake exe cache get`) probablemente tampoco esté accesible. El capítulo 6 dice que la caché se lanza sola tras traer Mathlib «según la configuración de Mathlib»: es lectura del `lakefile.lean`, no ejecución; conviene confirmarlo en el 26.
- **Hallazgo:** el instalador de elan y la orden de la extensión de VS Code para crear proyectos usan `stable`, no la 4.36.0. El prefacio no lo menciona; no hace falta cambiarlo, pero el README o el prefacio podrían remitir a la advertencia de 6.2.
- **Hallazgo:** `lake new hola-mundo` llama `hola-mundo` al ejecutable y `HolaMundo` a la biblioteca (ejercicio 6.2). Si algún capítulo crea proyectos con guion, que lo tenga en cuenta.
- **Apéndice E:** las abreviaturas citadas (`\to`, `\r`, `\and`, `\or`, `\not`, `\forall`, `\exists`, `\a`, `\b`, `\g`) están comprobadas contra `abbreviations.json` de vscode-lean4 0.0.246.
- **Afirmaciones generales no comprobadas por ejecución:** que compilar Mathlib entera «lleva mucho tiempo» y que Lean publica una versión menor cada mes (esta última viene del encargo).
- No se ha tocado `Cap04.lean`, PLAN.md ni ningún otro capítulo. En `codigo/lakefile.toml` solo se han añadido tres entradas a `roots`. No queda ninguna copia de Mathlib ni proyecto de prueba dentro de `/home/user/libro-lean4/`.
