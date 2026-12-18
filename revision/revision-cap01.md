Archivo de trabajo; no forma parte del libro.

# Revisión del capítulo 1 (`01-tipos-habitados.md`, `F-soluciones-01.md`)

Revisión independiente contra `REGISTRO.md`, `00-prefacio.md` y por ejecución con Python 3.14.10, mypy 2.3.1, pyright 1.1.414 y TypeScript 6.0.2 (en esta máquina no hay Python 3.13, la versión que cita el capítulo; mypy corre sobre 3.13 como herramienta de uv). Los números de línea son de `01-tipos-habitados.md` salvo que se indique otro archivo.

Lo que sí funciona, comprobado por ejecución:

- `codigo/cap01.py`, `cap01_ejercicios.py` y `cap01_soluciones.py` pasan `mypy --strict` y `pyright` sin errores ni avisos; los tres `.ts` pasan `tsc --strict --noEmit --target es2022`.
- Las salidas impresas en comentarios (`('uno', 1)`, `[ 'uno', 1 ]`, `True`/`False`, `0`/`3`/`7`) coinciden con las reales (`python3` y `node` 26).
- Los siete bloques marcados como incorrectos (`swap_wrong`, `x: Never = 0`, los dos `converse` en cada lenguaje, `swapWrong`, `const x: never = 0`), probados aislados, fallan con los mensajes que imprime el capítulo. Los mensajes de mypy son literales; los de `tsc` son la primera línea del mensaje real (salvo en el primer `converse`, que da las dos).
- Los mensajes citados en la advertencia de la línea 470 (mypy y pyright sobre `impossible`) son literales, y `tsc` acepta la firma y rechaza el cuerpo `return a`.
- La tabla de verdad de la solución 1.6 es correcta fila a fila, y los contraejemplos de la solución 1.3 también.
- El código del capítulo coincide con `codigo/cap01.*` salvo en la línea `export {};` (véase C1).

Balance: 1 incidencia grave, 4 medias y 13 leves.

## Regla de exposición

Ninguna violación grave. Todas las filas que el registro atribuye al capítulo 1 están explicadas donde dice el registro (con el matiz de E2 sobre la motivación). Las menciones adelantadas están señaladas en el texto y son aceptables:

- La disyunción, la negación y «lo falso» (línea 339) y «$A$ o no $A$» (línea 480), remitidas a los capítulos 2–5.
- `Any`/`any`, conversiones forzadas, `None`/`null`/`undefined` y comentarios de supresión (línea 527), remitidos al capítulo 4.
- «Total … definiremos el término con precisión más adelante» (línea 537).
- Deducción natural, cálculo lambda y BHK (líneas 547–554), solo nombrados.
- Parametricidad (línea 482), en un «Para profundizar» que dice que queda fuera del libro.
- En las soluciones: «de lo falso se sigue cualquier cosa» (línea 12) y *modus ponens* como regla (línea 93), remitidos a los capítulos 4 y 2.

**E1. Línea 136 (media; comprobado contra el registro).**
«**Advertencia (los genéricos no son `Any`).**»
`Any` no se ha explicado: el registro lo da como «(mínimo)» en 3.3 y completo en 4.6, y la primera frase que dice qué es está en la línea 527 de este mismo capítulo, cuatro secciones después. El cuerpo de la advertencia no vuelve a nombrarlo ni dice qué es, de modo que el título descansa en un conocimiento que el lector no tiene por qué tener («anotaciones de tipos básicas» no lo incluye de forma evidente).
Corrección propuesta: titular «**Advertencia (un parámetro de tipo no es «cualquier cosa»).**», o bien añadir una frase: «Python tiene un tipo `Any`, y TypeScript `any`, que sí significan "cualquier cosa vale aquí" y desactivan la comprobación; volveremos a ellos en la sección 1.5. Un parámetro de tipo `A` no es eso».

