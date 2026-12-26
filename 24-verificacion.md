# Capítulo 24. Especificar y verificar funciones

> **Dónde estamos.** Empieza la Parte VI, *Verificación de programas y lógica clásica* (capítulos 24 y 25). Aquí se recoge el fruto: se cumplen los deseos de la [introducción](00-introduccion.md), y se demuestra que una ordenación ordena y que un compilador conserva el significado de lo que compila. El final de este capítulo y el capítulo 25 hacen inventario de lo que hay que dar por bueno para creer un teorema de Lean, que es la tercera condición del mapa, y abren la puerta a la lógica clásica.

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- distinguir un test, una propiedad comprobada sobre muestras y un teorema, y decir qué garantiza cada uno;
- enunciar la corrección de una transformación de programas («preserva el significado») y demostrarla por inducción estructural, con un lema por cada pieza;
- reconocer cuándo un enunciado sobre un caso particular (la pila vacía) no se puede demostrar sin generalizarlo antes;
- especificar una ordenación con dos predicados inductivos, «ordenada» y «permutación», y explicar por qué hacen falta los dos;
- demostrar que la ordenación por inserción cumple esa especificación;
- empaquetar un resultado con su prueba en un subtipo, y comparar esa verificación intrínseca con la extrínseca;
- decir con precisión en qué hay que confiar cuando un teorema sobre un programa está demostrado, y qué partes de un programa real quedan fuera.

## Prerrequisitos

Del registro de conceptos, este capítulo usa:

- del [capítulo 10](10-polimorfismo.md): la ordenación por inserción, `Sorting.insert` y `Sorting.insertionSort` (sección 10.6);
- del [capítulo 12](12-efectos.md): `Except`, `>>=` y la notación `do`;
- del [capítulo 13](13-mini-proyecto-evaluador.md): `eval`, el simplificador (`simplify`, `mkAdd`, `mkSub`, `mkMul`, `mkDiv`), el compilador y la máquina de pila (`Instr`, `compile`, `step`, `run`, `evalCompiled`, `evaluate`) y las cinco propiedades de la sección 13.8;
- del [capítulo 17](17-pares-dependientes.md): los subtipos `{ x // p x }`, con `.val` y `.property` (sección 17.2);
- del [capítulo 21](21-automatizacion.md): `simp only`, `simp … at`, `omega`, `decide` y `#print axioms`;
- del [capítulo 22](22-induccion.md): `induction … with`, `generalizing`, `fun_induction` y el método del lema auxiliar;
- del [capítulo 23](23-predicados-inductivos.md): los predicados inductivos, la inducción sobre derivaciones, la inversión, `Star`, `cases h : e with` y `by_cases`.

El código está en `codigo/Cap24.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`. El archivo importa `Cap10` y `Cap23` (y, a través de este, `Cap13`). No modifica ninguna definición de esos capítulos: todo lo que se demuestra aquí se demuestra sobre el código tal como se escribió.

## Motivación: cobrar las deudas

Este libro ha dejado tres afirmaciones sin demostrar, y de las tres dijo que eran teoremas.

En la sección 10.6, después de escribir la ordenación por inserción: «creemos tres cosas: que `insert` conserva el orden de una lista ordenada, que `insertionSort` devuelve una lista ordenada, y que esa lista tiene los mismos elementos que la original, cada uno las mismas veces». En la sección 13.6, al decidir qué reglas ponía el simplificador y cuáles no: «la respuesta de verdad es un teorema». Y en la sección 13.8, cinco propiedades del evaluador y de la máquina de pila, comprobadas con diez expresiones de muestra.

Entonces faltaban las herramientas. Ya no. Tenemos la igualdad, la inducción estructural, la generalización de hipótesis, los predicados inductivos y la automatización. Este capítulo no introduce casi nada nuevo: usa lo anterior para hacer aquello para lo que se construyó, demostrar que unos programas hacen lo que deben.

Pero «lo que deben» es la mitad del problema, y la que menos atención suele recibir. Antes de demostrar que un programa es correcto hay que *decir* qué significa correcto, y decirlo en un enunciado formal. Ese enunciado es la especificación. Una prueba garantiza que el programa cumple la especificación; nada garantiza que la especificación diga lo que tú querías. Veremos una ordenación que devuelve siempre la lista vacía y cumple, con prueba, una especificación razonable a primera vista. El capítulo trata tanto de escribir enunciados como de demostrarlos.

## 24.1 Especificaciones: tests, propiedades, teoremas

Hay tres maneras de ganar confianza en un programa, y conviene tenerlas ordenadas.

**Un test** comprueba una entrada. «La expresión de muestra vale lo mismo antes y después de simplificar»:

```lean
example : eval sampleEnv (simplify sample) = eval sampleEnv sample := rfl
```

Es un teorema, pero sobre un solo caso: el kernel ha ejecutado los dos lados y ha visto que coinciden. Los `#eval` con el resultado esperado en un comentario, que llevan con nosotros desde el capítulo 7, son tests más informales todavía.

**Una propiedad comprobada sobre muestras** generaliza el test a muchas entradas. Es lo que hizo `holdsForSamples` en la sección 13.8:

```lean
#eval holdsForSamples fun e => sameResult (eval sampleEnv (simplify e)) (eval sampleEnv e)
-- true
```

Diez expresiones, un entorno. Las herramientas de *property-based testing* de otros lenguajes hacen lo mismo con miles de entradas generadas al azar. Es mucho mejor que un test, y sigue siendo una muestra finita de un conjunto infinito.

**Un teorema** cubre todas las entradas:

```text
theorem simplify_correct (env : Env) (e : Expr) : eval env (simplify e) = eval env e
```

Para todo entorno y toda expresión. No hay muestra: hay un argumento, y el kernel lo ha comprobado.

| | Qué cubre | Qué cuesta | Qué puede fallar |
|---|---|---|---|
| test | una entrada | casi nada | todo lo que no se probó |
| propiedad sobre muestras | muchas entradas | escribir la propiedad | las entradas que no salieron |
| teorema | todas las entradas | una demostración | que el enunciado no sea el que se quería |

La última casilla es el tema de fondo del capítulo. Un teorema no falla por las entradas. Si falla, es casi siempre por el enunciado; lo poco que además hay que dar por bueno (kernel, axiomas, compilador) es el inventario de la sección 24.7.

> **Definición (especificación).** Una *especificación* (specification) de un programa es un enunciado formal que dice qué relación debe haber entre sus entradas y sus resultados. *Verificar* el programa es demostrar que la cumple. Una especificación puede ser *parcial*: decir algo cierto del programa sin determinarlo.

Tres preguntas sirven para examinar una especificación, y las haremos varias veces:

1. **¿Dice todo lo que importa?** Si un programa claramente malo también la cumple, es parcial. A veces es lo que se quiere, y hay que saberlo.
2. **¿Respecto a qué mide?** `simplify_correct` mide `simplify` contra `eval`. Si `eval` estuviera mal, el teorema seguiría siendo cierto. El capítulo 23 midió `eval` contra seis reglas, y ahí la cadena se detiene: las reglas hay que leerlas.
3. **¿Qué deja fuera?** El teorema habla de `simplify` sobre valores de tipo `Expr`. No dice nada del analizador que convierte texto en `Expr`, ni de `main`.

Las tres maneras no compiten. Los tests y las muestras son baratos y encuentran los errores gordos antes de invertir en una prueba; intentar demostrar algo falso es una manera cara de descubrir que lo es. El orden sensato es el que ha seguido el libro: primero ejemplos, luego muestras, y el teorema cuando lo demás ya da buenas señales.

## 24.2 `simplify` preserva `eval`

### El programa

El simplificador de la sección 13.6 recorre la expresión y reconstruye cada operación con un *constructor inteligente*, que aprovecha lo que sabe de sus argumentos:

```lean
def mkAdd (a b : Expr) : Expr :=
  match a, b with
  | .num x, .num y => .num (x + y)
  | .num x, e => if x = 0 then e else .add (.num x) e
  | e, .num y => if y = 0 then e else .add e (.num y)
  | _, _ => .add a b
```

