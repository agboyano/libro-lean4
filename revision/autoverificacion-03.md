# Autoverificación del capítulo 3

Archivo de trabajo; no forma parte del libro. Corresponde a `03-calculo-lambda.md`, `F-soluciones-03.md` y `codigo/cap03*.py`, `codigo/cap03*.ts`.

## 1. Orden de exposición

Tomado del registro (filas `escrito` de los capítulos 1 y 2): tipo habitado, tipo vacío, `Never`/`never`; genéricos; `tuple[A, B]`, `Callable[[A], B]`, $A \times B$, $A \to B$; `swap`, `compose`, `pick_left`/`pick_right`, `twice`; trampas y pacto (1.5); regla de inferencia, juicio, contexto, $\Gamma$, $\vdash$, derivación en árbol y en lista (2.2–2.3); convenio «$\to$ asocia a la derecha» (2.2); las once reglas y la noción de rodeo (2.5, 2.7), solo como término de comparación; ejercicio 1.1 (habitante de `Callable[[Never], bool]`). `Any`/`any` solo estaban nombrados en 1.5 («desactivan la comprobación»): en 3.3 se usan una vez con esa misma frase y se dice de dónde se importa `Any`.

Nuevo, con el lugar donde se explica (siempre antes del primer uso o en la misma frase):

| Término o símbolo | Dónde |
|---|---|
| función anónima, `lambda`, función flecha; parámetro, cuerpo, llamada | 3.1 |
| currificación, aplicación parcial; `Callable` anotando la variable | 3.1 |
| término, variable, abstracción, $\lambda$, aplicación por yuxtaposición; convenios de paréntesis | 3.2 «Términos» |
| números y `+` en los ejemplos sin tipos («adornos») | 3.2, último párrafo de «Términos» |
| ligar, variable ligada/libre, término cerrado | 3.2 |
| α-equivalencia | 3.2 |
| sustitución $e[x := s]$, captura | 3.2 |
| redex, β-reducción, $\leadsto$, $\twoheadrightarrow$ | 3.3 (definición) |
| forma normal, normalizar, resultado | 3.3 |
| confluencia; estrategia | 3.3 |
| $\Omega$ | 3.3 |
| tipo simple, tipo base, tipo función | 3.4 |
| contexto de tipado, declaración, juicio de tipado | 3.4 |
| (Var), (Abs), (App); derivación de tipado; bien tipado | 3.4 |
| hipótesis con nombre; habitante como término cerrado | 3.4 |
| función flecha genérica `<A>(x: A) => …` | 3.4, bajo el bloque |
| producto, par $\langle e_1, e_2 \rangle$, $\pi_1$, $\pi_2$ | 3.5 |
| suma, $\mathsf{in}_1$, $\mathsf{in}_2$, $\mathsf{case}$, rama | 3.5 |
| `Either`, campo `tag`, `switch`; `@dataclass`, clases genéricas `Left[A]`, `match` con patrón de clase | 3.5, párrafo antes y después de los bloques |
| unit $\mathbf{1}$, $\langle\rangle$; vacío $\mathbf{0}$, $\mathsf{absurd}$ | 3.5 |
| sustitución (tipado), preservación, normalización fuerte, formas canónicas | 3.6 |
| `type SelfFn…` (tipo definido en función de sí mismo) | 3.6, advertencia; la instrucción `type` de Python se explica en el ejercicio 3.8 |

Puntos que un revisor debería mirar: (a) en 3.1 se escribe $\mathsf{int} \to \mathsf{int} \to \mathsf{int}$ antes de definir los tipos simples (3.4); se apoya en la notación $A \to B$ del capítulo 1. (b) El bloque de TypeScript de las sumas usa `type Either<A, B> = …` (alias de tipo) y `switch`, y el de Python `@dataclass(frozen=True)`; se han tratado como conocimiento «de usuario» con una frase de explicación, no con detalle. (c) Las referencias hacia delante («la sección 3.6 demuestra…», «el capítulo 4 vuelve sobre…») son anuncios, no usos.

## 2. Lean

