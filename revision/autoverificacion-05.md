# Autoverificación del capítulo 5

Archivo de trabajo; no forma parte del libro. Corresponde a `05-intuicionista-y-clasica.md`, `F-soluciones-05.md` y `codigo/cap05*.py`, `codigo/cap05*.ts`. No hay `Cap05.lean` (Parte I sin Lean) y no se ha tocado `lakefile.toml`.

## 1. Orden de exposición

Tomado del registro (filas `escrito` de los capítulos 1–4): tipo vacío, `Never`/`never`, genéricos y la advertencia «un parámetro de tipo es un tipo que no conozco» (1.1); BHK (2.1); las once reglas, la advertencia sobre la reducción al absurdo (2.5); esquema, letra proposicional (2.2); corrección, tercero excluido como tautología no derivable (2.6); normalización, consistencia, no derivabilidad de $p \lor \lnot p$ (2.7); propiedad de la disyunción (ej. 2.9); términos de prueba y tablas «juicio de tipado / regla lógica» (4.1, 4.5); cuantificadores, testigo, tipos dependientes como idea (4.2); `Either`, `Left`, `Right`, `Not`, `absurd`, `compose`, `contrapositive`, `disjunctive_syllogism`, rarezas de `Never`, intento `excluded_middle` (4.5); lenguaje total, consistencia, problema de la parada, descuido de mypy con `lambda`, argumentos de tipo explícitos `f<X, Y>(…)` (4.6); `Prop`, núcleo (4.7).

Nuevo, con el lugar donde se explica (antes del primer uso o en la misma frase):

| Término o símbolo | Dónde |
|---|---|
| número racional / irracional | Motivación, primera frase |
| alias `ExcludedMiddle` | 5.1 «Lo que pide la firma» |
| argumento de uniformidad (la etiqueta no puede depender de `A`) | 5.1, marcado como «Intuición» |
| oráculo (primer sentido: procedimiento que responde cualquier pregunta) | 5.1 «Y si pudiera mirar…» |
| lógica clásica, regla (TE), clásicamente / intuicionistamente demostrable | 5.1 (definición) |
| completitud de la lógica clásica | 5.1 (teorema enunciado) |
| conjetura de Goldbach | 5.2, en la frase donde aparece |
| demostración constructiva, lógica constructiva | 5.2 (definición) |
| `divmod` | 5.2, frase bajo el bloque |
| proposición decidible; `Decidable` (solo nombrado) | 5.2 (definición informal) |
| lectura de $\lnot\lnot A$ | 5.3, párrafo inicial |
| eliminación de la doble negación; reducción al absurdo | 5.3 «El camino de vuelta…» |
| ley de Peirce | 5.4 «Tres principios» |
| alias `DoubleNegationElim`, `Peirce` | 5.4, bajo la tabla |
| oráculo (segundo sentido: principio recibido como argumento = hipótesis) | 5.4 «Programar con un oráculo» |
| continuación; call/cc; operador de control; Scheme (solo nombrado) | 5.5 «Continuaciones» |
| clase local `Escape`; `readonly value: A` en constructor | 5.5, párrafo bajo los bloques |
| axioma; `Classical.em` (solo nombrado); «no computable» | 5.6 |
| teorema de Glivenko; cálculo de construcciones, Martin-Löf (solo nombrados) | 5.3 «Para profundizar»; 5.7 |

Se dan por sabidos (formación de grado o Python/TS de usuario): logaritmos y potencias, f-strings, plantillas de cadena de TS, `try`/`except`, clases, pila de llamadas.

Posible objeción: «oráculo» se usa en dos sentidos emparentados (5.1 y 5.4); 5.4 lo redefine explícitamente («llamaremos oráculo a ese argumento, porque no preguntamos de dónde sale»). `Decidable` y `Classical.em` aparecen como nombres en prosa, sin código, con remisión a los capítulos 21 y 25.

Referencias hacia delante, todas con explicación mínima en el sitio: capítulo 7 (nota sobre `if`), 21 (`Decidable`, listar axiomas), 25 (axiomas, lo clásico en Lean), 14 (los ejemplos como teoremas), 6 (instalación).

