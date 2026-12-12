# Capítulo 7 — Expresiones, funciones y tipos básicos
# Comparaciones con Python de las secciones «Motivación», 7.3 y 7.4.
# Comprobar con:  mypy --strict codigo/cap07.py   y   pyright codigo/cap07.py
# Requiere Python 3.12 o posterior.

from collections.abc import Callable

# --- Motivación: ¿puedo sustituir? ---

counter = 0


def next_id() -> int:
    global counter
    counter += 1
    return counter


print(next_id() + next_id())  # 3
print(2 * next_id())  # 6

# --- 7.3 Funciones: currificación ---


def add(a: int, b: int) -> int:
    return a + b


def add_curried(a: int) -> Callable[[int], int]:
    return lambda b: a + b


add_three = add_curried(3)
print(add(3, 4))  # 7
print(add_curried(3)(4))  # 7
print(add_three(4))  # 7

# --- 7.4 El condicional como expresión ---


def describe(n: int, m: int) -> str:
    return "menor" if n < m else "mayor o igual"


print(describe(3, 5))  # menor

# --- 7.7 Datos citados en el texto sobre la aritmética de Python ---

print(7 // 2, 7 / 2)  # 3 3.5
print(-7 // 2, -7 % 2)  # -4 1
print(7 // -2, 7 % -2)  # -4 -1
print(0.1 + 0.2 == 0.3)  # False
print("Zebra" < "abeja")  # True
