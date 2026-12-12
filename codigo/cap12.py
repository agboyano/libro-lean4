# Capítulo 12 — Efectos (comparaciones con Python)
# Comprobar con:  mypy --strict cap12.py && pyright cap12.py
# Ejecutar con:   python3 cap12.py
# Requiere Python 3.12 o posterior.

import asyncio

# --- 12.1 Encadenar fallos: la escalera que Python no necesita ---

MENU: dict[str, int] = {"café": 150, "tostada": 220, "zumo": 280}
STOCK: dict[str, int] = {"café": 40, "tostada": 3, "zumo": 0}


def cost_or_none(product: str, quantity_text: str) -> int | None:
    price = MENU.get(product)
    if price is None:
        return None
    if not quantity_text.isdecimal():
        return None
    quantity = int(quantity_text)
    available = STOCK.get(product)
    if available is None or quantity > available:
        return None
    return price * quantity


print(cost_or_none("café", "2"))  # 300
print(cost_or_none("paella", "2"))  # None

# --- 12.3 Excepciones: el fallo no está en la firma ---


class OrderError(Exception):
    pass


def line_cost(product: str, quantity_text: str) -> int:
    if product not in MENU:
        raise OrderError(f"no tenemos «{product}»")
    quantity = int(quantity_text)
    available = STOCK.get(product, 0)
    if quantity > available:
        raise OrderError(f"de «{product}» solo quedan {available}")
    return MENU[product] * quantity


print(line_cost("café", "2"))  # 300

try:
    print(line_cost("tostada", "5"))
except OrderError as error:
    print(f"error: {error}")
    # error: de «tostada» solo quedan 3

try:
    print(line_cost("café", "dos"))
except ValueError as error:
    print(f"error: {error}")
    # error: invalid literal for int() with base 10: 'dos'

# --- 12.9 async/await: una corrutina no hace nada hasta que se espera ---


async def announce(text: str) -> None:
    print(text)


async def twice() -> None:
    action = announce("eco")
    print("todavía nada")
    await action
    try:
        await action
    except RuntimeError as error:
        print(f"RuntimeError: {error}")


asyncio.run(twice())
# todavía nada
# eco
# RuntimeError: cannot reuse already awaited coroutine
