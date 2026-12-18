# Soluciones del capítulo 6

Soluciones de los ejercicios de [Instalación y entorno](06-instalacion-y-entorno.md). Las órdenes `#eval` y `#check` están en `codigo/Cap06_Soluciones.lean`. Las salidas de terminal que se muestran se obtuvieron con elan 4.5.0 y la toolchain `leanprover/lean4:v4.36.0` en Linux; en otra plataforma cambiarán las rutas y el nombre de la plataforma, y en cualquier máquina cambiarán los tiempos.

## Ejercicio 6.1

`elan --version`, `lean --version` y `lake --version` responden lo mismo en las dos carpetas, porque en ambas se acaba usando la toolchain 4.36.0: fuera del proyecto, porque es la toolchain por defecto; dentro, porque lo dice `lean-toolchain`.

La única línea que cambia es la primera de `elan show`. Fuera del proyecto:

```text
leanprover/lean4:v4.36.0 (default)
```

Dentro del proyecto, termina en `(overridden by '…/MiProyecto/lean-toolchain')`, con la ruta completa del archivo en lugar de los puntos suspensivos.

Esa es la manera de saberlo: `(default)` significa que ningún archivo `lean-toolchain` se ha aplicado y se ha usado la toolchain por defecto; `(overridden by '…')` nombra el archivo que ha decidido la versión.

Si tu toolchain por defecto fuera otra, por ejemplo porque no ejecutaste `elan default`, verías versiones distintas dentro y fuera del proyecto. Precisamente para eso existe el archivo.

## Ejercicio 6.2

`lake +leanprover/lean4:v4.36.0 new Saludo` crea la misma plantilla que `MiProyecto`, cambiando el nombre: `Main.lean`, `Saludo.lean`, `Saludo/Basic.lean`, `lakefile.toml`, `lean-toolchain`, `README.md`, `.gitignore` y `.github/workflows/lean_action_ci.yml`. Su `lakefile.toml` es:

```toml
name = "Saludo"
version = "0.1.0"
defaultTargets = ["saludo"]

[[lean_lib]]
name = "Saludo"

[[lean_exe]]
name = "saludo"
root = "Main"
```

El ejecutable se llama `saludo`:

```bash
cd Saludo
lake build
lake exe saludo
```

Tras las líneas de construcción, la última orden escribe:

```text
Hello, world!
```

Para `hola-mundo`, la plantilla trata el nombre de otro modo:

```toml
name = "hola-mundo"
version = "0.1.0"
defaultTargets = ["hola-mundo"]

[[lean_lib]]
name = "HolaMundo"

[[lean_exe]]
name = "hola-mundo"
root = "Main"
```

El ejecutable conserva el nombre con guion, `hola-mundo`, y se lanza con `lake exe hola-mundo`. La biblioteca, en cambio, recibe un nombre sin guion y con mayúsculas, `HolaMundo`, y sus archivos son `HolaMundo.lean` y `HolaMundo/Basic.lean`. Ese es el nombre que se escribe en las líneas `import`.

La conclusión práctica es la de la pista: el nombre del ejecutable no se adivina, se lee en la sección `[[lean_exe]]` de `lakefile.toml`.

## Ejercicio 6.3

```lean
#eval 2 + 3 * 4                        -- 14
#eval (2 + 3) * 4                      -- 20
#eval 17 / 5                           -- 3
#eval 17 % 5                           -- 2
#eval "ja" ++ "ja" ++ "ja"             -- "jajaja"
#eval ("ja" ++ "ja" ++ "ja").length    -- 6
```

El producto tiene precedencia sobre la suma. `17 / 5` es la división entera y `17 % 5`, el resto: $17 = 3 \cdot 5 + 2$. En la última línea los paréntesis son necesarios para que `.length` se aplique a la concatenación entera y no solo al último `"ja"`.

## Ejercicio 6.4

```lean
#check 42                  -- 42 : Nat
#check "42"                -- "42" : String
#check 42 + 1              -- 42 + 1 : Nat
#check "42" ++ "1"         -- "42" ++ "1" : String
#check "42".length + 1     -- "42".length + 1 : Nat
#check 3.14                -- 3.14 : Float
#check "3.14".length       -- "3.14".length : Nat
```

`#check` no calcula: responde `42 + 1 : Nat` y no `43 : Nat`. Las comillas lo cambian todo: `42` es un número y `"42"`, una cadena de dos caracteres. La longitud de una cadena es un `Nat`, y por eso se le puede sumar 1; da igual que la cadena contenga cifras o que parezca un número decimal.

## Ejercicio 6.5

Basta cambiar la cadena de `MiProyecto/Basic.lean`. Si te llamas Ana:

```lean
def hello := "Ana"
```

El primer `lake build` después del cambio:

```text
✔ [2/11] Built MiProyecto.Basic (184ms)
✔ [4/11] Built MiProyecto.Basic:c.o (45ms)
✔ [5/11] Built MiProyecto (192ms)
✔ [8/11] Built Main (190ms)
✔ [10/11] Built Main:c.o (56ms)
✔ [11/11] Built miproyecto:exe (201ms)
Build completed successfully (11 jobs).
```

El segundo:

```text
Build completed successfully (11 jobs).
```

Y `lake exe miproyecto` escribe `Hello, Ana!`.

lake recuerda con qué entradas construyó cada cosa. En el primer `lake build`, `Basic.lean` ha cambiado: hay que recompilar ese módulo y, detrás de él, los que lo importan (`MiProyecto`, y `Main` a través de `MiProyecto`), y volver a enlazar el ejecutable. En el segundo no ha cambiado nada y no hay nada que hacer. En un proyecto de tres archivos la diferencia es de un segundo; en uno de miles de archivos, es la diferencia entre esperar un instante y esperar una hora.

