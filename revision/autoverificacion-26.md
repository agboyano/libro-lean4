# Autoverificación — Capítulo 26 (Mathlib)

Archivo de trabajo; no forma parte del libro.

Archivos del capítulo: `26-mathlib.md`, `F-soluciones-26.md`, `codigo-mathlib/` (proyecto nuevo: `lakefile.toml`, `lean-toolchain`, `lake-manifest.json`, `LibroMathlib.lean`, `LibroMathlib/Cap26.lean`, `Cap26_Ejercicios.lean`, `Cap26_Soluciones.lean`, `README.md`), `revision/cap26-estados.lean`.

## 1. Orden de exposición

| Elemento | Sección |
| --- | --- |
| qué es Mathlib; versiones | 26.1 |
| proyecto, caché, `import Mathlib`, `ℕ`/`ℝ`, `↦` | 26.2 |
| `Even`, `List.Perm`, `mul_comm` y las clases | 26.3 |
| `ring`, `norm_num`, `linarith` | 26.4 |
| `use`, `by_contra`, `push Not`, `ext` | 26.5 |
| `exact?`, `apply?`, `rw?`; nombres; documentación | 26.6 |
| infinitud de los primos | 26.7 |
| axiomas, `noncomputable`, estilo | 26.8 |

Tomado del registro: 6.4 y 6.6, 7.7 (resta truncada), 7.8 (notación de punto), capítulo 11, 14.7 (`.mp`/`.mpr`), 17 (`∃`), 19–21 (`have`, `constructor`, `omega`, `simp`, `decide`), 23 (`IsEven`), 24 (`Perm`), 25 (axiomas, `funext`, `noncomputable`, `Classical.byContradiction`).

Dudas honestas:

- `Set ℕ`, `∩`, `∈` aparecen en un ejemplo de `ext` y en un ejercicio sin presentación formal: una frase dice qué es `Set α`. El ejemplo se cierra con `simp [and_comm]` sin mostrar el paso intermedio (la meta tras `ext x` se cita en prosa; es la real, capturada).
- `apply?` se define y no se muestra ningún ejemplo suyo (su salida para el caso probado era una sola sugerencia idéntica a la de `exact?`).
- `Nat.Prime` se usa sin desplegar su definición (`Irreducible p`); el texto solo dice «la proposición "`p` es primo"».
- `norm_num` «es `simp` con extensiones»: descripción habitual, no comprobada en el código de la táctica. Lo mismo para la descripción de cómo trabaja `linarith` (negar la meta y buscar combinación lineal): coherente con el mensaje de error real.
- «`use` … después intenta cerrarla con `rfl`»: comprobado por comportamiento (`use 3, 7` cierra la conjunción; `use 2` sobre reales no).
- Cifras: «cientos de miles de teoremas», «cientos de personas», «varios cientos de clases», «horas» para compilar Mathlib: órdenes de magnitud de memoria, sin fuente. «7,3 GB», «9117 archivos», «unos veinte segundos»: medidos aquí.
- URL de la documentación y de Loogle: de memoria, no visitadas.
- «En Mathlib un real es una clase de equivalencia de sucesiones de Cauchy»: conocimiento general (`Real.ofCauchy` aparece en la salida de `#eval (2 : ℝ) + 2`, que no se muestra en el texto).
- 26.7: «`by_cases` o `Nat.lt_or_ge` darían el mismo argumento sin axiomas propios»: `Nat.lt_or_ge` existe (comprobado); no se ha escrito esa versión ni mirado su lista de axiomas (los lemas de Mathlib usados probablemente traen los tres igualmente; el texto lo deja abierto con «los de los lemas de Mathlib son otra cuestión»).
- 26.8: la prueba de $\sqrt2^{\sqrt2}$ con `by_cases` no se ha escrito; se propone como ejercicio posterior.
- La tabla de convenciones de nombres simplifica (la regla real de `_of_` y el orden de hipótesis tiene más casos).

## 2. Lean

Ejecutado con Lean 4.36.0 y Mathlib `v4.36.0` (caché oficial):

