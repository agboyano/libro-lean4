# Capítulo 27. Cómo seguir

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- decir qué has aprendido en este libro y qué ha quedado fuera, con nombres con los que buscarlo;
- elegir la siguiente lectura según lo que quieras hacer: programar, demostrar matemáticas, verificar programas o entender la teoría;
- usar el manual de referencia y las demás fuentes de consulta;
- preguntar en la comunidad de manera que te respondan;
- actualizar un proyecto a una versión más reciente de Lean, y saber qué esperar al hacerlo.

## Prerrequisitos

Todo el libro. Este capítulo no introduce conceptos nuevos ni tiene código, y no tiene ejercicios: los ejercicios, a partir de aquí, son los de los libros que recomienda.

Las direcciones web que aparecen respondían el 18 de diciembre de 2026, cuando se escribió el capítulo. Los títulos y los autores permiten encontrar cada recurso aunque la dirección cambie.

## Motivación: qué sabes y qué no

Conviene hacer inventario antes de elegir camino.

**Lo que sabes.** Sabes qué es una demostración formal y por qué es un programa (Parte I). Sabes programar en Lean con tipos inductivos, estructuras, recursión estructural, polimorfismo, clases y efectos (Parte II). Sabes leer y escribir proposiciones como tipos y pruebas como términos, con tipos dependientes, universos e igualdad (Parte III). Sabes construir esas pruebas con tácticas y entiendes qué término produce cada una (Parte IV). Sabes demostrar por inducción sobre datos y sobre derivaciones (Parte V), especificar y verificar un programa, y distinguir lo constructivo de lo clásico (Parte VI). Y sabes entrar en Mathlib (capítulo 26).

Sobre todo, tienes un modelo de lo que ocurre. Cuando Lean rechaza algo, puedes preguntarte qué término se esperaba y de qué tipo, en lugar de probar tácticas hasta que una funcione. Ese modelo es lo que este libro quería darte, y es lo que hace que lo demás se pueda aprender leyendo documentación.

**Lo que ha quedado fuera.** Bastante, y es mejor saberlo con sus nombres:

- *Del lenguaje*: la recursión bien fundada más allá de las medidas sencillas del capítulo 9, los tipos mutuamente inductivos y anidados, las mónadas más allá de `Option`, `Except` e `IO` (transformadores, `StateM`, `ReaderT`), las estructuras de datos eficientes más allá del `Array` de la sección 10.5, el sistema de módulos, la interoperabilidad con C.
- *De la lógica*: los tipos cociente en uso (`Quotient`, `Setoid`), la igualdad heterogénea (`HEq`), la teoría de universos con polimorfismo explícito, las familias inductivas como herramienta de programación (vectores con longitud en el tipo, términos bien tipados por construcción).
- *De las tácticas*: `rintro` y los patrones más elaborados de `rcases`, `conv`, `calc` con relaciones propias, `aesop`, la configuración de `simp` (conjuntos de lemas, `simp?`, `simp_all`), `grind` en profundidad, y escribir tácticas propias.
- *De la verificación*: razonar sobre programas con estado y con efectos, la lógica de Hoare, los invariantes de bucle, la verificación de programas imperativos escritos con `do`.
- *De las matemáticas*: todo. El capítulo 26 demostró un teorema.

Ninguna de estas cosas requiere ideas que no tengas. Son extensiones de lo que sabes, y los recursos que siguen las cubren.

## 27.1 Cuatro caminos

Lo que conviene leer depende de lo que quieras hacer. Hay cuatro direcciones naturales, y cada una tiene un libro principal.

| Si quieres… | Empieza por | Sección |
|---|---|---|
| programar en Lean | *Functional Programming in Lean* | 27.2 |
| demostrar matemáticas | *Mathematics in Lean* | 27.3 |
| verificar programas | *The Hitchhiker's Guide to Logical Verification* | 27.4 |
| entender la teoría | Nederpelt y Geuvers | 27.5 |

Y hay un libro que sirve a todas, por el que conviene pasar en cualquier caso:

**Jeremy Avigad, Leonardo de Moura, Soonho Kong y Sebastian Ullrich, *Theorem Proving in Lean 4*.** En `https://lean-lang.org/theorem_proving_in_lean4/`.

