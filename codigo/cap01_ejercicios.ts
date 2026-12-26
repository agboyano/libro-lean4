// Capítulo 1 — Plantillas de los ejercicios
// Sustituye cada `throw` por una implementación honrada:
// sin `throw`, sin bucles infinitos y sin recursión que no termine.
// Comprobar con:  tsc --strict --noEmit --target es2022 codigo/cap01_ejercicios.ts

export {};

// --- Ejercicio 1.2 ---

function second<A, B>(p: [A, B]): B {
  throw new Error("por hacer");
}

function duplicate<A>(a: A): [A, A] {
  throw new Error("por hacer");
}

function assoc<A, B, C>(p: [[A, B], C]): [A, [B, C]] {
  throw new Error("por hacer");
}

// --- Ejercicio 1.4 ---

function apply<A, B>(f: (a: A) => B, a: A): B {
  throw new Error("por hacer");
}

function flip<A, B, C>(f: (a: A, b: B) => C): (b: B, a: A) => C {
  throw new Error("por hacer");
}

function pairWith<A, B, C>(f: (a: A) => B, g: (a: A) => C): (a: A) => [B, C] {
  throw new Error("por hacer");
}

// --- Ejercicio 1.8 ---

function nTimes<A>(n: number, f: (a: A) => A, a: A): A {
  throw new Error("por hacer");
}

// --- Ejercicio 1.9 ---

// La «implementación» tramposa de la sección 1.5. No la cambies.
function impossibleThrow<A, B>(a: A): B {
  throw new Error("no sé fabricar un B");
}

function pairFromNothing<A, B>(a: A): [A, B] {
  throw new Error("por hacer");
}

function conclusionForFree<A, B>(f: (a: A) => B): B {
  throw new Error("por hacer");
}

function fromNever(x: never): string {
  throw new Error("por hacer");
}
