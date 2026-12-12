# Capítulo 8 — Datos: estructuras, tipos inductivos y coincidencia de patrones
# Comparaciones con Python de las secciones «Motivación», 8.1, 8.2, 8.3 y 8.5.
# Comprobar con:  mypy --strict codigo/cap08.py   y   pyright codigo/cap08.py
# Requiere Python 3.12 o posterior.

import math
from dataclasses import dataclass, replace
from enum import Enum, auto

# --- Motivación: datos que no deberían existir ---


@dataclass
class LooseShape:
    kind: str
    radius: float | None = None
    width: float | None = None
    height: float | None = None


def loose_area(s: LooseShape) -> float:
    if s.kind == "circle":
        assert s.radius is not None
        return 3.14159 * s.radius * s.radius
    if s.kind == "rectangle":
        assert s.width is not None and s.height is not None
        return s.width * s.height
    raise ValueError(f"figura desconocida: {s.kind}")


ok = LooseShape("circle", radius=1.0)
no_radius = LooseShape("circle")
typo = LooseShape("cirle", radius=1.0)
mixed = LooseShape("circle", radius=1.0, width=5.0)

print(loose_area(ok))  # 3.14159

# ERROR ESPERADO (al ejecutar, Python 3.13):
#   AssertionError
#
# print(loose_area(no_radius))

# ERROR ESPERADO (al ejecutar, Python 3.13):
#   ValueError: figura desconocida: cirle
#
# print(loose_area(typo))

# --- 8.1 Estructuras ---


@dataclass(frozen=True)
class Point:
    x: float
    y: float


corner = Point(x=3.0, y=4.0)
shifted = replace(corner, x=0.0)

print(corner.x)  # 3.0
print(shifted)  # Point(x=0.0, y=4.0)
print(corner)  # Point(x=3.0, y=4.0)
print(corner == Point(3.0, 4.0))  # True

# ERROR ESPERADO (mypy 2.3.1):
#   error: Property "x" defined in "Point" is read-only  [misc]
#
# corner.x = 0.0

# --- 8.2 Enumeraciones ---


class Direction(Enum):
    NORTH = auto()
    EAST = auto()
    SOUTH = auto()
    WEST = auto()


def turn_right(d: Direction) -> Direction:
    match d:
        case Direction.NORTH:
            return Direction.EAST
        case Direction.EAST:
            return Direction.SOUTH
        case Direction.SOUTH:
            return Direction.WEST
        case Direction.WEST:
            return Direction.NORTH


print(turn_right(Direction.NORTH))  # Direction.EAST

# --- 8.3 Tipos suma con datos ---


@dataclass(frozen=True)
class Circle:
    radius: float


@dataclass(frozen=True)
class Rectangle:
    width: float
    height: float


@dataclass(frozen=True)
class Triangle:
    a: float
    b: float
    c: float


type Shape = Circle | Rectangle | Triangle


def area(s: Shape) -> float:
    match s:
        case Circle(radius=r):
            return 3.14159 * r * r
        case Rectangle(width=w, height=h):
            return w * h
        case Triangle(a=a, b=b, c=c):
            p = (a + b + c) / 2
            return math.sqrt(p * (p - a) * (p - b) * (p - c))


print(area(Rectangle(0.8, 2.0)))  # 1.6
print(area(Triangle(3.0, 4.0, 5.0)))  # 6.0

# ERROR ESPERADO (mypy 2.3.1):
#   error: Missing return statement  [return]
#
# def is_round(s: Shape) -> bool:
#     match s:
#         case Circle():
#             return True

# --- 8.5 Tipos recursivos ---


@dataclass(frozen=True)
class Leaf:
    pass


@dataclass(frozen=True)
class Node:
    left: "Tree"
    value: int
    right: "Tree"


type Tree = Leaf | Node

small_tree: Tree = Node(Node(Leaf(), 1, Leaf()), 2, Node(Leaf(), 3, Leaf()))


def root_or(t: Tree, fallback: int) -> int:
    match t:
        case Leaf():
            return fallback
        case Node(value=v):
            return v


print(root_or(small_tree, 0))  # 2
