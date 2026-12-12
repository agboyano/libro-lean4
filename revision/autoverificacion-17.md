# Autoverificación — Capítulo 17 (Pares dependientes (Σ), subtipos y `∃`)

Archivo de trabajo; no forma parte del libro.

Archivos del capítulo: `17-pares-dependientes.md`, `F-soluciones-17.md`, `codigo/Cap17.lean`, `codigo/Cap17_Ejercicios.lean`, `codigo/Cap17_Soluciones.lean`.

## 1. Orden de exposición

Elementos nuevos y la sección donde se explican:

| Elemento | Sección |
| --- | --- |
| par dependiente, `Sigma`, `Sigma.mk`, `(x : α) × β x`, `Σ x : α, β x`, `.1`/`.2`, `.fst`/`.snd` | 17.1, «El tipo» |
| reglas (Σ-Form), (Σ-Intro), (Σ-Elim₁), (Σ-Elim₂); tabla Π frente a Σ | 17.1, «Las reglas» |
| `let ⟨a, b⟩ := …` (patrón de constructor anónimo en un `let`) | 17.1, «Una función que devuelve la longitud con el vector» |
| `Vec.filter` | 17.1, mismo apartado |
| `Prod` como caso sin dependencia, `toProd`, `ofProd` | 17.1, «`Prod` es el caso sin dependencia» |
| registro dependiente, `SizedText` | 17.1, «Lectura computacional» |
| `Refined`, `Subtype`, `{ x : α // p x }`, `Subtype.mk`, `.val`, `.property` | 17.2, «De `Checked` a `Subtype`» |
| tipo refinado; `Pos`, `Pos.succ`, `Pos.pred` | 17.2, «Un tipo refinado: los positivos» |
| `Nat.zero_lt_succ`, `Nat.lt_irrefl`, `Nat.lt_add_one`, `Nat.lt_of_succ_lt_succ` | 17.2, cada uno con su `#check` en el punto de primer uso |
| `Fin n`, `Fin.mk`, `Fin.val`, `Fin.isLt`, literales de `Fin n` (modulares) | 17.2, «`Fin n`» |
| `Vec.get` | 17.2, «Un acceso que no puede fallar» |
| `∃ x : α, p x`, `Exists`, `Exists.intro`, testigo, `⟨w, h⟩`, `∃ x y, …` | 17.3, «La fila 12, por fin con código» |
| (∃I), (∃E) en la notación del libro | 17.3, «Las reglas» |
| eliminación con `match`, `let ⟨w, hw⟩ := h`, `fun ⟨w, hw⟩ => …`, `Exists.elim` | 17.3, «Usar un `∃`: `match`» |
| ausencia de proyecciones de `∃` | 17.3, advertencia final |
| tabla de las tres variantes; `exists_of_sub` | 17.4, «La tabla» |
| por qué `∃` vive en `Prop` | 17.4, segundo apartado |
| restricción de eliminación (definición completa) | 17.5 |
| eliminación de singleton; `fromFalse`, `fromAnd`, `Wrap`, `Boxed` | 17.6, «Las excepciones» |
| `Nonempty`, `Nonempty.intro`, comparación con `Inhabited`; `Classical.choice` (nombrado) | 17.6, «`Nonempty` frente a `Inhabited`» |
| `ex_and`, `not_ex_iff`, `ex_not`, `ex_all_swap`; `not_exists`, `not_forall_of_exists_not`, `Exists.imp`, `Classical.not_forall` (nombrados) | 17.7 |

Tomado del registro, sin volver a explicar: constructor anónimo `⟨…⟩` y `structure` (cap. 9), `match` y `fun` con patrones (cap. 7 y 10), `Inhabited` y clases de tipos (cap. 11), `Prop`, `Sort`, universos, impredicatividad, irrelevancia de pruebas, `Checked` y la «primera versión» de la restricción (cap. 15), `Vec`, tipos función dependientes, `∀`, parámetros implícitos, `absurd`, `nomatch` y los casos imposibles por índices (cap. 16), `And`, `Or`, `Not`, `Iff`, `False.elim` como términos (cap. 14), deducción natural y lógica intuicionista (cap. 2, 3 y 5), tabla de 4.2.

