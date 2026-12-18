# Soluciones del capítulo 13

Soluciones de los ejercicios de [Mini-proyecto: un evaluador de expresiones como programa completo](13-mini-proyecto-evaluador.md). El código está en `codigo/Cap13_Soluciones.lean` y, para el ejercicio 13.8, en `codigo/Cap13_SolucionModulo.lean`; todo comprobado con la toolchain `leanprover/lean4:v4.36.0`. Casi todos los ejercicios admiten varias soluciones correctas; si la tuya da los mismos resultados y Lean la acepta sin avisos, es buena.

## Ejercicio 13.1

```lean
#eval showParse "2 * 3 + 4"                 -- "((2 * 3) + 4)"
#eval showParse "2 * (3 + 4)"               -- "(2 * (3 + 4))"
#eval showParse "8 / 4 / 2"                 -- "((8 / 4) / 2)"
#eval showParse "a - b + c"                 -- "((a - b) + c)"
#eval showParse "2 + + 3"
-- "error: esperaba un número, una variable o «(», y encuentro «+»"
#eval eval sampleEnv (.sub (.var "y") (.var "x"))
-- Except.ok (-3)
#eval eval sampleEnv (.div (.var "w") (.num 0))
-- Except.error (Evaluator.EvalError.unboundVar "w")
#eval showSimplified "0 + (1 * x + 0)"      -- "x"
#eval showSimplified "(2 + 3) * (x - 0)"    -- "(5 * (x - 0))"
#eval run sampleEnv [.push 2, .load "x", .sub, .push 3] []
-- Except.ok [3, -3]
```

Las cuatro primeras son precedencia y asociatividad: el producto se agrupa antes que la suma salvo que los paréntesis digan otra cosa, y dos operadores del mismo nivel se agrupan por la izquierda. En la quinta, tras el primer `+` el analizador pide un factor y encuentra otro `+`. La sexta es `2 - 5`. En la séptima hay dos errores posibles, y gana el del operando izquierdo: `w` no está definida, y la división entre cero no llega a mirarse. La octava encadena tres reglas, de dentro afuera: `1 * x` es `x`, `x + 0` es `x`, `0 + x` es `x`. La novena pliega `2 + 3`, pero `simplify` no tiene regla para `x - 0`, que se queda como está (ejercicio 13.4). En la décima, `sub` calcula `2 - 5`, con el valor apilado primero como operando izquierdo, y después se apila el 3: la cima de la pila es la cabeza de la lista.

## Ejercicio 13.2

```lean
def Expr.size : Expr → Nat
  | .num _ => 1
  | .var _ => 1
  | .add left right => left.size + right.size + 1
  | .sub left right => left.size + right.size + 1
  | .mul left right => left.size + right.size + 1
  | .div left right => left.size + right.size + 1

def Expr.vars : Expr → List String
  | .num _ => []
  | .var name => [name]
  | .add left right => left.vars ++ right.vars
  | .sub left right => left.vars ++ right.vars
  | .mul left right => left.vars ++ right.vars
  | .div left right => left.vars ++ right.vars

def Expr.hasDiv : Expr → Bool
  | .num _ => false
  | .var _ => false
  | .add left right => left.hasDiv || right.hasDiv
  | .sub left right => left.hasDiv || right.hasDiv
  | .mul left right => left.hasDiv || right.hasDiv
  | .div _ _ => true

#eval sample.size                                        -- 5
#eval sample.vars                                        -- ["x"]
#eval sample.hasDiv                                      -- false
#eval (parse "(x - y) / (x + 1)").map Expr.vars          -- Except.ok ["x", "y", "x"]
#eval (parse "(x - y) / (x + 1)").map Expr.hasDiv        -- Except.ok true
```

Las tres siguen la receta: una alternativa por constructor y una llamada por hijo. En `hasDiv`, la alternativa de `div` no necesita mirar a los hijos.

La primera propiedad: para toda expresión `e`, la longitud de `compile e` es `e.size`. Cada nodo del árbol produce exactamente una instrucción. La segunda: para todo entorno `env` y toda expresión `e`, si `e.hasDiv` es `false` y `env name` es `some` de algo para cada `name` de `e.vars`, entonces `eval env e` es `.ok` de algún valor. Las dos únicas fuentes de error de `eval` son una variable sin valor y una división. La condición es suficiente y no necesaria: `6 / 2` tiene una división y no falla.

