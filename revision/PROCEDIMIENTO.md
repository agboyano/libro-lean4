# Procedimiento para escribir un capítulo

Archivo de trabajo; no forma parte del libro. Lo sigue quien escriba cada capítulo (Fase 2 del encargo).

## Antes de escribir, lee

1. `revision/ENCARGO.txt`: el encargo completo. Manda sobre todo lo demás.
2. `PLAN.md`: índice detallado, decisiones fijadas (F1–F13), tensiones de orden (C1–C15), decisiones confirmadas (D1–D9) y hallazgos (sección 6).
3. `REGISTRO.md`: lo que el lector ya sabe. Solo cuentan las filas `escrito`. Excepción: si tu capítulo depende de un capítulo que se está escribiendo a la vez (se te dirá), puedes apoyarte en lo que PLAN.md dice que contendrá.
4. `01-tipos-habitados.md`, `F-soluciones-01.md` y `codigo/cap01*`: modelo de tono, estructura, formato y nivel de detalle. Imítalo.
5. Los capítulos anteriores de los que dependa el tuyo (ver el grafo de PLAN.md), y sus archivos de código.

## Qué se entrega

- `NN-nombre.md` (nombre exacto en PLAN.md) y `F-soluciones-NN.md`.
- Código en `codigo/`: `CapNN.lean`, `CapNN_Ejercicios.lean`, `CapNN_Soluciones.lean`, y `capNN.py`/`capNN.ts` (más `_ejercicios` y `_soluciones`) cuando haya Python o TypeScript. Añade los módulos Lean nuevos a `roots` en `codigo/lakefile.toml`.
- `REGISTRO.md`: sustituye las filas planificadas de TU capítulo por las definitivas, con estado `escrito` y la sección real. Usa ediciones puntuales (no reescribas el archivo): puede haber otra persona editando otras filas a la vez. Si adelantas o retrasas un concepto respecto al plan, refléjalo.
- `revision/autoverificacion-NN.md`: los 8 puntos de <criterios_de_calidad> con evidencia, más una sección «Desviaciones del plan y avisos para capítulos posteriores».
- No toques otros capítulos ni PLAN.md. Si encuentras un problema en ellos, anótalo en la autoverificación.

## Reglas que más se incumplen

- Orden de exposición: nada se usa antes de explicarse. Si choca con la fluidez, gana el orden; normalmente se arregla cambiando el ejemplo.
- Identificadores en inglés; comentarios y prosa en español. Término inglés entre paréntesis la primera vez.
- Secciones numeradas `## N.1 …`. Solo `#` para el título. Sin HTML. Todo bloque de código con etiqueta (`lean`, `python`, `typescript`, `bash`, `text`).
- Cajas: `> **Definición (…).** …`, etc. Distingue analogía de resultado formal.
- 5–10 ejercicios graduados (★ a ★★★). 4.000–8.000 palabras (sin contar código).
- Parte I sin Lean (salvo la «Vista previa» del capítulo 4). Partes II y III sin tácticas.
- Ningún nombre de biblioteca sin comprobar con `#check`. Ningún mensaje de error ni salida de `#eval`/`#check` que no venga de una ejecución real.
- No digas que una prueba es constructiva sin mirar `#print axioms`.

## Verificación (obligatoria, con ejecución real)

```bash
export PATH=$HOME/.elan/bin:$PATH        # elan 4.5.0; toolchain leanprover/lean4:v4.36.0 ya instalada
cd codigo && lake build                   # compila todos los capítulos; `sorry` solo da avisos
lean CapNN.lean                           # o un archivo suelto, para ver la salida de #eval/#check
mypy --strict capNN.py && pyright capNN.py        # mypy 2.3.1, pyright 1.1.414, Python 3.13
tsc --strict --noEmit --target es2022 capNN.ts    # TypeScript 6.0.2
```

- Los archivos `.ts` empiezan con `export {};` (ver `cap01.ts`).
- Los bloques que fallan a propósito van comentados en el archivo, precedidos de `ERROR ESPERADO` y del mensaje real.
- Comprueba con un script que cada bloque de código del `.md` aparece literalmente en su archivo de código (descomentado o comentado).
- Red: github.com es accesible; `release.lean-lang.org` no lo es (no intentes instalar otra toolchain). Usa el directorio temporal `/tmp/claude-0/s/492287123717/scratchpad` para pruebas, no la carpeta del libro.

