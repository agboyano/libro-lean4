# REGISTRO.md — Registro de conceptos

Archivo de trabajo; no forma parte del libro. Es la única fuente de verdad sobre lo que el lector ya sabe.

**Cómo leerlo.** Una fila con estado `escrito` significa que el concepto está explicado en el capítulo y sección indicados, y puede usarse a partir de ahí. Una fila `planificado` es solo una reserva de sitio: el concepto **no** está explicado todavía y no puede darse por sabido. La sección es orientativa mientras el estado sea `planificado`; al entregar cada capítulo se sustituyen sus filas por las definitivas («Registro actualizado»).

**Explicaciones en dos tiempos.** Algunos conceptos tienen dos filas: una «(mínimo)», con lo que el lector sabe tras la primera aparición, y otra completa. Entre ambas solo puede usarse lo que dice la fila mínima.

## Conocimientos que se asumen (no se explican en el libro)

Programación imperativa y orientada a objetos; Python y TypeScript a nivel de usuario, con anotaciones de tipos básicas; estructuras de datos, algoritmos y recursión; inducción matemática informal; lógica proposicional con tablas de verdad; conjuntos, funciones y relaciones; uso de una terminal.

## Parte I

| Concepto | Cap./sección | Definición en una línea | Estado |
|---|---|---|---|
| habitante; tipo habitado (inhabited type) | 1.2 | Valor de un tipo; tipo con al menos un valor | escrito |
| tipo vacío (empty type), `Never`/`never` | 1.2 | Tipo sin habitantes; sirve para anotar funciones que no devuelven | escrito |
| función genérica; parámetro o variable de tipo | 1.1 | Función cuya firma menciona tipos que elige quien la llama; `def f[A, B]`, `function f<A, B>` | escrito |
| verificador de tipos: mypy, pyright, tsc; `--strict` | 1.1 | Herramienta que comprueba los tipos sin ejecutar | escrito |
| `tuple[A, B]`, `[A, B]`, $A \times B$ | 1.1–1.2 | Tipo de los pares | escrito |
| `Callable[[A], B]`, `(a: A) => B`, $A \to B$ | 1.2 | Tipo de las funciones de `A` en `B`; sus habitantes son funciones | escrito |
| firma como enunciado; evidencia | 1.3 | Leer una firma genérica como proposición y su implementación como demostración (analogía, por ahora) | escrito |
| diccionario provisional | 1.3 | Par ↔ conjunción, función ↔ implicación, habitado ↔ demostrable | escrito |
| tautología | 1.3 | Enunciado verdadero en todas las filas de su tabla de verdad (se recuerda, no se define) | escrito |
| `swap`, `first`, `identity`, `compose` | 1.1, 1.3 | Conmutatividad de ∧, proyección, $A \to A$, transitividad de → | escrito |
| `pick_left`/`pick_right`; `zero_times`, `once`, `twice` | 1.4 | Firmas con varios e infinitos habitantes | escrito |
| falacia de la conversa, `converse` | 1.4 | $(A \to B) \to (B \to A)$: firma sin habitantes | escrito |
| firma habitada ⇒ tautología | 1.4 | Enunciada sin demostración, para pares y funciones y sin trampas; el recíproco es falso (anunciado) | escrito |
| trampas: `raise`/`throw`, recursión sin fin | 1.5 | Permiten «implementar» cualquier firma; `cast` y `as any` solo en el ejercicio 1.7 | escrito |
| pacto de no hacer trampas | 1.5 | Convenio de la Parte I: sin excepciones, sin no terminación, sin vías de escape | escrito |
| lenguaje total (informal) | 1.5 | Toda función termina y devuelve resultado en todos los casos; definición precisa pendiente (4.7) | escrito |
| modus ponens como `apply` (solo ejercicio) | Ej. 1.4 | Aparece en un ejercicio; no puede darse por sabido | escrito |
| nota histórica: Brouwer, Heyting, Kolmogórov, Gentzen, Church, Curry, Howard | 1.6 | Un párrafo; BHK solo nombrada | escrito |
| interpretación BHK; prueba (informal) | 2.1 | Explicación informal de cada conectiva por lo que cuenta como prueba suya; «método» sin precisar hasta el cap. 3 | escrito |
| $\top$, $\bot$ como fórmulas | 2.1 | Verdadero (siempre se cumple) y falso (nunca); reglas en 2.4 y 2.5 | escrito |
| fórmula, letra proposicional, esquema | 2.2 | Letras $p, q, r$; $\top$, $\bot$; $A \land B$, $A \lor B$, $A \to B$. $A, B, C$ son fórmulas cualesquiera. $\to$ asocia a la derecha y liga menos que $\land$, $\lor$ | escrito |
| regla de inferencia; premisa, conclusión | 2.2 | Fracción: premisas sobre la barra, conclusión debajo, nombre a la derecha | escrito |
| juicio $\Gamma \vdash A$, contexto, hipótesis | 2.2 | «De las hipótesis $\Gamma$ se deriva $A$»; el contexto es un conjunto (sin orden ni repeticiones); $\Gamma, A$; $A \in \Gamma$ | escrito |
| deducción natural; derivación, árbol de derivación; derivable, demostrable | 2.2 | Sistema de once reglas sobre juicios; árbol de usos correctos de reglas; $A$ demostrable si $\vdash A$ es derivable | escrito |
| regla (Hip) | 2.2 | Si $A \in \Gamma$, entonces $\Gamma \vdash A$ | escrito |
| distinción $\to$ / $\vdash$ / barra | 2.2 | Conectiva dentro de fórmulas / juicio / relación entre juicios | escrito |
| regla de introducción / de eliminación | 2.3 | Cómo se prueba una conectiva / cómo se usa | escrito |
| ($\to\text{I}$), descarga de hipótesis | 2.3 | De $\Gamma, A \vdash B$ se obtiene $\Gamma \vdash A \to B$; $A$ deja de estar pendiente | escrito |
| modus ponens ($\to\text{E}$) | 2.3 | De $\Gamma \vdash A \to B$ y $\Gamma \vdash A$ se obtiene $\Gamma \vdash B$ | escrito |
| derivación en lista numerada | 2.3 | Una línea por juicio, con la regla y las líneas que usa como premisas | escrito |
| debilitamiento (weakening) | 2.3 | Si $\Gamma \vdash A$ es derivable, también $\Gamma, B \vdash A$ | escrito |
| $\land$, $\lor$, $\top$ (reglas); razonamiento por casos | 2.4 | ($\land\text{I}$), ($\land\text{E}_1$), ($\land\text{E}_2$), ($\lor\text{I}_1$), ($\lor\text{I}_2$), ($\lor\text{E}$), ($\top\text{I}$); $\top$ no tiene eliminación | escrito |
| $\bot$, ex falso quodlibet ($\bot\text{E}$) | 2.5 | Falso no tiene introducción; de $\Gamma \vdash \bot$ se obtiene $\Gamma \vdash A$ | escrito |
| negación $\lnot A$ | 2.5 | Abreviatura de $A \to \bot$; sin reglas propias. Suponer $\lnot A$ y llegar a $\bot$ solo da $\lnot\lnot A$ | escrito |
| lógica proposicional intuicionista (nombre) | 2.5 | El sistema de las once reglas; su estudio frente a la clásica queda para el cap. 5 | escrito |
| equivalencia $A \leftrightarrow B$ | 2.6 | Abreviatura de $(A \to B) \land (B \to A)$ | escrito |
| derivaciones de `modus_ponens`, `swap`, `or_swap`, `absurd`, `curry`, `uncurry`, `compose`, `contrapositive` | 2.3, 2.5, 2.6 | Los ejemplos con nombre como derivaciones; `compose` en forma currificada; `contrapositive` es `compose` con $C := \bot$ | escrito |
| búsqueda de una derivación hacia atrás | 2.6 | Introducción de la conectiva principal primero; después, eliminaciones sobre las hipótesis | escrito |
| corrección respecto de las tablas de verdad | 2.6 | Si $\Gamma \vdash A$ es derivable, $A$ es verdadera en toda fila que hace verdaderas a las hipótesis; demostrable ⇒ tautología | escrito |
| tercero excluido (mínimo); lógica clásica (nombrada) | 2.6 | $A \lor \lnot A$ es tautología pero no es derivable para una letra; la clásica lo añade como regla | escrito |
| premisa principal; rodeo (detour) | 2.7 | Introducción seguida de la eliminación de la misma conectiva, sobre la premisa que la contiene | escrito |
| sustitución (de una hipótesis por su derivación) | 2.7 | Si $\Gamma, A \vdash B$ y $\Gamma \vdash A$ son derivables, $\Gamma \vdash B$ también | escrito |
| normalización de derivaciones (enunciado); derivación sin rodeos | 2.7 | Toda derivación se transforma en una sin rodeos; sin hipótesis, esta termina en una introducción | escrito |
| consistencia (mínimo) | 2.7 | $\vdash \bot$ no es derivable; no todo se puede demostrar | escrito |
| función anónima; `lambda`, función flecha | 3.1 | Función sin nombre, usable como valor; parámetro, cuerpo, llamada | escrito |
| currificación (currying); aplicación parcial | 3.1 | Función de varios argumentos como función de uno que devuelve otra función; `f(a)(b)`, $A \to B \to C$. `curry`/`uncurry` en Python y TypeScript siguen pendientes (4.3) | escrito |
| cálculo lambda; término: variable, abstracción $\lambda x.\, e$, aplicación $e_1\ e_2$ | 3.2 | Sintaxis; la aplicación asocia a la izquierda y el cuerpo de una $\lambda$ llega tan lejos como puede; $e$, $s$ son términos cualesquiera | escrito |
| variable ligada / libre; término cerrado | 3.2 | Una $\lambda x$ liga las $x$ de su cuerpo; cerrado = sin variables libres | escrito |
| α-equivalencia | 3.2 | Renombrar variables ligadas no cambia el término; los términos α-equivalentes se consideran iguales | escrito |
| sustitución $e[x := s]$; captura de variables | 3.2 | Reemplazar las apariciones libres de $x$ por $s$, renombrando ligadas para no capturar | escrito |
| redex; β-reducción; $\leadsto$, $\twoheadrightarrow$ | 3.3 | $(\lambda x.\, e_1)\ e_2 \leadsto e_1[x := e_2]$, en cualquier lugar del término; un paso / cero o más pasos | escrito |
| forma normal; normalizar; estrategia de reducción | 3.3 | Término sin redex; reducir hasta llegar a él; Python y TypeScript reducen primero el argumento y nunca bajo una función | escrito |
| confluencia (enunciado) | 3.3 | Church-Rosser: dos reducciones del mismo término pueden reunirse; la forma normal, si existe, es única | escrito |
| $\Omega$ | 3.3 | $(\lambda x.\, x\ x)\ (\lambda x.\, x\ x)$ se reduce a sí mismo; sin forma normal. El cálculo sin tipos expresa todo lo computable (solo afirmado) | escrito |
| `Any`/`any` (mínimo) | 3.3 | Usados una vez para escribir la autoaplicación: «apagan el verificador». Su papel como trampa sigue pendiente (4.7) | escrito |
| tipo simple; tipo base $p, q, r$; tipo función $A \to B$ | 3.4 | Tipos del cálculo; $A, B, C$ son tipos cualesquiera (mismas letras que las fórmulas del cap. 2, no $\tau$) | escrito |
| contexto de tipado, declaración $x : A$; juicio de tipado $\Gamma \vdash e : A$ | 3.4 | Lista de variables distintas con su tipo; «en el contexto $\Gamma$, $e$ tiene tipo $A$» | escrito |
| reglas (Var), (Abs), (App); derivación de tipado; término bien tipado | 3.4 | Reglas del cálculo lambda simplemente tipado, con las letras y el orden de premisas de (Hip), ($\to\text{I}$), ($\to\text{E}$); bien tipado = algún juicio derivable | escrito |
| el término dicta la derivación; un término, muchos tipos | 3.4 | Una regla por forma de término; $\lambda x.\, x : A \to A$ para todo $A$ (esquema, como una función genérica) | escrito |
| hipótesis con nombre | 3.4 | $x : A,\ y : A$ son dos declaraciones distintas (en el cap. 2, $A, A$ era $A$); $\lambda x.\, \lambda y.\, x$ y $\lambda x.\, \lambda y.\, y$ son `pick_left` y `pick_right` currificadas | escrito |
| habitante de un tipo (preciso) | 3.4 | Término cerrado $e$ con $\vdash e : A$ derivable | escrito |
| producto $A \times B$: $\langle e_1, e_2 \rangle$, $\pi_1$, $\pi_2$ | 3.5 | Reglas (Par), ($\text{Proy}_1$), ($\text{Proy}_2$); $\pi_1\, \langle e_1, e_2 \rangle \leadsto e_1$, ídem $\pi_2$ | escrito |
| suma $A + B$: $\mathsf{in}_1$, $\mathsf{in}_2$, $\mathsf{case}$; rama | 3.5 | Reglas ($\text{Iny}_1$), ($\text{Iny}_2$), (Case) con premisas en el orden examinado, rama izquierda, rama derecha; $\mathsf{case}$ sobre una inyección se reduce a la rama correspondiente con sustitución | escrito |
| `Left`, `Right`, `Either`, `case_of`/`caseOf` (mínimo) | 3.5 | Suma en Python (dos clases de datos genéricas, `match` con patrón de clase) y TypeScript (campo `tag`, `switch`). Por qué hace falta la etiqueta, exhaustividad, `assert_never`: pendiente (4.4) | escrito |
| unit $\mathbf{1}$, $\langle\rangle$; vacío $\mathbf{0}$, $\mathsf{absurd}$ | 3.5 | Reglas (Unit) y (Absurd); sin reglas de reducción; $\lambda x.\, \mathsf{absurd}\ x : \mathbf{0} \to A$. `absurd` en Python/TS: pendiente (cap. 4) | escrito |
| las once reglas de tipado; las cinco reglas de reducción | 3.5 | Tabla construir/usar por tipo; redex = uso aplicado a una construcción del mismo tipo; β-reducción nombra las cinco | escrito |
| `swap`, `curry`, `uncurry` como términos | 3.5 | $\lambda p.\, \langle \pi_2\, p, \pi_1\, p \rangle$ con su derivación en lista y la reducción de `swap` sobre $\langle x, y \rangle$ (un paso de función, dos de producto); `compose` y `or_swap` en los ejercicios 3.4 y 3.6 | escrito |
| sustitución (tipado); preservación de tipos (enunciado) | 3.6 | Si $\Gamma, x : A \vdash e : B$ y $\Gamma \vdash s : A$, entonces $\Gamma \vdash e[x := s] : B$; reducir no cambia el tipo | escrito |
| normalización fuerte (enunciado) | 3.6 | Toda secuencia de reducciones de un término bien tipado es finita; con la confluencia, forma normal única | escrito |
| $\Omega$ no está bien tipado; tipos definidos en función de sí mismos | 3.6 | Demostrado: $x\ x$ exigiría $C = C \to B$. Los tipos recursivos de Python/TS sí lo admiten (advertencia y ejercicio 3.8) | escrito |
| formas canónicas; $\mathbf{0}$ no tiene habitantes | 3.6 | Un término cerrado, normal y bien tipado es una construcción; no hay términos cerrados de tipo $\mathbf{0}$; uno de tipo suma se reduce a una inyección | escrito |
| «método» de BHK, definición | 3.6 | Término bien tipado de tipo función | escrito |
| borrado; traducción tipos ↔ fórmulas | 4.1 | Suprimir de un juicio de tipado el término y los nombres de variables y leer $\times, +, \mathbf{1}, \mathbf{0}$ como $\land, \lor, \top, \bot$; cada regla de tipado se convierte en la regla lógica de su fila (Var en Hip, Abs en $\to\text{I}$, App en $\to\text{E}$, Par en $\land\text{I}$, las proyecciones en $\land\text{E}_1$ y $\land\text{E}_2$, las inyecciones en $\lor\text{I}_1$ y $\lor\text{I}_2$, Case en $\lor\text{E}$, Unit en $\top\text{I}$, Absurd en $\bot\text{E}$) | escrito |
| término de prueba (proof term) | 4.1 | El término que resulta de anotar una derivación lógica; la escribe entera en un renglón. Los nombres `swap`, `compose`… designan también sus términos | escrito |
| correspondencia de Curry-Howard (teorema) | 4.1 | Para la deducción natural del cap. 2 y el cálculo del cap. 3: juicio de tipado derivable ⇒ su borrado derivable; juicio lógico derivable ⇒ hay un término; rodeos = redex. Demostrable ⟺ habitado. «Proposiciones = tipos, pruebas = programas, normalizar = evaluar». No habla de Python/TS, ni de la lógica clásica, ni de ∀/∃ | escrito |
| hipótesis etiquetadas; lo que el borrado pierde | 4.1 | El borrado confunde $\lambda x.\, \lambda y.\, x$ con $\lambda x.\, \lambda y.\, y$; los términos corresponden a derivaciones cuyas hipótesis llevan etiqueta | escrito |
| tipo habitado en el cálculo ⇒ tautología (corolario) | 4.1 | Demostración de la proposición de 1.4: teorema (parte 1) más corrección (2.6). El recíproco es falso: $p + (p \to \mathbf{0})$ no tiene habitantes | escrito |
| tabla de correspondencias | 4.2 | Doce filas con ejemplo: → / función, modus ponens / aplicación, ∧ / producto, ∨ / suma, ⊤ / unit (`None`, `null`), ⊥ / vacío, ex falso / `absurd`, ¬A / A → vacío, currificación, composición, ∀ / Π, ∃ / Σ. Filas 1–10: teorema y consecuencias; columnas Python/TS: ilustraciones | escrito |
| cuantificadores ∀, ∃; testigo; lectura BHK | 4.2 | Prueba de ∀: método que da una prueba de $P(x)$ para cada $x$; de ∃: un testigo con una prueba de $P$ sobre él. Solo informal | escrito |
| ∀ ↔ Π, ∃ ↔ Σ (informal); tipos dependientes (mínimo) | 4.2 | Función cuyo tipo de resultado depende del valor del argumento; par cuyo segundo tipo depende de la primera componente; → y × son los casos sin dependencia. Python/TS no pueden expresarlos: los genéricos cuantifican sobre tipos, no sobre valores. Desarrollo en 16 y 17 | escrito |
| normalización = evaluación | 4.3 | Las tres derivaciones de 2.7 anotadas son los términos de la reducción de `swap` de 3.5; rodeo de → = redex de función, rodeos de ∧ = redex de producto; derivación sin rodeos = forma normal | escrito |
| diccionario de nociones cap. 2 ↔ cap. 3 | 4.3 | hipótesis/variable, descarga/ligadura, introducción/construcción, eliminación/uso, sustitución, rodeo/redex, normalización/normalización fuerte, consistencia/$\mathbf{0}$ vacío, propiedad de la disyunción/suma que decide | escrito |
| `modus_ponens`, `swap`, `curry`, `uncurry`, `compose`, `trivial` en Python y TypeScript | 4.4 | Transcripción de los términos de prueba; varios parámetros se leen como hipótesis sucesivas; `Callable[[tuple[A, B]], C]` frente a `Callable[[A, B], C]`. En TypeScript, camelCase (`modusPonens`) | escrito |
| unión discriminada; `Either` (alias en Python con `type`); por qué `A \| B` no es ∨ | 4.5 | Suma con etiqueta (`Left`/`Right`, campo `tag`). La unión sin etiqueta pierde el lado si los tipos coinciden y no admite análisis por casos genérico (`or_swap_untagged` es la identidad) | escrito |
| `absurd` en Python y TypeScript; `assert_never`; `Never`/`never` como subtipo de todo | 4.5 | TS: `absurd<A>(x: never): A { return x; }`. Python: `def absurd(x: Never) -> Never: assert_never(x)`, porque mypy rechaza `-> A` (`[type-var]`); una función `-> Never` no admite `return` | escrito |
| exhaustividad del análisis por casos | 4.5 | Rama final `case _: assert_never(s)` / `default: return absurd(s)`: el verificador comprueba que no queda ningún caso | escrito |
| `Not[A]`/`Not<A>`; `or_swap`, `contrapositive`, `disjunctive_syllogism` | 4.5 | ¬A como función al tipo vacío; `contrapositive` es `compose` con el vacío; silogismo disyuntivo como ejemplo completo (derivación, término, código) | escrito |
| `excluded_middle`, intento fallido (mínimo) | 4.5 | Firma sin argumentos `Either[A, Not[A]]`; ni `Left` ni `Right` se pueden completar. El análisis queda para 5.1 | escrito |
| función total; lenguaje total, totalidad | 4.6 | Todo programa aceptado termina, en un valor, del tipo anunciado. El cálculo del cap. 3 es total (normalización fuerte, preservación, formas canónicas) | escrito |
| consistencia (de un sistema de tipos) | 4.6 | El tipo vacío no tiene habitantes; un lenguaje total es consistente. Completa la fila «consistencia (mínimo)» de 2.7 | escrito |
| «pruebas de lo falso» en Python y TypeScript | 4.6 | Recursión sin fin, `raise`/`throw`, `Any`/`any`, `cast`/`as`, `undefined` al indexar un array (TS), `# type: ignore`/`@ts-ignore`, tipos recursivos (`SelfFn`), errores del verificador (mypy con una `lambda`). Para estos lenguajes Curry-Howard es una analogía | escrito |
| lo que exige Lean (prosa); `Prop` y `Type` (mínimo) | 4.7 | Totalidad, tipos dependientes y verificador fiable. `Prop`: familia de los tipos que son proposiciones; `Type`: la de los tipos de datos. De una prueba solo importa que exista; las pruebas se descartan al compilar | escrito |
| núcleo (kernel) (mínimo); táctica (mínimo) | 4.7 | Programa pequeño que comprueba que un término tiene un tipo; una táctica es un programa que fabrica un término de prueba. Solo nombrados | escrito |
| vista previa de Lean: `theorem`, `(A B : Prop)`, `:=`, `fun p =>`, `⟨…⟩`, `p.1`, `p.2` (solo leídos) | 4.8 | Un único ejemplo, `swap`, leído símbolo a símbolo. **No cuenta como explicado**: cada símbolo se explica de nuevo en las Partes II y III | escrito |
| tercero excluido, analizado; alias `ExcludedMiddle`; oráculo | 5.1 | Un `excluded_middle` genérico y total daría la misma etiqueta para toda `A` (argumento informal de uniformidad); leído como programa sería un oráculo que decide cualquier pregunta (problema de la parada) | escrito |
| lógica clásica; regla (TE); clásicamente / intuicionistamente demostrable | 5.1 | Las once reglas más $\Gamma \vdash A \lor \lnot A$ sin premisas. Completitud (enunciada): clásicamente demostrable = tautología | escrito |
| lógica intuicionista / constructiva; demostración constructiva | 5.2 | Disyunción intuicionista («sé cuál») frente a clásica («no fallan las dos»). Constructiva: sin tercero excluido ni equivalentes; entrega el lado del «o» y el testigo del «existe». No demostrable ≠ refutable | escrito |
| proposición decidible (informal) | 5.2 | Hay un programa total que determina cuál se cumple, la proposición o su negación, y da la prueba. `em_int`, `em_never`, `decide_even` como ilustración. `Decidable` solo nombrado (cap. 21) | escrito |
| $A \to \lnot\lnot A$, $\lnot\lnot\lnot A \to \lnot A$ en código | 5.3 | `double_negation_intro` (con `def` interior), `triple_negation` = `contrapositive(double_negation_intro, ·)`. $\lnot\lnot A$ se lee «$A$ no se puede refutar» | escrito |
| eliminación de la doble negación; reducción al absurdo | 5.3, 5.4 | $\lnot\lnot A \to A$; intento fallido `double_negation_elim` (5.3); no derivable (corolario de 5.4). Sí vale delante de una negación y para proposiciones decidibles | escrito |
| $\lnot\lnot(A \lor \lnot A)$ | 5.3 | Derivación de 9 líneas, término $\lambda k.\, k\ (\mathsf{in}_2\, (\lambda a.\, k\ (\mathsf{in}_1\, a)))$ y programa `not_not_excluded_middle`. Ningún caso del tercero excluido es refutable. Teorema de Glivenko, solo enunciado | escrito |
| ley de Peirce; alias `DoubleNegationElim`, `Peirce` | 5.4 | $((A \to B) \to A) \to A$ | escrito |
| equivalencia de los principios clásicos | 5.4 | Como esquemas: `dne_from_em`, `em_from_dne`, `peirce_from_em`, `dne_from_peirce` (oráculo recibido como argumento = hipótesis). No es equivalencia fórmula a fórmula | escrito |
| continuación; operador de control; call/cc (informal) | 5.5 | Tipo de call/cc = ley de Peirce. `call_cc` simulado con excepciones y `with_excluded_middle` son **ilustración**. Griffin (1990), enunciado: control ↔ lógica clásica; se pierde la propiedad de la disyunción, no la consistencia | escrito |
| postura de Lean ante lo clásico (prosa); axioma (mínimo) | 5.6 | Núcleo constructivo; tercero excluido como teorema que depende de axiomas (`Classical.em`, solo nombrado); en `Prop`, sin contenido computacional; definiciones no computables; decidir (`Decidable`) ≠ saber. Desarrollo en el cap. 25 | escrito |
| nota histórica (II) y lecturas | 5.7 | Brouwer 1908, Heyting 1930, Kolmogórov 1925/1932, Glivenko 1929, Gödel–Gentzen 1933, Gentzen 1935, Church 1940, Prawitz 1965, Griffin 1990, Martin-Löf, Coquand–Huet. Wadler (CACM 2015); Sørensen y Urzyczyn (Elsevier 2006) | escrito |