No hay código Lean (Parte I, decisión F3). No se ha creado ningún `Cap03*.lean` ni se ha tocado `lakefile.toml`. No hay `-- VERIFICAR:`, ni `sorry`, ni nombres de biblioteca.

## 3. Python y TypeScript

Ejecutado, con Python 3.13.18, mypy 2.3.1, pyright 1.1.414, TypeScript 6.0.2 y Node 22.23.5:

| Archivo | `mypy --strict` | `pyright` | `tsc --strict --noEmit --target es2022` |
|---|---|---|---|
| `cap03.py` / `cap03.ts` | sin errores | 0 errores, 0 avisos | sin errores |
| `cap03_ejercicios.py` / `.ts` | sin errores | 0 errores, 0 avisos | sin errores |
| `cap03_soluciones.py` / `.ts` | sin errores | 0 errores, 0 avisos | sin errores |

- `cap03.py`, `cap03_soluciones.py` y las versiones compiladas de los dos `.ts` se han ejecutado; las salidas coinciden con los comentarios (`# 3`, `// ababab`, etc.).
- Mensajes de error: los dos bloques `text` de 3.4 vienen de ejecuciones reales (mypy y tsc sobre la función descomentada). El mensaje de tsc tiene una segunda línea («`'A' could be instantiated with an arbitrary type…`») que el texto omite. `RecursionError: maximum recursion depth exceeded` y `RangeError: Maximum call stack size exceeded` se han obtenido ejecutando `self_apply(self_apply)` y `omega_int()` en ambos lenguajes.
- Los bloques que fallan a propósito están comentados en los archivos tras `ERROR ESPERADO`.
- Un script comprueba que los 22 bloques `python`/`typescript` del capítulo y los 8 de las soluciones aparecen literalmente en los archivos de código (descomentados o comentados), y que cada línea de los bloques `text` figura en un comentario `ERROR ESPERADO`.
- Hallazgo: mypy y pyright rechazan `return` en una función `-> Never`, así que la variante «Ω con tipo `Never`» del ejercicio 3.8 solo existe en TypeScript (`omegaNever`); la solución lo dice.

Lo que se ha comprobado en lugar de compilar, para la parte formal:

- **LaTeX.** `check.js` del capítulo 2 (MathJax 3, sin `noerrors`/`noundefined`): 501 fórmulas en el capítulo, 211 en las soluciones, 137 en el registro; 0 errores, sin `|` ni `\\` dentro de fórmulas, sin `$` pegados a letras, sin HTML. Detectó de verdad un error (una llave de más en los árboles de `pick_left`/`pick_right`), ya corregido. No se han usado `\{`, `\}` ni `^*` (GitHub los estropea). No se ha visto el resultado en GitHub; el árbol de $\lambda f.\, \lambda x.\, f\ x$ y la pareja de árboles de 3.4 son anchos.
- **Reducciones y tipos.** Un intérprete escrito para la ocasión (Python, ~200 líneas: analizador, sustitución sin captura, reducción del redex más exterior, inferencia de tipos por unificación con comprobación de tipos infinitos) confirma todas las cadenas de reducción del capítulo y de las soluciones (incluidos el número y el orden de los pasos de `swap` y del ejercicio 3.6), los tipos atribuidos a cada término y que $\lambda x.\, x\ x$, $\Omega$, $\langle\rangle\ \langle\rangle$ y $\lambda x.\, \pi_1\, (\mathsf{in}_1\, x)$ no tienen tipo. Está en el directorio temporal, no en el libro.
- **Derivaciones en lista** (`swap`, y en las soluciones `compose`, `curry`, `uncurry`, `or_swap`): revisadas a mano contra las reglas y contra las listas del capítulo 2, línea por línea. No hay verificador automático para ellas, a diferencia del capítulo 2.

## 4. Motivación, ejemplo trabajado, advertencia, ejercicios