```lean
def simplify : Expr → Expr
  | .num value => .num value
  | .var name => .var name
  | .add left right => mkAdd (simplify left) (simplify right)
  | .sub left right => mkSub (simplify left) (simplify right)
  | .mul left right => mkMul (simplify left) (simplify right)
  | .div left right => mkDiv (simplify left) (simplify right)
```

(Son citas de `Cap13.lean`.) `mkAdd` suma dos constantes y elimina un sumando cero. `mkMul` hace lo mismo con el producto y el uno, `mkSub` solo opera constantes, y `mkDiv` divide dos constantes si el divisor no es cero.

La especificación es la propiedad 1 de la sección 13.8: simplificar no cambia lo que `eval` devuelve, sea un valor o un error.

### Un lema por pieza

`simplify` delega en cuatro funciones, y la prueba se organiza igual: un lema por constructor inteligente, que dice que `mkAdd a b` vale lo mismo que la suma sin simplificar.

```lean
theorem eval_mkAdd (env : Env) (a b : Expr) : eval env (mkAdd a b) = eval env (.add a b) := by
  fun_cases mkAdd a b with
  | case1 x y => rfl
  | case2 b hb =>
    rw [eval, eval]
    cases eval env b with
    | error err => rfl
    | ok y => simp [bind, Except.bind, pure, Except.pure]
  | case3 x b hb hx => rfl
  | case4 a ha =>
    rw [eval, eval]
    cases eval env a with
    | error err => rfl
    | ok x => simp [bind, Except.bind, pure, Except.pure]
  | case5 a y ha hy => rfl
  | case6 a b ha hb hab => rfl
```

`mkAdd` no es recursiva, así que no hay inducción que hacer; lo que hace falta es recorrer sus ramas. `fun_cases` es `fun_induction` sin hipótesis de inducción.

> **Nuevo concepto (`fun_cases`).** `fun_cases f x₁ … xₙ` divide la meta en un caso por cada rama de la definición de `f`, con `f x₁ … xₙ` ya sustituido por lo que vale en esa rama y con las condiciones de la rama como hipótesis. Es el análisis por casos que corresponde a `fun_induction` (sección 22.7), para funciones no recursivas o cuando la hipótesis de inducción no hace falta.

`mkAdd` tiene cuatro alternativas, y dos de ellas llevan un `if`: seis casos. El primero, dos constantes:

```text
case case1
env : Env
x y : Int
⊢ eval env (Expr.num (x + y)) = eval env ((Expr.num x).add (Expr.num y))
```

Los dos lados se calculan a `Except.ok (x + y)`: `rfl`. El segundo, un cero a la izquierda:

```text
case case2
env : Env
b : Expr
hb : ∀ (y : Int), b = Expr.num y → False
⊢ eval env b = eval env ((Expr.num 0).add b)
```

La hipótesis `hb` recuerda que no estamos en la primera alternativa: `b` no es una constante. No la usaremos. La meta dice que evaluar `b` da lo mismo que evaluar `0 + b`. Desplegando `eval` a la derecha:

```text
case case2
env : Env
b : Expr
hb : ∀ (y : Int), b = Expr.num y → False
⊢ eval env b = do
    let x ← Except.ok 0
    let y ← eval env b
    pure (x + y)
```

No se puede seguir sin saber qué devuelve `eval env b`, y `cases` lo pregunta, sustituyendo `eval env b` por cada resultado posible en la meta. (A diferencia de `cases h : e with`, de la sección 23.8, no guarda la ecuación: aquí no hace falta.) Si es un error:

```text
case case2.error
env : Env
b : Expr
hb : ∀ (y : Int), b = Expr.num y → False
err : EvalError
⊢ Except.error err = do
    let x ← Except.ok 0
    let y ← Except.error err
    pure (x + y)
```

El bloque `do` se calcula a ese mismo error. Si es un valor:

```text
case case2.ok
env : Env
b : Expr
hb : ∀ (y : Int), b = Expr.num y → False
y : Int
⊢ Except.ok y = do
    let x ← Except.ok 0
    let y ← Except.ok y
    pure (x + y)
```

El bloque se calcula a `Except.ok (0 + y)`, y `0 + y = y` sobre los enteros no es un cálculo sino un lema: `simp`, con las definiciones de `>>=` y `pure` para `Except`, lo cierra. (`bind` y `pure` son los métodos de `Monad`; `Except.bind` y `Except.pure`, las funciones con que la instancia de `Except` los implementa; `simp` necesita los cuatro para llegar a los `match`.) Este punto y su simétrico del cuarto caso (`x + 0 = x`) son los únicos de la prueba en los que interviene un hecho de aritmética, y son los que justifican la regla: cero es neutro para la suma.

Los casos tercero, quinto y sexto son aquellos en los que `mkAdd` no simplifica nada, y la meta tiene los dos lados idénticos:

```text
case case6
env : Env
a b : Expr
ha : ∀ (x : Int), a = Expr.num x → False
hb : ∀ (y : Int), b = Expr.num y → False
hab : ∀ (x y : Int), a = Expr.num x → b = Expr.num y → False
⊢ eval env (a.add b) = eval env (a.add b)
```

Los lemas de `mkSub` y `mkMul` son iguales (están en `Cap24.lean`). El de `mkDiv` tiene interés por su segundo caso:

```lean
theorem eval_mkDiv (env : Env) (a b : Expr) : eval env (mkDiv a b) = eval env (.div a b) := by
  fun_cases mkDiv a b with
  | case1 x => rfl
  | case2 x y hy =>
    simp [eval, bind, Except.bind, pure, Except.pure, hy]
  | case3 a b h => rfl
```

```text
case case2
env : Env
x y : Int
hy : ¬y = 0
⊢ eval env (Expr.num (x / y)) = eval env ((Expr.num x).div (Expr.num y))
```

`mkDiv` ha dividido las dos constantes porque comprobó que `y` no era cero. `eval`, a la derecha, hará la misma comprobación, y para saber qué rama toma hace falta `hy`. Es la situación de la sección 23.8: la condición del programa y la hipótesis del caso coinciden.

### El teorema

```lean
theorem simplify_correct (env : Env) (e : Expr) : eval env (simplify e) = eval env e := by
  induction e with
  | num n => rfl
  | var name => rfl
  | add a b iha ihb => rw [simplify, eval_mkAdd, eval, iha, ihb, eval]
  | sub a b iha ihb => rw [simplify, eval_mkSub, eval, iha, ihb, eval]
  | mul a b iha ihb => rw [simplify, eval_mkMul, eval, iha, ihb, eval]
  | div a b iha ihb => rw [simplify, eval_mkDiv, eval, iha, ihb, eval]
```

Inducción estructural sobre la expresión. En el caso `add`:

```text
case add
env : Env
a b : Expr
iha : eval env (simplify a) = eval env a
ihb : eval env (simplify b) = eval env b
⊢ eval env (simplify (a.add b)) = eval env (a.add b)
```

`rw [simplify]` despliega un paso:

```text
case add
env : Env
a b : Expr
iha : eval env (simplify a) = eval env a
ihb : eval env (simplify b) = eval env b
⊢ eval env (mkAdd (simplify a) (simplify b)) = eval env (a.add b)
```

El lema `eval_mkAdd` cambia `mkAdd` por una suma corriente, `eval` se despliega sobre ella, y entonces aparecen `eval env (simplify a)` y `eval env (simplify b)`, que las hipótesis de inducción reescriben:

```text
case add
env : Env
a b : Expr
iha : eval env (simplify a) = eval env a
ihb : eval env (simplify b) = eval env b
⊢ (do
      let x ← eval env a
      let y ← eval env b
      pure (x + y)) =
    eval env (a.add b)
```

El lado izquierdo es, literalmente, la ecuación de `eval` para la suma. El último `rw [eval]` despliega el lado derecho y los dos coinciden.

