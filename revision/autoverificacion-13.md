# Autoverificación del capítulo 13

Archivo de trabajo; no forma parte del libro.

Archivos entregados: `13-mini-proyecto-evaluador.md`, `F-soluciones-13.md`; en `codigo/`: `Cap13.lean`, `Cap13Main.lean`, `Cap13_Ejercicios.lean`, `Cap13_Soluciones.lean`, `Cap13_SolucionModulo.lean`, `cap13.py`, `cap13.ts`, `cap13-sesion.txt` y la carpeta `cap13-calculadora/` (proyecto de Lake aparte: `lakefile.toml`, `lean-toolchain`, `Calculadora.lean`, `Calculadora/{Expr,Parser,Machine}.lean`, `Main.lean`, `Pruebas.lean`, `sesion.txt`). En `revision/`: `cap13-generar.py` (genera `Cap13.lean`, `Cap13Main.lean`, `Cap13_Ejercicios.lean` y el proyecto a partir de los bloques del texto) y `cap13-pruebas-viabilidad.lean` (pruebas con tácticas; no está en `roots`). `REGISTRO.md`: las tres filas planificadas del capítulo, sustituidas por trece. `codigo/lakefile.toml`: cinco módulos añadidos a `roots` y un `[[lean_exe]]` (`cap13`, raíz `Cap13Main`).

## 1. Orden de exposición

Términos y símbolos nuevos, con la sección donde se explican:

- 13.1: analizador léxico (lexer), token, analizador sintáctico (parser), evaluar/simplificar/compilar, entorno (environment), las cuatro reglas para el código verificable, proyecto con tres módulos, archivo raíz con `import`, un `namespace` repartido en varios archivos, `Pruebas.lean`.
- 13.2: árbol de sintaxis abstracta (AST), `Expr`, `sample`, `Expr.render`, `Env` (con `def Env : Type := …`, explicado en la frase siguiente), `Env.empty`, `Env.set`, `sampleEnv`, `evalOrZero`.
- 13.3: `EvalError`, `eval`; orden de evaluación y primer error.
- 13.4: `Token`, identificador, `Token.text`, `ParseError`, `symbol?`, `Pending`, `Pending.flush`, `digitValue`, `lexStep`, `tokenizeFrom`, `tokenize`; `Char.isAlpha` y `Char.isWhitespace` (explicados bajo `lexStep`); `Except.map` (bajo los `#eval`).
- 13.5: precedencia, asociatividad, gramática (con la lectura del asterisco), análisis descendente recursivo, las cinco funciones `parse…`, `let (a, b) ← …` (dos párrafos después del bloque), `parseAll`, `parse`, `showParse`, `Command`, `parseCommand`, `parseLine`; `deriving Inhabited` para `partial` (Advertencia).
- 13.6: plegado de constantes, constructor inteligente, `mkAdd`…`mkDiv`, `simplify`, `showSimplified`, pila, notación postfija, `Instr`, `compile`, `Instr.text`, `showCode`, `String.intercalate` (explicado bajo el bloque), `step`, `run`, `evalCompiled`, `evaluate`.
- 13.7: REPL, `processLine`, `loop`, `main` con `--pila`, `lake -q`.
- 13.8: `sameResult`, `sampleTexts`, `holdsForSamples`; `fun` como último argumento sin paréntesis (explicado justo después del bloque).

Del registro se toman: `Except`, `do`, `←`, `return`, `throw`, `IO`, `getLine`, `main`, `partial` para bucles de entrada (12); `ToString`, `Repr`, `BEq`, `Inhabited`, `deriving` (11); `Option`, `getD`, pares, `let (a, b) :=`, `List`, `++`, `map`, `all` (10); recursión estructural, `mutual`, `termination_by`, `partial`/`opaque`, combustible, recursión ↔ inducción (9); tipos inductivos, `match` sobre varios valores y literales (8); `namespace`, módulos, `import`, `Type`, división de `Int`, ocultación de nombres, conversión `Nat`→`Int`, `!` (7).

