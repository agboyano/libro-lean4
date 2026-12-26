# Apéndice A. Glosario español–inglés

Los términos técnicos del libro, en orden alfabético, con su equivalente en inglés, una definición de una línea y la sección donde se explican. El término inglés es el que encontrarás en la documentación de Lean, en los mensajes de error y en los demás libros.

Los nombres propios de Lean (`Nat`, `simp`, `Classical.choice`) no están aquí: las tácticas están en el [Apéndice C](C-chuleta-tacticas.md), la sintaxis en el [Apéndice D](D-chuleta-lenguaje.md) y los símbolos en el [Apéndice E](E-unicode.md). Al final hay un índice inverso, del inglés al español.

Cuando un término tiene dos secciones, la primera es donde aparece y la segunda donde se trata por completo.

## A

| Español | Inglés | Definición | Sección |
|---|---|---|---|
| abstracción | abstraction | El término $\lambda x.\, e$: una función anónima | 3.2 |
| acción | action | Valor de tipo `IO α`: describe algo que, al ejecutarse, tiene efectos y produce un `α` | 12.7 |
| acumulador | accumulator | Argumento adicional que lleva el resultado parcial de una recursión | 9.2 |
| adscripción de tipo | type ascription | `(e : T)`: indica a Lean el tipo que debe tener `e` | 7.7 |
| alfa-equivalencia | alpha-equivalence | Dos términos que solo difieren en los nombres de sus variables ligadas | 3.2 |
| alternativa | alternative, match arm | Cada rama `\| patrón => expresión` de un `match` | 8.2 |
| análisis descendente recursivo | recursive descent | Técnica de análisis sintáctico: una función por regla de la gramática | 13.5 |
| análisis por casos | case analysis | Examinar con qué constructor se hizo un valor; eliminación de una suma o una disyunción | 3.5, 8.2 |
| analizador léxico | lexer, tokenizer | Convierte el texto en una lista de tokens | 13.4 |
| analizador sintáctico | parser | Convierte la lista de tokens en un árbol de sintaxis | 13.5 |
| anotación de tipo | type annotation | El `: T` que acompaña a un nombre en una declaración | 7.2 |
| aplicación | application | Usar una función sobre un argumento: $e_1\ e_2$, `f x` | 3.2, 7.1 |
| aplicación parcial | partial application | Dar a una función currificada menos argumentos de los que admite | 3.1, 7.3 |
| árbol de derivación | derivation tree | Demostración formal escrita como árbol de usos de reglas | 2.2 |
| árbol de sintaxis abstracta | abstract syntax tree (AST) | Representación de una expresión como dato, sin los detalles de su escritura | 13.2 |
| argumento de instancia | instance argument | Argumento `[C α]`, que Lean busca en la tabla de instancias | 11.3 |
| argumento implícito | implicit argument | Argumento `{α : Type}`, que Lean deduce de los demás | 10.1, 16.6 |
| axioma | axiom | Constante declarada sin término; el kernel la admite sin comprobarla | 5.6, 25.2 |
| axioma de elección | axiom of choice | `Classical.choice`: de la prueba de que un tipo no es vacío, un elemento | 17.6, 25.4 |
| azúcar sintáctico | syntactic sugar | Notación que se traduce a otra más básica, como `do` a `>>=` | 12.5 |

## B

| Español | Inglés | Definición | Sección |
|---|---|---|---|
| base de confianza | trusted computing base | Lo que hay que dar por bueno para fiarse de un teorema: enunciado, kernel, axiomas | 24.7 |
| beta-reducción | beta-reduction | El paso de cálculo $(\lambda x.\, e_1)\ e_2 \leadsto e_1[x := e_2]$ | 3.3 |
| biblioteca | library | Código reutilizable; la estándar de Lean, o Mathlib | 6.4, 26.1 |
| borrado (de un juicio) | erasure | Quitar de un juicio de tipado los términos, para leer la fórmula que queda | 4.1 |
| borrado de pruebas | proof erasure | Al compilar, las pruebas y los tipos se eliminan del programa | 12.8, 15.6 |
| bucle de lectura y evaluación | read–eval–print loop (REPL) | Programa que lee una línea, la evalúa, muestra el resultado y repite | 13.7 |

## C