Es la introducción oficial a Lean como demostrador, y cubre aproximadamente el terreno de las Partes III a VI de este libro, en otro orden y con otro énfasis: teoría de tipos dependientes, proposiciones y pruebas, cuantificadores e igualdad, tácticas, tipos inductivos, inducción y recursión, estructuras, clases de tipos, axiomas y cómputo.

Léelo ahora, y léelo deprisa. La mayor parte será repaso, y un repaso con otras palabras fija lo aprendido. Detente en lo que aquí no se ha tratado o se ha tratado poco: el capítulo sobre inducción y recursión explica la recursión bien fundada, la recursión mutua y los patrones dependientes; el de tipos inductivos trata las familias inductivas con más generalidad y los tipos mutuos y anidados; el de axiomas y cómputo desarrolla los cocientes, que aquí solo nombramos (sección 25.3). También es el mejor sitio para ver la sintaxis de Lean explicada de manera sistemática: argumentos implícitos, secciones, espacios de nombres, notación.

Una advertencia que vale para todo lo que sigue: cada uno de estos libros fija su propia versión de Lean, casi siempre algo anterior a la v4.36.0, y alguno bastante anterior. Encontrarás diferencias de sintaxis, de nombres o de mensajes con lo que has visto aquí. Haz sus ejercicios en el proyecto que trae cada libro, no en el tuyo: elan instalará la versión que pida (sección 6.2).

## 27.2 Si quieres programar

**David Thrane Christiansen, *Functional Programming in Lean*.** En `https://lean-lang.org/functional_programming_in_lean/`.

Es el libro oficial sobre Lean como lenguaje de programación, y continúa la Parte II de este. Sus primeros capítulos (expresiones, estructuras, tipos inductivos, polimorfismo, `IO`, clases de tipos) cubren lo que ya sabes; puedes leerlos en diagonal. Lo que aporta empieza después:

- **Mónadas y transformadores de mónadas.** El capítulo 12 presentó `Option`, `Except` e `IO`, la notación `do` y la clase `Monad`. Christiansen desarrolla lo demás: las mónadas de estado y de lectura, cómo se combinan con transformadores, y los funtores aplicativos. Es lo que hace falta para escribir programas de tamaño real.
- **Programar con tipos dependientes.** Familias indexadas usadas para programar: vectores cuya longitud está en el tipo, tablas cuyo esquema está en el tipo. Es la continuación directa de los capítulos 16 y 17.
- **Programas, pruebas y rendimiento.** Recursión de cola, arrays y sus pruebas de índices, terminación. Enlaza con el capítulo 9 y con lo que el 24 dijo de la verificación intrínseca.

Si tu interés es usar Lean como lenguaje, este es el libro. Si tu interés es demostrar, la parte de mónadas sigue siendo útil: las tácticas están escritas en una mónada, y quien quiera escribir las suyas la necesitará.

Para ese paso siguiente, escribir tácticas y macros, existe un texto de la comunidad: ***Metaprogramming in Lean 4***, en `https://leanprover-community.github.io/lean4-metaprogramming-book/`. Explica la representación de las expresiones (`Expr`), la elaboración, las mónadas en que viven las tácticas (`MetaM`, `TacticM`) y la definición de sintaxis nueva. El capítulo 19 dijo que una táctica es un programa que construye un término; ese libro enseña a escribir tales programas. No es una lectura para ahora, pero conviene saber que existe.

## 27.3 Si quieres demostrar matemáticas

**Jeremy Avigad y Patrick Massot, *Mathematics in Lean*.** En `https://leanprover-community.github.io/mathematics_in_lean/`.

Es el tutorial de Mathlib, y la continuación natural del capítulo 26. Se trabaja en el editor: el libro viene con un repositorio de archivos de ejercicios, y cada sección se lee con el archivo abierto al lado, completando pruebas. Empieza por el cálculo con `rw`, `ring` y `linarith`, sigue con la lógica (cuantificadores, negación, `push Not`, que en muchas ediciones verás como `push_neg`), y a partir de ahí recorre conjuntos y funciones, teoría elemental de números, estructuras algebraicas, jerarquías de clases, topología, cálculo diferencial e integración.

Con lo que sabes, los primeros capítulos se hacen rápido, y se hacen mejor que sin este libro: cuando Avigad y Massot dicen que `rcases` descompone una hipótesis, tú sabes que hay un `match` debajo. Los capítulos sobre estructuras y jerarquías explican cómo está organizada el álgebra de Mathlib, lo que la sección 26.3 solo insinuó.