## Parte II

| Concepto | Cap./sección | Definición en una línea | Estado |
|---|---|---|---|
| toolchain; `leanprover/lean4:v4.36.0` | 6.1 | Conjunto de herramientas de una versión concreta de Lean (`lean`, `lake`, biblioteca); su nombre | escrito |
| elan; `elan default`, `elan show`; `+toolchain` | 6.1–6.2, 6.4 | Gestor de versiones; `lean` y `lake` del `PATH` son intermediarios suyos; `lake +nombre …` elige toolchain para una ejecución | escrito |
| `lean-toolchain` | 6.2 | Archivo de una línea en la raíz del proyecto que fija su toolchain; manda sobre la toolchain por defecto | escrito |
| VS Code, extensión Lean 4, Infoview | 6.3 | Panel junto al editor con los mensajes de Lean en el cursor; subrayado rojo/naranja/azul = error/aviso/información (descrito según el manual, no ejecutado) | escrito |
| lake; paquete (package); `lake new`, `lake build`, `lake exe` | 6.4 | Sistema de construcción y de proyectos; crear, construir y ejecutar | escrito |
| `lakefile.toml`: `[[lean_lib]]`, `[[lean_exe]]`, `defaultTargets`; objetivo (target) | 6.4 | Configuración: biblioteca `MiProyecto`, ejecutable `miproyecto` (minúsculas) con `root = "Main"` | escrito |
| `lake-manifest.json`, carpeta `.lake` | 6.4 | Manifiesto con las versiones exactas de las dependencias; carpeta de lo compilado | escrito |
| módulo, `import` (mínimo) | 6.4 | Un archivo `.lean` es un módulo (`MiProyecto/Basic.lean` ↔ `MiProyecto.Basic`); `import` pone a disposición lo definido en otro. Completo en 7.8 | escrito |
| `main` (mínimo) | 6.4 | Punto de entrada del ejecutable; caja negra hasta el 12. `IO Unit`, `IO.println`, `def`, `:=` y `s!"…"` solo se han leído en la plantilla, con una frase: no pueden darse por sabidos | escrito |
| `#eval`, `#check` | 6.5 | Evaluar una expresión y mostrar su valor; mostrar su tipo sin evaluar, con la forma `e : tipo` (un juicio de tipado) | escrito |
| comentarios `--` y `/- … -/` | 6.4–6.5 | De línea y de bloque | escrito |
| `+`, `*`, `^`, `/`, `%`, `++`, `.length` (mínimo) | 6.5 | Aritmética sobre naturales (`/` es división entera), concatenación y longitud de cadenas; `Nat`, `String`, `Float` solo como nombres de tipo. Completo en 7.7 | escrito |
| anatomía de un mensaje de error | 6.5 | `archivo:línea:columna: error…` (línea desde 1, columna desde 0); `Unknown identifier`, `unexpected token`, `failed to synthesize instance`; Lean sigue tras un error | escrito |
| identificador, token, término (term) | 6.5 | Nombre; unidad léxica; «expresión» en el vocabulario de los mensajes de Lean | escrito |
| dependencia; plantilla `math`; `[[require]]`, `rev`; `lake exe cache get` | 6.6 | Proyecto con Mathlib: versión fijada en `lean-toolchain` y en `rev = "v4.36.0"`; la caché evita compilar Mathlib. No se usa hasta el 26 | escrito |
| abreviaturas Unicode (`\to`, `\and`, `\forall`, `\a`…) | 6.7 | En VS Code, `\` más abreviatura escribe el símbolo; tabla completa en el Apéndice E | escrito |
| orden (command); expresión, valor | 7.1 | Un archivo es una lista de órdenes (`def`, `#eval`…); dentro de ellas todo son expresiones, con tipo y valor. No hay sentencias ni `return` | escrito |
| aplicación por yuxtaposición; precedencia | 7.1 | `f x y`, sin paréntesis ni comas; liga más fuerte que cualquier operador; `f(x)` pegado no es una llamada | escrito |
| notación de punto `e.f` | 7.1, 7.8 | Si `e : T`, `e.f` es `T.f e`; `(5).succ`; funciona con funciones propias `def T.f` | escrito |
| `def`, `:=`, anotación de tipo `:` | 7.2 | `def nombre (parámetros) : tipo := expresión`; sin reasignación ni redefinición; solo usa nombres anteriores | escrito |
| inferencia de tipos | 7.2 | Lean deduce el tipo del resultado; el libro anota siempre parámetros y resultado en el nivel superior | escrito |
| `#print` | 7.2 | Muestra la definición de un nombre (salida de varias líneas, en comentarios bajo la orden) | escrito |
| tipo función `A → B` en Lean; `#check (f)` | 7.2 | `→` (`\to`, `->`); `#check f` muestra la cabecera, `#check (f)` el tipo con flechas | escrito |
| error `Type mismatch` | 7.2 | Expresión, tipo que tiene, tipo esperado | escrito |
| `Type` (mínimo) | 7.2 | El tipo de los tipos de datos: `Nat : Type`, `Nat → Nat : Type`. `Type : Type 1` solo mencionado (cap. 15) | escrito |
| `fun x => e` | 7.3 | Función anónima (la abstracción λ del cap. 3); `fun (n : Nat) => …`, `fun a b => …`; una definición con parámetros abrevia un `fun` | escrito |
| currificación y aplicación parcial en Lean | 7.3 | `A → B → C` es `A → (B → C)`; `f a b` es `(f a) b`; `add 3 : Nat → Nat`; `#eval` no puede mostrar funciones | escrito |
| función como argumento (`twice`) | 7.3 | `(Nat → Nat) → Nat → Nat`; solo con tipos concretos. «Orden superior» como concepto, en 10.4 | escrito |
| lectura lógica de `fun` y de la aplicación (intuición) | 7.3 | `fun` ↔ introducción de →, aplicación ↔ modus ponens; marcado como intuición | escrito |
| `let`, `where`; ocultación de nombres | 7.4 | Definiciones locales antes (`let x := v; e`) o después (`where`) de la expresión; redeclarar no es mutar | escrito |
| `if … then … else` | 7.4 | Condicional como expresión; `else` obligatorio; ramas del mismo tipo; `else if` | escrito |
| `==`, `!=`, `<`, `>`, `<=`, `>=`, `≤`, `≥` | 7.4 | Comparaciones; `==` da `Bool`, `<` da `Prop`. `=` y `≠` no se han presentado | escrito |
| decidibilidad (mínimo); `Prop` (anticipo) | 7.4 | `n < m` es una proposición (`Prop`: «tipo de los enunciados»), no un `Bool`; Lean debe tener un procedimiento que la decida para ramificar; remite al 21. `Prop` sigue sin explicarse de verdad (14.1) | escrito |
| `\|>`, `<\|`, `∘`, `(· + 1)` | 7.5 | `x \|> f` y `f <\| x` son `f x`; composición (`\circ`); `·` (`\.`) abrevia `fun x => …` | escrito |
| función pura, inmutabilidad | 7.6 | El resultado depende solo de los argumentos, sin efectos; en Lean todas lo son; los efectos irán en el tipo (`IO`, cap. 12) | escrito |
| razonamiento ecuacional | 7.6 | Sustituir un nombre por su definición y una expresión por su valor, en cualquier orden; descripción del lenguaje, no teorema | escrito |
| evaluación estricta | 7.6 | Los argumentos se evalúan antes de llamar; `if`, `&&`, `\|\|` no evalúan todo; el orden solo afecta al coste | escrito |
| `Nat`, `Int`, `Float`, `Bool`, `Char`, `String`, `Unit` | 7.7 | Tipos básicos. `Nat`: sin límite, resta truncada, `n / 0 = 0`. `Int`: resto nunca negativo. `Float`: IEEE 754, se muestra con 6 decimales. `()` : `Unit` | escrito |
| literal numérico polimórfico (mínimo); adscripción `(e : T)` | 7.7 | `2` toma el tipo que espere el contexto y, sin contexto, es `Nat`; `-3` sin contexto es `Int`. Sin `OfNat` (cap. 11) | escrito |
| conversiones numéricas | 7.7 | `Nat.toFloat`, `Int.toNat`, `Int.natAbs`; `Nat` → `Int` automática con `(n : Int)`; lo demás, explícito | escrito |
| `&&`, `\|\|`, `!`; proposición decidible usada como `Bool` | 7.7 | Operadores booleanos; `2 < 5` se convierte sola en `Bool` (`decide`, solo nombrado) | escrito |
| `toString`, `s!"…"` | 7.7 | Conversión a texto de los tipos básicos; interpolación de cadenas | escrito |
| funciones de biblioteca usadas | 7.1, 7.7 | `Nat.succ`, `Nat.gcd`, `Nat.sub`, `max`, `min`, `Float.sqrt`, `Char.toNat`, `Char.ofNat`, `Char.isDigit`, `Char.toUpper`, `String.length`, `String.toUpper`, `String.push` | escrito |
| `namespace … end`, `open` | 7.8 | Prefijo común de nombres; `open` permite el nombre corto; `def T.f` sin bloque | escrito |
| `section`, `variable` | 7.8 | La sección delimita `open` y `variable`; `variable (x : T)` añade parámetros a las definiciones que los usan | escrito |
| módulo, `import` (completo); `lake lean` | 7.8 | `import` va al principio, lo importa todo y no abre espacios de nombres; `lake lean Archivo.lean` compila los módulos importados y ejecuta `lean` | escrito |
| `sorry` (mínimo) | 7.9 | Hueco de cualquier tipo, aceptado con el aviso `declaration uses sorry`; `#eval` se niega a evaluarlo; es la «trampa» de 1.5, pero señalada | escrito |
| `structure … where`, campo, proyección | 8.1 | Tipo con campos con nombre; `Point.x : Point → Float`, `p.x` por la notación de punto; sin métodos ni mutación; `#print` lo resume | escrito |
| constructor de una estructura; `{ x := …, y := … }`; constructor anónimo `⟨…⟩` | 8.1 | `Point.mk`; llaves con campos nombrados; `⟨a, b⟩` (`\<`, `\>`) aplica el constructor del tipo esperado, que debe conocerse | escrito |
| `{ s with campo := … }` | 8.1 | Copia con campos cambiados; admite rutas (`target.x`) | escrito |
| tipos distintos aunque tengan los mismos campos | 8.1 | Un tipo se identifica por su declaración (`Point` ≠ `Velocity`); TypeScript compara por forma, Python no | escrito |
| `inductive … where`, tipo inductivo, constructor | 8.2 | Tipo definido por sus constructores; todo valor está hecho con exactamente uno; constructores en el espacio de nombres del tipo | escrito |
| enumeración; `Bool` como enumeración | 8.2 | Constructores sin datos; `Bool.true`, `Bool.false`; `if` sobre un `Bool` equivale a un `match` | escrito |
| notación `.constructor` | 8.2 | `.south` se completa con el tipo esperado; el libro la usa siempre en patrones | escrito |
| `match … with`, alternativa, patrón, coincidencia de patrones | 8.2–8.4 | Expresión que compara un valor con patrones de arriba abajo; básico en 8.2, con datos en 8.3, completo en 8.4 (comodín `_`, `\| p \| q =>`, varios valores `match a, b with`, literales, patrones anidados, `⟨…⟩` como patrón) | escrito |
| tipo suma; constructores con argumentos | 8.3 | Variantes con datos distintos (`Shape`); un constructor es una función que no calcula; los datos se obtienen con un patrón, no con punto | escrito |
| regla de cálculo de `match` | 8.3 | Un `match` sobre un constructor se sustituye por su alternativa con las variables reemplazadas; es la reducción de $\mathsf{case}$ | escrito |
| exhaustividad; alternativa redundante | 8.4 | Lean rechaza un `match` al que le faltan casos (`Missing cases`) o con alternativas inalcanzables (`Redundant alternative`); un nombre de constructor sin punto es una variable | escrito |
| tipo recursivo; `MyList` (`nil`, `cons`), `Tree` (`leaf`, `node`) | 8.5 | Tipo que aparece en los argumentos de sus constructores; lista y árbol binario propios, de `Nat` (monomórficos); valores finitos; origen de la palabra «inductivo» | escrito |
| `Nat.zero`, `Nat.succ` | 8.5 | `Nat` es un tipo inductivo; `2` es `Nat.succ (Nat.succ Nat.zero)`; al ejecutar se guarda en binario. Los patrones `0` / `n + 1` siguen pendientes (9.1) | escrito |
| función recursiva (adelanto) | 8.5 | Solo `MyList.length`, anunciada; no se explica por qué Lean la acepta (cap. 9) | escrito |
| tipos recursivos rechazados (solo «Para profundizar») | 8.5 | Mensaje `non positive occurrence` para `Bad → Nat` en un constructor; «kernel» solo nombrado (cap. 15). No puede darse por sabido | escrito |
| `deriving` (mínimo); `Repr`, `BEq` como nombres | 8.6 | Cláusula que pide a Lean generar el código de mostrar (`Repr`) y de comparar con `==`/`!=` (`BEq`, igualdad estructural); `deriving instance … for T`. En v4.36.0 `#eval` deriva `Repr` por su cuenta si puede. Clases: cap. 11 | escrito |
| tipo sin constructores; `nomatch` | 8.7 | `inductive Impossible where`; `nomatch i` es el `match` sin alternativas (ex falso). `Empty` y `False` no se han presentado | escrito |
| lectura lógica de los datos (intuición) | 8.7 | Estructura ↔ ∧, tipo suma ↔ ∨, `match` ↔ razonamiento por casos, `Unit` ↔ ⊤, tipo sin constructores ↔ ⊥; `structure` es un `inductive` de un constructor. Marcada como intuición hasta el 14 | escrito |
| `Shape`, `Point`, `Figure` (ejemplo del capítulo) | 8.1–8.4 | Figuras geométricas: `Shape.circle`/`rectangle`/`triangle` con `Float`; `Shape.area`, `Shape.name`, `Shape.scale` | escrito |
| función recursiva; patrones `0` y `k + 1` sobre `Nat` | 9.1 | `k + 1` es `Nat.succ k`; también `.zero`/`.succ k` y `n + 2`. Evaluación paso a paso por razonamiento ecuacional | escrito |
| recursión estructural | 9.1 | Cada llamada recursiva recibe una parte del argumento obtenida con un patrón; Lean la acepta sin justificación (comprobación sintáctica; los valores inductivos son finitos) | escrito |
| definición por ecuaciones | 9.1 | `def f : Nat → Nat` seguido de alternativas `\| pat => …`, sin `:=` ni `match`; parámetros con nombre antes de `:`; varios patrones separados por comas | escrito |
| recursión mutua, `mutual … end` (solo presentada) | 9.1 | `isEven`/`isOdd`; no se usa después | escrito |
| recursión sobre `MyList` y `Tree`; árbol binario de búsqueda | 9.2 | `MyList.length`/`sum`/`append`/`reverse`/`toTree`/`sort`, `Tree.size`/`toList`/`insert`; receta: una alternativa por constructor, una llamada por dato recursivo | escrito |
| acumulador; recursión de cola; `where` con auxiliar recursiva `go` | 9.2 | La llamada recursiva es el resultado, sin operación pendiente; no gasta pila (es el bucle de Lean). Python y Node no optimizan la llamada de cola (`RecursionError`, `RangeError`) | escrito |
| totalidad en Lean | 9.3 | Toda función aceptada con `def` es total: terminación comprobada, `match` exhaustivo, sin excepciones ni nulos. Sin ello `Impossible` tendría habitantes (`loop`, `anything`, `fromCoin` rechazadas); es la inconsistencia de 4.6. Totalidad no es garantía de coste | escrito |
| por qué `n / 0 = 0` | 9.3 | `/` es total de tipo `Nat → Nat → Nat`; se elige un valor para el caso sin sentido (`n % 0 = n`); los teoremas llevarán la hipótesis | escrito |
| `=` en una condición (mínimo) | 9.4 | `if n = 0 then …`: proposición decidible, como `n < m`. Solo en condiciones; la igualdad se explica en el 18. Con `==` Lean no consigue probar la terminación | escrito |
| recursión bien fundada; medida; `termination_by` | 9.4 | Expresión `Nat` que decrece en cada llamada (`n`, `a + b`, `hi - lo`); Lean debe demostrarlo usando las condiciones de los `if`; si no hay cláusula, intenta adivinar la medida | escrito |
| lectura de `failed to prove termination`; `⊢`, `¬` en mensajes | 9.4 | Hipótesis, `⊢`, conclusión. `gcdMod` (`⊢ a % b < b`) queda como deuda; `decreasing_by` solo nombrado (cap. 21) | escrito |
| `partial def`; `opaque`; combustible (fuel) | 9.5 | Sin comprobación de terminación; ejecutable, pero opaca para la lógica (no se puede demostrar nada sobre ella); exige que el tipo esté habitado. Alternativa: recursión estructural sobre un tope de pasos | escrito |
| función total ↔ prueba válida; recursión estructural ↔ inducción (intuición) | 9.6 | No terminar = razonamiento circular; la llamada recursiva hace de hipótesis de inducción. Anuncio del 22 | escrito |
| funciones del capítulo 9 | 9.1–9.5 | `factorial`, `sumTo`, `power`, `fib`, `half`, `sumToAcc`, `bits`, `gcdSub`, `divide`, `search`, `collatzSteps`, `collatzFuel`; tipo `Coin`. De biblioteca: `Nat.gcd` (ya en 7.7) | escrito |
| polimorfismo; definición polimórfica o genérica; el tipo como argumento `(α : Type)` | 10.1 | Definición con parámetros que son tipos; un tipo es un argumento corriente, de tipo `Type`. `(α : Type) → α → α` solo leído («flecha con nombre»; cap. 16) | escrito |
| argumento implícito `{α : Type}`; `@f`; `f (α := T)` | 10.1 | Argumento que Lean deduce de los demás o del tipo esperado; `@f` los hace todos explícitos; `(α := T)` da uno por nombre. `#check @f` muestra el tipo completo. Letras `α`, `β`, `γ` (`\a`, `\b`, `\g`) | escrito |
| variable de tipo sin declarar (advertencia) | 10.1 | Lean 4.36.0 la añade sola como argumento implícito (`def typo (n : Nta)` se acepta); el libro las declara siempre. `autoImplicit` no se nombra | escrito |
| `identity`, `twice`, `compose` genéricas | 10.1 | Versiones con `{α : Type}` de las del cap. 7 y de la Parte I; `compose f g` aplica primero `f` | escrito |
| tipo genérico; `MyList α`, `Tree α`; `Type → Type` | 10.2 | `inductive MyList (α : Type)`: sustituyen a los monomórficos del cap. 8. `MyList` a secas no es un tipo (`type expected`); constructores con el tipo implícito | escrito |
| error `don't know how to synthesize implicit argument` | 10.2 | Lean no puede deducir un implícito (`#eval MyList.nil`); se arregla con adscripción o con `@`; `?m.2` es el hueco | escrito |
| `Option`, `none`, `some`; convención del `?` | 10.2 | Resultado que puede faltar; constructores sin prefijo ni punto, también en patrones; `head?`. `Option.getD`, `Option.map`, `Option.isSome`, `String.toNat?`. Con etiqueta: `some none ≠ none`, frente a `T \| None` | escrito |
| `Type u_1` en tipos de la biblioteca (mínimo) | 10.2 | «Léelo como `Type`»; la jerarquía es del cap. 15 | escrito |
| `Prod`, `α × β`, `(a, b)`, `.1`/`.2`, `.fst`/`.snd` | 10.2 | Par; estructura con dos parámetros (`Prod.mk`, `⟨a, b⟩`); patrón `(a, b)` en `match` y en `let`; las ternas son pares anidados a la derecha. `NatAndString` era `Nat × String` | escrito |
| `Sum`, `α ⊕ β`, `.inl`, `.inr` | 10.2 | Suma con etiqueta (`\oplus`); `NatOrString` era `Nat ⊕ String`; es el `Either` de la Parte I | escrito |
| `List`, `[]`, `::`, `[a, b, c]`, `++` | 10.3 | Lista enlazada inmutable de la biblioteca; las tres notaciones valen como patrones; `::` asocia a la derecha | escrito |
| funciones de `List` usadas | 10.3 | `List.length`, `List.reverse`, `List.head?`, `List.getLast?`, `List.take`, `List.drop`, `List.isEmpty`, `List.contains`, `List.zip`, `List.range`, `List.replicate`, `l[i]?`; después `List.toArray`, `List.mergeSort` | escrito |
| función de orden superior; predicado (booleano) | 10.4 | Función que recibe o devuelve funciones; «predicado» = función `α → Bool` (el predicado `α → Prop` es del 16) | escrito |
| `List.map`, `List.filter`, `List.foldl`, `List.foldr`; `List.all`, `List.any`, `List.find?`; `\|>.` | 10.4 | Transformar, seleccionar, plegar con acumulador (`foldl` = bucle = `go` de 9.2); `e \|>.f x` es `(e).f x`. Versiones propias `mapList`, `filterList`, `foldList` | escrito |
| la comparación como argumento; `[BEq α]` (solo visto) | 10.4 | Una función genérica no sabe comparar: `containsBy eq x l`. El corchete de `@List.contains` se muestra como gancho del cap. 11, sin explicar | escrito |
| `Array`, `#[…]`, `Array.size`, `Array.push`, `Array.toList`, `Array.map`, `Array.filter`, `Array.foldl` | 10.5 | Array inmutable de acceso rápido; `push` devuelve otro array (el compilador lo modifica en su sitio si nadie más lo usa); se recorre con `map`/`foldl` o con una auxiliar recursiva sobre el índice (`termination_by a.size - i`) | escrito |
| `a[i]?`, `a[i]!`, `a[i]`; pánico; convención del `!` | 10.5 | `?` devuelve `Option`; `!` comprueba al ejecutar, escribe un error y sigue con un valor de relleno (solo tipos concretos: necesita `Inhabited`, nombrado, cap. 11); `a[i]` exige probar `i < a.size` (mensaje `failed to prove index is valid`); deuda para el 21 | escrito |
| ordenación por inserción: `Sorting.insert`, `Sorting.insertionSort` | 10.6 | Sobre `List Nat`, estructurales, con `if x ≤ y`; en `namespace Sorting` porque `insert` existe en la biblioteca. Lean garantiza terminación, no que ordene: se verifica en el 24. `insertBy`, `insertionSortBy` con `le : α → α → Bool` | escrito |
| lectura lógica del polimorfismo (intuición) | 10.7 | Función genérica ↔ prueba para toda proposición; las llaves son el «para todo» (anuncio del 16). `CurryHoward.swap`, `orSwap`, `modusPonens`, `curry` sobre `Type`; firmas genéricas sin habitantes (`converse`, `Option α → α`). Sin `Prop` | escrito |
| sobrecarga (overloading); tabla de operaciones pasada a mano | motivación, 11.1 | Un mismo nombre (`==`, `+`) designa operaciones distintas según el tipo. `structure MonoidOps α` (`empty`, `combine`) y `combineAllWith ops`: el «diccionario» explícito | escrito |
| clase de tipos (`class`); método | 11.2 | Estructura declarada con `class` cuyos campos (métodos) son las operaciones que un tipo debe ofrecer; `#print` la muestra como estructura. Ejemplo propio: `Monoid α` (`Monoid.empty`, `Monoid.combine`), sin leyes | escrito |
| instancia (`instance … where`) | 11.2 | Valor de la estructura, apuntado en la tabla de instancias; `instance : C T where campos` o `:= valor`; nombre automático `instMonoidNat`; es un `def` corriente (`#print`), y con `@` se pasa a mano | escrito |
| `#synth` | 11.2 | `#synth C T` muestra la instancia que Lean encuentra (solo la receta más externa). `inferInstance` no se ha presentado | escrito |
| argumento de instancia `[C α]`; resolución de instancias | 11.3 | Argumento que Lean busca en la tabla de instancias a partir del tipo, al comprobar los tipos; `[inst : C α]` con nombre; los corchetes de la cabecera sirven a las búsquedas del cuerpo. `combineAll`, `elem` | escrito |
| lectura de `failed to synthesize instance of type class` | 11.3 | La línea sangrada dice clase y tipo: si es una variable falta el corchete en la cabecera; si es un tipo concreto falta la instancia (declarada antes del uso). `typeclass instance problem is stuck`: falta saber el tipo (adscripción) | escrito |
| `BEq`, `==`, `!=` | 11.4 | Clase con el método `beq`; `x == y` es `BEq.beq x y`. Campos con parámetros en una instancia (`beq a b := …`). `.{u}`/`Type u` en `#print BEq`, leído como `Type` | escrito |
| `Add`, `HAdd` y la tabla de operadores | 11.4 | `x + y` es `HAdd.hAdd x y` (tres tipos); `Add α` da `HAdd α α α` (`instHAdd`). Tabla: `Sub`, `Mul`, `Div`, `Mod`, `Neg`, `Append`, `LT`, `LE` (solo nombradas) | escrito |
| `ToString` y `Repr`; `repr`; cómo muestra `#eval` | 11.4 | `ToString`: texto para el usuario (`toString`, `s!"…"`). `Repr`: texto para quien programa, sin ambigüedad; casi siempre derivada. `#eval` usa `Repr`; si no hay, `ToString`; si tampoco, intenta derivar `Repr` (v4.36.0) | escrito |
| `Ord`, `compare`, `Ordering` | 11.4 | `compare : α → α → Ordering` (`.lt`, `.eq`, `.gt`); `Ordering.isLE`. `insertOrd`, `sortOrd` con `[Ord α]` (las de `Sorting` no se tocan). `ltOfOrd`, `leOfOrd` dan `<` y `≤` a un tipo con `Ord` | escrito |
| `Decidable` como clase (solo nombrada) | 11.4 | `if x ≤ y` con `[LE α]` falla con `failed to synthesize … Decidable (x ≤ y)`: el «Lean lo encuentra solo» de 7.4 era una búsqueda de instancia. Tratamiento en el 21 | escrito |
| `OfNat`; instancia por omisión (default instance) | 11.4 | El literal `2` es `OfNat.ofNat 2`, resuelto por el tipo esperado; `OfNat α n` tiene el número como parámetro (`OfNat Money 0`). Sin contexto: `Nat` (instancia por omisión); `-3` es `Neg.neg 3` e `Int` por la instancia por omisión de `Neg Int`; `2.5`: `OfScientific`, `Float` | escrito |
| coerción (coercion), `↑` (mínimo) | 11.4 | Conversión que Lean inserta cuando el tipo no encaja y hay una registrada (como instancia); `(count : Int)` se muestra `↑count`. No se declaran coerciones propias ni se nombra `Coe` | escrito |
| `Inhabited`, `default` | 11.4 | Clase con un campo `default : α`: un habitante guardado. La usan `a[i]!` y `partial`; `firstOf` con `[Inhabited α]` ya compila; `firstOr` | escrito |
| instancia con argumentos de instancia; resolución recursiva | 11.5 | `instance [Monoid α] [Monoid β] : Monoid (α × β)`: receta que fabrica instancias; la resolución encadena recetas. `instReprList`, `instBEqProd`, `instInhabitedProd`; `Tree.beq` e `instance [BEq α] : BEq (Tree α)`; `Ord (α × β)` propia (el núcleo de v4.36.0 no la registra) | escrito |
| lectura lógica de las clases (intuición) | 11.5 | Instancia sin requisitos ↔ hecho; con requisitos ↔ regla; resolución ↔ búsqueda de una derivación. `Inhabited α` ↔ «`α` está habitado». Marcada como intuición | escrito |
| `deriving` (completo) | 11.6 | Genera instancias (`instBEqPriority`; para tipos genéricos, recetas `[Repr α] → Repr (MyList α)`). `Ord` derivada: orden de declaración de constructores y campos; `Inhabited` derivada: primer constructor que se pueda rellenar. Solo para clases con generador (`Repr`, `BEq`, `Ord`, `Inhabited`, `Hashable`): `No deriving handlers…` | escrito |
| coherencia (coherence); tipo envoltorio | 11.7 | Una instancia por clase y tipo, por convención: Lean no lo impone y, si hay dos, usa la más reciente. Para otra operación: pasarla a mano o envolver el tipo (`Product`) | escrito |
| clases frente a `Protocol` e `interface` (analogía) | 11.7 | La instancia va aparte del tipo (vale para tipos ajenos); la elige el compilador por el tipo, no el objeto al ejecutar (métodos sin argumentos; sin despacho dinámico); coherencia. `interface Monoid<T>` de TypeScript = tabla pasada a mano | escrito |
| `Money`, `Priority`, `Version` (ejemplos del capítulo) | 11.4–11.6 | `Money` (`cents : Nat`) con instancias a mano de `BEq`, `Add`, `ToString`, `Ord`, `LT`, `LE`, `OfNat … 0`, `Inhabited`, `Monoid`; cuenta de cafetería `order`, `receipt` | escrito |
| `List.lookup` | motivación del 12 | Busca una clave en una lista de pares; devuelve `Option` | escrito |
| escalera de `match`; `andThen`; `Option.bind`; `>>=` | 12.1–12.2 | Encadenar pasos que pueden fallar repite `\| none => none`; `bind` lo extrae: `paso >>= fun x => resto`. `?.` de TypeScript como caso particular | escrito |
| `Except ε α`, `.ok`, `.error`; `Except.bind` | 12.3 | Resultado o error con información (`ε`, `\e`, tipo del error; es `ε ⊕ α` con nombres); el mismo `>>=`; se consume con `match`. Frente a las excepciones: el fallo está en el tipo y es un valor | escrito |
| tipo propio de errores: `OrderError` | 12.3 | Inductivo con un constructor por fallo (`unknownProduct`, `badQuantity`, `outOfStock`), `deriving Repr` e instancia `ToString` a mano (`OrderError.message`) | escrito |
| constructor de tipos; clase con parámetro `Type → Type` | 12.4 | `List`, `Option`, `Except ε` (aplicación parcial): lo que aplicado a un tipo da un tipo; una clase puede tenerlo como parámetro y hablar de `f α`. `Functor (Option Nat)` es un error de tipos | escrito |
| `Functor`, `Functor.map`, `<$>` | 12.4 | Clase de los constructores con `map : (α → β) → f α → f β`; declaración simplificada | escrito |
| mónada; `Monad`, `pure`, `bind` | 12.4 | Constructor de tipos con `pure : α → m α` y `bind : m α → (α → m β) → m β`; `m α` = «paso que produce un `α`». Declaración simplificada (la real: `Pure`, `Bind`, incluye `Functor`). Sin teoría de categorías | escrito |
| función genérica en la mónada; `mapAll`, `List.mapM` | 12.4 | `{m : Type → Type} [Monad m]`: una definición para `Option`, `Except ε`, `IO`… | escrito |
| leyes de las mónadas; `LawfulMonad` (solo «Para profundizar») | 12.4 | Tres igualdades enunciadas sin prueba; `Monad` no las exige. No puede darse por sabido | escrito |
| notación `do`; `let x ← e`, `(← e)`, `return`; azúcar sintáctico | 12.5 | Bloque de pasos que se traduce a `>>=` (tabla de cuatro filas); `←` se escribe `\l` o `<-`; el `bind` lo decide el tipo esperado; `let x := e` no da el paso (advertencia con mensaje real) | escrito |
| `throw`, `try … catch` | 12.5, 12.7 | En `Except`: `throw e` es `.error e`, y `try … catch` un `match` sobre el error (alternativas con patrones). En `IO`: errores `IO.Error`, `IO.userError` | escrito |
| `let mut`, `x := e`, `x ← e`; `for … in … do`; `if` sin `else`; `return` anticipado | 12.6 | Azúcar: el bucle es una recursión con acumulador y la función sigue siendo pura; `for` admite patrones, listas y arrays; `break`, `continue`, `while` solo nombrados | escrito |
| `Id`, `Id.run` | 12.6 | Mónada identidad: `Id α` es `α`; `Id.run do …` para usar `do`, `let mut` y `for` en código puro | escrito |
| `String.toList`, `String.ofList`; `String.trimAscii` + `.toString`, `String.splitOn`, `String.isEmpty` | 12.6–12.8 | Cadena ↔ `List Char`; quitar blancos de los extremos (devuelve una vista: hace falta `.toString`); trocear por un separador (deja trozos vacíos) | escrito |
| efecto; `IO α`, acción | 12.7 | Valor que describe algo ejecutable con efectos y que produce un `α`; las acciones son valores (se pasan, se guardan, se ejecutan varias veces); `IO` es una mónada; `#eval` ejecuta acciones | escrito |
| `IO.println`, `IO.print`, `IO.eprintln`; salida estándar y de errores | 12.7 | Escribir cualquier valor con `ToString` | escrito |
| efectos en el tipo; capa de `IO` sobre código puro | 12.7 | No hay `IO α → α`: quien usa una acción es una acción; un tipo sin `IO` garantiza pureza (salvo el pánico). Diseño: `main` fino, biblioteca pura | escrito |
| `IO.getStdin`, `IO.FS.Stream`, `getLine`; entrada estándar; `lean --run` | 12.7 | Leer una línea (incluye el salto; cadena vacía al acabarse la entrada); `lean --run Archivo.lean` ejecuta `main` sin construir | escrito |
| `def main` (completo); `UInt32`; código de salida; argumentos | 12.8 | `main : IO Unit`, `IO UInt32` o `List String → IO UInt32` (también `… → IO Unit`); los argumentos llegan sin el nombre del programa | escrito |
| programa `pedidos` (proyecto `Pedidos`) | 12.8 | `lineCost`, `euros`, `splitLine`, `Summary`; `processLine`, `readOrder` (bucle de entrada con `partial`), `main`; segundo `[[lean_exe]]` en el ejercicio 12.8. En `codigo/cap12-pedidos/` | escrito |
| compilación a C y a nativo; borrado de tipos y de pruebas (mínimo) | 12.8 | `.lake/build/ir/*.c` → ejecutable autónomo; tipos y pruebas (terminación, cotas de índices) no llegan al ejecutable. El porqué, en el 15 | escrito |
| `do` frente a `async`/`await` (analogía) | 12.9 | `Promise` ↔ `IO`, `await` ↔ `←`, `then` ↔ `>>=`; se rompe: la promesa ya está en marcha, `await` solo vale para promesas, `async` no marca efectos, no hay promesas anidadas | escrito |
| lectura lógica de los efectos (intuición) | 12.10 | `Except ε α` ↔ $E \lor A$, `bind` ↔ razonamiento por casos; `Option α` ↔ $A \lor \top$; `IO α` no prueba nada (puede fallar o no terminar); la pureza de lo que no es `IO` es lo que permite razonar | escrito |
| etapas de un procesador de lenguajes; diseño por tipos; reglas para el código que se verificará | 13.1 | texto → tokens → `Expr` → valor / árbol simplificado / instrucciones. Las funciones sobre las que habrá teoremas (`eval`, `simplify`, `compile`, `run`) van sin `partial`, con recursión estructural, sin `for`/`let mut` y con condiciones `=` (no `==`) | escrito |
| proyecto con varios módulos; `lake -q` | 13.1, 13.7 | `lake new Calculadora`; módulos `Calculadora.Expr`, `.Parser`, `.Machine`; el archivo raíz `Calculadora.lean` lista los `import`; un `namespace` (`Evaluator`) repartido en varios archivos; `Pruebas.lean` para los `#eval`; `lake -q` calla los mensajes de Lake (repite la salida de los `#eval` de los módulos importados) | escrito |
| árbol de sintaxis abstracta (AST); `Expr`, `Expr.render`, `sample` | 13.2 | `inductive Expr`: `num (value : Int)`, `var (name : String)`, `add`/`sub`/`mul`/`div (left right : Expr)`; `deriving Repr, BEq`. Todo en `namespace Evaluator`. `render` escribe el árbol con todos los paréntesis | escrito |
| entorno (environment); `Env`, `Env.empty`, `Env.set`, `sampleEnv`; `evalOrZero` | 13.2 | `def Env : Type := String → Option Int`; `set` construye otra función (`if other = name then some value else env other`); no se puede mostrar. `evalOrZero : Env → Expr → Int`, total a costa de inventar ceros | escrito |
| `EvalError`, `eval` | 13.3 | `divByZero`, `unboundVar (name)`, `stackUnderflow` (solo de la máquina). `eval : Env → Expr → Except EvalError Int`, estructural, con `do`; evalúa de izquierda a derecha y gana el primer error; `if y = 0 then throw .divByZero else return x / y` | escrito |
| token; analizador léxico (lexer); `Token`, `ParseError`, `tokenize` | 13.4 | `Token`: `num (Nat)`, `ident`, `plus`, `minus`, `star`, `slash`, `lparen`, `rparen`, `equals`. Autómata de un carácter por paso (`Pending`, `lexStep`), recursión estructural sobre `List Char` (`tokenizeFrom`). `ParseError` con mensajes (`unexpectedChar c column`, `unexpectedToken`, `unexpectedEnd`, `missingParen`, `trailing`). `Char.isAlpha`, `Char.isWhitespace`, `Except.map` | escrito |
| gramática, precedencia, asociatividad; análisis descendente recursivo; `parse` | 13.5 | Una función por regla (`parseExpr`, `parseTerm`, `parseFactor` y los bucles `…Rest`), de tipo `List Token → Except ParseError (Expr × List Token)`, en `mutual` y con `partial`; `parseAll`, `parse : String → Except ParseError Expr`, `showParse`; `let (a, b) ← …`. Sin menos unario (ejercicio 13.7) | escrito |
| `partial` en el analizador y sus consecuencias; `deriving Inhabited` para `partial` | 13.5 | No es estructural (el resto de tokens lo devuelve otra función); queda `opaque` y fuera de todo teorema. `partial` necesita `Inhabited ParseError`. Recursión por la izquierda | escrito |
| `Command`, `parseCommand`, `parseLine` | 13.5 | Una línea es `assign name value` (`x = …`) o `compute e` | escrito |
| plegado de constantes; constructor inteligente; `simplify` | 13.6 | `mkAdd`, `mkSub`, `mkMul`, `mkDiv` (no recursivas) y `simplify : Expr → Expr`. Solo reglas que preservan los errores: constantes, `e + 0`, `0 + e`, `e * 1`, `1 * e`; no pliega `c / 0`. `e * 0 → 0` es falsa cuando `e` falla | escrito |
| máquina de pila; `Instr`, `compile`, `step`, `run`, `evalCompiled`, `evaluate` | 13.6 | `Instr`: `push`, `load`, `add`, `sub`, `mul`, `div`. `compile e = compile left ++ compile right ++ [op]`. `run : Env → List Instr → List Int → Except EvalError (List Int)`, estructural sobre las instrucciones; cima = cabeza de la lista; mismos errores que `eval` más `stackUnderflow`. `String.intercalate` | escrito |
| bucle de lectura y evaluación (REPL); programa `calculadora` | 13.7 | `processLine`, `loop` (`partial`), `main` con la opción `--pila`; el estado es el `Env` | escrito |
| propiedades del evaluador (enunciadas, sin demostrar); comprobar frente a demostrar | 13.8 | `eval env (simplify e) = eval env e`; `run env (compile e) stack` es `.ok (v :: stack)` o el mismo error que `eval env e`; `evalCompiled env e = eval env e`; `eval` nunca da `stackUnderflow`. `sameResult`, `holdsForSamples`. `fun` como último argumento sin paréntesis. Núcleo verificado y periferia. Se demuestran en 23 y 24 | escrito |