**E2. Líneas 30 y 49 (leve; comprobado contra el registro).**
«para que el verificador de tipos no proteste»; «Cuando una función genérica como `swap` pasa el verificador de tipos».
«Verificador de tipos» y «función genérica» se usan en la motivación y se definen después, en 1.1 (líneas 59 y 99), que es donde los sitúa el registro. Son términos casi transparentes y la motivación anuncia «enseguida veremos la sintaxis con detalle», pero ese anuncio cubre solo los parámetros de tipo.
Corrección propuesta: en la línea 30, «para que la herramienta que comprueba los tipos (la presentamos en la sección 1.1) no proteste»; en la línea 49, «Cuando una función como `swap`, escrita para tipos cualesquiera, pasa esa comprobación…».

**E3. Línea 59 y siguientes (leve; comprobado contra `A-glosario.md`, línea 122).**
«una función cuya firma menciona tipos que no están fijados».
«Firma» es el término central del capítulo («firma como enunciado») y no se define ni se da su nombre inglés en ningún sitio, contra la convención del prefacio (línea 54). El glosario dice que se explica en 1.1 («firma | signature | El tipo de una función: sus argumentos y su resultado | 1.1»), y no es así. El registro tampoco tiene fila para «firma» a secas.
Corrección propuesta: en la línea 59, «La *firma* (signature) de una función es su primera línea sin el cuerpo: el nombre, los tipos de los argumentos y el tipo del resultado. Una *función genérica*… es una función cuya firma menciona tipos que no están fijados…».

**E4. Líneas 212, 529, 606 y 612 (leve; comprobado por lectura).**
«el tipo `tuple[int, str] -> tuple[str, int]`»; «la firma `X -> Y`»; «La firma `tuple[A, A] -> tuple[A, A]`»; «la firma `(A -> A, A) -> A`».
Es una notación híbrida, en tipografía de código, que no es Python ni TypeScript ni la notación matemática presentada en la línea 208 ($A \to B$). La cuarta añade además una lista de argumentos con coma que no se ha explicado. No se presenta en ningún sitio.
Corrección propuesta: o bien usar siempre la notación matemática ($\texttt{tuple[int, str]} \to \texttt{tuple[str, int]}$, $A \times A \to A \times A$, $(A \to A) \times A \to A$), o bien añadir tras la línea 210: «Cuando convenga abreviar escribiremos también `X -> Y`, con los tipos del lenguaje a los lados, para "la firma de una función que recibe un `X` y devuelve un `Y`"; no es sintaxis válida de Python».

**E5. Líneas 220, 316, 403 y ejercicio 1.3 (leve; comprobado contra el registro, fila «fórmula…» de 2.2).**
«$$A \land B \to B \land A$$», «$$(A \to B) \land (B \to C) \to (A \to C)$$».
Las fórmulas se escriben sin paréntesis alrededor de las conjunciones, es decir, suponiendo que $\to$ liga menos que $\land$. Esa convención la fija el libro en 2.2 según el registro. Es habitual y probablemente cabe en «lógica proposicional con tablas de verdad», pero el capítulo no dice nada y el ejercicio 1.3 pide hacer tablas de verdad de fórmulas así.
Corrección propuesta: una frase tras la línea 220: «Como es costumbre, $\land$ liga más que $\to$: la fórmula se lee $(A \land B) \to (B \land A)$».

## Afirmaciones técnicas dudosas

**T1. Línea 109 (media; comprobado por ejecución).**
«La opción `--strict` activa en ambos casos las comprobaciones más exigentes; sin ella, los dos verificadores dejan pasar código con anotaciones incompletas.»
Tres problemas:

1. Con TypeScript 6.0.2, la versión que el propio párrafo cita, es falso para `tsc`: `strict` está activado por omisión. Un archivo con `function f(x) { return x; }` y `g(null)` (con `g(s: string)`) da TS7006 y TS2345 con `tsc --noEmit --target es2022`, sin `--strict`. La frase solo vale para TypeScript 5.
2. «En ambos casos» y «los dos verificadores» son ambiguos: acaban de presentarse tres. Se refiere a mypy y `tsc`.
3. No se dice nada de pyright, que se invoca sin opción y en su modo por omisión (`standard`) acepta sin una queja el código sin anotar: `def f(x): return x + 1` con una llamada `f("a")` pasa pyright con 0 errores (y mypy sin `--strict`), y solo `mypy --strict` protesta. El resumen habla de «modo estricto» para los tres (línea 634) y el capítulo 5 dice «pasa mypy, pyright y tsc en modo estricto».