La prueba tiene la forma del programa: `simplify` es una recursión que delega en cuatro funciones, y el teorema es una inducción que delega en cuatro lemas. No es casualidad, y es la primera regla práctica del capítulo: **demuestra con la misma estructura con la que programaste**. Si una función llama a otra, enuncia un lema sobre la otra.

### La regla que no está

La sección 13.6 se negó a incluir la regla «`e * 0` se simplifica a `0`», y prometió que la demostración diría por qué. Añadámosla:

```lean
def mkMulBad (a b : Expr) : Expr :=
  match a, b with
  | e, .num y => if y = 0 then .num 0 else .mul e (.num y)
  | _, _ => .mul a b
```

E intentemos el lema, con el guion de antes:

```lean
theorem eval_mkMulBad (env : Env) (a b : Expr) :
    eval env (mkMulBad a b) = eval env (.mul a b) := by
  fun_cases mkMulBad a b with
  | case1 a =>
    rw [eval, eval]
    cases eval env a with
    | error err => rfl
    | ok x => simp [eval, bind, Except.bind, pure, Except.pure]
  | case2 a y hy => rfl
  | case3 a b h => rfl
```

```text
Pruebas.lean:10:19: error: Tactic `rfl` failed: The left-hand side
  Except.ok 0
is not definitionally equal to the right-hand side
  do
    let x ← Except.error err
    let y ← eval env (Expr.num 0)
    pure (x * y)

case case1.error
env : Env
a : Expr
err : EvalError
⊢ Except.ok 0 = do
    let x ← Except.error err
    let y ← eval env (Expr.num 0)
    pure (x * y)
```

El caso en que `a` evalúa a un valor sale sin problemas: `x * 0 = 0`. Falla el otro. Si `a` da un error, la expresión original da ese error, y la simplificada da `Except.ok 0`. La meta que queda pide demostrar que un `ok` es igual a un `error`, y eso no es difícil: es falso. La meta atascada es un contraejemplo a medio escribir, y se puede terminar:

```lean
theorem mkMulBad_wrong :
    eval Env.empty (mkMulBad (.var "x") (.num 0)) ≠ eval Env.empty (.mul (.var "x") (.num 0)) := by
  intro h
  cases h
```

Con una variable sin valor, un lado es `Except.ok 0` y el otro `Except.error (.unboundVar "x")`, y la inversión de la supuesta igualdad no deja casos.

Las diez muestras de la sección 13.8 habrían detectado esta regla, pero solo porque una de ellas, `(1 / 0) * 0`, se puso a propósito. La demostración no depende de que a alguien se le ocurra el caso: obliga a pasar por todos.

## 24.3 Corrección del compilador a la máquina de pila

### El programa

La segunda mitad de la sección 13.6 traducía expresiones a instrucciones de una máquina de pila:

```lean
def compile : Expr → List Instr
  | .num value => [.push value]
  | .var name => [.load name]
  | .add left right => compile left ++ compile right ++ [.add]
  | .sub left right => compile left ++ compile right ++ [.sub]
  | .mul left right => compile left ++ compile right ++ [.mul]
  | .div left right => compile left ++ compile right ++ [.div]
```

`step env instr stack` ejecuta una instrucción sobre una pila, y puede fallar; `run` ejecuta una lista de instrucciones:

```lean
def run (env : Env) : List Instr → List Int → Except EvalError (List Int)
  | [], stack => .ok stack
  | instr :: rest, stack => do
    let next ← step env instr stack
    run env rest next
```

(Otra vez citas de `Cap13.lean`.) Un compilador es correcto cuando el programa traducido hace lo mismo que el original. Aquí «el original» es la expresión, cuyo significado da `eval`, y «el traducido» es la lista de instrucciones, cuyo significado da `run`. La especificación es la propiedad 2 de la sección 13.8:

```text
run env (compile e) stack =
  match eval env e with
  | .ok v => .ok (v :: stack)
  | .error err => .error err
```

Ejecutar el código de `e` sobre una pila cualquiera añade a esa pila el valor de `e`; y si `e` da un error, la máquina da el mismo.

### Primer lema: ejecutar una concatenación

`compile` produce su código concatenando trozos, y la prueba necesitará saber qué hace `run` con una concatenación. Es el método de la sección 22.8, y esta vez vemos venir el lema antes de atascarnos:

```lean
theorem run_append (env : Env) (is₁ is₂ : List Instr) (stack : List Int) :
    run env (is₁ ++ is₂) stack = (run env is₁ stack >>= fun next => run env is₂ next) := by
  induction is₁ generalizing stack with
  | nil => rfl
  | cons instr rest ih =>
    rw [List.cons_append, run, run]
    cases step env instr stack with
    | error err => rfl
    | ok next => exact ih next
```

Ejecutar `is₁ ++ is₂` es ejecutar `is₁` y, si no falla, ejecutar `is₂` sobre la pila que quede. La inducción es sobre `is₁`, donde `run` y `++` hacen recursión, y generaliza la pila porque `run` la cambia a cada paso: el acumulador de la sección 22.5. (`List.cons_append : (a :: as) ++ bs = a :: (as ++ bs)` es la ecuación de `++` para una lista no vacía; hace falta para que el argumento de `run` empiece por `instr ::` y `rw [run]` pueda desplegarlo.) En el caso `cons`, tras desplegar `run` a los dos lados:

```text
case cons
env : Env
is₂ : List Instr
instr : Instr
rest : List Instr
ih :
  ∀ (stack : List Int),
    run env (rest ++ is₂) stack = do
      let next ← run env rest stack
      run env is₂ next
stack : List Int
⊢ (do
      let next ← step env instr stack
      run env (rest ++ is₂) next) =
    do
    let next ←
      do
        let next ← step env instr stack
        run env rest next
    run env is₂ next
```

Los dos lados empiezan ejecutando `step env instr stack`. Si falla, los dos son ese error. Si da una pila `next`, queda la hipótesis de inducción para `next`.

### El atasco que explica el enunciado

El programa del capítulo 13 solo ejecuta código sobre la pila vacía. ¿Por qué la especificación habla de una pila cualquiera? Probemos con la versión particular:

```text
run env (compile e) [] =
  match eval env e with
  | .ok v => .ok [v]
  | .error err => .error err
```

Inducción sobre `e`; en el caso `add`, tras desplegar `compile` y usar `run_append` y la hipótesis sobre `a`:

```text
case add
env : Env
a b : Expr
iha :
  run env (compile a) [] =
    match eval env a with
    | Except.ok v => Except.ok [v]
    | Except.error err => Except.error err
ihb :
  run env (compile b) [] =
    match eval env b with
    | Except.ok v => Except.ok [v]
    | Except.error err => Except.error err
⊢ (do
      let next ←
        do
          let next ←
            match eval env a with
              | Except.ok v => Except.ok [v]
              | Except.error err => Except.error err
          run env (compile b) next
      run env [Instr.add] next) =
    match eval env (a.add b) with
    | Except.ok v => Except.ok [v]
    | Except.error err => Except.error err
```

En la meta aparece `run env (compile b) next`: el código de `b` se ejecuta sobre la pila `next` que dejó `a`, que contiene ya un valor. Y la hipótesis `ihb` solo habla de `run env (compile b) []`. No se puede usar.

El enunciado sobre la pila vacía es cierto, pero no se puede demostrar por inducción tal cual, porque su hipótesis de inducción es demasiado débil: el segundo operando nunca se ejecuta sobre la pila vacía. Es exactamente lo que pasó con `revAcc` en la sección 22.5, y la sección 13.8 lo había anunciado. La propiedad que parece auxiliar, la de la pila cualquiera, es la que tiene la forma adecuada para la inducción.

### El teorema

