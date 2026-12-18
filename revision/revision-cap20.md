Archivo de trabajo; no forma parte del libro.

# Revisión independiente del capítulo 20 (Reescritura y cálculo)

Archivos revisados: `20-reescritura-y-calculo.md`, `F-soluciones-20.md`, `codigo/Cap20.lean`, `codigo/Cap20_Ejercicios.lean`, `codigo/Cap20_Soluciones.lean`, contra `REGISTRO.md` y los capítulos 15, 18 y 19 para las referencias cruzadas. Toolchain: `leanprover/lean4:v4.36.0`.

Qué se ha ejecutado:

- `lake lean Cap20.lean`: todas las salidas de `#check`, `#print`, `#print axioms` y `exact?` coinciden con las del texto.
- Los siete bloques de error del capítulo (20.2, 20.3, 20.4, 20.5) y los tres de la solución 20.4, en un archivo temporal: los mensajes, líneas y columnas coinciden con los impresos.
- `revision/cap20-estados.lean`: todos los estados de prueba del capítulo y de las soluciones coinciden.
- Pruebas propias para las afirmaciones que se citan abajo como «comprobado con Lean». El archivo temporal `codigo/RevTmp20.lean` se ha borrado.

Resumen: ningún hallazgo grave. Dos hallazgos de severidad media (el criterio del `rfl` final de `rw`, y una errata de recuento en 20.7); el resto, leves.

## Regla de exposición

No hay violaciones graves ni medias. Todo lo que el capítulo usa en prosa está en el registro con sección anterior o se explica en el propio capítulo antes de usarse. Dos leves:

**E1. Línea 158 (y antes, líneas 35 y 44) — leve — comprobado en el registro y con `grep` en los capítulos 7–19.**
Cita: «Recuerda que `n + m + k` significa `(n + m) + k`: la suma asocia por la izquierda.»
Problema: «Recuerda» remite a algo ya dicho, y no lo está. El registro solo recoge la asociatividad de `→`, de la aplicación (7.3), de `::` (10), de `∧` (14.3) y la del mini-lenguaje del capítulo 13 (13.5); en ningún sitio se dice que el `+` de Lean asocia por la izquierda. Además, la motivación ya depende de ello dos párrafos antes de explicarlo (línea 35, «los dos últimos sumandos de `a + b + c`»; línea 44, «`n + m + k = n + (m + k)`»).
Corrección: quitar «Recuerda que» y adelantar la frase a la motivación, junto a la primera mención de `Nat.add_assoc` (línea 44): «`a + b + c` significa `(a + b) + c`: en Lean la suma asocia por la izquierda».

**E2. `F-soluciones-20.md`, línea 291 (y `Cap20_Soluciones.lean`, línea 151) — leve — comprobado en el capítulo.**
Cita: `unfold square double`
Problema: la sección 20.5 solo presenta `unfold f` con un nombre y `unfold f at h`. La forma con varios nombres no se ha explicado.
Corrección: o dos líneas (`unfold square` / `unfold double`), o una frase en la solución («`unfold` admite varios nombres seguidos»), o añadirlo a 20.5.

Menciones revisadas que **no** son violaciones:

- `subst` (línea 338, remite a 20.5), `simp` (línea 338, remite al cap. 21), `induction` (línea 538, cap. 22), la definición de `≤` (línea 375, cap. 23), `exact?` (línea 704, en «Para profundizar», remite al cap. 26), el contenido de `propext` (línea 817, cap. 25): todas son menciones hacia delante marcadas como tales.
- `id` aparece en la salida de `#print` (línea 207) y se explica en la línea 229, dentro del mismo comentario de la salida. No estaba en el registro antes; la explicación en el sitio basta.
- `Nat.add_assoc` (línea 151, «Dos que ya conoces»): `add_assoc` era un ejercicio del capítulo 18 (fila «no darlos por sabidos»), pero la motivación (línea 44) lo presenta antes, así que el «ya conoces» se sostiene dentro del capítulo.
- `Nat.two_mul` se usa en la línea 507 y su fila es de 20.6, pero la línea 510 da su enunciado en el sitio.
- `Nat.zero_add` (línea 322): registro, 18.6. `≥` (línea 408): 7.4. `Trans`, «instancia», «clase»: capítulo 11, y `Trans` va marcada «solo nombrada». Resta truncada (`5 - a`, línea 420): 7.7. `motive`: 18.4. Paso δ: 18.3. «Unificar»: 19.2 y 19.6. `have`/`show` de términos: 14.10. Los tres axiomas: 15.8 (comprobado: la sección lo dice literalmente). `propext` nombrado: 18.8 (comprobado).

