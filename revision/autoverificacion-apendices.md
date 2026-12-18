# Autoverificación — Apéndices A–E

Archivo de trabajo; no forma parte del libro.

Archivos: `A-glosario.md`, `B-tabla-curry-howard.md`, `C-chuleta-tacticas.md`, `D-chuleta-lenguaje.md`, `E-unicode.md`; `codigo/ApendiceB.lean`, `codigo/ApendiceC.lean`, `codigo/ApendiceD.lean`, `codigo/apendice_d.py`, `codigo/apendice_d.ts`.

## 1. Orden de exposición

Los apéndices van al final y pueden usar todo el registro. Cada fila remite a la sección que explica el concepto; las secciones se tomaron de `REGISTRO.md`.

Dudas honestas:

- **A (glosario).** Unos 190 términos. El plan pide «todos los términos del registro»: se han recogido los términos técnicos con nombre, no los nombres de Lean ni los ejemplos (`swap`, `Shape`…), que no son vocabulario. Puede faltar alguno; un repaso mecánico contra el registro queda para «Revisa el libro». Las traducciones al inglés son las habituales; tres admiten discusión: «rodeo» (*detour*; también *cut*, *maximal formula*), «inducción sobre derivaciones» (*rule induction*), «guion de tácticas» (*tactic script/block*). Las definiciones de una línea son resúmenes propios, no citas.
- **A.** Las secciones de algunas entradas se han puesto por el registro sin abrir el capítulo: «lema» (20.6), «procedimiento de decisión» (21.5), «alternativa» (8.2), «inyectividad de constructores» (18.7).
- **B.** Las tablas B.1–B.3 siguen las de 4.2, 4.3, 16.7 y 17.7; B.4 reordena las seis filas de 16.7 con otras cabeceras. B.6 («dónde se ensancha») es una síntesis nueva: la fila «programa correcto ↔ habitante de un tipo refinado» y «especificación ↔ tipo» son lecturas del capítulo 24, no afirmaciones hechas allí con esas palabras.
- **C.** La columna «Término» procede de lo que muestran los capítulos 19–22 y de `#print` sobre ejemplos mínimos (comprobado para `decide`, `congr`, `subst`, `contradiction`, `have`, `trivial`). Para `omega` y `grind` solo se da una descripción («certificado aritmético», «por contradicción»). `f.fun_cases` existe (comprobado con `#check @clamp.fun_cases`). La columna de axiomas repite la tabla de 25.8.
- **D.** Equivalencias de sintaxis elegidas con criterio propio; algunas son aproximadas y se dice («`Nat` ↔ `int` (no negativo)», `Array` ↔ `list`). La tabla de D.13 (pyenv, nvm, uv) nombra herramientas que el libro no ha usado salvo en la tabla de 6.1. `reveal_type` no se ha usado antes en el libro.
- **D.11.** El `main` de TypeScript recibe una función `read` para no depender de los tipos de Node (que `tsc` sin `@types/node` no conoce); por eso no es idéntico en forma a los otros dos.
- **E.** Las abreviaturas son del editor y pueden cambiar con la extensión; se dice la fecha del cotejo. «Los subíndices van hasta `\9`»: comprobado en la tabla (`\3`, `\9`). «`λ` y `Σ` no sirven como nombres»: `λ` comprobado por uso; `Σ` de memoria.

## 2. Lean

Lean 4.36.0: `lake build` en `codigo/`, `Build completed successfully (136 jobs)`; `ApendiceC.lean` da un `Try this` (el `show_term`) y un aviso de `sorry`, los dos a propósito.

`revision/comprobar-bloques.py`: B, 5 bloques, 0 sin encontrar; C, 6/0; D, 11/0. E: 1 bloque, no encontrado en ningún archivo (las dos líneas se compilaron aparte; no se guardaron en un `.lean` del proyecto).

## 3. Python y TypeScript

`apendice_d.py`: `mypy --strict` sin errores; `pyright`, 0 errores. `apendice_d.ts`: `tsc --strict --noEmit --target es2022` sin errores. Los 20 bloques `python`/`typescript` del apéndice D aparecen literalmente en esos archivos.

## 4–8

No aplican los elementos de capítulo (motivación, ejercicios, longitud mínima). Formato: un `#` por archivo, secciones `## X.N` (el glosario, por letras), sin HTML, bloques etiquetados. Tablas anchas en B.2 (siete columnas): puede necesitar ajuste al maquetar.

## Desviaciones del plan y avisos

- El apéndice C añade a lo pedido una tabla de elección (C.1) y las tácticas de Mathlib (C.8).
- El apéndice A añade un índice inverso inglés–español.
- El apéndice F es la colección `F-soluciones-NN.md` (01–26); el capítulo 27 no tiene ejercicios.
- **Pendiente para la revisión de conjunto:** (1) la sección 6.6 dice que no se pudo crear el proyecto con Mathlib, y ya no es cierto; (2) la sección 6.7 muestra una tabla corta y remite a este apéndice E, correcto; (3) repaso mecánico del glosario contra el registro; (4) el bloque de E.8 no está en un archivo del proyecto.
