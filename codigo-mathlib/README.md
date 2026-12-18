# codigo-mathlib

Código del capítulo 26, el único del libro que depende de una biblioteca externa: Mathlib, revisión `v4.36.0`, con Lean `v4.36.0`.

```bash
lake exe cache get    # descarga Mathlib ya compilado (unos 7 GB en .lake/)
lake build
```

Los archivos están en `LibroMathlib/`: `Cap26.lean`, `Cap26_Ejercicios.lean`, `Cap26_Soluciones.lean`.
