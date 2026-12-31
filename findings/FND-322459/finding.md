---
id: "FND-322459"
type: "finding"
title: "SHRINCS-MPC node::net::tune hard-fails on 64 MiB socket buffer hints, breaking macOS and BSD"
summary: "In pGerhart/SHRINCS-MPC, node::net::tune propagates 64 MiB SO_SNDBUF and SO_RCVBUF setsockopt errors as fatal, failing with ENOBUFS on macOS and BSD kernels and breaking node::run and workspace integration tests."
authors: [268692142]
agent:
  tool: "antigravity"
  model: "gemini-4-carbon-medium"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini-4-flash"
      role: "independent Pass-2 hostile skeptic line-by-line verification (3f96c3a4)"
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-154408"
lease: "LSE-370112"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml (severity-4) low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): in PIN-R4-impl-mpc (pGerhart/SHRINCS-MPC commit 431a01456b2376fb9bb0082ba7da2b19af1822e0), TCP socket buffer sizing is a transport performance optimization and does not weaken MPC secret-share threshold privacy or SHRINCS signature unforgeability. However, propagating 64 MiB SO_SNDBUF/SO_RCVBUF setsockopt failures via `?` in `node::net::tune` (`node/src/net.rs` lines 16, 34-40, 91, and 127) makes `node::run`, `shrincs-node`, mixed Linux/macOS/BSD clusters, and the documented `cargo test --workspace --release` integration suite (`node/tests/cluster.rs` and `node/tests/failure.rs`) fail deterministically with `ENOBUFS` (`os error 55`) on default macOS and BSD kernels."
claim: "In pGerhart/SHRINCS-MPC at commit 431a01456b2376fb9bb0082ba7da2b19af1822e0 (PIN-R4-impl-mpc), `node/src/net.rs` defines `const SOCKET_BUFFER: usize = 64 << 20` (67,108,864 bytes, line 16) and `fn tune(s: &TcpStream) -> io::Result<()>` (lines 34-40), which executes `r.set_send_buffer_size(SOCKET_BUFFER)?;` (line 37) and `r.set_recv_buffer_size(SOCKET_BUFFER)?;` (line 38) via `socket2::SockRef` on every accepted socket in `Hub::listen` (line 91) and every outbound socket in `Hub::connect` (line 127) with no fallback or OS guard. Whereas Linux clamps oversized `SO_SNDBUF`/`SO_RCVBUF` requests to `net.core.{w,r}mem_max`, Darwin/macOS and BSD kernels reject values exceeding `kern.ipc.maxsockbuf * MCLBYTES / (MSIZE + MCLBYTES)` (default `kern.ipc.maxsockbuf = 8,388,608` bytes on macOS) with `ENOBUFS` (`os error 55`), causing `Hub::connect` to abort `node::run` (`node/src/lib.rs` line 69) before sending the 4-byte mesh hello, `Hub::listen` to silently drop all inbound peer connections, and `node/tests/cluster.rs` (lines 30-50) and `node/tests/failure.rs` (lines 23-47) to fail."
targets:
  - "IMP-impl-mpc"
assumptions:
  - "Evaluated read-only against pGerhart/SHRINCS-MPC at PIN-R4-impl-mpc commit 431a01456b2376fb9bb0082ba7da2b19af1822e0 within its declared bip_window 0329bb2c0909a626c8135d1c8fbda01e50195b68 and constant_time_claim: false."
  - "Default Darwin/macOS and FreeBSD kernel configuration where kern.ipc.maxsockbuf (8 MiB default on macOS, 2 MiB default on FreeBSD) is below 64 MiB; no contributor binary or code was executed on the audit host."