Puntos que revisé expresamente: `EvalError.stackUnderflow` aparece en 13.3 y no se usa hasta 13.6; el texto lo dice en la frase que sigue a la declaración («ignóralo hasta entonces»). El `Inhabited` de `ParseError` aparece en 13.4 y se explica en 13.5; 13.4 lo avisa. No se escribe `∀`, `Prop` ni `theorem`: las propiedades de 13.8 van en prosa. No hay tácticas.

## 2. Lean

- Toolchain `leanprover/lean4:v4.36.0`. `cd codigo && lake build`: `Build completed successfully (82 jobs)`; los únicos avisos de los módulos del capítulo son los 14 `declaration uses sorry` de `Cap13_Ejercicios.lean`.
- Salidas: un guion compara la salida real (`lean --json`) de cada `#eval`/`#print` con su comentario. `Cap13.lean`: 57 órdenes, 0 diferencias, 0 errores, 0 avisos. `Cap13_Soluciones.lean`: 54, 0 diferencias. `Cap13_SolucionModulo.lean`: 9, 0 diferencias.
- Coincidencia texto–código: 51 bloques (`lean`, `python`, `typescript`) del capítulo y 22 de las soluciones, todos encontrados literalmente en sus archivos. Además `Cap13.lean`, `Cap13Main.lean`, `Cap13_Ejercicios.lean` y el proyecto se generan desde el texto con `revision/cap13-generar.py`.
- Ejecutable: `lake -q exe cap13 < cap13-sesion.txt` y con `--pila`; las dos salidas son idénticas (`cmp`). Un argumento desconocido da el mensaje de uso y código de salida 1.
- Proyecto `cap13-calculadora`: creado con `lake new Calculadora` real (de ahí `lakefile.toml` y `lean-toolchain`), construido desde cero (`rm -rf .lake`): la salida de `lake build` del texto (17 trabajos) es esa. La sesión del texto se capturó en un pseudoterminal (`script -qc 'lake exe calculadora < sesion.txt' /dev/null`), que es lo que ve el lector en su terminal. Si se redirigen los dos canales a un archivo, los errores (salida de errores, sin búfer) salen antes que los resultados: el texto no lo comenta.
- Mensajes de error del texto, todos de ejecuciones reales sobre el `Cap13.lean` final: `fail to show termination` (quitando `partial`; líneas 243:6), `failed to compile 'partial' definition` (quitando `Inhabited`; 242:0), y la paráfrasis del error de `#eval sampleEnv`. En `Cap13.lean` van como comentarios `ERROR ESPERADO`.
- `-- VERIFICAR:`: ninguno. Nombres de biblioteca nuevos comprobados con `#check`: `Char.isAlpha`, `Char.isWhitespace`, `Except.map`, `String.intercalate`, `List.toArray`, `List.find?`. No hay `sorry` fuera de `Cap13_Ejercicios.lean`.
- Solución 13.8: además de compilar el archivo, se probó como programa en un proyecto temporal (la sesión del enunciado da `2`, `8`, `error: división entre cero`, con y sin `--pila`), y se comprobó la afirmación sobre el `step` sin la alternativa nueva (`x % 5` da el error de pila con `--pila`; `17 % 5` no, por el plegado).
- Pruebas de viabilidad (`revision/cap13-pruebas-viabilidad.lean`): compila sin errores ni avisos contra el `Cap13.lean` final. Ver «Para el capítulo 23» y «Para el capítulo 24».

## 3. Python y TypeScript

`mypy --strict cap13.py` (mypy 2.3.1): `Success: no issues found`. `pyright cap13.py` (1.1.414): 0 errores. `python3 cap13.py` (3.13.18): salida comprobada (`5`, `KeyError: 'x'`, `ZeroDivisionError…`). `tsc --strict --noEmit --target es2022 cap13.ts` (6.0.2): sin errores; ejecutado con node, salida comprobada. Los bloques del texto son fragmentos literales de esos archivos (sin las líneas `import`).

## 4. Motivación, ejemplo trabajado, advertencias, ejercicios