| Español | Inglés | Definición | Sección |
|---|---|---|---|
| caché (de Mathlib) | cache | Los archivos ya compilados de Mathlib, que se descargan en lugar de compilarlos | 6.6, 26.2 |
| cadena de relaciones | chain of relations | Los pasos de un bloque `calc`, que pueden mezclar `=`, `≤` y `<` | 20.3 |
| cálculo de construcciones inductivas | calculus of inductive constructions (CIC) | La familia de teorías de tipos a la que pertenece la de Lean | 15.8 |
| cálculo lambda | lambda calculus | Lenguaje mínimo de funciones: variables, abstracción y aplicación | 3.2 |
| cálculo lambda simplemente tipado | simply typed lambda calculus | El cálculo lambda con tipos base y tipos función | 3.4 |
| campo | field | Cada componente con nombre de una estructura | 8.1 |
| captura de variables | variable capture | Error de una sustitución mal hecha: una variable libre queda ligada | 3.2 |
| cierre de congruencia | congruence closure | Deducir igualdades a partir de otras por sustitución; lo usa `grind` | 21.6 |
| cierre reflexivo-transitivo | reflexive-transitive closure | La menor relación reflexiva y transitiva que contiene a una dada | 23.5 |
| clase de tipos | type class | Estructura cuyos valores, las instancias, busca Lean a partir del tipo | 11.2 |
| cociente (tipo) | quotient type | Tipo obtenido de otro declarando iguales los elementos relacionados | 15.8, 25.3 |
| código de salida | exit code | Número que un programa devuelve al sistema al terminar | 12.8 |
| coerción | coercion | Conversión que Lean inserta sola cuando el tipo no encaja | 11.4 |
| coherencia | coherence | Que haya una sola instancia por clase y tipo | 11.7 |
| coincidencia de patrones | pattern matching | Comparar un valor con patrones y dar nombre a sus partes | 8.2 |
| combustible | fuel | Argumento numérico que acota los pasos de una recursión para hacerla estructural | 9.5 |
| completitud | completeness | Todo lo verdadero es demostrable; de un programa: acepta todo lo que debe | 5.1, 23.3 |
| conclusión | conclusion | Lo que afirma una regla, bajo la barra; lo que queda a la derecha de `⊢` | 2.2 |
| confluencia | confluence | Dos reducciones distintas de un término siempre pueden reunirse | 3.3 |
| conjunto de simplificación | simp set | Los lemas marcados `@[simp]`, con los que reescribe `simp` | 21.4 |
| consistencia | consistency | Lo falso no es demostrable; el tipo vacío no tiene habitantes | 2.7, 4.6 |
| constructor | constructor | Cada una de las formas de construir un valor de un tipo inductivo | 8.2 |
| constructor anónimo | anonymous constructor | `⟨a, b⟩`: aplica el único constructor del tipo esperado | 8.1 |
| constructor de tipos | type constructor | Lo que, aplicado a un tipo, da un tipo: `List`, `Option` | 12.4 |
| constructor inteligente | smart constructor | Función que construye un valor simplificándolo de paso | 13.6 |
| contexto | context | Las hipótesis, o las variables con su tipo, de un juicio: $\Gamma$ | 2.2, 3.4 |
| continuación | continuation | «El resto del cálculo», tratado como una función | 5.5 |
| corrección | soundness; correctness | Todo lo demostrable es verdadero; de un programa: cumple su especificación | 2.6, 23.3, 24.1 |
| correspondencia de Curry-Howard | Curry–Howard correspondence | Proposiciones son tipos, demostraciones son programas | 4.1 |
| currificación | currying | Ver una función de varios argumentos como función que devuelve funciones | 3.1, 7.3 |

## D

| Español | Inglés | Definición | Sección |
|---|---|---|---|
| debilitamiento | weakening | Añadir hipótesis a un juicio derivable no lo estropea | 2.3 |
| decidible | decidable | Proposición para la que un programa determina si vale ella o su negación | 5.2, 21.2 |
| deducción natural | natural deduction | Sistema de pruebas con reglas de introducción y eliminación por conectiva | 2.2 |
| definición por ecuaciones | definition by equations, equation compiler | `def f : A → B` seguido de alternativas, sin `match` | 9.1 |
| demostración constructiva | constructive proof | La que no usa principios clásicos; contiene los datos que afirma que existen | 5.2 |
| dependencia | dependency | Paquete externo que un proyecto necesita | 6.6 |
| derivable | derivable | Que tiene una derivación | 2.2 |
| derivación | derivation | Demostración formal: un árbol de usos correctos de reglas | 2.2 |
| desarrollo dirigido por tipos | type-driven development | Escribir un programa de fuera adentro, rellenando huecos según el tipo que piden | 4.1 |
| descarga (de una hipótesis) | discharge | En ($\to$I), la hipótesis deja de estar pendiente | 2.3 |
| doble negación (eliminación de la) | double-negation elimination | $\lnot\lnot A \to A$; principio clásico | 5.3 |

