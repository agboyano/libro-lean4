# Capítulo 9 — Recursión y totalidad (comparaciones con Python)
# Comprobar con:  mypy --strict cap09.py && pyright cap09.py
# Ejecutar con:   python3 cap09.py
# Requiere Python 3.12 o posterior.

import sys

# --- Motivación: una función que pasa el verificador y no responde ---


def half(n: int) -> int:
    if n == 0:
        return 0
    return 1 + half(n - 2)


print(half(6))  # 3

try:
    half(7)
except RecursionError as error:
    print(f"RecursionError: {error}")
    # RecursionError: maximum recursion depth exceeded

# --- 9.1 La solución habitual del factorial ---


def factorial(n: int) -> int:
    if n == 0:
        return 1
    return n * factorial(n - 1)


print(factorial(5))  # 120

try:
    factorial(-1)
except RecursionError as error:
    print(f"RecursionError: {error}")
    # RecursionError: maximum recursion depth exceeded

# --- 9.2 Tres maneras de sumar ---

print(sys.getrecursionlimit())  # 1000


def sum_to(n: int) -> int:
    if n == 0:
        return 0
    return n + sum_to(n - 1)


def sum_to_acc(n: int, acc: int = 0) -> int:
    if n == 0:
        return acc
    return sum_to_acc(n - 1, acc + n)


def sum_to_loop(n: int) -> int:
    acc = 0
    while n > 0:
        acc += n
        n -= 1
    return acc


print(sum_to(900))  # 405450

try:
    sum_to(10000)
except RecursionError as error:
    print(f"RecursionError: {error}")
    # RecursionError: maximum recursion depth exceeded

try:
    sum_to_acc(10000)
except RecursionError as error:
    print(f"RecursionError: {error}")
    # RecursionError: maximum recursion depth exceeded

print(sum_to_loop(10000000))  # 50000005000000

# --- 9.3 La división entre cero lanza una excepción ---

try:
    print(7 // 0)
except ZeroDivisionError as error:
    print(f"ZeroDivisionError: {error}")
    # ZeroDivisionError: integer division or modulo by zero
    # (desde Python 3.14 el texto es «division by zero»)