```lean
#eval holdsForSamples fun e => (compile e).length == e.size    -- true
#eval holdsForSamples fun e => (simplify e).size ≤ e.size      -- true
```

La segunda línea comprueba una tercera propiedad que quizá hayas pensado: `simplify` nunca agranda una expresión. (`≤` entre naturales es una proposición que Lean sabe decidir, y por eso sirve donde se espera un `Bool`.)

## Ejercicio 13.3

```lean
def Expr.prettyAt (level : Nat) : Expr → String
  | .num value => toString value
  | .var name => name
  | .add left right => wrap (level > 1) s!"{left.prettyAt 1} + {right.prettyAt 2}"
  | .sub left right => wrap (level > 1) s!"{left.prettyAt 1} - {right.prettyAt 2}"
  | .mul left right => wrap (level > 2) s!"{left.prettyAt 2} * {right.prettyAt 3}"
  | .div left right => wrap (level > 2) s!"{left.prettyAt 2} / {right.prettyAt 3}"
where
  wrap (needed : Bool) (text : String) : String :=
    if needed then s!"({text})" else text

def Expr.pretty (e : Expr) : String := e.prettyAt 1

#eval sample.pretty                                      -- "1 + x * 3"
#eval (parse "(1 + x) * 3").map Expr.pretty              -- Except.ok "(1 + x) * 3"
#eval (parse "10 - (4 - 3)").map Expr.pretty             -- Except.ok "10 - (4 - 3)"
#eval (parse "(10 - 4) - 3").map Expr.pretty             -- Except.ok "10 - 4 - 3"
#eval (parse "a / (b * c) + (d + e)").map Expr.pretty    -- Except.ok "a / (b * c) + (d + e)"

#eval holdsForSamples fun e =>
  match parse e.pretty with
  | .ok again => again == e
  | .error _ => false
-- true
```

El nivel dice cuánto «aguanta» el lugar donde se escribe la expresión. Una suma o una resta solo se pueden escribir sin paréntesis en el nivel 1; un producto o una división, en los niveles 1 y 2; una hoja, en cualquiera. La función local `wrap`, declarada con `where`, pone los paréntesis cuando hacen falta.

La respuesta a las dos preguntas está en la gramática, `expr → term (("+" | "-") term)*`, y en cómo la recorre el analizador. El operando izquierdo de una resta es todo lo acumulado hasta entonces, que puede ser otra suma o resta: nivel 1. El derecho es un único término: nivel 2. Por eso `(10 - 4) - 3` pierde los paréntesis y `10 - (4 - 3)` los conserva. Lo mismo vale, un nivel más abajo, para `*` y `/`.

El quinto ejemplo muestra que `pretty` conserva paréntesis que un matemático quitaría: `… + (d + e)` es un árbol distinto de `(… + d) + e`, aunque valgan lo mismo, y la propiedad que pedíamos habla de árboles. La comprobación final es la conjetura de la sección 13.8 con `pretty` en lugar de `render`, y tiene el mismo defecto: es falsa para los árboles con literales negativos o con nombres de variable que no son identificadores.

## Ejercicio 13.4

```lean
def mkSubMore (a b : Expr) : Expr :=
  match a, b with
  | .num x, .num y => .num (x - y)
  | e, .num y => if y = 0 then e else .sub e (.num y)
  | _, _ => .sub a b

def mkDivMore (a b : Expr) : Expr :=
  match a, b with
  | .num x, .num y => if y = 0 then .div (.num x) (.num y) else .num (x / y)
  | e, .num y => if y = 1 then e else .div e (.num y)
  | _, _ => .div a b

def simplifyMore : Expr → Expr
  | .num value => .num value
  | .var name => .var name
  | .add left right => mkAdd (simplifyMore left) (simplifyMore right)
  | .sub left right => mkSubMore (simplifyMore left) (simplifyMore right)
  | .mul left right => mkMul (simplifyMore left) (simplifyMore right)
  | .div left right => mkDivMore (simplifyMore left) (simplifyMore right)

#eval (parse "(x - 0) / 1 + (8 - 3)").map (fun e => (simplifyMore e).render)
-- Except.ok "(x + 5)"
#eval holdsForSamples fun e => sameResult (eval sampleEnv (simplifyMore e)) (eval sampleEnv e)
-- true
```

Solo hay regla para el cero a la derecha de una resta y para el uno a la derecha de una división: `0 - e` no es `e`, y `1 / e` tampoco. Las dos reglas nuevas son seguras por la misma razón que `e + 0`: fallan exactamente cuando falla `e`, y con el mismo error.