- Motivación: sección «Motivación: una calculadora de la que podamos fiarnos».
- Ejemplo trabajado completo: el capítulo entero es uno; la expresión `1 + x * 3` (`sample`) se sigue por todas las etapas (árbol, `render`, `eval`, tokens, `parse`, `compile`, `run`).
- Advertencias: «`partial` exige un tipo habitado» y «la recursión por la izquierda» (13.5); «una simplificación "evidente" que es falsa» (13.6).
- Ejercicios: 8 (dos ★, cuatro ★★, dos ★★★), con plantillas y soluciones comprobadas. Cubren lo pedido: operador nuevo (13.8), negación unaria (13.7), `let` (13.5), más simplificaciones (13.4).

## 5. Analogías y resultados formales

El capítulo no contiene teoremas. Las cinco propiedades de 13.8 se presentan como enunciados por demostrar («querríamos demostrar», «o eso esperamos», «o eso creemos»); sus comprobaciones con `#eval` se distinguen expresamente de una demostración («Comprobar no es demostrar»). La idempotencia de `simplify` se presenta como conjetura («No sabemos si es verdad siempre»): no la he demostrado; se cumple en las 44 205 expresiones del ejercicio 13.6. La propiedad `parse (render e) = e` se presenta como falsa, con contraejemplo. Las propiedades 1–4 sí están demostradas en el archivo de viabilidad, pero el texto no lo dice (el lector no puede comprobarlo todavía). La caja de 13.8 es «Intuición». La afirmación «el analizador termina siempre» es un argumento informal y el texto lo trata como tal (no está demostrada en Lean).

## 6. Pasaje más difícil

El bloque `mutual` de 13.5 (cinco funciones, tipo con un par, acumulador `left`, ocultación de `rest`). Va precedido de la gramática y del tipo común explicado aparte, y seguido de una lectura función por función. El segundo candidato es `lexStep` con `Pending` (13.4). Ninguno requiere fuentes externas; la teoría de gramáticas se reduce a leer tres reglas.

## 7. Formato

Un solo `#`, niveles `##` y `###` sin saltos, sin HTML, todos los bloques cerrados y etiquetados (`lean` 49, `text` 9, `bash` 4, `python` 1, `typescript` 1), comprobado con un guion. Enlaces relativos comprobados (existen los archivos de destino).

## 8. `#eval` con salida y programas con órdenes

Todos los `#eval` del texto llevan su salida como comentario (en la misma línea o en las siguientes), salvo los del ejercicio 13.1, cuya salida es la pregunta. El programa incluye `lake new`, `lake build`, `lake exe calculadora < sesion.txt` y la variante `--pila`, con salidas reales, y la orden para la copia del libro (`lake -q exe cap13 < cap13-sesion.txt`).

Longitud: unas 8.230 palabras sin contar el código (6.900 hasta los ejercicios). Está en el límite alto, como el capítulo 12.

## Desviaciones del plan y avisos

- **`EvalError` tiene un tercer constructor, `stackUnderflow`.** Lo usa solo la máquina. Así `run` y `eval` comparten tipo de resultado y la corrección del compilador es una igualdad. La alternativa (un tipo de error propio para la máquina) obligaba a traducir errores en el enunciado.
- **`Env` es una función**, `def Env : Type := String → Option Int` (con `def`, no `abbrev`, que el lector no conoce; la aplicación `env name` y las pruebas funcionan igual).
- **Argumentos de `run`**: `run env code stack` (el entorno primero, como en `eval`), no `run code env stack`.
- **Funciones añadidas al plan**: `evalOrZero` (primer evaluador, total y sin errores: motiva 13.3 y da una propiedad más), `Expr.render`, `step`, `evalCompiled`, `evaluate`, `Command`/`parseLine`, y las de pruebas `showParse`, `showSimplified`, `showCode`, `sameResult`, `holdsForSamples`.
- **El analizador no admite el menos unario** (`-3` es un error de sintaxis); es el ejercicio 13.7. Los literales de `Token` son `Nat`.
- **Proyecto del lector**: se llama `Calculadora`, con tres módulos. `Cap13.lean` lo reúne todo en un archivo.
- **Longitud** en el límite alto.
- `lake exe cap13` y `lake lean Archivo.lean` sobre un archivo que importe `Cap13` repiten antes la salida de los 57 `#eval`/`#print` de `Cap13.lean` (Lake «reproduce» los mensajes del módulo). Con `lake -q …` no. El texto lo explica en 13.7 y en la cabecera de los ejercicios.
- En `codigo/lakefile.toml` reescribí la línea `roots` una vez (conservando las entradas `Cap16*` que ya estaban).
- No he encontrado errores en otros capítulos. El `README.md` da al capítulo el título corto del plan («Mini-proyecto: un evaluador de expresiones»); el archivo usa el título completo del encargo.

