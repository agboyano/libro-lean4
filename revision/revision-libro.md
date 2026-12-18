# Revisión del libro (Fase 3, «Revisa el libro»)

Archivo de trabajo; no forma parte del libro. Fecha: 18-12-2026. Alcance: prefacio, capítulos 1–27, soluciones 01–26, apéndices A–E, `codigo/` y `codigo-mathlib/`.

La revisión es sobre todo mecánica: guiones que recorren todos los archivos. No sustituye a la lectura capítulo a capítulo («Revisa el capítulo N»), que sigue pendiente para los capítulos 18–27, escritos y autoverificados por el mismo autor.

## 1. Código

| Comprobación | Resultado |
|---|---|
| `lake build` en `codigo/` (todos los módulos recompilados) | correcto, 136 trabajos; los únicos avisos son de `sorry` (plantillas de ejercicios y los `sorry` deliberados) |
| avisos `deprecated` en `codigo/` | ninguno |
| `lake build` en `codigo-mathlib/` | correcto, 18258 trabajos; aviso de «module system» por archivo (explicado en 26.2) |
| `mypy --strict` sobre todos los `.py` | sin errores |
| `pyright` sobre todos los `.py` | 0 errores, 0 avisos |
| `tsc --strict --noEmit --target es2022` sobre todos los `.ts` | sin errores |

**Código obsoleto: no se ha encontrado.** El único nombre obsoleto que el libro menciona es `push_neg`, y lo hace a propósito (26.5).

## 2. Bloques de código frente a los archivos

`comprobar-bloques.py` sobre cada capítulo y cada archivo de soluciones, contra todos los `.lean` del proyecto. De los bloques `lean`, solo dos no aparecían literalmente:

| Archivo | Hallazgo | Estado |
|---|---|---|
| `F-soluciones-13.md`, ejercicio de `NegExpr` | el bloque empezaba por `def parseNegExpr …` y en `Cap13_Soluciones.lean` es `  partial def parseNegExpr …` (dentro de un `mutual`). Tal como estaba no compilaba aislado y contradecía la línea siguiente del propio bloque, que sí dice `partial def` | **corregido** |
| `13-mini-proyecto-evaluador.md`, plantilla de `NegExpr` | todas las líneas están en `Cap13_Ejercicios.lean`; difiere solo en líneas en blanco | sin acción |

Los bloques `text` (estados y mensajes) de los capítulos 1–24 no se pueden cotejar hoy: sus capturas estaban en carpetas temporales de las sesiones en que se escribieron. Los de 25 y 26 sí quedan en `revision/cap25-estados.lean` y `cap26-estados.lean`. **Propuesta:** en una revisión posterior, volver a generar las capturas de 19–24 desde `revision/capNN-estados.lean` y guardarlas como comentarios, como se hizo en el 26.

## 3. Regla de exposición

Guion: para unas ochenta construcciones (tácticas, palabras clave, símbolos), se busca su primer uso en un bloque `lean` y se compara con el capítulo que la presenta. Resultado, tras descartar falsos positivos (`And.intro` y `Eq.subst` no son las tácticas `intro` y `subst`):

| Lugar | Uso adelantado | Valoración |
|---|---|---|
| 4.8 | `theorem`, `∧`, `Prop` | deliberado: «vista previa», marcada como no explicada (registro, fila de 4.8) |
| 6.4 | `IO` en la plantilla de `main` | deliberado: «caja negra» hasta el 12 (registro) |
| 8.6 | `deriving instance Repr, BEq for Celsius` | la palabra `instance` aparece tres capítulos antes de las clases. El texto la presenta como «una orden aparte», sin explicar `instance`. **Leve.** Propuesta: añadir media frase («la palabra `instance` se explica en el capítulo 11») |
| 14.8, 15.6, 17.7, 18.8 | `#check Classical.em`, `funext`, `propext` | deliberado: solo nombrados, y el registro lo dice |

**No se han encontrado violaciones** en bloques de código. El guion no ve la prosa: un término usado en el texto antes de su definición no lo detecta. Eso es trabajo de «Revisa el capítulo N».

## 4. Referencias y enlaces

- Enlaces entre archivos (`](archivo.md)`): 0 rotos.
- Referencias «sección N.M» en capítulos, soluciones y apéndices: todas apuntan a un encabezado `## N.M` que existe.
- `REGISTRO.md`: no queda ninguna fila `planificado`.
- No queda ningún `-- VERIFICAR:` ni `TODO`.

## 5. Afirmaciones que habían quedado desfasadas