## 2. Lean

El capítulo no contiene código Lean ni se entrega archivo `.lean`. Para no nombrar nada sin comprobar, se ejecutó en el directorio temporal, con Lean 4.36.0 (`lean --version`: `Lean (version 4.36.0, x86_64-unknown-linux-gnu, …)`), un archivo de prueba:

- `#check @Classical.em` → `Classical.em : ∀ (p : Prop), p ∨ ¬p`; `#check @Decidable` → `Decidable : Prop → Type`. Son los dos únicos nombres de biblioteca que cita el capítulo.
- `#print axioms Classical.em` → `'Classical.em' depends on axioms: [propext, Classical.choice, Quot.sound]`. Respalda la frase de 5.6 «la biblioteca declara un número muy pequeño de axiomas y a partir de ellos demuestra el tercero excluido» y «de un principio de elección, con ayuda de los otros».

No hay `-- VERIFICAR:` ni `sorry`.

Afirmaciones sobre Lean en 5.6 que **no** he ejecutado y quedan a cargo de los capítulos 21 y 25: que una definición que usa elección clásica para producir un dato debe declararse no computable; que el `if` exige una instancia de decidibilidad.

## 3. Python y TypeScript

Versiones: Python 3.13.18, mypy 2.3.1, pyright 1.1.414, TypeScript 6.0.2, Node 22.

| Archivo | `mypy --strict` | `pyright` | `tsc --strict --noEmit --target es2022` |
|---|---|---|---|
| `cap05.py` / `cap05.ts` | Success: no issues | 0 errors, 0 warnings | sin errores |
| `cap05_ejercicios.py` / `.ts` | Success: no issues | 0 errors, 0 warnings | sin errores |
| `cap05_soluciones.py` / `.ts` | Success: no issues | 0 errors, 0 warnings | sin errores |

Ejecución: `python3 cap05.py` y `node` sobre el JavaScript compilado de `cap05.ts` dan las salidas que el capítulo cita (`Left(value=5)`, `Right(value=3)`, `-1`, `None`/`null`, y las dos líneas de `report`). Lo mismo para `cap05_soluciones` (salida del ejercicio 5.7).

Intentos fallidos, comprobados descomentándolos en una copia:

- `excluded_middle` (repetido de 4.5) y `double_negation_elim` en Python: mypy da `Argument 1 to "absurd" has incompatible type "A"; expected "Never"  [arg-type]` en los dos; pyright señala las mismas líneas (`Argument of type "A@double_negation_elim" cannot be assigned to parameter "x" of type "Never"…`). Los dos verificadores coinciden, como pedía el aviso del capítulo 4.
- `doubleNegationElim` en TypeScript: `error TS2345: Argument of type 'A' is not assignable to parameter of type 'never'.`
- Ejercicio 5.7, apartado 2: ejecutado; Python termina con `call_cc.<locals>.Escape: Left(value=42)` y Node con una excepción no capturada `Escape { value: { tag: 'left', value: 42 } }`.

Aviso técnico seguido: en Python todas las funciones interiores son `def` anotados; no hay ninguna `lambda` nueva (la única del archivo es la de `compose`, copiada del capítulo 4). Las funciones `-> Never` no llevan `return`.

Correspondencia texto–código: un script comprueba que cada bloque `python`/`typescript` de los dos `.md` aparece literalmente en su archivo (tal cual o comentado) y que cada línea de los bloques `text` aparece en algún archivo. Resultado: 42 bloques en el capítulo y 12 en las soluciones, 0 fallos.

## 4. Motivación, ejemplo trabajado, advertencia, ejercicios

- Motivación: sección inicial (la demostración de $\sqrt{2}^{\sqrt{2}}$, que no entrega el testigo).
- Ejemplo trabajado completo: $\lnot\lnot(A \lor \lnot A)$ en 5.3 (búsqueda, derivación de nueve líneas con términos, programa en los dos lenguajes, lectura). Segundo, más breve: `dne_from_em` en 5.4, con tabla.
- Advertencias: «lo que el intuicionista no dice» (5.2); «equivalentes como principios, no fórmula a fórmula» (5.4); «esto es una ilustración» (5.5).
- Ejercicios: ocho (dos ★, cuatro ★★, dos ★★★), con solución en `F-soluciones-05.md` y plantillas en `codigo/cap05_ejercicios.*`.

