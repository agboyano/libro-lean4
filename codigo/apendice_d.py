# Apéndice D — Chuleta de Lean como lenguaje (lado Python)
# Comprobar con:  mypy --strict codigo/apendice_d.py  &&  pyright codigo/apendice_d.py
# Requiere Python 3.12 o posterior.

from collections.abc import Callable
from dataclasses import dataclass, replace
from typing import Protocol, assert_never

# --- D.1 Definiciones y funciones ---

limit: int = 100


def add(a: int, b: int) -> int:
    return a + b


increment: Callable[[int], int] = lambda n: n + 1


def add_curried(a: int) -> Callable[[int], int]:
    return lambda b: a + b


add_three = add_curried(3)

# --- D.2 Definiciones locales y condicionales ---


def hypotenuse_squared(a: int, b: int) -> int:
    a2 = a * a
    b2 = b * b
    return a2 + b2


def sign(n: int) -> str:
    return "negativo" if n < 0 else "cero" if n == 0 else "positivo"


# --- D.3 Estructuras ---


@dataclass(frozen=True)
class Point:
    x: float
    y: float


origin = Point(x=0.0, y=0.0)
moved = replace(origin, x=3.0)

# --- D.4 Tipos suma y coincidencia de patrones ---


@dataclass(frozen=True)
class Circle:
    radius: float


@dataclass(frozen=True)
class Rectangle:
    width: float
    height: float


type Shape = Circle | Rectangle


def area(s: Shape) -> float:
    match s:
        case Circle(radius):
            return 3.14159 * radius * radius
        case Rectangle(width, height):
            return width * height
        case _:
            assert_never(s)


# --- D.5 Recursión ---


def factorial(n: int) -> int:
    return 1 if n == 0 else n * factorial(n - 1)


# --- D.6 Genéricos ---


def swap[A, B](p: tuple[A, B]) -> tuple[B, A]:
    return (p[1], p[0])


# --- D.7 Valores que pueden faltar ---


def first[A](xs: list[A]) -> A | None:
    return xs[0] if xs else None


def first_or[A](xs: list[A], fallback: A) -> A:
    x = first(xs)
    return fallback if x is None else x


# --- D.8 Listas y funciones de orden superior ---

numbers = [1, 2, 3, 4]
doubled = [2 * n for n in numbers]
evens = [n for n in numbers if n % 2 == 0]
total = sum(numbers)

# --- D.9 Clases de tipos ---


class Describable(Protocol):
    def describe(self) -> str: ...


@dataclass(frozen=True)
class Dog:
    name: str

    def describe(self) -> str:
        return f"perro {self.name}"


def announce(x: Describable) -> str:
    return "Aquí hay un " + x.describe()


# --- D.10 Efectos ---


def main() -> None:
    name = input()
    print(f"Hola, {name}")