## Parte III

| Concepto | Cap./sección | Definición en una línea | Estado |
|---|---|---|---|
| `Prop` (mínimo) | 14.1 | El tipo cuyos habitantes son las proposiciones (`Prop : Type`); cada proposición es un tipo y `a : A` es una prueba de `A`. Tres pisos: término, proposición, `Prop`. Qué lo distingue de `Type`: cap. 15 | escrito |
| `theorem`, `example`; hipótesis como parámetros | 14.1 | Un teorema es una definición cuyo tipo es una proposición; `example` es un teorema sin nombre. La cabecera es un juicio: parámetros = contexto. Lean no despliega los teoremas al calcular. Mensajes `type of theorem … is not a proposition` y `use theorem instead of def` | escrito |
| `∀ {A B : Prop},` en respuestas de Lean (solo leído) | 14.1 | Forma en que `#print` y `#check @f` muestran los argumentos cuando el resultado es una proposición: «para cualesquiera proposiciones». El lector no lo escribe; `∀` se explica en el 16 | escrito |
| `namespace CH`; variables `A B C : Prop` implícitas | 14.1 | Los ejemplos de la Parte I van en `CH` (C15). `Preview.swap` es el de 4.8 con parámetros explícitos: el mismo teorema | escrito |
| `→` entre proposiciones; `modus_ponens`, `compose` | 14.2 | La implicación es el tipo función: `fun` es (→I), la aplicación es (→E). Hipótesis a la izquierda o a la derecha de `:`. Núcleo: `Function.comp`/`∘`. `Sort u` solo leído («`Prop` o cualquier `Type`») | escrito |
| `∧`, `And`, `And.intro`, `.left`/`.right`, `.1`/`.2`, `⟨a, b⟩`, `⟨a, b, c⟩`; `swap` | 14.3 | Conjunción: estructura con dos campos que son pruebas (`#print And`); `structure … : Prop`; `MyAnd` propio. `(a, b)` no sirve (es `Prod`). Núcleo: `And.symm` | escrito |
| `∨`, `Or`, `Or.inl`, `Or.inr`, `match`, `Or.elim`; `or_swap` | 14.4 | Disyunción: tipo inductivo con dos constructores; `match` exhaustivo sin rama final es (∨E); `Or.elim` es `case_of`. Sin unión sin etiqueta. Un `match` sobre `Or` solo concluye proposiciones (solo «Para profundizar»; cap. 15). Núcleo: `Or.symm` | escrito |
| `True`, `True.intro`, `trivial`; `False`, `False.elim`, `nomatch`; `CH.absurd` | 14.5 | Un constructor sin datos; ningún constructor. `CH.absurd : False → A` es el `absurd` de la Parte I (= `False.elim`) | escrito |
| sin trampas en Lean | 14.5 | `theorem bad : False := bad` se rechaza (`fail to show termination`); el catálogo de 4.6 fila a fila; `sorry` es la única vía y deja aviso | escrito |
| `¬`, `Not`; `contrapositive`; `absurd` del núcleo | 14.6 | `Not a` es por definición `a → False` y Lean lo despliega; `contrapositive = compose`. `absurd : a → ¬a → b` (dos argumentos) frente a `CH.absurd`. `disjunctive_syllogism`, `double_negation_intro`, `triple_negation`. Núcleo: `mt`, `Or.resolve_left`, `not_not_intro` | escrito |
| `↔`, `Iff`, `Iff.intro`, `.mp`/`.mpr`; `curry`, `uncurry`, `curry_iff` | 14.7 | Estructura propia con dos implicaciones (no un `And`); también `⟨f, g⟩`. Precedencias: `¬` > `∧` > `∨` > `→` > `↔`. Núcleo: `and_imp`, `And.comm`, `not_not_not` | escrito |
| `excluded_middle` fallido; `sorry` en pruebas; `Classical.em` (solo nombrado) | 14.8 | Mismo error que en 4.5 (`Application type mismatch`); `sorry` da `declaration uses sorry` y deja rastro (consulta: cap. 21); `Classical.em` existe y descansa en axiomas (cap. 25), no se usa | escrito |
| `not_not_excluded_middle`, `dne_from_em`, `em_from_dne`, `peirce_from_em`, `dne_from_peirce` | 14.8 | Lo constructivo del cap. 5 como términos, con el principio clásico como hipótesis. Núcleo: `not_not_em` | escrito |
| `#reduce`, `(proofs := true)` | 14.9 | Normaliza un término sin ejecutarlo (admite variables). Con datos elimina el rodeo de `swap` entero; con pruebas no hace nada por omisión y, con la opción, no despliega teoremas ni reduce proyecciones (v4.36.0) | escrito |
| `have`, `show … from` (modo término); `fun ⟨a, b⟩ => …` | 14.10 | Paso intermedio con nombre (un `let` para pruebas); declarar qué se demuestra; patrón en el parámetro. `distribute`. Tabla conectiva / definición / introducción / eliminación | escrito |
| resultados de los ejercicios del cap. 14 (solo ejercicios) | Ej. 14.1–14.9 | `non_contradiction`, `distribute_iff`, `de_morgan`, `iff_refl`/`iff_symm`/`iff_trans`, `ExclusiveOr`, `not_not_map`, `not_not_dne`, `em_from_peirce`, `peirce_from_dne`, `de_morgan_classical`, `implies_to_or`, `contrapositive_converse`. No pueden darse por sabidos | escrito |
| universo, nivel; la torre de `Type` | 15.1 | Universo: tipo cuyos habitantes son tipos. `Nat : Type : Type 1 : Type 2`…; `Type 0` es `Type`. Se sube de piso al usar tipos como datos (`List Type : Type 1`, `Catalog`). Cada tipo vive en un solo universo (sin cumulatividad; ejercicio 15.3) | escrito |
| por qué no `Type : Type`; paradoja de Girard | 15.2 | `example : Type := Type` da `Type mismatch … of sort`. Con un universo que se contiene a sí mismo hay un término cerrado de `False` (Girard 1972; enunciado, no demostrado). El conjunto de todos los conjuntos de Russell, marcado como analogía | escrito |
| `Sort u`, `Prop = Sort 0`, `Type u = Sort (u + 1)` | 15.3 | Una sola jerarquía; `Sort u : Sort (u + 1)`; `Prop : Type`, luego `List Prop` y `Prop → Prop` están en `Type`. Error `Invalid universe level for field` (los niveles del mensaje son los de `Sort`) | escrito |
| polimorfismo de universos, `universe u`, `.{u}` | 15.3 | `universe u v` declara variables de universo; `def idSort {α : Sort u}` vale en todos los pisos; `idSort.{0}`; `Type u_1` y `Sort u` de los caps. 10 y 14, ya explicados. Los niveles no son valores `Nat`. Sin declarar `u`, Lean la añade solo (aviso) | escrito |
| universo de un tipo compuesto; `max` | 15.3 | `α → β`, `α × β`, `α ⊕ β : Type (max u v)`; `List α`, `Option α : Type u`; una estructura no vive más abajo que sus campos. `Pair.{u, v}` propio | escrito |
| `=` y `rfl` (mínimo, adelantado desde 16.5); igual por definición | 15.4 | `a = b` es una proposición; `rfl` la prueba cuando Lean comprueba, calculando, que los dos lados son la misma expresión. Solo como instrumento de medida: no se ha visto `Eq`, ni reescritura, ni `≠`. Fallo: `Type mismatch rfl has type ?m = ?m` | escrito |
| irrelevancia de pruebas (definicional) | 15.4 | Si `h1 h2 : P` con `P : Prop`, `h1 = h2` por `rfl`: regla del verificador, que no mira las pruebas. Ejemplos: `Or.inl p.1 = Or.inr p.2`, `CH.swap ⟨x, y⟩ = ⟨y, x⟩`; contraste con `Sum`. Motivos: uso matemático, datos con pruebas (`structure Checked (P : Prop)`: `value : Nat`, `ok : P`), borrado. Explica el `#reduce` de 14.9 | escrito |
| impredicatividad de `Prop`; predicatividad de `Type u`; `imax` | 15.5 | Un tipo función con resultado en `Prop` es una proposición, sea cual sea el universo del argumento: `(A : Prop) → A → A : Prop` frente a `(α : Type) → α → α : Type 1`. `idProp` se aplica a su enunciado y a sí mismo; `idType` no. Regla general `Sort (imax u v)`. `∀` sigue sin escribirse (solo en respuestas; se teclea `(A : Prop) → …`); Lean muestra `Nat → False` como `∀ (a : Nat), False` | escrito |
| borrado de pruebas | 15.6 | Al compilar se eliminan argumentos, campos y resultados de tipo proposición (y los tipos). `#eval certified` muestra `{ value := 5, ok := _ }` aunque la prueba sea `Classical.em True` | escrito |
| restricción de eliminación (primera versión); eliminación grande | 15.6 | El análisis por casos sobre una prueba solo puede concluir una proposición (`side : A ∨ B → Bool` se rechaza: `Or.casesOn can only eliminate into Prop`); razón: con irrelevancia daría `true = false`. `False` y `And` sí eliminan hacia `Type` (eliminación de singleton, solo nombrada: 17.6). `∃` queda para el 17 | escrito |
| `Bool` frente a `Prop` (primer contacto) | 15.7 | `Bool`: tipo de datos con dos valores que se calculan; `Prop`: universo de tipos que se demuestran. Tercero excluido booleano por `match` y `rfl`. `(true : Prop)` es `true = true`; `#eval 2 < 3` ejecuta un procedimiento de decisión; `failed to synthesize Decidable …`. Se cierra en 21.3 | escrito |
| Cálculo de Construcciones Inductivas; tipo cociente (solo nombrado) | 15.8 | Lean: variante del CIC con universos `Sort u` (`Prop` impredicativo e irrelevante, `Type u` predicativo), tipos función dependientes, tipos inductivos y cocientes; más tres axiomas (cap. 25) | escrito |
| kernel; elaborador (elaborator) | 15.8 | Kernel: componente pequeño que recibe nombre, tipo y término y comprueba que el término tiene el tipo; conoce funciones, universos, tipos inductivos e igualdad por definición; no conoce notaciones, implícitos, tácticas ni la comprobación de terminación. Elaborador: convierte lo escrito en un término completo. En este capítulo se dice «kernel» porque «núcleo» nombra también la biblioteca. `set_option pp.explicit true in #print` | escrito |
| familia de tipos (type family); índice; tipo dependiente (dependent type); `Tuple α n` | 16.1 | Función que devuelve tipos (`Nat → Type`); un tipo dependiente es el que menciona un valor. `Tuple α n` por recursión sobre `n` (`Tuple Nat 2` se despliega en `Nat × Nat × Unit`) | escrito |
| familia inductiva; `Vec α n`; parámetros e índices (versión suficiente) | 16.1 | `inductive Vec (α : Type) : Nat → Type` con `nil : Vec α 0` y `cons {n} (head : α) (tail : Vec α n) : Vec α (n + 1)`: antes de los dos puntos, parámetro (fijo); después, índice (cada constructor elige el suyo). Funciones `Vec.head` (total, sin caso `nil`), `Vec.toList`, `Vec.map`, `Vec.zip`. Errores: `Type mismatch` por longitud; `Vec.nil.head`. En profundidad: cap. 23 | escrito |
| tipo función dependiente (Π), `(x : α) → β x`; reglas (Π-Form), (Π-Intro), (Π-Elim) | 16.2 | El tipo del resultado depende del valor del argumento; al aplicar se sustituye, `e₁ e₂ : B[x := e₂]`. Universo `Sort (imax u v)`, en una frase. El orden del contexto importa. Ejemplo: `Vec.replicate : (n : Nat) → α → Vec α n` | escrito |
| `α → β` como caso particular de Π | 16.3 | La flecha es el Π cuyo codominio no menciona la variable; Lean la muestra así cuando el nombre no se usa. Las reglas de →, y de ahí las de la implicación, son las de Π | escrito |
| predicado (`α → Prop`); relación (`α → α → Prop`); predicado booleano | 16.4 | Función que a cada valor le asigna una proposición; no se calcula, se demuestra. El «predicado» `α → Bool` del capítulo 10 pasa a llamarse predicado booleano. Ejemplos: `IsZero`, `Twice` | escrito |
| `∀ x : α, p x`; (∀I), (∀E); instanciar; verdad por vacuidad | 16.4 | Notación de `(x : α) → p x` con codominio en `Prop`: probarlo es escribir una función, usarlo es aplicarla. Teoremas del texto: `add_zero_all`, `all_imp`, `all_and`, `all_or`, `refl_of_symm_trans`; en la biblioteca `forall_imp`, `forall_and`. `∀` sobre tipo vacío: siempre demostrable. Aviso del linter con `fun n => rfl` (se escribe `fun _ => rfl` o `show … from rfl`) | escrito |
| `rfl` con variables; regla de conversión (Conv); prueba por casos sobre tipo finito | 16.5 | `n + 0 = n` sale por `rfl` y `0 + n = n` no (`Nat.add` hace recursión en el segundo argumento); con variables solo se calcula lo que las ecuaciones permiten. `Light`, `Light.next`, `next_three` por `match` con `rfl` en cada caso. (Conv): tipos iguales por definición son intercambiables (`Vec α (n + 0)` vale por `Vec α n`; `Vec α (0 + n)` no). Sin desglosar en β, δ, ι, η. La prueba de `0 + n = n` queda prometida para los caps. 18 y 22 | escrito |
| argumentos implícitos, entendidos; implícito de valor; `@`; implícitos estrictos `⦃⦄` (solo en «Para profundizar») | 16.6 | Las llaves son una marca sobre el ligador de un Π, no otro tipo de función; también hay implícitos que son valores (`{n : Nat}` de `Vec.cons`). `Vec.fill` y su error cuando no hay de dónde deducir. `∀ {x}` en hipótesis. Leídos de la biblioteca: `Nat.le_refl`, `Nat.le_succ`, `Nat.le_trans` (`≤` como relación opaca), `Equivalence` | escrito |
| los genéricos, revisitados; fila 11 de la tabla de Curry–Howard | 16.7 | Tabla de seis usos de Π (función, genérica, dependiente, implicación, ∀ sobre datos, ∀ sobre proposiciones). `imp_self_all`, `em_of_dne`. La fila 11 de la tabla de 4.2 queda completa, con `add_zero_all` como ejemplo; la fila 12 se anuncia para el cap. 17 | escrito |
| resultados de los ejercicios del cap. 16 (no darlos por sabidos) | 16, ejercicios | `Vec.tail`, `Vec.snoc`, `Vec.zipWith`, `Vec.append` (con `Vec α (m + n)`; con `n + m` falla); `all_trans`, `all_iff`, `all_contrapositive`, `asymm_of_irrefl_trans`, `symm_of_refl_euclid`; `Light.prev`; `Impossible`; `dne_of_em`, `dne_of_peirce`; codificaciones `FalseEnc`, `AndEnc`; `LeibnizEq` (refl, trans, symm) | escrito |
| par dependiente (Σ), `Sigma`, `(x : α) × β x`, `Σ x : α, β x`; reglas (Σ-Form), (Σ-Intro), (Σ-Elim₁), (Σ-Elim₂) | 17.1 | Par `⟨a, b⟩` con `a : α` y `b : β a`; estructura de la biblioteca (`Sigma.mk`, `.1`/`.2`, `.fst`/`.snd`); el tipo de `e.2` es `β e.1`. Universo `Type (max u v)`. Ejemplo: `(n : Nat) × Vec Char n`. `Vec` se repite dentro de `namespace Dep` (con `toList`; sin `map`, `zip` ni `replicate`) | escrito |
| `let ⟨a, b⟩ := …`; `Vec.filter` | 17.1 | Patrón de constructor anónimo en un `let` (como `let (a, b) := …`, para tipos que no son `Prod`). `Vec.filter` devuelve `(m : Nat) × Vec α m`: la longitud la decide la función mirando los datos | escrito |
| `Prod` como caso sin dependencia; registro dependiente (dependent record) | 17.1 | `α × β` y `(_ : α) × β` son tipos distintos en Lean (dos estructuras), con conversiones `toProd`/`ofProd`. Una `structure` cuyo campo menciona a otro anterior es un par dependiente con nombres (`SizedText`). Unión discriminada de TypeScript, como analogía | escrito |
| subtipo, `Subtype`, `{ x : α // p x }`, `.val`, `.property`; tipo refinado (refinement type) | 17.2 | Dato con una prueba sobre él (generaliza `Checked` de 15.4 vía `Refined`). Vive en el universo de `α`; dos valores con el mismo dato son iguales por `rfl`; al compilar queda el dato. `Pos`, `Pos.succ` (postcondición en el tipo), `Pos.pred` (precondición; caso imposible cerrado con `absurd h (Nat.lt_irrefl 0)`) | escrito |
| `<` sobre `Nat` (como relación opaca); `Nat.zero_lt_succ`, `Nat.lt_irrefl`, `Nat.lt_add_one`, `Nat.lt_of_succ_lt_succ` | 17.2 | Solo se leen los tipos y se aplican, como con `≤` en 16.6. No se ha visto cómo se define `<` ni una prueba general de `k < n` (cap. 21) | escrito |
| `Fin n`, `Fin.val`, `Fin.isLt`; literales de `Fin n`; `Vec.get` | 17.2 | Estructura propia con la forma de `{ k : Nat // k < n }`; `n` habitantes. Valores: `⟨k, h⟩` o un literal (instancia `OfNat`), que es modular: `(7 : Fin 5)` es `2`. `Vec.get : Vec α n → Fin n → α`, acceso total sin `Option` | escrito |
| `∃ x : α, p x`, `Exists`, `Exists.intro`, testigo, `⟨w, h⟩`; (∃I), (∃E) | 17.3 | Tipo inductivo de `Prop` (no estructura) con un constructor: testigo y prueba. `∃ x y, …` y `⟨a, b, h⟩`. Fila 12 de la tabla de 4.2: `square_49 : ∃ n : Nat, n * n = 49 := ⟨7, rfl⟩` | escrito |
| eliminación de `∃`: `match h with \| ⟨w, hw⟩ => …`, `let ⟨w, hw⟩ := h`, `fun ⟨w, hw⟩ => …`, `Exists.elim` | 17.3 | Cuatro escrituras del mismo término; `Exists.elim` es (∃E) como tipo, con `{b : Prop}`. `∃` no tiene proyecciones (`h.1`: `Invalid projection: Cannot project a value of non-propositional type`); una `structure … : Prop` con un campo de datos se rechaza. `ex_weaken` | escrito |
| las tres variantes y sus universos; por qué `∃` vive en `Prop` | 17.4 | `Sigma`: `Type (max u v)`, dato + dato; `Subtype`: `Type u`, dato + prueba; `Exists`: `Prop`, testigo que se borra. `∃` en `Prop` para combinarse con las conectivas (`¬{ … }` es un error de tipos), por impredicatividad y por irrelevancia. `exists_of_sub`: de subtipo a `∃` | escrito |
| restricción de eliminación (completa) | 17.5 | De una prueba de `∃ x, p x` no se extrae el testigo como dato: `recursor Exists.casesOn can only eliminate into Prop` (con `match`, `let`, `fun ⟨⟩`), `Type mismatch … of sort Prop` (con `Exists.elim`). Razón: `(⟨3, rfl⟩ : ∃ n, n + 0 = n) = ⟨5, rfl⟩` por `rfl`, luego `witness` daría `3 = 5`. Dentro de una prueba el testigo se usa libremente. Quien necesite el dato pide `Subtype` o `Sigma` | escrito |
| eliminación de singleton (singleton elimination) | 17.6 | Una proposición inductiva con a lo sumo un constructor cuyos argumentos son todos pruebas puede eliminarse hacia `Type`: `False`, `True`, `And`, `Iff`, y `a = b` (anunciada; cap. 18). No: `Or`, `Exists`, `Nonempty`. Experimentos `Wrap` (sí) y `Boxed` (no). Uso: `absurd`/`False.elim` en programas | escrito |
| `Nonempty`, `Nonempty.intro`, `⟨a⟩`; `Nonempty` frente a `Inhabited` | 17.6 | Proposición «`α` tiene algún habitante» (equivale a `∃ _ : α, True`); `Inhabited α` es el dato. De `Inhabited` a `Nonempty` siempre (`nonempty_of_inhabited`); al revés, restricción de eliminación (`pick` rechazada) | escrito |
| `Classical.choice`, `Classical.ofNonempty`, `Classical.not_forall` (solo nombrados) | 17.6, 17.7 | `Classical.choice : Nonempty α → α` es un axioma (axioma de elección), sin código; cap. 25. No se usan | escrito |
| `∀` y `∃` juntos: `ex_and`, `not_ex_iff`, `ex_not`, `ex_all_swap` | 17.7 | `(∃ x, p x ∧ q x) → (∃ x, p x) ∧ (∃ x, q x)`; `¬(∃ x, p x) ↔ ∀ x, ¬p x`; `(∃ x, ¬p x) → ¬∀ x, p x`; `(∃ x, ∀ y, r x y) → ∀ y, ∃ x, r x y`. El recíproco `¬(∀ x, p x) → ∃ x, ¬p x` no es constructivo (enunciado, no demostrado; con `dne` como hipótesis en el ejercicio 17.7). Núcleo: `not_exists`, `not_forall_of_exists_not`, `Exists.imp` | escrito |
| `Eq`, `rfl` | 18.2 | La igualdad como tipo inductivo con un constructor | planificado |
| igualdad definicional / proposicional | 18.3 | Iguales por cómputo / iguales por una prueba | planificado |
| `Eq.subst`, `▸` | 18.4 | Sustituir iguales por iguales | planificado |
| `Eq.symm`, `Eq.trans`, `congrArg` | 18.5 | Simetría, transitividad, congruencia | planificado |
| prueba recursiva | 18.6 | Teorema definido por recursión estructural | planificado |
| `==` frente a `=`; `≠` | 18.7 | Función booleana frente a proposición | planificado |
| `calc` (modo término) | 18.8 | Cadena de pasos transitivos | planificado |

