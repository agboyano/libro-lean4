# Autoverificación — Capítulo 18 (La igualdad)

Archivo de trabajo; no forma parte del libro.

Archivos del capítulo: `18-igualdad.md`, `F-soluciones-18.md`, `codigo/Cap18.lean`, `codigo/Cap18_Ejercicios.lean`, `codigo/Cap18_Soluciones.lean`.

## 1. Orden de exposición

Elementos nuevos y la sección donde se explican:

| Elemento | Sección |
| --- | --- |
| `Eq`, `@Eq`, `Eq 2 3`; `2 + 2 = 5` como proposición sin habitantes | 18.1, «La igualdad es un tipo» |
| reglas (=I) y (=E); reflexividad; sustitución de iguales por iguales (Leibniz) | 18.1, «Qué debería contar como prueba» |
| `#print Eq`, `Eq.refl`, `MyEq`; parámetros e índice de `Eq`; tabla `Vec`/`MyEq` | 18.2, «La definición» |
| `rfl` como `Eq.refl` con argumento implícito (`#print rfl`) | 18.2, «`rfl`» |
| `rfl` = constructor + (Conv) | 18.2, «De `4 = 4` a `2 + 2 = 4`» |
| pasos δ, β, ι, η (funciones y estructuras), ζ, irrelevancia; igualdad definicional, $\equiv$, «convertibles» | 18.3, «Los cálculos, uno a uno» |
| igualdad proposicional frente a definicional; por qué dos nociones | 18.3, «Dos igualdades» |
| `rfl` no es `#eval` (`bits`, `Float`) | 18.3, advertencia |
| `match h with \| rfl => …`; `rfl` como patrón | 18.4, «La eliminación, con `match`» |
| `Eq.subst`, `motive` | 18.4, mismo apartado |
| argumento por nombre `(motive := …)` | 18.4, «El `motive` no siempre se deduce», en la frase que sigue al bloque donde aparece |
| `▸` (`\t`) | 18.4, «`▸`: que lo busque Lean» |
| `Vec.cast`, `abc`; la igualdad como eliminación de singleton; coste nulo | 18.4, «Cambiar el tipo de un dato» |
| `h.symm` | primer uso en 18.4 (`Vec.cast h.symm abc`), glosado en el párrafo siguiente; definido en 18.5 |
| `eq_symm`, `eq_trans`, `eq_congr`; `Eq.symm`, `Eq.trans`, `.trans`, `congrArg`, `congrFun` | 18.5 |
| prueba recursiva; `zero_add`, `succ_add`; `circular`; inducción como recursión | 18.6 |
| sentido de la igualdad en `▸` | 18.6, advertencia |
| `≠` (`\ne`), `Ne`, `@[reducible]` (glosado en un paréntesis) | 18.7, «Demostrar que dos cosas son distintas» |
| `AtZero`, `zero_ne_one`, `succ_ne_zero`; `nomatch` sobre igualdades; `pred`, `succ_inj`; `ne_symm` | 18.7, mismo apartado |
| `=` frente a `==`; `Coupon`; `NaN`; funciones sin `BEq` | 18.7, «`==` no es `=`» |
| `(a == b) = true`, `eq_of_beq`, `LawfulBEq` | 18.7, «El puente» |
| `calc`, `_` | 18.8, «Cadenas de igualdades» |
| `add_comm` | 18.8, «Ejemplo mayor» |
| `HEq`, `funext`, `propext` (nombrados) | 18.8, «Tres fronteras» |

Tomado del registro, sin volver a explicar: `=` y `rfl` mínimos, irrelevancia, kernel (15.4, 15.8); (Conv), `rfl` con variables, `Vec`, familias, parámetros e índices, `∀`, `@` (16.1–16.6); eliminación de singleton y restricción de eliminación (17.5, 17.6); `nomatch`, `trivial`, `¬` (14.5, 14.6); `#reduce` (14.9); `BEq`, `==`, `instance` (11.4); `(· + 1)` (7.5); definición por ecuaciones, patrones `0`/`n + 1`, `termination_by`, `bits` (9.1, 9.4); recursión ↔ inducción como intuición (9.6); β-reducción (3.3); `Float` IEEE 754 (7.7).

Dudas honestas:

