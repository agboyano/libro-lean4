Archivo de trabajo; no forma parte del libro.

# Revisión del capítulo 18 (`18-igualdad.md`, `F-soluciones-18.md`)

Revisión independiente contra `REGISTRO.md` y contra Lean v4.36.0. `codigo/Cap18.lean` y `codigo/Cap18_Soluciones.lean` compilan sin errores y `Cap18_Ejercicios.lean` solo da avisos de `sorry`. Todas las salidas de `#check`, `#print`, `#reduce` y `#eval` impresas en el capítulo coinciden con las reales, incluida la de `@MyEq.refl` con `Sort u_1`. Los números de línea son de `18-igualdad.md` salvo que se indique otro archivo.

Balance: ninguna incidencia grave, 2 medias y 7 leves.

## Regla de exposición

No hay violaciones graves ni medias. La prosa y los nombres poco comunes se han cotejado con el registro: todo lo que se usa está explicado antes, en este capítulo o en uno anterior.

Las menciones adelantadas están señaladas como tales en el texto y son aceptables:

- `h.symm` en la línea 470, con el aviso «es de la sección siguiente» en la 479.
- `@[reducible]` en la línea 706 («puedes pasarla por alto»).
- `eq_of_beq`, `LawfulBEq` y la decidibilidad en la línea 844, remitidas al capítulo 21.
- `HEq`, `funext` y `propext` en las líneas 965–985, remitidas al capítulo 25.
- El principio general de inducción (capítulo 22) y `calc` con tácticas (capítulo 20).
- `x✝` en las soluciones, explicado en el sitio y ya visto en 8 y 9.

Dos observaciones leves:

**E1. Línea 412 (leve; comprobado contra el registro y el capítulo 10).**
«La escritura `(motive := …)` es nueva: da un argumento *por su nombre*, sea implícito o explícito».
No es nueva. La sección 10.1 ya la presentó (`identity (α := String) "hola"`, línea 107 de `10-polimorfismo.md`, y el recuadro de la 111: «La forma `f (α := T)` da un solo argumento implícito, por su nombre»). La fila 10.1 del registro la recoge. Lo único nuevo es que sirve también para argumentos explícitos, cosa que Lean confirma (`f (y := 1) 2` se acepta).
Corrección propuesta: «La escritura `(motive := …)` es la de la sección 10.1, que da un argumento por su nombre. Allí la usamos con un argumento implícito; sirve igual con los explícitos, y con cualquier función».

**E2. Línea 442 (leve; comprobado con búsqueda en los capítulos 1–17).**
«el elaborador la traduce a la función de eliminación de `Eq`».
«Función de eliminación» no se ha definido: no aparece en los capítulos 1–17 ni en el registro, y el recursor es de la sección 22.2. El lector conoce la «regla de eliminación» y las funciones `Exists.elim` y `False.elim`, de modo que se entiende, pero la frase nombra un objeto que no se le ha presentado.
Corrección propuesta: «el elaborador la traduce a una sustitución como la de `Eq.subst`», o añadir «(la función que Lean genera para cada tipo inductivo; capítulo 22)».

## Afirmaciones técnicas dudosas