## Partes IV–VII

| Concepto | Cap./sección | Definición en una línea | Estado |
|---|---|---|---|
| táctica, `by`, meta, hipótesis | 19.1 | Metaprograma que construye un término; estado de prueba | planificado |
| `intro`, `exact`, `apply`, `assumption` | 19.2 | Tácticas de implicación y cierre | planificado |
| `constructor`, `·`, `<;>` | 19.3 | Aplicar el constructor; focalizar; combinar | planificado |
| `cases`, `rcases`, `obtain`, `left`, `right` | 19.4 | Análisis por casos y elección de lado | planificado |
| `exfalso`, `contradiction` | 19.5 | Cambiar la meta a `False`; cerrar por hipótesis contradictorias | planificado |
| `exists` | 19.6 | Dar el testigo de un `∃` | planificado |
| `show_term` | 19.8 | Muestra el término construido por una táctica | planificado |
| `sorryAx` | 19.9 | Axioma que deja `sorry` | planificado |
| `rw`, `rw … at`, `←` | 20.1 | Reescribir con una igualdad | planificado |
| `calc` (tácticas) | 20.3 | Cadena de pasos, cada uno con su justificación | planificado |
| `have`, `show` (tácticas), `unfold`, `subst` | 20.4–20.5 | Estructurar; desplegar definiciones; sustituir variables | planificado |
| `rfl` (táctica) | 21.1 | Cierra metas reflexivas por cómputo | planificado |
| `Decidable`, `DecidableEq` | 21.2 | Clase: hay un algoritmo que decide la proposición | planificado |
| `decide` | 21.2 | Prueba evaluando la instancia `Decidable` | planificado |
| `Bool` frente a `Prop` | 21.3 | Dato que se computa frente a enunciado que se prueba | planificado |
| `simp`, `simp only`, `@[simp]`, `simp?` | 21.4 | Reescritura automática con un conjunto de lemas | planificado |
| `omega` | 21.5 | Decide aritmética lineal sobre `Nat` e `Int` | planificado |
| `grind` | 21.6 | Automatización general (cierre de congruencia, casos, aritmética) | planificado |
| axioma, `#print axioms` (mínimo) | 21.7 | Constante aceptada sin prueba; lista de los que usa un teorema | planificado |
| `a[i]` con prueba de cota; `decreasing_by` | 21.8 | Acceso verificado; probar a mano que la medida decrece | planificado |
| recursor, `Nat.rec` | 22.2 | Principio de recursión/inducción generado para cada tipo inductivo | planificado |
| `induction … with`, hipótesis de inducción | 22.3 | Táctica de inducción estructural | planificado |
| `generalizing` | 22.5 | Hipótesis de inducción cuantificada sobre otras variables | planificado |
| predicado inductivo | 23.1 | `inductive` con valores en `Prop`: definido por sus reglas | planificado |
| parámetro / índice | 23.4 | Fijo en toda la familia / varía por constructor | planificado |
| inducción sobre derivaciones, inversión | 23.3 | Inducir sobre la prueba; `cases` sobre una hipótesis inductiva | planificado |
| semántica relacional de `Expr` | 23.7 | Relación «`e` evalúa a `v`» definida por reglas | planificado |
| especificación | 24.1 | Enunciado que una función debe cumplir | planificado |
| `Sorted`, permutación | 24.4 | Predicados de la especificación de la ordenación | planificado |
| verificación extrínseca / intrínseca | 24.6 | Teorema aparte / propiedad en el tipo | planificado |
| `axiom`; `propext`, `Quot.sound`, `Classical.choice` | 25.2 | Los tres axiomas del núcleo | planificado |
| `funext` | 25.3 | Extensionalidad de funciones, derivada de `Quot.sound` | planificado |
| `Classical.em`, teorema de Diaconescu | 25.4 | El tercero excluido se deriva de los axiomas | planificado |
| `Classical.byContradiction`, `by_cases` | 25.5 | Reducción al absurdo; análisis por casos sobre una proposición | planificado |
| `noncomputable` | 25.7 | Definición sin código ejecutable | planificado |
| `#print axioms` (completo) | 25.8 | Auditoría de axiomas; qué añaden `grind` y `omega` | planificado |
| Mathlib | 26 | Biblioteca matemática de la comunidad | planificado |
| `by_contra`, `push_neg`, `ring`, `linarith`, `norm_num`, `use` | 26 | Tácticas de Mathlib | planificado |
| `exact?`, `apply?`, `rw?` | 26 | Búsqueda de lemas | planificado |