- Motivación: sección «Motivación: el lenguaje más pequeño posible» (las deudas de los capítulos 1 y 2; por qué hace falta un lenguaje de once reglas).
- Ejemplo trabajado completo: `swap` en 3.5 (derivación de tipado en lista y reducción en tres pasos); antes, los árboles de la identidad y de $\lambda f.\, \lambda x.\, f\ x$ en 3.4.
- Advertencias: captura de variables (3.2); término frente a tipo y los dos puntos del juicio (3.4); los tipos de Python y TypeScript no son simples (3.6).
- Ejercicios: nueve (tres ★, cuatro ★★, dos ★★★), todos con solución; el 3.5 y el 3.8 tienen plantilla y solución en código.

## 5. Analogías y resultados formales

Resultados formales: las definiciones (término, ligadura, α-equivalencia, sustitución, reducción, forma normal, tipos, juicios) y las once reglas; confluencia (3.3, «enunciado sin demostración», Church y Rosser 1936); sustitución para el tipado (3.6, con la idea de la prueba); preservación de tipos y normalización fuerte (3.6, «enunciado sin demostración»); $\lambda x.\, x\ x$ y $\Omega$ no están bien tipados (3.6, demostrado); formas canónicas (3.6, enunciada; demostración en la solución del ejercicio 3.9); $\mathbf{0}$ no tiene habitantes y un término cerrado de tipo suma se reduce a una inyección (3.6, demostrados a partir de los anteriores); la conversa no tiene habitante en la instancia $A := \mathbf{0}$, $B := \mathbf{1}$ (ejercicio 3.9).

Analogías o afirmaciones informales, marcadas como tales: la tabla cálculo lambda / Python / TypeScript de 3.2 (traducción, no definición); «piensa en los tipos base como en `int`»; `case_of` «es» el término $\mathsf{case}$; «el cálculo sin tipos expresa todo lo computable» (afirmado con atribución a Turing, sin desarrollo); el parecido con el capítulo 2, que se señala cuatro veces como «observación» y se remite al capítulo 4 sin enunciar la correspondencia.

Dudas técnicas honestas: (a) el sistema es «a la Curry» (abstracciones sin anotar; un término tiene muchos tipos). Con sumas y sin anotaciones, $\mathsf{in}_1\, e$ tampoco tiene tipo único; es coherente con todo lo que se afirma, pero un especialista podría preferir la versión «a la Church». (b) Confluencia y normalización fuerte se afirman para el cálculo ampliado con las cinco reglas β y **sin** conversiones permutativas ni reglas η; es cierto, pero conviene que lo confirme un revisor. Consecuencia: hay formas normales abiertas «atascadas» (un $\mathsf{case}$ sobre una variable dentro de una proyección), cosa que el texto no menciona; la proposición de formas canónicas solo habla de términos cerrados, donde no ocurre. (c) La atribución «Tait, 1967» para la técnica de la normalización fuerte es la habitual, dicha de forma laxa. (d) «Reducir no crea variables libres» se usa sin demostrar.

## 6. Pasaje más difícil

La definición de sustitución con su condición de no captura (3.2) y, sobre todo, la regla (Case) con sus dos ligaduras y la regla de reducción correspondiente (3.5). Ambas llevan ejemplo inmediato y, la primera, una comprobación en Python y TypeScript. La demostración de que $\Omega$ no tiene tipo es corta pero exige leer las reglas «hacia atrás»; se apoya en «el término dicta la derivación», introducido en 3.4. Todo es comprensible sin fuentes externas; lo único que se pide aceptar sin prueba son los tres teoremas enunciados.

## 7. Formato

Sin HTML (comprobado por script). Un solo `#`; secciones `## 3.1`–`## 3.6`; subsecciones `###`; ningún `####`. 24 bloques de código, todos cerrados y etiquetados (`python`, `typescript`, `text`). Cajas `> **Definición (…).**`, etc. Hay fórmulas `$$` y listas dentro de cajas `>`, como en el capítulo 2. Enlaces relativos a `01`, `02`, `04` y a las soluciones.

Longitud: 9.400 palabras según `wc` con todo; 8.900 sin los bloques de código; unas 7.300 si cada fórmula en línea cuenta como una palabra y se descartan las fórmulas en bloque. La prosa está dentro del objetivo de 8.000; el recuento bruto lo supera por las fórmulas y las tablas de reglas.

## 8. `#eval` y programas

No aplica (Parte I).