Dudas honestas:

- `<` sobre `Nat` se usa como relación opaca: el lector lee los tipos de cuatro lemas y los aplica, igual que se hizo con `≤` en 16.6. No se explica cómo está definida ni se prueba un `k < n` que no salga de esos lemas. Lo digo en el texto, pero un revisor puede considerarlo un uso antes de la definición (cap. 21).
- `a = b` aparece en la tabla de eliminación de singleton antes de que el capítulo 18 la presente como tipo inductivo. Está marcada en el texto como anuncio, y el capítulo no usa esa fila.
- La sintaxis `inductive … : Prop` la escribe el lector por primera vez en 17.6 (`Wrap`, `Boxed`). Hasta ahora solo había visto proposiciones inductivas de la biblioteca mediante `#print`. La frase que lo introduce es breve.
- `rfl` entre dos estructuras con las mismas componentes (solución 17.2, ida y vuelta de `toProd`/`ofProd`) funciona por la regla η de estructuras, que el libro no ha enunciado. La solución lo señala y remite al capítulo 18.
- `Type (max u v)` en `#print Sigma`: `max` de niveles se vio en el capítulo 15; no lo vuelvo a explicar.

## 2. Lean

Versión: Lean 4 v4.36.0 (la de `codigo/lean-toolchain`).

Ejecutado, con resultado:

- `lake build` en `codigo/`, con los tres módulos añadidos a `roots`: «Build completed successfully (82 jobs)».
- `lake lean Cap17.lean`: 0 errores, 0 avisos, 47 mensajes informativos (`#check`, `#print`, `#eval`).
- `lake lean Cap17_Soluciones.lean`: 0 errores, 0 avisos, 13 mensajes informativos.
- `lake lean Cap17_Ejercicios.lean`: 28 avisos `declaration uses sorry` y ningún otro mensaje.

Comprobaciones con guion (en el directorio temporal, no en el libro):

- Los 47 + 13 mensajes informativos coinciden con los comentarios `-- …` de los archivos de código: 0 discrepancias.
- Los 65 bloques `lean` del capítulo y los 16 de `F-soluciones-17.md` aparecen literalmente en los archivos de código (o comentados tras `-- ERROR ESPERADO`): 0 ausentes.
- Cada bloque `text` con un mensaje de Lean aparece comentado en el archivo de código correspondiente.
- Los mensajes de error se capturaron uno a uno compilando un `Pruebas.lean` con las definiciones previas necesarias; los números de línea y columna son los de esa ejecución.

`-- VERIFICAR:` pendientes: ninguno.

`sorry`: solo en `Cap17_Ejercicios.lean`. `Cap17.lean` y `Cap17_Soluciones.lean` no contienen `sorry`, `by`, `decide`, `simp` ni `omega` en código.

`#print axioms` (en privado, con un archivo temporal que importaba los dos módulos): todas las definiciones y teoremas del capítulo y de las soluciones dan «does not depend on any axioms», incluidos `Dep.Vec.filter`, `Dep.Vec.get`, `Dep.Pos.pred`, `not_ex_iff`, `not_all_ex_not` (que recibe `dne` como hipótesis) y `choice_sub`. El texto no menciona `#print axioms`.

Nombres de la biblioteca: todos los que el capítulo cita se comprobaron con `#check`. `Classical.choice`, `Classical.ofNonempty` y `Classical.not_forall` existen y dependen de axiomas (ver hallazgos); el capítulo los nombra y no los usa.

## 3. Python y TypeScript

No hay código Python ni TypeScript en el capítulo. Hay dos analogías en prosa (unión discriminada de TypeScript en 17.1; validación en tiempo de ejecución frente a tipo refinado en 17.2), sin bloques de código, así que no se ejecutó `mypy`, `pyright` ni `tsc`.

## 4. Elementos obligatorios

