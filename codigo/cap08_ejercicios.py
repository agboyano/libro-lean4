# Capítulo 8 — Ejercicios
# Enunciado del ejercicio 8.5: el modelo que hay que traducir a Lean.
# Comprobar con:  mypy --strict codigo/cap08_ejercicios.py   y   pyright codigo/cap08_ejercicios.py
# Requiere Python 3.12 o posterior.

from dataclasses import dataclass

# Ejercicio 8.5


@dataclass
class Payment:
    method: str  # "cash", "card" o "transfer"
    card_last_digits: int | None = None
    iban: str | None = None


def describe(p: Payment) -> str:
    if p.method == "cash":
        return "en efectivo"
    if p.method == "card":
        return f"con la tarjeta acabada en {p.card_last_digits}"
    if p.method == "transfer":
        return f"por transferencia desde {p.iban}"
    raise ValueError(p.method)


print(describe(Payment("card", card_last_digits=1234)))
# con la tarjeta acabada en 1234
print(describe(Payment("card")))
# con la tarjeta acabada en None
