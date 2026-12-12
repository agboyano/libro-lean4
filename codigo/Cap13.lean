-- Capítulo 13 — Mini-proyecto: un evaluador de expresiones como programa completo
-- Comprobar con:  lake build   (desde la carpeta codigo/)
--            o:   lake lean Cap13.lean   (para ver la salida de #eval y #print)
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- Todo lo puro del capítulo está aquí, dentro de `namespace Evaluator`, en el orden
-- del texto. Los capítulos 23 y 24 lo reutilizan con `import Cap13`.
--   · El programa (sección 13.7) está en `Cap13Main.lean`:
--       lake -q exe cap13 < cap13-sesion.txt
--       lake -q exe cap13 --pila < cap13-sesion.txt
--   · La carpeta `cap13-calculadora/` contiene este mismo código repartido en
--     módulos, como propone la sección 13.1; es un proyecto de Lake aparte:
--       cd cap13-calculadora && lake exe calculadora < sesion.txt
--
-- Este archivo se genera a partir del texto con `revision/cap13-generar.py`.
-- Los bloques que fallan a propósito van comentados, tras la marca ERROR ESPERADO
-- y el mensaje real del compilador.
--
-- En el proyecto del lector, el archivo raíz `Calculadora.lean` contiene (sección 13.1):
-- import Calculadora.Expr
-- import Calculadora.Parser
-- import Calculadora.Machine

namespace Evaluator

-- --- 13.2 `Expr` y un primer evaluador ---

inductive Expr where
  | num (value : Int)
  | var (name : String)
  | add (left right : Expr)
  | sub (left right : Expr)
  | mul (left right : Expr)
  | div (left right : Expr)
deriving Repr, BEq

-- 1 + x * 3
def sample : Expr := .add (.num 1) (.mul (.var "x") (.num 3))

#eval sample
-- Evaluator.Expr.add (Evaluator.Expr.num 1) (Evaluator.Expr.mul (Evaluator.Expr.var "x") (Evaluator.Expr.num 3))

def Expr.render : Expr → String
  | .num value => toString value
  | .var name => name
  | .add left right => s!"({left.render} + {right.render})"
  | .sub left right => s!"({left.render} - {right.render})"
  | .mul left right => s!"({left.render} * {right.render})"
  | .div left right => s!"({left.render} / {right.render})"

#eval sample.render                                             -- "(1 + (x * 3))"
#eval (Expr.mul (.add (.num 1) (.var "x")) (.num 3)).render     -- "((1 + x) * 3)"

def Env : Type := String → Option Int

def Env.empty : Env := fun _ => none

def Env.set (env : Env) (name : String) (value : Int) : Env :=
  fun other => if other = name then some value else env other

def sampleEnv : Env := (Env.empty.set "x" 5).set "y" 2

#eval sampleEnv "x"                -- some 5
#eval sampleEnv "z"                -- none
#eval (sampleEnv.set "x" 7) "x"    -- some 7

-- ERROR ESPERADO: un entorno es una función, y no se puede mostrar.
-- #eval sampleEnv
--   error: could not synthesize a `Repr` or `ToString` instance for type
--     Env

def evalOrZero (env : Env) : Expr → Int
  | .num value => value
  | .var name => (env name).getD 0
  | .add left right => evalOrZero env left + evalOrZero env right
  | .sub left right => evalOrZero env left - evalOrZero env right
  | .mul left right => evalOrZero env left * evalOrZero env right
  | .div left right => evalOrZero env left / evalOrZero env right

#eval evalOrZero sampleEnv sample    -- 16

#eval evalOrZero Env.empty sample                                         -- 1
#eval evalOrZero sampleEnv (.div (.num 7) (.sub (.var "y") (.num 2)))     -- 0

-- --- 13.3 Errores con `Except` ---

inductive EvalError where
  | divByZero
  | unboundVar (name : String)
  | stackUnderflow
deriving Repr, BEq

def EvalError.message : EvalError → String
  | .divByZero => "división entre cero"
  | .unboundVar name => s!"la variable «{name}» no está definida"
  | .stackUnderflow => "la pila no tiene bastantes valores"

instance : ToString EvalError where
  toString := EvalError.message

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
  | .sub left right => do
    let x ← eval env left
    let y ← eval env right
    return x - y
  | .mul left right => do
    let x ← eval env left
    let y ← eval env right
    return x * y
  | .div left right => do
    let x ← eval env left
    let y ← eval env right
    if y = 0 then throw .divByZero else return x / y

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

inductive Token where
  | num (value : Nat)
  | ident (name : String)
  | plus
  | minus
  | star
  | slash
  | lparen
  | rparen
  | equals
deriving Repr, BEq

def Token.text : Token → String
  | .num value => toString value
  | .ident name => name
  | .plus => "+"
  | .minus => "-"
  | .star => "*"
  | .slash => "/"
  | .lparen => "("
  | .rparen => ")"
  | .equals => "="

inductive ParseError where
  | unexpectedChar (c : Char) (column : Nat)
  | unexpectedToken (token : Token)
  | unexpectedEnd
  | missingParen
  | trailing (token : Token)
deriving Repr, BEq, Inhabited

def ParseError.message : ParseError → String
  | .unexpectedChar c column => s!"carácter «{c}» no válido en la columna {column}"
  | .unexpectedToken token => s!"esperaba un número, una variable o «(», y encuentro «{token.text}»"
  | .unexpectedEnd => "la expresión está incompleta"
  | .missingParen => "falta un paréntesis de cierre"
  | .trailing token => s!"sobra «{token.text}» y lo que le sigue"

instance : ToString ParseError where
  toString := ParseError.message

def symbol? : Char → Option Token
  | '+' => some .plus
  | '-' => some .minus
  | '*' => some .star
  | '/' => some .slash
  | '(' => some .lparen
  | ')' => some .rparen
  | '=' => some .equals
  | _ => none

inductive Pending where
  | nothing
  | number (value : Nat)
  | word (reversed : List Char)

def Pending.flush : Pending → List Token
  | .nothing => []
  | .number value => [.num value]
  | .word reversed => [.ident (String.ofList reversed.reverse)]

def digitValue (c : Char) : Nat := c.toNat - '0'.toNat

def lexStep (pending : Pending) (c : Char) : Option (List Token × Pending) :=
  if c.isDigit then
    match pending with
    | .nothing => some ([], .number (digitValue c))
    | .number value => some ([], .number (10 * value + digitValue c))
    | .word reversed => some ([], .word (c :: reversed))
  else if c.isAlpha then
    match pending with
    | .word reversed => some ([], .word (c :: reversed))
    | _ => some (pending.flush, .word [c])
  else if c.isWhitespace then
    some (pending.flush, .nothing)
  else
    match symbol? c with
    | some token => some (pending.flush ++ [token], .nothing)
    | none => none

def tokenizeFrom (column : Nat) (pending : Pending) : List Char → Except ParseError (List Token)
  | [] => .ok pending.flush
  | c :: rest =>
    match lexStep pending c with
    | none => .error (.unexpectedChar c column)
    | some (finished, next) => do
      let tokens ← tokenizeFrom (column + 1) next rest
      return finished ++ tokens

def tokenize (text : String) : Except ParseError (List Token) :=
  tokenizeFrom 1 .nothing text.toList

#eval tokenize "12 + x1"
-- Except.ok [Evaluator.Token.num 12, Evaluator.Token.plus, Evaluator.Token.ident "x1"]
#eval (tokenize "total=(a+b)/ 2").map (fun tokens => tokens.map Token.text)
-- Except.ok ["total", "=", "(", "a", "+", "b", ")", "/", "2"]
#eval (tokenize "2x").map (fun tokens => tokens.map Token.text)
-- Except.ok ["2", "x"]
#eval tokenize "precio = 3 $"
-- Except.error (Evaluator.ParseError.unexpectedChar '$' 12)

-- --- 13.5 Analizador sintáctico ---

mutual
  partial def parseExpr (tokens : List Token) : Except ParseError (Expr × List Token) := do
    let (first, rest) ← parseTerm tokens
    parseExprRest first rest

  partial def parseExprRest (left : Expr) : List Token → Except ParseError (Expr × List Token)
    | .plus :: rest => do
      let (right, rest) ← parseTerm rest
      parseExprRest (.add left right) rest
    | .minus :: rest => do
      let (right, rest) ← parseTerm rest
      parseExprRest (.sub left right) rest
    | tokens => .ok (left, tokens)

  partial def parseTerm (tokens : List Token) : Except ParseError (Expr × List Token) := do
    let (first, rest) ← parseFactor tokens
    parseTermRest first rest

  partial def parseTermRest (left : Expr) : List Token → Except ParseError (Expr × List Token)
    | .star :: rest => do
      let (right, rest) ← parseFactor rest
      parseTermRest (.mul left right) rest
    | .slash :: rest => do
      let (right, rest) ← parseFactor rest
      parseTermRest (.div left right) rest
    | tokens => .ok (left, tokens)

  partial def parseFactor : List Token → Except ParseError (Expr × List Token)
    | .num value :: rest => .ok (.num value, rest)
    | .ident name :: rest => .ok (.var name, rest)
    | .lparen :: rest => do
      let (inner, rest) ← parseExpr rest
      match rest with
      | .rparen :: rest => return (inner, rest)
      | _ => throw .missingParen
    | token :: _ => .error (.unexpectedToken token)
    | [] => .error .unexpectedEnd
end

-- ERROR ESPERADO: sin `partial` en las cinco funciones, Lean no encuentra
-- la manera de justificar la terminación (el mensaje sigue con una tabla):
--   error: fail to show termination for
--     Evaluator.parseExpr
--     Evaluator.parseExprRest
--     Evaluator.parseTerm
--     Evaluator.parseTermRest
--     Evaluator.parseFactor
--   with errors
--   failed to infer structural recursion:
--
-- ERROR ESPERADO: sin `Inhabited` en el `deriving` de `ParseError`:
--   error: failed to compile 'partial' definition `Evaluator.parseExpr`, could not prove that the type
--     List Token → Except ParseError (Expr × List Token)
--   is nonempty.

def parseAll (tokens : List Token) : Except ParseError Expr := do
  let (e, rest) ← parseExpr tokens
  match rest with
  | [] => return e
  | token :: _ => throw (.trailing token)

def parse (text : String) : Except ParseError Expr := do
  let tokens ← tokenize text
  parseAll tokens

#eval parse "1 + x * 3"
-- Except.ok (Evaluator.Expr.add
--   (Evaluator.Expr.num 1)
--   (Evaluator.Expr.mul (Evaluator.Expr.var "x") (Evaluator.Expr.num 3)))

def showParse (text : String) : String :=
  match parse text with
  | .ok e => e.render
  | .error err => s!"error: {err}"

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

inductive Command where
  | assign (name : String) (value : Expr)
  | compute (e : Expr)
deriving Repr

def parseCommand : List Token → Except ParseError Command
  | .ident name :: .equals :: rest => do
    let value ← parseAll rest
    return .assign name value
  | tokens => do
    let e ← parseAll tokens
    return .compute e

def parseLine (line : String) : Except ParseError Command := do
  let tokens ← tokenize line
  parseCommand tokens

#eval parseLine "x = 3 + 4"
-- Except.ok (Evaluator.Command.assign "x" (Evaluator.Expr.add (Evaluator.Expr.num 3) (Evaluator.Expr.num 4)))
#eval parseLine "x + 1 = 3"
-- Except.error (Evaluator.ParseError.trailing (Evaluator.Token.equals))

-- --- 13.6 Simplificador y máquina de pila ---

def mkAdd (a b : Expr) : Expr :=
  match a, b with
  | .num x, .num y => .num (x + y)
  | .num x, e => if x = 0 then e else .add (.num x) e
  | e, .num y => if y = 0 then e else .add e (.num y)
  | _, _ => .add a b

def mkSub (a b : Expr) : Expr :=
  match a, b with
  | .num x, .num y => .num (x - y)
  | _, _ => .sub a b

def mkMul (a b : Expr) : Expr :=
  match a, b with
  | .num x, .num y => .num (x * y)
  | .num x, e => if x = 1 then e else .mul (.num x) e
  | e, .num y => if y = 1 then e else .mul e (.num y)
  | _, _ => .mul a b

def mkDiv (a b : Expr) : Expr :=
  match a, b with
  | .num x, .num y => if y = 0 then .div (.num x) (.num y) else .num (x / y)
  | _, _ => .div a b

def simplify : Expr → Expr
  | .num value => .num value
  | .var name => .var name
  | .add left right => mkAdd (simplify left) (simplify right)
  | .sub left right => mkSub (simplify left) (simplify right)
  | .mul left right => mkMul (simplify left) (simplify right)
  | .div left right => mkDiv (simplify left) (simplify right)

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

inductive Instr where
  | push (value : Int)
  | load (name : String)
  | add
  | sub
  | mul
  | div
deriving Repr, BEq

def compile : Expr → List Instr
  | .num value => [.push value]
  | .var name => [.load name]
  | .add left right => compile left ++ compile right ++ [.add]
  | .sub left right => compile left ++ compile right ++ [.sub]
  | .mul left right => compile left ++ compile right ++ [.mul]
  | .div left right => compile left ++ compile right ++ [.div]

def Instr.text : Instr → String
  | .push value => s!"push {value}"
  | .load name => s!"load {name}"
  | .add => "add"
  | .sub => "sub"
  | .mul => "mul"
  | .div => "div"

def showCode (code : List Instr) : String :=
  "; ".intercalate (code.map Instr.text)

#eval showCode (compile sample)
-- "push 1; load x; push 3; mul; add"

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

#eval run sampleEnv (compile sample) []
-- Except.ok [16]
#eval run sampleEnv (compile sample) [100, 200]
-- Except.ok [16, 100, 200]
#eval run sampleEnv [.push 10, .push 4, .sub] []
-- Except.ok [6]
#eval run sampleEnv [.push 1, .add] []
-- Except.error (Evaluator.EvalError.stackUnderflow)

def evalCompiled (env : Env) (e : Expr) : Except EvalError Int := do
  let stack ← run env (compile e) []
  match stack with
  | [result] => return result
  | _ => throw .stackUnderflow

#eval evalCompiled sampleEnv sample
-- Except.ok 16
#eval evalCompiled Env.empty sample
-- Except.error (Evaluator.EvalError.unboundVar "x")

def evaluate (useMachine : Bool) (env : Env) (e : Expr) : Except EvalError Int :=
  if useMachine then evalCompiled env (simplify e) else eval env e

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

end Evaluator
