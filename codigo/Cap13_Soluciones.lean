-- Capítulo 13 — Soluciones de los ejercicios
-- Comprobar con:  lake -q lean Cap13_Soluciones.lean   (desde la carpeta codigo/)
-- Requiere la toolchain leanprover/lean4:v4.36.0.
-- La solución del ejercicio 13.8 está en `Cap13_SolucionModulo.lean`.
import Cap13

namespace Evaluator

-- --- Ejercicio 13.1 ---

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

-- --- Ejercicio 13.2 ---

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

#eval holdsForSamples fun e => (compile e).length == e.size    -- true
#eval holdsForSamples fun e => (simplify e).size ≤ e.size      -- true

-- --- Ejercicio 13.3 ---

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

-- --- Ejercicio 13.4 ---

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

-- z - z, que no vale 0: falla
#eval eval sampleEnv (.sub (.var "z") (.var "z"))
-- Except.error (Evaluator.EvalError.unboundVar "z")

-- 0 / (x - x), que no vale 0: falla
#eval eval sampleEnv (.div (.num 0) (.sub (.var "x") (.var "x")))
-- Except.error (Evaluator.EvalError.divByZero)

-- (x - x) / (x - x), que no vale 1: falla
#eval eval sampleEnv (.div (.sub (.var "x") (.var "x")) (.sub (.var "x") (.var "x")))
-- Except.error (Evaluator.EvalError.divByZero)

-- --- Ejercicio 13.5 ---

inductive LetExpr where
  | num (value : Int)
  | var (name : String)
  | add (left right : LetExpr)
  | mul (left right : LetExpr)
  | letIn (name : String) (value body : LetExpr)
deriving Repr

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

-- --- Ejercicio 13.6 ---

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

-- --- Ejercicio 13.7 ---

inductive NegExpr where
  | num (value : Int)
  | var (name : String)
  | neg (operand : NegExpr)
  | add (left right : NegExpr)
  | sub (left right : NegExpr)
  | mul (left right : NegExpr)
  | div (left right : NegExpr)
deriving Repr, BEq

def NegExpr.render : NegExpr → String
  | .num value => toString value
  | .var name => name
  | .neg operand => s!"(-{operand.render})"
  | .add left right => s!"({left.render} + {right.render})"
  | .sub left right => s!"({left.render} - {right.render})"
  | .mul left right => s!"({left.render} * {right.render})"
  | .div left right => s!"({left.render} / {right.render})"

def evalNeg (env : Env) : NegExpr → Except EvalError Int
  | .num value => .ok value
  | .var name =>
    match env name with
    | some value => .ok value
    | none => .error (.unboundVar name)
  | .neg operand => do
    let x ← evalNeg env operand
    return -x
  | .add left right => do
    let x ← evalNeg env left
    let y ← evalNeg env right
    return x + y
  | .sub left right => do
    let x ← evalNeg env left
    let y ← evalNeg env right
    return x - y
  | .mul left right => do
    let x ← evalNeg env left
    let y ← evalNeg env right
    return x * y
  | .div left right => do
    let x ← evalNeg env left
    let y ← evalNeg env right
    if y = 0 then throw .divByZero else return x / y

def compileNeg : NegExpr → List Instr
  | .num value => [.push value]
  | .var name => [.load name]
  | .neg operand => [.push 0] ++ compileNeg operand ++ [.sub]
  | .add left right => compileNeg left ++ compileNeg right ++ [.add]
  | .sub left right => compileNeg left ++ compileNeg right ++ [.sub]
  | .mul left right => compileNeg left ++ compileNeg right ++ [.mul]
  | .div left right => compileNeg left ++ compileNeg right ++ [.div]

mutual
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

end Evaluator