## 5. Analogías y resultados formales

Resultados formales, demostrados en el texto a partir de lo anterior: la proposición $\vdash \lnot\lnot(A \lor \lnot A)$ y su consecuencia (5.3); el corolario de no derivabilidad de $\lnot\lnot p \to p$ y de Peirce (5.4), que se apoya en 2.7; las cuatro conversiones entre principios, cada una transcripción de una derivación con una hipótesis (una tabla escrita; otra en la solución 5.4).

Resultados formales solo enunciados, marcados como tales: completitud de la lógica clásica (5.1); teorema de Glivenko (5.3, «Para profundizar»); equivalencia de los tres esquemas (5.4, teorema; las cuatro derivaciones están dadas como programas, y el paso de «programa con oráculo» a «derivación con hipótesis» se apoya en la sección 4.1); resultado de Griffin (5.5, «Para profundizar»).

Argumentos informales, marcados como tales: el de uniformidad de 5.1 (caja «Intuición», que remite a 2.7 para la demostración); el del problema de la parada (5.1, «este segundo argumento también es informal»); la definición de proposición decidible («informal» en el título); `decide_even` («esto es solo una ilustración»); todo 5.5 sobre `call_cc` y `with_excluded_middle` (advertencia «esto es una ilustración», que además reconoce que usa `raise`/`throw`).

Duda honrada: el teorema de equivalencia de 5.4 se enuncia para «esquemas añadidos a las once reglas». La dirección Peirce → doble negación usa ($\bot\text{E}$), que está entre las once; el texto no lo subraya, pero la solución 5.4 sí comenta el papel de `absurd`.

## 6. Pasaje más difícil

La lectura de `not_not_excluded_middle` (5.3, «La lectura») y su reaparición en `with_excluded_middle` (5.5): hay que seguir una función que se llama dos veces con respuestas distintas. Se apoya en la metáfora del adversario y en una ejecución real con salida impresa. El segundo candidato es `call_cc` simulado, por la clase local y el flujo de excepciones; se explica en el párrafo siguiente al bloque y 5.5 es prescindible para el resto del libro (se dice al empezar). Creo que se entiende sin fuentes externas; la parte que más lo exige es la idea de «continuación», que solo se describe.

## 7. Formato

Sin HTML (los `<…>` que aparecen están en bloques de código TypeScript). Un solo `#`; secciones `## 5.1`–`## 5.7`; subsecciones `###`; sin saltos de nivel. 42 bloques de código, todos cerrados y etiquetados (`python`, `typescript`, `text`). Cajas con el formato `> **Tipo (…).**`.

Longitud: 8.565 «palabras» contando por espacios todo lo que no es bloque de código (incluye fórmulas LaTeX, tablas de derivación, ejercicios, resumen y lista de conceptos); 7.973 si cada fórmula cuenta como una palabra. Está en el borde superior del intervalo pedido; lo digo tal cual.

## 8. `#eval` y programas

No aplica (Parte I).

## Desviaciones del plan y avisos para capítulos posteriores