## E

| Español | Inglés | Definición | Sección |
|---|---|---|---|
| efecto | effect, side effect | Lo que hace un programa además de calcular un valor: leer, escribir, fallar | 12.7 |
| elaborador | elaborator | La parte de Lean que convierte lo escrito en un término completo para el kernel | 15.8 |
| eliminación (regla de) | elimination rule | La regla que dice cómo se usa una conectiva | 2.3 |
| eliminación de singleton | singleton elimination | Excepción a la restricción de eliminación para proposiciones con un solo constructor de pruebas | 17.6 |
| eliminación grande | large elimination | Análisis por casos sobre una prueba para producir un dato | 15.6 |
| entorno | environment | Asignación de valores a las variables de una expresión | 13.2 |
| enumeración | enumeration | Tipo inductivo cuyos constructores no llevan datos | 8.2 |
| espacio de nombres | namespace | Prefijo común para un grupo de nombres | 7.8 |
| especificación | specification | Enunciado formal de lo que debe cumplir un programa | 24.1 |
| estado de prueba | proof state, tactic state | Las metas pendientes, cada una con sus hipótesis | 19.1 |
| estructura | structure | Tipo con un constructor y campos con nombre | 8.1 |
| evaluación estricta | strict (eager) evaluation | Los argumentos se evalúan antes de llamar a la función | 7.6 |
| ex falso quodlibet | ex falso quodlibet, principle of explosion | De lo falso se sigue cualquier cosa | 2.5 |
| exhaustividad | exhaustiveness | Que un análisis por casos cubra todos los constructores | 4.5, 8.4 |
| extensionalidad de funciones | function extensionality | Dos funciones iguales en cada punto son iguales: `funext` | 25.3 |
| extensionalidad de proposiciones | propositional extensionality | Dos proposiciones equivalentes son iguales: `propext` | 25.3 |

## F

| Español | Inglés | Definición | Sección |
|---|---|---|---|
| familia de tipos | type family | Función que devuelve tipos | 16.1 |
| familia inductiva | inductive family | Tipo inductivo con índices: cada constructor elige el suyo | 16.1, 23.4 |
| firma | signature | El tipo de una función: sus argumentos y su resultado | 1.1 |
| forma canónica | canonical form | Un valor cerrado y normal es una construcción de su tipo | 3.6 |
| forma normal | normal form | Término que ya no se puede reducir | 3.3 |
| fórmula | formula | Expresión de la lógica, hecha con letras y conectivas | 2.2 |
| función anónima | anonymous function, lambda | Función sin nombre: `fun x => e` | 3.1, 7.3 |
| función de orden superior | higher-order function | La que recibe o devuelve funciones | 10.4 |
| función dependiente | dependent function | Aquella cuyo tipo de resultado depende del valor del argumento | 16.2 |
| función genérica | generic function | La que tiene parámetros de tipo | 1.1, 10.1 |
| función pura | pure function | Su resultado depende solo de sus argumentos, y no tiene efectos | 7.6 |
| función total | total function | Termina y devuelve un resultado para toda entrada | 4.6, 9.3 |

## G–H

| Español | Inglés | Definición | Sección |
|---|---|---|---|
| gramática | grammar | Reglas que dicen qué secuencias de tokens son expresiones, y con qué estructura | 13.5 |
| guion de tácticas | tactic script, tactic block | La secuencia de tácticas tras un `by` | 19.1 |
| habitante | inhabitant | Valor de un tipo | 1.2, 3.4 |
| hipótesis | hypothesis, assumption | Lo que se supone; lo que hay a la izquierda de `⊢` | 2.2, 19.1 |
| hipótesis de inducción | induction hypothesis | El enunciado, supuesto para la parte menor; el resultado de la llamada recursiva | 9.6, 22.3 |
| hueco | hole | Lugar de un término aún sin escribir, con el tipo que debe tener y su contexto | 4.1, 19.1 |