```lean
def mkMulUnsafe (a b : Expr) : Expr :=
  match a, b with
  | .num x, e => if x = 0 then .num 0 else mkMul (.num x) e
  | e, .num y => if y = 0 then .num 0 else mkMul e (.num y)
  | _, _ => mkMul a b

def simplifyUnsafe : Expr → Expr
  | .num value => .num value
  | .var name => .var name
  | .add left right => mkAdd (simplifyUnsafe left) (simplifyUnsafe right)
  | .sub left right => mkSub (simplifyUnsafe left) (simplifyUnsafe right)
  | .mul left right => mkMulUnsafe (simplifyUnsafe left) (simplifyUnsafe right)
  | .div left right => mkDiv (simplifyUnsafe left) (simplifyUnsafe right)

#eval holdsForSamples fun e => sameResult (eval sampleEnv (simplifyUnsafe e)) (eval sampleEnv e)
-- false

#eval sampleTexts.filter fun text =>
  match parse text with
  | .ok e => !sameResult (eval sampleEnv (simplifyUnsafe e)) (eval sampleEnv e)
  | .error _ => true
-- ["2 * 3 + 0 * z", "(1 / 0) * 0"]

-- 0 * z
def counterexample : Expr := .mul (.num 0) (.var "z")

#eval eval sampleEnv counterexample
-- Except.error (Evaluator.EvalError.unboundVar "z")
#eval eval sampleEnv (simplifyUnsafe counterexample)
-- Except.ok 0
```

Dos muestras delatan la regla. En `2 * 3 + 0 * z`, la variable `z` no tiene valor: la expresión original falla y la «simplificada» vale 6. En `(1 / 0) * 0`, la original falla por la división y la otra vale 0. Para las otras tres reglas basta con hacer fallar a `e`, con una variable sin valor o con una división entre cero:

```lean
-- z - z, que no vale 0: falla
#eval eval sampleEnv (.sub (.var "z") (.var "z"))
-- Except.error (Evaluator.EvalError.unboundVar "z")

-- 0 / (x - x), que no vale 0: falla
#eval eval sampleEnv (.div (.num 0) (.sub (.var "x") (.var "x")))
-- Except.error (Evaluator.EvalError.divByZero)

-- (x - x) / (x - x), que no vale 1: falla
#eval eval sampleEnv (.div (.sub (.var "x") (.var "x")) (.sub (.var "x") (.var "x")))
-- Except.error (Evaluator.EvalError.divByZero)
```

Las dos últimas son las más instructivas: `0 / e → 0` y `e / e → 1` son falsas incluso cuando `e` no falla, porque `e` puede valer cero. Aquí `e` es `x - x`.

## Ejercicio 13.5

```lean
def evalLet (env : Env) : LetExpr → Except EvalError Int
  | .num value => .ok value
  | .var name =>
    match env name with
    | some value => .ok value
    | none => .error (.unboundVar name)
  | .add left right => do
    let x ← evalLet env left
    let y ← evalLet env right
    return x + y
  | .mul left right => do
    let x ← evalLet env left
    let y ← evalLet env right
    return x * y
  | .letIn name value body => do
    let x ← evalLet env value
    evalLet (env.set name x) body

-- let a = 2 + 3 in a * a
#eval evalLet Env.empty (.letIn "a" (.add (.num 2) (.num 3)) (.mul (.var "a") (.var "a")))
-- Except.ok 25

-- (let a = 1 in a) + a
#eval evalLet Env.empty (.add (.letIn "a" (.num 1) (.var "a")) (.var "a"))
-- Except.error (Evaluator.EvalError.unboundVar "a")

-- let x = 1 in (let x = x + 1 in x * 10) + x
#eval evalLet Env.empty
  (.letIn "x" (.num 1)
    (.add (.letIn "x" (.add (.var "x") (.num 1)) (.mul (.var "x") (.num 10))) (.var "x")))
-- Except.ok 21

-- let a = z in 7
#eval evalLet Env.empty (.letIn "a" (.var "z") (.num 7))
-- Except.error (Evaluator.EvalError.unboundVar "z")
```

