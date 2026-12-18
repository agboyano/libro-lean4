Archivo de trabajo; no forma parte del libro.

# Revisión independiente del capítulo 19 («Del término a la táctica»)

Archivos revisados: `19-tacticas-basicas.md`, `F-soluciones-19.md`, `codigo/Cap19.lean`, `codigo/Cap19_Ejercicios.lean`, `codigo/Cap19_Soluciones.lean`. Fuente de verdad para la regla de exposición: `REGISTRO.md`. Lean v4.36.0; las comprobaciones se hicieron con `lake lean` sobre un archivo temporal `codigo/RevTmp19.lean`, ya borrado. No se ha modificado ningún archivo del libro.

Recuento: 6 hallazgos de exposición (1 medio, 5 leves), 6 de afirmaciones técnicas (2 medios, 4 leves), 0 de código. Ninguno grave.

## Regla de exposición

### E1. Paréntesis en un patrón de `rcases`, sin explicar — media — comprobado con Lean

- **Dónde:** `F-soluciones-19.md`, líneas 104 y 141 (y `Cap19_Soluciones.lean`, línea 50).
- **Cita:** `rcases h with (a | b) | c` y «el patrón `(a | b) | c` tiene la forma de la hipótesis y produce tres metas».
- **Problema:** la sección 19.4 solo enseña los patrones `⟨a, b⟩`, `a | b` y el anidado `⟨_, b⟩ | c`. Los paréntesis para agrupar alternativas no aparecen en el capítulo ni en el registro (fila 19.4), y aquí son imprescindibles: sin ellos, `rcases h with a | b | c` falla con ``Tactic `rcases` failed: `h✝ : C` is not an inductive datatype``. El lector que intente el ejercicio 19.3 con lo que sabe tropieza con ese error, o resuelve con dos `cases` anidados y encuentra en la solución una sintaxis nueva.
- **Corrección propuesta:** añadir una frase en 19.4, tras el ejemplo de `rcases`: «Los paréntesis agrupan: para `(A ∨ B) ∨ C` el patrón es `(a | b) | c`; sin ellos, `a | b | c` se lee como `a | (b | c)`». Alternativa: dar en la solución la versión con dos `cases` (u `obtain`) anidados como principal y dejar el patrón con paréntesis como variante explicada.

### E2. «Modo de tácticas» solo aparece en el resumen — leve — comprobado con `grep`

- **Dónde:** líneas 1215 y 1228.
- **Cita:** «`by` abre el modo de tácticas» y «Táctica, guion, `by`, modo de tácticas; … (sección 19.1)».
- **Problema:** la expresión no figura en ningún lugar del cuerpo del capítulo; la sección 19.1 no la introduce, y el registro (fila 19.1) tampoco la recoge. La lista de conceptos introducidos declara explicado algo que no lo está. (Sí está «modo término», de 14.10.)
- **Corrección propuesta:** en 19.1, tras «A esa lista la llamaremos *guion*», añadir «y se dice que, tras el `by`, Lean está en *modo de tácticas*, por contraste con el modo término de la sección 14.10»; o quitar la expresión de las líneas 1215 y 1228.

### E3. El prerrequisito «`·` (7.5)» remite a otro uso del símbolo — leve — comprobado en `07-expresiones-y-funciones.md`

- **Dónde:** línea 19.
- **Cita:** «del capítulo 7: el punto centrado `·` (7.5)».
- **Problema:** la sección 7.5 (líneas 498–509 del capítulo 7) presenta `·` como marca del argumento en `(· + 1)`. De allí solo se hereda el carácter y cómo se teclea; el punto de foco es un concepto nuevo, que el capítulo explica bien en la línea 104. Tal como está, el prerrequisito sugiere que el foco ya se conocía.
- **Corrección propuesta:** «el carácter `·` y cómo se teclea (7.5); aquí tendrá otro uso».

### E4. «Los ocho ejemplos»: la cuenta no se ha establecido — leve — comprobado con `grep`

- **Dónde:** líneas 20, 866–868 y 900.
- **Cita:** «los ocho ejemplos de `namespace CH`»; «Los ocho ejemplos que recorren el libro desde el capítulo 1»; «El octavo sigue sin prueba».
- **Problema:** «ocho ejemplos» es vocabulario de `PLAN.md`; en los capítulos 1–18 no aparece (el 14 dice «los ejemplos con nombre de la Parte I»). Además, la tabla de 19.7 contiene nueve nombres en ocho filas (`curry` y `uncurry` comparten una), de modo que el lector que cuente no obtiene ocho.
- **Corrección propuesta:** «los ejemplos con nombre de la Parte I» en las líneas 20 y 868; «El último» en la 900; o decir una vez que son ocho contando `curry` y `uncurry` como uno.