```lean
theorem compile_correct (env : Env) (e : Expr) (stack : List Int) :
    run env (compile e) stack =
      match eval env e with
      | .ok v => .ok (v :: stack)
      | .error err => .error err := by
  induction e generalizing stack with
  | num n => rfl
  | var name =>
    rw [compile, run, step, eval]
    cases env name with
    | none => rfl
    | some v => rfl
  | add a b iha ihb =>
    simp only [compile, run_append, iha, ihb, eval]
    cases eval env a with
    | error err => rfl
    | ok x =>
      cases eval env b with
      | error err => rfl
      | ok y => rfl
  | div a b iha ihb =>
    simp only [compile, run_append, iha, ihb, eval]
    cases eval env a with
    | error err => rfl
    | ok x =>
      cases eval env b with
      | error err => rfl
      | ok y =>
        by_cases hy : y = 0
        · subst hy
          rfl
        · simp [bind, Except.bind, pure, Except.pure, run, step, hy]
```

(La prueba sigue en `Cap24.lean` con los casos `sub` y `mul`, que son como `add`.)

Con `generalizing stack`, las hipótesis de inducción valen para toda pila. En el caso `add`, los tres tiempos del capítulo 22 se hacen con un solo `simp only`: desplegar `compile` y `eval`, repartir `run` sobre las concatenaciones con `run_append`, y usar las dos hipótesis. Aquí no sirve `rw`: la llamada `run env (compile b) next` está dentro de un `fun next => …`, y `rw` no reescribe expresiones que mencionan una variable ligada. `simp` sí. Lo que queda:

```text
⊢ (do
      let next ←
        do
          let next ←
            match eval env a with
              | Except.ok v => Except.ok (v :: stack)
              | Except.error err => Except.error err
          match eval env b with
            | Except.ok v => Except.ok (v :: next)
            | Except.error err => Except.error err
      run env [Instr.add] next) =
    match do
      let x ← eval env a
      let y ← eval env b
      pure (x + y) with
    | Except.ok v => Except.ok (v :: stack)
    | Except.error err => Except.error err
```

(Solo la meta; el contexto tiene `iha` e `ihb`, ahora con `∀ (stack : List Int)` delante.) Es aparatosa, pero ya no hay en ella ni `compile` ni llamadas recursivas: solo `eval env a` y `eval env b`, de los que dependen los dos lados, y cálculo. Se pregunta qué devuelven. Con dos valores `x` e `y`, el lado izquierdo apila `x`, apila `y`, y ejecuta la instrucción `add` sobre `y :: x :: stack`, que da `(x + y) :: stack`. El derecho calcula `x + y` y lo apila. `rfl`. Con un error en cualquiera de los dos, ambos lados son ese error.

En el caso `div`, como en el capítulo 23, hay que distinguir si el divisor es cero. Si lo es, `eval` lanza `divByZero` y la instrucción `div` de la máquina también. Si no, las dos dividen.

### Las consecuencias

La propiedad 3, la que le importa a quien usa el programa: evaluar con la máquina da lo mismo que evaluar directamente.

```lean
theorem evalCompiled_eq (env : Env) (e : Expr) : evalCompiled env e = eval env e := by
  rw [evalCompiled, compile_correct]
  cases eval env e with
  | error err => rfl
  | ok v => rfl
```

`evalCompiled` ejecuta el código sobre la pila vacía y exige que al final quede exactamente un valor. Tras usar `compile_correct` con la pila `[]`:

```text
env : Env
e : Expr
⊢ (do
      let stack ←
        match eval env e with
          | Except.ok v => Except.ok [v]
          | Except.error err => Except.error err
      match stack with
        | [result] => pure result
        | x => throw EvalError.stackUnderflow) =
    eval env e
```

Si `eval` da `v`, la pila final es `[v]` y el `match` devuelve `v`. La rama `stackUnderflow` existe en el programa y no se toma aquí nunca: `compile_correct` lo demuestra de paso, porque la pila final es siempre `[v]`. (Que `eval` mismo no devuelva nunca `stackUnderflow`, la propiedad 4 de la sección 13.8, queda sin demostrar en este capítulo; sale por inducción sobre la expresión.)

Y juntando los dos resultados del capítulo, el teorema sobre el programa completo. La función `evaluate` de la sección 13.6, que el programa de la 13.7 usa, elegía entre dos caminos según una opción de la línea de órdenes: evaluar directamente, o simplificar, compilar y ejecutar en la máquina.

```lean
theorem evaluate_eq (useMachine : Bool) (env : Env) (e : Expr) :
    evaluate useMachine env e = eval env e := by
  cases useMachine with
  | false => rfl
  | true =>
    show evalCompiled env (simplify e) = eval env e
    rw [evalCompiled_eq, simplify_correct]
```

Con `true`, `evaluate` se calcula a `evalCompiled env (simplify e)`, y el `show` lo deja escrito. `evalCompiled_eq` quita la máquina y `simplify_correct` quita el simplificador.

Los dos caminos dan siempre el mismo resultado. Las dos sesiones de la sección 13.7, la normal y la de `--pila`, coincidían en todas sus líneas. Ya sabemos por qué: para cualquier expresión y cualquier entorno, los dos caminos calculan lo mismo. (Lo que el teorema no cubre de una sesión real se ve en la sección 24.7.)

### La máquina, paso a paso

`run` es una función: ejecuta todo el código y devuelve el final. La sección 23.7 anunció otra manera de describir una máquina, con una relación de un solo paso y su cierre. Una *configuración* es el código que queda por ejecutar junto con la pila:

```lean
inductive MStep (env : Env) : List Instr × List Int → List Instr × List Int → Prop where
  | intro {instr : Instr} {rest : List Instr} {stack next : List Int}
      (h : step env instr stack = .ok next) : MStep env (instr :: rest, stack) (rest, next)
```

Una sola regla: si la primera instrucción convierte la pila `stack` en `next`, la máquina pasa de `(instr :: rest, stack)` a `(rest, next)`. Es una semántica de paso pequeño, y «la máquina llega» es su cierre reflexivo-transitivo, el `Star` de la sección 23.5. Lo que `run` calcula se puede alcanzar paso a paso:

```lean
theorem star_of_run {env : Env} {code : List Instr} {stack final : List Int}
    (h : run env code stack = .ok final) : Star (MStep env) (code, stack) ([], final) := by
  induction code generalizing stack with
  | nil =>
    cases h
    exact .refl _
  | cons instr rest ih =>
    rw [run] at h
    cases hs : step env instr stack with
    | error err =>
      rw [hs] at h
      cases h
    | ok next =>
      rw [hs] at h
      exact .step (.intro hs) (ih h)
```

La técnica es la de `bigStep_of_eval`: desplegar la función en la hipótesis, preguntar qué devolvió el paso intermedio guardando la ecuación, descartar el error por inversión y, en el caso bueno, aplicar la regla. La ecuación `hs` es la premisa de `MStep.intro`, y la hipótesis de inducción da el resto de la cadena. El recíproco es el ejercicio 24.8.

Con esto hay tres descripciones del mismo lenguaje, unidas por teoremas: las reglas de `BigStep`, el intérprete `eval`, y el compilador con su máquina. Cada una sirve para una cosa (definir, ejecutar con sencillez, ejecutar deprisa) y ninguna puede apartarse de las otras.

## 24.4 Ordenación: definir «ordenada» y «permutación»

Cambiamos de programa. La ordenación por inserción de la sección 10.6:

```lean
def insert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert x ys
```

```lean
def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => insert x (insertionSort xs)
```

(Citas de `Cap10.lean`, donde están en el espacio de nombres `Sorting`.) Con el evaluador, la especificación venía dada: había un `eval` contra el que medir. Aquí no hay nada. Hay que decir, desde cero, qué es ordenar.

### Ordenada

Una lista está ordenada si cada elemento es menor o igual que el siguiente. Con reglas:

```lean
inductive Sorted : List Nat → Prop where
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons {x y : Nat} {rest : List Nat} (h : x ≤ y) (tail : Sorted (y :: rest)) :
      Sorted (x :: y :: rest)
```

La lista vacía y las de un elemento están ordenadas. Una lista con dos o más lo está si el primero es menor o igual que el segundo y, quitando el primero, lo que queda está ordenado. Una derivación de `Sorted l` es una lista de comparaciones, una por cada par de vecinos:

