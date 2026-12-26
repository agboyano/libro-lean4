# Introducción: lo que un tipo no llega a decir

El prefacio dice qué es este libro y cómo leerlo. Esta introducción dice para qué. Presenta el problema que Lean resuelve, con ejemplos en lenguajes que ya conoces, y da el mapa del libro: tres condiciones que Python y TypeScript no cumplen y Lean sí. No hace falta entender todavía el código Lean que aparece al final. Está para que veas adónde vamos.

Los ejemplos de Python y TypeScript se comprueban con mypy, pyright y tsc, los *verificadores de tipos* de esos lenguajes: herramientas que revisan las anotaciones de tipos sin ejecutar el programa. El [capítulo 1](01-tipos-habitados.md) explica cómo usarlos. El código está en `codigo/intro.py` y `codigo/intro.ts`.

## Tres deseos

Un tipo es una promesa sobre un valor: `int` promete un entero, y `list[int]`, una lista de enteros. El verificador comprueba esas promesas antes de ejecutar nada, y por eso un programa con tipos falla menos. Pero hay promesas que a un programador le importan mucho y que esos tipos no saben hacer. Tres ejemplos.

### Un índice que no se sale

```python
def nth(xs: list[int], i: int) -> int:
    return xs[i]


scores = [7, 9, 4]
print(nth(scores, 1))  # 9
```

`mypy --strict` y pyright aceptan `nth`. La llamada `nth(scores, 7)` también pasa el verificador, y al ejecutarla el programa se detiene con `IndexError: list index out of range`. La firma promete un entero para cualquier lista y cualquier índice, y no puede cumplirlo.

En TypeScript el fallo es más discreto, y por eso peor:

```typescript
function nth(xs: number[], i: number): number {
  return xs[i];
}

const scores = [7, 9, 4];
console.log(nth(scores, 7)); // undefined
```

`tsc --strict` lo acepta, y la llamada devuelve `undefined`, que no es un número. El valor se cuela con el tipo `number` y el error aparecerá más tarde, en otra parte del programa.

Lo que querríamos escribir es «`i` es menor que la longitud de `xs`». Eso no es un tipo en ninguno de los dos lenguajes, porque habla de *valores*: de este `i` y de esta `xs`. Lo más que se puede hacer es debilitar la promesa. TypeScript tiene una opción, `noUncheckedIndexedAccess`, que da a `xs[i]` el tipo `number | undefined`. Es más honrado, pero no resuelve el problema: se lo pasa a quien llama, que tendrá que comprobar el resultado cada vez, incluso cuando sabe de sobra que el índice es bueno.

### Dos listas de la misma longitud

El producto escalar de dos vectores solo tiene sentido si tienen el mismo número de componentes:

```python
def dot(v: list[float], w: list[float]) -> float:
    return sum(x * y for x, y in zip(v, w))


print(dot([1.0, 2.0, 3.0], [4.0, 5.0, 6.0]))  # 32.0
print(dot([1.0, 2.0, 3.0], [4.0, 5.0]))  # 14.0
```

La segunda llamada no tiene sentido, y devuelve `14.0` sin avisar: `zip` se detiene al agotarse la lista más corta. No hay excepción. Hay un número equivocado, que es el peor resultado posible.

TypeScript permite fijar la longitud en el tipo cuando es un número escrito en el programa:

```typescript
type Vec3 = [number, number, number];

function dot3(v: Vec3, w: Vec3): number {
  return v[0] * w[0] + v[1] * w[1] + v[2] * w[2];
}
```

Con esto, `dot3([1, 2, 3], [4, 5])` no pasa el verificador. Pero sirve para el 3, y habría que repetirlo para el 4 y para el 5. No hay manera de escribir «dos listas de la misma longitud `n`», con un `n` que se conocerá al ejecutar, por ejemplo al leer un archivo. De nuevo, el tipo tendría que mencionar un valor.

### Una ordenación que ordena

```python
def sort(xs: list[int]) -> list[int]:
    return []
```

Esta función pasa `mypy --strict`. Su tipo dice que recibe una lista de enteros y devuelve otra, y lo cumple. El mismo tipo lo cumplen la ordenación de verdad, la función que invierte la lista y la que devuelve siempre `[1, 2, 3]`. Lo que distingue a una ordenación de todas las demás son dos propiedades: que el resultado está ordenado, y que tiene los mismos elementos que la entrada. Ninguna de las dos cabe en el tipo.

Lo habitual es comprobarlas con pruebas: se ejecuta la función con unas cuantas listas y se mira el resultado. Las pruebas encuentran errores, pero no garantizan que no los haya. Una lista tiene infinitas formas posibles, y cada prueba mira una.