## Para los capítulos siguientes

- `import Cap13` trae todo en `namespace Evaluator` (abre con `open Evaluator` o trabaja dentro de `namespace Evaluator`). No hay nombres en la raíz, salvo las instancias `ToString EvalError` y `ToString ParseError`. `Cap13_Soluciones.lean`, `Cap13_Ejercicios.lean` (añaden `Evaluator.Expr.size`, `vars`, `hasDiv`, `pretty`, `LetExpr`, `NegExpr`…) y `Cap13_SolucionModulo.lean` (`namespace EvaluatorMod`) no deben importarse.
- Usa `lake -q lean Cap23.lean` / `lake -q build` si molesta la repetición de la salida de `Cap13.lean`.
- Nombres ocupados en `Evaluator`: `Expr`, `sample`, `Env`, `sampleEnv`, `evalOrZero`, `EvalError`, `eval`, `Token`, `ParseError`, `symbol?`, `Pending`, `digitValue`, `lexStep`, `tokenizeFrom`, `tokenize`, `parseExpr`, `parseExprRest`, `parseTerm`, `parseTermRest`, `parseFactor`, `parseAll`, `parse`, `showParse`, `Command`, `parseCommand`, `parseLine`, `mkAdd`, `mkSub`, `mkMul`, `mkDiv`, `simplify`, `showSimplified`, `Instr`, `compile`, `showCode`, `step`, `run`, `evalCompiled`, `evaluate`, `sameResult`, `sampleTexts`, `holdsForSamples`.
- `Expr` deriva `Repr` y `BEq`, no `DecidableEq`. `Except EvalError Int` no tiene `BEq` ni `DecidableEq` (por eso `sameResult`); `decide` sobre una igualdad de resultados falla con `failed to synthesize Decidable`, pero `rfl` funciona.
- Promesas hechas al lector: el 23 «dará una segunda definición de lo que vale una expresión y probará que `eval` coincide con ella»; el 24 «demostrará las propiedades 1, 2 y 3 sobre el código de este capítulo, sin cambiarle una línea» y «explicará por qué hay que demostrar la versión general [con una pila cualquiera] para obtener la particular»; con la regla `e * 0`, «la demostración se atascaría justo en el caso en que `e` falla» (13.6); el analizador y `main` quedan fuera.

### Para el capítulo 23

Definiciones (literales de `Cap13.lean`):

```lean
inductive Expr where
  | num (value : Int)
  | var (name : String)
  | add (left right : Expr)
  | sub (left right : Expr)
  | mul (left right : Expr)
  | div (left right : Expr)

def Env : Type := String → Option Int

inductive EvalError where
  | divByZero
  | unboundVar (name : String)
  | stackUnderflow

def eval (env : Env) : Expr → Except EvalError Int
  | .num value => .ok value
  | .var name =>
    match env name with
    | some value => .ok value
    | none => .error (.unboundVar name)
  | .add left right => do
    let x ← eval env left
    let y ← eval env right
    return x + y
  -- sub y mul, iguales
  | .div left right => do
    let x ← eval env left
    let y ← eval env right
    if y = 0 then throw .divByZero else return x / y
```

Comprobado viable (en `revision/cap13-pruebas-viabilidad.lean`):