Dos recursos complementarios, según tu punto de partida:

**Heather Macbeth, *The Mechanics of Proof*.** En `https://hrmacbeth.github.io/math2001/`.

Es un curso de primer año de matemáticas sobre cómo se escribe una demostración, con Lean como herramienta: desigualdades, divisibilidad, paridad, inducción, funciones, conjuntos, relaciones. Cada demostración aparece en prosa y en Lean, lado a lado. Está escrito sobre Mathlib, pero en un dialecto propio: sustituye varias tácticas por versiones deliberadamente más débiles, para que el estudiante tenga que escribir los pasos. Su código está fijado a una versión antigua de Lean (v4.3.0); se trabaja en su propio proyecto, no en el tuyo. Si las matemáticas del capítulo 26 te resultaron menos familiares que la programación, empieza por aquí antes de *Mathematics in Lean*. Si tienes formación matemática, no lo necesitas.

**El *Natural Number Game*.** En `https://adam.math.hhu.de/`, junto con otros juegos del mismo estilo.

Es un juego de navegador, creado por Kevin Buzzard y otros, en el que se construye la aritmética de los naturales desde los axiomas de Peano, nivel a nivel, demostrando cada lema con tácticas. Es la introducción a Lean más conocida y, para ti, llega tarde: cubre lo que hicimos en los capítulos 18 a 22. Aun así es una buena tarde de práctica, y es lo que conviene recomendar a alguien que quiera probar Lean sin instalar nada. En el mismo sitio hay juegos sobre conjuntos, lógica y otros temas.

Cuando empieces a trabajar por tu cuenta con Mathlib, dos páginas de la comunidad sirven de mapa: la lista de las matemáticas de grado que ya están formalizadas (`https://mathlib.org/undergrad.html`) y la guía de convenciones de nombres (`https://mathlib.org/contribute/naming.html`), que completa lo que resumió la sección 26.6.

## 27.4 Si quieres verificar programas

**Anne Baanen, Alexander Bentkamp, Jasmin Blanchette, Xavier Généreux, Johannes Hölzl y Jannis Limperg, *The Hitchhiker's Guide to Logical Verification*.** El texto y los archivos de Lean se distribuyen desde el repositorio del curso; la edición de 2026 está en `https://github.com/lean-forward/logical_verification_2026`; cada año hay un repositorio nuevo, con el año en el nombre.

Es el libro de un curso de máster sobre verificación con Lean, y es el que mejor continúa los capítulos 23 y 24. Sus primeras partes repasan, con rapidez, lo que conoces: tipos y términos, pruebas hacia atrás y hacia delante, programación funcional, predicados inductivos; y también mónadas y metaprogramación, que aquí no hemos visto. Después entra en lo que aquí no se ha tratado:

- **Semántica de lenguajes de programación.** Define un pequeño lenguaje imperativo, con asignaciones y bucles, y le da semántica operacional de paso grande y de paso pequeño, con predicados inductivos como el `BigStep` de la sección 23.7. Demuestra que las dos coinciden.
- **Lógica de Hoare.** Triples con precondición y postcondición, invariantes de bucle, y un generador de condiciones de verificación. El capítulo 24 solo verificó funciones puras. Esta es la técnica clásica para razonar sobre programas con estado: aquí, los de un pequeño lenguaje imperativo definido dentro de Lean.
- **Semántica denotacional.**
- **Fundamentos lógicos**: una exposición compacta de la teoría de Lean, con los axiomas, los cocientes y los subtipos.

Es un texto denso, pensado para acompañar unas clases. Con este libro leído, se puede seguir solo.

**Benjamin C. Pierce y otros, *Software Foundations*.** En `https://softwarefoundations.cis.upenn.edu/`.

Es la serie de referencia sobre fundamentos de la verificación de programas: lógica, programación funcional, semántica operacional, sistemas de tipos, lógica de Hoare, algoritmos verificados. Está escrita para Rocq, el asistente antes llamado Coq, que es pariente cercano de Lean: la misma familia de teorías de tipos, tipos inductivos, tácticas, la misma correspondencia de Curry-Howard. La sintaxis es distinta y las ideas son las mismas, de modo que con lo que sabes puedes leer el original y traducir mentalmente.