## Lo que falta

Los tres deseos piden lo mismo: **tipos que hablen de valores**. «`i` es menor que la longitud de `xs`», «`v` y `w` miden lo mismo» y «el resultado está ordenado» son afirmaciones sobre los datos del programa. Si pudieran escribirse como tipos, el verificador las comprobaría igual que comprueba que un `int` es un `int`: antes de ejecutar, y para todos los casos a la vez. Los tipos capaces de mencionar valores se llaman *tipos dependientes* (dependent types), y Lean los tiene.

Pero con eso solo no basta. Si el tipo de una función es una afirmación, y que la función pase el verificador va a contar como garantía de que la afirmación es cierta, entonces tiene que ser imposible engañar al verificador. En Python y TypeScript es muy fácil. Esta función promete ordenar y pasa `mypy --strict`:

```python
def sort_later(xs: list[int]) -> list[int]:
    raise NotImplementedError
```

Promete una lista y no devuelve nada: lanza una excepción. El verificador lo da por bueno, y daría por bueno cualquier otro tipo de retorno, por exigente que fuera. Un tipo más rico no arregla nada si se puede cumplir sin cumplirlo.

## El mapa del libro

De ahí salen las tres condiciones que organizan el libro. Para que «pasa el verificador» signifique «está garantizado», hace falta:

| Condición | Qué significa | Qué ocurre en Python y TypeScript |
|---|---|---|
| **Un lenguaje total** | Toda función termina y devuelve un resultado, para cualquier argumento | Una excepción o un bucle sin fin sirven para cumplir cualquier tipo |
| **Tipos que hablan de valores** | «`i` es menor que la longitud de `xs`» es un tipo | Los tipos solo hablan de otros tipos |
| **Un verificador fiable** | No se puede desactivar, y es lo bastante pequeño para confiar en él | Se desactiva con una palabra (`Any`, `any`) |

Lean cumple las tres, y cada Parte del libro se ocupa de una pieza:

- La **Parte I** explica la idea de fondo con Python y TypeScript, y muestra dónde fallan esos lenguajes. La idea es que un tipo se puede leer como un enunciado, y un programa de ese tipo, como su demostración. Se llama correspondencia de Curry-Howard.
- La **Parte II** enseña Lean como lenguaje de programación. Ahí está la primera condición: cómo consigue Lean que toda función termine y cubra todos los casos.
- La **Parte III** trata la segunda: los tipos que son enunciados, con «para todo», «existe» e igualdad.
- Las **Partes IV y V** dan las herramientas para demostrar con comodidad: las tácticas y la inducción.
- La **Parte VI** recoge el fruto. Allí se demuestra que una ordenación ordena, para todas las listas.
- La **Parte VII** presenta Mathlib, la biblioteca matemática de Lean.

La tercera condición recorre el libro entero. En Lean, lo que da por buena una demostración es un programa pequeño, el *núcleo* (kernel), que solo sabe hacer una cosa: comprobar que un término tiene el tipo que se dice.

Hay una consecuencia de todo esto que da título al libro. Si «`i` es menor que la longitud de `xs`» es un tipo, sus valores son las *pruebas* de que lo es. Una función puede pedir una como argumento, y quien la llama tiene que construirla. Una demostración pasa a ser un dato más del programa, que se escribe con las mismas construcciones que cualquier otro. En Lean, demostrar es programar.

## Los tres deseos, en Lean

Los tres fragmentos que siguen están copiados de capítulos posteriores. No se espera que entiendas la sintaxis. Fíjate solo en lo que dicen los tipos.

El índice, del capítulo 21:

```lean
def nth (a : Array Nat) (i : Nat) (h : i < a.size) : Nat :=
  a[i]
```

`nth` recibe tres cosas: la lista, el índice y `h`, que es una prueba de que el índice es menor que el tamaño. El tipo `i < a.size` menciona los valores `i` y `a`. Sin esa prueba la llamada no compila, y con ella el acceso no puede fallar.

Las longitudes, del capítulo 16:

```lean
def Vec.zip {α β : Type} {n : Nat} : Vec α n → Vec β n → Vec (α × β) n
```

`Vec α n` es el tipo de las listas de exactamente `n` elementos de tipo `α`. La firma dice que `zip` recibe dos listas de la misma longitud `n` y devuelve otra de esa longitud. `n` no es un número escrito en el programa. Es un natural cualquiera.

La ordenación, del capítulo 24:

