// Capítulo 8 — Datos: estructuras, tipos inductivos y coincidencia de patrones
// Comparaciones con TypeScript de las secciones 8.1, 8.2, 8.3 y 8.5.
// Comprobar con:  tsc --strict --noEmit --target es2022 codigo/cap08.ts
// Requiere TypeScript 5.x o posterior.

// Convierte el archivo en un módulo, para que sus nombres no choquen
// con los de otros capítulos. No forma parte de los ejemplos.
export {};

// --- 8.1 Estructuras ---

interface Point {
  readonly x: number;
  readonly y: number;
}

const corner: Point = { x: 3, y: 4 };
const shifted: Point = { ...corner, x: 0 };

console.log(corner.x); // 3
console.log(shifted); // { x: 0, y: 4 }
console.log(corner); // { x: 3, y: 4 }

// ERROR ESPERADO (tsc 6.0.2):
//   error TS2540: Cannot assign to 'x' because it is a read-only property.
//
// corner.x = 0;

interface Velocity {
  readonly x: number;
  readonly y: number;
}

const wind: Velocity = corner;

console.log(wind); // { x: 3, y: 4 }

// --- 8.2 Enumeraciones ---

type Direction = "north" | "east" | "south" | "west";

function turnRight(d: Direction): Direction {
  switch (d) {
    case "north":
      return "east";
    case "east":
      return "south";
    case "south":
      return "west";
    case "west":
      return "north";
  }
}

console.log(turnRight("north")); // east

// --- 8.3 Tipos suma con datos ---

type Shape =
  | { tag: "circle"; radius: number }
  | { tag: "rectangle"; width: number; height: number }
  | { tag: "triangle"; a: number; b: number; c: number };

function area(s: Shape): number {
  switch (s.tag) {
    case "circle":
      return 3.14159 * s.radius * s.radius;
    case "rectangle":
      return s.width * s.height;
    case "triangle": {
      const p = (s.a + s.b + s.c) / 2;
      return Math.sqrt(p * (p - s.a) * (p - s.b) * (p - s.c));
    }
  }
}

console.log(area({ tag: "rectangle", width: 0.8, height: 2 })); // 1.6
console.log(area({ tag: "triangle", a: 3, b: 4, c: 5 })); // 6

// ERROR ESPERADO (tsc 6.0.2):
//   error TS2366: Function lacks ending return statement and return type
//     does not include 'undefined'.
//
// function isRound(s: Shape): boolean {
//   switch (s.tag) {
//     case "circle":
//       return true;
//   }
// }

// --- 8.5 Tipos recursivos ---

type Tree =
  | { tag: "leaf" }
  | { tag: "node"; left: Tree; value: number; right: Tree };

const leaf: Tree = { tag: "leaf" };
const smallTree: Tree = {
  tag: "node",
  left: { tag: "node", left: leaf, value: 1, right: leaf },
  value: 2,
  right: { tag: "node", left: leaf, value: 3, right: leaf },
};

function rootOr(t: Tree, fallback: number): number {
  switch (t.tag) {
    case "leaf":
      return fallback;
    case "node":
      return t.value;
  }
}

console.log(rootOr(smallTree, 0)); // 2
