# Capítulo 1 — Soluciones de los ejercicios
# Comprobar con:  mypy --strict codigo/cap01_soluciones.py  &&  pyright codigo/cap01_soluciones.py

from collections.abc import Callable
from typing import Never, cast

# --- Ejercicio 1.2 ---


def second[A, B](p: tuple[A, B]) -> B:
    return p[1]


def duplicate[A](a: A) -> tuple[A, A]:
    return (a, a)


def assoc[A, B, C](p: tuple[tuple[A, B], C]) -> tuple[A, tuple[B, C]]:
    (a, b), c = p
    return (a, (b, c))


# --- Ejercicio 1.4 ---


def apply[A, B](f: Callable[[A], B], a: A) -> B:
    return f(a)


def flip[A, B, C](f: Callable[[A, B], C]) -> Callable[[B, A], C]:
    def g(b: B, a: A) -> C:
        return f(a, b)

    return g


def pair_with[A, B, C](f: Callable[[A], B], g: Callable[[A], C]) -> Callable[[A], tuple[B, C]]:
    def h(a: A) -> tuple[B, C]:
        return (f(a), g(a))

    return h


# --- Ejercicio 1.5 ---


def keep[A](p: tuple[A, A]) -> tuple[A, A]:
    return p


def exchange[A](p: tuple[A, A]) -> tuple[A, A]:
    return (p[1], p[0])


def both_left[A](p: tuple[A, A]) -> tuple[A, A]:
    return (p[0], p[0])


def both_right[A](p: tuple[A, A]) -> tuple[A, A]:
    return (p[1], p[1])


# --- Ejercicio 1.7 ---


def converse_cast[A, B](f: Callable[[A], B]) -> Callable[[B], A]:
    return cast(Callable[[B], A], f)


# --- Ejercicio 1.8 ---


def n_times[A](n: int, f: Callable[[A], A], a: A) -> A:
    result = a
    for _ in range(n):
        result = f(result)
    return result


def successor(k: int) -> int:
    return k + 1


print(n_times(0, successor, 0))  # 0
print(n_times(3, successor, 0))  # 3
print(n_times(7, successor, 0))  # 7


# --- Ejercicio 1.9 ---


def from_never(x: Never) -> str:
    return x
