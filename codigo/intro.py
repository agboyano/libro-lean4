# Introducción — Lo que un tipo no llega a decir
# Comprobar con:  mypy --strict codigo/intro.py  &&  pyright codigo/intro.py
# Ejecutar con:   python3 codigo/intro.py
# Requiere Python 3.12 o posterior.

# --- Un índice que no se sale ---


def nth(xs: list[int], i: int) -> int:
    return xs[i]


scores = [7, 9, 4]
print(nth(scores, 1))  # 9

try:
    print(nth(scores, 7))
except IndexError as error:
    print(f"IndexError: {error}")
    # IndexError: list index out of range

# --- Dos listas de la misma longitud ---


def dot(v: list[float], w: list[float]) -> float:
    return sum(x * y for x, y in zip(v, w))


print(dot([1.0, 2.0, 3.0], [4.0, 5.0, 6.0]))  # 32.0
print(dot([1.0, 2.0, 3.0], [4.0, 5.0]))  # 14.0

# --- Una ordenación que ordena ---


def sort(xs: list[int]) -> list[int]:
    return []


print(sort([3, 1, 2]))  # []

# --- Lo que falta ---


def sort_later(xs: list[int]) -> list[int]:
    raise NotImplementedError
