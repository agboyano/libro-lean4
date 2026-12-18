Archivo de trabajo; no forma parte del libro.

# Revisión independiente — Capítulo 8 (`08-datos.md`, `F-soluciones-08.md`)

Entorno: Lean 4.36.0 (`lake lean` dentro de `codigo/`), mypy `--strict`, pyright, `tsc --strict --noEmit --target es2022`. Las referencias de línea son de `08-datos.md` salvo que se indique `F-soluciones-08.md`.

Resumen: 8 hallazgos (0 graves, 2 medios, 6 leves). El capítulo está en buen estado: todas las salidas y todos los mensajes de error impresos coinciden con lo que Lean, mypy y tsc escriben, y todas las remisiones a otras secciones contienen lo que se dice.

## Regla de exposición

Comprobado: las 19 filas que `REGISTRO.md` atribuye al capítulo 8 (líneas 175–193) se explican en la sección indicada. He buscado en el capítulo y en las soluciones usos de «instancia», polimorfismo o parámetros de tipo, `Option`, `List`, `Prop`, `Empty`, `False`, tácticas y recursión: no aparecen fuera de los adelantos señalados. Los nombres de biblioteca usados (`Float.sqrt`, `Nat.succ`, `%`, `/`, `^`, `!=`, `||`, `s!"…"`, adscripción `(e : T)`) están en el registro del capítulo 7 o en los prerrequisitos del 6.

Adelantos deliberados y señalados en el texto, que considero aceptables:

- `deriving Repr` en el primer bloque (l. 74), con una frase de explicación en l. 77 y remisión a 8.6.
- `Nat.succ` en el mensaje de `Missing cases` (l. 715), con remisión a 8.5.
- `MyList.length`, recursiva (l. 884–892), bajo el título «Un adelanto» y con remisión al capítulo 9. La recursión es, además, conocimiento asumido.
- «kernel» (l. 949–952), solo en «Para profundizar», con remisión al capítulo 15.
- `deriving instance` (l. 999): «lee `deriving instance` como una sola palabra; qué es una `instance` se explica en el capítulo 11».
- «clases de tipos» (l. 1046) y las promesas sobre los capítulos 9, 10, 14 y las Partes III y V.

### E1. `true` y `false` como patrones sin punto, sin explicar por qué no son variables — media

- Líneas 375–381: «`true` y `false` son los nombres cortos de `Bool.true` y `Bool.false`» y el bloque `match b with | true => false | false => true`.
- Choca con dos cosas que el propio capítulo dice. La l. 321 afirma de los constructores: «El nombre corto no existe por sí solo». Y la advertencia de las l. 661–679 enseña que «un constructor sin punto es una variable» y manda: «Escribe siempre los constructores con su punto». Un lector que aplique esa regla a `negate` concluye que `| true => false` es una variable que coincide con todo. El capítulo no dice por qué `true` y `false` son la excepción, ni fuera de `match` ni dentro.
- La causa es que la biblioteca los exporta al espacio de nombres raíz: `export Bool (false true)` en `Init/Prelude.lean` de la toolchain v4.36.0 (comprobado leyendo el archivo). `export` no está en el registro, así que basta decirlo sin nombrarlo.
- Propuesta, al final de la advertencia de 8.4 (o tras el bloque de `negate`): «`true` y `false` son una excepción: la biblioteca los pone a disposición de todos los archivos con su nombre corto, y por eso en `negate` son constructores y no variables. Con tus propios tipos no ocurre.»
- Comprobado por ejecución: `negate` compila sin el aviso `Local variable … resembles constructor`, y `pointsNorth` (l. 664) sí lo recibe.

### E2. `x✝` aparece en un mensaje y no se explica — leve

- Líneas 672–675 (y `F-soluciones-08.md`, l. 81–83): «`Redundant alternative: Any expression matching` / `x✝` / `will match one of the preceding alternatives`».
- En el mensaje paralelo de la l. 655 ese lugar lo ocupa `north`, que el lector reconoce. Aquí sale un nombre con una cruz que no está en el texto ni en los capítulos 6–7 (no hay ninguna aparición de `✝` en ellos). El párrafo siguiente no lo comenta.
- Propuesta, tras el bloque: «`x✝` es el nombre que Lean inventa para un valor al que no le hemos dado ninguno; aquí, el del comodín de la segunda alternativa.»
- El mensaje en sí está comprobado por ejecución y es literal.

### E3. «tipo unitario» frente a «tipo unit» — leve

- Línea 1105: «se obtienen el producto, la suma, el tipo unitario y el vacío».
- Las secciones 3.5 (l. 503 de `03-calculo-lambda.md`: «El tipo *unit* (unit type)») y 7.7 («Es el tipo unit del capítulo 3») y el registro (fila «unit $\mathbf{1}$») lo llaman «unit». «Unitario» no se ha usado antes.
- Propuesta: «el tipo unit y el vacío».
- Comprobado contra el registro y los capítulos 3 y 7.

## Afirmaciones técnicas dudosas