Desde 2026 existe además *Software Foundations in Lean*, una traducción de la serie hecha en el propio grupo de los autores (`https://github.com/plclub/sf-in-lean`; la versión para leer está en `https://www.engineering.upenn.edu/~cis5000/current/textbooks.html`). En diciembre de 2026 tenía dos volúmenes completos, *Logical Foundations* y *Hoare Logic*, y un tercero, *Type Systems*, en borrador. El primero se solapa mucho con este libro. El segundo es el que aporta: la semántica de un lenguaje imperativo y la lógica de Hoare, en Lean. Los demás volúmenes siguen solo en Rocq; con lo que sabes puedes leerlos en el original, y hacer sus ejercicios en Lean, traduciendo los enunciados, es una práctica excelente.

## 27.5 Si quieres entender la teoría

**Rob Nederpelt y Herman Geuvers, *Type Theory and Formal Proof: An Introduction*.** Cambridge University Press, 2014.

Es un libro de texto, de pago (no está en la web), sobre la teoría que hay debajo de los asistentes de demostración. Empieza por el cálculo lambda sin tipos y con tipos simples, lo que vimos en el capítulo 3, y añade una a una las tres extensiones que llevan al cálculo de construcciones: términos que dependen de tipos (polimorfismo), tipos que dependen de tipos (constructores de tipos) y tipos que dependen de términos (tipos dependientes). Las tres juntas forman el llamado *cubo lambda*, y su vértice más rico es el sistema del que desciende Lean. La segunda mitad desarrolla matemáticas dentro del sistema, con definiciones y axiomas.

Es riguroso y muy pausado: cada regla se motiva y se ilustra, y hay ejercicios. Trata con precisión, sistema por sistema, las propiedades que aquí solo hemos enunciado: la normalización fuerte, la decidibilidad de la comprobación de tipos, la consistencia. No trata los tipos inductivos como primitivos, que es la gran diferencia con Lean; para eso hay que ir a las fuentes de más abajo.

Los dos textos de la sección 5.7 siguen siendo los indicados para la correspondencia en sí: el artículo de Wadler, «Propositions as Types», si no lo has leído aún, y el libro de Sørensen y Urzyczyn, *Lectures on the Curry-Howard Isomorphism*, que ahora podrás abordar con mucha más base.

Sobre la teoría concreta de Lean hay dos fuentes, las dos técnicas:

- **Mario Carneiro, *The Type Theory of Lean*** (tesis de máster, 2019; en `https://github.com/digama0/lean-type-theory/releases`). Da las reglas de la teoría, con universos, tipos inductivos, cocientes y los axiomas, y estudia sus propiedades. Está escrita para Lean 3, y lo esencial vale para Lean 4. Es lo que hay detrás del «párrafo» de la sección 15.8.
- ***Type Checking in Lean 4*** (en `https://ammkrn.github.io/type_checking_in_lean4/`). Describe qué hace el kernel: cómo se representan las expresiones, cómo se comprueba la igualdad definicional, cómo se admiten las declaraciones inductivas. Es la lectura para quien quiera saber en qué consiste, exactamente, la base de confianza de la sección 24.7.

## 27.6 Un orden razonable

Si no tienes una preferencia clara, este orden funciona:

1. ***Theorem Proving in Lean 4***, deprisa, deteniéndote en lo nuevo. Una o dos semanas.
2. Uno de los dos libros prácticos, según te atraiga más demostrar o programar: ***Mathematics in Lean*** o ***Functional Programming in Lean***. Haciendo los ejercicios; es un trabajo de meses, no de días.
3. **Un proyecto propio**, pequeño. Verificar una estructura de datos que uses, formalizar un teorema que te guste, escribir una herramienta de línea de órdenes. Es el paso en el que más se aprende, y no lo sustituye ninguna lectura. Dos propuestas que salen de este libro: verificar el analizador del capítulo 13, que quedó fuera de `evaluate_eq` (sección 24.7), o escribir en Lean, con Mathlib, la demostración de los irracionales $a$ y $b$ del capítulo 5 (sección 26.8).
4. El otro libro práctico, o ***The Hitchhiker's Guide***, si el proyecto te ha llevado hacia la verificación.
5. **Nederpelt y Geuvers**, en paralelo con lo anterior y sin prisa, si te interesa la teoría.