- `cd codigo-mathlib && lake build`: `Build completed successfully (18258 jobs)`. Avisos: el de «module system» en cada archivo y los `sorry` de `Cap26_Ejercicios.lean`.
- Mensajes de error (3 en el capítulo, más el aviso de `push_neg` y el fallo de `exact?`): de bloques aislados en `codigo-mathlib/Pruebas.lean` (`import Mathlib`, línea en blanco, bloque), con la ruta recortada. El de `ring` sobre `ℕ` omite las líneas previas de sugerencia (`Try this: ring_nf …`); el texto lo dice.
- Estados y sugerencias (`Try this`): de `revision/cap26-estados.lean`, que lleva su salida real copiada como comentario al final.
- `revision/comprobar-bloques.py`: capítulo, 61 bloques, 0 sin encontrar (con `Cap26.lean`, `Cap26_Ejercicios.lean` y `cap26-estados.lean`); soluciones, 14 bloques, 1 no encontrado (la lista de las cuatro respuestas de `exact?`, que en el `.lean` está con otra sangría; las respuestas son reales).
- `codigo/` no se ha tocado; su `lake build` sigue en 130 trabajos.

## 3. Python y TypeScript

No hay.

## 4. Elementos obligatorios

- Motivación: no empezar de cero; «Mathlib es Lean, cambia la escala».
- Ejemplos trabajados: `ring` en `ℤ` frente a `ℕ`; `linarith` fallando con cuadrados; `mul_le_half_sq`; `not_forall_exists` rehecho; `infinite_primes` frase a frase.
- Recuadros: Definición (`ring`, `norm_num`, `linarith`, `use`, `by_contra`/`push Not`, `ext`, `exact?`/`apply?`/`rw?`), Advertencia (versiones; `push_neg`), Intuición (saltar los corchetes), Teorema (Euclides).
- Ejercicios: siete, ★ a ★★★.

## 5. Analogías y resultados formales

Formal: todo lo compilado. Analogías marcadas como tales: «`linarith` es el `omega` de los reales»; «la persona aporta la idea, la táctica las cuentas».

## 6. Pasaje más difícil

26.7, los cuatro `have` con `(n.factorial + 1).minFac` repetido. Se acompaña de la demostración en prosa, la tabla frase → lema y la lectura párrafo a párrafo; el ejercicio 26.7 la reescribe con una variable `p`.

## 7. Markdown

Un `#`; secciones `## 26.N`; sin HTML; bloques etiquetados (`lean`, `text`, `bash`); cuatro tablas; un bloque `text` dentro de un recuadro de advertencia. Longitud: unas 5.300 palabras sin bloques.

## 8. `#eval` y `main`

Tres `#eval` (`(7 : ℚ) / 21`, `Nat.factorial 5`, `Nat.minFac 91`). Sin `main`.

## Desviaciones del plan y avisos para capítulos posteriores

- `push_neg` (plan) → `push Not`: el nombre del plan está obsoleto en Mathlib v4.36.0. El capítulo enseña el nuevo y muestra el aviso real del antiguo.
- El plan dice «el proyecto creado en el capítulo 6»: aquel no se llegó a crear; el capítulo crea `codigo-mathlib/` con `lake init`, y lo cuenta.
- Ejemplo de principio a fin: infinitud de los primos (compila limpiamente); la irracionalidad de $\sqrt2$ solo se cita (`irrational_sqrt_two`).
- Añadido 26.3 («lo que ya conoces, con otro nombre») y 26.8 («leer Mathlib»), para cumplir los avisos de los capítulos 23, 24 y 25.
- `codigo-mathlib/lakefile.toml`: quitada la línea `weak.linter.mathlibStandardSet = true` de la plantilla (difiere, por tanto, del que muestra 6.6).
- **Pendiente fuera de este capítulo:** la sección 6.6 afirma que la creación del proyecto con Mathlib no se pudo ejecutar. Ahora sí se ha ejecutado; convendría revisarla (añadir que la plantilla trae la caché sola, el tamaño real, etc.). No se ha tocado.
- Otros archivos tocados: `REGISTRO.md` (3 filas planificadas → 8 `escrito`), `README.md`, `revision/PROCEDIMIENTO.md`.

## Para el capítulo 27

- Sin código ni ejercicios. Puede remitir a 26.6 (buscar lemas) y 26.1 (versiones) al hablar de cómo actualizar.
- Cabos que el libro ha dejado abiertos y que 27 puede recoger como «por dónde seguir»: cocientes (`Quotient`, 25.3), `Set` y estructuras algebraicas (26.3, 26.5), el sistema de módulos (aviso de 26.2), metaprogramación de tácticas (26.1), $\sqrt2^{\sqrt2}$ (26.8), verificación del analizador (24.7).