```lean
inductive BigStep (env : Env) : Expr → Int → Prop where
  | num (n : Int) : BigStep env (.num n) n
  | var (name : String) (v : Int) : env name = some v → BigStep env (.var name) v
  | add {a b : Expr} {x y : Int} : BigStep env a x → BigStep env b y → BigStep env (.add a b) (x + y)
  | sub … | mul …
  | div {a b : Expr} {x y : Int} : BigStep env a x → BigStep env b y → y ≠ 0 →
      BigStep env (.div a b) (x / y)

theorem eval_of_bigStep (h : BigStep env e v) : eval env e = .ok v
theorem bigStep_of_eval (h : eval env e = .ok v) : BigStep env e v
theorem bigStep_iff_eval (env e v) : BigStep env e v ↔ eval env e = .ok v
```

- Corrección (`eval_of_bigStep`): `induction h`; cada caso con `simp only [eval, iha, ihb]; rfl` (en `var`, `simp only [eval, hv]`; en `div`, añadir `bind, Except.bind, hy, ite_false`).
- Completitud (`bigStep_of_eval`): `induction e generalizing v`; en cada operación `simp only [eval] at h`, después `cases ha : eval env a` y `cases hb : eval env b`, `rw [ha, hb] at h`, `cases h` (cierra los casos de error y unifica `v` en el bueno) y `exact .add (iha ha) (ihb hb)`. En `div`, `by_cases hy : y = 0` (con `subst hy; cases h` en la rama del cero y `simp only [bind, Except.bind, hy, ite_false] at h; cases h` en la otra). En `var`, `cases hv : env name`.
- La relación solo describe las evaluaciones que terminan bien; los errores no tienen reglas. `#print axioms bigStep_iff_eval`: `[propext, Quot.sound]` (los mete `simp`).
- Las ecuaciones de `eval` valen por `rfl` (p. ej. `eval env (.add a b) = (eval env a >>= fun x => eval env b >>= fun y => pure (x + y)) := rfl`), y los ejemplos cerrados también (`eval (Env.empty.set "x" 5) (.var "x") = .ok 5 := rfl`).
- Cuidado con `simp` a secas sobre `eval`: su lema `bind_pure_comp` convierte `x >>= fun a => pure (f a)` en `f <$> x`. Usa `simp only [eval, bind, Except.bind, pure, Except.pure]` o haz `cases` sobre `eval env a` antes.

### Para el capítulo 24

Definiciones (literales):

```lean
def mkAdd (a b : Expr) : Expr :=
  match a, b with
  | .num x, .num y => .num (x + y)
  | .num x, e => if x = 0 then e else .add (.num x) e
  | e, .num y => if y = 0 then e else .add e (.num y)
  | _, _ => .add a b
-- mkMul igual, con 1 y `*`; mkSub solo pliega; mkDiv:
def mkDiv (a b : Expr) : Expr :=
  match a, b with
  | .num x, .num y => if y = 0 then .div (.num x) (.num y) else .num (x / y)
  | _, _ => .div a b

def simplify : Expr → Expr
  | .num value => .num value
  | .var name => .var name
  | .add left right => mkAdd (simplify left) (simplify right)
  -- …

inductive Instr where
  | push (value : Int) | load (name : String) | add | sub | mul | div

def compile : Expr → List Instr
  | .num value => [.push value]
  | .var name => [.load name]
  | .add left right => compile left ++ compile right ++ [.add]
  -- …

def step (env : Env) (instr : Instr) (stack : List Int) : Except EvalError (List Int) :=
  match instr, stack with
  | .push value, stack => .ok (value :: stack)
  | .load name, stack =>
    match env name with
    | some value => .ok (value :: stack)
    | none => .error (.unboundVar name)
  | .add, y :: x :: rest => .ok ((x + y) :: rest)
  | .sub, y :: x :: rest => .ok ((x - y) :: rest)
  | .mul, y :: x :: rest => .ok ((x * y) :: rest)
  | .div, y :: x :: rest => if y = 0 then .error .divByZero else .ok ((x / y) :: rest)
  | _, _ => .error .stackUnderflow

def run (env : Env) : List Instr → List Int → Except EvalError (List Int)
  | [], stack => .ok stack
  | instr :: rest, stack => do
    let next ← step env instr stack
    run env rest next

def evalCompiled (env : Env) (e : Expr) : Except EvalError Int := do
  let stack ← run env (compile e) []
  match stack with
  | [result] => return result
  | _ => throw .stackUnderflow

def evaluate (useMachine : Bool) (env : Env) (e : Expr) : Except EvalError Int :=
  if useMachine then evalCompiled env (simplify e) else eval env e
```