## Afirmaciones técnicas dudosas

**T1. Línea 307, frente a las líneas 194, 614–616 y 914, y `F-soluciones-20.md` líneas 284, 322 y 380 — media — comprobado con Lean.**
Cita (307): «el `rfl` que `rw` intenta al terminar es una versión barata: comprueba que los dos lados son la misma expresión casi sin calcular».
Citas en sentido contrario: línea 194, «deja `0 + 1 + 1 = 2`, que `rfl` cierra calculando»; líneas 614–616, `rw [h]` cierra solo `3 + 1 = 4`; línea 914, «`2 * 2` y `4` son el mismo número, y `rfl` lo ve»; solución 20.8 (línea 380), «`n + 2` y `n + 1 + 1` son el mismo número y el `rfl` de `rw` lo acepta».
Problema: el texto no da al lector ningún criterio para saber cuándo el `rfl` de `rw` cierra y cuándo no. Con lo que dice la línea 307, lo esperable es que `0 + 1 + 1 = 2` o `(n + 1) * (n + 2) = (n + 1) * (n + 1 + 1)` queden abiertas igual que `b + 0 = b`; y sin embargo el capítulo y las soluciones se apoyan cinco veces en que se cierran. Comprobado con `with_reducible rfl` (que es lo que `rw` intenta): cierra `0 + 1 + 1 = 2`, `2 * 2 * n = 4 * n` y `(n + 1) * (n + 2) = (n + 1) * (n + 1 + 1)`; falla en `b + 0 = b` con `The left-hand side b + 0 is not definitionally equal to the right-hand side b`.
Corrección: completar la línea 307 con la distinción observable, sin entrar en el mecanismo. Por ejemplo: «Sí hace cuentas entre números escritos con cifras: `3 + 1` y `4`, `2 * 2` y `4`, e incluso `n + 2` y `n + 1 + 1`. Lo que no hace es desplegar definiciones, y `b + 0 = b` necesita desplegar la de la suma. (Comportamiento observado en v4.36.0.)» Y en la línea 194 cambiar «que `rfl` cierra calculando» por una remisión a esa frase, o al menos por «que el `rfl` final cierra: son números concretos».

**T2. Línea 338 — leve — comprobado abriendo `18-igualdad.md`.**
Cita: «Es el problema de la sección 18.4 visto desde la táctica.»
Problema: la referencia no encuentra su destino. En 18.4 hay dos cosas: «El `motive` no siempre se deduce» (un problema distinto: hay varios `motive` posibles y Lean elige mal; el mensaje es `Application type mismatch`) y «Cambiar el tipo de un dato» (`Vec.cast`, presentado como solución y no como problema). Que `Vec α (0 + n)` y `Vec α n` son tipos distintos y que un dato no cambia de tipo solo está en 16.5, en 18.6 («La deuda del vector») y en 18.8 («Igualdad entre tipos distintos»).
Corrección: «Es la situación de `Vec.cast` (sección 18.4) y de la deuda del vector (sección 18.6): para cambiar el índice hay que convertir también el dato, y `rw` no lo hace.»

