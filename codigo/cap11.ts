export {};

// Capítulo 11 — Clases de tipos (comparaciones con TypeScript)
// Comprobar con:  tsc --strict --noEmit --target es2022 cap11.ts
// Ejecutar con:   node --experimental-strip-types cap11.ts   (Node 22)

// --- 11.7 Comparación con interfaces y protocolos ---

// El diccionario, pasado a mano

interface Monoid<T> {
  empty: T;
  combine(a: T, b: T): T;
}

const natSum: Monoid<number> = { empty: 0, combine: (a, b) => a + b };
const stringConcat: Monoid<string> = { empty: "", combine: (a, b) => a + b };

function combineAll<T>(monoid: Monoid<T>, xs: T[]): T {
  return xs.reduce(monoid.combine, monoid.empty);
}

console.log(combineAll(natSum, [1, 2, 3])); // 6
console.log(combineAll(stringConcat, ["sol", "luna", "mar"])); // sollunamar

// La interfaz como requisito sobre el tipo de los elementos

interface Combinable<T> {
  combine(other: T): T;
}

class Money implements Combinable<Money> {
  readonly cents: number;

  constructor(cents: number) {
    this.cents = cents;
  }

  combine(other: Money): Money {
    return new Money(this.cents + other.cents);
  }
}

function combineAllOf<T extends Combinable<T>>(xs: T[], empty: T): T {
  return xs.reduce((acc, x) => acc.combine(x), empty);
}

console.log(combineAllOf([new Money(150), new Money(220)], new Money(0)).cents); // 370

// ERROR ESPERADO (tsc 6.0.2):
//   error TS2322: Type 'number' is not assignable to type 'Combinable<number>'.
//
// console.log(combineAllOf([1, 2, 3], 0));
