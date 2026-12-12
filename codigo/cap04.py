# Capítulo 4 — La correspondencia
# Comprobar con:  mypy --strict codigo/cap04.py  &&  pyright codigo/cap04.py
# Requiere Python 3.12 o posterior.

from collections.abc import Callable
from dataclasses import dataclass
from typing import Any, Never, assert_never, cast

# --- 4.4 Implicación, conjunción y verdadero ---


def modus_ponens[A, B](f: Callable[[A], B], a: A) -> B:
    return f(a)


def swap[A, B](p: tuple[A, B]) -> tuple[B, A]:
    return (p[1], p[0])


def curry[A, B, C](f: Callable[[tuple[A, B]], C]) -> Callable[[A], Callable[[B], C]]:
    return lambda a: lambda b: f((a, b))


def uncurry[A, B, C](f: Callable[[A], Callable[[B], C]]) -> Callable[[tuple[A, B]], C]:
    return lambda p: f(p[0])(p[1])


def area(p: tuple[int, int]) -> int:
    return p[0] * p[1]


area_curried = curry(area)
print(area_curried(3)(4))  # 12
print(uncurry(area_curried)((3, 4)))  # 12


def compose[A, B, C](f: Callable[[A], B], g: Callable[[B], C]) -> Callable[[A], C]:
    return lambda a: g(f(a))


trivial: None = None

# --- 4.5 Disyunción, falso y negación ---


@dataclass(frozen=True)
class Left[A]:
    value: A


@dataclass(frozen=True)
class Right[B]:
    value: B


type Either[A, B] = Left[A] | Right[B]


def or_swap_untagged[A, B](s: A | B) -> B | A:
    return s


def side(s: Either[int, int]) -> str:
    match s:
        case Left():
            return "izquierda"
        case Right():
            return "derecha"


print(side(Left(7)))  # izquierda
print(side(Right(7)))  # derecha


def absurd(x: Never) -> Never:
    assert_never(x)


# ERROR ESPERADO (mypy 2.3.1):
#   error: A function returning TypeVar should receive at least one argument containing the same TypeVar  [type-var]
#
# def absurd[A](x: Never) -> A:
#     return x


def or_swap[A, B](s: Either[A, B]) -> Either[B, A]:
    match s:
        case Left(value=a):
            return Right(a)
        case Right(value=b):
            return Left(b)
        case _:
            assert_never(s)


# ERROR ESPERADO (mypy 2.3.1):
#   error: Argument 1 to "assert_never" has incompatible type "Right[B]"; expected "Never"  [arg-type]
#
# def or_swap_incomplete[A, B](s: Either[A, B]) -> Either[B, A]:
#     match s:
#         case Left(value=a):
#             return Right(a)
#         case _:
#             assert_never(s)

type Not[A] = Callable[[A], Never]


def contrapositive[A, B](f: Callable[[A], B], not_b: Not[B]) -> Not[A]:
    return compose(f, not_b)


def disjunctive_syllogism[A, B](s: Either[A, B], not_a: Not[A]) -> B:
    match s:
        case Left(value=a):
            return absurd(not_a(a))
        case Right(value=b):
            return b
        case _:
            assert_never(s)



# ERROR ESPERADO (mypy 2.3.1):
#   error: Argument 1 to "absurd" has incompatible type "A"; expected "Never"  [arg-type]
#
# def excluded_middle[A]() -> Either[A, Not[A]]:
#     def not_a(a: A) -> Never:
#         absurd(a)
#
#     return Right(not_a)

# --- 4.6 Limitaciones ---


def false_by_recursion() -> Never:
    false_by_recursion()


def false_by_exception() -> Never:
    raise RuntimeError("no hay ninguna prueba")


leak: Any = "no soy una prueba"
false_by_any: Never = leak

false_by_cast: Never = cast(Never, "yo tampoco")

false_by_ignore: Never = "ni yo"  # type: ignore[assignment]


def converse_fake[A, B](f: Callable[[A], B]) -> Callable[[B], A]:
    return absurd(false_by_cast)


# ERROR ESPERADO (al ejecutar, Python 3.13):
#   AssertionError: Expected code to be unreachable, but got: 'yo tampoco'
#
# converse_fake(len)

type SelfFn[B] = Callable[[SelfFn[B]], B]


def self_apply_rec[B](x: SelfFn[B]) -> B:
    return x(x)


def converse_omega[A, B](f: Callable[[A], B]) -> Callable[[B], A]:
    return self_apply_rec(self_apply_rec)


# ERROR ESPERADO (pyright 1.1.414; mypy 2.3.1 lo acepta sin errores):
#   error: Argument of type "A@excluded_middle" cannot be assigned to parameter "x" of type "Never" in function "absurd"
#
# def excluded_middle[A]() -> Either[A, Not[A]]:
#     return Right(lambda a: absurd(a))
