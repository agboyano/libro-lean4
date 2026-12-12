"""Capítulo 13 — comparación con Python: el mismo árbol de sintaxis.

Comprobar con:  mypy --strict cap13.py && pyright cap13.py
Requiere Python 3.12 o posterior.
"""

from dataclasses import dataclass
from typing import assert_never


# --- 13.3 Comparación con Python y TypeScript ---

@dataclass(frozen=True)
class Num:
    value: int


@dataclass(frozen=True)
class Var:
    name: str


@dataclass(frozen=True)
class Add:
    left: "Expr"
    right: "Expr"


@dataclass(frozen=True)
class Div:
    left: "Expr"
    right: "Expr"


type Expr = Num | Var | Add | Div


def evaluate(env: dict[str, int], e: Expr) -> int:
    match e:
        case Num(value):
            return value
        case Var(name):
            return env[name]
        case Add(left, right):
            return evaluate(env, left) + evaluate(env, right)
        case Div(left, right):
            return evaluate(env, left) // evaluate(env, right)
        case _:
            assert_never(e)


SAMPLE: Expr = Add(Num(1), Div(Var("x"), Num(3)))

if __name__ == "__main__":
    print(evaluate({"x": 12}, SAMPLE))  # 5
    for env, e in [({}, SAMPLE), ({"x": 12}, Div(Num(1), Num(0)))]:
        try:
            print(evaluate(env, e))
        except (KeyError, ZeroDivisionError) as error:
            print(f"{type(error).__name__}: {error}")
    # KeyError: 'x'
    # ZeroDivisionError: integer division or modulo by zero
