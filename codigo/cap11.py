# Capítulo 11 — Clases de tipos (comparaciones con Python)
# Comprobar con:  mypy --strict cap11.py && pyright cap11.py
# Ejecutar con:   python3 cap11.py
# Requiere Python 3.12 o posterior.

from dataclasses import dataclass
from typing import Protocol, Self

# --- 11.7 Comparación con interfaces y protocolos ---

# Los operadores son métodos de la clase


@dataclass(frozen=True)
class Money:
    cents: int

    def __add__(self, other: "Money") -> "Money":
        return Money(self.cents + other.cents)

    def __lt__(self, other: "Money") -> bool:
        return self.cents < other.cents

    def __str__(self) -> str:
        return f"{self.cents // 100},{self.cents % 100:02d} €"

    def combine(self, other: "Money") -> "Money":
        return self + other


coffee = Money(150)
toast = Money(220)

print(coffee + toast)  # 3,70 €
print(coffee == Money(150))  # True
print(sorted([toast, coffee]))  # [Money(cents=150), Money(cents=220)]

# Un protocolo como requisito de una función genérica


class Combinable(Protocol):
    def combine(self, other: Self) -> Self: ...


def combine_all[T: Combinable](xs: list[T], empty: T) -> T:
    result = empty
    for x in xs:
        result = result.combine(x)
    return result


print(combine_all([coffee, toast], Money(0)))  # 3,70 €

# ERROR ESPERADO (mypy 2.3.1):
#   error: Value of type variable "T" of "combine_all" cannot be "int"  [type-var]
# ERROR ESPERADO (pyright 1.1.414), resumido:
#   error: Argument of type "list[int]" cannot be assigned to parameter "xs" of type "list[T@combine_all]"
#     "Literal[1]" is incompatible with protocol "Combinable"
#       "combine" is not present
#
# print(combine_all([1, 2, 3], 0))

# El valor inicial hay que darlo a mano: `sum`

bill: list[Money] = [coffee, toast]

print(sum(bill, Money(0)))  # 3,70 €

# ERROR ESPERADO (mypy 2.3.1):
#   error: Argument 1 to "sum" has incompatible type "list[Money]"; expected "Iterable[bool]"  [arg-type]
# Al ejecutar:
#   TypeError: unsupported operand type(s) for +: 'int' and 'Money'
#
# print(sum(bill))
