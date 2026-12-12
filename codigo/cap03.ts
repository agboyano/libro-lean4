// Capítulo 3 — El cálculo lambda simplemente tipado
// Comprobar con:  tsc --strict --noEmit --target es2022 codigo/cap03.ts
// Requiere TypeScript 5.x o posterior.

// Convierte el archivo en un módulo, para que sus nombres no choquen
// con los de otros capítulos. No forma parte de los ejemplos.
export {};

// --- 3.1 Funciones anónimas ---

const addOne = (x: number): number => x + 1;

console.log(addOne(2)); // 3
console.log(((x: number) => x + 1)(2)); // 3

const add = (x: number, y: number): number => x + y;
const addCurried = (x: number) => (y: number): number => x + y;

console.log(add(2, 3)); // 5
console.log(addCurried(2)(3)); // 5

const addTwo = addCurried(2);
console.log(addTwo(10)); // 12

// --- 3.2 Sintaxis, ligadura y sustitución ---

const y = 10;
const addY = (x: number): number => x + y;

console.log(addY(1)); // 11

const constFn = (x: number) => (y: number): number => x;

console.log(constFn(y)(99)); // 10

// --- 3.3 β-reducción y formas normales ---

const selfApply = (x: any) => x(x);

// ERROR ESPERADO (al ejecutar, Node 22):
//   RangeError: Maximum call stack size exceeded
//
// selfApply(selfApply);

// --- 3.4 Tipos simples y reglas de tipado ---

const pickLeftCurried = <A>(x: A) => (y: A): A => x;
const pickRightCurried = <A>(x: A) => (y: A): A => y;

console.log(pickLeftCurried("a")("b")); // a
console.log(pickRightCurried("a")("b")); // b

// ERROR ESPERADO (tsc 6.0.2):
//   error TS2345: Argument of type '(a: A) => B' is not assignable to
//     parameter of type 'A'.
//
// function selfApplyTyped<A, B>(x: (a: A) => B): B {
//   return x(x);
// }

// --- 3.5 Productos, sumas, unit y vacío ---

type Either<A, B> = { tag: "left"; value: A } | { tag: "right"; value: B };

function caseOf<A, B, C>(s: Either<A, B>, f: (x: A) => C, g: (y: B) => C): C {
  switch (s.tag) {
    case "left":
      return f(s.value);
    case "right":
      return g(s.value);
  }
}

const successor = (n: number): number => n + 1;
const length = (s: string): number => s.length;

console.log(caseOf({ tag: "left", value: 3 }, successor, length)); // 4
console.log(caseOf({ tag: "right", value: "adiós" }, successor, length)); // 5