| Lugar | Decía | Estado |
|---|---|---|
| 6.6, segundo párrafo | «Buena parte de esta sección no se ha podido ejecutar en el entorno donde se compiló el libro…» | **corregido**: ahora remite al proyecto real del capítulo 26 |
| 6.6, «Después hay que traer la caché» | daba la orden como paso obligado y la descarga automática como algo leído en la configuración | **corregido**: se dice que con `v4.36.0` se lanza sola, y que así ocurrió |
| 6.6, «lo que sí se ha comprobado ejecutándolo es…» | restringía lo comprobado a los archivos de la plantilla | **corregido** |
| 6.3 | «no se ha podido comprobar» (la extensión de VS Code, sin interfaz gráfica) | sigue siendo cierto; sin acción |
| `F-soluciones-06.md`, ejercicio de Unicode | «no se ha podido comprobar en VS Code; tomadas de la tabla de la extensión» | sigue siendo cierto, y coincide con el cotejo del apéndice E |

Queda una diferencia menor entre 6.6 y el proyecto real: el `lakefile.toml` que muestra 6.6 incluye `weak.linter.mathlibStandardSet = true`, y el de `codigo-mathlib/` no (26.2 lo explica). No es un error.

## 6. Notación y formato

- Etiquetas de bloque: solo `lean`, `text`, `python`, `typescript`, `bash`, `toml`. Ningún bloque sin etiqueta.
- Un `#` por archivo; sin HTML.
- `fun x => …` en todo el libro; `↦` solo en el capítulo 26 y como salida de Lean. Ningún `λ` en código.
- Identificadores: ninguno con tildes ni eñes.
- Recuadros: «Definición» (98), «Nuevo concepto» (45), «Advertencia», «Intuición», «Para profundizar», «Teorema», «Ejemplo», «Corolario» y una «Vista previa» (4.8). «Definición» y «Nuevo concepto» conviven en todo el libro (60 y 34 en los capítulos 1–17; 38 y 11 en los 18–27), como permite el encargo; no hay inconsistencia entre partes.

## 7. Estructura y longitud

Todos los capítulos tienen objetivos, prerrequisitos, motivación, ejercicios, resumen y conceptos introducidos, salvo el 27, que por plan no tiene ejercicios. Todos tienen entre 5 y 10 ejercicios, archivo de soluciones y autoverificación (del capítulo 1 no hay archivo `autoverificacion-01.md`).

Longitud (palabras fuera de bloques; el recuento incluye las fórmulas, así que sobrestima la Parte I): diez capítulos pasan de 8.000.

| Capítulo | Palabras |
|---|---|
| 4 | 11.988 |
| 2 | 10.212 |
| 3 | 8.869 |
| 17 | 8.684 |
| 5 | 8.565 |
| 18 | 8.505 |
| 14 | 8.443 |
| 7 | 8.265 |
| 13 | 8.241 |
| 12 | 8.101 |

**Propuesta:** solo el 4 y el 2 merecen mirarse. El 4 podría ceder 4.8 (la vista previa) o parte de 4.6; es una decisión del autor, no un defecto.

## 8. Glosario

Guion: cada término que un capítulo presenta en cursiva con su inglés entre paréntesis, o en un recuadro de definición, se busca en `A-glosario.md`. Faltaban 21 términos de vocabulario; **añadidos**: analizador léxico, analizador sintáctico, análisis descendente recursivo, anotación de tipo, cadena de relaciones, caché, código de salida, gramática, identificador, Infoview, interpolación de cadenas, inyección, literal, manifiesto, parametricidad, permutación, plantilla, sentencia, token, toolchain, unit. El glosario tiene ahora 218 entradas, ordenadas alfabéticamente por programa.

No se han añadido, a propósito: nombres de Lean (`deriving`, `sorry`, `Prop`), que están en los apéndices C y D, y variantes gramaticales de términos que ya están («currificar», «polimórfica», «impredicativo»).

## 9. Lo que esta revisión no cubre

1. La prosa: claridad, repeticiones, y el uso en el texto de términos aún no definidos.
2. Las afirmaciones no comprobables por máquina. Cada `autoverificacion-NN.md` las lista en «Dudas honestas»; las más expuestas son las del capítulo 27 (contenido de los libros recomendados, descrito de memoria) y las cifras sobre Mathlib de 26.1.
3. La extensión de VS Code (6.3), que no se ha podido usar.
4. Una actualización real de versión (27.9), descrita y no ejecutada.

## 10. Resumen de cambios aplicados en esta revisión

- `06-instalacion-y-entorno.md`: cuatro frases de 6.6.
- `F-soluciones-13.md`: una línea de un bloque.
- `A-glosario.md`: 21 entradas nuevas, 11 filas en el índice inverso, ordenación.

Propuestas no aplicadas: media frase en 8.6; guardar las capturas de 19–24; revisar la longitud del capítulo 4.