## Ejercicio 6.6

```lean
#eval "Lean" ++ 4
#eval "Lean".lenght
#eval (1 + 2
```

La respuesta de `lean Pruebas.lean`:

```text
Pruebas.lean:1:16: error(lean.synthInstanceFailed): failed to synthesize instance of type class
  OfNat String 4
numerals are polymorphic in Lean, but the numeral `4` cannot be used in a context where the expected type is
  String
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
Pruebas.lean:2:13: error(lean.invalidField): Invalid field `lenght`: The environment does not contain `String.lenght`, so it is not possible to project the field `lenght` from an expression
  "Lean"
of type `String`
Pruebas.lean:4:0: error: unexpected end of input; expected ')', ',' or ':'
```

1. **Línea 1, columna 16**, donde está el `4`. `++` concatena dos cadenas, así que a su derecha Lean espera un `String`. El mensaje lo dice casi con esas palabras: el numeral `4` no puede usarse donde el tipo esperado es `String`. Lean no convierte números en cadenas por su cuenta. Corrección: poner el 4 entre comillas.
2. **Línea 2, columna 13**, donde empieza `lenght`. Es una errata: las letras `h` y `t` están intercambiadas. El mensaje explica que no existe nada llamado `String.lenght`. De paso enseña algo: al escribir `"Lean".length`, Lean busca una función llamada `String.length`, porque `"Lean"` es un `String`. Corrección: `length`.
3. **Línea 4, columna 0**. El archivo solo tiene tres líneas: la posición señalada es el final del archivo. (Si tu archivo no termina con un salto de línea, verás `3:12`, que es el mismo sitio.) Falta el paréntesis de cierre, y Lean siguió leyendo en su busca hasta quedarse sin texto (`unexpected end of input`). Como en el ejemplo del capítulo, el error de sintaxis se detecta más allá del sitio donde hay que arreglarlo. Corrección: cerrar el paréntesis.

Las tres líneas corregidas:

```lean
#eval "Lean" ++ "4"    -- "Lean4"
#eval "Lean".length    -- 4
#eval (1 + 2)          -- 3
```

## Ejercicio 6.7

```lean
#eval 366 * 24 * 60 * 60            -- 31622400
#eval 2 ^ 64                        -- 18446744073709551616
#eval ("ab" ++ "cde").length        -- 5
#eval "ab".length + "cde".length    -- 5
#eval 7 / 2 * 2 + 7 % 2             -- 7
```

1. Un año bisiesto tiene 366 días, es decir, 31 622 400 segundos.
2. Lean y Python dan `18446744073709551616`, que es el valor exacto. JavaScript da `18446744073709552000`. El distinto es el de JavaScript, porque su tipo `number` es de coma flotante y no puede representar exactamente enteros tan grandes; el resultado está redondeado. Los naturales de Lean, como los enteros de Python, no tienen tamaño máximo.
3. `"ab" ++ "cde"` tiene longitud 5, que es 2 + 3. Un ejemplo no demuestra que la propiedad valga para todas las cadenas. Demostrarlo para todas es justo el tipo de cosa que aprenderás a hacer en la Parte V.
4. Es la propiedad que define la división entera: el dividendo es igual al cociente por el divisor más el resto, $7 = 3 \cdot 2 + 1$.

## Ejercicio 6.8

Tras crear `MiProyecto/Notas.lean` (paso 1), `lake build` no dice nada de `Notas` (paso 2):

```text
Build completed successfully (11 jobs).
```

Ningún módulo de la biblioteca ni del ejecutable importa `MiProyecto.Notas`, así que lake no tiene por qué compilarlo. Que el archivo esté dentro de la carpeta `MiProyecto/` no basta.

Después de añadir `import MiProyecto.Notas` a `MiProyecto.lean` (paso 3):

```text
ℹ [5/14] Built MiProyecto.Notas (195ms)
info: MiProyecto/Notas.lean:1:0: 42
info: MiProyecto/Notas.lean:2:0: "seis por siete" : String
✔ [7/14] Built MiProyecto.Notas:c.o (47ms)
✔ [8/14] Built MiProyecto (190ms)
✔ [10/14] Built MiProyecto:c.o (44ms)
✔ [11/14] Built Main (171ms)
✔ [14/14] Built miproyecto:exe (233ms)
Build completed successfully (14 jobs).
```

Ahora hay 14 pasos en vez de 11: los tres nuevos son los de `Notas`. Las respuestas de `#eval` y `#check` aparecen en la salida de la construcción, debajo del módulo que las produce, como mensajes `info:` con su archivo, línea y columna. El símbolo `ℹ` en lugar de `✔` indica que el módulo se ha construido bien pero ha dejado mensajes.

Paso 4: `lake build` construye los módulos a los que se llega siguiendo las líneas `import` desde los puntos de partida que declara `lakefile.toml`: el archivo raíz de la biblioteca y el archivo `root` del ejecutable. El comentario que la plantilla deja en `MiProyecto.lean` dice exactamente eso: «importa aquí los módulos que deban construirse como parte de la biblioteca».

Una consecuencia práctica: las órdenes `#eval` y `#check` son para experimentar. En los módulos de una biblioteca conviene borrarlas cuando ya han cumplido su papel, o cada construcción las repetirá en su salida.

## Ejercicio 6.9

Se teclea `-- \a \to \b \and \g`, y la extensión va sustituyendo cada abreviatura al completarla. Queda:

```text
-- α → β ∧ γ
```

Para `→`, la lista de abreviaturas de la extensión incluye `\to` y `\r`. La ventana emergente que aparece al dejar el ratón sobre el símbolo las muestra todas. Esta solución no se ha podido comprobar en VS Code; las abreviaturas están tomadas de la tabla que distribuye la propia extensión.
