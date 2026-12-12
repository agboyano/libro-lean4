# Capítulo 3 — Plantillas de los ejercicios
# Sustituye cada `raise NotImplementedError` por una implementación honrada:
# sin `raise`, sin bucles infinitos y sin recursión que no termine
# (salvo en el ejercicio 3.8, que trata precisamente de eso).
# Comprobar con:  mypy --strict codigo/cap03_ejercicios.py

from collections.abc import Callable

# --- Ejercicio 3.5 ---


def flip_curried[A, B, C](f: Callable[[A], Callable[[B], C]]) -> Callable[[B], Callable[[A], C]]:
    raise NotImplementedError


def apply_to[A, B](x: A) -> Callable[[Callable[[A], B]], B]:
    raise NotImplementedError


def share[A, B, C](f: Callable[[A], Callable[[B], C]]) -> Callable[[Callable[[A], B]], Callable[[A], C]]:
    raise NotImplementedError


# --- Ejercicio 3.8 ---

type SelfFn[B] = Callable[[SelfFn[B]], B]


def self_apply_rec[B](x: SelfFn[B]) -> B:
    raise NotImplementedError


def omega_int() -> int:
    raise NotImplementedError