1. **Estructura.** Las siete secciones del plan, con sus títulos. Añadidos dentro de ellas: la definición formal de lógica clásica y el teorema de completitud en 5.1; las proposiciones decidibles en 5.2 (el plan las mencionaba en el resumen del capítulo, sin sección); un cierre «Fin de la Parte I» como subsección de 5.7.
2. **5.4 «(derivaciones)».** Se da una derivación en tabla (`dne_from_em`) y las otras tres conversiones como término/programa; la de `em_from_peirce` está en la solución 5.4. Escribir las cuatro tablas habría alargado un capítulo ya en el límite.
3. **Oráculos sin tipos de rango superior.** Las conversiones reciben el principio *en la instancia que necesitan* (`DoubleNegationElim[ExcludedMiddle[A]]`, `Peirce[A, Never]`), no un oráculo «para toda fórmula», que exigiría pasar una función genérica como argumento (protocolos con `__call__` genérico en Python). La advertencia de 5.4 convierte la limitación en contenido: la equivalencia es entre esquemas.
4. **call/cc.** Además de `call_cc` (tipo = Peirce) se añade `with_excluded_middle`, de tipo $(A \lor \lnot A \to C) \to C$, porque el tercero excluido «a secas» obtenido de `call_cc` no se puede ejecutar con la simulación (la continuación se usaría fuera del `try`; es el ejercicio 5.7). No se nombra el estilo de paso de continuaciones ni la traducción de Gödel–Gentzen más allá de la nota histórica.
5. **Repetición mínima del capítulo 4.** El bloque Python de `excluded_middle` se repite una vez en 5.1 (cinco líneas) para analizarlo; `double_negation_intro` y `triple_negation`, que en el capítulo 4 eran ejercicios (4.2 y 4.8), reaparecen como texto, la primera reescrita con `def`.
6. **Historia.** No se repite el párrafo del capítulo 1; se añaden Brouwer 1908, Heyting 1930, Kolmogórov 1925 y 1932, Glivenko 1929, Gödel–Gentzen 1933, Gentzen 1935 (versiones intuicionista y clásica), Church 1940, Prawitz 1965, Griffin 1990, Martin-Löf, Coquand–Huet. Las fechas son de memoria, no contrastadas en esta sesión con las fuentes; un revisor debería confirmarlas. La anécdota del «pacto con el diablo» de Wadler se escribió y se quitó por longitud.
7. **Otros archivos.** No se ha tocado PLAN.md ni ningún otro capítulo. En REGISTRO.md solo se han sustituido las cinco filas planificadas del capítulo 5 por doce filas `escrito`.
8. **Observación sobre capítulos anteriores (no corregida).** Ninguna incoherencia encontrada. 2.6 ya decía «la lógica clásica se obtiene añadiendo el tercero excluido como regla adicional»; 5.1 lo formaliza con el nombre (TE).

### Para los capítulos de la Parte II (7 y 21)

- 5.2 promete que `Decidable` «la encontrarás de pasada en el capítulo 7 y se estudia en el capítulo 21», y la describe como «un programa total que determina cuál se cumple y entrega la prueba». La imagen sembrada es `decide_even`: un booleano «con evidencia». `Bool` se presenta como «la sombra» del procedimiento de decisión (conserva la etiqueta, tira la evidencia): el capítulo 21 puede recogerlo al tratar `Bool` frente a `Prop`.
- 5.6 promete que Lean «puede listar de qué axiomas depende un teorema (capítulo 21)», sin nombrar `#print axioms`.

### Para el capítulo 14

- Todo lo constructivo de este capítulo se transcribe a Lean directamente, con el oráculo como hipótesis. Comprobado en el directorio temporal con v4.36.0 (compila, y `#print axioms` responde «does not depend on any axioms»):
  - `theorem not_not_excluded_middle (A : Prop) : ¬¬(A ∨ ¬A) := fun k => k (Or.inr (fun a => k (Or.inl a)))`
  - `theorem dne_from_em (A : Prop) (em : A ∨ ¬A) (nnA : ¬¬A) : A := match em with | Or.inl a => a | Or.inr na => absurd na nnA`
  - `theorem em_from_dne (A : Prop) (dne : ¬¬(A ∨ ¬A) → A ∨ ¬A) : A ∨ ¬A := dne (not_not_excluded_middle A)`
  - `theorem peirce_from_em (A B : Prop) (em : A ∨ ¬A) (f : (A → B) → A) : A := match em with | Or.inl a => a | Or.inr na => f (fun a => absurd a na)`
  - `theorem dne_from_peirce (A : Prop) (peirce : ((A → False) → A) → A) (nnA : ¬¬A) : A := peirce (fun na => absurd na nnA)`