## Desviaciones del plan y avisos para capítulos posteriores

1. **Letras de los tipos.** PLAN.md y el registro planificado escribían el juicio como $\Gamma \vdash e : \tau$. Se ha escrito $\Gamma \vdash e : A$, con $A, B, C$ para tipos cualesquiera y $p, q, r$ para tipos base, es decir, exactamente las letras de las fórmulas del capítulo 2. La sustitución se escribe $e[x := s]$ y la β-reducción $(\lambda x.\, e_1)\ e_2 \leadsto e_1[x := e_2]$ (el registro planificado usaba $v$ para el argumento).
2. **Superposición con el capítulo 2, lista para el capítulo 4.** Mismas letras, mismo orden de premisas, mismos subíndices:

   | Capítulo 2 | Capítulo 3 | Término |
   |---|---|---|
   | (Hip) | (Var) | $x$ |
   | ($\to\text{I}$) | (Abs) | $\lambda x.\, e$ |
   | ($\to\text{E}$) | (App) | $e_1\ e_2$ |
   | ($\land\text{I}$) | (Par) | $\langle e_1, e_2 \rangle$ |
   | ($\land\text{E}_1$), ($\land\text{E}_2$) | ($\text{Proy}_1$), ($\text{Proy}_2$) | $\pi_1\, e$, $\pi_2\, e$ |
   | ($\lor\text{I}_1$), ($\lor\text{I}_2$) | ($\text{Iny}_1$), ($\text{Iny}_2$) | $\mathsf{in}_1\, e$, $\mathsf{in}_2\, e$ |
   | ($\lor\text{E}$) | (Case) | $\mathsf{case}\ e\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow e_1;\ \mathsf{in}_2\, y \Rightarrow e_2$ |
   | ($\top\text{I}$) | (Unit) | $\langle\rangle$ |
   | ($\bot\text{E}$) | (Absurd) | $\mathsf{absurd}\ e$ |

   Borrando de cada regla de 3.5 los términos y los nombres de variable, y leyendo $\times, +, \mathbf{1}, \mathbf{0}$ como $\land, \lor, \top, \bot$, queda literalmente la regla del capítulo 2. La tabla «construir / usar» de 3.5 tiene la misma disposición que la tabla «introducción / eliminación» de 2.5. En el capítulo 3 **no** se usan las palabras «introducción» y «eliminación» para las reglas de tipado: se dice «construir» y «usar». El capítulo 4 puede hacer la identificación.