El *Natural Number Game* y *The Mechanics of Proof* son puertas de entrada alternativas a este libro, más que continuaciones; tenlos presentes para recomendarlos.

## 27.7 Dónde consultar

Los libros se leen una vez. Estas fuentes se consultan a diario.

**El manual de referencia.** *The Lean Language Reference*, en `https://lean-lang.org/doc/reference/latest/`. Es la descripción sistemática y oficial del lenguaje: la teoría de tipos, la elaboración, cada orden, cada táctica con sus opciones, `simp` y sus conjuntos de lemas, los tipos básicos de la biblioteca, las clases, las mónadas, Lake. No es un tutorial ni se lee de corrido. Es donde se resuelven las dudas del tipo «¿qué hace exactamente `induction … generalizing`?» o «¿qué opciones admite `omega`?». Incluye las notas de cada versión.

**La documentación de las bibliotecas.** La de Mathlib (`https://leanprover-community.github.io/mathlib4_docs/`) documenta también la biblioteca estándar de Lean, de modo que sirve aunque no uses Mathlib: `List`, `Array`, `Nat`, `String` y todos sus lemas están ahí, con buscador.

**Los buscadores de lemas.** Loogle (`https://loogle.lean-lang.org/`), por la forma del enunciado, como contó la sección 26.6. Hay además buscadores que aceptan una descripción en lenguaje natural, como LeanSearch (`https://leansearch.net/`); son útiles cuando no sabes cómo se llamaría lo que buscas.

**Lean en el navegador.** `https://live.lean-lang.org/` ofrece un editor con Lean y Mathlib, sin instalar nada. Por defecto usa el Mathlib más reciente, a veces sobre una versión candidata de Lean, y no la versión de este libro; un menú permite elegir otras. Sirve para probar algo rápido y, sobre todo, para compartir un ejemplo: genera un enlace con el código dentro.

**El propio Lean.** `#check`, `#print`, `#print axioms`, ir a la definición, y el texto que aparece al pasar el cursor sobre un nombre. La documentación de una táctica está en su definición, y el editor la muestra. Es la fuente que siempre corresponde a tu versión.

**La página de la comunidad.** `https://leanprover-community.github.io/` reúne instrucciones de instalación, la lista de recursos de aprendizaje, las guías de estilo de Mathlib y enlaces a todo lo anterior. La página oficial de Lean tiene su propia lista en `https://lean-lang.org/learn/`.

## 27.8 La comunidad

El lugar de encuentro de los usuarios de Lean es un chat de Zulip: `https://leanprover.zulipchat.com/`. Es público, se puede leer sin cuenta, y está organizado en canales por temas; hay uno dedicado a principiantes (`new members`), uno general, otro sobre Lean 4 (`lean4`), otro sobre Mathlib (`mathlib4`) y otro para preguntar si algo existe ya en la biblioteca (`Is there code for X?`). Su historial es además un archivo en el que se puede buscar: es muy probable que tu duda ya esté respondida.

Allí responden, entre otros, quienes desarrollan Lean y Mathlib, y lo hacen con una generosidad poco común. Para que una pregunta reciba respuesta conviene seguir tres costumbres; las dos primeras las pide expresamente la comunidad (`https://leanprover-community.github.io/mwe.html`).

**Un ejemplo mínimo que funcione.** Lo llaman *MWE*, de *minimal working example*: un fragmento de código completo, con sus `import`, que cualquiera pueda copiar a un archivo y que reproduzca el problema. «Mínimo» significa que has quitado todo lo que no hace falta para que el problema aparezca. Prepararlo resuelve la duda la mitad de las veces.

**El código como texto, no como imagen.** Entre líneas de tres acentos graves, para que se pueda copiar. Lo mismo el mensaje de error, entero.

**Qué esperabas y qué ha pasado.** «No funciona» no es una pregunta. «Esperaba que `simp` cerrara esta meta con el lema `foo` y la deja en este estado» sí lo es.

Di también qué versión usas, si no es la más reciente.

