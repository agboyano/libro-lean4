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
- Recuadros: «Definición», «Nuevo concepto», «Advertencia», «Intuición», «Para profundizar», «Teorema», «Ejemplo», «Corolario» y una «Vista previa» (4.8). **Inconsistencia leve:** los capítulos 1–17 usan sobre todo «Nuevo concepto» y los 18–27 sobre todo «Definición» para lo mismo. Propuesta: unificar en una pasada editorial; no afecta al contenido.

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

Guion: cada término que un capítulo presenta en cursiva con su inglés entre paréntesis, o en un recuadro de definición, se busca en `A-glosario.md`. Faltaban 22 términos de vocabulario; **añadidos**: analizador léxico, analizador sintáctico, análisis descendente recursivo, anotación de tipo, cadena de relaciones, caché, código de salida, gramática, identificador, Infoview, interpolación de cadenas, inyección, literal, manifiesto, parametricidad, permutación, plantilla, sentencia, token, toolchain, unit. El glosario tiene ahora 218 entradas, ordenadas alfabéticamente por programa.

No se han añadido, a propósito: nombres de Lean (`deriving`, `sorry`, `Prop`), que están en los apéndices C y D, y variantes gramaticales de términos que ya están («currificar», «polimórfica», «impredicativo»).

## 9. Lo que esta revisión no cubre

1. La prosa: claridad, repeticiones, y el uso en el texto de términos aún no definidos.
2. Las afirmaciones no comprobables por máquina. Cada `autoverificacion-NN.md` las lista en «Dudas honestas»; las más expuestas son las del capítulo 27 (contenido de los libros recomendados, descrito de memoria) y las cifras sobre Mathlib de 26.1.
3. La extensión de VS Code (6.3), que no se ha podido usar.
4. Una actualización real de versión (27.9), descrita y no ejecutada.

## 10. Resumen de cambios aplicados en esta revisión

- `06-instalacion-y-entorno.md`: cuatro frases de 6.6.
- `F-soluciones-13.md`: una línea de un bloque.
- `A-glosario.md`: 22 entradas nuevas, 11 filas en el índice inverso, ordenación.

Propuestas no aplicadas: media frase en 8.6; unificar «Nuevo concepto»/«Definición»; guardar las capturas de 19–24; revisar la longitud del capítulo 4.
