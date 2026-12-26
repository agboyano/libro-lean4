// Capítulo 1 — Soluciones de los ejercicios
// Comprobar con:  tsc --strict --noEmit --target es2022 codigo/cap01_soluciones.ts

export {};

// --- Ejercicio 1.2 ---

function second<A, B>(p: [A, B]): B {
  return p[1];
}

function duplicate<A>(a: A): [A, A] {
  return [a, a];
}

function assoc<A, B, C>(p: [[A, B], C]): [A, [B, C]] {
  const [[a, b], c] = p;
  return [a, [b, c]];
}

// --- Ejercicio 1.4 ---

function apply<A, B>(f: (a: A) => B, a: A): B {
  return f(a);
}

function flip<A, B, C>(f: (a: A, b: B) => C): (b: B, a: A) => C {
  return (b, a) => f(a, b);
}

function pairWith<A, B, C>(f: (a: A) => B, g: (a: A) => C): (a: A) => [B, C] {
  return (a) => [f(a), g(a)];
}

// --- Ejercicio 1.5 ---

function keep<A>(p: [A, A]): [A, A] {
  return p;
}

function exchange<A>(p: [A, A]): [A, A] {
  return [p[1], p[0]];
}

function bothLeft<A>(p: [A, A]): [A, A] {
  return [p[0], p[0]];
}

function bothRight<A>(p: [A, A]): [A, A] {
  return [p[1], p[1]];
}

// --- Ejercicio 1.7 ---

function converseCast<A, B>(f: (a: A) => B): (b: B) => A {
  return f as any;
}

// --- Ejercicio 1.8 ---

function nTimes<A>(n: number, f: (a: A) => A, a: A): A {
  let result = a;
  for (let i = 0; i < n; i++) {
    result = f(result);
  }
  return result;
}

function successor(k: number): number {
  return k + 1;
}

console.log(nTimes(0, successor, 0)); // 0
console.log(nTimes(3, successor, 0)); // 3
console.log(nTimes(7, successor, 0)); // 7

// --- Ejercicio 1.9 ---

function impossibleThrow<A, B>(a: A): B {
  throw new Error("no sé fabricar un B");
}

function pairFromNothing<A, B>(a: A): [A, B] {
  return [a, impossibleThrow(a)];
}

function conclusionForFree<A, B>(f: (a: A) => B): B {
  return impossibleThrow(f);
}

function fromNever(x: never): string {
  return x;
}
