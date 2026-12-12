# Autoverificación — Capítulo 16 (Tipos función dependientes y `∀`)

Archivo de trabajo; no forma parte del libro.

Entorno de la verificación: Linux x86_64, toolchain `leanprover/lean4:v4.36.0`. Los capítulos 12 y 13 se estaban escribiendo a la vez y no se han dado por sabidos: el capítulo no usa mónadas, `do`, `IO` ni el miniproyecto.

## 1. Orden de exposición

Términos, símbolos y construcciones nuevos, y dónde se explican:

| Elemento | Sección |
|---|---|
| familia de tipos, índice, tipo dependiente; `Tuple α n` por recursión | 16.1 |
| familia inductiva; `Vec α n`; sintaxis `inductive Vec (α : Type) : Nat → Type`; parámetro frente a índice (versión suficiente) | 16.1, caja «Nuevo concepto» |
| `Vec.head`, `Vec.toList`, `Vec.map`, `Vec.zip` | 16.1 |
| tipo función dependiente, Π; (Π-Form), (Π-Intro), (Π-Elim); `Vec.replicate` | 16.2 |
| `→` como Π que no usa su variable | 16.3 |
| predicado `α → Prop`, relación, predicado booleano; `IsZero`, `Twice` | 16.4 |
| `∀`, (∀I), (∀E), instanciar, verdad por vacuidad | 16.4 |
| `rfl` con variables; prueba por casos sobre un tipo finito (`Light`); regla (Conv) | 16.5 |
| implícitos como marca del ligador; implícitos de valor; `Vec.fill`; `∀ {x}` en hipótesis | 16.6 |
| implícitos estrictos `⦃⦄` | 16.6, solo en «Para profundizar» |
| tabla de los seis usos de Π; fila 11 completa | 16.7 |

Del registro se toman: reglas de inferencia, contexto y sustitución `e[x := s]` (caps. 2 y 3); tabla de la correspondencia y borrado (4.1, 4.2, 4.6); `match`, `nomatch`, función sin casos (cap. 8); recursión estructural (cap. 9); implícitos, `@`, flecha con nombre, `MyList`, `List` (cap. 10); conectivas como términos, `have`, `show … from` (cap. 14); `Sort u`, `imax`, `=` y `rfl` mínimos, kernel y elaborador (cap. 15).

Dudas honestas:

- **`=` y `rfl`**: la versión mínima ya estaba en 15.4, así que 16.5 no la presenta de nuevo: la recuerda en una línea y pasa a `rfl` con variables. Todas las igualdades del capítulo y de las soluciones se cierran con `rfl` (o con `match` y `rfl` por caso). No aparecen `Eq`, `▸`, `Eq.subst`, simetría, transitividad, `congrArg` ni `≠`.
- **`≤`** aparece en 16.6 al leer `Nat.le_refl`, `Nat.le_succ` y `Nat.le_trans`. Se usa como relación opaca: solo se leen los tipos y se aplican los teoremas. No se ha definido.
- **`Equivalence`** se muestra con `#print` como ejemplo de estructura con campos `∀`. Es una `structure` en `Prop`; el lector conoce las estructuras (cap. 8) y la conjunción como estructura (14.2).
- **Mensajes con `?m.5`, `?m.1`**: «metavariable» no se define; el texto dice «hueco», como 15.4.
- **`Vec.head` sin caso `nil`**: el texto dice que Lean descarta el caso porque `0` no puede ser `n + 1`, sin explicar el mecanismo (unificación de índices). Queda para el capítulo 23.
- **Ejercicio 16.9** (`LeibnizEq`, codificaciones impredicativas) es el más exigente, tres estrellas. Se apoya en 15.5.
- Los enlaces a los capítulos 17, 18, 22 y 23 apuntan a archivos que aún no existen; los nombres de archivo son los de PLAN.md.

## 2. Lean

- `lake build` desde `codigo/`: «Build completed successfully (66 jobs)», con `Cap16`, `Cap16_Ejercicios` y `Cap16_Soluciones` añadidos a `roots` (edición puntual al final de la lista).
- `lake lean Cap16.lean` y `lake lean Cap16_Soluciones.lean`: 0 errores, 0 avisos. `Cap16_Ejercicios.lean`: 36 avisos `declaration uses sorry` y ningún otro mensaje.
- Los tres archivos `.lean` se generan por script a partir de los bloques del Markdown. Comprobación literal: los 63 bloques del capítulo (57 `lean`, 6 `text`) y los 20 de las soluciones (17 `lean`, 3 `text`) aparecen en los archivos de código; faltan 0.
- Salidas: un script ejecuta `lean --json` y compara cada mensaje `info` con el comentario que el texto pone al lado. `Cap16.lean`: 49 mensajes, 0 discrepancias. `Cap16_Soluciones.lean`: 13 mensajes, 0 discrepancias.
- Errores y avisos citados (6 en el capítulo, 3 en las soluciones): cada uno se ha reproducido en un archivo aparte con el preámbulo mínimo, y la posición y el texto coinciden. En los archivos de código van comentados tras `ERROR ESPERADO` o `AVISO ESPERADO`.
- Ningún bloque `lean` contiene `∃`, `by`, `decide` ni `simp` (script).
- Axiomas (en privado; el texto no nombra la orden): todos los teoremas de `Cap16.lean` y de `Cap16_Soluciones.lean` responden «does not depend on any axioms», incluidos `em_of_dne`, `dne_of_em` y `dne_of_peirce`, que toman el principio clásico como hipótesis. Excepción que no es un teorema: las funciones `Vec.head`, `Vec.zip`, `Vec.tail` y `Vec.zipWith` dependen de `propext`. Lo introduce el compilador de `match` al descartar casos por el índice. El texto no afirma nada sobre axiomas de esas funciones.