```lean
theorem insertionSort_correct (l : List Nat) :
    Sorted (insertionSort l) ∧ Perm l (insertionSort l) :=
  ⟨insertionSort_sorted l, insertionSort_perm l⟩
```

Se lee así: para toda lista `l`, el resultado de `insertionSort l` está ordenado y tiene los mismos elementos que `l`. Las dos primeras líneas son un tipo, y la tercera, un programa de ese tipo: la demostración. Lean la comprueba como comprueba cualquier otra definición. La función que devuelve siempre la lista vacía cumple la primera mitad del enunciado y no la segunda.

## Para qué sirve

**Para escribir programas que no fallan donde no pueden permitírselo.** *CompCert* es un compilador de C cuya corrección está demostrada: el código que genera hace lo que dice el programa fuente. *seL4* es el núcleo de un sistema operativo verificado hasta su código en C. Buena parte de la aritmética de curvas elípticas que usa el navegador Chrome para cifrar las conexiones sale de *Fiat Cryptography*, que la genera junto con la demostración de que es correcta. Amazon Web Services mantiene en Lean un modelo, con sus demostraciones, de *Cedar*, el lenguaje con el que sus clientes escriben quién tiene permiso para qué. No todos esos proyectos usan Lean: CompCert y Fiat Cryptography están hechos con Rocq, que antes se llamaba Coq, y seL4 con Isabelle, un asistente de otra tradición. La técnica es la que cuenta.

**Para las matemáticas.** Mathlib, la biblioteca matemática de Lean, tiene más de doscientos mil teoremas comprobados por el núcleo. En 2020 el matemático Peter Scholze pidió ayuda para verificar una demostración suya reciente, de la que él mismo no estaba del todo seguro. Un grupo de matemáticos, coordinado por Johan Commelin, la formalizó en Lean y terminó en julio de 2022.

**Para fiarse de lo que escribe una máquina.** Un modelo de lenguaje puede producir una demostración convincente y falsa. Si la escribe en Lean, el núcleo la rechaza. En 2024, AlphaProof, un sistema de Google DeepMind que escribe sus demostraciones en Lean, resolvió junto con otro sistema especializado en geometría cuatro de los seis problemas de la Olimpiada Internacional de Matemáticas: la puntuación de una medalla de plata. Para un programador el interés es el mismo: código generado que llega con una demostración se puede aceptar sin leerlo línea a línea, a condición de leer bien el enunciado.

## Por qué Lean

Lean no es el único lenguaje de esta clase. Rocq es el veterano, y con él se han hecho los proyectos de verificación más conocidos. Agda e Idris exploran, sobre todo, la programación con tipos dependientes. Los cuatro descansan en la misma idea, la de este libro.

Lean creció en un laboratorio de verificación de software, y lo hicieron famoso los matemáticos. Lo empezó Leonardo de Moura en 2013, en Microsoft Research, donde antes había sido uno de los autores de Z3, un demostrador automático que usan por dentro muchas herramientas de análisis de programas. La versión actual, Lean 4, es una reescritura completa. Desde 2023 la desarrolla una organización sin ánimo de lucro, la Lean FRO, que fundaron de Moura y Sebastian Ullrich.

Tres cosas lo distinguen hoy:

- **Es un solo lenguaje para programar y para demostrar.** Lean 4 es un lenguaje funcional de uso general, que se compila a código nativo, y buena parte del propio Lean está escrita en Lean. No hay un lenguaje para los programas y otro para las pruebas.
- **Tiene Mathlib**, y una comunidad grande que la mantiene.
- **No obliga a elegir entre dos maneras de razonar.** El [capítulo 5](05-intuicionista-y-clasica.md) explica que hay una lógica en la que cada demostración es un programa que se puede ejecutar, y otra, la de las matemáticas corrientes, que demuestra más con menos trabajo. Lean permite las dos y lleva la cuenta de cuál se ha usado.

## El precio

Nada de esto sale gratis, y conviene saberlo antes de empezar. La Parte I es teoría: cinco capítulos sobre qué es una demostración, qué es un programa y por qué son lo mismo, sin una línea de Lean. Podría haberse dejado para el final, o no haberse escrito. Está al principio porque es lo que permite entender Lean en lugar de memorizarlo. Cuando Lean rechace una definición tuya, la pregunta útil será siempre la misma, qué término esperaba y de qué tipo, y la Parte I es donde se aprende a hacerla.

Si en algún momento de esos capítulos te preguntas para qué sirve una regla de inferencia, vuelve a este mapa. Lo que estás aprendiendo es qué tiene que cumplir un lenguaje para que sus tipos puedan decir «esta función ordena», y para que se les pueda creer.
