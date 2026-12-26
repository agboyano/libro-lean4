# Capítulo 4 — Plantillas de los ejercicios
# Sustituye cada `raise NotImplementedError` por una implementación honrada:
# sin `raise`, sin bucles infinitos, sin recursión que no termine y sin
# `Any`, `cast` ni `# type: ignore`.
# Comprobar con:  mypy --strict codigo/cap04_ejercicios.py  &&  pyright codigo/cap04_ejercicios.py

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


# --- Ejercicio 4.2 ---


def and_to_or[A, B](p: tuple[A, B]) -> Either[A, B]:
    raise NotImplementedError


def non_contradiction[A](p: tuple[A, Not[A]]) -> Never:
    raise NotImplementedError


def double_negation_intro[A](a: A) -> Not[Not[A]]:
    raise NotImplementedError


# --- Ejercicio 4.3 ---


def distribute[A, B, C](p: tuple[A, Either[B, C]]) -> Either[tuple[A, B], tuple[A, C]]:
    raise NotImplementedError


# --- Ejercicio 4.4 ---


def de_morgan[A, B](not_or: Not[Either[A, B]]) -> tuple[Not[A], Not[B]]:
    raise NotImplementedError


def de_morgan_converse[A, B](p: tuple[Not[A], Not[B]]) -> Not[Either[A, B]]:
    raise NotImplementedError


# --- Ejercicio 4.6 ---


def same_side[A](s: Either[A, A], t: Either[A, A]) -> bool:
    raise NotImplementedError


# --- Ejercicio 4.8 ---


def triple_negation[A](nnn_a: Not[Not[Not[A]]]) -> Not[A]:
    raise NotImplementedError


# --- Ejercicio 4.10 ---
#
# AVISO (pyright), en `k_combinator`:
#   warning: TypeVar "B" appears only once in generic function signature


def k_combinator[A, B](a: A) -> Callable[[B], A]:
    raise NotImplementedError


def s_combinator[A, B, C](
    f: Callable[[A], Callable[[B], C]],
) -> Callable[[Callable[[A], B]], Callable[[A], C]]:
    raise NotImplementedError
