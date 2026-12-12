// Capítulo 5 — Soluciones de los ejercicios
// Comprobar con:  tsc --strict --noEmit --target es2022 codigo/cap05_soluciones.ts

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
  return { tag: "left", value: null };
}

function emContradiction<A>(): ExcludedMiddle<[A, Not<A>]> {
  return { tag: "right", value: (p) => p[1](p[0]) };
}

function dneNever(nn: Not<Not<never>>): never {
  return nn(absurd);
}

// --- Ejercicio 5.3 ---

function notNotMap<A, B>(f: (a: A) => B, nnA: Not<Not<A>>): Not<Not<B>> {
  return (notB) => nnA(contrapositive(f, notB));
}

function notNotDne<A>(k: Not<DoubleNegationElim<A>>): never {
  return k((nnA) => absurd(nnA((a) => k((_) => a))));
}

// --- Ejercicio 5.4 ---

function emFromPeirce<A>(peirce: Peirce<ExcludedMiddle<A>, never>): ExcludedMiddle<A> {
  return peirce((k) => ({ tag: "right", value: (a) => k({ tag: "left", value: a }) }));
}

function peirceFromDne<A, B>(dne: DoubleNegationElim<A>, f: (k: (a: A) => B) => A): A {
  return dne((notA) => notA(f((a) => absurd(notA(a)))));
}

// --- Ejercicio 5.5 ---

function deMorganClassical<A, B>(em: ExcludedMiddle<A>, notAnd: Not<[A, B]>): Either<Not<A>, Not<B>> {
  switch (em.tag) {
    case "left": {
      const a = em.value;
      return { tag: "right", value: (b) => notAnd([a, b]) };
    }
    case "right":
      return { tag: "left", value: em.value };
    default:
      return absurd(em);
  }
}

function impliesToOr<A, B>(em: ExcludedMiddle<A>, f: (a: A) => B): Either<Not<A>, B> {
  switch (em.tag) {
    case "left":
      return { tag: "right", value: f(em.value) };
    case "right":
      return { tag: "left", value: em.value };
    default:
      return absurd(em);
  }
}

// --- Ejercicio 5.6 ---

type ContrapositiveConverse<A, B> = (f: (notB: Not<B>) => Not<A>) => (a: A) => B;

function contrapositiveConverse<A, B>(dne: DoubleNegationElim<B>, f: (notB: Not<B>) => Not<A>, a: A): B {
  return dne((notB) => f(notB)(a));
}

function dneFromContrapositiveConverse<B>(cc: ContrapositiveConverse<Not<Not<B>>, B>): DoubleNegationElim<B> {
  return cc(doubleNegationIntro);
}

// --- Ejercicio 5.7 ---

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
// derecha
// izquierda: hola
// 4

function keep(em: ExcludedMiddle<number>): ExcludedMiddle<number> {
  return em;
}

const kept = withExcludedMiddle(keep);
console.log(kept); // { tag: 'right', value: [Function: value] }

// ERROR ESPERADO (al ejecutar, Node 22):
//   Escape { value: { tag: 'left', value: 42 } }   (excepción no capturada)
//
// if (kept.tag === "right") {
//   kept.value(42);
// }