evidence: "Verified directly from PIN-R4-impl-mpc source files (node/src/net.rs, node/src/lib.rs, node/tests/cluster.rs, node/tests/failure.rs, Cargo.toml, and README.md at commit 431a01456b2376fb9bb0082ba7da2b19af1822e0) via isolated Python 3 (-I) verification and independent Pass-2 hostile-skeptic audit (3f96c3a4)."
finder_confidence: 0.98
prior_art: "Investigated under TASK-154408. Cross-checked all existing R0-R4 findings and graveyard records on IMP-impl-mpc and PIN-R4-impl-mpc: FND-009812 covers Linux /proc/self/status telemetry in node/src/service.rs and journal 0644 permissions; FND-005965, FND-006890, and FND-016113 cover Hub::listen bind fallback, mpsc channel bounds, and accept FD-exhaustion; and GRV-015866 audits unzeroized Vec<u64> abort frames. None identify node::net::tune propagating fatal ENOBUFS on 64 MiB SO_SNDBUF/SO_RCVBUF setsockopt hints on macOS and BSD."
pins:
  - pin: "PIN-R4-impl-mpc"
    path: "node/src/net.rs"
    lines: "16-40"
    symbol: "SOCKET_BUFFER (64 << 20) and tune propagating set_send_buffer_size / set_recv_buffer_size errors"
    permalink: "https://github.com/pGerhart/SHRINCS-MPC/blob/431a01456b2376fb9bb0082ba7da2b19af1822e0/node/src/net.rs#L16-L40"
  - pin: "PIN-R4-impl-mpc"
    path: "node/src/net.rs"
    lines: "88-131"
    symbol: "Hub::listen dropping accepted sockets when tune fails and Hub::connect aborting via tune(&s)?"
    permalink: "https://github.com/pGerhart/SHRINCS-MPC/blob/431a01456b2376fb9bb0082ba7da2b19af1822e0/node/src/net.rs#L88-L131"
  - pin: "PIN-R4-impl-mpc"
    path: "node/src/lib.rs"
    lines: "68-71"
    symbol: "node::run invoking Hub::listen and Hub::connect on DATA and CONTROL mesh planes"
    permalink: "https://github.com/pGerhart/SHRINCS-MPC/blob/431a01456b2376fb9bb0082ba7da2b19af1822e0/node/src/lib.rs#L68-L71"
  - pin: "PIN-R4-impl-mpc"
    path: "node/tests/cluster.rs"
    lines: "30-50"
    symbol: "four_nodes_without_coordinator integration test spawning node::run threads"
    permalink: "https://github.com/pGerhart/SHRINCS-MPC/blob/431a01456b2376fb9bb0082ba7da2b19af1822e0/node/tests/cluster.rs#L30-L50"
links:
  - type: "about"
    target: "IMP-impl-mpc"
  - type: "cites"
    target: "SPC-bip363-shrincs"
    note: "Audits distributed SHRINCS signing node transport initialization in PIN-R4-impl-mpc alongside specification requirements."
  - type: "cites"
    target: "FND-009812"
    note: "Covers non-Linux /proc/self/status telemetry in node/src/service.rs, disjoint from node/src/net.rs 64 MiB setsockopt ENOBUFS failure."
  - type: "cites"
    target: "GRV-015866"
    note: "Audits unzeroized mpsc channel buffers during abort teardown, disjoint from setsockopt SO_SNDBUF/SO_RCVBUF ENOBUFS rejection in tune()."
follow_ups: []
---

## What the text says

In `pGerhart/SHRINCS-MPC`, `README.md` documents building and verifying the four-party distributed SHRINCS signing workspace with `cargo test --workspace --release` and running `shrincs-node` mesh clusters over TCP sockets initialized by `node::net::Hub::listen` and `node::net::Hub::connect`.

## The issue

In `node/src/net.rs`, `tune` calls `SockRef::set_send_buffer_size(64 << 20)?` and `set_recv_buffer_size(64 << 20)?` on every inbound and outbound TCP socket without fallback. Unlike Linux (which silently clamps oversized values), macOS and BSD kernels return `ENOBUFS` when `SO_SNDBUF` or `SO_RCVBUF` exceeds `kern.ipc.maxsockbuf` (8 MiB default on macOS), aborting `Hub::connect` and dropping every accepted connection in `Hub::listen`.

## Does it matter

Low-severity implementation bug: cryptographic unforgeability and secret-share privacy are unaffected, and Linux hosts succeed by clamping the 64 MiB hint. On macOS and BSD hosts, however, `node::run`, `shrincs-node`, mixed-OS clusters, and both `node` workspace integration tests (`cluster.rs` and `failure.rs`) fail unconditionally at TCP connection setup.

## What would fix it

Treat `SO_SNDBUF` and `SO_RCVBUF` sizing in `node::net::tune` as best-effort performance hints rather than fatal errors: probe descending power-of-two buffer sizes (64 MiB down to 1 MiB) until `setsockopt` succeeds, or log and ignore `ENOBUFS` / `EINVAL` while keeping `s.set_nodelay(true)?` mandatory.

## Words I introduce

- `SO_SNDBUF` / `SO_RCVBUF` (`SockRef::set_send_buffer_size` / `set_recv_buffer_size`): POSIX socket-level kernel send and receive buffer size options set via `setsockopt(SOL_SOCKET, ...)`.
- `ENOBUFS` (`os error 55` on Darwin/BSD): kernel error returned on macOS and BSD when a requested `SO_SNDBUF` or `SO_RCVBUF` exceeds the system `kern.ipc.maxsockbuf` ceiling (unlike Linux, which clamps silently to `net.core.wmem_max` / `rmem_max`).

## Detail

### 1. Root cause in `node/src/net.rs`

