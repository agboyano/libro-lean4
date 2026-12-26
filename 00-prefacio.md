# Prefacio

Este libro enseña Lean 4 a personas que ya saben programar. Lean es dos cosas a la vez: un lenguaje de programación funcional de propósito general y un asistente de pruebas (proof assistant), es decir, un programa que comprueba demostraciones matemáticas paso a paso. Lo habitual es aprender una de las dos caras e ignorar la otra. Aquí se aprenden las dos, porque en Lean son la misma: una demostración es un programa y un enunciado es un tipo. Esa idea se llama correspondencia de Curry-Howard y es el hilo conductor de todo el libro.

## A quién va dirigido

A quien tiene una formación de grado en Ciencias de la Computación o equivalente. En concreto, se da por sabido lo siguiente:

- programar con soltura en algún lenguaje imperativo u orientado a objetos, y leer Python y TypeScript con anotaciones de tipos sencillas;
- estructuras de datos, algoritmos y recursión;
- la inducción matemática tal como se usa informalmente en una asignatura de matemática discreta;
- lógica proposicional con tablas de verdad, y las nociones de conjunto, función y relación.

No se da por sabido nada más. El cálculo lambda, la deducción natural, la lógica intuicionista, la teoría de tipos, la programación funcional pura, las clases de tipos, las mónadas y el propio Lean, incluida su instalación, se explican dentro del libro, desde cero.

## Cómo leerlo

Empieza por la [introducción](00-introduccion.md). Es breve, y da el mapa: qué problema resuelve Lean, qué tres condiciones tiene que cumplir un lenguaje para resolverlo y qué parte del libro se ocupa de cada una. El primer capítulo de cada parte empieza con una nota, «Dónde estamos», que sitúa esa parte en el mapa.

Después, en orden. Cada capítulo usa solo lo que se ha explicado en los anteriores, y está escrito para que no haga falta consultar nada fuera del libro. Todos los capítulos tienen la misma forma: objetivos, prerrequisitos, una pregunta que motiva el capítulo, el desarrollo, ejercicios, un resumen y la lista de conceptos nuevos.

Con el teclado delante. Los ejemplos son cortos a propósito: se aprende mucho más tecleándolos, cambiándolos y leyendo los mensajes de error que leyéndolos. Los ejercicios van marcados con una, dos o tres estrellas (★, ★★, ★★★) según su dificultad, y todos tienen solución en el Apéndice F, en un archivo por capítulo.

El libro tiene una introducción y siete partes:

| Parte | Capítulos | Contenido |
|---|---|---|
| — | Introducción | El problema, el mapa del libro y para qué sirve Lean |
| I | 1–5 | La correspondencia de Curry-Howard, con Python y TypeScript; todavía sin Lean |
| II | 6–13 | Lean como lenguaje de programación |
| III | 14–18 | Lean como lógica: proposiciones, y pruebas escritas como programas |
| IV | 19–21 | Tácticas: una forma más cómoda de escribir pruebas |
| V | 22–23 | Inducción |
| VI | 24–25 | Verificación de programas y lógica clásica |
| VII | 26–27 | Mathlib, la gran biblioteca matemática de Lean, y cómo seguir |

La Parte I no contiene código Lean (la introducción enseña tres fragmentos, solo para que veas adónde vamos). Es deliberado: la idea central se entiende mejor en lenguajes que ya conoces, y entender también por qué en ellos *falla* es la mejor explicación de por qué Lean está diseñado como está.

## Versión de Lean

Todo el código Lean de este libro compila con **Lean 4 versión 4.36.0**, publicada el 16 de noviembre de 2026.

Lean evoluciona deprisa: aparece una versión nueva aproximadamente cada mes, y entre una y otra cambian nombres de funciones, mensajes de error y, a veces, sintaxis. Un ejemplo que compila en una versión puede no hacerlo en la siguiente. Por eso los proyectos de Lean fijan la versión exacta que usan en un archivo de texto llamado `lean-toolchain`, cuyo contenido para este libro es una sola línea:

```text
leanprover/lean4:v4.36.0
```

Una *toolchain* es el conjunto de herramientas de una versión concreta: el compilador, el sistema de construcción y la biblioteca estándar. El [capítulo 6](06-instalacion-y-entorno.md) explica cómo instalarla y cómo funciona ese archivo. Por ahora basta con esto: **para reproducir los ejemplos, usa exactamente esa versión**. Cuando termines el libro sabrás lo suficiente para actualizarte por tu cuenta.

Las Partes I a VI usan únicamente lo que trae la propia toolchain, sin ninguna biblioteca externa. Solo el capítulo 26 usa Mathlib, y lo indica con claridad.

Los ejemplos de Python requieren Python 3.12 o posterior, y los de TypeScript, la versión 5 o posterior con la opción `strict` activada. El [capítulo 1](01-tipos-habitados.md) explica cómo comprobarlos.

## Convenciones

El código aparece en bloques etiquetados con su lenguaje. Los identificadores están en inglés, como en la inmensa mayoría del código que encontrarás fuera de este libro; los comentarios están en español. Cuando un término técnico aparece por primera vez se da entre paréntesis su nombre en inglés, por ejemplo «tipo habitado (inhabited type)», porque es el que necesitarás para buscar documentación. El Apéndice A los recoge todos.

Cuando un fragmento de código está mal a propósito, se dice antes de mostrarlo y se acompaña del mensaje de error real.

Los pasajes destacados llevan una etiqueta que indica qué son:

> **Definición.** El significado preciso de un término.

> **Teorema** o **Proposición.** Un resultado que se puede demostrar. Si el libro no lo demuestra, lo dice.

> **Ejemplo.** Un caso concreto y completo.

> **Intuición.** Una imagen o analogía que ayuda a entender. No es una definición ni una demostración, y el texto procura no confundirlas.

> **Advertencia.** Un error frecuente, o un mensaje de error típico y cómo interpretarlo.

> **Nuevo concepto.** Una idea que conviene retener porque reaparecerá a menudo.

> **Para profundizar.** Material opcional. Puedes saltártelo sin perder el hilo.

> **Dónde estamos.** Al principio de cada parte: qué lugar ocupa en el mapa de la introducción y qué sabrás hacer al terminarla.

## El código del libro

Cada capítulo va acompañado de archivos con todo su código, en la carpeta `codigo/`: los ejemplos del texto, en el mismo orden, y las plantillas y soluciones de los ejercicios. Todos han sido comprobados con las herramientas y versiones que se indican en cada capítulo. Si un ejemplo no te funciona, lo primero que conviene mirar es la versión.