3. **La correspondencia no se enuncia.** El texto señala el parecido como observación en 3.4 (árboles), 3.5 (once reglas, redex frente a rodeo), 3.6 (proposición de sustitución, formas canónicas frente a la proposición de 2.7) y en el ejercicio 3.4, y lo remite siempre al capítulo 4. La solución del ejercicio 3.4 sí describe el diccionario Var/Hip, Abs/$\to$I… para tres ejemplos concretos, sin generalizar.
4. **Contextos con nombre.** 3.4 («Hipótesis con nombre») dice expresamente que $x : A,\ y : A$ son dos declaraciones distintas mientras que en el capítulo 2 $A, A$ era $A$, y lo enlaza con `pick_left`/`pick_right`. Consecuencia para el capítulo 4: la deducción natural con contextos-conjunto tiene *una* derivación de $A \to A \to A$ y el cálculo tiene *dos* términos; la correspondencia exacta es entre términos y derivaciones con hipótesis etiquetadas. Conviene decirlo allí.
5. **Ejemplos con nombre ya escritos como términos.** `swap` (3.5, con derivación y reducción), `curry` y `uncurry` (3.5; derivaciones en la solución 3.4), `compose` (ejercicio 3.4), `or_swap` (ejercicio 3.6), $\lambda f.\, \lambda x.\, f\ x$ (3.4; el texto no lo llama `modus_ponens`, pero remite a su árbol), $\lambda x.\, \mathsf{absurd}\ x$ (3.5). No están como términos `contrapositive` (basta `compose` con $C := \mathbf{0}$; el ejercicio 3.7.6 da $(A \to \mathbf{0}) \to A \to B$) ni nada sobre la negación: el capítulo 3 no menciona $\lnot$.
6. **El ejemplo de rodeo de 2.7.** La reducción de `swap` sobre $\langle x, y \rangle$ en 3.5 (un paso de función que crea dos redex de producto, y dos pasos de producto) es, paso a paso, la eliminación de rodeos de 2.7 («aplicar `swap` al par formado con las hipótesis $A$ y $B$»). Se ha hecho con variables $x : A$, $y : B$ para que el capítulo 4 pueda superponer las tres derivaciones de 2.7 con los cuatro términos de la cadena. El capítulo 3 no hace esa superposición.
7. **Código en Python y TypeScript que el capítulo 4 debería reutilizar o tener en cuenta.**
   - Sumas: `Left[A]`, `Right[B]` (clases de datos congeladas con campo `value`), `case_of`; en TypeScript `Either<A, B>` con `tag: "left"`/`"right"` y `caseOf`. Son los nombres que pide el encargo para el capítulo 4. Aquí están en versión mínima: no se explica por qué `A | B` sin etiqueta es un mal modelo, ni `assert_never`, ni la rama `never`. En Python no se ha definido un alias `Either` (se escribe `Left[A] | Right[B]` en la firma).
   - `absurd` no se ha escrito en ningún lenguaje (se respeta el hallazgo de PLAN.md: se decide compilando en el capítulo 4).
   - `curry`, `uncurry`, `compose`, `modus_ponens`, `or_swap`, `contrapositive` **no** se han escrito en Python ni TypeScript; quedan para el capítulo 4. Sí existen `add_curried`, `pick_left_curried`, `pick_right_curried` y, en ejercicios, `flip_curried`, `apply_to`, `share`.
   - `Any`/`any` se usan una vez (3.3) para la autoaplicación. Los tipos recursivos (`type SelfFn[B] = Callable[[SelfFn[B]], B]`) dan una «prueba falsa» sin `Any`, sin `cast`, sin excepciones y sin que ninguna función se llame por su nombre (ejercicio 3.8, verificado en los tres verificadores). El capítulo 4 (4.7) puede citarla como una trampa más o usarla como ejemplo.
8. **Conceptos adelantados o añadidos respecto al plan** (reflejados en el registro): currificación y aplicación parcial (3.1; el registro la tenía en 4.3 y en 7.3, que pueden remitir aquí: la fila de 4.3 sigue `planificado` para `curry`/`uncurry` en código); confluencia (3.3, enunciada); «habitante» como término cerrado (3.4); formas canónicas y «$\mathbf{0}$ no tiene habitantes» (3.6); definición de «método» de BHK (3.6, saldando la promesa de 2.1). El plan ponía «por qué $\Omega$ no tiene tipo» en 3.6 y ahí está, con demostración.
9. **Para el capítulo 4 (consistencia y totalidad).** 3.6 ya demuestra, a partir de los teoremas enunciados, que no hay término cerrado de tipo $\mathbf{0}$: es la mitad computacional de la consistencia de 2.7. «Lenguaje total» sigue sin definirse con precisión (pendiente en 4.7); aquí solo se dice que todo término bien tipado termina. La proposición de 1.4 («firma habitada ⇒ tautología») no se ha demostrado; el ejercicio 3.9.3 prueba el caso de la conversa.
10. **Para el capítulo 5.** «Un programa de tipo suma decide» (3.6) es la versión computacional de la propiedad de la disyunción del ejercicio 2.9.
11. **Para el capítulo 7.** La estrategia de evaluación se menciona en 3.3 sin el nombre «evaluación estricta»; la currificación y `f a b` como `(f a) b` ya están explicadas con la notación del cálculo.
12. **Otros archivos.** No se ha tocado PLAN.md, README.md ni ningún otro capítulo. En REGISTRO.md solo se han sustituido las diez filas planificadas del capítulo 3 (ahora veintiocho, todas `escrito`). Una discrepancia menor en PLAN.md: el título de 3.2 incluye «α-equivalencia» y el del capítulo usa «Sintaxis, ligadura y sustitución» (la α-equivalencia es una subsección).
