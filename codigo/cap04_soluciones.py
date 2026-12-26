# Capítulo 4 — Soluciones de los ejercicios
# Comprobar con:  mypy --strict codigo/cap04_soluciones.py  &&  pyright codigo/cap04_soluciones.py

from collections.abc import Callable
from dataclasses import dataclass
from typing import Never, assert_never

# Definiciones del capítulo que usan los ejercicios.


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


# --- Ejercicio 4.2 ---


def and_to_or[A, B](p: tuple[A, B]) -> Either[A, B]:
    return Left(p[0])


def and_to_or_right[A, B](p: tuple[A, B]) -> Either[A, B]:
    return Right(p[1])


def non_contradiction[A](p: tuple[A, Not[A]]) -> Never:
    p[1](p[0])


def double_negation_intro[A](a: A) -> Not[Not[A]]:
    return lambda not_a: not_a(a)


# --- Ejercicio 4.3 ---


def distribute[A, B, C](p: tuple[A, Either[B, C]]) -> Either[tuple[A, B], tuple[A, C]]:
    s = p[1]
    match s:
        case Left(value=b):
            return Left((p[0], b))
        case Right(value=c):
            return Right((p[0], c))
        case _:
            assert_never(s)


print(distribute((1, Left("uno"))))  # Left(value=(1, 'uno'))
print(distribute((1, Right(True))))  # Right(value=(1, True))

# --- Ejercicio 4.4 ---


def de_morgan[A, B](not_or: Not[Either[A, B]]) -> tuple[Not[A], Not[B]]:
    def not_a(a: A) -> Never:
        not_or(Left(a))

    def not_b(b: B) -> Never:
        not_or(Right(b))

    return (not_a, not_b)


def de_morgan_converse[A, B](p: tuple[Not[A], Not[B]]) -> Not[Either[A, B]]:
    def not_or(s: Either[A, B]) -> Never:
        match s:
            case Left(value=a):
                p[0](a)
            case Right(value=b):
                p[1](b)
            case _:
                assert_never(s)

    return not_or


# --- Ejercicio 4.6 ---


def same_side[A](s: Either[A, A], t: Either[A, A]) -> bool:
    match s:
        case Left():
            return isinstance(t, Left)
        case Right():
            return isinstance(t, Right)
        case _:
            assert_never(s)


print(same_side(Left(7), Right(7)))  # False
print(same_side(Right(7), Right(8)))  # True

# --- Ejercicio 4.8 ---


def triple_negation[A](nnn_a: Not[Not[Not[A]]]) -> Not[A]:
    def not_a(a: A) -> Never:
        def nn_a(n: Not[A]) -> Never:
            n(a)

        nnn_a(nn_a)

    return not_a


def triple_negation_again[A](nnn_a: Not[Not[Not[A]]]) -> Not[A]:
    return contrapositive(double_negation_intro, nnn_a)

# --- Ejercicio 4.10 ---
#
# AVISO (pyright), en `k_combinator`:
#   warning: TypeVar "B" appears only once in generic function signature


def k_combinator[A, B](a: A) -> Callable[[B], A]:
    return lambda b: a


def s_combinator[A, B, C](
    f: Callable[[A], Callable[[B], C]],
) -> Callable[[Callable[[A], B]], Callable[[A], C]]:
    return lambda g: lambda a: f(a)(g(a))


def skk[A](a: A) -> A:
    k1: Callable[[A], Callable[[Callable[[A], A]], A]] = k_combinator
    k2: Callable[[A], Callable[[A], A]] = k_combinator
    return s_combinator(k1)(k2)(a)


print(skk(7))  # 7