La alternativa nueva evalúa `value` en el entorno actual y evalúa `body` en un entorno ampliado con `env.set`. Como `Env.set` construye un entorno nuevo sin tocar el anterior, el alcance sale gratis: al volver de `body`, quien nos llamó sigue teniendo su `env`, en el que `name` vale lo de antes. Por eso `(let a = 1 in a) + a` falla en el segundo sumando. La recursión es estructural: `value` y `body` son partes del argumento, y que el entorno cambie de una llamada a otra no le importa a Lean.

En la tercera expresión, el `let` interior calcula su valor, `x + 1`, con la `x` de fuera, que vale 1, y dentro de él `x` vale 2: el resultado es `2 * 10 + 1`. La cuarta falla aunque `a` no se use, porque `evalLet` evalúa `value` antes de mirar `body`: es una evaluación estricta, como la del propio Lean. Y por eso mismo simplificar `let a = e in 7` a `7` no es seguro: es la trampa de `e * 0` otra vez. Solo se podría hacer sabiendo que `e` no falla.

## Ejercicio 13.6

```lean
def leaves : List Expr := [.num 0, .num 1, .num 2, .var "x", .var "z"]

def allExprs : Nat → List Expr
  | 0 => leaves
  | depth + 1 => Id.run do
    let smaller := allExprs depth
    let mut result := smaller.toArray
    for left in smaller do
      for right in smaller do
        result := result.push (.add left right)
        result := result.push (.sub left right)
        result := result.push (.mul left right)
        result := result.push (.div left right)
    return result.toList

#eval (allExprs 0).length    -- 5
#eval (allExprs 1).length    -- 105
#eval (allExprs 2).length    -- 44205

#eval (allExprs 2).all fun e => sameResult (eval sampleEnv (simplify e)) (eval sampleEnv e)
-- true
#eval (allExprs 2).all fun e => sameResult (evalCompiled sampleEnv e) (eval sampleEnv e)
-- true
#eval (allExprs 2).all fun e => simplify (simplify e) == simplify e
-- true
#eval ((allExprs 2).filter fun e =>
  !sameResult (eval sampleEnv (simplifyUnsafe e)) (eval sampleEnv e)).length
-- 2392
#eval ((allExprs 1).find? fun e =>
  !sameResult (eval sampleEnv (simplifyUnsafe e)) (eval sampleEnv e)).map Expr.render
-- some "(0 * z)"
```

En cada nivel se parte de las expresiones del nivel anterior y se añaden las cuatro operaciones entre cada par: con 5 hojas hay 5 + 4 · 5² = 105 expresiones de profundidad a lo sumo 1, y 105 + 4 · 105² = 44 205 de profundidad a lo sumo 2. `allExprs` es recursiva estructural sobre la profundidad, y el bloque `Id.run do` ocupa una de sus alternativas. `List.toArray` y `Array.toList` convierten entre las dos colecciones.

Las tres propiedades se cumplen para las 44 205 expresiones, y 2 392 de ellas delatan a `simplifyUnsafe`; `find?` encuentra una de las más pequeñas sin que nadie haya tenido que pensar en ella. Eso es lo que se gana: no depender de la imaginación de quien escribe las muestras. Lo que sigue sin cubrir es casi todo. Solo hay tres números y dos variables, un único entorno, y ninguna expresión de profundidad 3, de las que con estas hojas hay más de siete mil millones. La comprobación exhaustiva hasta un tamaño da mucha confianza y ninguna certeza.

## Ejercicio 13.7

```lean
def evalNeg (env : Env) : NegExpr → Except EvalError Int
  | .num value => .ok value
  | .var name =>
    match env name with
    | some value => .ok value
    | none => .error (.unboundVar name)
  | .neg operand => do
    let x ← evalNeg env operand
    return -x
```

El resto de `evalNeg` es el de `eval`, con el otro nombre. El compilador no necesita ninguna instrucción nueva:

```lean
def compileNeg : NegExpr → List Instr
  | .num value => [.push value]
  | .var name => [.load name]
  | .neg operand => [.push 0] ++ compileNeg operand ++ [.sub]
```

En el analizador, las cinco funciones se copian cambiando los nombres y el tipo del árbol, y la única alternativa nueva está en los factores:

```lean
  partial def parseNegFactor : List Token → Except ParseError (NegExpr × List Token)
    | .num value :: rest => .ok (.num value, rest)
    | .ident name :: rest => .ok (.var name, rest)
    | .minus :: rest => do
      let (operand, rest) ← parseNegFactor rest
      return (.neg operand, rest)
    | .lparen :: rest => do
      let (inner, rest) ← parseNegExpr rest
      match rest with
      | .rparen :: rest => return (inner, rest)
      | _ => throw .missingParen
    | token :: _ => .error (.unexpectedToken token)
    | [] => .error .unexpectedEnd
```

