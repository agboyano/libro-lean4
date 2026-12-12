// Capítulo 5 — Plantillas de los ejercicios
// Sustituye cada `throw new Error("por hacer")` por una implementación
// honrada: sin `throw`, sin bucles infinitos, sin recursión que no termine
// y sin `any`, `as` ni `@ts-ignore`.
// Comprobar con:  tsc --strict --noEmit --target es2022 codigo/cap05_ejercicios.ts

export {};

// Definiciones de los capítulos 4 y 5 que usan los ejercicios.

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

type ExcludedMiddle<A> = Either<A, Not<A>>;
type DoubleNegationElim<A> = (nnA: Not<Not<A>>) => A;
type Peirce<A, B> = (f: (k: (a: A) => B) => A) => A;

function doubleNegationIntro<A>(a: A): Not<Not<A>> {
  return (notA) => notA(a);
}

function callCC<A, B>(f: (k: (a: A) => B) => A): A {
  class Escape {
    constructor(readonly value: A) {}
  }
  const k = (a: A): B => {
    throw new Escape(a);
  };
  try {
    return f(k);
  } catch (escape) {
    if (escape instanceof Escape) {
      return escape.value;
    }
    throw escape;
  }
}

function withExcludedMiddle<A, C>(body: (em: ExcludedMiddle<A>) => C): C {
  return callCC<C, never>((k) =>
    body({ tag: "right", value: (a) => k(body({ tag: "left", value: a })) }),
  );
}

// --- Ejercicio 5.2 ---

function emUnit(): ExcludedMiddle<null> {
  throw new Error("por hacer");
}

function emContradiction<A>(): ExcludedMiddle<[A, Not<A>]> {
  throw new Error("por hacer");
}

function dneNever(nn: Not<Not<never>>): never {
  throw new Error("por hacer");
}

// --- Ejercicio 5.3 ---

function notNotMap<A, B>(f: (a: A) => B, nnA: Not<Not<A>>): Not<Not<B>> {
  throw new Error("por hacer");
}

function notNotDne<A>(k: Not<DoubleNegationElim<A>>): never {
  throw new Error("por hacer");
}

// --- Ejercicio 5.4 ---

function emFromPeirce<A>(peirce: Peirce<ExcludedMiddle<A>, never>): ExcludedMiddle<A> {
  throw new Error("por hacer");
}

function peirceFromDne<A, B>(dne: DoubleNegationElim<A>, f: (k: (a: A) => B) => A): A {
  throw new Error("por hacer");
}

// --- Ejercicio 5.5 ---

function deMorganClassical<A, B>(em: ExcludedMiddle<A>, notAnd: Not<[A, B]>): Either<Not<A>, Not<B>> {
  throw new Error("por hacer");
}

function impliesToOr<A, B>(em: ExcludedMiddle<A>, f: (a: A) => B): Either<Not<A>, B> {
  throw new Error("por hacer");
}

// --- Ejercicio 5.6 ---

type ContrapositiveConverse<A, B> = (f: (notB: Not<B>) => Not<A>) => (a: A) => B;

function contrapositiveConverse<A, B>(dne: DoubleNegationElim<B>, f: (notB: Not<B>) => Not<A>, a: A): B {
  throw new Error("por hacer");
}

function dneFromContrapositiveConverse<B>(cc: ContrapositiveConverse<Not<Not<B>>, B>): DoubleNegationElim<B> {
  throw new Error("por hacer");
}

// --- Ejercicio 5.7 ---
// Aquí no hay nada que implementar: predice la salida antes de ejecutar.

function guess(em: ExcludedMiddle<string>): number {
  switch (em.tag) {
    case "left":
      console.log("izquierda:", em.value);
      return em.value.length;
    case "right":
      console.log("derecha");
      return absurd(em.value("hola"));
    default:
      return absurd(em);
  }
}

console.log(withExcludedMiddle(guess));

function keep(em: ExcludedMiddle<number>): ExcludedMiddle<number> {
  return em;
}

const kept = withExcludedMiddle(keep);

// Descomenta estas líneas para el apartado 2:
//
// if (kept.tag === "right") {
//   kept.value(42);
// }
