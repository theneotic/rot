# AGENTS.md — Writing & Running Rot (`v0.6.0`)

This is the public **Rot** language repository (spec, examples, docs, and prebuilt compiler binaries under Releases). The compiler source code is maintained privately.

## 1. Running Rot Programs

Download `rotc.exe` (and `rotc_self.exe`) from `https://github.com/theneotic/rot/releases/tag/v0.6.0`:

```powershell
# Compile & run as a standalone native executable (no C compiler needed)
.\rotc.exe build examples\battle.rot --native --run

# Type/safety-check without emitting output
.\rotc.exe check examples\showcase.rot

# Emit ISO C99 + ES2020+ JS + standalone HTML5 runner
.\rotc.exe build examples\battle.rot --web --html --run

# Use the self-hosted Rot compiler binary directly (JS + C99 output)
.\rotc_self.exe examples\battle.rot --out-js battle.js --out-c battle.c
node battle.js
```

## 2. Exact Rot `v0.6.0` Language Reference

### Types
- **Primitives:** `i32`, `i64`, `f32`, `f64`, `bool`, `str`, `void`
- **Structs (value types):** `struct Vec3 { x: f32, y: f32, z: f32 }`
- **Enums (tagged unions):** `enum Shape { Point, Circle(f64), Rect(f64, f64) }` (construct via `Shape.Point`, `Shape.Circle(2.0)`)
- **Generics (monomorphized):** `struct Box<T> { value: T }`, `fn identity<T>(x: T) -> T`
- **Optionals (null safety):** `T?` with `none` and short-circuiting `??`
- **Dynamic Lists (reference handles):** `T[]` (`[]`, `[1, 2, 3]`, `xs[i]`, `xs[i] = v`)
- **Hash Maps (reference handles):** `Map<str, V>` (`map_new()`, `m[k]` returns `V?`, `m[k] = v` takes `V`)

### Statements & Control Flow
- `let x = ...` (immutable; `SafetyError` on reassignment or non-list struct field mutation)
- `var x = ...` (mutable)
- `import "relative/path.rot"` (deduplicated, cycle-checked)
- `if cond { ... } else if cond { ... } else { ... }` (`cond` must be `bool`)
- `while cond { ... }`
- `for i in 0..5 { ... }`, `for i in 1..=5 { ... }`, `for x in list_or_map { ... }`
- `match s { Shape.Point => return 0.0, Shape.Circle(r) => return r * r, _ => ... }` (exhaustive on enums)
- `raw { ... }` (required for `raw_*` unsafe memory builtins)
- `break`, `continue`, `return [expr]`, `print(expr)`

### Builtins
- **Collections:** `len(x)`, `push(xs, v)`, `pop(xs)`, `map_new()`, `map_set(m, k, v)`, `map_get(m, k)`, `map_has(m, k)`, `map_remove(m, k)`, `map_keys(m)`
- **Strings:** `str_char_at(s, i)`, `str_slice(s, start, end)`, `str_from_char(code)`, `str_starts_with(s, prefix)`
- **Conversions:** `str_to_i32(s)`, `str_to_f64(s)`, `int_to_str(n)`, `i64_to_str(n)`, `float_to_str(x)`
- **Growable Buffer:** `buf_new()`, `buf_push(id, s)`, `buf_push_char(id, code)`, `buf_len(id)`, `buf_clear(id)`, `buf_to_str(id)`
- **CLI / File I/O / Process:** `arg_count()`, `arg_get(i)`, `read_file(path) -> str?`, `write_file(path, content) -> bool`, `eprint(msg)`, `exit(code)`
- **Raw Memory (inside `raw { ... }`):** `raw_alloc(bytes)`, `raw_free(ptr)`, `raw_write_u8(ptr, off, v)`, `raw_read_u8(ptr, off)`, `raw_write_i32(ptr, off, v)`, `raw_read_i32(ptr, off)`
- **2D Graphics (P3 ASCII PPM):** `gfx_new(w, h)`, `gfx_clear(id, r, g, b)`, `gfx_set_pixel(id, x, y, r, g, b)`, `gfx_fill_rect(id, x, y, w, h, r, g, b)`, `gfx_draw_line(id, x0, y0, x1, y1, r, g, b)`, `gfx_save_ppm(id, path) -> bool`
- **Networking (Client & Server):** `net_http_get(host, port, path) -> str?`, `net_listen(host, port) -> i32`, `net_accept(server_id) -> i32`, `net_read(conn_id) -> str?`, `net_write(conn_id, data) -> bool`, `net_close(id)`
- **Math & Timing:** `math_sqrt(x)`, `math_sin(x)`, `math_cos(x)`, `math_abs(x)`, `math_floor(x)`, `math_pow(a, b)`, `math_min(a, b)`, `math_max(a, b)`, `time_ms() -> i64`, `sleep_ms(ms)`
- **Systems & Binary I/O:** `env_get(name) -> str?`, `write_bytes(path, data: i32[]) -> bool`, `read_bytes(path) -> i32[]?`

### Gotchas
- No implicit narrowing (`f64 -> i32` requires `x as i32`).
- Function parameters are immutable (list/map handles held by params or struct fields remain mutable via `push`/`pop`/`[i]=`/`map_set`).
- Optional values (`T?`) cannot be field-accessed or indexed until unwrapped with `??`.
- Inside string interpolation `"{expr}"`, use plain quotes for nested string literals (e.g. `print("{map_has(m, "key")}")`).
- `arg_get(0)` is the executable/script path and `arg_get(1)` is the first user argument in both native and Node.js.
