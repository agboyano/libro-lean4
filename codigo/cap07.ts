// Capítulo 7 — Expresiones, funciones y tipos básicos
// Comparaciones con TypeScript de las secciones «Motivación», 7.3 y 7.4.
// Comprobar con:  tsc --strict --noEmit --target es2022 codigo/cap07.ts
// Requiere TypeScript 5.x o posterior.

// Convierte el archivo en un módulo, para que sus nombres no choquen
// con los de otros capítulos. No forma parte de los ejemplos.
export {};

// --- Motivación: ¿puedo sustituir? ---

let counter = 0;

function nextId(): number {
  counter += 1;
  return counter;
}

console.log(nextId() + nextId()); // 3
console.log(2 * nextId()); // 6

// --- 7.3 Funciones: currificación ---

function add(a: number, b: number): number {
  return a + b;
}

const addCurried = (a: number) => (b: number) => a + b;

const addThree = addCurried(3);
console.log(add(3, 4)); // 7
console.log(addCurried(3)(4)); // 7
console.log(addThree(4)); // 7

// --- 7.4 El condicional como expresión ---

function describe(n: number, m: number): string {
  return n < m ? "menor" : "mayor o igual";
}

console.log(describe(3, 5)); // menor

// --- 7.7 Datos citados en el texto sobre la aritmética de TypeScript ---

console.log(7 / 2); // 3.5
console.log(Math.trunc(-7 / 2), -7 % 2); // -3 -1
console.log(0.1 + 0.2 === 0.3); // false