- `h.symm` se usa en 18.4 una sección antes de presentarlo; se explica en un paréntesis en el párrafo inmediatamente posterior al bloque. Cumple el punto 1 de la regla, pero es una referencia hacia delante.
- El término «`NaN`» se glosa en la misma frase («no es un número»); el registro solo decía que `Float` es IEEE 754.
- `≤` y `↔` se mencionan en una frase de 18.8 como otras relaciones que `calc` admite, sin ejemplo. Comprobado aparte que compila, pero no hay código en el capítulo.
- En la salida de `#check @eq_of_beq` aparece `{inst : BEq α} [self : LawfulBEq α]`. Los argumentos de instancia con nombre están en el registro (11.3); `LawfulBEq` se explica en la frase siguiente.
- La palabra «meta» (goal) se ha evitado a propósito: es del capítulo 19. El texto dice «lo que hay que probar».
- La descripción de cómo decide `▸` qué reescribir (busca el lado derecho en el tipo esperado; solo prueba al revés si no aparece) es una inferencia a partir de seis ejecuciones, no una lectura del código del elaborador. Explica todos los casos probados, incluido el fallo de la advertencia de 18.6.
- La frase sobre `termination_by` («Lean las traduce a una forma interna que, por decisión de diseño, no despliega al comparar») describe el comportamiento observado (`bits 5 = 3 := rfl` falla); no he verificado el mecanismo exacto (irreducibilidad de las definiciones por recursión bien fundada).
- La frase «el problema de encontrar una función a partir de un resultado no tiene solución única» sobre el `motive`: la interpretación del mensaje (Lean probó `fun x => b + 1 = x`) se deduce del propio mensaje (`?m.22 = 5`).

## 2. Lean

Ejecutado con Lean 4.36.0 (`leanprover/lean4:v4.36.0`, elan 4.4.0, Lake 5.0.0), en Linux:

- `lake build` en `codigo/`: `Build completed successfully (88 jobs)`. Incluye `Cap18`, `Cap18_Ejercicios` y `Cap18_Soluciones`, añadidos a `roots` en `lakefile.toml`.
- `lake lean Cap18.lean`: sin errores ni avisos. Todas las salidas de `#check`, `#print`, `#reduce` y `#eval` del texto están copiadas de esta ejecución.
- `lake lean Cap18_Soluciones.lean`: sin errores ni avisos.
- `lake lean Cap18_Ejercicios.lean`: 35 avisos `declaration uses sorry`, ningún error.
- Los 11 mensajes de error del capítulo y el de la solución 18.7 se han obtenido ejecutando cada bloque en un `Pruebas.lean` aparte. En dos de ellos (advertencia de 18.6 y «Tres fronteras») el archivo de prueba llevaba delante la declaración de `Vec` y `zero_add`, de ahí la línea 10; en el de `bits`, su definición, de ahí la línea 5.
- Script propio de correspondencia texto–código: los 94 bloques `lean`/`text` de `18-igualdad.md` aparecen literalmente (descomentados o comentados) en `Cap18.lean` o `Cap18_Ejercicios.lean`, salvo dos bloques `text` que son cuentas a mano y no código (`(0 + n) + 1 = n + 1` y el despliegue de `zero_add 2`). Los 16 de `F-soluciones-18.md` aparecen todos en `Cap18_Soluciones.lean`.
- `-- VERIFICAR:`: ninguno. Nombres de biblioteca usados, todos comprobados con `#check` o `#print`: `Eq`, `Eq.refl`, `rfl`, `Eq.subst`, `Eq.symm`, `Eq.trans`, `congrArg`, `congrFun`, `Ne`, `eq_of_beq`, `LawfulBEq`, `Nat.zero_add`, `Nat.succ_add`, `Nat.add_comm`, `funext`, `propext`, `HEq`, `List.contains`, `true_ne_false` (citado en la solución 18.5).
- `sorry`: ninguno fuera de `Cap18_Ejercicios.lean`. Tácticas: ninguna (`grep` de `by` sin resultados).
- Axiomas (`#print axioms`, ejecutado; el capítulo no muestra la orden al lector ni llama «constructiva» a ninguna prueba): `zero_add`, `succ_add`, `add_comm`, `Dep.Vec.cast`, `zero_ne_one`, `succ_inj`, `subst_by_match`, `eq_symm` no dependen de ningún axioma. `example : 2 ≠ 3 := fun h => nomatch h` depende de `propext`; el mismo término para `true ≠ false`, de ninguno. El texto no afirma nada sobre los axiomas de esos dos ejemplos. La frase final de 18.8 se limita por eso a «los teoremas con nombre de este capítulo, de `eq_symm` a `add_comm`», que es lo comprobado; el `example` con `nomatch` queda fuera, y es buen material para la primera aparición de `#print axioms` (capítulo 21).