- Motivación: «Motivación: tres deudas» (la fila 12 de la tabla de 4.2, `Checked` de 15.4 y la «primera versión» de 15.6).
- Ejemplos trabajados completos: `Vec.filter` (17.1), `Pos.pred` y `Vec.get` (17.2), `ex_weaken` en cuatro escrituras (17.3), el intento `witness` con sus dos errores y la razón (17.5), `not_ex_iff` (17.7).
- Advertencias de errores comunes, en caja: los literales de `Fin n` dan la vuelta, `(7 : Fin 5)` vale `2` (17.2); `∃` no tiene proyecciones (17.3); el camino de `Nonempty` a `Inhabited` existe y es un axioma (17.6). Además, sin caja pero con su error real: par Σ con la segunda componente de longitud equivocada (17.1), testigo equivocado (17.3), `¬` aplicado a un subtipo (17.4).
- Ejercicios: ocho (17.1 a 17.8), con plantillas en `Cap17_Ejercicios.lean` y soluciones como términos en `F-soluciones-17.md` y `Cap17_Soluciones.lean`.

## 5. Analogías y resultados formales

Analogías, marcadas como tales en cajas «Intuición»:

- Σ como unión discriminada de TypeScript (17.1). La caja dice dónde falla: la etiqueta recorre un conjunto finito de literales, y TypeScript no puede escribir el caso en que la primera componente se calcula al ejecutar.
- Subtipo como tipo refinado, comparado con las clases validadoras de Python o TypeScript (17.2).

Resultados formales, comprobados por Lean: las reglas de Σ y de ∃ (como tipos de `Sigma.mk`, `.1`, `.2`, `Exists.intro`, `Exists.elim`), los universos de la tabla de 17.4 (por `#check`), la igualdad `⟨3, rfl⟩ = ⟨5, rfl⟩` entre pruebas de un `∃` (por `rfl`) y su fallo en el subtipo (error real), los rechazos de `witness`, `sub_of_exists`, `fromBoxed` y `pick` (errores reales), y los cuatro teoremas de 17.7.

Afirmaciones que el texto hace sin que Lean las compruebe en el capítulo:

- «Al compilar, un subtipo queda en su dato» y «las pruebas se borran»: afirmación sobre el compilador, heredada de 15.5; no la he medido.
- «El recíproco `¬(∀ x, p x) → ∃ x, ¬p x` no es demostrable sin axiomas»: es un metateorema. Lo que sí comprobé es que `Classical.not_forall` depende de `[propext, Classical.choice, Quot.sound]` y que el ejercicio 17.7 lo deriva de `dne`. El texto lo presenta como hecho conocido de la lógica intuicionista, con enlace al capítulo 5 y remisión al 25.
- El criterio de eliminación de singleton se enuncia en una forma simplificada («a lo sumo un constructor, cuyos argumentos son todos pruebas»). La regla exacta del núcleo admite además argumentos de datos que ya figuran en el tipo construido, que es lo que cubre a `Eq`. El texto lo avisa en un paréntesis tras la definición («La regla que aplica Lean es algo más amplia…»), sin desarrollarlo.

## 6. Pasaje más difícil

17.5, «La razón»: pasar de «dos pruebas de la misma proposición son iguales» a «luego una función `witness` daría `3 = 5`». Pide tener presentes a la vez la irrelevancia de pruebas (15.5) y que una función devuelve lo mismo para argumentos iguales. El texto lo apoya con un `example` que Lean acepta (`⟨3, rfl⟩ = ⟨5, rfl⟩` en el `∃`) y con el mismo intento rechazado en el subtipo. Creo que es comprensible sin fuentes externas.

El segundo candidato es `Pos.pred` (17.2): el caso `⟨0, h⟩` se cierra con `absurd h (Nat.lt_irrefl 0)`, y es la primera vez que un programa usa una prueba para descartar un caso que los índices no descartan solos. Enlaza con `absurd` de 16.6.

## 7. Markdown

Comprobado con guion: sin HTML; todos los bloques de código cerrados y etiquetados (`lean` o `text`); encabezados sin saltos de nivel (`#`, `##`, `###`). Enlaces: los únicos destinos que aún no existen son `18-igualdad.md`, `22-induccion.md` y `25-logica-clasica.md`, con los nombres de `PLAN.md`.