```lean
example : Sorted [1, 2, 2, 5] :=
  .cons (by decide) (.cons (by decide) (.cons (by decide) (.single 5)))
```

Y una lista desordenada no tiene derivación, por inversión:

```lean
example : ¬ Sorted [2, 1] := by
  intro h
  cases h with
  | cons h _ => omega
```

```text
case cons
h : 2 ≤ 1
tail✝ : Sorted [1]
⊢ False
```

### La especificación que no basta

Primera propuesta de especificación: «el resultado está ordenado», `∀ l, Sorted (sort l)`. Hagamos la primera de las tres preguntas de la sección 24.1: ¿la cumple algún programa claramente malo?

```lean
def badSort (_ : List Nat) : List Nat := []

theorem badSort_sorted (l : List Nat) : Sorted (badSort l) := .nil
```

`badSort` tira la lista y devuelve la vacía, que está ordenada. Tiene su teorema, comprobado por el kernel, sin axiomas. Y no ordena nada.

Nadie escribiría `badSort` a propósito. Pero una ordenación con un error que pierde un elemento, o que duplica otro, cumple esta especificación igual de bien. Falta la otra mitad: el resultado tiene que tener los mismos elementos que la entrada, cada uno las mismas veces.

### Permutación

«Los mismos elementos, quizá en otro orden» se puede decir de varias maneras: contando apariciones, como en el ejercicio 10.7, o con reglas. Con reglas:

```lean
inductive Perm : List Nat → List Nat → Prop where
  | nil : Perm [] []
  | cons (x : Nat) {l₁ l₂ : List Nat} (h : Perm l₁ l₂) : Perm (x :: l₁) (x :: l₂)
  | swap (x y : Nat) (l : List Nat) : Perm (x :: y :: l) (y :: x :: l)
  | trans {l₁ l₂ l₃ : List Nat} (h₁ : Perm l₁ l₂) (h₂ : Perm l₂ l₃) : Perm l₁ l₃
```

Cuatro maneras de obtener una permutación: la lista vacía lo es de sí misma; se puede poner el mismo elemento delante de dos listas que ya lo son; se pueden intercambiar los dos primeros elementos; y se pueden encadenar permutaciones. La idea es que toda reordenación se consigue intercambiando vecinos, y las reglas `cons` y `trans` permiten hacerlo en cualquier posición y cuantas veces haga falta.

> **Definición (permutación).** `Perm l₁ l₂` es la relación inductiva generada por las reglas `nil`, `cons`, `swap` y `trans`. Una derivación de `Perm l₁ l₂` es una receta para convertir `l₁` en `l₂` intercambiando elementos contiguos. La biblioteca tiene la misma definición, polimórfica, con el nombre `List.Perm`.

```lean
example : Perm [1, 2, 3] [3, 1, 2] :=
  .trans (.cons 1 (.swap 2 3 [])) (.swap 1 3 [2])
```

De `[1, 2, 3]` a `[1, 3, 2]`, intercambiando el `2` y el `3` debajo del `1`; y de ahí a `[3, 1, 2]`, intercambiando los dos primeros.

¿Y cómo sabemos que estas cuatro reglas dicen lo que queremos? Es la segunda pregunta: ¿respecto a qué medimos la especificación? Respecto a nada: es una definición, y hay que leerla. Lo que sí se puede hacer es demostrar consecuencias que cualquier noción sensata de permutación debería tener, y ver que salen. Toda lista es permutación de sí misma:

```lean
theorem Perm.refl (l : List Nat) : Perm l l := by
  induction l with
  | nil => exact .nil
  | cons x xs ih => exact .cons x ih
```

Y dos listas que son permutación una de otra tienen la misma longitud, por inducción sobre la derivación:

```lean
theorem Perm.length_eq {l₁ l₂ : List Nat} (h : Perm l₁ l₂) : l₁.length = l₂.length := by
  induction h with
  | nil => rfl
  | cons x _ ih => simp [ih]
  | swap x y l => simp
  | trans _ _ ih₁ ih₂ => rw [ih₁, ih₂]
```

Un caso por regla, y en cada uno la comprobación de que esa regla no cambia la longitud. En el caso `trans`, que tiene dos premisas recursivas, hay dos hipótesis de inducción:

```text
case trans
l₁ l₂ l₁✝ l₂✝ l₃✝ : List Nat
h₁✝ : Perm l₁✝ l₂✝
h₂✝ : Perm l₂✝ l₃✝
ih₁ : l₁✝.length = l₂✝.length
ih₂ : l₂✝.length = l₃✝.length
⊢ l₁✝.length = l₃✝.length
```

`badSort` ya no pasa: `Perm [1] []` implicaría `1 = 0`. Teoremas así no prueban que la definición sea «la buena», pero cada uno descarta una manera de haberla escrito mal. La simetría es el ejercicio 24.4.

La especificación completa de una ordenación `sort` es la conjunción:

```text
∀ l, Sorted (sort l) ∧ Perm l (sort l)
```

Esta sí determina el resultado: solo hay una lista ordenada que sea permutación de una dada. (No lo demostraremos; el argumento no es corto.)

## 24.5 La ordenación por inserción es correcta

Dos propiedades, dos funciones: cuatro teoremas. Para cada propiedad, primero un lema sobre `insert` y después el teorema sobre `insertionSort`, que es una inducción corta. Otra vez la estructura del programa.

### Es una permutación

```lean
theorem insert_perm (x : Nat) (l : List Nat) : Perm (x :: l) (insert x l) := by
  fun_induction insert x l with
  | case1 => exact .refl [x]
  | case2 y ys h => exact .refl (x :: y :: ys)
  | case3 y ys h ih => exact .trans (.swap x y ys) (.cons y ih)
```

Insertar `x` en `l` da una permutación de `x :: l`. `insert` tiene dos ecuaciones y un `if`: tres casos, y `fun_induction` los presenta con la función ya desplegada. En los dos primeros, `insert` pone `x` delante y no hay nada que permutar. (`.refl` no es una regla de `Perm`: es el teorema `Perm.refl` de la sección anterior, que el punto inicial encuentra igual que a un constructor.) El tercero es el que trabaja:

```text
case case3
x y : Nat
ys : List Nat
h : ¬x ≤ y
ih : Perm (x :: ys) (insert x ys)
⊢ Perm (x :: y :: ys) (y :: insert x ys)
```

Como `x` es mayor que `y`, `insert` deja `y` en cabeza y sigue insertando en `ys`. La derivación hace lo mismo: intercambia `x` e `y` con `swap`, lo que da `y :: x :: ys`, y debajo de `y` aplica la hipótesis de inducción. La receta de intercambios que construye la prueba es la traza de la ejecución de `insert`.

```lean
theorem insertionSort_perm (l : List Nat) : Perm l (insertionSort l) := by
  induction l with
  | nil => exact .nil
  | cons x xs ih =>
    rw [insertionSort]
    exact .trans (.cons x ih) (insert_perm x (insertionSort xs))
```

```text
case cons
x : Nat
xs : List Nat
ih : Perm xs (insertionSort xs)
⊢ Perm (x :: xs) (insert x (insertionSort xs))
```

De `x :: xs` a `x :: insertionSort xs` por la hipótesis de inducción, debajo de `x`; y de ahí a `insert x (insertionSort xs)` por el lema.

### Está ordenada

El lema sobre `insert` es la primera de las tres creencias de la sección 10.6: insertar en una lista ordenada da una lista ordenada. Un primer intento con `fun_induction`, como antes, se atasca en el tercer caso:

```text
case case3
x y : Nat
ys : List Nat
hxy : ¬x ≤ y
ih : Sorted ys → Sorted (insert x ys)
h : Sorted (y :: ys)
⊢ Sorted (y :: insert x ys)
```

Para aplicar la regla `cons` de `Sorted` a `y :: insert x ys` hay que saber cuál es el primer elemento de `insert x ys`, para compararlo con `y`. Y eso depende de cómo sea `ys` y de una comparación más. `Sorted` mira los elementos de dos en dos, e `insert`, de uno en uno.