**T1. Línea 481 (media; comprobado con Lean).**
«ese constructor no guarda ninguna información oculta: su único argumento, `a`, ya figura en el tipo `a = a` que construye. Es el caso de la "regla algo más amplia" que la sección 17.6 dejó en un paréntesis.»
`a` no es un argumento guardado por el constructor, sino un parámetro del tipo, como dice el propio capítulo en las líneas 112 y 122. Lean lo confirma: `Eq.refl` tiene `numParams = 2` y `numFields = 0`, y en el `MyEq` del capítulo `refl : MyEq a a` no lleva ningún argumento. `Eq` cumple, por tanto, la regla básica de 17.6 (un constructor, ningún dato guardado), sin la regla ampliada. Así lo dice además la tabla de 17.6, que pone «no» en «¿Guarda algún dato?» para `a = b`. La regla ampliada se refiere a campos que aparecen en los índices, por ejemplo `inductive E2 {α : Type} : α → α → Prop | refl (a : α) : E2 a a`, que Lean deja eliminar hacia `Type` (comprobado). Con el criterio de la línea 481, `Wrap.mk` y `And.intro` tampoco cumplirían la regla básica, porque sus parámetros `A` y `B` no son pruebas.
Corrección propuesta: «`Eq` tiene un solo constructor, y ese constructor no guarda nada: `a` es un parámetro del tipo, fijado por el enunciado, y no un campo (en `MyEq`, `refl` no tiene ningún argumento). Cumple las dos condiciones de la sección 17.6.» Suprimir la remisión a la regla ampliada, o reservarla para una nota sobre la variante en que `a` es índice.

**T2. `F-soluciones-18.md`, línea 156 (media; comprobado con Lean).**
«(La biblioteca ya tiene este teorema, con el nombre `true_ne_false`; por eso el del ejercicio se llama de otro modo.)»
El `true_ne_false` de la biblioteca es otro teorema: `#check true_ne_false` responde `true_ne_false : ¬True = False`, sobre las proposiciones `True` y `False`, no sobre los booleanos. `Bool.true_ne_false` no existe en v4.36.0; lo que hay es `Bool.false_ne_true : false ≠ true`. El choque de nombres es real; la razón dada no.
Corrección propuesta: «(El nombre `true_ne_false` ya está ocupado en la biblioteca por otro teorema, `¬True = False`, sobre proposiciones; por eso el del ejercicio se llama de otro modo. Para booleanos la biblioteca tiene `Bool.false_ne_true`.)»

**T3. Líneas 423 y 442 (leve; comprobado con Lean).**
«Lean parte del tipo que se espera: busca en él las apariciones de `b`, las cambia por `a`, y comprueba que lo que resulta es el tipo de `e`. Si en el tipo esperado no aparece `b`, prueba con la igualdad al revés».
El procedimiento real tiene un tercer intento, que reescribe el tipo de `e`. Este ejemplo se acepta y, según la descripción, debería fallar:
`example (a b : Nat) (h : a = b) (hb : b + a = 5) : a + a = 5 := h ▸ hb`
El tipo esperado no menciona `b`; al revés, cambiar `a` por `b` da `b + b = 5`, que no es el tipo de `hb`. El recuadro de la línea 442, que habla del tipo de `e`, sí cubre el caso.
Corrección propuesta: añadir «y, si tampoco así encaja, prueba a reescribir el tipo de `e`», o decir que la descripción es una simplificación.

**T4. Líneas 183 y 247 (leve; comprobado con Lean).**
«El kernel conoce una lista corta y fija de pasos de cálculo» y «un ι por cada `succ` que la suma desmonta».
Para literales de `Nat` el kernel no desmonta sucesores: tiene aritmética binaria incorporada. `example : 100000 + 100000 = 200000 := rfl` se acepta al instante. La lista omite también la reducción de proyecciones (la solución 18.1 la llama ι) y las reglas de los cocientes. Como simplificación es razonable, pero «fija» y «un ι por cada `succ`» afirman más de lo que hay.
Corrección propuesta: en la línea 247, «y, en principio, un ι por cada `succ` (con números concretos el kernel usa un atajo: suma en binario)»; en la 183, «una lista corta de pasos; estos son los principales».

