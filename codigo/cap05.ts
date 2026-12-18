// Capítulo 5 — Lógica intuicionista y lógica clásica
// Comprobar con:  tsc --strict --noEmit --target es2022 codigo/cap05.ts
// Requiere TypeScript 5.x o posterior.
// Para ejecutarlo, compílalo antes con tsc: `node cap05.ts` no admite
// las propiedades declaradas en el constructor (`readonly value`).

// Convierte el archivo en un módulo, para que sus nombres no choquen
// con los de otros capítulos. No forma parte de los ejemplos.
export {};

// --- Definiciones del capítulo 4 que este capítulo reutiliza ---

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

// --- 5.1 El intento fallido, analizado ---

type ExcludedMiddle<A> = Either<A, Not<A>>;

// --- 5.2 Lo que significa «o» para un intuicionista ---

const emNumber: ExcludedMiddle<number> = { tag: "left", value: 0 };
const emNever: ExcludedMiddle<never> = { tag: "right", value: absurd };

function decideEven(n: number): Either<number, number> {
  const half = Math.floor(n / 2);
  if (n - 2 * half === 0) {
    return { tag: "left", value: half }; // n === 2 * half
  }
  return { tag: "right", value: half }; // n === 2 * half + 1
}

console.log(decideEven(10)); // { tag: 'left', value: 5 }
console.log(decideEven(7)); // { tag: 'right', value: 3 }

// --- 5.3 Qué sí es demostrable ---

function doubleNegationIntro<A>(a: A): Not<Not<A>> {
  return (notA) => notA(a);
}

function tripleNegation<A>(nnnA: Not<Not<Not<A>>>): Not<A> {
  return contrapositive(doubleNegationIntro, nnnA);
}

// ERROR ESPERADO (tsc 6.0.2):
//   error TS2345: Argument of type 'A' is not assignable to parameter of type 'never'.
//
// function doubleNegationElim<A>(nnA: Not<Not<A>>): A {
//   return absurd(nnA((a) => absurd(a)));
// }

function notNotExcludedMiddle<A>(k: Not<ExcludedMiddle<A>>): never {
  return k({ tag: "right", value: (a) => k({ tag: "left", value: a }) });
}

// --- 5.4 Tercero excluido, doble negación y ley de Peirce ---

type DoubleNegationElim<A> = (nnA: Not<Not<A>>) => A;
type Peirce<A, B> = (f: (k: (a: A) => B) => A) => A;

function dneFromEm<A>(em: ExcludedMiddle<A>, nnA: Not<Not<A>>): A {
  switch (em.tag) {
    case "left":
      return em.value;
    case "right":
      return absurd(nnA(em.value));
    default:
      return absurd(em);
  }
}

function emFromDne<A>(dne: DoubleNegationElim<ExcludedMiddle<A>>): ExcludedMiddle<A> {
  return dne(notNotExcludedMiddle);
}

function peirceFromEm<A, B>(em: ExcludedMiddle<A>, f: (k: (a: A) => B) => A): A {
  switch (em.tag) {
    case "left":
      return em.value;
    case "right": {
      const notA = em.value;
      return f((a) => absurd(notA(a)));
    }
    default:
      return absurd(em);
  }
}

function dneFromPeirce<A>(peirce: Peirce<A, never>, nnA: Not<Not<A>>): A {
  return peirce((notA) => absurd(nnA(notA)));
}

// --- 5.5 Lo clásico como efecto de control ---
// ILUSTRACIÓN: callCC usa excepciones, que el pacto de la Parte I prohíbe.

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

function firstNegative(xs: number[]): number | null {
  return callCC<number | null, void>((k) => {
    for (const x of xs) {
      if (x < 0) {
        k(x);
      }
    }
    return null;
  });
}

console.log(firstNegative([3, -1, 4, -5])); // -1
console.log(firstNegative([3, 1, 4])); // null

function withExcludedMiddle<A, C>(body: (em: ExcludedMiddle<A>) => C): C {
  return callCC<C, never>((k) =>
    body({ tag: "right", value: (a) => k(body({ tag: "left", value: a })) }),
  );
}

function report(em: ExcludedMiddle<number>): string {
  switch (em.tag) {
    case "left":
      return `hay un número: ${em.value}`;
    case "right":
      console.log("me dicen que no hay números; pruebo con el 42");
      return absurd(em.value(42));
    default:
      return absurd(em);
  }
}

console.log(withExcludedMiddle(report));
// me dicen que no hay números; pruebo con el 42
// hay un número: 42