Corrección propuesta: «La opción `--strict` de mypy y de `tsc` activa las comprobaciones más exigentes; sin ella, mypy deja pasar código sin anotar, y `tsc` anterior a la versión 6 también (desde la 6 el modo estricto es el valor por omisión, pero la opción no estorba). pyright se usa aquí con su configuración por omisión, que para los ejemplos anotados de este libro basta.»

**T2. Línea 470 (media; comprobado por ejecución).**
«Y pyright avisa: «`TypeVar "B" appears only once in generic function signature`». Los dos verificadores traen una regla práctica que sospecha de una función que promete devolver un tipo del que no ha recibido nada.»
La regla de pyright no es esa. Sobre `def impossible[A, B](a: A) -> B` pyright emite **dos** avisos, uno para `A` y otro para `B` («TypeVar "A" appears only once…», «TypeVar "B" appears only once…», los dos con la sugerencia «Use "object" instead»), y termina con «0 errors, 2 warnings». Lo que detecta es una variable de tipo usada una sola vez, sea en un argumento o en el resultado; no tiene que ver con «devolver sin haber recibido». El lector que lo pruebe verá un aviso sobre `A`, que sí se recibe, y la explicación del texto no lo cubre. Además mypy da un error y pyright solo un aviso (el archivo «pasa» pyright), diferencia que el texto apunta con «avisa» pero no aclara. El capítulo 4 (línea 464) atribuye la regla solo a mypy, que es lo correcto.
Corrección propuesta: «Y pyright avisa, sin llegar a dar error, de otra cosa: «`TypeVar "B" appears only once in generic function signature`» (y lo mismo para `A`): una variable de tipo que aparece una sola vez no relaciona nada con nada. La regla de mypy, que sospecha de una función que promete devolver un tipo del que no ha recibido nada, es una versión tosca del razonamiento que acabamos de hacer. `tsc` no tiene ninguna de las dos…».

**T3. Línea 606 (ejercicio 1.5), solución en `F-soluciones-01.md` línea 132, y línea 482 (media; comprobado por ejecución).**
«La firma `tuple[A, A] -> tuple[A, A]` tiene exactamente cuatro implementaciones sin trampas que se comportan de manera distinta.» Solución: «como no se sabe nada de `A`, no se puede fabricar ni transformar ninguno».
En Python y TypeScript sí se sabe algo de cualquier valor: se puede consultar su veracidad, compararlo con `==` o preguntar por su tipo en ejecución, y nada de eso es una trampa según la sección 1.5 (no lanza excepciones, termina, no usa vías de escape). Esta quinta implementación pasa `mypy --strict` y pyright, y su análoga pasa `tsc --strict`:

```python
def fifth[A](p: tuple[A, A]) -> tuple[A, A]:
    return p if p[0] else (p[1], p[0])
```

`fifth((True, False))` da `(True, False)` y `fifth((False, True))` da `(True, False)`: no coincide con ninguna de las cuatro de la solución. Con `isinstance(p[0], int)` o `typeof p[0] === "number"` salen más (también comprobado). El «exactamente cuatro» es, pues, falso tal como está enunciado, y el «Para profundizar» de la línea 482 se queda corto al decir que el argumento «depende de las mismas condiciones que la proposición anterior»: hace falta una condición más, que la función no inspeccione los valores. (La unicidad de `swap` y la proposición de la línea 476 no se ven afectadas: inspeccionar no permite fabricar valores de un tipo desconocido.) La frase de la línea 44, «no sabes… qué operaciones admite», tiene el mismo punto débil.
Corrección propuesta: en el ejercicio, «…exactamente cuatro implementaciones sin trampas que se comportan de manera distinta, si además se exige que la función no inspeccione los valores que recibe (nada de `if p[0]`, `==`, `isinstance` o `typeof`): solo puede copiarlos y recolocarlos». En la línea 482, añadir: «…y de una más: que la función trate los valores de tipo `A` como cajas cerradas. Python y TypeScript no lo garantizan, porque permiten preguntar a cualquier valor por su tipo o compararlo con otro». En la solución, sustituir «como no se sabe nada de `A`» por «como la función no puede inspeccionar los valores de tipo `A`».