## 3. Python y TypeScript

El capítulo no tiene código Python ni TypeScript. Hay dos menciones en prosa, marcadas como analogía: `cast`/`as` (18.4) y `__eq__`/`is`/`float("nan")` (18.7). No se ha ejecutado nada en esos lenguajes; `float("nan") == float("nan")` es `False` por IEEE 754.

## 4. Elementos obligatorios

- Motivación: «Motivación: una palabra que llevamos tres capítulos usando a medias», con tres cuentas pendientes y la pregunta del capítulo.
- Ejemplo trabajado completo: `zero_add` con su ejecución a mano (18.6) y el «Ejemplo mayor» `add_comm` (18.8).
- Advertencias: «`rfl` no es `#eval`» (18.3) y «el sentido de la igualdad en `▸`» (18.6), ambas con mensaje real; además, el fallo de `Eq.subst` sin `motive` (18.4) y el de un paso de `calc` (18.8).
- Ejercicios: nueve (18.1–18.9), de ★ a ★★★, con solución en `F-soluciones-18.md` y en `Cap18_Soluciones.lean`.

## 5. Analogías y resultados formales

Resultados formales (definiciones, proposiciones demostradas en Lean o reglas del sistema): la definición de `Eq`; las reglas (=I), (=E); la lista de pasos de la igualdad definicional; que la definicional implica la proposicional; `subst_by_match`, `eq_symm`, `eq_trans`, `eq_congr`, `zero_add`, `succ_add`, `add_comm`, `zero_ne_one`, `succ_ne_zero`, `succ_inj`, `ne_symm`; la eliminación de `Eq` hacia `Type`; «la demostración por inducción *es* esa función» (afirmado como identidad, no como analogía, y así es en Lean).

Analogías, marcadas como tales en el texto: «una igualdad es un permiso de conversión», con `cast`/`as` (caja «Intuición», termina con «La comparación es una analogía»); `==` de Python (caja «Intuición», termina con «Es una analogía»).

Afirmaciones enunciadas sin demostrar: que no hay programa que compare dos funciones arbitrarias; que `funext` no se deduce de `Eq.refl` y la sustitución; que la comprobación de igualdad definicional debe terminar. Están dichas en prosa, sin etiqueta de teorema.

Sin marcar y discutible: la tabla lógica/programa de 18.5 presenta las operaciones como «conversiones»; es la lectura de Curry–Howard habitual, y no lleva etiqueta de analogía.

## 6. Pasaje más difícil

El apartado «La eliminación, con `match`» de 18.4: que dentro de la alternativa `rfl` Lean identifique `b` con `a` es la idea menos intuitiva del capítulo. Se apoya en el precedente de `Vec.head` (16.1), que el lector ya tiene, y se da antes de `Eq.subst` para que este último sea solo un nombre. Creo que es comprensible sin fuentes externas, pero es el punto donde un revisor debería fijarse. El segundo candidato es la lectura de la alternativa recursiva de `zero_add`, que depende de seguir qué tipo se espera en cada rama; lleva la cuenta escrita paso a paso.

## 7. Markdown

Comprobado por script: un solo `#` de título (los demás `#` iniciales son órdenes `#check`/`#eval` dentro de bloques); secciones `## 18.N`, subsecciones `###`, sin saltos; ningún HTML; todos los bloques cerrados y con etiqueta (`lean` o `text`). Hay bloques de código dentro de cajas de cita (las dos advertencias), como en los capítulos 14, 16 y 17. Los enlaces a capítulos escritos existen; los de los capítulos 20, 21, 22 y 25 apuntan a archivos que aún no existen (nombres de PLAN.md).

Longitud: unas 8.400 palabras sin contar los bloques de código (11.900 con ellos), ejercicios incluidos. Supera ligeramente el máximo orientativo de 8.000.

## 8. `#eval` y `main`

No aplica (Parte III). Aun así, cada `#eval`, `#check` y `#reduce` del texto muestra su salida, en comentario o en un bloque `text`.

## Desviaciones del plan y avisos para capítulos posteriores

