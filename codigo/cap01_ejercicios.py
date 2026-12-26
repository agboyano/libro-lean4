# Capítulo 1 — Plantillas de los ejercicios
# Sustituye cada `raise NotImplementedError` por una implementación honrada:
# sin `raise`, sin bucles infinitos y sin recursión que no termine.
# Comprobar con:  mypy --strict codigo/cap01_ejercicios.py

from collections.abc import Callable
from typing import Never

# --- Ejercicio 1.2 ---


def second[A, B](p: tuple[A, B]) -> B:
    raise NotImplementedError


def duplicate[A](a: A) -> tuple[A, A]:
    raise NotImplementedError


def assoc[A, B, C](p: tuple[tuple[A, B], C]) -> tuple[A, tuple[B, C]]:
    raise NotImplementedError


# --- Ejercicio 1.4 ---


def apply[A, B](f: Callable[[A], B], a: A) -> B:
    raise NotImplementedError


def flip[A, B, C](f: Callable[[A, B], C]) -> Callable[[B, A], C]:
    raise NotImplementedError


def pair_with[A, B, C](f: Callable[[A], B], g: Callable[[A], C]) -> Callable[[A], tuple[B, C]]:
    raise NotImplementedError


# --- Ejercicio 1.8 ---


def n_times[A](n: int, f: Callable[[A], A], a: A) -> A:
    raise NotImplementedError


# --- Ejercicio 1.9 ---


def from_never(x: Never) -> str:
    raise NotImplementedError
