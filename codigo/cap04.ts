// Capítulo 4 — La correspondencia
// Comprobar con:  tsc --strict --noEmit --target es2022 codigo/cap04.ts
// Requiere TypeScript 5.x o posterior.

// Convierte el archivo en un módulo, para que sus nombres no choquen
// con los de otros capítulos. No forma parte de los ejemplos.
export {};

// --- 4.4 Implicación, conjunción y verdadero ---

function modusPonens<A, B>(f: (a: A) => B, a: A): B {
  return f(a);
}

function swap<A, B>(p: [A, B]): [B, A] {
  return [p[1], p[0]];
}

function curry<A, B, C>(f: (p: [A, B]) => C): (a: A) => (b: B) => C {
  return (a) => (b) => f([a, b]);
}

function uncurry<A, B, C>(f: (a: A) => (b: B) => C): (p: [A, B]) => C {
  return (p) => f(p[0])(p[1]);
}

const area = (p: [number, number]): number => p[0] * p[1];

const areaCurried = curry(area);
console.log(areaCurried(3)(4)); // 12
console.log(uncurry(areaCurried)([3, 4])); // 12

function compose<A, B, C>(f: (a: A) => B, g: (b: B) => C): (a: A) => C {
  return (a) => g(f(a));
}

const trivial: null = null;

// --- 4.5 Disyunción, falso y negación ---

type Either<A, B> = { tag: "left"; value: A } | { tag: "right"; value: B };

function orSwapUntagged<A, B>(s: A | B): B | A {
  return s;
}

function side(s: Either<number, number>): string {
  switch (s.tag) {
    case "left":
      return "izquierda";
    case "right":
      return "derecha";
  }
}

console.log(side({ tag: "left", value: 7 })); // izquierda
console.log(side({ tag: "right", value: 7 })); // derecha

function absurd<A>(x: never): A {
  return x;
}

function orSwap<A, B>(s: Either<A, B>): Either<B, A> {
  switch (s.tag) {
    case "left":
      return { tag: "right", value: s.value };
    case "right":
      return { tag: "left", value: s.value };
    default:
      return absurd(s);
  }
}

// ERROR ESPERADO (tsc 6.0.2):
//   error TS2345: Argument of type '{ tag: "right"; value: B; }' is not assignable to parameter of type 'never'.
//
// function orSwapIncomplete<A, B>(s: Either<A, B>): Either<B, A> {
//   switch (s.tag) {
//     case "left":
//       return { tag: "right", value: s.value };
//     default:
//       return absurd(s);
//   }
// }

type Not<A> = (a: A) => never;

function contrapositive<A, B>(f: (a: A) => B, notB: Not<B>): Not<A> {
  return compose(f, notB);
}

function disjunctiveSyllogism<A, B>(s: Either<A, B>, notA: Not<A>): B {
  switch (s.tag) {
    case "left":
      return absurd(notA(s.value));
    case "right":
      return s.value;
    default:
      return absurd(s);
  }
}

// ERROR ESPERADO (tsc 6.0.2):
//   error TS2345: Argument of type 'A' is not assignable to parameter of type 'never'.
//
// function excludedMiddle<A>(): Either<A, Not<A>> {
//   return { tag: "right", value: (a) => absurd(a) };
// }

// --- 4.6 Limitaciones ---

function falseByRecursion(): never {
  return falseByRecursion();
}

function falseByException(): never {
  throw new Error("no hay ninguna prueba");
}

function coerce<A, B>(a: A): B {
  const leak: any = a;
  return leak;
}

const falseByAny: never = coerce<string, never>("no soy una prueba");

const falseByCast: never = "yo tampoco" as never;

const noProofs: never[] = [];
const falseByUndefined: never = noProofs[0];

// @ts-ignore
const falseByIgnore: never = "ni yo";

function converseFake<A, B>(f: (a: A) => B): (b: B) => A {
  return absurd(falseByCast);
}

const length = (s: string): number => s.length;
const fakeInverse = converseFake(length);

// ERROR ESPERADO (al ejecutar, Node 22):
//   TypeError: fakeInverse is not a function
//
// fakeInverse(4);

type SelfFn<B> = (x: SelfFn<B>) => B;

function selfApplyRec<B>(x: SelfFn<B>): B {
  return x(x);
}

function falseBySelfApplication(): never {
  return selfApplyRec<never>(selfApplyRec);
}