Comprobado: todas las remisiones del capítulo. Sección 7.4 (`where`), 7.1 y 7.8 (notación de punto y `def T.f`), 7.6 (razonamiento ecuacional), 7.7 (`Unit`, `Nat` → `Int`), 7.8 (`open`); el `Unknown identifier` del capítulo 6 (6.5); el mensaje `could not synthesize a Repr or ToString instance` del capítulo 7 (l. 99 y 328, sobre funciones); capítulo 3: par y proyecciones, inyecciones y `case`, su regla de reducción, `Left`/`Right`/`Either` con `tag`, la tabla «Construir / Usar» con las filas ×, +, 𝟏 y 𝟎, y la advertencia de 3.6 sobre tipos recursivos; capítulo 4: unión discriminada (4.5), exhaustividad con `assert_never` en Python y `absurd` en TypeScript; capítulo 2: `swap`, `or_swap`, `absurd`; ejercicio 1.1 (cuatro habitantes de `Callable[[bool], bool]`). Todas contienen lo que se afirma. Las Partes citadas (III para el capítulo 14, V para la inducción) coinciden con `PLAN.md`.

También comprobado por ejecución: dentro de `def Direction.f` un `north` sin punto es el constructor (no hay error ni aviso); `Card` no puede derivar `BEq` si `Suit` no lo tiene (`failed to synthesize … BEq Suit`); un `deriving Repr` sobre un tipo que contiene `Celsius` sin `Repr` falla, mientras `#eval` de un `Celsius` funciona; `#check { x := 1.0, y := 2.0 }` falla por falta de tipo esperado (`invalid {...} notation, expected type is not known`); el mensaje de `Missing cases` con un argumento `String` empieza por `(word (String.ofByteArray …`; mypy da `Property "x" defined in "Point" is read-only` y `Missing return statement`; tsc da TS2366 con el texto citado, TS2339 para `s.radius` fuera de un `case` y TS2540 para la asignación a un campo `readonly`.

### T1. La solución 8.3 dice que `n % 4` evita el comodín, y no es así — media

- `F-soluciones-08.md`, l. 96: «No hay arreglo sin decidir qué dirección corresponde a los demás números: hace falta un comodín, o una operación como `n % 4` antes del `match`.»
- La frase presenta `n % 4` como alternativa al comodín. Lean no sabe que `n % 4` es menor que 4: `match n % 4 with | 0 => .north | 1 => .east | 2 => .south | 3 => .west` se rechaza con

  ```text
  error: Missing cases:
  (Nat.succ (Nat.succ (Nat.succ (Nat.succ _))))
  ```

  El comodín sigue haciendo falta. El lector que pruebe la sugerencia se encuentra el mismo error que quería arreglar.
- Propuesta: «No hay arreglo sin decidir qué dirección corresponde a los demás números: hace falta un comodín. Aunque se examine `n % 4`, que solo vale 0, 1, 2 o 3, Lean no lo sabe y sigue pidiendo el caso `_`; lo que cambia es que esa alternativa no se alcanza nunca.»
- Comprobado por ejecución (Lean 4.36.0).

### T2. «Python y TypeScript aceptan cualquier tipo definido en función de sí mismo» — leve

- Línea 939: «El capítulo 3 advertía de que Python y TypeScript aceptan cualquier tipo definido en función de sí mismo, incluidos los que permiten escribir la autoaplicación».
- La advertencia de 3.6 dice algo más débil: «Los dos lenguajes admiten tipos definidos en función de sí mismos, como `type SelfFn<B> = …`». «Cualquier» es falso: `type U = U | number` da en tsc `TS2456: Type alias 'U' circularly references itself`, y en Python `type U = U | int` da en mypy `Invalid recursive alias: a union item of itself` y en pyright `Type alias "U" cannot use itself in its definition`.
- Propuesta: «El capítulo 3 advertía de que Python y TypeScript aceptan tipos definidos en función de sí mismos que permiten escribir la autoaplicación y, con ella, un programa que no termina. Lean es más estricto.»
- Comprobado por ejecución (tsc, mypy, pyright) y contra el texto de 3.6.

### T3. Lo que se dice de los valores de una enumeración, en Python y en Lean — leve

- Línea 431: «en Python y en TypeScript los valores de la enumeración *son* otra cosa por debajo, números o cadenas, y esa representación se puede ver. […] En Lean, `Direction.north` no es un número ni un texto. Lo único que se puede hacer con él es compararlo con los constructores en un `match`.»
- Dos imprecisiones. (a) En Python, con `Enum` y `auto()`, `Direction.NORTH` no *es* un número: es un objeto de la clase `Direction` que *lleva* un valor, `Direction.NORTH.value == 1`; `Direction.NORTH == 1` es falso (solo `IntEnum` se comporta como dice la frase). La frase es exacta para la unión de literales de TypeScript. (b) En Lean 4.36.0 la declaración genera también `Direction.ctorIdx : Direction → Nat`, y `#eval Direction.north.ctorIdx` da `0`; además la sección 8.6 enseña a comparar con `==` sin `match`. «Lo único» es más fuerte de lo cierto. La misma objeción, menor, vale para la l. 958: «Un tipo recién declarado no trae consigo ninguna operación, aparte de sus constructores y […] proyecciones».
- Propuesta: «en TypeScript los valores de la enumeración *son* cadenas, con su `length` y sus métodos, y en Python cada miembro lleva asociado un valor, `Direction.NORTH.value`, que aquí es un número. En Lean, `Direction.north` no es un número ni un texto: es un constructor, y la manera de usarlo es compararlo con los constructores en un `match`.»
- Comprobado por ejecución la parte de Lean (`#check @Direction.ctorIdx`, `#eval`). La parte de Python es el comportamiento documentado de `enum.Enum`; no la he ejecutado.

