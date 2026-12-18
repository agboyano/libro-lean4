Archivo de trabajo; no forma parte del libro.

# Revisión del capítulo 16 (Tipos función dependientes y `∀`) y de F-soluciones-16

Revisor independiente. Lean v4.36.0. Comprobado por ejecución, en un archivo temporal `codigo/RevTmp16.lean` (ya borrado):

- `Cap16.lean`, `Cap16_Ejercicios.lean` y `Cap16_Soluciones.lean` compilan. Las salidas de todos los `#check`, `#print` y `#eval` coinciden carácter por carácter con lo que imprimen el capítulo y las soluciones.
- Reproduje en un `Pruebas.lean` simulado cada mensaje de error o aviso citado, con el prefijo que el texto describe: la declaración de `Vec` más una línea en blanco; `Vec` + `head`; `Vec` + `toList` + `replicate` + `fill`; las 33 líneas de definiciones de `Cap16_Soluciones.lean`. Coinciden el texto, la línea y la columna de todos: 5:46, 8:6, 1:38, 1:43, 5:62, 16:6 (con el segundo mensaje sobre `Vec.fill`, como dice el texto), 34:31, 34:52, 35:2 y 36:2.
- Ejercicio 16.6: lo comprobé uno por uno. `fun _ => rfl` cierra exactamente los cinco que dicen las soluciones; `b || false`, `!(!b)` y `b && true` fallan con `rfl`, y `1 + n`, `0 * n` y `xs ++ []` fallan.
- `#print axioms`: todos los teoremas del capítulo y de las soluciones dan `does not depend on any axioms`. Algunas definiciones con patrones dependientes dependen de `propext` (véase «Otros»).
- El capítulo no reclama en ningún sitio que algo sea constructivo o clásico, de modo que no hay afirmaciones de ese tipo que contrastar.

## Afirmaciones técnicas dudosas

### T1. Cabecera de `#print Or` frente a la definición de parámetro e índice (media; comprobado por ejecución)

- **Línea 93:** «Detrás de los parámetros hay dos puntos y un tipo, `Nat → Type`. […] Ya habías leído una cabecera así en la respuesta de `#print Or`.»
- **Línea 104:** «Lo que va antes de los dos puntos de la cabecera son los *parámetros* […] Lo que va después es el *índice*».

**Problema.**
- `#print Or` responde `inductive Or : Prop → Prop → Prop` y `number of parameters: 2`, y la sección 14.4 (línea 341 de `14-conectivas-en-lean.md`) dijo expresamente: «`Or` es un tipo inductivo con dos parámetros».
- Si el lector aplica la regla de la línea 104 a la cabecera que el texto le remite, concluirá que `Or` tiene dos índices. Eso contradice al capítulo 14 y a Lean.
- `#print` siempre escribe todos los argumentos detrás de los dos puntos. `#print Vec` da `inductive Vec : Type → Nat → Type` con `number of parameters: 1`.
- Además, Lean convierte en parámetro un argumento posterior a los dos puntos si es fijo en todos los constructores. Lo comprobé: `inductive Vec2 : Type → Nat → Type` con `α` fijo da `number of parameters: 1`.

**Corrección propuesta.** Sustituir la frase de la línea 93 por:

> «La respuesta de `#print Or` también tenía algo detrás de los dos puntos, `Prop → Prop → Prop`, pero `#print` escribe ahí todos los argumentos, y la línea `number of parameters: 2` avisa de que en `Or` los dos son parámetros. Si pides `#print Vec`, verás `inductive Vec : Type → Nat → Type` y `number of parameters: 1`: el `Nat` es el índice.»

En el «Nuevo concepto» (línea 104), añadir «en la declaración que escribimos» tras «Lo que va después».

### T2. Cuándo muestra Lean `∀` y cuándo una flecha (leve; comprobado por ejecución)

- **Línea 315:** «Lean elige cómo mostrar un tipo función según el universo en que vive: con `∀` si es una proposición, y con flecha si es un tipo de datos.»

**Problema.** La regla está dicha con más fuerza de la que tiene:
- Una implicación entre proposiciones es un tipo función que es una proposición, y Lean la muestra con `→`. El propio capítulo lo enseña: `A ∧ B → B ∧ A` (línea 645), `p x → q a` (línea 375).
- Si el dominio es un dato y el resultado una proposición, Lean usa `∀` aunque no haya dependencia y conserva el nombre. Ejecutado:
  - `#check (n : Nat) → False` da `∀ (n : Nat), False`;
  - `#check ∀ (n : Nat), Vec Nat n → n = n` da `∀ (n : Nat) (a : Vec Nat n), n = n`.
- Esto matiza también la línea 249 («Lean borra el nombre, porque nadie lo usa»), que solo vale para los tipos de datos.

**Corrección propuesta.**

> «Cuando el resultado es una proposición, Lean muestra con `∀` las flechas cuyo argumento es un dato o lleva nombre, y deja `→` para la implicación entre proposiciones. Cuando el resultado es un dato, usa `(x : α) →` si el nombre se usa y `α →` si no.»