Dos advertencias sobre fuentes menos fiables. Buena parte de lo que encontrarás en la web sobre Lean (respuestas en foros generalistas, entradas de blog, apuntes de cursos antiguos) se refiere a Lean 3, que tenía otra sintaxis: si ves `begin … end`, comas al final de cada táctica o nombres como `nat.succ` en minúscula, es Lean 3 y no te sirve tal cual. Y los asistentes de inteligencia artificial escriben Lean con soltura aparente y con errores frecuentes: mezclan versiones, inventan nombres de lemas y presentan como demostrado lo que no compila. Tienes, eso sí, una ventaja que no existe en casi ningún otro terreno: un comprobador. Una prueba que Lean acepta, sin `sorry` y con los axiomas que esperas (sección 25.8), es una prueba, la haya escrito quien la haya escrito. Lo que el comprobador no hace por ti es leer el enunciado (sección 24.7).

## 27.9 Actualizar de versión

Este libro fija la versión v4.36.0, y el capítulo 6 explicó por qué. Pero Lean publica una versión cada mes, aproximadamente, y antes o después querrás usar una más reciente: por una táctica nueva, por una corrección, o porque una biblioteca lo exige. Esto es lo que hay que saber. Lo describimos a partir de la documentación y de lo aprendido en los capítulos 6 y 26; no hemos actualizado los proyectos del libro, que deben seguir en su versión.

### Un proyecto sin dependencias

Es el caso de `codigo/`. La versión está en un solo sitio, el archivo `lean-toolchain` (sección 6.2). Se cambia la línea por la versión nueva, por ejemplo `leanprover/lean4:v4.37.0`, y se ejecuta `lake build`. elan descarga la toolchain si no la tiene, y Lean vuelve a comprobarlo todo.

### Un proyecto con Mathlib

Aquí hay dos versiones que deben ir juntas (sección 6.6), y manda Mathlib. Se elige la revisión de Mathlib, se pone en `rev` dentro de `lakefile.toml`, y se pone en `lean-toolchain` la versión de Lean que esa revisión declara en su propio `lean-toolchain`. Si se usan las etiquetas con nombre de versión, como en este libro, los dos valores coinciden: `v4.37.0` y `leanprover/lean4:v4.37.0`. Después:

```bash
lake update
lake exe cache get
lake build
```

`lake update` vuelve a resolver las dependencias y reescribe `lake-manifest.json`. Según el manual de Lake, hace además dos cosas por su cuenta. Si la revisión nueva de Mathlib declara una toolchain más reciente que la tuya, lake cambia tu `lean-toolchain` y vuelve a empezar con ella: por eso, si has puesto bien los dos valores, no notarás nada, y si has puesto en `rev` una rama en lugar de una etiqueta, te encontrarás con la versión de Lean que esa rama tenga ese día (el problema de la sección 6.6). Y, al terminar, Mathlib lanza la descarga de la caché, como al crear el proyecto. `lake exe cache get` la pide de nuevo; repetirla no cuesta nada, y sin caché `lake build` se pondría a compilar Mathlib. Antes de compilar, mira con `git diff` qué ha cambiado en `lean-toolchain` y en `lake-manifest.json`.

### Qué esperar

Tras actualizar, el proyecto compilará con avisos, con algún error, o con las dos cosas. Lo habitual:

- **Avisos de obsolescencia** (`deprecated`). Un lema o una táctica ha cambiado de nombre, y el aviso dice cuál es el nuevo. Ya has visto uno: `push_neg`, en la sección 26.5. El nombre antiguo sigue funcionando durante unos meses y luego se retira, así que conviene corregirlos al verlos. Por la misma razón es mejor actualizar a menudo y de poco en poco que dar un salto de dos años: en el salto, los nombres retirados ya no vienen con aviso.
- **Pruebas que dejan de funcionar.** Casi siempre son las que dependen de automatización: un `simp` que ya no simplifica igual porque ha cambiado su conjunto de lemas, un `omega` o un `grind` que ahora tardan más o menos. Las pruebas escritas con pasos explícitos (`rw` con lemas nombrados, `exact`, `induction`) son mucho más estables. Es la razón práctica de la recomendación de la sección 21.4: en una prueba que deba durar, `simp only [...]` con su lista de lemas, y no `simp` a secas en mitad de la prueba.
- **Mensajes de error con otra redacción.** No afectan al código, pero sí a un libro: los mensajes que hemos reproducido son los de v4.36.0.
- **Cambios en la salida de `#print axioms`.** La tabla de la sección 25.8 es una observación sobre una versión.

Las notas de cada versión están en el manual de referencia (`https://lean-lang.org/doc/reference/latest/releases/`) y en la página de versiones del repositorio (`https://github.com/leanprover/lean4/releases`). Léelas antes de actualizar: los cambios que rompen código vienen señalados.