**T4. Línea 476 (leve; comprobado contra el capítulo 4, líneas 674–790, y el prefacio, línea 62).**
«**Proposición (enunciada sin demostración).** … sin usar ninguno de los recursos que veremos en la sección 1.5, entonces el enunciado correspondiente es una tautología.»
La sección 1.5 reconoce que su lista es incompleta («Hay más agujeros», línea 527) y el capítulo 4 añade varios que no están en ella (tipos recursivos, `undefined` al indexar, errores del propio verificador). Como proposición sobre Python y TypeScript reales no tiene, por tanto, un enunciado cerrado, y el prefacio reserva la etiqueta «Proposición» para «un resultado que se puede demostrar». Lo que se demuestra en el capítulo 4 es el resultado para el cálculo lambda con tipos simples.
Corrección propuesta: «…sin usar ninguna de las vías de escape de las que hablaremos en la sección 1.5 (y cuya lista completa tendrá que esperar al capítulo 4)…», y en la línea 478: «se podrá enunciar con precisión y justificar, para un lenguaje sin esas vías de escape, en el capítulo 4».

**T5. Líneas 537 y 627 (leve; comprobado contra el registro, fila `partial def` de 9.5).**
«Lean es un lenguaje de ese tipo»; «Tomarse en serio la idea exige un lenguaje total, y Lean lo es.»
Dicho sin matices es más fuerte de lo cierto: Lean admite `partial def` (capítulo 9.5), `sorry` y efectos con excepciones en `IO`. Lo exacto es que esas salidas quedan marcadas y no sirven como demostraciones. La tercera condición de la lista («no haya manera de desactivar el verificador») es la que peor encaja con `sorry`.
Corrección propuesta: «Lean es un lenguaje de ese tipo en todo lo que cuenta como demostración: las pocas salidas que ofrece para programar (las veremos en la Parte II) quedan marcadas y no sirven para demostrar nada».

**T6. Línea 314 y tabla de la línea 328 (leve; comprobado por lectura).**
«Una función con dos argumentos necesita los dos para producir su resultado, así que sus argumentos se leen unidos por «y»».
La regla se usa en `compose`, `pick_left`, `zero_times` y en los ejercicios 1.4 y 1.8, pero la tabla «Reunamos lo que hemos usado» no la recoge, y el registro tampoco («Par ↔ conjunción, función ↔ implicación, habitado ↔ demostrable»).
Corrección propuesta: añadir a la tabla la fila «una función de varios argumentos, `f(x: A, y: B) -> C` | la implicación $A \land B \to C$» y completar la fila del registro.

Las analogías están bien marcadas: la línea 339 dice expresamente que es una analogía, la proposición lleva «enunciada sin demostración» y el recuadro «Intuición» de la línea 204 no se usa como definición. La frase de la línea 232 («El programa *es* el argumento») se adelanta a esa cautela, pero la 339 la corrige enseguida; no lo cuento como defecto. La nota histórica (línea 554) es correcta en fechas (1934, 1958, 1969, publicación en 1980).

## Código sospechoso

**C1. Líneas 101–107 y todos los bloques TypeScript (grave; comprobado por ejecución).**
«Si guardas los ejemplos en `cap01.py` y `cap01.ts`, se comprueban así».
Seguida al pie de la letra, la instrucción falla en TypeScript. `codigo/cap01.ts` lleva una línea `export {};` que el capítulo no menciona en ningún sitio (tampoco los capítulos 2–5 ni el prefacio). Sin ella, el archivo es un script global y la función `length` de la línea 301 choca con la variable global `length` del navegador:

```text
lib.dom.d.ts(43443,13): error TS2300: Duplicate identifier 'length'.
cap01.ts(58,10): error TS2300: Duplicate identifier 'length'.
cap01.ts(66,31): error TS2345: Argument of type 'number' is not assignable to parameter of type '(a: unknown) => number'.
```