### T3. «Los argumentos implícitos son siempre de los que llevan nombre» (leve; comprobado por ejecución)

- **Línea 588:** «Lean solo puede deducir un argumento si otra parte de la firma lo menciona: por eso los argumentos implícitos son siempre de los que llevan nombre.»

**Problema.** Lean acepta un implícito que nada menciona: `def g {n : Nat} : Bool := true` compila, con un simple aviso del linter (`Variable name n is not explicitly referenced`). Después `#eval g` da `don't know how to synthesize implicit argument n`. Que un implícito siempre lleve nombre es una cuestión de notación: `#check @g` da `{n : Nat} → Bool`. No es una consecuencia de la deducción.

**Corrección propuesta.**

> «Lean solo puede deducir un argumento implícito si otra parte de la firma lo menciona. Un implícito que nada menciona se acepta, pero no hay manera de usar la función sin escribirlo con `@` o `(n := …)`. Por eso, en la práctica, los implícitos son de los que llevan nombre.»

### T4. La costumbre de la sección 14.1, citada con otras palabras (leve; comprobado contra el texto)

- **Línea 674:** «La costumbre es la que anunció la sección 14.1: un argumento es implícito cuando lo determinan los argumentos explícitos que vienen después, y explícito en otro caso.»

**Problema.**
- Lo que dice 14.1 (línea 86 de `14-conectivas-en-lean.md`) es otra regla: «la costumbre de la biblioteca, que pone entre llaves las proposiciones que se deducen de las hipótesis *o de la conclusión*».
- Por el criterio de 14.1, el `n` de `Nat.le_refl (n : Nat) : n ≤ n` debería ser implícito, porque la conclusión lo determina. La biblioteca lo tiene explícito, y el propio texto lo justifica (línea 672) con el criterio de 16.6, que es el correcto.
- Además, `Vec.fill` (línea 607) tiene `{n}` implícito y solo lo determina el tipo del resultado. Según la regla de la línea 674 debería ser explícito.

**Corrección propuesta.**

> «La sección 14.1 anunció la costumbre de forma aproximada. Precisada, es esta: un argumento es implícito cuando lo determinan los argumentos explícitos que vienen después, y explícito en otro caso, aunque la conclusión lo determine (como en `Nat.le_refl`). `Vec.fill` se salta la costumbre a propósito, para enseñar la deducción a partir del tipo esperado.»

### T5. «La única [proposición atómica] que conocemos es la igualdad» (leve; comprobado contra el registro)

- **Línea 472:** «Los enunciados de este capítulo necesitan proposiciones atómicas, y la única que conocemos es la igualdad».

**Problema.**
- `<` y `≤` sobre `Nat` dan `Prop` desde la sección 7.4 (registro: «`<` da `Prop`»).
- La sección 15.7 ejecuta `#eval 2 < 3` como proposición.
- El propio capítulo usa `n ≤ m` como proposición en 16.6. También `True` y `False` son atómicas.
- Lo que el lector no sabe es *demostrarlas*.

**Corrección propuesta.**

> «…y la única que sabemos demostrar es la igualdad, en la versión mínima de la sección 15.4».

## Regla de exposición

No encontré ninguna violación de peso. Qué comprobé:

- **Construcciones de capítulos posteriores.** Busqué `∃`, `Sigma`, `Subtype`, `Eq.`, `▸`, `congrArg`, `by`, `decide`, `Decidable`, `Classical`, `.rec`, `induction`, `simp`, `omega` y `calc` en el capítulo, en las soluciones y en los tres `.lean`: ninguna aparece.
- **Nociones de capítulos anteriores, todas registradas antes de su uso:**
  - `=` y `rfl` (15.4, mínimo; se usan solo como instrumento de medida, como dice la fila);
  - `section`/`variable` (7.8), `#check (f)` (7.2), `·` (7.5), `Unit` y `()` (7.7);
  - `&&`, `||` y `!` (7.7), `Nat.succ` (8.5, 9.1), `≤` (7.4);
  - `nomatch` (8.7, 14.5), `show … from` y `fun ⟨a, b⟩` (14.10), `Iff.intro`, `.mp` y `.mpr` (14.7);
  - `(n := 3)` (10.1), `Sort u_1` y `.{u}` (15.3), `imax` (15.5).
- **Anuncios de capítulos posteriores.** Todos están marcados: 17 (fila 12), 18 (igualdad, prueba de `0 + n = n`, transporte entre `Vec α a` y `Vec α b`), 22 (inducción), 23 (parámetros e índices a fondo) y 24 (corrección de programas). Son aceptables.
- **Referencias cruzadas.** Abrí cada «sección N.M» citada y todas dicen lo que se les atribuye, salvo la de 14.1 (T4) y el matiz de 14.4 (T1):
  - capítulos 3 y 4: 3.2, 3.4 («el orden no importa», línea 294 del cap. 3), 4.1, 4.2 (tabla, filas 11 y 12, fila BHK y cita de la advertencia de los genéricos, literal salvo la mayúscula), 4.6 («Lo que los genéricos no alcanzan»);
  - capítulos 8 a 10: 8.7 (`Impossible`), 9.1, 9.6, 10.1 (`identityOf`, «flecha cuyo primer argumento lleva nombre», «lo único que cambia es quién lo rellena»), 10.2, 10.3 (`List.replicate`, `List.zip`), 10.4;
  - capítulo 14: 14.1, 14.2, 14.6 (`Not`), 14.8 (el aviso de `em_from_dne` y el término de `not_not_excluded_middle`), 14.9 (último párrafo), 14.10, ejercicio 14.2 (`flip_args`) y ejercicio 14.5 (`iff_refl`, `iff_trans`);
  - capítulo 15: 15.3, 15.4, 15.5 (`imax`, «vale 0 cuando `v` es 0»), 15.7 (`match b with` y `rfl`), 15.8 y ejercicio 15.6.