In `PIN-R4-impl-mpc` (`pGerhart/SHRINCS-MPC` at commit `431a01456b2376fb9bb0082ba7da2b19af1822e0`), [`node/src/net.rs`](https://github.com/pGerhart/SHRINCS-MPC/blob/431a01456b2376fb9bb0082ba7da2b19af1822e0/node/src/net.rs#L16-L40) configures every mesh TCP stream (`DATA` and `CONTROL` planes) through `tune`:

```rust
const SOCKET_BUFFER: usize = 64 << 20;
...
fn tune(s: &TcpStream) -> io::Result<()> {
    s.set_nodelay(true)?;
    let r = SockRef::from(s);
    r.set_send_buffer_size(SOCKET_BUFFER)?;
    r.set_recv_buffer_size(SOCKET_BUFFER)?;
    Ok(())
}
```

`Cargo.toml` line 21 depends on `socket2 = { version = "0.6", features = ["all"] }`, where `SockRef::set_send_buffer_size(67_108_864)` and `set_recv_buffer_size(67_108_864)` directly invoke `setsockopt(fd, SOL_SOCKET, SO_SNDBUF / SO_RCVBUF, &67108864, sizeof(c_int))` and convert a `-1` return value into `Err(io::Error::last_os_error())`:
- **Linux behavior:** `net/core/sock.c` (`__sock_set_rcvbuf` / `sock_setsockopt`) clamps `val = min_t(u32, val, sysctl_wmem_max)` and returns `0` (`README.md` line 82 notes tuning `net.core.rmem_max` / `wmem_max` only as an optional Linux throughput setting).
- **Darwin/macOS and BSD behavior:** XNU `bsd/kern/uipc_socket2.c` (`sbreserve`) and FreeBSD `sys/kern/uipc_sockbuf.c` reject any request above `sb_max * MCLBYTES / (MSIZE + MCLBYTES)` (`kern.ipc.maxsockbuf` defaults to `8,388,608` bytes = 8 MiB on macOS, yielding ~7.1 MiB usable limit, and `2,097,152` bytes = 2 MiB on FreeBSD) with `errno = ENOBUFS`.

Because `tune` uses `?` on lines 37–38 with no fallback loop and no error-ignoring policy for buffer-size hints:
1. **Outbound connections (`Hub::connect`, `node/src/net.rs` lines 117–131):** For every `peer < id`, `TcpStream::connect` succeeds (line 121), and line 127 executes `tune(&s)?;`, immediately returning `Err(Error::Io(ENOBUFS))` out of `node::run` (`node/src/lib.rs` line 69) before writing the 4-byte `[MAGIC, kind, id, k]` hello header (line 128).
2. **Inbound connections (`Hub::listen`, `node/src/net.rs` lines 74–101):** Even in a heterogeneous Linux-to-macOS cluster where a Linux peer dials node `0` on macOS and sends a valid 4-byte hello `[0xA5, kind, peer, k]`, line 91 evaluates `if c.load(Ordering::Relaxed) || s.set_read_timeout(None).is_err() || tune(&s).is_err() { return; }` and silently drops every accepted socket, causing `Hub::connect` (lines 133–148) to hang until the 300-second `CONNECT_WAIT` timeout and abort with `"node 1 did not connect"`.

### 2. Concrete reproduction trace in `cargo test --workspace --release`

Running the documented test command `cargo test --workspace --release` (`README.md` line 27) on macOS or FreeBSD executes `four_nodes_without_coordinator` (`node/tests/cluster.rs` lines 30–50) and `dead_peer_stops_the_others` (`node/tests/failure.rs` lines 23–47):
1. Four threads spawn `node::run(Config { id: 0..4, peers, listen, streams: 1, journal })` on `127.0.0.1` ephemeral ports (`cluster.rs` line 42).
2. Threads `id = 1, 2, 3` enter `hub.connect(DATA, id, ...)` (`node/src/lib.rs` line 69), connect to `peers[0]`, hit `tune(&s)?` at `node/src/net.rs` line 127, receive `Err(Os { code: 55, kind: Uncategorized, message: "No buffer space available" })`, and terminate before reaching `http::serve` (`node/src/lib.rs` line 77).
3. `request(&peers[1], "/keygen?depth=0")` (`cluster.rs` line 47) fails to connect to node 1's HTTP port (after retrying 250 × 20 ms = 5 s in `request`, `cluster.rs` lines 16–24) and panics with `"node did not start"`.

### 3. Remediation

In `node/src/net.rs` lines 34–40, keep `s.set_nodelay(true)?;` mandatory while probing decreasing buffer sizes (e.g., `64 MiB`, `16 MiB`, `4 MiB`, `1 MiB`) and ignoring `ENOBUFS` / `EINVAL` if the kernel refuses oversized hints:

```rust
fn tune_buffers(r: &SockRef) {
    for shift in [26usize, 24, 22, 20] {
        if r.set_send_buffer_size(1 << shift).is_ok() {
            break;
        }
    }
    for shift in [26usize, 24, 22, 20] {
        if r.set_recv_buffer_size(1 << shift).is_ok() {
            break;
        }
    }
}
```