## I

| Español | Inglés | Definición | Sección |
|---|---|---|---|
| identificador | identifier | Nombre de una definición, una variable o un tipo | 6.5 |
| igualdad definicional | definitional equality | La que el kernel comprueba calculando | 15.4, 18.3 |
| igualdad proposicional | propositional equality | `a = b` como proposición, que se demuestra | 18.3 |
| impredicatividad | impredicativity | Un `∀` sobre cualquier universo, con resultado en `Prop`, vive en `Prop` | 15.5 |
| índice | index | Argumento de una familia inductiva que cada constructor fija a su manera | 16.1, 23.4 |
| inducción estructural | structural induction | Inducción sobre la forma de un dato inductivo | 22.6 |
| inducción sobre derivaciones | rule induction | Inducción sobre la prueba de un predicado inductivo | 23.3 |
| inferencia de tipos | type inference | Lean deduce tipos que no se han escrito | 7.2 |
| Infoview | Infoview | Panel de VS Code que muestra los mensajes de Lean y el estado de prueba en el cursor | 6.3 |
| inmutabilidad | immutability | Los valores no cambian una vez creados | 7.6 |
| instancia | instance | Valor de una clase de tipos para un tipo concreto | 11.2 |
| instancia por omisión | default instance | La que se usa cuando nada determina el tipo, como `Nat` para un literal | 11.4 |
| instanciar | instantiate | Dar un valor concreto a la variable de un `∀` | 16.4 |
| interpolación de cadenas | string interpolation | `s!"…{e}…"`: insertar el valor de una expresión en un texto | 7.7 |
| interpretación BHK | BHK interpretation | Lectura de cada conectiva por lo que cuenta como prueba suya | 2.1 |
| introducción (regla de) | introduction rule | La regla que dice cómo se demuestra una conectiva | 2.3 |
| inversión | inversion | Deducir, de que un predicado inductivo vale, con qué regla pudo obtenerse | 23.3 |
| inyección | injection | Cada una de las dos maneras de construir un valor de una suma | 3.5 |
| inyectividad de constructores | constructor injectivity | Constructores iguales tienen argumentos iguales | 18.7 |
| irrelevancia de pruebas | proof irrelevance | Dos pruebas de la misma proposición son iguales por definición | 15.4 |

## J–L

| Español | Inglés | Definición | Sección |
|---|---|---|---|
| juicio | judgment | Afirmación sobre la que actúan las reglas: $\Gamma \vdash A$ | 2.2 |
| juicio de tipado | typing judgment | $\Gamma \vdash e : A$: en el contexto $\Gamma$, $e$ tiene tipo $A$ | 3.4 |
| kernel, núcleo | kernel | El programa pequeño que comprueba que un término tiene un tipo | 4.7, 15.8 |
| lema | lemma | Teorema auxiliar; en Lean no hay diferencia con `theorem` | 20.6 |
| lema auxiliar | auxiliary lemma, helper lemma | El que hace falta para que una inducción salga | 22.8 |
| lenguaje total | total language | Aquel en que todo programa aceptado termina | 1.5, 4.6 |
| ley de Peirce | Peirce's law | $((A \to B) \to A) \to A$; principio clásico | 5.4 |
| literal | literal | Valor escrito directamente en el código: `2`, `"hola"`, `[1, 2]` | 7.7 |
| lógica clásica | classical logic | La intuicionista más el tercero excluido | 5.1 |
| lógica intuicionista | intuitionistic logic | La de las once reglas, sin tercero excluido | 2.5, 5.2 |

## M

| Español | Inglés | Definición | Sección |
|---|---|---|---|
| manifiesto | manifest | `lake-manifest.json`: las versiones exactas de las dependencias | 6.4 |
| máquina de pila | stack machine | Máquina abstracta que opera sobre una pila de valores | 13.6 |
| medida | measure | Expresión que decrece en cada llamada recursiva | 9.4 |
| meta | goal | Lo que queda por demostrar: un hueco con su tipo y su contexto | 19.1 |
| metaprograma | metaprogram | Programa que produce programas; una táctica lo es | 19.8 |
| método (de una clase) | method | Cada operación que una clase de tipos exige | 11.2 |
| módulo | module | Un archivo `.lean`, visto desde otro que lo importa | 6.4, 7.8 |
| modus ponens | modus ponens | De $A \to B$ y $A$ se obtiene $B$; aplicar una función | 2.3 |
| mónada | monad | Constructor de tipos con `pure` y `bind`: una manera de encadenar pasos | 12.4 |