### E5. «Base de confianza» se usa antes de su sección de registro, y con otro alcance — leve — comprobado en `REGISTRO.md`

- **Dónde:** líneas 1024 y 1235.
- **Cita:** «es el sentido en que se dice que el kernel es la «base de confianza» del sistema»; en los conceptos introducidos, «el kernel como juez, base de confianza (sección 19.8)».
- **Problema:** el registro sitúa «base de confianza (trusted computing base)» en 24.7, y allí abarca el enunciado, el kernel, los axiomas, el compilador y el entorno de ejecución. Aquí se identifica con el kernel solo, y se da por introducido en 19.8, cosa que la fila 19.8 del registro no dice. No es grave, porque el texto la glosa en el sitio, pero las dos definiciones no coinciden.
- **Corrección propuesta:** «…que el kernel es el centro de la *base de confianza* del sistema (el capítulo 24 dirá qué más entra en ella)», y quitarla de la lista de la línea 1235 o añadirla como «(mínimo)» al registro.

### E6. «Ahora sabes por qué» también para `induction` — leve — comprobado en `REGISTRO.md`

- **Dónde:** línea 857.
- **Cita:** «Es el mensaje del capítulo 17, que ya nombraba las tácticas `cases` e `induction`; ahora sabes por qué.»
- **Problema:** el lector sabe ahora qué es `cases`; `induction` es de 22.3 y no se ha explicado. La frase promete más de lo que se ha dado.
- **Corrección propuesta:** «…que ya nombraba dos tácticas: `cases`, que ahora conoces, e `induction`, que es del capítulo 22».

### Menciones adelantadas aceptables (no son hallazgos)

- `decide` (línea 1014), con remisión expresa al capítulo 21; `of_decide_eq_false` aparece solo en una salida real y el texto dice qué papel tiene.
- `have`, `show` y `calc` como tácticas (línea 1050), anunciadas para el capítulo 20.
- `#print axioms` (línea 1083) se explica aquí en versión mínima, con remisión a los capítulos 21 y 25; coincide con la fila «(mínimo)» del registro.
- El primer bloque de 19.1 usa `intro`, `constructor`, `·` y `exact` antes de explicarlas, pero las explica una a una inmediatamente después, al recorrer el guion.
- «Unificar» (línea 257), `☐` (línea 86), `h✝` e «inaccesible» (línea 515) y «metaprograma» (línea 975) se explican donde aparecen. «Combinador» (línea 317) no se define, pero la frase siguiente dice qué hace `<;>`.

El resto de las remisiones se cotejó con el registro y con los capítulos citados, y es correcto: 6.3, 7.9, 14.1, 14.6, 14.7, 14.10, 15.4, 15.6 (`Or.casesOn` como «nombre interno»), 15.8 (kernel; «un axioma es una declaración sin término»), 16.4, 17.1, 17.3, 17.5, 18.4, y (Hip) del capítulo 2.

## Afirmaciones técnicas dudosas

### T1. «La sección 14.8 mostró que ese término no existe» — media — comprobado en `14-conectivas-en-lean.md`

- **Dónde:** línea 922.
- **Cita:** «Las tácticas no añaden poder lógico: buscan un término, y la sección 14.8 mostró que ese término no existe.»
- **Problema:** la sección 14.8 (párrafo que sigue al error, hacia la línea 758) dice otra cosa, más cauta: la sección 2.7 demostró que `p ∨ ¬p` no tiene derivación con las once reglas, y de las demás construcciones de Lean afirma que «ninguna cambia la situación, aunque eso no lo demostraremos». Además, el término sí existe en Lean con axiomas (`Classical.em`, nombrado en 14.8). La frase atribuye a 14.8 una demostración que el libro declara expresamente no dar.
- **Corrección propuesta:** «…buscan un término, y la sección 14.8 explicó por qué, sin axiomas, no lo hay: con las once reglas está demostrado (sección 2.7); para el resto de Lean, afirmado sin demostración».

