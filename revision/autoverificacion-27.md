# Autoverificación — Capítulo 27 (Cómo seguir)

Archivo de trabajo; no forma parte del libro.

Archivos del capítulo: `27-como-seguir.md`. Sin código, sin ejercicios, sin soluciones (así lo pide el plan).

## 1. Orden de exposición

No introduce conceptos. Remite a: 5.7, 6.2, 6.6, 9, 10.5, 12, 13, 15.8, 16–17, 19, 21.4, 23.7, 24.7, 25.3, 25.8, 26.1–26.8. Comprobado que cada sección citada trata lo que se dice (`lean-toolchain` está en 6.2; la recomendación de `simp only` en 21.4).

Dudas honestas (este capítulo es, casi entero, afirmaciones no verificables con el compilador):

- **Contenido de los libros recomendados**: descrito de memoria. No se han abierto las ediciones actuales para comprobar el índice. Riesgo mayor: *Functional Programming in Lean* (orden y títulos de capítulos), *The Hitchhiker's Guide* (partes y edición 2025), *Mathematics in Lean* (lista de temas finales).
- **Autores**: *Theorem Proving in Lean 4* (Avigad, de Moura, Kong, Ullrich), *The Hitchhiker's Guide* (Baanen, Bentkamp, Blanchette, Hölzl, Limperg), *Type Theory and Formal Proof* (Nederpelt, Geuvers; CUP 2014), tesis de Carneiro (2019): de memoria. *Type Checking in Lean 4* se cita sin autor a propósito.
- **Natural Number Game**: «creado por Kevin Buzzard y otros» (la versión de Lean 4 es de más gente; no se detalla).
- ***Software Foundations* en Lean**: el plan lo pedía. No se ha comprobado que exista una traducción completa y mantenida, y el capítulo lo dice expresamente en lugar de enlazar una. Es la desviación más visible respecto al plan.
- **Zulip**: nombre del canal de principiantes (`new members`) de memoria.
- **URL**: todas devolvieron 200 el 18-12-2026 (petición HTTP; contenido no leído).
- **27.9, actualizar**: descrito, no ejecutado (el texto lo dice). `v4.40.0` es un ejemplo de número de versión, no una versión comprobada. El orden «poner `rev`, poner `lean-toolchain`, `lake update`, `lake exe cache get`» es el habitual; en algunas versiones `lake update` actualiza `lean-toolchain` solo y trae la caché.
- «Lean 3: `begin … end`, comas, `nat.succ`»: correcto de memoria.
- El párrafo sobre asistentes de IA es una opinión prudente, no un dato.

## 2. Lean

No hay código Lean. Un bloque `bash` con tres órdenes de Lake, no ejecutadas como actualización (sí se ejecutaron `lake exe cache get` y `lake build` en el capítulo 26).

## 3. Python y TypeScript

No hay.

## 4. Elementos obligatorios

- Motivación: inventario de lo aprendido y de lo omitido.
- No hay ejemplos trabajados, recuadros ni ejercicios: el capítulo es una guía comentada. Una tabla (los cuatro caminos) y una lista numerada (orden de lectura).

## 5. Analogías y resultados formales

Ninguno nuevo.

## 6. Pasaje más difícil

No aplica. El pasaje más delicado es 27.4 (*Software Foundations*), por lo dicho arriba.

## 7. Markdown

Un `#`; secciones `## 27.N`; sin HTML; un bloque etiquetado (`bash`); URL como código en línea (no como enlaces, igual que en 26.6). Longitud: unas 4.300 palabras.

## 8. `#eval` y `main`

No hay.

## Desviaciones del plan y avisos

- *Software Foundations* «en Lean»: tratado como original en Rocq más aviso sobre traducciones.
- Añadidos no listados en el plan: *Metaprogramming in Lean 4*, la tesis de Carneiro, *Type Checking in Lean 4*, Loogle/LeanSearch, `live.lean-lang.org`, un apartado sobre Lean 3 y sobre asistentes de IA, y la despedida (27.10).
- El capítulo dice «Ya has visto uno: `push_neg`» como ejemplo de obsolescencia; `if_neg` (hallazgo del capítulo 24) no aparece en el texto del libro y por eso no se cita.
- Otros archivos tocados: `REGISTRO.md` (una fila nueva), `README.md`, `revision/PROCEDIMIENTO.md`.

## Para los apéndices

- A (glosario): todos los términos del registro, español–inglés.
- C (tácticas): incluir las de Mathlib del capítulo 26 marcadas como tales, y `push Not` con la nota sobre `push_neg`.
- E (Unicode): añadir `\N`, `\Z`, `\Q`, `\R`, `\|` (divide), `\mapsto`, `\sqrt`, `\cap`, `\cup`, `\in` del capítulo 26.