## N–O

| Español | Inglés | Definición | Sección |
|---|---|---|---|
| nivel (de universo) | universe level | El número `u` de `Type u` | 15.1 |
| no computable | noncomputable | Definición para la que no se genera código | 25.7 |
| normalización | normalization | Reducir hasta la forma normal; eliminar los rodeos de una derivación | 2.7, 3.3 |
| normalización fuerte | strong normalization | Toda secuencia de reducciones termina | 3.6 |
| notación de punto | dot notation | `e.f` por `T.f e`, cuando `e : T` | 7.1 |
| objetivo (de lake) | target | Lo que lake sabe construir: una biblioteca o un ejecutable | 6.4 |
| ocultación (de un nombre) | shadowing | Una declaración local tapa otra anterior del mismo nombre | 7.4 |
| operador de control | control operator | Operador que manipula la continuación, como call/cc | 5.5 |
| orden | command | Cada declaración de nivel superior de un archivo: `def`, `#eval`… | 7.1 |

## P

| Español | Inglés | Definición | Sección |
|---|---|---|---|
| pánico | panic | Fallo en ejecución que escribe un error y sigue con un valor de relleno | 10.5 |
| paquete | package | Unidad de distribución de lake: un proyecto con su configuración | 6.4 |
| par dependiente | dependent pair | Par cuyo segundo tipo depende del valor del primero | 17.1 |
| parametricidad | parametricity | Propiedad por la que una función genérica no puede inspeccionar sus tipos y se comporta igual con todos; no es la totalidad, y el libro no la necesita | 1.4 |
| parámetro (de un tipo inductivo) | parameter | Argumento fijo, el mismo en todos los constructores | 16.1, 23.4 |
| parámetro de tipo | type parameter | Argumento que es un tipo | 1.1, 10.1 |
| paso reversible | invertible rule | Paso hacia atrás que nunca cambia un juicio derivable por otro que no lo es; lo contrario es una decisión | 2.6, 19.7 |
| patrón | pattern | Forma con la que se compara un valor en un `match` | 8.2 |
| permutación | permutation | Dos listas con los mismos elementos, quizá en otro orden; relación `Perm` | 24.4 |
| plantilla | template | Esqueleto de proyecto que crea `lake new` | 6.4 |
| plegado de constantes | constant folding | Calcular al compilar las operaciones entre constantes | 13.6 |
| polimorfismo | polymorphism | Una definición que vale para muchos tipos | 10.1 |
| polimorfismo de universos | universe polymorphism | Una definición que vale en todos los niveles | 15.3 |
| predicado | predicate | Función a `Prop`: `α → Prop` | 16.4 |
| predicado inductivo | inductive predicate | Predicado definido por reglas, como tipo inductivo en `Prop` | 23.1 |
| premisa | premise | Cada juicio que una regla necesita, sobre la barra | 2.2 |
| preservación de tipos | type preservation, subject reduction | Reducir un término no cambia su tipo | 3.6 |
| procedimiento de decisión | decision procedure | Algoritmo que resuelve todas las preguntas de una clase | 21.5 |
| producto (tipo) | product type | Tipo de los pares | 3.5, 10.2 |
| proposición | proposition | Enunciado que puede tener prueba; en Lean, un tipo de `Prop` | 2.2, 14.1 |
| proyección | projection | Función que extrae un campo de una estructura o un par | 3.5, 8.1 |
| prueba por reflexión | proof by reflection | Probar una proposición ejecutando un procedimiento que la decide | 21.2 |

## R

