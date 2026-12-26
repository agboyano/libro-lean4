// Capítulo 4 — Soluciones de los ejercicios
// Comprobar con:  tsc --strict --noEmit --target es2022 codigo/cap04_soluciones.ts

export {};

// Definiciones del capítulo que usan los ejercicios.

type Either<A, B> = { tag: "left"; value: A } | { tag: "right"; value: B };
type Not<A> = (a: A) => never;

function absurd<A>(x: never): A {
  return x;
}

function compose<A, B, C>(f: (a: A) => B, g: (b: B) => C): (a: A) => C {
  return (a) => g(f(a));
}

function contrapositive<A, B>(f: (a: A) => B, notB: Not<B>): Not<A> {
  return compose(f, notB);
}

// --- Ejercicio 4.2 ---

function andToOr<A, B>(p: [A, B]): Either<A, B> {
  return { tag: "left", value: p[0] };
}

function andToOrRight<A, B>(p: [A, B]): Either<A, B> {
  return { tag: "right", value: p[1] };
}

function nonContradiction<A>(p: [A, Not<A>]): never {
  return p[1](p[0]);
}

function doubleNegationIntro<A>(a: A): Not<Not<A>> {
  return (notA) => notA(a);
}

// --- Ejercicio 4.3 ---

function distribute<A, B, C>(p: [A, Either<B, C>]): Either<[A, B], [A, C]> {
  const s = p[1];
  switch (s.tag) {
    case "left":
      return { tag: "left", value: [p[0], s.value] };
    case "right":
      return { tag: "right", value: [p[0], s.value] };
    default:
      return absurd(s);
  }
}

console.log(distribute([1, { tag: "left", value: "uno" }])); // { tag: 'left', value: [ 1, 'uno' ] }
console.log(distribute([1, { tag: "right", value: true }])); // { tag: 'right', value: [ 1, true ] }

// --- Ejercicio 4.4 ---

function deMorgan<A, B>(notOr: Not<Either<A, B>>): [Not<A>, Not<B>] {
  return [(a) => notOr({ tag: "left", value: a }), (b) => notOr({ tag: "right", value: b })];
}

function deMorganConverse<A, B>(p: [Not<A>, Not<B>]): Not<Either<A, B>> {
  return (s) => {
    switch (s.tag) {
      case "left":
        return p[0](s.value);
      case "right":
        return p[1](s.value);
      default:
        return absurd(s);
    }
  };
}

// --- Ejercicio 4.6 ---

function sameSide<A>(s: Either<A, A>, t: Either<A, A>): boolean {
  return s.tag === t.tag;
}

console.log(sameSide({ tag: "left", value: 7 }, { tag: "right", value: 7 })); // false
console.log(sameSide({ tag: "right", value: 7 }, { tag: "right", value: 8 })); // true

// --- Ejercicio 4.7 ---

function converseUndefined<A, B>(f: (a: A) => B): (b: B) => A {
  const noFunctions: ((b: B) => A)[] = [];
  return noFunctions[0];
}

// --- Ejercicio 4.8 ---

function tripleNegation<A>(nnnA: Not<Not<Not<A>>>): Not<A> {
  return (a) => nnnA((notA) => notA(a));
}

function tripleNegationAgain<A>(nnnA: Not<Not<Not<A>>>): Not<A> {
  return contrapositive(doubleNegationIntro, nnnA);
}

// --- Ejercicio 4.10 ---

function kCombinator<A, B>(a: A): (b: B) => A {
  return (b) => a;
}

function sCombinator<A, B, C>(
  f: (a: A) => (b: B) => C,
): (g: (a: A) => B) => (a: A) => C {
  return (g) => (a) => f(a)(g(a));
}

function skk<A>(a: A): A {
  const k1: (a: A) => (b: (a: A) => A) => A = kCombinator;
  const k2: (a: A) => (b: A) => A = kCombinator;
  return sCombinator(k1)(k2)(a);
}

console.log(skk(7)); // 7