Y dos costumbres que evitan disgustos. Actualiza con el proyecto bajo control de versiones y en un estado limpio, para poder volver atrás. Y guarda siempre `lean-toolchain` y `lake-manifest.json` junto al código: son lo que permite a otra persona, o a ti dentro de un año, reconstruir exactamente lo que compilaba.

## 27.10 Despedida

El prefacio prometía una idea: que una demostración es un programa, que una proposición es un tipo, y que eso no es una metáfora. Has pasado veintiséis capítulos comprobándolo. Empezaste preguntándote, en Python, qué funciones puede haber de un tipo dado. Has terminado leyendo una demostración de Euclides como una composición de funciones que reciben pruebas y devuelven pruebas, aceptada por un kernel pequeño, hecho para que se pueda confiar en él.

Lo demás es práctica. Lean seguirá cambiando: habrá tácticas nuevas, la automatización hará sola pruebas que hoy cuestan una tarde, y la sintaxis de algún capítulo de este libro quedará anticuada. Lo que no cambia es lo que hay debajo. Mientras un asistente de demostración sea un comprobador de tipos, quien sepa qué término se está construyendo, y de qué tipo, sabrá qué está pasando.

Escribe pruebas. Y cuando una no salga, pregúntate qué programa estás intentando escribir.

## Resumen

- Has aprendido la correspondencia, Lean como lenguaje y como lógica, las tácticas, la inducción, la verificación y la frontera clásica. Han quedado fuera, entre otras cosas, las mónadas en profundidad, la recursión bien fundada, los cocientes, la lógica de Hoare y las matemáticas.
- *Theorem Proving in Lean 4* es el repaso sistemático y el paso común a todos los caminos.
- Para programar: *Functional Programming in Lean*; después, *Metaprogramming in Lean 4*.
- Para las matemáticas: *Mathematics in Lean*; antes, si hace falta, *The Mechanics of Proof*. El *Natural Number Game*, para practicar y para recomendar.
- Para verificar programas: *The Hitchhiker's Guide to Logical Verification* y *Software Foundations* (en Rocq, y en parte ya en Lean).
- Para la teoría: Nederpelt y Geuvers; Sørensen y Urzyczyn; la tesis de Carneiro y *Type Checking in Lean 4* para la teoría concreta de Lean.
- Ninguna lectura sustituye a un proyecto propio.
- Para consultar: el manual de referencia, la documentación de Mathlib (que incluye la biblioteca estándar), Loogle, Lean en el navegador, y el propio Lean.
- En Zulip, las preguntas llevan un ejemplo mínimo que funcione, el código como texto, y lo que se esperaba frente a lo que ha pasado.
- Lo escrito para Lean 3 no sirve tal cual, y lo que escribe un asistente de inteligencia artificial hay que compilarlo y leer su enunciado.
- Actualizar: cambiar `lean-toolchain`; con Mathlib, también `rev`, y después `lake update` y `lake exe cache get`. Esperar avisos de obsolescencia y pruebas automáticas que cambian. Las pruebas explícitas duran más.

## Conceptos introducidos

Este capítulo no introduce conceptos del lenguaje ni de la lógica. Presenta:

- Inventario de lo aprendido y de lo omitido (motivación)
- Los cuatro caminos; *Theorem Proving in Lean 4* (sección 27.1)
- *Functional Programming in Lean*; *Metaprogramming in Lean 4* (sección 27.2)
- *Mathematics in Lean*; *The Mechanics of Proof*; *Natural Number Game* (sección 27.3)
- *The Hitchhiker's Guide to Logical Verification*; *Software Foundations*; Rocq (sección 27.4)
- Nederpelt y Geuvers, *Type Theory and Formal Proof*; cubo lambda (solo nombrado); *The Type Theory of Lean*; *Type Checking in Lean 4* (sección 27.5)
- Un orden de lectura; el proyecto propio (sección 27.6)
- *The Lean Language Reference*; documentación; Loogle, LeanSearch; `live.lean-lang.org` (sección 27.7)
- Zulip; ejemplo mínimo que funcione (MWE); Lean 3 frente a Lean 4 (sección 27.8)
- Actualizar de versión: `lean-toolchain`, `rev`, `lake update`; avisos `deprecated`; notas de versión (sección 27.9)
