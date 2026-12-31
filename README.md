<p align="center">
  <img src="./assets/header-schematic.svg?v=1" alt="Rot // Self-Hosting Programming Language Spec Header" width="100%" />
</p>

<p align="center">
  <a href="https://github.com/theneotic/rot/releases/tag/v1.4.0"><img src="https://img.shields.io/badge/RELEASE-v1.4.0-111318?style=flat&amp;logo=target&amp;logoColor=FF2A2A&amp;labelColor=0A0B0E" alt="Release v1.4.0" /></a>
  <a href="https://github.com/theneotic/rot/releases"><img src="https://img.shields.io/badge/TESTS-159%20%2F%20159%20PASS-111318?style=flat&amp;logo=checkmarx&amp;logoColor=10B981&amp;labelColor=0A0B0E" alt="Tests 159/159 Pass" /></a>
  <a href="#02--bootstrap-proof"><img src="https://img.shields.io/badge/BOOTSTRAP-GEN1%20%3D%3D%3D%20GEN2-111318?style=flat&amp;logo=target&amp;logoColor=00E5FF&amp;labelColor=0A0B0E" alt="Bootstrap Verified" /></a>
  <a href="./SPEC.md"><img src="https://img.shields.io/badge/SPEC-DOC-111318?style=flat&amp;logo=readthedocs&amp;logoColor=FF2A2A&amp;labelColor=0A0B0E" alt="Language Spec" /></a>
  <a href="./AGENTS.md"><img src="https://img.shields.io/badge/AI_AGENTS-AGENTS.md-111318?style=flat&amp;logo=openai&amp;logoColor=00E5FF&amp;labelColor=0A0B0E" alt="AI Agents Guide" /></a>
  <a href="https://theneotic.github.io/rot-web/"><img src="https://img.shields.io/badge/PLAYGROUND-LIVE-111318?style=flat&amp;logo=webgl&amp;logoColor=00E5FF&amp;labelColor=0A0B0E" alt="Live Playground" /></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/LICENSE-MIT-111318?style=flat&amp;logo=opensourceinitiative&amp;logoColor=10B981&amp;labelColor=0A0B0E" alt="MIT License" /></a>
</p>

<p align="center">
  <a href="#01--architecture"><code>01 // ARCHITECTURE</code></a> &nbsp;·&nbsp;
  <a href="#02--bootstrap-proof"><code>02 // BOOTSTRAP</code></a> &nbsp;·&nbsp;
  <a href="#03--language-spec"><code>03 // LANGUAGE</code></a> &nbsp;·&nbsp;
  <a href="#04--quickstart"><code>04 // QUICKSTART</code></a> &nbsp;·&nbsp;
  <a href="#05--roadmap"><code>05 // ROADMAP</code></a> &nbsp;·&nbsp;
  <a href="./llms.txt"><code>llms.txt</code></a>
</p>

<br />

<p align="center">
  <img src="./assets/divider-spec.svg" alt="Divider Spec" width="100%" />
</p>

<br />

<a id="01--architecture"></a>
## 01 // ARCHITECTURE

> **One language. Three targets. Zero runtime bloat.** Write `.rot` once and compile to standalone **native machine code** (via Cranelift, no C compiler required), portable **ISO C99**, or browser-safe **ES2020+ JavaScript + HTML5 runner**.

<p align="center">
  <img src="./assets/pipeline-arch.svg?v=1" alt="Rot Compiler Pipeline Architecture" width="100%" />
</p>

