-- Capítulo 13 — Solución del ejercicio 13.8: el operador `%`
-- Es una copia de las definiciones de `Cap13.lean` (sin sus #eval) con los cambios
-- que pide el ejercicio, en otro espacio de nombres para no chocar con `Evaluator`.
-- Busca `mod`, `percent` y `%` para ver los lugares tocados.
-- Comprobar con:  lake lean Cap13_SolucionModulo.lean   (desde la carpeta codigo/)

namespace EvaluatorMod

-- --- 13.2 `Expr` y un primer evaluador (con `%`) ---

inductive Expr where
  | num (value : Int)
  | var (name : String)
  | add (left right : Expr)
  | sub (left right : Expr)
  | mul (left right : Expr)
  | div (left right : Expr)
  | mod (left right : Expr)
deriving Repr, BEq

-- 1 + x * 3
def sample : Expr := .add (.num 1) (.mul (.var "x") (.num 3))

def Expr.render : Expr → String
  | .num value => toString value
  | .var name => name
  | .add left right => s!"({left.render} + {right.render})"
  | .sub left right => s!"({left.render} - {right.render})"
  | .mul left right => s!"({left.render} * {right.render})"
  | .div left right => s!"({left.render} / {right.render})"
  | .mod left right => s!"({left.render} % {right.render})"

def Env : Type := String → Option Int

def Env.empty : Env := fun _ => none

def Env.set (env : Env) (name : String) (value : Int) : Env :=
  fun other => if other = name then some value else env other

def sampleEnv : Env := (Env.empty.set "x" 5).set "y" 2

def evalOrZero (env : Env) : Expr → Int
  | .num value => value
  | .var name => (env name).getD 0
  | .add left right => evalOrZero env left + evalOrZero env right
  | .sub left right => evalOrZero env left - evalOrZero env right
  | .mul left right => evalOrZero env left * evalOrZero env right
  | .div left right => evalOrZero env left / evalOrZero env right
  | .mod left right => evalOrZero env left % evalOrZero env right

-- --- 13.3 Errores con `Except` (con `%`) ---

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
  | .mod left right => do
    let x ← eval env left
    let y ← eval env right
    if y = 0 then throw .divByZero else return x % y

-- --- 13.4 Analizador léxico (con `%`) ---

inductive Token where
  | num (value : Nat)
  | ident (name : String)
  | plus
  | minus
  | star
  | slash
  | percent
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
  | .percent => "%"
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
  | '%' => some .percent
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

-- --- 13.5 Analizador sintáctico (con `%`) ---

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
    | .percent :: rest => do
      let (right, rest) ← parseFactor rest
      parseTermRest (.mod left right) rest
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

def parseAll (tokens : List Token) : Except ParseError Expr := do
  let (e, rest) ← parseExpr tokens
  match rest with
  | [] => return e
  | token :: _ => throw (.trailing token)

def parse (text : String) : Except ParseError Expr := do
  let tokens ← tokenize text
  parseAll tokens

def showParse (text : String) : String :=
  match parse text with
  | .ok e => e.render
  | .error err => s!"error: {err}"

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

-- --- 13.6 Simplificador y máquina de pila (con `%`) ---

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

def mkMod (a b : Expr) : Expr :=
  match a, b with
  | .num x, .num y => if y = 0 then .mod (.num x) (.num y) else .num (x % y)
  | _, _ => .mod a b

def simplify : Expr → Expr
  | .num value => .num value
  | .var name => .var name
  | .add left right => mkAdd (simplify left) (simplify right)
  | .sub left right => mkSub (simplify left) (simplify right)
  | .mul left right => mkMul (simplify left) (simplify right)
  | .div left right => mkDiv (simplify left) (simplify right)
  | .mod left right => mkMod (simplify left) (simplify right)

def showSimplified (text : String) : String :=
  match parse text with
  | .ok e => (simplify e).render
  | .error err => s!"error: {err}"

inductive Instr where
  | push (value : Int)
  | load (name : String)
  | add
  | sub
  | mul
  | div
  | mod
deriving Repr, BEq

def compile : Expr → List Instr
  | .num value => [.push value]
  | .var name => [.load name]
  | .add left right => compile left ++ compile right ++ [.add]
  | .sub left right => compile left ++ compile right ++ [.sub]
  | .mul left right => compile left ++ compile right ++ [.mul]
  | .div left right => compile left ++ compile right ++ [.div]
  | .mod left right => compile left ++ compile right ++ [.mod]

def Instr.text : Instr → String
  | .push value => s!"push {value}"
  | .load name => s!"load {name}"
  | .add => "add"
  | .sub => "sub"
  | .mul => "mul"
  | .div => "div"
  | .mod => "mod"

def showCode (code : List Instr) : String :=
  "; ".intercalate (code.map Instr.text)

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
  | .mod, y :: x :: rest => if y = 0 then .error .divByZero else .ok ((x % y) :: rest)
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

end EvaluatorMod
