# Capítulo 5 — Soluciones de los ejercicios
# Comprobar con:  mypy --strict codigo/cap05_soluciones.py  &&  pyright codigo/cap05_soluciones.py

from collections.abc import Callable
from dataclasses import dataclass
from typing import Never, assert_never

# Definiciones de los capítulos 4 y 5 que usan los ejercicios.


@dataclass(frozen=True)
class Left[A]:
    value: A


@dataclass(frozen=True)
class Right[B]:
    value: B


type Either[A, B] = Left[A] | Right[B]
type Not[A] = Callable[[A], Never]


def absurd(x: Never) -> Never:
    assert_never(x)


def compose[A, B, C](f: Callable[[A], B], g: Callable[[B], C]) -> Callable[[A], C]:
    return lambda a: g(f(a))


def contrapositive[A, B](f: Callable[[A], B], not_b: Not[B]) -> Not[A]:
    return compose(f, not_b)


type ExcludedMiddle[A] = Either[A, Not[A]]
type DoubleNegationElim[A] = Callable[[Not[Not[A]]], A]
type Peirce[A, B] = Callable[[Callable[[Callable[[A], B]], A]], A]


def double_negation_intro[A](a: A) -> Not[Not[A]]:
    def nn_a(not_a: Not[A]) -> Never:
        not_a(a)

    return nn_a


def call_cc[A, B](f: Callable[[Callable[[A], B]], A]) -> A:
    class Escape(Exception):
        def __init__(self, value: A) -> None:
            self.value = value

    def k(a: A) -> B:
        raise Escape(a)

    try:
        return f(k)
    except Escape as escape:
        return escape.value


def with_excluded_middle[A, C](body: Callable[[ExcludedMiddle[A]], C]) -> C:
    def f(k: Not[C]) -> C:
        def not_a(a: A) -> Never:
            k(body(Left(a)))

        return body(Right(not_a))

    return call_cc(f)


# --- Ejercicio 5.2 ---


def em_unit() -> ExcludedMiddle[None]:
    return Left(None)


def em_contradiction[A]() -> ExcludedMiddle[tuple[A, Not[A]]]:
    def refute(p: tuple[A, Not[A]]) -> Never:
        p[1](p[0])

    return Right(refute)


def dne_never(nn: Not[Not[Never]]) -> Never:
    nn(absurd)


# --- Ejercicio 5.3 ---


def not_not_map[A, B](f: Callable[[A], B], nn_a: Not[Not[A]]) -> Not[Not[B]]:
    def nn_b(not_b: Not[B]) -> Never:
        nn_a(contrapositive(f, not_b))

    return nn_b


def not_not_dne[A](k: Not[DoubleNegationElim[A]]) -> Never:
    def dne(nn_a: Not[Not[A]]) -> A:
        def not_a(a: A) -> Never:
            def constant(_: Not[Not[A]]) -> A:
                return a

            k(constant)

        return absurd(nn_a(not_a))

    k(dne)


# --- Ejercicio 5.4 ---


def em_from_peirce[A](peirce: Peirce[ExcludedMiddle[A], Never]) -> ExcludedMiddle[A]:
    def f(k: Not[ExcludedMiddle[A]]) -> ExcludedMiddle[A]:
        def not_a(a: A) -> Never:
            k(Left(a))

        return Right(not_a)

    return peirce(f)


def peirce_from_dne[A, B](dne: DoubleNegationElim[A], f: Callable[[Callable[[A], B]], A]) -> A:
    def nn_a(not_a: Not[A]) -> Never:
        def g(a: A) -> B:
            return absurd(not_a(a))

        not_a(f(g))

    return dne(nn_a)


# --- Ejercicio 5.5 ---


def de_morgan_classical[A, B](em: ExcludedMiddle[A], not_and: Not[tuple[A, B]]) -> Either[Not[A], Not[B]]:
    match em:
        case Left(value=a):

            def not_b(b: B) -> Never:
                not_and((a, b))

            return Right(not_b)
        case Right(value=not_a):
            return Left(not_a)
        case _:
            assert_never(em)


def implies_to_or[A, B](em: ExcludedMiddle[A], f: Callable[[A], B]) -> Either[Not[A], B]:
    match em:
        case Left(value=a):
            return Right(f(a))
        case Right(value=not_a):
            return Left(not_a)
        case _:
            assert_never(em)


# --- Ejercicio 5.6 ---

type ContrapositiveConverse[A, B] = Callable[[Callable[[Not[B]], Not[A]]], Callable[[A], B]]


def contrapositive_converse[A, B](dne: DoubleNegationElim[B], f: Callable[[Not[B]], Not[A]], a: A) -> B:
    def nn_b(not_b: Not[B]) -> Never:
        f(not_b)(a)

    return dne(nn_b)


def dne_from_contrapositive_converse[B](cc: ContrapositiveConverse[Not[Not[B]], B]) -> DoubleNegationElim[B]:
    return cc(double_negation_intro)


# --- Ejercicio 5.7 ---


def guess(em: ExcludedMiddle[str]) -> int:
    match em:
        case Left(value=s):
            print("izquierda:", s)
            return len(s)
        case Right(value=not_str):
            print("derecha")
            return absurd(not_str("hola"))
        case _:
            assert_never(em)


print(with_excluded_middle(guess))
# derecha
# izquierda: hola
# 4


def keep(em: ExcludedMiddle[int]) -> ExcludedMiddle[int]:
    return em


kept = with_excluded_middle(keep)
print(kept)  # Right(value=<function with_excluded_middle.<locals>.f.<locals>.not_a at 0x...>)

# ERROR ESPERADO (al ejecutar, Python 3.13; excepción no capturada):
#   call_cc.<locals>.Escape: Left(value=42)
#
# match kept:
#     case Left(value=n):
#         print(n)
#     case Right(value=not_int):
#         not_int(42)