## 11. Revisión capítulo a capítulo (18–27), 18-12-2026

Cada capítulo de 18 a 27 lo leyó un revisor independiente (uno por capítulo, sin acceso a las notas del autor), contra `REGISTRO.md` y ejecutando Lean. Los informes completos están en `revision/revision-capNN.md`.

| Capítulo | Grave | Media | Leve | Código |
|---|---|---|---|---|
| 18 | 0 | 2 | 7 | compila; salidas reales |
| 19 | 0 | 3 | 9 | compila; salidas reales |
| 20 | 0 | 2 | 13 | compila; salidas, errores y estados reales |
| 21 | 0 | 4 | 9 | compila; salidas reales |
| 22 | 0 | 3 | 15 | compila; todos los estados regenerados y coincidentes |
| 23 | 0 | 4 | 10 | compila; salidas reales |
| 24 | 0 | 5 | 9 | compila; 36 estados coincidentes |
| 25 | 0 | 2 | 16 | compila; ocho errores reproducidos |
| 26 | 1 | 8 | 10 | compila; una salida de `#print` no era la real |
| 27 | 1 | 6 | 12 | sin código; 62 de 78 afirmaciones externas verificadas |

Los dos graves:

- **26.7:** «La prueba es clásica, por el `by_contra`» era falso. Sobre una meta decidible `by_contra` no usa `Classical.choice`; los tres axiomas de `infinite_primes` vienen de `Nat.minFac_prime`. Corregido en 26.5, 26.7, el resumen y el registro.
- **27.4:** se decía que no había traducción de *Software Foundations* a Lean con respaldo de los autores. Existe *Software Foundations in Lean*, del grupo de los autores, con dos volúmenes completos (comprobado en su repositorio el 18-12-2026). Párrafo reescrito.

**Aplicado:** todos los hallazgos graves y medios, y los leves con corrección inequívoca (referencias de sección erróneas, erratas de recuento, textos de avisos, glosas de términos sin presentar). Cambios de código: `obtain` en lugar de `have ⟨…⟩` en la solución 25.5; `dvd_mul_of_dvd_left` en la solución 26.4; la salida de `#print Even` con `↦`. Después: `lake build` correcto en los dos proyectos (136 y 18258 trabajos), ningún bloque `lean` de 18–26 sin encontrar, ningún enlace roto.

**No aplicado, queda a criterio del autor** (detalle en cada informe):

- 18: demostrar `2 ≠ 3` sin `nomatch` para que no dependa de `propext` (T5).
- 19: «modo de tácticas» se quitó del resumen en vez de introducirlo en 19.1 (E2).
- 20: `unfold square double` con dos nombres en la solución 20.8 (E2); mensaje de error recortado en 20.2 (C3).
- 21: el `Coupon` del capítulo no es literalmente el de 18.7 (C1; solo se cambió la frase); mensajes con la sugerencia final omitida sin aviso.
- 22: números de línea de los mensajes de error que no cuadran con el bloque impreso (C3; ocurre también en otros capítulos).
- 23: E1 se resolvió explicando `rw` con `↔`, no evitándolo; la fila 20.1 del registro no se ha tocado.
- 24: la propiedad 4 de 13.8 (`eval` nunca da `stackUnderflow`) sigue sin demostrar; ahora el texto lo dice. Podría ser un ejercicio.
- 25: los ejercicios 25.1 y 25.2 repiten enunciados ya resueltos en el texto (C1); `intros` en `Cap25.lean` (E7); `Nat.lt_succ_of_le` sin presentar en la solución 25.7 (E3; se añadió una pista al enunciado).
- 26: `Dvd.dvd` y vocabulario algebraico («anillo», «cuerpo») glosados solo de pasada; las cabeceras de los `.lean` recomiendan `lake env lean`.
- 27: lo que se dice de Nederpelt y Geuvers (D13) se ha suavizado, pero nadie ha abierto el libro; el canal de anuncios de Zulip no se pudo comprobar.

Los capítulos 1–17 se revisan en la sección 12.

## 12. Revisión capítulo a capítulo (1–17), 18-12-2026

Mismo método que en la sección 11, en tandas de cinco capítulos (1–5, 6–10, 11–15, 16–17). Los informes completos están en `revision/revision-capNN.md`.