- Ojo: el `absurd` de Lean es `absurd : a → ¬a → b` (dos argumentos), no el `absurd` de la Parte I (`⊥ → A`, que en Lean es `False.elim`). Ya lo avisaba el capítulo 4.
- Nombres con que el lector llega: `double_negation_intro`, `triple_negation`, `not_not_excluded_middle`, `dne_from_em`, `em_from_dne`, `peirce_from_em`, `dne_from_peirce`; de ejercicios: `not_not_map`, `not_not_dne`, `em_from_peirce`, `peirce_from_dne`, `de_morgan_classical`, `implies_to_or`, `contrapositive_converse`. Equivalentes de biblioteca que existen en v4.36.0 (comprobado con `#check`): `not_not_intro : p → ¬¬p`, `not_not_em : ¬¬(a ∨ ¬a)`, `not_not_not : ¬¬¬a ↔ ¬a`.
- Términos de prueba fijados: $\lnot\lnot(A \lor \lnot A)$ es $\lambda k.\, k\ (\mathsf{in}_2\, (\lambda a.\, k\ (\mathsf{in}_1\, a)))$; `dne_from_em` es $\mathsf{case}\ s\ \mathsf{of}\ \mathsf{in}_1\, a \Rightarrow a;\ \mathsf{in}_2\, m \Rightarrow \mathsf{absurd}\ (n\ m)$.
- El intento fallido del tercero excluido, que el capítulo 14 debe repetir en Lean según el encargo, tiene ya su análisis en 5.1; el capítulo 14 puede limitarse a mostrar que Lean tampoco deja completarlo y remitir aquí.
- El lector **no** ha visto ninguna línea de Lean en este capítulo; los únicos nombres de Lean mencionados son `Decidable` y `Classical.em`, en prosa.

### Para el capítulo 25

- Ya está dicho en prosa y el capítulo 25 debe cumplirlo con código: (a) el núcleo no tiene regla del tercero excluido; (b) `Classical.em` es un *teorema* que depende de axiomas (comprobado: `[propext, Classical.choice, Quot.sound]`), y «de un principio de elección, con ayuda de los otros, se llega al tercero excluido» (Diaconescu, sin nombrarlo); (c) un axioma es «la declaración de que un tipo tiene un habitante, sin dar el término… la versión oficial de nuestros oráculos»; (d) lo clásico vive en `Prop` y no tiene contenido computacional: «no existe el salto hacia atrás de la sección 5.5»; (e) las definiciones que eligen un dato clásicamente deben declararse no computables (la palabra `noncomputable` no aparece); (f) «decidir es otra cosa que saber»: `Decidable` frente a `Classical.em`; (g) el libro «procura» no usar el tercero excluido en las Partes III–V.
- Resultado que el capítulo 25 puede citar como ya conocido: para una proposición decidible, la reducción al absurdo es constructiva (`dne_from_em` con el procedimiento de decisión en lugar del oráculo). En Lean: `Decidable.em`, `Decidable.byContradiction`, `Decidable.of_not_not` existen en v4.36.0 (`#check`); también `Classical.byContradiction : (¬p → False) → p`, `Classical.not_not : ¬¬a ↔ a`, `Classical.byCases`.
- Equivalencias ya demostradas (como esquemas): tercero excluido ⇔ doble negación ⇔ Peirce, con la advertencia de que no es fórmula a fórmula. Principios «solo clásicos» ya vistos en ejercicios: $\lnot(A \land B) \to \lnot A \lor \lnot B$, $(A \to B) \to \lnot A \lor B$, recíproco de la contraposición, tercero excluido débil $\lnot A \lor \lnot\lnot A$ (no demostrable; ej. 5.8). Son candidatos naturales a los «pares de pruebas constructiva/clásica» del plan.
- La demostración no constructiva de la motivación (irracionales $a$, $b$ con $a^b$ racional) y la conjetura de Goldbach están disponibles como ejemplos ya contados.
- Glivenko está enunciado (5.3) y call/cc descrito (5.5) como ilustración; el capítulo 25 no necesita volver sobre ninguno de los dos. Si quiere decir que `Classical.em` «no salta», la imagen de `with_excluded_middle` ya está sembrada.
