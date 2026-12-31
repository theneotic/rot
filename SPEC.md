# Rot Language Specification (v1.4)

**Rot** is a universal, self-hosting systems and web language designed around the **82 Speed / 80 Ergonomics / 80 Safety** equilibrium: clean, modern surface syntax compiled directly to **native machine code via Cranelift**, **C99**, and **ES2020+ JavaScript** — complete with its own **self-hosting compiler written 100% in Rot** ([bootstrap/rotc.rot](bootstrap/rotc.rot)).

---

## 1. Evolution & Milestones

| Stage | Version | Milestone |
| :--- | :---: | :--- |
| **Stage 1** | `v0.1`–`v0.2` | Lexer, parser, static type/safety checker, C99 backend, and `--web` JS/HTML5 backend in Rust |
| **Stage 2** | `v0.3` | Direct standalone native executable compilation via Cranelift `0.139.1` + `#![no_std]` runtime (`rot_rt.o`) + embedded `ld.exe` linker (no C compiler needed) |
| **Stage 3** | `v0.4` | Dynamic lists (`T[]`), 24 stdlib builtins, and **self-hosting `bootstrap/rotc.rot`** achieving byte-for-byte **Gen 1 === Gen 2 fixed point** for both JS and C99 |
| **v0.5** | `v0.5` | Modules (`import`), tagged-union `enum`/`match` (exhaustive), `for ..` / `for ..=` / `for in` loops, monomorphized generics (`<T>`), `Map<str, V>`, `raw { ... }` safety blocks, 2D PPM graphics (`gfx_*`), TCP HTTP/1.1 GET (`net_http_get`), and cross-platform GitHub Actions CI |
| **v0.6** | `v0.6` | Universal runtime: native TCP/HTTP server sockets (`net_listen`, `net_accept`, `net_read`, `net_write`, `net_close`), math & timing (`math_sqrt`, `math_sin`, `math_cos`, `math_abs`, `math_floor`, `math_pow`, `math_min`, `math_max`, `time_ms`, `sleep_ms`), environment (`env_get`), binary file I/O (`write_bytes`, `read_bytes`), and `examples/server.rot` |
| **v1.0** | `v1.0.0` | Complete platform: real-time Win32 desktop windowing (`win_open`, `win_poll`, `win_present`, `win_close`) + `examples/cube3d.rot`, OS threading info (`thread_id`, `thread_cpu_count`), direct x86-64 Windows PE32+ `.exe` emitter written in Rot (`examples/pe_emitter.rot`), package manager (`rotc pkg init\|add\|list\|build` + `rot_modules/`), stdio JSON-RPC 2.0 LSP (`rotc lsp`), and VS Code extension (`editors/vscode-rot/`) |
| **v1.1** | `v1.1.0` | **Progressive Disclosure (Easy Mode + Systems Mode):** top-level statements without `fn main()`, bare auto-declared typed assignments (`a = 1, b = 2`), and comma-separated assignment lists across all 3 backends — while preserving `let` immutability, static type checking, `enum`/`match`, generics, and `raw { ... }` safety |
| **v1.2** | `v1.2.0` | **Interactive Input:** `input(prompt: str) -> str` builtin across Native, C99, JS, `rotc lsp`, and inline browser terminal |
| **v1.3** | `v1.3.0` | **Signature Flow Syntax:** left-associative pipes (`\|>` including `\|> print`), inline arrow branches (`=>` on `if`/`else`/`while`/`for`), and short ergonomic aliases (`num`, `int`, `sqrt`, `abs`, `floor`, `sin`, `cos`, `pow`, `min`, `max`) across all 3 backends |
| **v1.4** | `v1.4.0` | **Developer Tools & Flagship Apps:** `win_key_down(key)`, `rand_int(min, max)`, `rotc fmt [--check]`, `rotc test`, cross-platform release workflow + `install.sh`, playable `examples/pong.rot`, `examples/api_server.rot`, and `rot-web` share links + syntax highlight + `/docs` |

---

## 2. Compiler Architecture (`rotc` & `bootstrap/rotc.rot`)

```text
  .rot Modules (import "path.rot")
       │
       ▼
  0. Loader      (src/loader.rs)          ──► Recursive AST merge + cycle detection
  1. Lexer       (src/lexer.rs)           ──► SpannedToken stream + interpolation parts
  2. Parser      (src/parser.rs)          ──► AST (src/ast.rs)
  3. Checker     (src/checker.rs)         ──► Types, generics monomorphization, exhaustiveness, raw/mut/null safety
       │
       ├──────────────────────────┬──────────────────────────┐
       ▼                          ▼                          ▼
  4a. Cranelift Native       4b. C99 Backend            4c. Web JS Backend
  (src/codegen_native.rs)    (src/codegen_c.rs)         (src/codegen_js.rs)
  (src/rt_native.rs + ld)    out.c                      out.js (+ out.html)
  standalone .exe / binary                              Node.js / Browser
```