- **18.1 no lleva `#print`**: la sección plantea las dos reglas en notación de fracción antes de mostrar `Eq`. El plan no lo impedía.
- **ζ añadida** a la lista «β, δ, ι, η» del plan, y la irrelevancia de pruebas se cuenta entre los pasos.
- **La eliminación se presenta primero con `match … | rfl`**, y `Eq.subst` después, como su versión empaquetada; el plan solo nombraba `Eq.subst` y `▸`. Se hace así por coherencia con los capítulos 14 y 17 (cada inductivo se elimina con `match`).
- **Argumento por nombre `(motive := …)`**: sintaxis nueva, no prevista en el plan; fila añadida al registro.
- **`calc` (18.8) contiene el ejemplo mayor `add_comm`** y un apartado final «Tres fronteras» con `HEq`, `funext` y `propext`.
- **`Vec.append` con conversiones** queda como ejercicio 18.8 (salda el ejercicio 16.8); **`LeibnizEq ↔ Eq`** como ejercicio 18.9 (salda el 16.9).
- **Nombres**: `true_ne_false` existe en la raíz del núcleo, así que el ejercicio 18.5 usa `true_not_false`. `zero_add`, `succ_add`, `add_comm`, `add_assoc`, `eq_symm` no existen en la raíz (sí con prefijo `Nat.`), y el capítulo los declara ahí.
- **Otros archivos tocados**: `REGISTRO.md` (7 filas planificadas del 18 sustituidas por 15 `escrito`), `codigo/lakefile.toml` (tres módulos en `roots`), `README.md` (línea de estado: decía «capítulos 1–16» y el 17 ya estaba escrito; ahora «1–18»), `revision/PROCEDIMIENTO.md` (una viñeta de convenciones). No se ha tocado PLAN.md ni ningún capítulo.
- **Problema detectado en otro archivo, sin corregir**: `revision/PROCEDIMIENTO.md` cita un directorio temporal de una sesión anterior (`/tmp/claude-0/…`) que ya no existe; lo he anotado en la viñeta nueva.

### Hallazgos de v4.36.0

- `#print Eq` muestra `number of parameters: 2` y el constructor como `Eq.refl : ∀ {α : Sort u_1} (a : α), a = a`.
- `#print rfl` muestra `def rfl.{u} : ∀ {α : Sort u} {a : α}, a = a := fun {α} {a} => Eq.refl a`.
- `Eq.subst` tiene `motive : α → Prop`: no sirve para datos (`Type mismatch … of sort Prop`). `▸` sí.
- `Eq.subst h ha` sin `motive` falla con `Application type mismatch` (dos errores) cuando el enunciado es concreto; funciona si el predicado es una variable `p`.
- `h ▸ e`, con `h : a = b`: busca `b` en el tipo esperado y lo cambia por `a`; solo prueba con `h.symm` si `b` no aparece. `zero_add n ▸ v` hacia `Vec α (0 + n)` falla (`Vec α (0 + (0 + n))`); con `_` en lugar de `n` a veces pasa. En el texto y las soluciones se usa `Vec.cast` o `.symm` explícito.
- `| n + 1 => (zero_add n) ▸ rfl` no demuestra `0 + (n + 1) = n + 1` (reescribe demasiado); `congrArg (· + 1)` sí.
- `theorem … : n + 1 = m + 1 → n = m | rfl => rfl` falla; `congrArg pred h` funciona.
- `example : Vec.cast (add_comm 1 2) abc = abc := rfl` se acepta (la conversión se reduce entre índices cerrados); no se muestra en el texto.
- `#print` de un teorema hecho con `calc` muestra `trans h1 h2` (clase `Trans`), no `Eq.trans`. El texto dice «equivale a», no «se traduce en».
- `calc` acepta `≤` y `↔` y la mezcla `≤`/`=` sin más (comprobado aparte).
- `example : bits 5 = 3 := rfl` falla (definición con `termination_by`); `(0.1 + 0.2 : Float) = 0.3 := rfl` falla; `(0.0 / 0.0 : Float) = 0.0 / 0.0 := rfl` se acepta; `#eval (0.1 + 0.2 : Float) == 0.3` da `false`.
- `example : (2 = 3) = False := rfl` falla (haría falta `propext`).
- `(n == n) = true` no sale por `fun _ => rfl`; sí por recursión, con la alternativa `| n + 1 => beq_refl n`.
- `#reduce fun n : Nat => 2 + n` y `#reduce fun xs => xs ++ [1, 2]` muestran `Nat.rec`/`List.rec` con estructuras auxiliares: ilegibles. El texto solo usa los dos casos que quedan limpios.
- Existen `eq_of_beq`, `beq_iff_eq`, `beq_self_eq_true`, `Nat.beq_refl`, `Nat.eq_of_beq_eq_true`, `of_decide_eq_true`, `Ne.symm`, `Nat.succ.inj`, `Nat.succ_ne_zero`, `Nat.add_succ`, `Nat.add_assoc`. La notación `≍` existe para `HEq`. No existe `ne_of_gt` en la raíz.