> Prebuilt `rotc` binaries are published under [**Releases**](https://github.com/theneotic/rot/releases/tag/v1.4.0). The compiler source code (`rotc`) is kept private.

<br />

<p align="center">
  <img src="./assets/divider-spec.svg" alt="Divider Spec" width="100%" />
</p>

<br />

<a id="02--bootstrap-proof"></a>
## 02 // BOOTSTRAP PROOF

> Rot is **self-hosting**: its own compiler (5,089 lines written 100% in Rot) compiles into a native executable and reproduces **byte-for-byte identical** JavaScript and C99 across generations.

<p align="center">
  <img src="./assets/bootstrap-proof.svg?v=1" alt="NODE_01 // Bootstrap Fixed-Point Proof" width="100%" />
</p>

<br />

<p align="center">
  <img src="./assets/divider-spec.svg" alt="Divider Spec" width="100%" />
</p>

<br />

<a id="03--language-spec"></a>
## 03 // LANGUAGE

A complete multi-file Rot program combining **modules**, **tagged-union enums**, **monomorphized generics**, **`for` loops**, **`Map<str, V>`**, **null safety**, **`raw` memory**, and **2D P3 PPM graphics**:

```rot
import "shapes.rot"

enum Shape { Point, Circle(f64), Rect(f64, f64) }
struct Box<T> { value: T }

fn area(s: Shape) -> f64 {
    match s {
        Shape.Point => return 0.0
        Shape.Circle(r) => return 3.14159 * r * r
        Shape.Rect(w, h) => return w * h
    }
}

fn main() {
    let b = Box("Rot v0.5")
    print("{b.value} // circle={area(Shape.Circle(2.0))}")

    var scores: Map<str, i32> = map_new()
    scores["neotic"] = 100
    print("top={scores["neotic"] ?? 0}")

    for i in 1..=3 {
        print("step {i}")
    }

    raw {
        let p = raw_alloc(16)
        raw_write_i32(p, 0, 2026)
        print("raw={raw_read_i32(p, 0)}")
        raw_free(p)
    }

    let canvas = gfx_new(16, 16)
    gfx_fill_rect(canvas, 3, 3, 10, 10, 88, 166, 255)
    gfx_save_ppm(canvas, "demo_out.ppm")
}
```

### Feature Matrix

| Pillar | Capabilities |
| :--- | :--- |
| **Types & Data** | `i32` · `i64` · `f32` · `f64` · `bool` · `str` · `void` · `struct` · `enum` · `T?` · `T[]` · `Map<str, V>` · `<T>` generics |
| **Safety** | Immutable `let` by default · no implicit narrowing · `??` null unwrap required · exhaustive `match` · `raw { ... }` unsafe gate · bounds-checked lists & maps |
| **Control Flow** | `if / else if / else` · `while` · `for i in 0..5` · `for i in 1..=5` · `for x in items` · `match` · `break` · `continue` |
| **Standard Library** | `len` · `push` · `pop` · `map_*` · `str_*` · `buf_*` · `arg_*` · `env_get` · `read/write_file` · `read/write_bytes` · `raw_*` · `gfx_*` · `math_*` · `time_ms` · `sleep_ms` · `net_*` (client & server) |

> Full grammar, type rules, precedence table, and builtin signatures live in [`SPEC.md`](SPEC.md).

<br />

<p align="center">
  <img src="./assets/divider-spec.svg" alt="Divider Spec" width="100%" />
</p>

<br />

<a id="04--quickstart"></a>
## 04 // QUICKSTART

Install `rotc.exe` & `rotc_self.exe` on Windows in one command (adds `%LOCALAPPDATA%\rot\bin` to your User `PATH`), try it instantly in the [**Live Browser Playground**](https://theneotic.github.io/rot-web/), or download manually from [**Releases `v1.3.0`**](https://github.com/theneotic/rot/releases/tag/v1.3.0):

```powershell
# Install rotc + rotc_self on Windows
irm https://raw.githubusercontent.com/theneotic/rot/main/install.ps1 | iex
```

```powershell
# 1. Run a real native HTTP/1.1 server written 100% in Rot
rotc build examples\server.rot --native --run

# 2. Compile & run the multi-file v0.5 showcase as a standalone native .exe (no C compiler needed)
rotc build examples\v05_demo\main.rot --native --run

# 3. Compile & run in Node.js + emit a self-contained browser runner (out.html)
rotc build examples\battle.rot --web --html --run

# 4. Run Rot's self-hosted compiler (compiled from Rot itself)
rotc_self examples\battle.rot --out-js battle.js --out-c battle.c
node battle.js
```

```text
VERIFICATION // 132 / 132 TESTS PASSING
├─ unit tests            118 passed  (lexer · parser · checker · c99 · js · cranelift · linker · rt_native)
├─ integration parity      5 passed  (native exe === Node.js parity across main, showcase, battle)
├─ stdlib & probestack     3 passed  (lists · strings · 50KB buf · fs · cli · exit · 48-field probestack)
├─ v0.5 feature suite      3 passed  (modules · enums/match · generics · maps · raw · PPM · TCP loopback)
├─ v0.6 universal suite    2 passed  (native HTTP server + client · math · time · env · binary I/O parity)
└─ bootstrap fixed point   1 passed  (Gen 0 → Gen 1 → Gen 2 byte-for-byte identity in JS & C99)
```

<br />

<p align="center">
  <img src="./assets/divider-spec.svg" alt="Divider Spec" width="100%" />
</p>

<br />

<a id="05--roadmap"></a>
## 05 // EVOLUTION

| Release | Stage | Headline |
| :--- | :---: | :--- |
| `v0.1.0` | **Stage 1** | Core lexer, parser, and C99 transpiler |
| `v0.2.0` | **Stage 1** | Static types, structs, optionals (`T?` / `??`), string interpolation, `--web` JS & HTML5 backend |
| `v0.3.0` | **Stage 2** | Direct standalone native executables via Cranelift + `#![no_std]` runtime + embedded `ld.exe` |
| `v0.4.0` | **Stage 3** | Dynamic lists (`T[]`), 24 stdlib builtins, inline stack probing, and self-hosting compiler |
| `v0.5.0` | **Stage 4** | Modules, tagged-union `enum`/`match`, monomorphized generics, `for` loops, `Map<str, V>`, `raw`, `gfx`, TCP HTTP GET |
| `v0.6.0` | **Stage 5** | Native TCP/HTTP server (`net_listen`/`accept`/`read`/`write`/`close`), `math_*`, `time_ms`/`sleep_ms`, `env_get`, binary I/O |
| `v1.0.0` | **Stage 6** | Win32 desktop windowing (`win_*` + `cube3d.rot`), `thread_*`, Rot PE32+ emitter, `rotc pkg` + `rot_modules/`, `rotc lsp`, VS Code extension |
| `v1.1.0` | **Stage 7** | Progressive Disclosure: Easy Mode scripts (`print("hi")`, `a = 1, b = 2`) + full Systems Mode in the same file across all 3 backends |
| `v1.2.0` | **Stage 8** | Interactive `input(prompt: str) -> str` builtin across Native, C99, JS, LSP, and inline browser terminal |
| `v1.3.0` | **Stage 9** | Signature Flow Syntax: pipes (`\|>`, `\|> print`), inline `=>` branches, and short aliases (`num`, `int`, `sqrt`, `pow`, etc.) |
| **`v1.4.0`** | **Current** | `win_key_down`, `rand_int`, `rotc fmt`, `rotc test`, cross-platform releases, `install.sh`, Pong game, JSON API server, web `/docs` & share links |

---

<br />

<p align="center">
  <a href="https://github.com/theneotic">
    <img src="https://img.shields.io/badge/AUTHOR-github.com%2Ftheneotic-111318?style=flat&amp;logo=github&amp;logoColor=FF2A2A&amp;labelColor=0A0B0E" alt="github.com/theneotic" />
  </a>
  &nbsp;&nbsp;
  <a href="https://github.com/theneotic/rot/releases">
    <img src="https://img.shields.io/badge/RELEASES-v1.4.0-111318?style=flat&amp;logo=git&amp;logoColor=00E5FF&amp;labelColor=0A0B0E" alt="Releases" />
  </a>
  &nbsp;&nbsp;
  <a href="./SPEC.md">
    <img src="https://img.shields.io/badge/SPEC-v1.4.0-111318?style=flat&amp;logo=readthedocs&amp;logoColor=10B981&amp;labelColor=0A0B0E" alt="Spec" />
  </a>
</p>

<p align="center">
  <img src="./assets/terminal-signature.svg?v=1" alt="The-Neotic // Rot Terminal Signature" width="100%" />
</p>
