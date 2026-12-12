// Capítulo 13 — comparación con TypeScript: el mismo árbol de sintaxis.
// Comprobar con:  tsc --strict --noEmit --target es2022 cap13.ts
export {};

// --- 13.3 Comparación con Python y TypeScript ---

type Expr =
  | { tag: "num"; value: number }
  | { tag: "var"; name: string }
  | { tag: "add"; left: Expr; right: Expr }
  | { tag: "div"; left: Expr; right: Expr };

type Result = { ok: true; value: number } | { ok: false; error: string };

function evaluate(env: Map<string, number>, e: Expr): Result {
  switch (e.tag) {
    case "num":
      return { ok: true, value: e.value };
    case "var": {
      const value = env.get(e.name);
      return value === undefined
        ? { ok: false, error: `la variable «${e.name}» no está definida` }
        : { ok: true, value };
    }
    case "add": {
      const x = evaluate(env, e.left);
      if (!x.ok) return x;
      const y = evaluate(env, e.right);
      if (!y.ok) return y;
      return { ok: true, value: x.value + y.value };
    }
    case "div": {
      const x = evaluate(env, e.left);
      if (!x.ok) return x;
      const y = evaluate(env, e.right);
      if (!y.ok) return y;
      return y.value === 0
        ? { ok: false, error: "división entre cero" }
        : { ok: true, value: Math.floor(x.value / y.value) };
    }
    default: {
      const impossible: never = e;
      return impossible;
    }
  }
}

const sample: Expr = {
  tag: "add",
  left: { tag: "num", value: 1 },
  right: { tag: "div", left: { tag: "var", name: "x" }, right: { tag: "num", value: 3 } },
};

console.log(evaluate(new Map([["x", 12]]), sample)); // { ok: true, value: 5 }
console.log(evaluate(new Map(), sample));
// { ok: false, error: 'la variable «x» no está definida' }