**T3. Línea 53 — leve — comprobado con Lean (es el `#print two_steps` del propio capítulo).**
Cita: «produce un término, que es justo el `congrArg` que habrías escrito a mano.»
Problema: no es «justo» ese. El escrito a mano es `congrArg (fun x => x * x + 1) h`, una igualdad entre números. El que genera `rw` es `Eq.mpr (id (congrArg (fun _a => _a * _a + 1 = b * b + 1) h)) (Eq.refl …)`: el `congrArg` va sobre la meta entera, da una igualdad entre proposiciones y necesita `Eq.mpr`, como explica bien la propia sección 20.1.
Corrección: «produce un término, hecho con el mismo `congrArg` que habrías usado a mano».

**T4. Línea 648 — leve — comprobado contra los `#check` del capítulo.**
Cita: «cuando el enunciado tiene hipótesis, el nombre dice la conclusión, luego `of`, y luego las hipótesis.»
Problema: dicho así es más fuerte de lo cierto, y lo desmienten lemas que el propio capítulo acaba de usar: `Nat.add_le_add_right`, `Nat.add_le_add_left` y `Nat.le_trans` tienen hipótesis y no llevan `of`. La salvedad general de la línea 681 («tienen excepciones») no avisa de que estas no son rarezas, sino lo habitual.
Corrección: «cuando el nombre menciona las hipótesis, van al final, tras `of`: `Nat.le_of_lt`. Muchos lemas no las mencionan (`Nat.add_le_add_right`).»

**T5. `F-soluciones-20.md`, línea 115 — leve — comprobado con Lean.**
Cita: «`rw [Nat.mul_comm]` a secas reescribiría `a * c` como `c * a`, y un segundo `rw [Nat.mul_comm]` encontraría ese `c * a` y lo devolvería a su sitio.»
Problema: el segundo `rw` no deja la meta como estaba. Tras el primero la meta es `c * a + a * b = c * a + b * a`; el segundo fija el hueco en `c * a` y reescribe sus dos apariciones, también la del lado derecho. Queda `a * c + a * b = a * c + b * a`, que no es la meta de partida (`a * c + a * b = c * a + b * a`). Es precisamente la regla «todas las apariciones de esa expresión» de la sección 20.1.
Corrección: «…encontraría ese `c * a`, que ahora está en los dos lados, y cambiaría los dos: la meta quedaría `a * c + a * b = a * c + b * a`, tan lejos como antes.»

**T6. Línea 512 — leve — comprobado con Lean.**
Cita: «No genera ningún paso de prueba».
Problema: casi cierto. El `#print` del ejemplo de la línea 505 es `fun n => id (Eq.mpr …)`: `show` deja un `id` alrededor, la misma «marca interna» de la línea 229 (y `unfold double` deja el mismo término). Un lector que imprima el teorema, como el libro le ha enseñado a hacer, lo verá.
Corrección: añadir «(en el término solo deja una marca `id`, como la de la sección 20.1)», o suavizar a «no añade ningún razonamiento a la prueba».

Comprobado y **correcto**, por si ahorra trabajo: la afirmación de que `propext` llega a `square_add` solo por `Nat.add_mul` (los otros cuatro lemas, `Nat.mul_add`, `Nat.mul_comm`, `Nat.two_mul`, `Nat.add_assoc`, no dependen de ningún axioma); la de la solución 20.8 de que no viene «de la recursión ni de `rw`» (`rw [sumTo]` solo no introduce axiomas); que `congr` sin número cierra el ejemplo de la línea 623 usando `h`; que `calc` no compone `≤` con `≥` (`failed to synthesize Trans instance`); que `subst` funciona donde `rw` da `motive is not type correct` cuando la igualdad es entre variables.

## Código sospechoso

Todo el código del capítulo y de las soluciones compila como está impreso, los estados y mensajes son los reales, y el texto coincide con `Cap20.lean`, `Cap20_Ejercicios.lean` y `Cap20_Soluciones.lean`. Ninguna prueba se llama constructiva sin haberlo mirado: el capítulo consulta los axiomas. Tres leves:

