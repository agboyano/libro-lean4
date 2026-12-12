-- Los analizadores léxico y sintáctico (secciones 13.4 y 13.5).
import Calculadora.Expr

namespace Evaluator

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

end Evaluator
