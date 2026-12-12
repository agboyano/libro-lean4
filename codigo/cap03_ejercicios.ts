// Capítulo 3 — Plantillas de los ejercicios
// Sustituye cada `throw new Error("por hacer")` por una implementación
// honrada: sin `throw`, sin bucles infinitos y sin recursión que no termine
// (salvo en el ejercicio 3.8, que trata precisamente de eso).
// Comprobar con:  tsc --strict --noEmit --target es2022 codigo/cap03_ejercicios.ts

export {};

// --- Ejercicio 3.5 ---

function flipCurried<A, B, C>(f: (x: A) => (y: B) => C): (y: B) => (x: A) => C {
  throw new Error("por hacer");
}

function applyTo<A, B>(x: A): (f: (x: A) => B) => B {
  throw new Error("por hacer");
}

function share<A, B, C>(f: (x: A) => (y: B) => C): (g: (x: A) => B) => (x: A) => C {
  throw new Error("por hacer");
}

// --- Ejercicio 3.8 ---

type SelfFn<B> = (x: SelfFn<B>) => B;

function selfApplyRec<B>(x: SelfFn<B>): B {
  throw new Error("por hacer");
}

function omegaInt(): number {
  throw new Error("por hacer");
}
