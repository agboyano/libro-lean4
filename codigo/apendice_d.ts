// Apéndice D — Chuleta de Lean como lenguaje (lado TypeScript)
// Comprobar con:  tsc --strict --noEmit --target es2022 codigo/apendice_d.ts
// Requiere TypeScript 5.x o posterior.

export {};

// --- D.1 Definiciones y funciones ---

const limit: number = 100;

function add(a: number, b: number): number {
  return a + b;
}

const increment = (n: number): number => n + 1;

const addCurried = (a: number) => (b: number): number => a + b;

const addThree = addCurried(3);

// --- D.2 Definiciones locales y condicionales ---

function hypotenuseSquared(a: number, b: number): number {
  const a2 = a * a;
  const b2 = b * b;
  return a2 + b2;
}

function sign(n: number): string {
  return n < 0 ? "negativo" : n === 0 ? "cero" : "positivo";
}

// --- D.3 Estructuras ---

interface Point {
  readonly x: number;
  readonly y: number;
}

const origin: Point = { x: 0, y: 0 };
const moved: Point = { ...origin, x: 3 };

// --- D.4 Tipos suma y coincidencia de patrones ---

type Shape =
  | { tag: "circle"; radius: number }
  | { tag: "rectangle"; width: number; height: number };

function area(s: Shape): number {
  switch (s.tag) {
    case "circle":
      return 3.14159 * s.radius * s.radius;
    case "rectangle":
      return s.width * s.height;
  }
}

// --- D.5 Recursión ---

function factorial(n: number): number {
  return n === 0 ? 1 : n * factorial(n - 1);
}

// --- D.6 Genéricos ---

function swap<A, B>(p: [A, B]): [B, A] {
  return [p[1], p[0]];
}

// --- D.7 Valores que pueden faltar ---

function first<A>(xs: A[]): A | undefined {
  return xs.length > 0 ? xs[0] : undefined;
}

function firstOr<A>(xs: A[], fallback: A): A {
  const x = first(xs);
  return x === undefined ? fallback : x;
}

// --- D.8 Listas y funciones de orden superior ---

const numbers = [1, 2, 3, 4];
const doubled = numbers.map((n) => 2 * n);
const evens = numbers.filter((n) => n % 2 === 0);
const total = numbers.reduce((acc, n) => acc + n, 0);

// --- D.9 Clases de tipos ---

interface Describable {
  describe(): string;
}

class Dog implements Describable {
  constructor(readonly name: string) {}
  describe(): string {
    return `perro ${this.name}`;
  }
}

function announce(x: Describable): string {
  return "Aquí hay un " + x.describe();
}

// --- D.10 Efectos ---

async function main(read: () => Promise<string>): Promise<void> {
  const name = await read();
  console.log(`Hola, ${name}`);
}

// Usos, para que el compilador no avise de nombres sin utilizar.
void [limit, add, increment, addThree, hypotenuseSquared, sign, moved, area, factorial, swap, firstOr, doubled, evens, total, announce, Dog, main];