## Informe final

Breve: archivos creados, qué se ejecutó y con qué resultado, desviaciones del plan, y cualquier cosa que el capítulo siguiente deba saber.

## Convenciones surgidas al escribir (acumulativas)

- Desde el capítulo 7 el lector ejecuta archivos del proyecto con `lake lean Archivo.lean` (no `lean Archivo.lean`, que falla si el archivo importa módulos del proyecto).
- `#eval` sobre una definición que contiene `sorry` da error, no aviso. En las plantillas de ejercicios, los `#eval` de comprobación van comentados, para que `lake build` no falle.
- Cada capítulo deja en su autoverificación una sección «Para los capítulos siguientes»: léela en las autoverificaciones de los capítulos de los que dependas.
- Hallazgos de v4.36.0 (cap. 7): `String.get` está obsoleto; `String.reverse`, `String.trim` y `Float.toNat` no existen; `Char.toUpper` solo trata ASCII; `f(x)` sin espacio no es una aplicación.
- Hallazgos de v4.36.0 (cap. 8): `#eval` muestra valores de tipos propios aunque no deriven `Repr` (salvo que contengan otro tipo propio sin `Repr`); `Missing cases` imprime la representación interna si un constructor lleva `Float`/`String`; en patrones se escribe siempre `.constructor`; `Void` ya existe en la biblioteca.
- (cap. 9) En recursiones no estructurales, las condiciones se escriben con `=`, `<`, `≤`, nunca con `==` ni `&&` (con `==` Lean no prueba la terminación). Las funciones con `termination_by` son irreducibles: `rfl`/`decide` sobre ellas pueden fallar aunque `#eval` funcione. Nunca dejes en `codigo/` un `#eval` de recursión muy profunda (aborta `lean`). Deuda para el capítulo 21: `gcdMod` con `decreasing_by`.
- (cap. 4) mypy 2.3.1 no comprueba el cuerpo de una `lambda` pasada como argumento a una llamada genérica: usa `def` interiores anotados. `absurd` en Python es `def absurd(x: Never) -> Never`.
- (cap. 10) La ordenación por inserción es `Sorting.insert` y `Sorting.insertionSort` (en `namespace Sorting`, porque `insert` existe en la raíz de la biblioteca); el capítulo 24 las obtiene con `import Cap10`. Los ejemplos de la Parte I sobre `Type` están en `namespace CurryHoward` (el 14 usa `CH`). `MyList α` y `Tree α` son genéricos desde aquí. Hallazgos de v4.36.0: un nombre de tipo sin declarar en una cabecera se acepta como variable implícita (`autoImplicit`), así que una errata no da error; `#print` de `Option`/`List`/`Prod` muestra universos; `a[i]!` fuera de rango en `#eval` escribe una traza de cien líneas (no lo dejes sin comentar en `codigo/`); `List.join`, `List.enum` y `Array.mkArray` no existen (son `List.flatten`, `List.zipIdx`, `Array.replicate`).
- (cap. 14) Los ejemplos de la Parte I sobre `Prop` están en `namespace CH`; dentro de él, `absurd` es `CH.absurd : False → A` (fuera, el del núcleo: `a → ¬a → b`). Hallazgos de v4.36.0: `#check nombre` sin arroba muestra la firma sin `∀` (con `@`, y en `#print`, sale `∀ {a b : Prop}, …`); `#reduce` no toca las pruebas salvo con `(proofs := true)`, y aun así no despliega teoremas ni reduce proyecciones de pruebas; un `match` sobre `Or` que devuelve un dato da un error largo que nombra tácticas; `def` con tipo proposición da aviso de *linter* y las hipótesis sin usar dan `unusedVariables` (revisa que `lean CapNN.lean` no dé avisos). `not_imp_not` e `imp_iff_not_or` no existen sin prefijo. El `check.py` del directorio temporal es compartido: guarda tu propia copia.
- (cap. 11) Evita un `def` de nivel superior cuyo tipo sea una clase (aviso de reducibilidad). `Cap11.lean` NO debe importarse (declara a propósito dos instancias `Monoid Nat`). `ToString` no se puede derivar. El núcleo no registra `Ord (α × β)`, `Ord Float` ni `Inhabited (α ⊕ β)`. En v4.36.0 `#print Decidable` NO es el inductivo `isTrue`/`isFalse` de los textos antiguos: es `class Decidable (p : Prop) : Type` con campos `decide : Bool` y `reflects_decide`; `isTrue`/`isFalse` existen como funciones. Parte siempre de la salida real.
- Los módulos de `codigo/` repiten nombres en la raíz (`MyList`, `Tree`, `primes`…): no importes un capítulo desde otro salvo que se indique; lo que deba importarse (Cap13, `Sorting` de Cap10, Cap23) va en espacios de nombres propios.
- (cap. 15) El verificador de tipos se llama «kernel» desde 15.8 («núcleo» nombra también la biblioteca). `=` y `rfl` tienen presentación mínima en 15.4; `∀` sigue sin escribirse (el lector teclea `(A : Prop) → …` y Lean responde con `∀`). `Cap15.lean` no importa nada y repite `CH.swap` (no lo importes junto con `Cap14`). Hallazgos de v4.36.0: los errores de universo cuentan niveles de `Sort` (`Type` es el nivel 1) y añaden `of sort …`; un `rfl` fallido dice `rfl has type ?m.N = ?m.N`; `Nat → False` se muestra `∀ (a : Nat), False`; `#check true` responde `Bool.true : Bool`; `#eval` muestra los campos que son pruebas como `_`; `{α : Type u}` sin `universe u` se acepta.
- (cap. 12) El programa de ejemplo vive en `codigo/cap12-pedidos/`, proyecto de Lake aparte (`cd codigo/cap12-pedidos && lake build`); `lake build` en `codigo/` no lo construye. `Cap12.lean` no debe importarse. v4.36.0: `String.trimAscii` devuelve `String.Slice` (hace falta `.toString`); `String.split` devuelve un iterador (usa `String.splitOn`); `String.mk` está obsoleto (`String.ofList`); `Monad List` no existe; un `while` dentro de `Id.run do` compila pero depende de los tres axiomas clásicos. Nunca pongas en un módulo de `roots` un `#eval` que lea de la entrada estándar.
- (cap. 13) `Cap13.lean` SÍ se importa (`import Cap13`, `open Evaluator`); todo lo puro está en `namespace Evaluator`. Al importar un módulo con `#eval`, `lake exe`/`lake lean` reproducen sus salidas: usa `lake -q`. Las definiciones exactas y las recetas de táctica comprobadas para los capítulos 23 y 24 están en `revision/autoverificacion-13.md` y `revision/cap13-pruebas-viabilidad.lean`. Si se edita un bloque de `13-…md`, hay que volver a ejecutar `revision/cap13-generar.py`. Con `Except`, evita `simp` a secas (convierte `bind` en `<$>`): usa `simp only [..., bind, Except.bind, pure, Except.pure]`.
- (cap. 18) `Cap18.lean` no importa nada y declara en la raíz `zero_add`, `succ_add`, `add_comm`, `eq_symm`, `eq_trans`, `eq_congr`, `pred`, `succ_inj`, `zero_ne_one`, `succ_ne_zero`, `ne_symm`, `AtZero`, `double`, `bits`, `MyEq` (no lo importes); `Vec`, `Vec.cast` y `abc` van en `namespace Dep`. Desde aquí el lector conoce `Eq.symm`/`Eq.trans`/`congrArg`/`congrFun`, `▸`, `Eq.subst`, `(motive := …)`, `calc` en modo término y las pruebas recursivas por ecuaciones; no ha visto «meta», `by`, `rw`, `induction`, `decide` ni `#print axioms`. Hallazgos de v4.36.0: `h ▸ e` reescribe el tipo esperado cambiando el lado derecho de `h` por el izquierdo y solo prueba al revés si el lado derecho no aparece (falla con `zero_add n ▸ v` hacia `Vec α (0 + n)`); `Eq.subst` sin `motive` falla con enunciados concretos; `| rfl => rfl` no demuestra `n + 1 = m + 1 → n = m`; `#print` de un `calc` muestra `trans h1 h2` (clase `Trans`), no `Eq.trans`; `fun h => nomatch h` para `2 ≠ 3` depende de `propext` (para `true ≠ false`, de nada); `true_ne_false` existe en la raíz; en la raíz NO existen `zero_add`, `add_comm`, `eq_symm`. El directorio temporal citado arriba ya no existe: usa el de tu sesión.
- (cap. 19) Desde aquí hay tácticas. Los estados de prueba que muestra el texto se obtienen con `trace_state` en un archivo `revision/capNN-estados.lean` (no entra en `lake build`; se ejecuta con `cd codigo && lake env lean ../revision/capNN-estados.lean > estados.txt`), y son lo que enseña el Infoview sin el encabezado «N goals». `revision/comprobar-bloques.py MD ARCHIVOS…` comprueba que cada bloque `lean`/`text` del `.md` aparece literalmente en alguno de los archivos dados (código, comentado o no, o `estados.txt`). `Cap19.lean` no importa nada, repite los ocho ejemplos en `namespace CH` (no lo importes junto a `Cap14`) y contiene un `sorry` deliberado (`pending`). El lector conoce: `intro`, `exact`, `apply`, `assumption`, `constructor`, `·`, `case`, `<;>`, `trivial`, `left`, `right`, `cases … with`, `obtain`, `rcases`, `intro ⟨⟩`, `exfalso`, `contradiction`, `exists`, `show_term`, `sorry` como táctica, `#print axioms` (mínimo). NO conoce: `rfl` como táctica (usa `exact rfl`), `have`/`show` como tácticas, `rw`, `simp`, `decide`, `induction`, `refine`, `rintro`, `specialize`, `next`, `rename_i`. Hallazgos de v4.36.0: `exists 7` cierra `7 * 7 = 49` con `of_decide_eq_true` (vía `trivial`); `contradiction` con `h : False` genera `absurd h (of_decide_eq_false …)`; `cases … with` genera `T.casesOn (motive := fun t => s = t → …) … (Eq.refl s)` y `obtain`, `T.casesOn p fun …`; `intro ⟨a, b⟩` genera un `match`; `#check @sorryAx` imprime `sorryAx : (α : Sort u_1) → Bool → α`; el error de «unsolved goals» de `excluded_middle` no lleva `case h`.
- (cap. 20) El lector conoce además: `rw` (con `←`, `at`, listas, lemas con argumentos), `calc` en modo táctica con `=`, `≤`, `<`, `have`, `show`, `unfold`, `subst`, `congr`, y el esquema de prueba recursiva «`show`/`rw [f]` + `rw [llamada recursiva]`». Sigue sin conocer: `rfl` como táctica, `simp`, `omega`, `decide`, `induction`, `exact?` (solo nombrada), `conv`, `nth_rw` (no existe en el núcleo), `ring` (Mathlib). Hallazgos de v4.36.0: el `rfl` final de `rw` no cierra `b + 0 = b` pero sí `2 * 2 * n = 4 * n` y `(n + 1) * (n + 2) = (n + 1) * (n + 1 + 1)`; el término de `rw` es `Eq.mpr (id (congrArg (fun _a => …) h)) …`; `Nat.add_mul`, `List.length_append`, `List.reverse_append`, `List.reverse_reverse` y `List.append_assoc` dependen de `propext` (`Nat.mul_add`, `Nat.add_comm`, `Nat.add_assoc`, `Nat.mul_comm`, `Nat.two_mul`, no): no llames constructiva a una prueba que reescribe con lemas del núcleo sin `#print axioms`. Los implícitos de la biblioteca se imprimen `as bs` (`List.length_append`). `Cap20.lean` no importa nada; define `double`, `add_right_comm`, `two_steps`, `add_le_add_both`, `my_zero_add`, `my_append_nil`, `square_add` en la raíz y `Vec` en `namespace Dep`.
