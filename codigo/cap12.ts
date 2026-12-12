export {};

// Capítulo 12 — Efectos (comparaciones con TypeScript)
// Comprobar con:  tsc --strict --noEmit --target es2022 cap12.ts
// Ejecutar con:   node --experimental-strip-types cap12.ts   (Node 22)

const menu = new Map<string, number>([["café", 150], ["tostada", 220], ["zumo", 280]]);
const stock = new Map<string, number>([["café", 40], ["tostada", 3], ["zumo", 0]]);

// --- 12.2 El encadenamiento opcional es un `bind` para `undefined` ---

console.log(menu.get("café")?.toFixed(2)); // 150.00
console.log(menu.get("paella")?.toFixed(2)); // undefined

// --- 12.3 Un resultado o un error, como unión discriminada ---

type Result<E, A> = { ok: true; value: A } | { ok: false; error: E };

function priceOf(product: string): Result<string, number> {
  const price = menu.get(product);
  return price === undefined
    ? { ok: false, error: `no tenemos «${product}»` }
    : { ok: true, value: price };
}

function andThen<E, A, B>(step: Result<E, A>, next: (a: A) => Result<E, B>): Result<E, B> {
  return step.ok ? next(step.value) : step;
}

console.log(andThen(priceOf("café"), (price) => ({ ok: true, value: price * 2 })));
// { ok: true, value: 300 }
console.log(andThen(priceOf("paella"), (price) => ({ ok: true, value: price * 2 })));
// { ok: false, error: 'no tenemos «paella»' }

// --- 12.9 async/await ---

function fetchPrice(product: string): Promise<number> {
  const price = menu.get(product);
  return price === undefined
    ? Promise.reject(new Error(`no tenemos «${product}»`))
    : Promise.resolve(price);
}

function fetchStock(product: string): Promise<number> {
  return Promise.resolve(stock.get(product) ?? 0);
}

async function lineCost(product: string, quantity: number): Promise<number> {
  const price = await fetchPrice(product);
  const available = await fetchStock(product);
  if (quantity > available) {
    throw new Error(`de «${product}» solo quedan ${available}`);
  }
  return price * quantity;
}

function lineCostThen(product: string, quantity: number): Promise<number> {
  return fetchPrice(product).then((price) =>
    fetchStock(product).then((available) => {
      if (quantity > available) {
        throw new Error(`de «${product}» solo quedan ${available}`);
      }
      return price * quantity;
    }),
  );
}

// Una promesa ya está en marcha cuando se crea

function announce(text: string): Promise<void> {
  return new Promise((resolve) => {
    console.log(text);
    resolve();
  });
}

async function twice(): Promise<void> {
  const action = announce("eco");
  console.log("ya se ha escrito");
  await action;
  await action;
}

async function demo(): Promise<void> {
  console.log(await lineCost("café", 2)); // 300
  console.log(await lineCostThen("café", 2)); // 300
  try {
    await lineCost("tostada", 5);
  } catch (error) {
    console.log(`error: ${(error as Error).message}`);
    // error: de «tostada» solo quedan 3
  }
  await twice();
  // eco
  // ya se ha escrito
}

void demo();