| Español | Inglés | Definición | Sección |
|---|---|---|---|
| razonamiento ecuacional | equational reasoning | Sustituir iguales por iguales | 7.6 |
| razonamiento hacia atrás | backward reasoning | Partir de la meta y reducirla a metas más simples | 2.6, 19.2 |
| razonamiento hacia delante | forward reasoning | Partir de las hipótesis y añadirles consecuencias hasta llegar a la meta | 20.1, 20.4 |
| recursión bien fundada | well-founded recursion | La que se justifica con una medida que decrece | 9.4 |
| recursión de cola | tail recursion | La llamada recursiva es lo último que se hace | 9.2 |
| recursión estructural | structural recursion | Cada llamada recibe una parte de uno de los argumentos, siempre el mismo; una parte es un valor del mismo tipo guardado en el constructor, o una parte de él | 9.1 |
| recursión mutua | mutual recursion | Dos o más funciones que se llaman entre sí | 9.1 |
| recursor | recursor | La función `T.rec` que cada tipo inductivo trae consigo | 22.2 |
| redex | redex | Lugar de un término donde se puede dar un paso de reducción | 3.3 |
| reducción al absurdo | proof by contradiction | Demostrar $A$ refutando $\lnot A$; principio clásico | 5.3, 25.5 |
| registro dependiente | dependent record | Estructura en que el tipo de un campo depende de otro campo | 17.1 |
| regla de conversión | conversion rule | Si un término tiene un tipo, tiene cualquier otro definicionalmente igual | 16.5 |
| regla de inferencia | inference rule | Premisas sobre una barra, conclusión debajo | 2.2 |
| relación | relation | Predicado de dos argumentos: `α → α → Prop` | 16.4 |
| resolución de instancias | instance resolution, typeclass synthesis | La búsqueda con la que Lean encuentra una instancia | 11.3 |
| restricción de eliminación | elimination restriction | De una prueba no se puede extraer un dato | 15.6, 17.5 |
| revisión | revision | Versión exacta de una dependencia | 6.6 |
| rodeo | detour | Introducción seguida de la eliminación de la misma conectiva | 2.7 |

## S

| Español | Inglés | Definición | Sección |
|---|---|---|---|
| semántica de paso grande | big-step semantics | Relación que dice directamente a qué valor se evalúa una expresión | 23.7 |
| sentencia | statement | En Python y TypeScript, lo que se ejecuta por su efecto y no vale nada; Lean no las tiene | 7.1 |
| sistema de tipos basado en conjuntos | set-theoretic types | Los tipos son conjuntos de valores y se combinan con unión, intersección y complemento; solo nombrado | 4.5 |
| sobrecarga | overloading | Un mismo nombre para operaciones distintas según el tipo | 11.1 |
| subtipo | subtype | `{ x : α // p x }`: un dato con una prueba sobre él | 17.2 |
| suma (tipo) | sum type | Tipo con varias variantes, cada una con sus datos | 3.5, 8.3 |
| sustitución | substitution | Reemplazar una variable por un término: $e[x := s]$ | 3.2 |

## T

| Español | Inglés | Definición | Sección |
|---|---|---|---|
| táctica | tactic | Orden que construye parte de un término de prueba | 4.7, 19.1 |
| tautología | tautology | Fórmula verdadera en todas las filas de su tabla de verdad | 1.3 |
| tercero excluido | excluded middle | $A \lor \lnot A$; principio clásico | 2.6, 5.1 |
| término | term | Expresión del lenguaje | 3.2, 6.5 |
| término cerrado | closed term | El que no tiene variables libres | 3.2 |
| término de prueba | proof term | El término que es una demostración | 4.1 |
| testigo | witness | El valor concreto que demuestra un «existe» | 4.2, 17.3 |
| tipo dependiente | dependent type | Tipo que menciona un valor | 4.2, 16.1 |
| tipo envoltorio | wrapper type, newtype | Estructura de un solo campo, para dar otras instancias al mismo dato | 11.7 |
| tipo habitado | inhabited type | El que tiene al menos un valor | 1.2 |
| tipo inductivo | inductive type | Tipo definido por sus constructores | 8.2 |
| tipo recursivo | recursive type | Tipo inductivo que aparece en los argumentos de sus constructores | 8.5 |
| tipo refinado | refinement type | Tipo de datos restringido por una propiedad | 17.2 |
| tipo vacío | empty type | El que no tiene valores | 1.2 |
| token | token | Unidad léxica: un número, un nombre, un operador | 6.5, 13.4 |
| toolchain | toolchain | Conjunto de herramientas de una versión de Lean: `lean`, `lake` y la biblioteca | 6.1 |
| totalidad | totality | Propiedad de un lenguaje total | 4.6, 9.3 |

## U–V

