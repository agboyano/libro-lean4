# Capítulo 3 — Soluciones de los ejercicios
# Comprobar con:  mypy --strict codigo/cap03_soluciones.py  &&  pyright codigo/cap03_soluciones.py

from collections.abc import Callable

# --- Ejercicio 3.5 ---


def flip_curried[A, B, C](f: Callable[[A], Callable[[B], C]]) -> Callable[[B], Callable[[A], C]]:
    return lambda y: lambda x: f(x)(y)


def apply_to[A, B](x: A) -> Callable[[Callable[[A], B]], B]:
    return lambda f: f(x)


def share[A, B, C](f: Callable[[A], Callable[[B], C]]) -> Callable[[Callable[[A], B]], Callable[[A], C]]:
    return lambda g: lambda x: f(x)(g(x))


def repeat(s: str) -> Callable[[int], str]:
    return lambda n: s * n


def length(s: str) -> int:
    return len(s)


print(flip_curried(repeat)(3)("ab"))  # ababab
print(apply_to("hola")(length))  # 4
print(share(repeat)(length)("ab"))  # abab

# --- Ejercicio 3.8 ---

type SelfFn[B] = Callable[[SelfFn[B]], B]


def self_apply_rec[B](x: SelfFn[B]) -> B:
    return x(x)


def omega_int() -> int:
    return self_apply_rec(self_apply_rec)


def omega_fn() -> Callable[[bool], str]:
    return self_apply_rec(self_apply_rec)


# ERROR ESPERADO (al ejecutar, Python 3.13):
#   RecursionError: maximum recursion depth exceeded
#
# omega_int()