Un menos al principio de un factor se aplica a *otro factor*, y no a una expresión entera: por eso `-x * 2` es `(-x) * 2`. Y `- - x` funciona sin más, porque la llamada es recursiva. El menos de dos operandos no se confunde con este, porque lo consume `parseNegExprRest` cuando viene *después* de un término; en `2 - -3`, el primer menos es de esa función y el segundo, de `parseNegFactor`.

```lean
  partial def parseNegExpr (tokens : List Token) : Except ParseError (NegExpr × List Token) := do
    let (first, rest) ← parseNegTerm tokens
    parseNegExprRest first rest

  partial def parseNegExprRest (left : NegExpr) :
      List Token → Except ParseError (NegExpr × List Token)
    | .plus :: rest => do
      let (right, rest) ← parseNegTerm rest
      parseNegExprRest (.add left right) rest
    | .minus :: rest => do
      let (right, rest) ← parseNegTerm rest
      parseNegExprRest (.sub left right) rest
    | tokens => .ok (left, tokens)

  partial def parseNegTerm (tokens : List Token) : Except ParseError (NegExpr × List Token) := do
    let (first, rest) ← parseNegFactor tokens
    parseNegTermRest first rest

  partial def parseNegTermRest (left : NegExpr) :
      List Token → Except ParseError (NegExpr × List Token)
    | .star :: rest => do
      let (right, rest) ← parseNegFactor rest
      parseNegTermRest (.mul left right) rest
    | .slash :: rest => do
      let (right, rest) ← parseNegFactor rest
      parseNegTermRest (.div left right) rest
    | tokens => .ok (left, tokens)

  partial def parseNegFactor : List Token → Except ParseError (NegExpr × List Token)
    | .num value :: rest => .ok (.num value, rest)
    | .ident name :: rest => .ok (.var name, rest)
    | .minus :: rest => do
      let (operand, rest) ← parseNegFactor rest
      return (.neg operand, rest)
    | .lparen :: rest => do
      let (inner, rest) ← parseNegExpr rest
      match rest with
      | .rparen :: rest => return (inner, rest)
      | _ => throw .missingParen
    | token :: _ => .error (.unexpectedToken token)
    | [] => .error .unexpectedEnd
end

def parseNeg (text : String) : Except ParseError NegExpr := do
  let tokens ← tokenize text
  let (e, rest) ← parseNegExpr tokens
  match rest with
  | [] => return e
  | token :: _ => throw (.trailing token)

def showParseNeg (text : String) : String :=
  match parseNeg text with
  | .ok e => e.render
  | .error err => s!"error: {err}"

#eval showParseNeg "-3"              -- "(-3)"
#eval showParseNeg "-x * 2"          -- "((-x) * 2)"
#eval showParseNeg "2 - -3"          -- "(2 - (-3))"
#eval showParseNeg "- - x"           -- "(-(-x))"
#eval showParseNeg "-(1 + 2) / y"    -- "((-(1 + 2)) / y)"
#eval showParseNeg "2 -"             -- "error: la expresión está incompleta"

#eval (parseNeg "-x * 2 - -3").map (evalNeg sampleEnv)
-- Except.ok (Except.ok (-7))
#eval (parseNeg "-x * 2 - -3").map (fun e => showCode (compileNeg e))
-- Except.ok "push 0; load x; sub; push 2; mul; push 0; push 3; sub; sub"
#eval (parseNeg "-x * 2 - -3").map (fun e => run sampleEnv (compileNeg e) [])
-- Except.ok (Except.ok [-7])
#eval (parseNeg "-(1 / 0)").map (evalNeg sampleEnv)
-- Except.ok (Except.error (Evaluator.EvalError.divByZero))
```

Sobre la alternativa corta, leer `-e` como `.sub (.num 0) e` sin tocar `Expr`: se gana casi todo. No hay que escribir un evaluador ni un compilador nuevos, y las cinco propiedades de la sección 13.8 siguen valiendo sin volver a comprobarlas, porque hablan de `Expr`, `eval`, `simplify` y `compile`, que no han cambiado. Cuando esas propiedades sean teoremas, el argumento pesará mucho: cada constructor nuevo es un caso nuevo en cada demostración. Se pierde fidelidad: el árbol ya no recuerda que el usuario escribió `-x`, y `render` mostrará `(0 - x)`. Para una calculadora no importa. Para una herramienta que tenga que reescribir el texto del usuario, sí.