Longitud: unas 8.680 palabras sin contar código y contando tablas; unas 7.990 sin tablas. El encargo pedía entre 5.000 y 8.000: queda en el límite superior o algo por encima, según se cuenten las tablas. Ya recorté unas 500 palabras; no vi qué más quitar sin perder un punto del encargo.

## 8. `#eval` y `main`

Cada `#eval`, `#check` y `#print` lleva su salida real en comentario. No hay programas con `main`.

## Desviaciones del plan y avisos para capítulos posteriores

- `Nonempty` está en 17.6 y no en 17.4, como decía el plan: su interés es el contraste con `Inhabited`, y ese contraste necesita la restricción de eliminación (17.5). `REGISTRO.md` lleva la sección real.
- `Classical.choice`, `Classical.ofNonempty` y `Classical.not_forall` se nombran (como axioma o como dependientes de axiomas) y no se usan.
- Añadidos sobre el plan: `SizedText` (registro dependiente), `Vec.get` (une `Fin n` con `Vec` del capítulo 16), los experimentos `Wrap`/`Boxed` (el lector ve el criterio de singleton sobre dos tipos casi iguales), `ex_all_swap` y el ejercicio 17.8 sobre elección (`choice_sub` se demuestra; la versión con `∃` se deja anunciada para el capítulo 25).
- `Vec` se repite dentro de `namespace Dep`, sin importar `Cap16`. Solo se repiten los constructores y `toList`.
- No se usa la mini-práctica del capítulo 13.
- Tensión C8 (restricción de eliminación en dos tiempos): cerrada en 17.5, que cita la «primera versión» de 15.6 y la completa. Tensión C14 (`casesOn` antes de los recursores): el mensaje de error nombra `Exists.casesOn`; el texto dice en una frase qué es («el nombre interno del análisis por casos sobre `Exists`») y promete que el capítulo 22 volverá sobre esa función de eliminación.
- No se han tocado otros capítulos ni `PLAN.md`. Problema detectado en otro capítulo, sin corregir: la autoverificación del 16 dice que `Vec`-funciones con casos imposibles pueden arrastrar `propext`; en mis ejecuciones `Vec.get` y `Vec.filter` no dependen de ningún axioma. No contradice ningún texto del libro, solo aquella nota de trabajo.

### Hallazgos de v4.36.0

- `(7 : Fin 5)` se evalúa a `2`: los literales de `Fin n` son modulares y no dan error.
- `Nat.lt.base` está obsoleto; el nombre vigente es `Nat.lt_add_one`.
- `h.1` sobre `h : ∃ x, p x`: `error(lean.projNonPropFromProp): Invalid projection: Cannot project a value of non-propositional type`.
- Una `structure … : Prop` con un campo de datos: `failed to generate projection … field must be a proof`.
- `match` sobre un `∃` hacia `Nat`: `recursor Exists.casesOn can only eliminate into Prop` (el mensaje sugiere las tácticas `cases`/`induction`). Con `Exists.elim`: `Type mismatch … of sort Prop but is expected … of sort Type`.
- `def Pos : Type := { n : Nat // 0 < n }` oculta el subtipo a la coerción hacia `Nat`: hay que escribir `.val`.
- `#check @SizedText.chars` imprime la firma sin `@`.
- `(b : Bool) × Fin 2` dispara el linter de variable sin usar; se escribe `(_ : Bool) × Fin 2`.
- `Iff` se elimina hacia `Type` (es una estructura con dos campos que son pruebas).
- `Classical.not_forall` depende de `[propext, Classical.choice, Quot.sound]`; `Classical.ofNonempty`, de `[Classical.choice]`. `not_exists`, `not_forall_of_exists_not`, `Exists.imp` e `instNonemptyOfInhabited` no dependen de axiomas.
- Existe `Subtype.exists_of_subtype`. No existen `Exists.fst`, `Nonempty.map` ni `Array.get`.
- `partial def` acepta `[Nonempty α]` en lugar de `[Inhabited α]` (no se usa en el capítulo).

### Para el capítulo 18

