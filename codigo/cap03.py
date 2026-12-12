# Capítulo 3 — El cálculo lambda simplemente tipado
# Comprobar con:  mypy --strict codigo/cap03.py  &&  pyright codigo/cap03.py
# Requiere Python 3.12 o posterior.

from collections.abc import Callable
from dataclasses import dataclass
from typing import Any

# --- 3.1 Funciones anónimas ---


def add_one(x: int) -> int:
    return x + 1


print(add_one(2))  # 3
print((lambda x: x + 1)(2))  # 3

add: Callable[[int, int], int] = lambda x, y: x + y
add_curried: Callable[[int], Callable[[int], int]] = lambda x: lambda y: x + y

print(add(2, 3))  # 5
print(add_curried(2)(3))  # 5

add_two = add_curried(2)
print(add_two(10))  # 12


def add_nested(x: int) -> Callable[[int], int]:
    def inner(y: int) -> int:
        return x + y

    return inner


# --- 3.2 Sintaxis, ligadura y sustitución ---

y = 10
add_y: Callable[[int], int] = lambda x: x + y

print(add_y(1))  # 11

const_fn: Callable[[int], Callable[[int], int]] = lambda x: lambda y: x

print(const_fn(y)(99))  # 10

# --- 3.3 β-reducción y formas normales ---

self_apply: Any = lambda x: x(x)

# ERROR ESPERADO (al ejecutar, Python 3.13):
#   RecursionError: maximum recursion depth exceeded
#
# self_apply(self_apply)

# --- 3.4 Tipos simples y reglas de tipado ---


def pick_left_curried[A](x: A) -> Callable[[A], A]:
    return lambda y: x


def pick_right_curried[A](x: A) -> Callable[[A], A]:
    return lambda y: y


print(pick_left_curried("a")("b"))  # a
print(pick_right_curried("a")("b"))  # b

# ERROR ESPERADO (mypy 2.3.1):
#   error: Argument 1 has incompatible type "Callable[[A], B]"; expected "A"  [arg-type]
#
# def self_apply_typed[A, B](x: Callable[[A], B]) -> B:
#     return x(x)


# --- 3.5 Productos, sumas, unit y vacío ---


@dataclass(frozen=True)
class Left[A]:
    value: A


@dataclass(frozen=True)
class Right[B]:
    value: B


def case_of[A, B, C](s: Left[A] | Right[B], f: Callable[[A], C], g: Callable[[B], C]) -> C:
    match s:
        case Left(value=x):
            return f(x)
        case Right(value=y):
            return g(y)


def successor(n: int) -> int:
    return n + 1


def length(s: str) -> int:
    return len(s)


print(case_of(Left(3), successor, length))  # 4
print(case_of(Right("adiós"), successor, length))  # 5