### Bootstrap Chain (Proven Automatically by `tests/bootstrap.rs`)
```text
  Gen 0: Rust rotc  ──► bootstrap/rotc.rot ──► rotc_self.exe (native Windows binary)
  Gen 1: rotc_self.exe ──► bootstrap/rotc.rot ──► gen1.js + gen1.c
  Gen 2: node gen1.js  ──► bootstrap/rotc.rot ──► gen2.js + gen2.c
  Proof: gen1.js === gen2.js  AND  gen1.c === gen2.c (byte-for-byte identical)
```

---

## 3. Types, Language Features & Safety

- **Primitives:** `i32`, `i64`, `f32`, `f64`, `bool`, `str`, `void`
- **Structs (value types):** `struct Vec3 { x: f32, y: f32, z: f32 }`
- **Tagged-Union Enums & Exhaustive `match`:** `enum Shape { Point, Circle(f64), Rect(f64, f64) }` + `Shape.Circle(2.0)` + compile-time exhaustiveness checking
- **Generics (monomorphized):** `struct Box<T> { value: T }`, `fn identity<T>(x: T) -> T` (explicit `Box<i32>(42)` and inferred `Box("rot")`)
- **Optionals (null safety):** `T?` with `none` and short-circuiting `??` coalescing
- **Dynamic Lists (reference handles):** `T[]` with `[]`, `[e1, e2]`, `xs[i]`, `xs[i] = v`, `len`, `push`, `pop`
- **Hash Maps (reference handles):** `Map<str, V>` with `map_new()`, `map_set`, `map_get` (`V?`), `map_has`, `map_remove`, `map_keys`, `len(m)`, `m[k]` (`V?`), and `m[k] = v` (`V`)
- **Loops:** `while`, `for i in 0..5`, `for i in 1..=5`, `for x in list_or_map`, `break`, `continue`
- **Modules:** `import "shapes.rot"` (deduplicated, cycle-checked)
- **Safety Guardrails:** immutable `let` (`var` for mutation), no implicit narrowing, null safety, `raw { ... }` required for `raw_*` pointer/memory builtins, and inline 4KB Cranelift stack probing (`enable_probestack`)

---

## 4. Standard Library Builtins

- **Lists & Maps:** `len`, `push`, `pop`, `map_new`, `map_set`, `map_get`, `map_has`, `map_remove`, `map_keys`
- **Strings:** `str_char_at`, `str_slice`, `str_from_char`, `str_starts_with`
- **Conversions:** `str_to_i32`, `str_to_f64`, `int_to_str`, `i64_to_str`, `float_to_str`
- **Growable String Builder:** `buf_new`, `buf_push`, `buf_push_char`, `buf_len`, `buf_clear`, `buf_to_str`
- **CLI, File I/O & Process:** `arg_count`, `arg_get`, `read_file`, `write_file`, `eprint`, `exit`
- **Raw Memory (inside `raw { ... }`):** `raw_alloc`, `raw_free`, `raw_write_u8`, `raw_read_u8`, `raw_write_i32`, `raw_read_i32`
- **2D Graphics (P3 ASCII PPM):** `gfx_new`, `gfx_clear`, `gfx_set_pixel`, `gfx_fill_rect`, `gfx_draw_line`, `gfx_save_ppm`
- **Networking (TCP Client & Server):** `net_http_get(host, port, path) -> str?`, `net_listen(host, port) -> i32`, `net_accept(server_id) -> i32`, `net_read(conn_id) -> str?`, `net_write(conn_id, data) -> bool`, `net_close(id)` (Winsock2 on Windows, POSIX sockets on Unix)
- **Math & Timing (3D Games / AI):** `math_sqrt`, `math_sin`, `math_cos`, `math_abs`, `math_floor`, `math_pow`, `math_min`, `math_max`, `time_ms() -> i64`, `sleep_ms(ms)`
- **Systems & Binary I/O:** `env_get(name) -> str?`, `write_bytes(path, data: i32[]) -> bool`, `read_bytes(path) -> i32[]?`
- **Real-Time Windowing & Threading (v1.0):** `win_open(title, w, h) -> i32`, `win_poll(id) -> bool`, `win_present(win_id, gfx_id) -> bool`, `win_close(id)`, `thread_id() -> i32`, `thread_cpu_count() -> i32`

---

## 5. CLI Usage

```bash
# Run the full v0.5 demo (modules, enums, generics, for loops, maps, raw, PPM graphics)
cargo run -- build examples/v05_demo/main.rot --native --run

# Web target: emit JS + browser HTML5 runner & run via Node.js
cargo run -- build examples/battle.rot --web --html --run

# Build and run the self-hosted Rot compiler (written in Rot)
cargo run -- build bootstrap/rotc.rot --native -o rotc_self.exe
./rotc_self.exe examples/battle.rot --out-js battle.js --out-c battle.c

# Run the complete test suite (unit, integration, v0.4 stdlib, v0.5 features, bootstrap proof)
cargo test
```
