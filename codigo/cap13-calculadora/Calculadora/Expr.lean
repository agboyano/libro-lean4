-- El árbol de sintaxis, el entorno y el evaluador (secciones 13.2 y 13.3).

namespace Evaluator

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

def Expr.render : Expr → String
  | .num value => toString value
  | .var name => name
  | .add left right => s!"({left.render} + {right.render})"
  | .sub left right => s!"({left.render} - {right.render})"
  | .mul left right => s!"({left.render} * {right.render})"
  | .div left right => s!"({left.render} / {right.render})"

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

end Evaluator