## Ejercicio 13.8

La solución completa está en `codigo/Cap13_SolucionModulo.lean`, en un espacio de nombres propio, `EvaluatorMod`. Conviene separar los cambios en dos grupos.

**Los que Lean pide.** Al añadir el constructor a `Expr`, cada función definida por casos sobre `Expr` deja de ser exhaustiva, y Lean lo dice con `Missing cases` en `render`, `evalOrZero`, `eval`, `simplify` y `compile`. El constructor, y las alternativas de `eval`, `simplify` y `compile`:

```lean
  | mod (left right : Expr)
```

```lean
  | .mod left right => do
    let x ← eval env left
    let y ← eval env right
    if y = 0 then throw .divByZero else return x % y
```

```lean
  | .mod left right => mkMod (simplify left) (simplify right)
```

```lean
  | .mod left right => compile left ++ compile right ++ [.mod]
```

`compile` necesita además la instrucción `mod` en `Instr`, y al añadirla se queja `Instr.text`. `simplify` puede usar un constructor inteligente como el de la división, que no pliega cuando el divisor es cero:

```lean
def mkMod (a b : Expr) : Expr :=
  match a, b with
  | .num x, .num y => if y = 0 then .mod (.num x) (.num y) else .num (x % y)
  | _, _ => .mod a b
```

**Los que Lean no pide.** Estos son los peligrosos: el programa compila sin ellos, y funciona mal. Están en `symbol?`, en `parseTermRest` y en `step`:

```lean
  | '%' => some .percent
```

```lean
    | .percent :: rest => do
      let (right, rest) ← parseFactor rest
      parseTermRest (.mod left right) rest
```

```lean
  | .mod, y :: x :: rest => if y = 0 then .error .divByZero else .ok ((x % y) :: rest)
```

El token `percent` hay que añadirlo a `Token` y a `Token.text`, que sí avisa. Pero `symbol?` termina con `| _ => none`, y sin la línea nueva el carácter `%` seguiría siendo «no válido». `parseTermRest` termina con `| tokens => .ok (left, tokens)`, y sin la alternativa nueva `17 % 5` daría el error de que sobra `%`. El caso de `step` es el peor. Su última alternativa, `| _, _ => .error .stackUnderflow`, se tragaría la instrucción `mod` sin que nadie lo notara al compilar. Y el fallo se esconde bien: con `--pila`, la línea `17 % 5` seguiría respondiendo `2`, porque `simplify` pliega la operación antes de que llegue a la máquina. Haría falta una variable para verlo: tras `x = 17`, la línea `x % 5` responde `2` sin `--pila` y «la pila no tiene bastantes valores» con ella.

La lección es sobre los comodines. Una alternativa `| _ =>` es cómoda hoy y silenciosa mañana: renuncia a la ayuda que la exhaustividad da cuando el tipo crece. Y enlaza con la sección 13.8: con `%` añadido a medias, la propiedad «los dos caminos coinciden» sería falsa, y solo la descubriría una muestra que usara `%`.

```lean
#eval showParse "2 + 17 % 5 * 3"       -- "(2 + ((17 % 5) * 3))"
#eval showSimplified "x + 17 % 5"      -- "(x + 2)"
#eval showSimplified "x % (2 - 2)"     -- "(x % 0)"
#eval (parse "17 % 5").map (eval Env.empty)
-- Except.ok (Except.ok 2)
#eval (parse "2 + 17 % 5 * 3").map (evaluate false Env.empty)
-- Except.ok (Except.ok 8)
#eval (parse "2 + 17 % 5 * 3").map (evaluate true Env.empty)
-- Except.ok (Except.ok 8)
#eval (parse "1 % (2 - 2)").map (evaluate false Env.empty)
-- Except.ok (Except.error (EvaluatorMod.EvalError.divByZero))
#eval (parse "1 % (2 - 2)").map (evaluate true Env.empty)
-- Except.ok (Except.error (EvaluatorMod.EvalError.divByZero))
#eval (parse "x % y").map (fun e => showCode (compile e))
-- Except.ok "load x; load y; mod"
```

Para probarlo como programa, lleva los cambios a los tres módulos de tu proyecto y ejecuta la sesión del enunciado, con y sin `--pila`.