| Capítulo | Grave | Media | Leve | Código |
|---|---|---|---|---|
| 1 | 1 | 4 | 13 | Python y TypeScript pasan los verificadores; el TypeScript del texto fallaba sin `export {};` |
| 2 | 0 | 1 | 10 | sin código; todas las derivaciones correctas |
| 3 | 0 | 2 | 6 | verificadores limpios; todas las reducciones correctas |
| 4 | 0 | 1 | 12 | verificadores limpios; mensajes reales |
| 5 | 0 | 1 | 11 | verificadores limpios; `node cap05.ts` no ejecuta el archivo |
| 6 | 0 | 2 | 9 | salidas de `lake` reales; elan solo contra su código fuente |
| 7 | 0 | 1 | 7 | compila; un número de línea de un error no era el real |
| 8 | 0 | 2 | 6 | compila; salidas y errores reales |
| 9 | 0 | 3 | 4 | compila; salidas y errores reales |
| 10 | 0 | 1 | 8 | compila; salidas reales |
| 11 | 0 | 2 | 2 | compila; salidas y errores reales |
| 12 | 0 | 3 | 4 | compila; sesiones de `pedidos` reproducidas |
| 13 | 0 | 2 | 6 | compila; sesión reproducida; 90 150 árboles probados sin contraejemplo |
| 14 | 0 | 1 | 6 | compila; ningún teorema depende de axiomas |
| 15 | 0 | 2 | 6 | compila; salidas y errores reales |
| 16 | 0 | 2 | 6 | compila; ningún teorema depende de axiomas |
| 17 | 0 | 4 | 9 | compila; ninguna solución depende de axiomas |

El único grave:

- **1.1:** los ejemplos de TypeScript no pasaban `tsc` tal como se pedía escribirlos, porque `length` choca con un nombre global del DOM (`TS2300`). El texto pide ahora `export {};` al principio del archivo, como ya hacían los archivos de `codigo/`.

Medios que cambian lo que el lector aprende (todos corregidos): `elan default` no descarga la toolchain en elan 4.x (6.1); las definiciones de `where` no son locales, llevan el nombre de la función como prefijo (7.4); la recursión de cola mutua sí gasta pila, y `partial` exige un habitante del tipo de la función (9.3, 9.5); `a[i]!` no funciona con tipos propios sin `Inhabited` (10.5); `lineCostShort` no abreviaba `lineCost`, cambiaba el orden de los pasos (12.3); la vuelta `parse ∘ render` también exige nombres de variable que sean identificadores, y el resumen prometía demostrar las cinco propiedades de 13.8; el ejercicio 16.9.2 repetía el 15.6 (sustituido por `true_enc_iff`); la solución 17.8 prometía una demostración que el capítulo 25 no contiene.

**Aplicado:** todos los graves y medios, y los leves con corrección inequívoca. Cambios de código: comentario de `cap05.ts` (compilar antes de ejecutar), `Cap06_Ejercicios.lean` (dónde copiar las líneas del ejercicio 6.6), comentario de `cap09.py` (texto de `ZeroDivisionError` en Python 3.14), `Cap12.lean` (nuevo `#eval lineCostShort "paella" "2"`), `Cap16_Ejercicios.lean` y `Cap16_Soluciones.lean` (ejercicio 16.9.2). Registro: filas de 12.7, 13.8, 14.8, 11.3 y 15.3.

**No aplicado, queda a criterio del autor** (detalle en cada informe):

- 1: cómo ejecutar los archivos `.ts` no se explica en el capítulo 1; «comprobado con Python 3.13» no se puede reproducir en la máquina de revisión (3.14), y los comentarios citan Node 22 (aquí, Node 26; los mensajes coinciden).
- 4: 13 025 palabras; unas 1 000 prescindibles. El revisor no recomienda partir el capítulo.
- 6: vocabulario de Git («clonar», «rama», «etiqueta») sin glosar en 6.6.
- 7: `min`, `Char.isDigit`, `toUpper` solo aparecen en código; `Nat.sub` solo en el ejercicio 7.4; absolutos que el capítulo 12 matiza («no existe `return`», «el `else` es obligatorio»).
- 8: «Lean exige todos los campos» no cuenta con los valores por omisión, que el libro no presenta.
- 10: `String.append` y `Nat.add` en las comprobaciones de los ejercicios sin presentar.
- 13: `(1 2)` dice «falta un paréntesis de cierre» aunque el paréntesis está; arreglarlo cambia el mensaje en el código, el proyecto, la sesión grabada y el texto. La propiedad 4 sigue sin demostrar en ningún capítulo; la idempotencia de `simplify` (verdadera) no se retoma.
- 14: enunciados algo imprecisos de los ejercicios 14.1, 14.4 y 14.8; tres citas no literales.
- 15: mencionar que Coq/Rocq sí tiene universos acumulativos; varias citas no literales.
- 17: `Vec.head`, `Vec.zip` y otras dependen de `propext` por el `match` sobre índices; el capítulo no afirma nada sobre axiomas, y los capítulos 23 y 25 lo explican.