## 3. Python y TypeScript

El capítulo no tiene bloques de Python ni de TypeScript: las comparaciones van en prosa (motivación, 16.1 y 16.7). No hay archivos `.py` ni `.ts` que verificar. La frase de 16.7 sobre TypeScript lleva la salvedad de los tipos literales.

## 4. Elementos obligatorios

Objetivos de aprendizaje, prerrequisitos, motivación, siete secciones numeradas, 9 ejercicios graduados (de una a tres estrellas) con plantillas `sorry`, resumen y lista de conceptos introducidos. Cajas: 4 «Definición», 2 «Nuevo concepto», 3 «Advertencia», 1 «Intuición», 1 «Para profundizar». Soluciones de los 9 ejercicios en `F-soluciones-16.md`, todas como términos.

## 5. Analogías y resultados formales

- «`∀` es Π con codominio en `Prop`» no es analogía: es la definición de Lean, y se muestra con `#check` (Lean responde con `∀` a una flecha con nombre, y con la flecha a un `∀` sobre `Type`).
- «Los genéricos de Python y TypeScript son Π con un universo como dominio» es una lectura. Dónde se rompe: allí los parámetros de tipo no son argumentos de verdad y el dominio no puede ser un tipo de datos. El texto lo dice en 16.7.
- «Una prueba que es una tabla» (16.5) es una imagen del `match` sobre un tipo finito, presentada como tal.
- Las reglas (Π-Form), (Π-Intro), (Π-Elim) y (Conv) se enuncian como reglas del sistema, sin demostrar nada sobre ellas. (Conv) se da sin desglosar la igualdad por definición.

## 6. Pasaje más difícil

La regla (Π-Elim) con la sustitución en el tipo, y su consecuencia en 16.5: que `Vec α (n + 0)` valga por `Vec α n` y `Vec α (0 + n)` no. Se sostiene en dos experimentos con mensaje real y en la explicación de por qué `Nat.add` calcula en un lado y no en el otro. Lo que no se resuelve, y se dice, es cómo pasar de un tipo al otro: queda para el capítulo 18.

El segundo pasaje delicado es parámetros frente a índices. Se da la regla de lectura (antes o después de los dos puntos) y se remite al capítulo 23.

## 7. Markdown

Un solo `#`; secciones `## 16.1`–`## 16.7` con `###` debajo; sin HTML (script); 63 bloques, todos con etiqueta `lean` o `text`. **Longitud: 7.992 palabras sin contar bloques de código** (la cuenta incluye fórmulas, tablas y enunciados de ejercicios), en el límite superior de lo pedido (5.000–8.000).

## 8. `#eval` y `main`

No aplica (Parte III). Los `#eval` del capítulo llevan su salida.

## Desviaciones del plan y avisos para capítulos posteriores

- **`=` y `rfl` mínimos** estaban ya en 15.4. La sección 16.5 se dedica a `rfl` con variables, a las pruebas por casos y a (Conv). La fila planificada «`=` y `rfl` (mínimo)» de 16.5 se ha sustituido por «`rfl` con variables».
- **Añadidos al plan**: `Tuple` (familia por recursión, antes de `Vec`); la regla (Conv); el tipo `Light`; `Equivalence` y `Nat.le_*` como lectura de biblioteca; el ejercicio `LeibnizEq`.
- **Implícitos estrictos**: solo en «Para profundizar», porque aparecen en una salida real (`#print List.Subset`).
- **`Vec` está en la raíz de `Cap16.lean`**, sin `namespace`. Los capítulos posteriores no deben importar `Cap16`: que repitan la declaración dentro de su propio `namespace`. `Cap16.lean` repite `CH.swap` del capítulo 14 dentro de `namespace CH`.
- **Observación sobre 4.2** (no se ha tocado; conviene mirar también 4.6): donde dice que Python y TypeScript no pueden expresar tipos que dependen de valores, ignora los tipos literales y las tuplas de longitud fija de TypeScript. 16.7 lo matiza en un paréntesis.
- **«predicado»**: desde 16.4 significa `α → Prop`; el de `α → Bool` del capítulo 10 se llama «predicado booleano». Conviene respetarlo en adelante.