Cuando la forma de la función no encaja, se prueba con la otra candidata: la derivación de `Sorted l`, que es una hipótesis del lema y tiene justo la forma del predicado.

```lean
theorem insert_sorted (x : Nat) {l : List Nat} (h : Sorted l) : Sorted (insert x l) := by
  induction h with
  | nil => exact .single x
  | single y =>
    by_cases hxy : x ≤ y
    · simp [insert, hxy]
      exact .cons hxy (.single y)
    · simp [insert, hxy]
      exact .cons (by omega) (.single x)
  | @cons y z rest hyz tail ih =>
    by_cases hxy : x ≤ y
    · simp [insert, hxy]
      exact .cons hxy (.cons hyz tail)
    · by_cases hxz : x ≤ z
      · simp [insert, hxy, hxz] at ih ⊢
        exact .cons (by omega) ih
      · simp [insert, hxy, hxz] at ih ⊢
        exact .cons hyz ih
```

Un caso por regla de `Sorted`, y dentro, las comparaciones que haría `insert`. Estos `simp` van en medio de la prueba, contra el consejo de la sección 21.4. Aquí solo calculan `insert` con las comparaciones conocidas, y por eso mostramos abajo la meta que deja cada uno; `simp?` da la forma estable, `simp only [insert, hxy, ↓reduceIte]`.

En la alternativa `@cons y z rest hyz tail ih` hay una novedad de sintaxis. Los argumentos `x`, `y` y `rest` del constructor `cons` son implícitos, y hasta ahora salían en el contexto con nombres inaccesibles. La arroba delante del nombre del constructor permite nombrarlos todos, implícitos incluidos, en el orden de la declaración. Aquí los llamamos `y`, `z` y `rest`, porque `x` ya es el elemento que se inserta.

**La lista de un elemento, `[y]`.** Si `x ≤ y`, `insert` da `[x, y]`. Si no:

```text
case neg
x : Nat
l : List Nat
y : Nat
hxy : ¬x ≤ y
⊢ Sorted [y, x]
```

Hace falta `y ≤ x`, que se sigue de `¬x ≤ y` porque el orden de los naturales es total. `omega` lo sabe. Es el único hecho sobre `≤` que usa la prueba, y aparece dos veces.

**La lista `y :: z :: rest`.** El estado inicial:

```text
case cons
x : Nat
l : List Nat
y z : Nat
rest : List Nat
hyz : y ≤ z
tail : Sorted (z :: rest)
ih : Sorted (insert x (z :: rest))
⊢ Sorted (insert x (y :: z :: rest))
```

La hipótesis de inducción dice que insertar `x` en la cola da una lista ordenada. Hay tres posibilidades, según dónde caiga `x`.

Si `x ≤ y`, va delante de todo:

```text
⊢ Sorted (x :: y :: z :: rest)
```

Sale con `hxy`, `hyz` y `tail`. Si `y < x ≤ z`, va entre los dos primeros. `simp`, con las dos comparaciones, calcula `insert` en la meta y también en la hipótesis de inducción:

```text
case pos
x : Nat
l : List Nat
y z : Nat
rest : List Nat
hyz : y ≤ z
tail : Sorted (z :: rest)
hxy : ¬x ≤ y
hxz : x ≤ z
ih : Sorted (x :: z :: rest)
⊢ Sorted (y :: x :: z :: rest)
```

La regla `cons`, con `y ≤ x` y la hipótesis. Y si `x` es mayor que los dos:

```text
case neg
x : Nat
l : List Nat
y z : Nat
rest : List Nat
hyz : y ≤ z
tail : Sorted (z :: rest)
hxy : ¬x ≤ y
hxz : ¬x ≤ z
ih : Sorted (z :: insert x rest)
⊢ Sorted (y :: z :: insert x rest)
```

`insert` ha dejado `y` y `z` donde estaban y ha seguido hacia dentro. La hipótesis de inducción ya dice que desde `z` en adelante está ordenado, y `hyz` pone `y` delante. Aquí se ve por qué funcionó esta inducción y no la otra: al calcular `insert x (z :: rest)` un paso, la hipótesis deja a la vista su primer elemento, que es lo que le faltaba al primer intento.

El teorema:

```lean
theorem insertionSort_sorted (l : List Nat) : Sorted (insertionSort l) := by
  induction l with
  | nil => exact .nil
  | cons x xs ih => exact insert_sorted x ih
```

Y la especificación completa:

```lean
theorem insertionSort_correct (l : List Nat) :
    Sorted (insertionSort l) ∧ Perm l (insertionSort l) :=
  ⟨insertionSort_sorted l, insertionSort_perm l⟩
```

Las tres creencias de la sección 10.6 son `insert_sorted`, `insertionSort_sorted` e `insertionSort_perm`, sobre las dos definiciones de entonces, sin tocar.

## 24.6 Verificación intrínseca: devolver un subtipo

Hasta aquí, el programa y su prueba han vivido separados. `insertionSort` devuelve una `List Nat`, y `insertionSort_correct` es un teorema aparte sobre ella. Esto se llama verificación *extrínseca*.

La alternativa es que el tipo del resultado lleve la garantía. Los subtipos de la sección 17.2 sirven para eso: un valor de `{ r : List Nat // p r }` es una lista junto con una prueba de que cumple `p`.

```lean
def sort (l : List Nat) : { r : List Nat // Sorted r ∧ Perm l r } :=
  ⟨insertionSort l, insertionSort_correct l⟩

#eval (sort [3, 1, 2]).val    -- [1, 2, 3]
```

El tipo de `sort` *es* la especificación. Quien reciba `sort l` tiene la lista en `.val` y la prueba en `.property`, y no necesita conocer ningún teorema por su nombre. Y no se puede escribir una función con este tipo que no ordene: `badSort` no compilaría (sin `sorry`).

> **Definición (verificación extrínseca e intrínseca).** En la verificación *extrínseca*, el programa tiene un tipo sencillo y sus propiedades se demuestran después, como teoremas sobre él. En la *intrínseca*, las propiedades forman parte del tipo del programa, que devuelve datos acompañados de pruebas, de modo que no se puede escribir sin demostrarlas.

Aquí la versión intrínseca se ha construido envolviendo la extrínseca. También se puede trabajar desde el principio con un tipo cuyos valores están ordenados por construcción:

```lean
def SortedList : Type := { l : List Nat // Sorted l }

def SortedList.empty : SortedList := ⟨[], .nil⟩

def SortedList.insert (x : Nat) (s : SortedList) : SortedList :=
  ⟨Sorting.insert x s.val, insert_sorted x s.property⟩

def SortedList.ofList : List Nat → SortedList
  | [] => .empty
  | x :: xs => (SortedList.ofList xs).insert x

#eval (SortedList.ofList [3, 1, 2]).val    -- [1, 2, 3]
```

No existe ningún `SortedList` desordenado. Cada operación que construye uno debe aportar la prueba, y las funciones que reciben uno pueden contar con el invariante sin comprobarlo. Es la idea con la que empezó el capítulo 8, que los datos que no deberían existir no se puedan construir, llevada a invariantes que ningún tipo de datos corriente puede expresar. `SortedList.ofList` es la ordenación por inserción, y no necesita un teorema que diga que su resultado está ordenado: lo dice su tipo.

Pero su tipo dice solo la mitad de la especificación. `fun _ => .empty` también es un `List Nat → SortedList`: es el `badSort` de la sección 24.4. Que el resultado sea una permutación de la entrada sigue siendo un teorema aparte, o exige un tipo más rico, como el de `sort`.

¿Cuál conviene?

| | Extrínseca | Intrínseca |
|---|---|---|
| el programa | sencillo, se lee y se ejecuta sin pruebas | lleva pruebas entre los datos |
| añadir una propiedad | otro teorema, sin tocar el código | cambiar el tipo, y todos sus usos |
| usar la garantía | hay que citar el teorema | viaja con el valor |
| olvidarse de probar | posible | imposible sin `sorry`: no compila |
| propiedades que relacionan varias funciones | natural (`evalCompiled_eq`) | incómodo |

