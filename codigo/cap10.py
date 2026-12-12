# Capítulo 10 — Polimorfismo y funciones de orden superior (comparaciones con Python)
# Comprobar con:  mypy --strict cap10.py && pyright cap10.py
# Ejecutar con:   python3 cap10.py
# Requiere Python 3.12 o posterior.

from collections.abc import Callable
from functools import reduce

# --- 10.1 Funciones genéricas ---


def identity[A](x: A) -> A:
    return x


def twice[A](f: Callable[[A], A], x: A) -> A:
    return f(f(x))


def compose[A, B, C](f: Callable[[A], B], g: Callable[[B], C]) -> Callable[[A], C]:
    def composed(x: A) -> C:
        return g(f(x))

    return composed


def add_three(n: int) -> int:
    return n + 3


def double(n: int) -> int:
    return n * 2


print(identity(5))  # 5
print(twice(add_three, 10))  # 16
print(compose(len, double)("hola"))  # 8

# --- 10.2 `T | None` frente a `Option` ---


def head[A](xs: list[A]) -> A | None:
    if len(xs) == 0:
        return None
    return xs[0]


print(head([1, 2, 3]))  # 1

# ERROR ESPERADO (mypy 2.3.1):
#   error: Unsupported operand types for + ("None" and "int")  [operator]
#   note: Left operand is of type "int | None"
# ERROR ESPERADO (pyright 1.1.414):
#   error: Operator "+" not supported for "None" (reportOptionalOperand)
#
# print(head([1, 2, 3]) + 1)

readings: list[int | None] = [None, 21, 19]
no_readings: list[int | None] = []

print(head(readings))  # None
print(head(no_readings))  # None

# --- 10.2 Pares ---


def div_mod(n: int, d: int) -> tuple[int, int]:
    return (n // d, n % d)


quotient, remainder = div_mod(17, 5)
print(quotient, remainder)  # 3 2

# --- 10.4 Funciones de orden superior ---


def add(acc: int, n: int) -> int:
    return acc + n


odd_squares = [n**2 for n in range(10) if n % 2 == 1]

print(odd_squares)  # [1, 9, 25, 49, 81]
print(reduce(add, odd_squares, 0))  # 165

# --- 10.5 Acceso a una posición ---

scores = [7, 9, 4, 10]

try:
    print(scores[7])
except IndexError as error:
    print(f"IndexError: {error}")
    # IndexError: list index out of range

# --- 10.6 Ordenar con una función como argumento ---

print(sorted(["luna", "sol", "estrella", "mar"], key=len))
# ['sol', 'mar', 'luna', 'estrella']
