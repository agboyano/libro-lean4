-- El simplificador y la máquina de pila (sección 13.6).
import Calculadora.Expr

namespace Evaluator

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

end Evaluator
