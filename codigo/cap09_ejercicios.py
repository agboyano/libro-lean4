# Capítulo 9 — Ejercicios (enunciado en Python del ejercicio 9.6)
# Comprobar con:  mypy --strict cap09_ejercicios.py && pyright cap09_ejercicios.py
# Ejecutar con:   python3 cap09_ejercicios.py
# La solución se escribe en Lean: codigo/Cap09_Ejercicios.lean.


# Ejercicio 9.6
def count_digits(n: int) -> int:
    count = 0
    while n > 0:
        n //= 10
        count += 1
    return count


print(count_digits(12345))  # 5
print(count_digits(0))  # 0
