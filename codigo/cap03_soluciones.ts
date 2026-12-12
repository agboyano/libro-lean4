// Capítulo 3 — Soluciones de los ejercicios
// Comprobar con:  tsc --strict --noEmit --target es2022 codigo/cap03_soluciones.ts

export {};

// --- Ejercicio 3.5 ---

function flipCurried<A, B, C>(f: (x: A) => (y: B) => C): (y: B) => (x: A) => C {
  return (y) => (x) => f(x)(y);
}

function applyTo<A, B>(x: A): (f: (x: A) => B) => B {
  return (f) => f(x);
}

function share<A, B, C>(f: (x: A) => (y: B) => C): (g: (x: A) => B) => (x: A) => C {
  return (g) => (x) => f(x)(g(x));
}

const repeat = (s: string) => (n: number): string => s.repeat(n);
const length = (s: string): number => s.length;

console.log(flipCurried(repeat)(3)("ab")); // ababab
console.log(applyTo("hola")(length)); // 4
console.log(share(repeat)(length)("ab")); // abab

// --- Ejercicio 3.8 ---

type SelfFn<B> = (x: SelfFn<B>) => B;

function selfApplyRec<B>(x: SelfFn<B>): B {
  return x(x);
}

function omegaInt(): number {
  return selfApplyRec<number>(selfApplyRec);
}

function omegaFn(): (b: boolean) => string {
  return selfApplyRec<(b: boolean) => string>(selfApplyRec);
}

function omegaNever(): never {
  return selfApplyRec<never>(selfApplyRec);
}

// ERROR ESPERADO (al ejecutar, Node 22):
//   RangeError: Maximum call stack size exceeded
//
// omegaInt();