### Hallazgos de v4.36.0

- `theorem t : ∀ n : Nat, n + 0 = n := fun n => rfl` da el aviso del linter «Variable name `n` is not explicitly referenced». Se evita con `fun _ => rfl` o con `fun n => show n + 0 = n from rfl`. Lo mismo con `#check ∀ n : Nat, Bool`.
- `#check` de un teorema declarado con `∀` lo muestra en forma de firma, `t (n : Nat) : n + 0 = n`.
- `#print` de un teorema con parámetros probado por `rfl` añade `@[defeq]`.
- `∀ n : Nat, Vec Nat n` se acepta y se muestra como `(n : Nat) → Vec Nat n : Type`.
- Con tipo de retorno dependiente, `| true => 42` falla: el literal no se reduce a través de `OfNat`.
- `#check (Vec.cons 1 Vec.nil : Vec Nat (0 + 1))` conserva el índice sin normalizar.
- No salen por `rfl` con variable: `0 + n = n`, `n * 1 = n`, `0 * n = 0`, `1 + n = Nat.succ n`, `b && true = b`, `xs ++ [] = xs`.
- `#check h` con `h : ∀ {x}, p x → q x` muestra `p ?m.1 → q ?m.1`; con `⦃x⦄` lo muestra intacto.
- En el núcleo existen `forall_imp`, `forall_and`, `Equivalence`, `Nat.le_refl`, `Nat.le_succ`, `Nat.le_trans`. No existen `forall_swap` ni `Reflexive`.
- `#reduce (types := true) Tuple Nat 3` muestra `PUnit` en lugar de `Unit`; el capítulo usa `example … := rfl`.
- `Vec.append` con resultado `Vec α (m + n)` compila por recursión en el segundo vector; con `Vec α (n + m)` falla con dos errores.
- El mensaje de casos que faltan en una función sobre `Vec α n` nombra el caso como `_, @nil`.
- Las funciones con `match` sobre una familia indexada que descartan casos dependen de `propext`.

### Para el capítulo 17

- El lector tiene `Vec`, las familias de tipos, Π con sus tres reglas, predicados, relaciones y `∀`. Tiene también `Checked` de 15.4 (estructura con un dato y una prueba), buen punto de partida para `Subtype`.
- La fila 12 de la tabla está prometida al final de 16.7 con la frase «un par en el que el tipo de la segunda componente depende del valor de la primera».
- No se ha tocado nada de `∃`, `Sigma`, `Subtype`, `Fin` ni `Nonempty`.
- Verdad por vacuidad y el predicado `Impossible` (ejercicio 16.7) están disponibles para la relación entre `¬∃` y `∀¬`, pero el ejercicio no puede darse por hecho.
- Las únicas igualdades disponibles son las que cierra `rfl`. Los testigos de los ejemplos tendrán que elegirse con ese límite.
- Si se usa `Vec`, hay que repetir su declaración; las funciones que descartan casos dependen de `propext`.

### Para el capítulo 18

- Está prometida la prueba de `0 + n = n`. El texto dice que hará falta la igualdad en serio (18) y la inducción (22): conviene que el 18 aclare qué parte le toca.
- Está prometido cómo pasar de `Vec α (0 + n)` a `Vec α n` (16.5): es el lugar natural de `▸`.
- (Conv) e «igual por definición» están enunciados sin desglosar en β, δ, ι y η.
- El ejercicio 16.9 (`LeibnizEq`, con `refl`, `trans` y `symm`) prepara `Eq.subst`, pero es un ejercicio de tres estrellas: no darlo por sabido.
- El ejercicio 16.8 muestra que `Vec.append` falla con `Vec α (n + m)`.
- El ejercicio 16.6 da una lista de igualdades que no salen por `rfl`, útil como material.
- No se han visto `Eq` como tipo inductivo, `≠`, simetría ni transitividad.

### Para el capítulo 19

- Pares término–táctica ya preparados: `fun x =>` frente a `intro`; la aplicación frente a `apply`, `exact` y `specialize`; `match` con `rfl` por caso frente a `cases`.
- Teoremas del texto que pueden reprobarse con tácticas: `add_zero_all`, `all_imp`, `all_and`, `all_or`, `refl_of_symm_trans`, `next_three`, `imp_self_all`, `em_of_dne`.
- Los implícitos de un `∀ {x}` se introducen solos al escribir el término; con tácticas habrá que decir qué ocurre.
- El aviso del linter con `fun n => rfl` no aparece con `intro n; rfl`: conviene comprobarlo antes de comentarlo.
