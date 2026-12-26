// Capítulo 1 — Tipos habitados: la pregunta de Curry-Howard
// Comprobar con:  tsc --strict --noEmit --target es2022 codigo/cap01.ts
// Requiere TypeScript 5.x o posterior.

// Convierte el archivo en un módulo, para que sus nombres no choquen
// con los de otros capítulos. No forma parte de los ejemplos.
export {};

// --- 1.1 Una firma que solo admite una implementación ---

function swap<A, B>(p: [A, B]): [B, A] {
  const [a, b] = p;
  return [b, a];
}

console.log(swap([1, "uno"])); // [ 'uno', 1 ]
console.log(swap([true, 2.5])); // [ 2.5, true ]

function swapNumStr(p: [number, string]): [string, number] {
  return ["hola", 42];
}

// ERROR ESPERADO (tsc 6.0.2):
//   error TS2322: Type '[A, B]' is not assignable to type '[B, A]'.
//
// function swapWrong<A, B>(p: [A, B]): [B, A] {
//   return p;
// }

// --- 1.2 Tipos habitados y tipos vacíos ---

const flag: boolean = true; // boolean tiene dos habitantes: true y false
const nothing: null = null; // null tiene exactamente un habitante
const pair: [boolean, boolean] = [true, false]; // cuatro habitantes

// ERROR ESPERADO (tsc 6.0.2):
//   error TS2322: Type '0' is not assignable to type 'never'.
//
// const x: never = 0;

function neverReturns(): never {
  while (true) {}
}

// --- 1.3 Leer una firma como un enunciado ---

function first<A, B>(p: [A, B]): A {
  return p[0];
}

function identity<A>(a: A): A {
  return a;
}

function compose<A, B, C>(f: (a: A) => B, g: (b: B) => C): (a: A) => C {
  return (a) => g(f(a));
}

function length(s: string): number {
  return s.length;
}

function isEven(n: number): boolean {
  return n % 2 === 0;
}

const hasEvenLength = compose(length, isEven);
console.log(hasEvenLength("hola")); // true
console.log(hasEvenLength("adiós")); // false

// --- 1.4 Tres firmas ---

// Varios habitantes: A y A implica A.
function pickLeft<A>(x: A, y: A): A {
  return x;
}

function pickRight<A>(x: A, y: A): A {
  return y;
}

// Infinitos habitantes: (A -> A) y A implica A.
function zeroTimes<A>(f: (a: A) => A, a: A): A {
  return a;
}

function once<A>(f: (a: A) => A, a: A): A {
  return f(a);
}

function twice<A>(f: (a: A) => A, a: A): A {
  return f(f(a));
}

// Ningún habitante: A -> B.
//
// ERROR ESPERADO (tsc 6.0.2):
//   error TS2322: Type 'A' is not assignable to type 'B'.
//     'B' could be instantiated with an arbitrary type which could be unrelated to 'A'.
//
// function impossible<A, B>(a: A): B {
//   return a;
// }

// Ningún habitante: (A -> B) -> (B -> A).
//
// ERROR ESPERADO (tsc 6.0.2), primer intento:
//   error TS2322: Type 'B' is not assignable to type 'A'.
//     'A' could be instantiated with an arbitrary type which could be
//     unrelated to 'B'.
//
// function converse<A, B>(f: (a: A) => B): (b: B) => A {
//   return (b) => b;
// }
//
// ERROR ESPERADO (tsc 6.0.2), segundo intento:
//   error TS2322: Type 'B' is not assignable to type 'A'.
//   error TS2345: Argument of type 'B' is not assignable to parameter
//     of type 'A'.
//
// function converse<A, B>(f: (a: A) => B): (b: B) => A {
//   return (b) => f(b);
// }

// --- 1.5 Primera señal de alarma ---

function impossibleThrow<A, B>(a: A): B {
  throw new Error("no sé fabricar un B");
}

function converseFromImpossible<A, B>(f: (a: A) => B): (b: B) => A {
  return impossibleThrow(f);
}

function converseThrow<A, B>(f: (a: A) => B): (b: B) => A {
  throw new Error("no sé construir la función inversa");
}

function converseLoop<A, B>(f: (a: A) => B): (b: B) => A {
  return converseLoop(f);
}
