# Capítulo 5 — Lógica intuicionista y lógica clásica
# Comprobar con:  mypy --strict codigo/cap05.py  &&  pyright codigo/cap05.py
# Requiere Python 3.12 o posterior.

from collections.abc import Callable
from dataclasses import dataclass
from typing import Never, assert_never

# --- Definiciones del capítulo 4 que este capítulo reutiliza ---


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


# --- 5.1 El intento fallido, analizado ---

type ExcludedMiddle[A] = Either[A, Not[A]]

# El intento de la sección 4.5, repetido aquí para analizarlo.
# ERROR ESPERADO (mypy 2.3.1; pyright 1.1.414 señala la misma línea):
#   error: Argument 1 to "absurd" has incompatible type "A"; expected "Never"  [arg-type]
#
# def excluded_middle[A]() -> Either[A, Not[A]]:
#     def not_a(a: A) -> Never:
#         absurd(a)
#
#     return Right(not_a)

# --- 5.2 Lo que significa «o» para un intuicionista ---

em_int: ExcludedMiddle[int] = Left(0)
em_never: ExcludedMiddle[Never] = Right(absurd)


def decide_even(n: int) -> Either[int, int]:
    half, rest = divmod(n, 2)
    if rest == 0:
        return Left(half)  # n == 2 * half
    return Right(half)  # n == 2 * half + 1


print(decide_even(10))  # Left(value=5)
print(decide_even(7))  # Right(value=3)

# --- 5.3 Qué sí es demostrable ---


def double_negation_intro[A](a: A) -> Not[Not[A]]:
    def nn_a(not_a: Not[A]) -> Never:
        not_a(a)

    return nn_a


def triple_negation[A](nnn_a: Not[Not[Not[A]]]) -> Not[A]:
    return contrapositive(double_negation_intro, nnn_a)


# ERROR ESPERADO (mypy 2.3.1; pyright 1.1.414 señala la misma línea):
#   error: Argument 1 to "absurd" has incompatible type "A"; expected "Never"  [arg-type]
#
# def double_negation_elim[A](nn_a: Not[Not[A]]) -> A:
#     def not_a(a: A) -> Never:
#         absurd(a)
#
#     return absurd(nn_a(not_a))


def not_not_excluded_middle[A](k: Not[ExcludedMiddle[A]]) -> Never:
    def not_a(a: A) -> Never:
        k(Left(a))

    k(Right(not_a))


# --- 5.4 Tercero excluido, doble negación y ley de Peirce ---

type DoubleNegationElim[A] = Callable[[Not[Not[A]]], A]
type Peirce[A, B] = Callable[[Callable[[Callable[[A], B]], A]], A]


def dne_from_em[A](em: ExcludedMiddle[A], nn_a: Not[Not[A]]) -> A:
    match em:
        case Left(value=a):
            return a
        case Right(value=not_a):
            return absurd(nn_a(not_a))
        case _:
            assert_never(em)


def em_from_dne[A](dne: DoubleNegationElim[ExcludedMiddle[A]]) -> ExcludedMiddle[A]:
    return dne(not_not_excluded_middle)


def peirce_from_em[A, B](em: ExcludedMiddle[A], f: Callable[[Callable[[A], B]], A]) -> A:
    match em:
        case Left(value=a):
            return a
        case Right(value=not_a):

            def g(a: A) -> B:
                return absurd(not_a(a))

            return f(g)
        case _:
            assert_never(em)


def dne_from_peirce[A](peirce: Peirce[A, Never], nn_a: Not[Not[A]]) -> A:
    def f(not_a: Not[A]) -> A:
        return absurd(nn_a(not_a))

    return peirce(f)


# --- 5.5 Lo clásico como efecto de control ---
# ILUSTRACIÓN: call_cc usa excepciones, que el pacto de la Parte I prohíbe.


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


def first_negative(xs: list[int]) -> int | None:
    def search(k: Callable[[int | None], None]) -> int | None:
        for x in xs:
            if x < 0:
                k(x)
        return None

    return call_cc(search)


print(first_negative([3, -1, 4, -5]))  # -1
print(first_negative([3, 1, 4]))  # None


def with_excluded_middle[A, C](body: Callable[[ExcludedMiddle[A]], C]) -> C:
    def f(k: Not[C]) -> C:
        def not_a(a: A) -> Never:
            k(body(Left(a)))

        return body(Right(not_a))

    return call_cc(f)


def report(em: ExcludedMiddle[int]) -> str:
    match em:
        case Left(value=n):
            return f"hay un entero: {n}"
        case Right(value=not_int):
            print("me dicen que no hay enteros; pruebo con el 42")
            return absurd(not_int(42))
        case _:
            assert_never(em)


print(with_excluded_middle(report))
# me dicen que no hay enteros; pruebo con el 42
# hay un entero: 42