Enunciados comprobados (todos compilan, sin `sorry`):

```lean
theorem eval_mkAdd (env a b) : eval env (mkAdd a b) = eval env (.add a b)   -- y mkSub, mkMul, mkDiv
theorem simplify_correct (env : Env) (e : Expr) : eval env (simplify e) = eval env e

theorem run_append (env) (is₁ is₂ : List Instr) (stack : List Int) :
    run env (is₁ ++ is₂) stack = (run env is₁ stack >>= fun next => run env is₂ next)
theorem compile_correct (env : Env) (e : Expr) (stack : List Int) :
    run env (compile e) stack = (eval env e).map (· :: stack)
theorem evalCompiled_eq (env e) : evalCompiled env e = eval env e
theorem evaluate_eq (useMachine env e) : evaluate useMachine env e = eval env e
theorem eval_ne_underflow (env e) : eval env e ≠ .error .stackUnderflow
```

- `simplify_correct`: un lema por constructor inteligente y después `induction e`, con cada caso `simp only [simplify, eval_mkAdd, eval, iha, ihb]`. Los lemas: `unfold mkAdd; split` (cuatro ramas; las de constantes y la general, `rfl`); en las ramas con `if`, otro `split`; en la del neutro, `subst h; simp only [eval, bind, Except.bind]; cases eval env _ <;> simp only [pure, Except.pure, Int.zero_add]` (o `Int.add_zero`, `Int.one_mul`, `Int.mul_one`). `mkSub`: `unfold mkSub; split <;> rfl`. `mkDiv`: la rama `y ≠ 0` con `simp only [eval, bind, Except.bind, h, ite_false]; rfl`.
- El aperitivo de 13.6 es exacto: con una regla `e * 0 → 0`, el caso `cases eval env _` deja la meta `Except.ok 0 = Except.error err`, falsa.
- `run_append`: `induction is₁ generalizing stack`; en `cons`, `simp only [List.cons_append, run]; cases step env instr stack` (`rfl` en el error, `exact ih next` en el otro). Enúncialo con la `fun next => …` explícita: con `>>= run env is₂` (sin la lambda) `simp only` no reescribe con la hipótesis de inducción.
- `compile_correct`: `induction e generalizing stack` (la generalización de la pila es el punto del capítulo 24: sin ella la hipótesis de inducción habla de una sola pila y no se puede aplicar al segundo operando). Casos `add`/`sub`/`mul`: `simp only [compile, run_append, iha, ihb, eval]; cases eval env a <;> cases eval env b <;> rfl`. Caso `div`: igual, y en la rama `ok x`, `ok y`: `by_cases h : y = 0`, con `subst h; rfl` y `simp only [Except.map, bind, Except.bind, run, step, h, ite_false]; rfl`. Caso `var`: `simp only [compile, run, step, eval]; cases env name <;> rfl`. Caso `num`: `rfl`.
- El enunciado con `match` en lugar de `Except.map` también sale (`compile_correct'` en el archivo), por si `Except.map` estorba.
- `evalCompiled_eq`: `simp only [evalCompiled, compile_correct]; cases eval env e <;> rfl`.
- Axiomas (`#print axioms`): `run_append` y `eval_ne_underflow`, `[propext]`; los demás, `[propext, Quot.sound]`. Ninguno usa `Classical.choice`. Vienen de `simp`; no los llames constructivos sin más (F9).
- No demostrado: la idempotencia de `simplify` (conjetura del texto) y la propiedad 5 (`eval env e = .ok v → evalOrZero env e = v`), que debería salir como `bigStep_of_eval`.
- La trampa de los comodines que explica la solución 13.8 (`| _, _ => .error .stackUnderflow` en `step`) es buen material para «qué confía uno al final»: un teorema como `compile_correct` es justo lo que la habría detectado.