### T2. La proposición de 19.8 excluye al elaborador de más — media — no comprobado (argumento de diseño)

- **Dónde:** línea 1022.
- **Cita:** «No depende de ninguna táctica, del elaborador ni del Infoview: todo eso es ayuda para *encontrar* el término.»
- **Problema:** es cierto para la prueba, no para el enunciado. El tipo que el kernel comprueba es el que el elaborador ha producido a partir de lo escrito: notaciones, implícitos, instancias y coerciones. La condición «que el enunciado diga lo que crees» pasa por el elaborador, así que decir que la validez no depende de él es más fuerte de lo que es verdad, y el párrafo anuncia que va a decirlo «con precisión». La sección 15.8 es más cuidadosa.
- **Corrección propuesta:** «No depende de ninguna táctica ni del Infoview, y del elaborador solo en un punto: es él quien traduce el enunciado que escribiste al tipo que el kernel ve. Para la prueba, todo eso es ayuda para *encontrar* el término.»

### T3. «Una orden que el capítulo 14 prometió» — leve — comprobado en `14-conectivas-en-lean.md`

- **Dónde:** línea 1080.
- **Cita:** «El otro queda registrado en el teorema, y se consulta con una orden que el capítulo 14 prometió».
- **Problema:** el capítulo 14 la promete para el capítulo 21, dos veces (líneas 773 y 831: «El capítulo 21 enseña a hacer esa consulta»). El lector que recuerde aquello se la encuentra dos capítulos antes sin aviso. El registro ya lo resuelve con una fila «(mínimo)»; falta decirlo en el texto.
- **Corrección propuesta:** «…con una orden que el capítulo 14 anunció para el 21 y de la que adelantamos aquí lo imprescindible».

### T4. `constructor` sobre una disyunción avisa, además de tomar el primero — leve — comprobado con Lean

- **Dónde:** línea 399.
- **Cita:** «`constructor` no sabría cuál escoger (tomaría el primero)».
- **Problema:** es correcto, pero incompleto en v4.36.0. Lean aplica `Or.inl` y emite ``warning: Tactic `constructor` applied constructor `Or.inl`, but `Or.inr` also matches the goal``, con la sugerencia `constructor!`. El lector que lo pruebe verá un aviso que el texto no menciona.
- **Corrección propuesta:** «(tomaría el primero, `Or.inl`, y en esta versión avisa de que el otro también servía)».

### T5. Lo que se dice de `contradiction` no coincide con lo que construye ni con lo que cubre — leve — comprobado con Lean

- **Dónde:** líneas 648 y 731 (tabla).
- **Cita:** «algo imposible de forma evidente: una prueba de `False`, o una proposición junto con su negación»; tabla: «`absurd a notA`, `nomatch h` | `contradiction`».
- **Problema:** hay dos imprecisiones.
  - La enumeración se lee como exhaustiva y no lo es: también cierra `h : 1 = 2` (constructores distintos), comprobado.
  - Con `a : A` y `notA : ¬A`, `show_term contradiction` da `False.elim (notA a)`, no `absurd a notA`; con `h : False` da `absurd h (of_decide_eq_false …)`, no `nomatch h`. La sección 19.8 lo reconoce para el segundo caso, pero su primer párrafo invita a comprobar las tablas («Se puede comprobar») y esta fila no pasa la comprobación.
- **Corrección propuesta:** en la línea 648, «entre otras cosas: una prueba de `False`, o una proposición junto con su negación». En la tabla, «`False.elim (notA a)`, `False.elim h` (o equivalentes; véase 19.8)».

### T6. La definición de meta dice «proposición» y `sorryAx α` omite un argumento — leve — comprobado con Lean

- **Dónde:** líneas 74 y 1080.
- **Cita:** «Cada meta consta de un contexto de hipótesis y de una proposición por demostrar»; «`sorryAx α` fabrica un habitante de cualquier tipo `α`».
- **Problema:**
  - La sección 19.6 (línea 841) usa tácticas con meta `Nat` y dice que «se pueden usar tácticas para definir datos»; la definición en caja lo excluye.
  - El tipo impreso es `(α : Sort u_1) → Bool → α`: `sorryAx α` es todavía una función que espera un `Bool`, y el texto no dice para qué sirve ese argumento. (`#check sorryAx` lo llama `synthetic`.)
