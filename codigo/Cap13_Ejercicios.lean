-- Capítulo 13 — Ejercicios
-- Cada `sorry` es un hueco que debes sustituir por una expresión. Mientras
-- queden huecos, `lake build` y `lake -q lean Cap13_Ejercicios.lean` muestran el aviso
--   warning: declaration uses `sorry`
-- por cada declaración incompleta. Las órdenes `#eval` de comprobación están
-- comentadas porque Lean se niega a evaluar una definición con `sorry`:
-- quita los guiones cuando hayas rellenado el hueco.
-- Este archivo importa `Cap13`: tienes a mano todas las definiciones del capítulo.
-- El ejercicio 13.8 se hace en el proyecto `Calculadora` (carpeta `cap13-calculadora/`).
import Cap13

namespace Evaluator

-- --- Ejercicio 13.1 ---

#eval showParse "2 * 3 + 4"
#eval showParse "2 * (3 + 4)"
#eval showParse "8 / 4 / 2"
#eval showParse "a - b + c"
#eval showParse "2 + + 3"
#eval eval sampleEnv (.sub (.var "y") (.var "x"))
#eval eval sampleEnv (.div (.var "w") (.num 0))
#eval showSimplified "0 + (1 * x + 0)"
#eval showSimplified "(2 + 3) * (x - 0)"
#eval run sampleEnv [.push 2, .load "x", .sub, .push 3] []

-- --- Ejercicio 13.2 ---

def Expr.size : Expr → Nat := sorry

def Expr.vars : Expr → List String := sorry

def Expr.hasDiv : Expr → Bool := sorry

-- #eval sample.size                                        -- 5
-- #eval sample.vars                                        -- ["x"]
-- #eval sample.hasDiv                                      -- false
-- #eval (parse "(x - y) / (x + 1)").map Expr.vars          -- Except.ok ["x", "y", "x"]
-- #eval (parse "(x - y) / (x + 1)").map Expr.hasDiv        -- Except.ok true

-- --- Ejercicio 13.3 ---

def Expr.prettyAt (level : Nat) : Expr → String := sorry

def Expr.pretty (e : Expr) : String := e.prettyAt 1

-- #eval sample.pretty                                      -- "1 + x * 3"
-- #eval (parse "(1 + x) * 3").map Expr.pretty              -- Except.ok "(1 + x) * 3"
-- #eval (parse "10 - (4 - 3)").map Expr.pretty             -- Except.ok "10 - (4 - 3)"
-- #eval (parse "(10 - 4) - 3").map Expr.pretty             -- Except.ok "10 - 4 - 3"
-- #eval holdsForSamples fun e =>
--   match parse e.pretty with
--   | .ok again => again == e
--   | .error _ => false
-- -- true

-- --- Ejercicio 13.4 ---

def mkSubMore (a b : Expr) : Expr := sorry

def mkDivMore (a b : Expr) : Expr := sorry

def simplifyMore : Expr → Expr := sorry

-- #eval (parse "(x - 0) / 1 + (8 - 3)").map (fun e => (simplifyMore e).render)
-- -- Except.ok "(x + 5)"
-- #eval holdsForSamples fun e => sameResult (eval sampleEnv (simplifyMore e)) (eval sampleEnv e)
-- -- true

def mkMulUnsafe (a b : Expr) : Expr := sorry

def simplifyUnsafe : Expr → Expr := sorry

-- #eval holdsForSamples fun e => sameResult (eval sampleEnv (simplifyUnsafe e)) (eval sampleEnv e)
-- -- false

-- --- Ejercicio 13.5 ---

inductive LetExpr where
  | num (value : Int)
  | var (name : String)
  | add (left right : LetExpr)
  | mul (left right : LetExpr)
  | letIn (name : String) (value body : LetExpr)
deriving Repr

def evalLet (env : Env) : LetExpr → Except EvalError Int := sorry

-- -- let a = 2 + 3 in a * a
-- #eval evalLet Env.empty (.letIn "a" (.add (.num 2) (.num 3)) (.mul (.var "a") (.var "a")))
-- -- Except.ok 25
-- -- (let a = 1 in a) + a
-- #eval evalLet Env.empty (.add (.letIn "a" (.num 1) (.var "a")) (.var "a"))
-- -- Except.error (Evaluator.EvalError.unboundVar "a")

-- --- Ejercicio 13.6 ---

def leaves : List Expr := [.num 0, .num 1, .num 2, .var "x", .var "z"]

def allExprs : Nat → List Expr := sorry

-- #eval (allExprs 0).length    -- 5
-- #eval (allExprs 1).length    -- 105
-- #eval (allExprs 2).length    -- 44205
-- #eval (allExprs 2).all fun e => sameResult (eval sampleEnv (simplify e)) (eval sampleEnv e)
-- -- true
-- #eval (allExprs 2).all fun e => sameResult (evalCompiled sampleEnv e) (eval sampleEnv e)
-- -- true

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

def evalNeg (env : Env) : NegExpr → Except EvalError Int := sorry

def compileNeg : NegExpr → List Instr := sorry

-- Copia aquí el bloque `mutual` de la sección 13.5, cambia los nombres
-- (`parseNegExpr`, `parseNegFactor`…) y el tipo del árbol, y añade el caso nuevo.

def parseNeg (text : String) : Except ParseError NegExpr := sorry

-- def showParseNeg (text : String) : String :=
--   match parseNeg text with
--   | .ok e => e.render
--   | .error err => s!"error: {err}"
--
-- #eval showParseNeg "-x * 2"          -- "((-x) * 2)"
-- #eval showParseNeg "2 - -3"          -- "(2 - (-3))"
-- #eval showParseNeg "- - x"           -- "(-(-x))"
-- #eval showParseNeg "-(1 + 2) / y"    -- "((-(1 + 2)) / y)"
-- #eval (parseNeg "-x * 2 - -3").map (evalNeg sampleEnv)
-- -- Except.ok (Except.ok (-7))
-- #eval (parseNeg "-x * 2 - -3").map (fun e => run sampleEnv (compileNeg e) [])
-- -- Except.ok (Except.ok [-7])

end Evaluator
