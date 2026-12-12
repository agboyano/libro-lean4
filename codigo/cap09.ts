export {};

// Capítulo 9 — Recursión y totalidad (comparaciones con TypeScript)
// Comprobar con:  tsc --strict --noEmit --target es2022 cap09.ts
// Ejecutar con:   node --experimental-strip-types cap09.ts   (Node 22)

// --- Motivación: una función que pasa el verificador y no responde ---

function half(n: number): number {
  if (n === 0) {
    return 0;
  }
  return 1 + half(n - 2);
}

console.log(half(6)); // 3

try {
  half(7);
} catch (error) {
  console.log(String(error));
  // RangeError: Maximum call stack size exceeded
}

// --- 9.2 Recursión con y sin acumulador ---

function sumTo(n: number): number {
  if (n === 0) {
    return 0;
  }
  return n + sumTo(n - 1);
}

function sumToAcc(n: number, acc: number): number {
  if (n === 0) {
    return acc;
  }
  return sumToAcc(n - 1, acc + n);
}

console.log(sumTo(5000)); // 12502500

try {
  sumTo(100000);
} catch (error) {
  console.log(String(error));
  // RangeError: Maximum call stack size exceeded
}

try {
  sumToAcc(100000, 0);
} catch (error) {
  console.log(String(error));
  // RangeError: Maximum call stack size exceeded
}