Las pruebas dentro de un subtipo no cuestan nada al ejecutar: viven en `Prop`, y no llegan al ejecutable (sección 12.8). El coste es de escritura. La práctica habitual en Lean es la que ha seguido el capítulo: funciones con tipos sencillos, teoremas aparte, y subtipos en las fronteras donde interesa que un invariante no se pueda olvidar. Ya has usado algo con la misma forma: `Fin n`, una estructura con un natural y la prueba de que es menor que `n`; y `a[i]` pedía una prueba parecida (sección 21.8).

## 24.7 Qué confía uno al final: enunciado, kernel, compilador

Hemos demostrado que el simplificador preserva el significado, que el compilador es correcto y que la ordenación ordena. ¿Qué sabemos exactamente? Menos de lo que sugiere la palabra «verificado», y conviene poder decir cuánto.

### El enunciado

Un teorema garantiza su enunciado, y el enunciado lo escribió una persona. Las tres preguntas de la sección 24.1, aplicadas a lo que hemos hecho:

- `compile_correct` mide el compilador contra `eval`. Que `eval` sea «lo que vale una expresión» lo respalda `bigStep_iff_eval`, y la sección 23.8 señaló su límite: las reglas no dicen nada de qué error corresponde a cada fallo.
- `insertionSort_correct` es tan bueno como las definiciones de `Sorted` y `Perm`. Son cortas, y hemos comprobado un par de consecuencias. No hemos demostrado que `Perm` coincida con «tener las mismas apariciones de cada elemento».
- `badSort_sorted` es un teorema impecable sobre un programa inútil.

Leer el enunciado es la parte de la verificación que no se puede delegar en la máquina. Para leerlo basta con entender las definiciones que menciona: no hace falta leer las pruebas, que para eso las comprueba el kernel. De las muchas líneas de este capítulo, las que un usuario desconfiado tiene que revisar son los enunciados de `simplify_correct`, `compile_correct`, `evaluate_eq` e `insertionSort_correct`, y las definiciones que mencionan y no son el programa que se verifica: `Expr`, `Env` y `eval` (o `BigStep` y el enunciado de `bigStep_iff_eval`), `step` y `run`, `Sorted` y `Perm`.

### Lo que queda fuera

Los teoremas hablan de funciones puras sobre `Expr` y `List Nat`. El programa del capítulo 13 tiene además dos partes de las que no hemos dicho nada:

- **El analizador.** `parse` convierte texto en `Expr`, y sus funciones están declaradas `partial` (sección 13.5), porque Lean no encontró por sí solo la prueba de que terminan. De una función `partial`, la lógica solo sabe su tipo: no se puede desplegar en una demostración, y no hay teoremas sobre ella. Si el analizador leyera `2 + 3` como una resta, `simplify_correct` seguiría siendo cierto, y el programa estaría mal. Para verificarlo habría que reescribirlo con una recursión que Lean acepte, lo que es posible y laborioso.
- **`main` e `IO`.** La lectura de líneas, el bucle y la escritura de resultados viven en `IO`. La sección 12.10 explicó que un valor de `IO α` no prueba nada sobre lo que ocurrirá al ejecutarlo.

Es la situación normal en un programa verificado: un núcleo de lógica pura con teoremas, y a su alrededor una cáscara de entrada y salida que se prueba con tests. La arquitectura de la sección 13.1, con lo puro separado de `main`, es lo que permite que el núcleo sea grande y la cáscara delgada.

### La base de confianza

Supongamos que el enunciado dice lo que queremos. ¿En qué se apoya la afirmación de que es cierto?

1. **El kernel.** Las tácticas, `simp`, `omega` y el elaborador pueden tener errores sin que eso permita demostrar algo falso: lo que producen es un término, y el kernel lo comprueba (sección 19.8). (El elaborador sí interviene en otra cosa: es quien traduce el enunciado que lees al término que el kernel ve. Es una razón más para escribir enunciados sencillos.) Hay que confiar en el kernel, que es pequeño, y en la teoría que implementa.
2. **Los axiomas.** Los que la prueba haya usado, que `#print axioms` enumera. Los vemos a continuación.
3. **El compilador y el entorno de ejecución.** Esta es la parte que más se olvida. El teorema habla de la *definición* `insertionSort`, el término que comprueba el kernel. El programa que se ejecuta es otra cosa: el código C que el compilador de Lean genera a partir de esa definición, traducido por un compilador de C, enlazado con un entorno de ejecución (escrito en C++) y ejecutado por un procesador. Ninguno de esos pasos está verificado. Un error en el compilador podría hacer que el ejecutable se comportara de manera distinta a la definición, y el teorema no lo impediría.

Los axiomas de los teoremas principales del capítulo:

```lean
#print axioms Evaluator.simplify_correct
-- 'Evaluator.simplify_correct' depends on axioms: [propext]
#print axioms Evaluator.compile_correct
-- 'Evaluator.compile_correct' depends on axioms: [propext, Quot.sound]
#print axioms Evaluator.evaluate_eq
-- 'Evaluator.evaluate_eq' depends on axioms: [propext, Quot.sound]
#print axioms Sorting.insert_perm
-- 'Sorting.insert_perm' does not depend on any axioms
#print axioms Sorting.insertionSort_correct
-- 'Sorting.insertionSort_correct' depends on axioms: [propext, Quot.sound]
#print axioms Sorting.sort
-- 'Sorting.sort' depends on axioms: [propext, Quot.sound]
```

Son `propext` y `Quot.sound`, los mismos que vimos con `simp` y `omega`. No siempre llegan por donde uno espera: `Quot.sound` aparece en `compile_correct` porque `simp` reescribe bajo un `fun` (y para eso usa la extensionalidad de funciones, que depende de él), y `propext` está ya en algunas definiciones del capítulo 13, como `step`, por la manera en que Lean compila sus `match`. `#print axioms` es la única forma fiable de saberlo. Ninguna prueba del capítulo usa `Classical.choice`. `insert_perm`, hecha sin `simp` ni `omega`, no usa ninguno. El capítulo 25 explica qué afirma cada uno de los tres y qué se arriesga al aceptarlos.

Esta lista se llama *base de confianza* (trusted computing base): lo que hay que dar por bueno para creer el resultado: kernel y axiomas para creer el teorema; además, compilador y entorno de ejecución para creer que el ejecutable se comporta como la definición. El enunciado hay que leerlo aparte. No es vacía, y no lo es en ningún sistema. Lo que la verificación consigue es reducirla y, sobre todo, cambiarla de sitio. Sin teoremas, confiar en el programa es confiar en cada una de sus líneas y en que las pruebas cubrieron los casos que importan. Con ellos, es confiar en unos enunciados breves, en un kernel que comprueba muchos otros desarrollos, y en un compilador que comparten todos los programas escritos en Lean. Los errores que la demostración excluye, como una regla de simplificación que pierde un fallo o una instrucción que deja la pila mal, son los que cuesta encontrar con pruebas porque viven en casos raros. Los que no excluye, como entender mal lo que se pedía, son de otra clase, y contra ellos ayuda lo mismo que siempre: enunciados cortos, leídos por más de una persona.

> **Para profundizar.** Hay proyectos que reducen también el tercer punto. *CompCert* es un compilador de C cuya corrección está demostrada en el asistente Coq (hoy Rocq), con un teorema que tiene la forma de `compile_correct`: el código generado se comporta como el programa fuente. *seL4* es un núcleo de sistema operativo verificado hasta el código máquina. *CakeML* es un compilador de un lenguaje funcional que se compila a sí mismo con prueba. El compilador de este capítulo, con sus seis instrucciones, es un modelo a escala de esos trabajos: las ideas (una semántica para cada lenguaje, un teorema de preservación, una inducción con la hipótesis generalizada) son las mismas.

## Ejercicios

Las plantillas están en `codigo/Cap24_Ejercicios.lean`, que importa `Cap24` y tiene disponibles todas las definiciones y teoremas del capítulo. Las soluciones están en [F-soluciones-24.md](F-soluciones-24.md).

