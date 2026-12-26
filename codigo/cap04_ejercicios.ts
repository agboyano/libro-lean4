// Capítulo 4 — Plantillas de los ejercicios
// Sustituye cada `throw new Error("por hacer")` por una implementación
// honrada: sin `throw`, sin bucles infinitos, sin recursión que no termine
// y sin `any`, `as` ni `@ts-ignore` (salvo en el ejercicio 4.7, donde las
// trampas están permitidas).
// Comprobar con:  tsc --strict --noEmit --target es2022 codigo/cap04_ejercicios.ts

export {};

// Definiciones del capítulo que usan los ejercicios.

type Either<A, B> = { tag: "left"; value: A } | { tag: "right"; value: B };
type Not<A> = (a: A) => never;

function absurd<A>(x: never): A {
  return x;
}

// --- Ejercicio 4.2 ---

function andToOr<A, B>(p: [A, B]): Either<A, B> {
  throw new Error("por hacer");
}

function nonContradiction<A>(p: [A, Not<A>]): never {
  throw new Error("por hacer");
}

function doubleNegationIntro<A>(a: A): Not<Not<A>> {
  throw new Error("por hacer");
}

// --- Ejercicio 4.3 ---

function distribute<A, B, C>(p: [A, Either<B, C>]): Either<[A, B], [A, C]> {
  throw new Error("por hacer");
}

// --- Ejercicio 4.4 ---

function deMorgan<A, B>(notOr: Not<Either<A, B>>): [Not<A>, Not<B>] {
  throw new Error("por hacer");
}

function deMorganConverse<A, B>(p: [Not<A>, Not<B>]): Not<Either<A, B>> {
  throw new Error("por hacer");
}

// --- Ejercicio 4.6 ---

function sameSide<A>(s: Either<A, A>, t: Either<A, A>): boolean {
  throw new Error("por hacer");
}

// --- Ejercicio 4.7 ---

function converseUndefined<A, B>(f: (a: A) => B): (b: B) => A {
  throw new Error("por hacer");
}

// --- Ejercicio 4.8 ---

function tripleNegation<A>(nnnA: Not<Not<Not<A>>>): Not<A> {
  throw new Error("por hacer");
}

// --- Ejercicio 4.10 ---

function kCombinator<A, B>(a: A): (b: B) => A {
  throw new Error("por hacer");
}

function sCombinator<A, B, C>(
  f: (a: A) => (b: B) => C,
): (g: (a: A) => B) => (a: A) => C {
  throw new Error("por hacer");
}