- **Corrección propuesta:** en la definición, «una proposición por demostrar (en general, un tipo del que falta un habitante; aquí serán casi siempre proposiciones)». En 19.9, «`sorryAx α b` fabrica un habitante de cualquier tipo `α` (el `Bool` es un detalle interno: distingue los `sorry` escritos a mano de los que pone Lean tras un error)».

## Código sospechoso

Sin hallazgos. Lo comprobado:

- `Cap19.lean`, `Cap19_Soluciones.lean` y `Cap19_Ejercicios.lean` compilan con `lake lean`. El primero da un único aviso, el `sorry` deliberado de `pending`; el segundo, ninguno; el tercero, solo los 16 `sorry` de las plantillas.
- Las salidas de `#print`, `show_term`, `#print axioms` y `#check @sorryAx` que imprime el texto coinciden carácter a carácter con las reales, incluidas las de `CH.or_swap`, `CH.absurd` y `t3`.
- Los mensajes de error se reprodujeron con texto y posición idénticos: `unsolved goals` (1:40 y 1:47), ``Alternative `inr` has not been provided`` (3:2), el de `witness` (2:9) y los tres del ejercicio 19.6 (3:4, 4:4, 2:2 y 4:2). Los dos mensajes de 19.2 (`apply` y `assumption`) no se volvieron a ejecutar; coinciden con los que lleva `Cap19.lean` como comentario.
- La advertencia del sangrado (línea 147) es exacta: `unsolved goals` en el `by` y después `unexpected identifier; expected command`.
- `| Or.inl a =>` en un `cases … with` se rechaza (``Invalid alternative name `Or.inl`: Expected `inl` or `inr` ``), como dice la línea 441. `exact h` tras `cases s` da `Unknown identifier` (línea 515).
- Los estados se verificaron con `trace_state`: las dos metas `mpr.a` de 19.3, el estado de `distribute`, el de `ex_and`, la etiqueta `case left` tras `apply h.1` en la solución 19.1 y la meta `(A ∨ ¬A → False) → A ∨ ¬A` de la solución 19.8.
- Un teorema que usa `pending` compila sin aviso y `#print axioms` muestra `sorryAx` (línea 1092).
- En la solución 19.8, `apply peirce` sin argumentos deja `?Q` sin resolver y una meta `case Q ⊢ Prop`, lo que respalda la frase «`apply` no podría deducir `Q`».
- Las afirmaciones auxiliares de las soluciones son ciertas: `obtain ⟨hp, _⟩ := h x` funciona (19.5), y `contradiction` sustituye a las dos últimas líneas del primer guion de 19.4.
- `#print axioms` confirma que `not_not_dne` y `em_from_peirce` no dependen de axiomas; lo que el texto llama constructivo lo es.

El único punto de las soluciones que afecta al lector es E1 (sintaxis no explicada); el código en sí es correcto.

## Otros

- **Línea 964**, «El segundo es, letra por letra, el término de la motivación». No lo es: la salida lleva `fun {A} k =>` y `Or.inr fun a => …` sin paréntesis; la motivación, `fun k => k (Or.inr (fun a => …))`. Propuesta: «es, salvo paréntesis y el `{A}` inicial, el término de la motivación». Leve.
- **Línea 333**, «`And.intro : a → b → a ∧ b`». Las minúsculas `a` y `b` son aquí proposiciones (los nombres de la biblioteca), mientras que en el bloque inmediatamente anterior `a : A` y `b : B` son pruebas. Propuesta: escribirlo con las letras del ejemplo, `A → B → A ∧ B`, o avisar del cambio. Leve.
- **Líneas 1063 y 1092**, «`declaration uses sorry`». El mensaje real de v4.36.0 es ``declaration uses `sorry` `` (con comillas invertidas), y así lo citan el capítulo 14 (línea 770) y la cabecera de `Cap19_Ejercicios.lean`. Leve.
- **Línea 145**, «que es lo que hace toda táctica por omisión». «Toda» es demasiado: dos secciones después aparecen `case`, que elige por nombre, y `<;>`, que actúa sobre varias metas. Propuesta: «casi toda táctica». Leve.
- **`revision/cap19-estados.lean`**, línea 3: dice «Ejecutar con: `lean revision/cap19-estados.lean`», mientras que `autoverificacion-19.md` usa `cd codigo && lake env lean ../revision/cap19-estados.lean`, que es lo que funciona. Archivo de trabajo, sin efecto en el libro.