- **Filas del registro atribuidas a 16.1–16.7.** Cada una está explicada en la sección que indica.

### E1. `protected` en una respuesta de `#print` (leve; comprobado contra el registro)

- **Línea 697:** «`-- protected def List.Subset.{u} : {α : Type u} → List α → List α → Prop :=`»

**Problema.** `protected` no aparece en el registro ni en los capítulos 1–15 (lo comprobé con grep). Está dentro de un «Para profundizar» y en una salida de Lean, de modo que es muy leve. El texto explica `∈` y los corchetes dobles, pero no esta palabra.

**Corrección propuesta.** Añadir tras el bloque: «(`protected` solo afecta a cómo se abrevia el nombre al abrir el espacio de nombres; no importa aquí.)»

## Código sospechoso

Todo el código compila, y todas las salidas y los mensajes son los que imprime Lean (véase la cabecera). Las plantillas coinciden con los enunciados del capítulo, y las soluciones resuelven lo que se pide sin usar nada no enseñado. Hay dos defectos en enunciados de ejercicios.

### C1. El ejercicio 16.9.2 repite tal cual el ejercicio 15.6 (media; comprobado contra el texto y por ejecución)

- **Línea 923:** «`FalseEnc` y `AndEnc` son las definiciones del ejercicio 15.6, escritas con `∀`. Demuestra `false_enc_iff`.»

**Problema.**
- El ejercicio 15.6 (líneas 711–728 de `15-universos.md`) ya pide demostrar `theorem false_enc_iff : FalseEnc ↔ False` con `FalseEnc := (C : Prop) → C`.
- Como `∀ C : Prop, C` y `(C : Prop) → C` son el mismo tipo (el capítulo lo demuestra con `rfl`), el enunciado es idéntico. La solución de F-soluciones-16 (línea 289) es carácter por carácter la de F-soluciones-15 (línea 190).
- `AndEnc` se define en la plantilla y no se usa en ningún enunciado.
- Es la parte central de un ejercicio ★★★ y no pide nada nuevo.

**Corrección propuesta.** Cambiar la parte 2 por algo que no se haya hecho, con el mismo espíritu. Por ejemplo:

> «`TrueEnc : Prop := ∀ C : Prop, C → C` codifica lo verdadero. Demuestra `true_enc_iff : TrueEnc ↔ True`, y demuestra con `rfl` que `FalseEnc` es literalmente el tipo `(C : Prop) → C` del ejercicio 15.6.»

Retirar `AndEnc` si no se usa. Si se quiere conservar la repetición a propósito, decirlo («es el mismo teorema del ejercicio 15.6: compruébalo copiando tu prueba») y quitar `AndEnc`.

### C2. «Los dos recíprocos» cuando solo hay uno (leve; comprobado contra el texto)

- **Línea 922:** «Demuestra los dos recíprocos que faltan en la sección 16.7.»

**Problema.**
- La sección 16.7 solo contiene `em_of_dne`. Su recíproco es `dne_of_em`.
- `dne_of_peirce` no es recíproco de nada de 16.7, y la propia línea 755 lo describe como «el recíproco y […] la ley de Peirce».

**Corrección propuesta.**

> «Demuestra el recíproco de `em_of_dne` y la conversión de la ley de Peirce en la doble negación, las dos con el principio cuantificado dentro del enunciado.»

## Otros

- **`propext` en definiciones del capítulo** (comprobado por ejecución). `#print axioms` da `propext` para `Vec.head`, `Vec.zip` (capítulo) y para `Vec.tail` y `Vec.zipWith` (soluciones). El motivo es la compilación de los patrones con índices numéricos. El capítulo 16 no afirma nada sobre axiomas, y la salvedad está recogida en los capítulos 23 y 25 (línea 124 de `25-logica-clasica.md`), así que no es un defecto. Lo anoto por si algún capítulo intermedio afirma que todo lo de la Parte III es libre de axiomas.
- **Registro, detalles menores sin efecto en el libro:**
  - la fila de 16.1 pone como ejemplo `Tuple Nat 2 ↦ Nat × Nat × Unit`, y el capítulo usa `Tuple Nat 3`;
  - la fila de `Vec` habla de «`Type mismatch` por longitud», y el mensaje real del capítulo es `Application type mismatch`.