### T4. `⟨…⟩` solo sirve para tipos con un único constructor, y no se dice — leve

- Línea 125: «`⟨1.0, 1.0⟩` significa "aplica a estos argumentos el constructor del tipo que se espera aquí"».
- La descripción no pone condiciones, y tres secciones después hay tipos con varios constructores. `(⟨1.0⟩ : Shape)` da `Invalid ⟨...⟩ notation: The expected type Shape has more than one constructor`. La l. 719 lo roza («Como una estructura tiene un constructor…») sin enunciarlo.
- Propuesta, en 8.3 tras presentar `Shape`, o en la l. 719: «El constructor anónimo solo vale para tipos con un único constructor, como las estructuras: con `Shape` Lean no sabría cuál de los tres aplicar, y lo rechaza.»
- Comprobado por ejecución.

### T5. «El literal `2` es una manera cómoda de escribir `Nat.succ (Nat.succ Nat.zero)`» — leve

- Línea 909.
- La sección 7.7 enseñó que el literal `2` toma el tipo que espere el contexto (puede ser un `Float` o un `Int`), y el párrafo siguiente (l. 911) dice que los naturales se guardan en binario. Lo cierto es que, como `Nat`, `2` y `Nat.succ (Nat.succ Nat.zero)` son el mismo valor; el literal no es una abreviatura sintáctica de esa expresión.
- Propuesta: «El natural `2` es el mismo valor que `Nat.succ (Nat.succ Nat.zero)`, como muestra el `#eval`.»
- Comprobado por ejecución: `#eval (2 : Nat) == Nat.succ (Nat.succ Nat.zero)` da `true`, y un `match (2 : Nat) with | Nat.succ (Nat.succ Nat.zero) => …` elige esa alternativa.

## Código sospechoso

Sin hallazgos. Lo comprobado:

- `lake lean Cap08.lean` y `lake lean Cap08_Soluciones.lean`: sin errores ni avisos; he cotejado una a una las salidas de `#eval`, `#check` y `#print` impresas en el capítulo y en las soluciones con la salida real (incluidos los `#print` de `Point`, `Bool`, `Nat` e `Impossible`). `lake lean Cap08_Ejercicios.lean`: solo avisos de `sorry`.
- Con un script: todas las líneas de los bloques `lean`, `python` y `typescript` de `08-datos.md` y `F-soluciones-08.md` aparecen en los archivos de `codigo/` (tal cual o comentadas).
- Los diez mensajes de error en bloque del capítulo, los citados en línea y los cuatro de la solución 8.3, reproducidos en un archivo nuevo: texto, línea y columna coinciden (`Fields missing`, `Invalid ⟨...⟩ notation`, `Type mismatch`, `Unknown identifier`, `Invalid field`, los dos `Missing cases` de `Direction`, el de `rectangle (Float.ofModel …`, los dos `Redundant alternative`, el aviso `Local variable 'north' resembles constructor`, `(Nat.succ (Nat.succ (Nat.succ _)))`, `non positive occurrence`, `could not synthesize a Repr or ToString instance`, `BEq Celsius` con su `Hint`). En la solución 8.3 los casos salen con prefijo (`Direction.east`) porque `first` no está en el espacio de nombres `Direction`: es coherente con lo que explica la l. 679.
- `mypy --strict` y pyright sobre `cap08.py` y `cap08_ejercicios.py`: sin errores; `tsc` sobre `cap08.ts`: sin errores; las salidas de `python3 cap08.py` coinciden con las anotadas.
- Los enunciados de los ejercicios 8.1–8.8 y sus soluciones: cada solución responde a lo que se pide y da las salidas del enunciado. El único defecto de las soluciones es T1.

## Otros

- Línea 1315 (pista del ejercicio 8.8): «Recuerda de la sección 7.7 que un `Nat` se convierte en `Int` sin más que usarlo donde se espera un `Int`». La sección 7.7 solo lo mostró con una adscripción, `(count : Int)`, y su advertencia insiste en que «los literales se adaptan; las variables no». En la solución, `r.y + steps` suma un `Int` y una variable `Nat` sin adscripción. Compila (comprobado), pero es un uso que 7.7 no enseñó. Bastaría añadir a la pista: «también en una suma como `r.y + steps`». Leve.
- Línea 90: «Lean exige todos los campos» es cierto para las estructuras del capítulo; deja de serlo con valores por omisión (`x : Nat := 0`, comprobado), que el libro no ha presentado. No pide cambio ahora; conviene recordarlo si un capítulo posterior los introduce.