| Español | Inglés | Definición | Sección |
|---|---|---|---|
| unificar | unify | Encontrar valores para los huecos que hagan coincidir dos expresiones | 19.2 |
| unión discriminada | discriminated (tagged) union | Suma en la que cada variante lleva una etiqueta | 4.5 |
| unit (tipo) | unit type | El tipo con un único valor; corresponde a $\top$ | 3.5, 7.7 |
| universo | universe | Tipo cuyos habitantes son tipos: `Prop`, `Type`, `Type 1`… | 15.1 |
| variable libre | free variable | La que no está ligada por ninguna $\lambda$ | 3.2 |
| variable ligada | bound variable | La que introduce una $\lambda$, y solo tiene sentido dentro de su cuerpo | 3.2 |
| verdad por vacuidad | vacuous truth | Un `∀` sobre un tipo vacío, o una implicación de premisa falsa, valen | 16.4 |
| verificación extrínseca | extrinsic verification | Programa por un lado y teorema sobre él por otro | 24.6 |
| verificación intrínseca | intrinsic verification | La propiedad va en el tipo del programa | 24.6 |
| verificador de tipos | type checker | Programa que comprueba los tipos sin ejecutar | 1.1 |

## Índice inglés–español

Para quien llegue desde un mensaje de error o desde otro libro.

| Inglés | Español |
|---|---|
| abstract syntax tree | árbol de sintaxis abstracta |
| anonymous constructor | constructor anónimo |
| application | aplicación |
| assumption | hipótesis |
| axiom of choice | axioma de elección |
| bound variable | variable ligada |
| case analysis | análisis por casos |
| coercion | coerción |
| command | orden |
| completeness | completitud |
| context | contexto |
| currying | currificación |
| decidable | decidible |
| definitional equality | igualdad definicional |
| dependent function / pair / type | función dependiente / par dependiente / tipo dependiente |
| derivation | derivación |
| detour | rodeo |
| discharge | descarga |
| elaborator | elaborador |
| elimination rule | regla de eliminación |
| environment | entorno |
| erasure | borrado |
| excluded middle | tercero excluido |
| exhaustiveness | exhaustividad |
| exit code | código de salida |
| field | campo |
| forward reasoning | razonamiento hacia delante |
| free variable | variable libre |
| goal | meta |
| grammar | gramática |
| higher-order function | función de orden superior |
| hole | hueco |
| identifier | identificador |
| implicit argument | argumento implícito |
| index | índice |
| induction hypothesis | hipótesis de inducción |
| inductive family / predicate / type | familia inductiva / predicado inductivo / tipo inductivo |
| inference rule | regla de inferencia |
| inhabitant, inhabited type | habitante, tipo habitado |
| injection | inyección |
| instance | instancia |
| introduction rule | regla de introducción |
| invertible rule | paso reversible |
| judgment | juicio |
| kernel | kernel, núcleo |
| large elimination | eliminación grande |
| lexer | analizador léxico |
| measure | medida |
| monad | mónada |
| namespace | espacio de nombres |
| noncomputable | no computable |
| normal form | forma normal |
| overloading | sobrecarga |
| parser | analizador sintáctico |
| pattern matching | coincidencia de patrones |
| permutation | permutación |
| premise | premisa |
| proof by contradiction | reducción al absurdo |
| proof irrelevance | irrelevancia de pruebas |
| proof state | estado de prueba |
| proof term | término de prueba |
| quotient | cociente |
| recursor | recursor |
| refinement type | tipo refinado |
| rule induction | inducción sobre derivaciones |
| set-theoretic types | sistema de tipos basado en conjuntos |
| shadowing | ocultación |
| side effect | efecto |
| signature | firma |
| simp set | conjunto de simplificación |
| soundness | corrección |
| specification | especificación |
| statement | sentencia |
| strong normalization | normalización fuerte |
| structure | estructura |
| subject reduction | preservación de tipos |
| subtype | subtipo |
| sum type | tipo suma |
| tactic | táctica |
| tail recursion | recursión de cola |
| target | objetivo |
| template | plantilla |
| trusted computing base | base de confianza |
| type annotation | anotación de tipo |
| type ascription | adscripción de tipo |
| type class | clase de tipos |
| type family | familia de tipos |
| typing judgment | juicio de tipado |
| unify | unificar |
| unit type | tipo unit |
| universe | universo |
| vacuous truth | verdad por vacuidad |
| weakening | debilitamiento |
| well-founded recursion | recursión bien fundada |
| witness | testigo |