**T5. Líneas 737 y 985 (leve; comprobado con Lean).**
«los teoremas con nombre de este capítulo, de `eq_symm` a `add_comm`, se sostienen […] sin ninguno de los dos».
Es cierto tal como está escrito: `#print axioms` no da ningún axioma para `zero_add`, `add_comm`, `zero_ne_one`, `succ_inj` ni `subst_by_match`, ni para los teoremas de las soluciones. Pero el `example : 2 ≠ 3 := fun h => nomatch h` de la línea 737, puesto como teorema con nombre, depende de `propext` (`'t23' depends on axioms: [propext]`). `true ≠ false`, `cons_ne_nil` y `parity_ne`, también con `nomatch`, no dependen de nada. La frase se salva por el «con nombre»; un lector que pruebe `#print axioms` sobre el ejemplo de `2 ≠ 3` se llevará una sorpresa.
Corrección propuesta: dejar la frase y añadir una nota al capítulo 25 («el `nomatch` sobre literales de `Nat` usa `propext` por dentro»), o demostrar `2 ≠ 3` en el texto con `AtZero` y `succ_inj`, como se hace con `Coupon`.

Referencias cruzadas comprobadas abriendo el capítulo citado, todas correctas: 4.6, 7.4, 7.5, 9.1, 9.4 (`bits`, idéntica), 9.6, 11.4, 14.5 (`theorem bad`), 14.6, 14.9, 15.4 («instrumento de medida»), 15.6, 15.7, 16.1, 16.4, 16.5 («una función que mire a su argumento», `next_three`), 17.5, 17.6 (tabla y paréntesis), la solución del ejercicio 17.2 (η de estructuras) y los ejercicios 16.6, 16.8 y 16.9. La única discrepancia de contenido es la de T1.

## Código sospechoso

No hay código que no compile ni salidas erróneas. Comprobado además con Lean:

- Los mensajes de error de `Eq.subst` sin `motive` (línea 385), de `zero_add n ▸ v` (línea 668) y de `fun _ => rfl` para `n == n` (soluciones) se reproducen literalmente.
- Las tres igualdades del ejercicio 18.1 que «no salen» no salen, y las siete restantes sí.
- El primer paso del `calc` de `add_comm` puede omitirse (línea 913).
- `v = zero_add n ▸ w` se acepta (línea 965).
- `calc` admite `≤`, `↔` y la mezcla de `=` con `≤` (línea 939).
- `[0.0 / 0.0].contains (0.0 / 0.0 : Float)` da `false`.

Dos observaciones leves:

**C1. Línea 866 (leve; comprobado con Lean).**
«Los pasos deben ir alineados.»
En el ejemplo que precede, el primer paso (`calc a = b := h1`) no está alineado con los demás, y es correcto. Lo que Lean exige es que los pasos que empiezan por `_` estén en la misma columna: al desplazar uno de ellos, a la derecha o a la izquierda, da error.
Corrección propuesta: «Los pasos que empiezan por `_` deben ir alineados entre sí; el primero puede ir en la línea de `calc` o en la siguiente».

**C2. Línea 1105, ejercicio 18.7.3 (leve; enunciado ambiguo).**
«Define una instancia de `BEq` para `Parity` que sea reflexiva y simétrica, pero que declare "iguales" dos valores distintos, y demuestra las dos cosas en `parity_beq` y `parity_ne`.»
«Las dos cosas» parece referirse a «reflexiva y simétrica», pero `parity_beq` y `parity_ne` demuestran que `even == alsoEven` da `true` y que `even ≠ alsoEven`. La reflexividad y la simetría no se demuestran ni en la plantilla ni en la solución.
Corrección propuesta: «…y demuestra que lo hace: `parity_beq` dice que `==` los da por iguales y `parity_ne` que no lo son».

## Otros

- Línea 734: «valores concretos construidos con constructores distintos», y el primer ejemplo es `2 ≠ 3`, donde los dos lados empiezan por `succ`; la diferencia aparece dos constructores más adentro. La línea 742 («desmontando constructores») lo arregla; bastaría decir «que difieren en algún constructor».
- Línea 844: «Esta es la mitad "de `Bool` a `Prop`" de un mecanismo que usas […] cada vez que escribes `if n < m then …`». El `if` va en el sentido contrario, de `Prop` a `Bool`. La frase es defendible, pero pide una relectura; convendría decir expresamente que el `if` usa la otra mitad.
- No he encontrado erratas.
