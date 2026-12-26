# Capítulo 1 — Tipos habitados: la pregunta de Curry-Howard
# Comprobar con:  mypy --strict codigo/cap01.py  &&  pyright codigo/cap01.py
# Requiere Python 3.12 o posterior.

from collections.abc import Callable
from typing import Never

# --- 1.1 Una firma que solo admite una implementación ---


def swap_int_str(p: tuple[int, str]) -> tuple[str, int]:
    return ("hola", 42)


def swap[A, B](p: tuple[A, B]) -> tuple[B, A]:
    a, b = p
    return (b, a)


print(swap((1, "uno")))  # ('uno', 1)
print(swap((True, 2.5)))  # (2.5, True)

# ERROR ESPERADO (mypy 2.3.1):
#   error: Incompatible return value type
#          (got "tuple[A, B]", expected "tuple[B, A]")  [return-value]
#
# def swap_wrong[A, B](p: tuple[A, B]) -> tuple[B, A]:
#     return p


# --- 1.2 Tipos habitados y tipos vacíos ---

flag: bool = True  # bool tiene dos habitantes: True y False
nothing: None = None  # None tiene exactamente un habitante
pair: tuple[bool, bool] = (True, False)  # cuatro habitantes

# ERROR ESPERADO (mypy 2.3.1):
#   error: Incompatible types in assignment
#          (expression has type "int", variable has type "Never")  [assignment]
#
# x: Never = 0


def never_returns() -> Never:
    while True:
        pass


# --- 1.3 Leer una firma como un enunciado ---


def first[A, B](p: tuple[A, B]) -> A:
    return p[0]


def identity[A](a: A) -> A:
    return a


def compose[A, B, C](f: Callable[[A], B], g: Callable[[B], C]) -> Callable[[A], C]:
    def h(a: A) -> C:
        return g(f(a))

    return h


def length(s: str) -> int:
    return len(s)


def is_even(n: int) -> bool:
    return n % 2 == 0


has_even_length = compose(length, is_even)
print(has_even_length("hola"))  # True
print(has_even_length("adiós"))  # False

# --- 1.4 Tres firmas ---


# Varios habitantes: A y A implica A.
def pick_left[A](x: A, y: A) -> A:
    return x


def pick_right[A](x: A, y: A) -> A:
    return y


# Infinitos habitantes: (A -> A) y A implica A.
def zero_times[A](f: Callable[[A], A], a: A) -> A:
    return a


def once[A](f: Callable[[A], A], a: A) -> A:
    return f(a)


def twice[A](f: Callable[[A], A], a: A) -> A:
    return f(f(a))


# Ningún habitante: A -> B.
#
# ERROR ESPERADO (mypy 2.3.1), en la firma:
#   error: A function returning TypeVar should receive at least one argument
#          containing the same TypeVar  [type-var]
# AVISO (pyright):
#   warning: TypeVar "B" appears only once in generic function signature
#
# def impossible[A, B](a: A) -> B:
#     return a


# Ningún habitante: (A -> B) -> (B -> A).
#
# ERROR ESPERADO (mypy 2.3.1), primer intento:
#   error: Incompatible return value type (got "B", expected "A")  [return-value]
#
# def converse[A, B](f: Callable[[A], B]) -> Callable[[B], A]:
#     def g(b: B) -> A:
#         return b
#
#     return g
#
# ERROR ESPERADO (mypy 2.3.1), segundo intento:
#   error: Incompatible return value type (got "B", expected "A")  [return-value]
#   error: Argument 1 has incompatible type "B"; expected "A"  [arg-type]
#
# def converse[A, B](f: Callable[[A], B]) -> Callable[[B], A]:
#     def g(b: B) -> A:
#         return f(b)
#
#     return g


# El argumento del tipo vacío, con A = Never y B = None.
def to_none(x: Never) -> None:
    return None


# Para profundizar: una función genérica que no es paramétrica.
def pick_by_type[A](x: A, y: A) -> A:
    if isinstance(x, int):
        return x
    return y


# --- 1.5 Primera señal de alarma ---


def converse_raise[A, B](f: Callable[[A], B]) -> Callable[[B], A]:
    raise RuntimeError("no sé construir la función inversa")


def converse_loop[A, B](f: Callable[[A], B]) -> Callable[[B], A]:
    return converse_loop(f)
