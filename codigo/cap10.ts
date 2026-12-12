export {};

// Capítulo 10 — Polimorfismo y funciones de orden superior (comparaciones con TypeScript)
// Comprobar con:  tsc --strict --noEmit --target es2022 cap10.ts
// Ejecutar con:   node --experimental-strip-types cap10.ts   (Node 22)

// --- 10.1 Funciones genéricas ---

function identity<A>(x: A): A {
  return x;
}

function twice<A>(f: (x: A) => A, x: A): A {
  return f(f(x));
}

function compose<A, B, C>(f: (x: A) => B, g: (y: B) => C): (x: A) => C {
  return (x) => g(f(x));
}

console.log(identity<number>(5)); // 5

console.log(twice((n: number) => n + 3, 10)); // 16
console.log(compose((s: string) => s.length, (n: number) => n * 2)("hola")); // 8

// --- 10.2 `T | undefined` frente a `Option` ---

function head<A>(xs: A[]): A | undefined {
  return xs[0];
}

console.log(head([1, 2, 3])); // 1

// ERROR ESPERADO (TypeScript 6.0.2):
//   error TS2532: Object is possibly 'undefined'.
//
// console.log(head([1, 2, 3]) + 1);

const readings: (number | undefined)[] = [undefined, 21, 19];
const noReadings: (number | undefined)[] = [];

console.log(head(readings)); // undefined
console.log(head(noReadings)); // undefined

// --- 10.2 Pares ---

function divMod(n: number, d: number): [number, number] {
  return [Math.floor(n / d), n % d];
}

const [quotient, remainder] = divMod(17, 5);
console.log(quotient, remainder); // 3 2

// --- 10.4 Funciones de orden superior ---

const oddSquares = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
  .filter((n) => n % 2 === 1)
  .map((n) => n ** 2);

console.log(oddSquares.reduce((acc, n) => acc + n, 0)); // 165

// --- 10.5 Acceso a una posición ---

const scores: number[] = [7, 9, 4, 10];
const ghost: number = scores[7];

console.log(ghost); // undefined

// --- 10.6 Ordenar con una función como argumento ---

console.log(["luna", "sol", "estrella", "mar"].sort((a, b) => a.length - b.length));
// [ 'sol', 'mar', 'luna', 'estrella' ]
