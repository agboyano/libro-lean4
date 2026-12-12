-- Las órdenes #eval del capítulo 13, fuera de los módulos de la biblioteca.
-- Ejecutar con:  lake lean Pruebas.lean
import Calculadora
open Evaluator

-- --- 13.2 `Expr` y un primer evaluador ---

#eval sample
-- Evaluator.Expr.add (Evaluator.Expr.num 1) (Evaluator.Expr.mul (Evaluator.Expr.var "x") (Evaluator.Expr.num 3))

#eval sample.render                                             -- "(1 + (x * 3))"
#eval (Expr.mul (.add (.num 1) (.var "x")) (.num 3)).render     -- "((1 + x) * 3)"

#eval sampleEnv "x"                -- some 5
#eval sampleEnv "z"                -- none
#eval (sampleEnv.set "x" 7) "x"    -- some 7

#eval evalOrZero sampleEnv sample    -- 16

#eval evalOrZero Env.empty sample                                         -- 1
#eval evalOrZero sampleEnv (.div (.num 7) (.sub (.var "y") (.num 2)))     -- 0

-- --- 13.3 Errores con `Except` ---

#eval eval sampleEnv sample
-- Except.ok 16
#eval eval Env.empty sample
-- Except.error (Evaluator.EvalError.unboundVar "x")
#eval eval sampleEnv (.div (.num 7) (.sub (.var "y") (.num 2)))
-- Except.error (Evaluator.EvalError.divByZero)
#eval eval sampleEnv (.div (.num (-7)) (.var "y"))
-- Except.ok (-4)
#eval eval Env.empty (.add (.div (.num 1) (.num 0)) (.var "z"))
-- Except.error (Evaluator.EvalError.divByZero)
#eval eval Env.empty (.add (.var "z") (.div (.num 1) (.num 0)))
-- Except.error (Evaluator.EvalError.unboundVar "z")

-- --- 13.4 Analizador léxico ---

#eval tokenize "12 + x1"
-- Except.ok [Evaluator.Token.num 12, Evaluator.Token.plus, Evaluator.Token.ident "x1"]
#eval (tokenize "total=(a+b)/ 2").map (fun tokens => tokens.map Token.text)
-- Except.ok ["total", "=", "(", "a", "+", "b", ")", "/", "2"]
#eval (tokenize "2x").map (fun tokens => tokens.map Token.text)
-- Except.ok ["2", "x"]
#eval tokenize "precio = 3 $"
-- Except.error (Evaluator.ParseError.unexpectedChar '$' 12)

-- --- 13.5 Analizador sintáctico ---

#eval parse "1 + x * 3"
-- Except.ok (Evaluator.Expr.add
--   (Evaluator.Expr.num 1)
--   (Evaluator.Expr.mul (Evaluator.Expr.var "x") (Evaluator.Expr.num 3)))

#eval showParse "1 + x * 3"        -- "(1 + (x * 3))"
#eval showParse "(1 + x) * 3"      -- "((1 + x) * 3)"
#eval showParse "10 - 4 - 3"       -- "((10 - 4) - 3)"
#eval showParse "a / b / c * d"    -- "(((a / b) / c) * d)"
#eval showParse "((7))"            -- "7"

#eval showParse "1 +"        -- "error: la expresión está incompleta"
#eval showParse "(1 + 2"     -- "error: falta un paréntesis de cierre"
#eval showParse "1 + * 2"    -- "error: esperaba un número, una variable o «(», y encuentro «*»"
#eval showParse "2x"         -- "error: sobra «x» y lo que le sigue"
#eval showParse "2 # 3"      -- "error: carácter «#» no válido en la columna 3"
#eval showParse "-3"         -- "error: esperaba un número, una variable o «(», y encuentro «-»"

#print parseExpr
-- opaque Evaluator.parseExpr : List Token → Except ParseError (Expr × List Token)

#eval parseLine "x = 3 + 4"
-- Except.ok (Evaluator.Command.assign "x" (Evaluator.Expr.add (Evaluator.Expr.num 3) (Evaluator.Expr.num 4)))
#eval parseLine "x + 1 = 3"
-- Except.error (Evaluator.ParseError.trailing (Evaluator.Token.equals))

-- --- 13.6 Simplificador y máquina de pila ---

def showSimplified (text : String) : String :=
  match parse text with
  | .ok e => (simplify e).render
  | .error err => s!"error: {err}"

#eval showSimplified "2 * 3 + x"                -- "(6 + x)"
#eval showSimplified "x + (5 - 5)"              -- "x"
#eval showSimplified "1 * (x + 0) * (4 / 2)"    -- "(x * 2)"

#eval showSimplified "x * (7 / (3 - 3))"    -- "(x * (7 / 0))"
#eval showSimplified "x * 0"                -- "(x * 0)"
#eval showSimplified "x - x"                -- "(x - x)"

#eval eval Env.empty (.mul (.var "x") (.num 0))
-- Except.error (Evaluator.EvalError.unboundVar "x")
#eval eval Env.empty (.num 0)
-- Except.ok 0

#eval showCode (compile sample)
-- "push 1; load x; push 3; mul; add"

#eval run sampleEnv (compile sample) []
-- Except.ok [16]
#eval run sampleEnv (compile sample) [100, 200]
-- Except.ok [16, 100, 200]
#eval run sampleEnv [.push 10, .push 4, .sub] []
-- Except.ok [6]
#eval run sampleEnv [.push 1, .add] []
-- Except.error (Evaluator.EvalError.stackUnderflow)

#eval evalCompiled sampleEnv sample
-- Except.ok 16
#eval evalCompiled Env.empty sample
-- Except.error (Evaluator.EvalError.unboundVar "x")

-- --- 13.8 Qué querríamos demostrar ---

def sameResult (r s : Except EvalError Int) : Bool :=
  match r, s with
  | .ok a, .ok b => a == b
  | .error first, .error second => first == second
  | _, _ => false

def sampleTexts : List String :=
  ["1 + x * 3", "(x - y) * (x + y)", "x / (y - 2)", "2 * 3 + 0 * z",
   "1 * (x + 0) - 7 / 2", "z / 0", "(1 / 0) * 0", "x - x", "((x))", "10 - 4 - 3"]

def holdsForSamples (property : Expr → Bool) : Bool :=
  sampleTexts.all fun text =>
    match parse text with
    | .ok e => property e
    | .error _ => false

#eval holdsForSamples fun e => sameResult (eval sampleEnv (simplify e)) (eval sampleEnv e)
-- true
#eval holdsForSamples fun e =>
  match run sampleEnv (compile e) [100, 200], eval sampleEnv e with
  | .ok stack, .ok value => stack == [value, 100, 200]
  | .error first, .error second => first == second
  | _, _ => false
-- true
#eval holdsForSamples fun e => sameResult (evalCompiled sampleEnv e) (eval sampleEnv e)
-- true
#eval holdsForSamples fun e => !sameResult (eval sampleEnv e) (.error .stackUnderflow)
-- true
#eval holdsForSamples fun e =>
  match eval sampleEnv e with
  | .ok value => evalOrZero sampleEnv e == value
  | .error _ => true
-- true

#eval holdsForSamples fun e => simplify (simplify e) == simplify e
-- true
#eval holdsForSamples fun e =>
  match parse e.render with
  | .ok again => again == e
  | .error _ => false
-- true

#eval parse (Expr.num (-3)).render
-- Except.error (Evaluator.ParseError.unexpectedToken (Evaluator.Token.minus))