- Solo se han usado igualdades que cierra `rfl`. `a = b` figura en la tabla de singleton de 17.6 como anuncio: el capítulo 18 debe mostrar que `Eq` es un tipo inductivo con un constructor y explicar por qué una prueba de `n = m` permite convertir un `Vec α n` en un `Vec α m` (eliminación hacia `Type`).
- La formulación simplificada del criterio de singleton no cubre a `Eq` al pie de la letra, porque `Eq` tiene un índice; 17.6 lo deja en un paréntesis. Conviene una frase al presentar `Eq.rec`/`▸`.
- La solución 17.2 usa `rfl` entre `⟨p.1, p.2⟩` y `p` (η de estructuras) y promete que el capítulo 18 repasa qué igualdades cierra `rfl`.
- `(⟨3, rfl⟩ : ∃ n : Nat, n + 0 = n) = ⟨5, rfl⟩ := rfl` (17.5) es un ejemplo ya visto de igualdad por irrelevancia de pruebas.
- Dos valores de un subtipo con el mismo `.val` son iguales por `rfl`; no se ha enunciado `Subtype.ext`.

### Para el capítulo 19

- Pares término/táctica que el capítulo deja preparados: `⟨w, h⟩` frente a `exists`/`constructor`/`refine`; `match h with | ⟨w, hw⟩ => …` frente a `cases`/`obtain`/`rcases`; `fun ⟨w, hw⟩ => …` frente a `intro ⟨w, hw⟩`.
- Teoremas escritos como términos que pueden repetirse con tácticas: `ex_weaken`, `ex_and`, `not_ex_iff`, `ex_not`, `ex_all_swap` y, de los ejercicios, `ex_imp`, `ex_or`, `ex_curry`, `not_all_not`.
- El mensaje de la restricción de eliminación ya nombra las tácticas `cases` e `induction` («Tactic `cases` failed with a nested error»). El texto no las comenta: el capítulo no usa la palabra «táctica». El lector que vuelva a ese mensaje desde el capítulo 19 las reconocerá.
- El lector no ha escrito ningún `by`. `decide` no se ha usado: las pruebas de `2 < 5` se construyen con lemas o se evitan con literales.

### Para el capítulo 24

- 17.2 dice de `Pos.succ`: «Es una postcondición escrita en el tipo, y el capítulo 24 la llamará verificación intrínseca». Es una promesa de nombre, sin definición. Material disponible: `Pos.succ` (postcondición en el tipo de retorno), `Pos.pred` y `Vec.get` (precondición en el tipo del argumento), `first` (ejercicio 17.4).
- `Vec.filter : (α → Bool) → Vec α n → (m : Nat) × Vec α m` no dice que `m ≤ n` ni que los elementos cumplan el predicado. Es un buen punto de partida para reforzar una especificación con un subtipo.
- Los subtipos no cuestan en ejecución (afirmado, no medido). La coerción automática de `{ x // p x }` a `α` existe, pero un `def` la oculta (hallazgo anterior); `.val` es lo que el lector conoce.
- Las pruebas de desigualdades concretas se han hecho a mano; el lector agradecerá `decide`/`omega` en cuanto existan.

### Para el capítulo 25

- `Classical.choice : Nonempty α → α` está nombrado como axioma en 17.6, con la promesa de que el capítulo 25 lo trata. No se ha usado, y tampoco `Classical.ofNonempty`.
- Funciones rechazadas que `Classical.choice` haría posibles y que conviene retomar: `witness` y `sub_of_exists` (17.5), `pick : Nonempty α → α` (17.6).
- 17.7 enuncia sin demostrar que `¬(∀ x, p x) → ∃ x, ¬p x` no es constructivo y nombra `Classical.not_forall`. El ejercicio 17.7 lo deriva de una hipótesis `dne`, sin axiomas: basta sustituir la hipótesis por el axioma.
- El ejercicio 17.8 demuestra la «elección» para subtipos (`choice_sub`, sin axiomas) y dice que la versión con `∃`, `(∀ x, ∃ y, r x y) → ∃ f, ∀ x, r x (f x)`, necesita el axioma y se demuestra en el capítulo 25.
- `#print axioms` no se ha mostrado al lector en este capítulo.