### Para el capítulo 19

- Pares término/táctica preparados: `rfl` (término) frente a `rfl` (táctica, cap. 21); `match h with | rfl => …` frente a `cases h`/`subst`; `fun h => nomatch h` frente a `intro h; cases h`/`contradiction`; `h ▸ e` frente a `rw` (cap. 20).
- El lector no ha leído la palabra «meta». 18.4 dice «lo que había que probar pasa a ser `p a`»: es el concepto, sin el nombre.
- Teoremas que pueden rehacerse con tácticas: `subst_by_match`, `eq_symm`, `eq_trans`, `eq_congr`, `zero_ne_one`, `ne_symm`, `succ_inj`.

### Para el capítulo 20

- `calc` está presentado en modo término: sintaxis, `_`, alineación, mensaje de error de un paso mal justificado. Falta: pasos justificados con `by`, relaciones distintas de `=` (solo mencionadas), `Trans`.
- `rw` puede presentarse como «`▸` con mejor puntería»: el lector ha visto el fallo de `▸` cuando un lado contiene al otro, y sabe escribir el `motive` a mano. El error `motive is not type correct` no ha aparecido.
- `Nat.zero_add`, `Nat.succ_add` y `Nat.add_comm` están mostrados con `#check`, «con los nombres que usarás desde el capítulo 20».
- `add_comm` (18.8) y los ejercicios `add_assoc`, `add_left_comm`, `length_append` son buen material para rehacer con `rw`.

### Para el capítulo 21

- Promesas: «el mecanismo completo, con el camino de vuelta, es la decidibilidad» (18.7, al hablar de `(a == b) = true` y `eq_of_beq`); `LawfulBEq` está nombrado como «clase que certifica que el `==` de `α` coincide con `=`».
- `rfl` como táctica: el lector conoce ya la lista de pasos definicionales y los dos fallos de «`rfl` no es `#eval`». `decide` resolvería `bits 5 = 3` o no: comprobarlo antes de prometerlo.
- `example : 2 ≠ 3 := fun h => nomatch h` depende de `propext` (ver punto 2): buen ejemplo para la primera aparición de `#print axioms`, junto a la versión con `AtZero`, que no depende de nada.

### Para el capítulo 22

- 18.6 promete: «El capítulo 22 parte de este ejemplo. Allí veremos el principio general del que sale esta forma de definir, y la manera cómoda de escribirlo». El vocabulario «caso base», «paso inductivo», «hipótesis de inducción = llamada recursiva» está fijado en la caja «Prueba recursiva».
- Pruebas recursivas disponibles en el texto: `zero_add`, `succ_add`, `add_comm`. En ejercicios (no darlas por sabidas): `one_add`, `zero_mul`, `append_nil`, `map_id`, `add_assoc`, `length_append`, `beq_refl`.
- No se ha nombrado `Eq.rec` ni `Nat.rec`. 18.4 dice que `▸` se traduce «a la función de eliminación de `Eq`», sin nombre.

### Para el capítulo 24

- La solución 18.8 deja dicho que las conversiones (`Vec.cast`) estorban al razonar sobre una función y que conviene elegir firmas que coincidan por definición. Es un argumento a favor de la verificación extrínseca en algunos casos.

### Para el capítulo 25

- `funext` y `propext` están mostrados con `#check` y descritos en una frase cada uno: «`funext` … es un teorema, pero … descansa sobre uno de los axiomas del sistema» (comprobado: `Quot.sound`); «`propext` … es un axioma». Ejemplos pendientes que los necesitan: `(fun n => 0 + n) = (fun n => n)` (falla por `rfl` en 18.3; sale con `funext Nat.zero_add`, comprobado) y `(2 = 3) = False`.
- `HEq` solo está nombrado, con el mensaje de error de `v = w` entre vectores de tipos distintos.
