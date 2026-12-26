# xl-fiber

An asynchronous runtime for [xlang](https://github.com/hasirciogluhq/xlang): fibers, scheduling, timers and async I/O.
It plays the role tokio plays for Rust or boost::asio for C++.

> xl-fiber is an independent third-party library, not affiliated with the official xlang project.

A fiber has its own stack, so code that waits is written like code that blocks: there is no `async` or `await`, and any
function can suspend.

## Features

| Module | What it has |
|---|---|
| `runtime` | `FiberContext`, a single-threaded scheduler and I/O reactor: `spawn`, `run`, `runFor`, `poll`, `stop`, `shutdown`; `sleepFor`, `yieldNow`, `read`, `write`; `timeout`, `shield`, `select`; `postRemote` from other threads |
| `multi` | `Runtime(threads)`, a context on each of several OS threads: `spawn`, `spawnOn`, `blockOn`, `wait`, `shutdown` |
| `group` | `TaskGroup`: tasks that are waited for and cancelled together, and never outlive the group |
| `future` | `Future<T>`: a task with a result |
| `channel` | `Channel<T>` (bounded or `UNBOUNDED`), `Oneshot<T>`, `Broadcast<T>`, `Watch<T>` |
| `shared` | `SharedChannel<T>` between fibers of different threads |
| `sync` | `Mutex`, `RwLock`, `Semaphore`, `Event`, `Notify`, `WaitGroup`, `Barrier`, `Interval` |
| `net` | `TcpListener`, `TcpStream` (`readLine`, `readExact`, `readAll`, `write`), `TlsStream`, `TlsListener`, `UdpSocket`, `listenTcp`, `connectTcp` (Happy Eyeballs), `connectTls`, `listenTls`, `bindUdp` |
| `unix` | `UnixListener`, `UnixStream` (the same reads and writes as `TcpStream`), `listenUnix`, `connectUnix`, `removeSocket`; Linux and macOS, `ERR_UNSUPPORTED` elsewhere |
| `http` | `HttpServer`: the router of `std/http`, or one of your own, with a fiber for each connection |
| `blocking` | `blocking(&ctx, f)` runs a call that blocks on a pool of OS threads |
| `context`, `stack` | The context switch, in assembly for x86-64 (System V, Windows) and arm64, and pooled stacks with guard pages |

**Cancellation.** `Task.cancel()` ends the wait a task is in and every later one, so the task can clean up and return.
`ctx.timeout(ms, f)` does the same to the waits inside `f`, and timeouts nest. An interrupted wait says so in its result:
`false`, `None` or an error code. `ctx.shield(f)` puts both off for cleanup that has to wait.

## Install

```sh
xl pkg install github.com/hasirciogluhq/xl-fiber
```

It needs xl-std v1.13.0 or newer (`Connection.maxBody`).

## Example

```xl
from "github.com/hasirciogluhq/xl-fiber/runtime" import FiberContext
from "github.com/hasirciogluhq/xl-fiber/channel" import Channel

@entry fn main() -> i32 {
    local ctx := FiberContext()
    local ch := Channel<i64>(&ctx, 4)
    local total: i64 = 0
    ctx.spawn(|| {
        for i in 1..=100 { ch.send(i) }
        ch.close()
    })
    ctx.spawn(|| {
        for v in ch { total += v }
    })
    ctx.run()
    return 0
}
```

More in `examples/`: `tour.xl` shows most pieces, `echo.xl` is a TCP server, `http.xl` an HTTP server on every CPU.

Import modules such as `runtime` and `channel` directly. Because of a compiler bug, generic functions that take closures
fail when they are reached through `index`.

A closure made with `||` uses the variables of the function around it. When the fiber may outlive that function, or is
started in a loop, use `move ||` and hand it pointers: `local rt := &ctx`.

## Development

```sh
xl test                                        # build and run test/*.test.xl
xl run examples/tour.xl
test/run.sh                                    # what CI runs: -O0 and -O2, and the examples
```

CI runs on Linux (x86-64, arm64) and Windows (x86-64). The macOS runners are off for now, so the macOS code is only
type-checked there.

## Releases

Releases are made by [release-please](https://github.com/googleapis/release-please) from [Conventional Commits](https://www.conventionalcommits.org/) on `main` (`feat: ...`, `fix: ...`). It keeps a release pull request open; merging it writes `CHANGELOG.md`, tags the merge commit and creates the GitHub release. `version.xl` is set in the same step.

## Known limitations

- A task stays on the thread it was started on: `Runtime` hands tasks out in turn and does not move them later.
- The objects of `channel`, `sync`, `future` and `group` belong to one `FiberContext`. Only `SharedChannel`, `postRemote`
  and `stop` cross threads.
- `connectTcp` follows RFC 8305 (Happy Eyeballs): a new attempt every 250 ms while one is pending. A timeout does not cut the DNS
  lookup short.
- TLS on fibers (`connectTls`, `listenTls`) verifies the certificate chain and the host name against the system roots. A
  cancellation or timeout that interrupts a TLS record breaks that stream (`ERR_TLS` from then on). A server's `accept` runs
  the handshake on the calling fiber, so accept in a loop and spawn a fiber for each connection.
- A fiber that computes for long without waiting holds up its context; call `yieldNow` or use `blocking`.
- On Windows only sockets are watched; pipes are retried every millisecond.
- Unix sockets are not on Windows, nor on CPUs other than x86-64 and arm64. `listenUnix` does not remove a socket file left by an
  earlier run (`removeSocket` does); `connectUnix` waits for the kernel's backlog on the `blocking` pool, so a timeout does not cut
  that wait short.
- A fiber's stack is 256 KiB and does not grow (`ctx.stackSize` changes it for new fibers).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Open pull requests against `main`.

## License

[Apache License 2.0](LICENSE)
