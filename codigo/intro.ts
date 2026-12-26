// Introducción — Lo que un tipo no llega a decir
// Comprobar con:  tsc --strict --noEmit --target es2022 codigo/intro.ts
// Requiere TypeScript 5.x o posterior.

// Convierte el archivo en un módulo, para que sus nombres no choquen
// con los de otros capítulos. No forma parte de los ejemplos.
export {};

// --- Un índice que no se sale ---

function nth(xs: number[], i: number): number {
  return xs[i];
}

const scores = [7, 9, 4];
console.log(nth(scores, 7)); // undefined

// Con la opción --noUncheckedIndexedAccess, tsc 6.0.2 rechaza `nth`:
//   error TS2322: Type 'number | undefined' is not assignable to type 'number'.

// --- Dos listas de la misma longitud ---

type Vec3 = [number, number, number];

function dot3(v: Vec3, w: Vec3): number {
  return v[0] * w[0] + v[1] * w[1] + v[2] * w[2];
}

console.log(dot3([1, 2, 3], [4, 5, 6])); // 32

// ERROR ESPERADO (tsc 6.0.2):
//   error TS2345: Argument of type '[number, number]' is not assignable to parameter of type 'Vec3'.
//     Source has 2 element(s) but target requires 3.
//
// console.log(dot3([1, 2, 3], [4, 5]));