**Ejercicio 24.1 (★).** En el espacio de nombres `Sorting`, construye una derivación de `Sorted [3, 3, 7]` y otra de `Perm [1, 2, 3] [2, 3, 1]`, y demuestra `¬ Sorted [1, 3, 2]`.

**Ejercicio 24.2 (★★).** Este constructor inteligente añade a `mkSub` la regla «`e - 0` se simplifica a `e`»:

```lean
def mkSub' (a b : Expr) : Expr :=
  match a, b with
  | .num x, .num y => .num (x - y)
  | e, .num y => if y = 0 then e else .sub e (.num y)
  | _, _ => .sub a b
```

Demuestra que es correcto. Después demuestra que la regla «`e - e` se simplifica a `0`» no lo sería, con un contraejemplo.

```lean
theorem eval_mkSub' (env : Env) (a b : Expr) : eval env (mkSub' a b) = eval env (.sub a b) := sorry

theorem sub_self_wrong :
    eval Env.empty (.num 0) ≠ eval Env.empty (.sub (.var "x") (.var "x")) := sorry
```

**Ejercicio 24.3 (★★).** Demuestra la propiedad 5 de la sección 13.8: cuando `eval` da un valor, `evalOrZero`, el evaluador sin errores de la sección 13.2, da el mismo. Hazlo en dos pasos: primero desde una derivación de `BigStep`, por inducción sobre ella, y después usando `bigStep_of_eval`.

```lean
theorem evalOrZero_of_bigStep {env : Env} {e : Expr} {v : Int} (h : BigStep env e v) :
    evalOrZero env e = v := sorry

theorem eval_refines {env : Env} {e : Expr} {v : Int} (h : eval env e = .ok v) :
    evalOrZero env e = v := sorry
```

**Ejercicio 24.4 (★★).** Demuestra que `Perm` es simétrica, y deduce de los teoremas del capítulo que `insertionSort` conserva la longitud.

```lean
theorem Perm.symm {l₁ l₂ : List Nat} (h : Perm l₁ l₂) : Perm l₂ l₁ := sorry

theorem insertionSort_length (l : List Nat) : (insertionSort l).length = l.length := sorry
```

**Ejercicio 24.5 (★★).** Demuestra que la cola de una lista ordenada está ordenada, y úsalo para definir la operación que quita el primer elemento de un `SortedList` (y deja igual la lista vacía).

```lean
theorem Sorted.tail {x : Nat} {l : List Nat} (h : Sorted (x :: l)) : Sorted l := sorry

def SortedList.tail (s : SortedList) : SortedList := sorry
```

**Ejercicio 24.6 (★★).** Alguien propone como especificación de una ordenación `f`: «el resultado está ordenado y tiene la misma longitud que la entrada».

```text
∀ l, (f l).length = l.length ∧ Sorted (f l)
```

Escribe una función que la cumpla y no ordene, y demuestra que la cumple. ¿Qué te dice esto sobre el teorema `insertionSort_length` del ejercicio 24.4?

**Ejercicio 24.7 (★★★).** Demuestra que ordenar una lista ya ordenada no la cambia, y que por tanto `insertionSort` es idempotente. Necesitarás un lema sobre `insert`.

```lean
theorem insert_of_sorted {x : Nat} {l : List Nat} (h : Sorted (x :: l)) :
    insert x l = x :: l := sorry

theorem insertionSort_of_sorted {l : List Nat} (h : Sorted l) : insertionSort l = l := sorry

theorem insertionSort_idempotent (l : List Nat) :
    insertionSort (insertionSort l) = insertionSort l := sorry
```

**Ejercicio 24.8 (★★★).** Demuestra el recíproco de `star_of_run`: si la máquina llega paso a paso de `(code, stack)` a `([], final)`, entonces `run env code stack = .ok final`.

```lean
theorem run_of_star {env : Env} {code : List Instr} {stack final : List Int}
    (h : Star (MStep env) (code, stack) ([], final)) : run env code stack = .ok final := sorry
```

La inducción directa sobre `h` no es posible: comprueba qué error da y relee la advertencia de la sección 23.3. Enuncia y demuestra antes una versión general, para configuraciones cualesquiera `c₁` y `c₂` en lugar de `(code, stack)` y `([], final)`.

## Resumen

- Un test cubre una entrada; una propiedad sobre muestras, muchas; un teorema, todas. Lo que suele fallar en un teorema es el enunciado.
- Una especificación es un enunciado formal de lo que el programa debe cumplir. Tres preguntas para examinarla: si la cumple algún programa malo, respecto a qué mide, y qué deja fuera.
- `simplify_correct`: simplificar preserva `eval`. La prueba tiene la estructura del programa: un lema por constructor inteligente (`fun_cases` y análisis del resultado de `eval`) y una inducción estructural.
- La regla `e * 0 → 0` no se puede demostrar correcta porque no lo es: la meta atascada es un contraejemplo, con `e` dando un error.
- `compile_correct`: ejecutar el código de `e` sobre una pila cualquiera añade el valor de `e`, o da el mismo error. El enunciado para la pila vacía no se puede probar por inducción directa; el general, sí, con `generalizing stack` y el lema `run_append`.
- De ahí salen `evalCompiled_eq` y `evaluate_eq`: los dos caminos del programa coinciden siempre.
- `MStep` es la semántica de paso pequeño de la máquina, y `star_of_run` la une con `run`.
- Una ordenación se especifica con dos predicados: `Sorted` (cada elemento es menor o igual que el siguiente) y `Perm` (se obtiene intercambiando vecinos). Con solo el primero, `badSort` es «correcta».
- `insertionSort_correct`: la ordenación por inserción devuelve una lista ordenada que es permutación de la entrada. `insert_perm` va por la forma de `insert`; `insert_sorted`, por la derivación de `Sorted`.
- En la verificación extrínseca, programa y teoremas van separados; en la intrínseca, el tipo del resultado es un subtipo que lleva la prueba (`sort`, `SortedList`).
- Lo que queda sin verificar: el analizador `partial` y todo lo que vive en `IO`.
- La base de confianza: el kernel y los axiomas usados, para el teorema; el compilador con su entorno de ejecución, para el ejecutable. El enunciado hay que leerlo.
- `fun_cases` hace el análisis por casos según las ramas de una función; `@cons …` en una alternativa nombra también los argumentos implícitos.

## Conceptos introducidos

- Test, propiedad sobre muestras, teorema; especificación, especificación parcial, verificar; las tres preguntas (sección 24.1)
- `eval_mkAdd`, `eval_mkSub`, `eval_mkMul`, `eval_mkDiv`, `simplify_correct`; `fun_cases`; la prueba con la estructura del programa; `mkMulBad`, `mkMulBad_wrong`: una meta falsa como contraejemplo (sección 24.2)
- `run_append`, `compile_correct`, `evalCompiled_eq`, `evaluate_eq`; corrección de un compilador como preservación de la semántica; generalizar el enunciado (pila cualquiera) para que la inducción funcione; `rw` no reescribe bajo un `fun`, `simp only` sí; configuración, `MStep`, `star_of_run` (sección 24.3)
- `Sorted`, `Perm` (y `List.Perm` de la biblioteca, solo nombrada); `badSort`, `badSort_sorted`; `Perm.refl`, `Perm.length_eq`; comprobar una definición demostrando consecuencias (sección 24.4)
- `insert_perm`, `insertionSort_perm`, `insert_sorted`, `insertionSort_sorted`, `insertionSort_correct`; `@c …` para nombrar argumentos implícitos en una alternativa (sección 24.5)
- Verificación extrínseca e intrínseca; `sort` con subtipo; `SortedList`, `SortedList.empty`, `SortedList.insert`, `SortedList.ofList` (sección 24.6)
- Base de confianza (trusted computing base): enunciado, kernel, axiomas, compilador y entorno de ejecución; lo que queda fuera (`partial`, `IO`); CompCert, seL4, CakeML (solo nombrados) (sección 24.7)