(`tsc --strict --noEmit --target es2022`, TypeScript 6.0.2, sobre `cap01.ts` sin la línea `export {};`). Es el primer contacto práctico del lector con el libro y el mensaje no da ninguna pista.
Corrección propuesta: añadir tras el bloque de la línea 107: «En TypeScript, pon al principio del archivo la línea `export {};`. Convierte el archivo en un módulo, de modo que sus nombres no choquen con los de otros archivos ni con los que el navegador define de antemano (sin ella, la función `length` de la sección 1.3 daría «Duplicate identifier»). Los archivos de `codigo/` ya la llevan». Alternativa: renombrar `length` a `strLength` en el capítulo y en `cap01.ts`, aunque el choque entre archivos de distintos capítulos seguiría ahí.

**C2. Líneas 85–86 y 310–311 (leve; comprobado por ejecución).**
«`console.log(swap([1, "uno"])); // [ 'uno', 1 ]`».
Las salidas son correctas (formato de Node), pero el capítulo solo enseña `tsc --noEmit`, que no ejecuta nada ni genera JavaScript, y no dice cómo obtener esa salida. Con Node reciente basta `node cap01.ts` (comprobado con Node 26); con versiones anteriores hay que compilar antes.
Corrección propuesta: una frase tras la línea 109: «Para ejecutarlos: `python cap01.py` y, con Node 23.6 o posterior, `node cap01.ts`» (verificar la versión mínima de Node antes de imprimirla; aquí solo se ha probado la 26).

**C3. Línea 109 (leve; no reproducible en esta máquina).**
«se han comprobado con Python 3.13».
En esta máquina el intérprete es Python 3.14.10 y no hay 3.13 ni 3.12 instalados; el código funciona igual. No es un defecto del texto, pero la afirmación «comprobado con 3.13» no se ha podido reproducir aquí, y la de «valen igualmente Python 3.12 y TypeScript 5» tampoco.

**C4. `F-soluciones-01.md`, línea 170 (leve; comprobado por ejecución que ambas pasan en modo estricto).**
«`cast(T, x)` y `x as any` le dicen al verificador que trate `x` como si fuera del tipo indicado, sin comprobar nada».
Para `as any` no es exacto: no convierte al tipo de retorno, sino a `any`, y es `any` el que luego se acepta en cualquier sitio. El análogo directo de `cast` sería `f as unknown as (b: B) => A`. Tal como está, el lector puede creer que `as T` funciona siempre como `cast(T, x)`, y `f as (b: B) => A` directamente da el error TS2352 (comprobado), que pide pasar antes por `unknown`.
Corrección propuesta: «`cast(T, x)` le dice al verificador que trate `x` como si fuera de tipo `T`, sin comprobar nada. `x as any` hace algo parecido en dos pasos: convierte `x` al tipo `any`, y un valor de tipo `any` se acepta donde se espere cualquier otro tipo».

Sin más incidencias: plantillas, soluciones y capítulo coinciden en nombres y firmas; las soluciones responden a lo que piden los enunciados (con la salvedad de T3 para el 1.5).

## Otros

**O1. Líneas 136 y 216 (leve).** «Por eso `swap_wrong` no compila»; «cuando una función genérica compila». En Python no hay compilación en este sentido, y el capítulo acaba de explicar que el verificador es una herramienta aparte. Propuesta: «no pasa el verificador» / «pasa el verificador», como en el resto del capítulo.

**O2. Líneas 464–465 (leve).** El segundo intento de `converse` en TypeScript muestra solo la primera línea de cada error, mientras que el primero (líneas 453–454) muestra también la línea «'A' could be instantiated…», que `tsc` repite en los dos errores del segundo. No es incorrecto; conviene avisar una vez de que los mensajes se dan abreviados, porque el prefacio promete «el mensaje de error real».

**O3. Lista «Conceptos introducidos» (líneas 632–641) (leve).** No recoge tres filas que el registro sí atribuye al capítulo: «tautología» (1.3), `pick_left`/`pick_right`/`zero_times`/`once`/`twice` (1.4) y la nota histórica (1.6). No afecta al lector, pero las dos listas deberían coincidir.

No se han encontrado erratas ni repeticiones molestas.