**C1. `F-soluciones-20.md`, línea 231 — leve — comprobado con Lean.**
Cita: «También valdría empezar con `a < b := h1`; la cadena probaría entonces `a < c + 1`, que no es la meta, y Lean lo rechazaría.»
Problema: la frase se contradice («valdría» y «lo rechazaría»). Lo que ocurre es que no vale; el mensaje real es:

```text
error: 'calc' expression has type
  a < c + 1
but is expected to have type
  a ≤ c + 1
```

Corrección: «No vale empezar con `a < b := h1`: la cadena probaría `a < c + 1`, que no es la meta, y Lean la rechaza (`'calc' expression has type a < c + 1 but is expected to have type a ≤ c + 1`).»

**C2. Sección 20.5 (líneas 546–559) y ejercicio 20.8 — leve — comprobado con Lean.**
Cita (559): «`unfold double` da el paso δ en todas las apariciones de `double`.»
Problema: el capítulo solo muestra `unfold` con una función no recursiva y no avisa de qué pasa con una recursiva, y el ejercicio 20.8 pone una delante (`sumTo`). Quien pruebe `unfold sumTo` en vez de `rw [sumTo]` se encuentra con que también se despliega el `sumTo n` recién aparecido y queda un `match` en la meta:

```text
⊢ sumTo n + (n + 1) =
    (match n with
      | 0 => 0
      | n.succ => sumTo n + (n + 1)) +
      (n + 1)
```

(meta de partida: `sumTo (n + 1) = sumTo n + (n + 1)`). La línea 576 recomienda `rw [f]` para las funciones definidas por casos, pero como comodidad, no como aviso.
Corrección: una frase al final del apartado de `unfold`: «Con una función recursiva, `unfold` despliega todas sus apariciones, también las que tienen una variable como argumento, y deja un `match` en la meta; ahí conviene `rw [f]`.»

**C3. Líneas 265–270 — leve — comprobado con Lean.**
Cita: el mensaje del segundo error de 20.2 (`Did not find an occurrence of the pattern b + c`).
Problema: está recortado sin decirlo. El mensaje real termina con el estado (`a b c : Nat` / `⊢ a + b + c = a + c + b`), como figura en `Cap20.lean` (líneas 110–111) y como sí se imprime en el primer error de la sección (líneas 250–253). En el error de `motive` el recorte se avisa (línea 338); aquí no.
Corrección: añadir las tres líneas que faltan al bloque.

## Otros

- **Línea 739 — media (errata visible).** «Cinco pasos y cuatro lemas: `Nat.mul_add`, `Nat.add_mul`, `Nat.add_assoc`, `Nat.mul_comm` y `Nat.two_mul`.» La lista tiene cinco. Corrección: «Cinco pasos y cinco lemas».
- **Línea 791 — leve.** «cada justificación es un `rw` de uno o dos lemas». En `square_add` cada paso usa un solo lema, aplicado una, dos o tres veces (`Nat.add_assoc` tres). Corrección: «un `rw` con un solo lema, repetido a lo sumo tres veces».
- **`F-soluciones-20.md`, línea 151 — leve.** «Dos arreglos mínimos: usar `h` al revés para cambiar la `c`, y conmutar después.» Se anuncian dos arreglos y se da uno, con dos pasos. Corrección: «El arreglo mínimo tiene dos pasos: …».
- **Línea 19 — leve.** Los prerrequisitos citan `Nat.le_refl`, que el capítulo no usa en ningún sitio (sí `Nat.le_succ` y `Nat.le_trans`). Se puede quitar.
- **Para información (no es un defecto).** Las soluciones de 20.6 y del tercer apartado de 20.7 también dependen de `propext` (comprobado: `Nat.mul_assoc`, `Nat.mul_left_comm`, `List.length_append`, `List.reverse_append` y `List.reverse_reverse` lo traen). Encaja con la lección de 20.7; si se quiere, una línea en la solución 20.7 lo aprovecharía como segundo ejemplo de «axiomas heredados».
