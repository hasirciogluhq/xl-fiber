# xl-fiber

An asynchronous runtime for [xlang](https://github.com/hasirciogluhq/xlang): fibers, scheduling, timers and async I/O.
It plays the role tokio plays for Rust or boost::asio for C++.

> xl-fiber is an independent third-party library, not affiliated with the official xlang project.

A fiber has its own stack, so code that waits is written like code that blocks: there is no `async` or `await`, and any
function can suspend.

## Features

| Module | What it has |
|---|---|
| `park` | `Woke`: why a parked connection (`TcpStream.park`, `TlsStream.park`) was handed back |
| `runtime` | `FiberContext`, a single-threaded scheduler and I/O reactor: `spawn`, `run`, `runFor`, `poll`, `stop`, `shutdown`; `sleepFor`, `yieldNow`, `read`, `write`; `timeout`, `shield`, `select`; `postRemote` from other threads |
| `multi` | `Runtime(threads)`, a context on each of several OS threads: `spawn`, `spawnOn`, `blockOn`, `wait`, `shutdown` |
| `group` | `TaskGroup`: tasks that are waited for and cancelled together, and never outlive the group |
| `future` | `Future<T>`: a task with a result |
| `channel` | `Channel<T>` (bounded or `UNBOUNDED`), `Oneshot<T>`, `Broadcast<T>`, `Watch<T>` |
| `shared` | `SharedChannel<T>` between fibers of different threads |
| `sync` | `Mutex`, `RwLock`, `Semaphore`, `Event`, `Notify`, `WaitGroup`, `Barrier`, `Interval` |
| `net` | `TcpListener`, `TcpStream` (`readLine`, `readExact`, `readAll`, `write`), `TlsStream`, `TlsListener`, `UdpSocket`, `listenTcp`, `connectTcp` (Happy Eyeballs), `connectTls`, `listenTls`, `bindUdp` |
| `unix` | `UnixListener`, `UnixStream` (the same reads and writes as `TcpStream`), `listenUnix`, `connectUnix`, `removeSocket`; Linux and macOS, `ERR_UNSUPPORTED` elsewhere |
| `blocking` | `blocking(&ctx, f)` runs a call that blocks on a pool of OS threads |
| `context`, `stack` | The context switch, in assembly for x86-64 (System V, Windows) and arm64, and pooled stacks with guard pages |

**Cancellation.** `Task.cancel()` ends the wait a task is in and every later one, so the task can clean up and return.
`ctx.timeout(ms, f)` does the same to the waits inside `f`, and timeouts nest. An interrupted wait says so in its result:
`false`, `None` or an error code. `ctx.shield(f)` puts both off for cleanup that has to wait; a `timeout` started inside
the shield works as usual, to bound that cleanup.

The time of a `timeout` counts from the first wait inside `f` (a nested `timeout` or a `shield` starts the outer one at
once), so an `f` that does not wait costs no reading of the clock, and what `f` computes before that wait comes on top of
`ms`. From then on all its waits share one deadline. After a read that got less than asked for, a `TcpStream`
waits for readiness before it reads again.

## Install

```sh
xl pkg install github.com/hasirciogluhq/xl-fiber
```

TLS comes from [xl-xls](https://github.com/hasirciogluhq/xl-xls), which is installed with it. There is no HTTP here.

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

More in `examples/`: `tour.xl` shows most pieces, `echo.xl` is a TCP server.

The package index (`github.com/hasirciogluhq/xl-fiber`) exports everything; a module such as `runtime` or `channel` can
also be imported on its own.

A closure made with `||` uses the variables of the function around it. When the fiber may outlive that function, or is
started in a loop, use `move ||` and hand it pointers: `local rt := &ctx`.

## Connections

- **Writing:** `write` takes a `str` slice or a `String` and sends all of it, without a copy. The result is its length, or
  why not all of it went; how much did go is then not known.
- **Idle connections:** `peerState()` tells, without waiting, whether the peer is `Quiet`, has `Closed`, or has sent
  `Data` that nothing has read. A pool asks it before it uses a connection again. Over TLS, session tickets and key
  updates do not count as data.
- **TCP_NODELAY:** on for connections from `connectTcp`, a listener, `connectTls` and `TlsListener`, so small writes
  leave at once. `setNoDelay(false)` lets the system gather them.

## Idle connections without a fiber

A fiber that waits for the next request keeps its stack. `park` gives the wait to the runtime instead: the fiber returns,
a small record stays with the poller, and `f(why)` runs on a new fiber of the same thread.

```xl
fn serve(c: *TcpStream) {
    c.park(60000, move |why: Woke| {
        if why != Woke.Ready || !answerOneRequest(c) {
            delete c
            return
        }
        serve(c)
    })
}
```

- **`why`:** `Ready` (bytes are there), `Closed` (by the peer, or by `close` or `shutdownRead` on this side), `TimedOut`,
  or `Stopped` (`shutdown` or `cancelAll` of the context). Each parked connection hears exactly one of them.
- **Ready at once:** bytes that are buffered or decrypted already run `f` straight away, never from inside `park`. A TLS
  record without data, such as a session ticket, does not.
- **The connection:** `TcpStream` or `TlsStream`, made with `new`, and left alone until `f` runs: no read, no `delete`.
- **Memory:** 10,000 idle connections on macOS arm64 took 34 KiB each with a waiting fiber and 0.3 KiB parked. With TLS
  it was 91 KiB and 34 KiB; most of what stays is the record buffers of xl-xls. The fiber numbers are for 64 KiB stacks.
- **`shutdownRead`:** ends receiving on a connection; reads give what is buffered, then the end of the stream.

## TLS

`connectTls` and `listenTls` give a `TlsStream`, which reads and writes like a `TcpStream`. A client always verifies the
certificate chain and the host name against the trusted roots of xl-xls: those of the system, unless its `trustSetBundle`
put others in their place.

- **ALPN:** pass the protocols as the last argument of `connectTls` or `listenTls`; `stream.protocol()` is the one chosen.
- **Per connection:** `connectTls(&ctx, host, port, &config)` takes a `TlsClientConfig` of xl-xls: `roots` to trust in place
  of the process ones, `credentials` to show a server that asks for a certificate, `protocols` and versions. Add xl-xls to
  your dependencies to build one.
- **Over an open connection:** `tcp.handshake(host)`, or `tcp.handshake(host, &config)`, starts TLS as a client after a
  CONNECT proxy or a STARTTLS exchange. It takes over the connection, and refuses it when bytes were received and not read.
- **End of the stream:** a peer ends it with close_notify. A connection that closes without it gives `ERR_TRUNCATED`,
  because the data may have been cut off.
- **Servers:** call `listener.acceptTcp()` in the accept loop and `listener.handshake(&conn)` on a fiber of the
  connection, inside `ctx.timeout`. `accept()` does both on the calling fiber, so a silent client holds up the others.
- **Interruption:** a cancellation or timeout while a read waits for data keeps the stream. One that lands in a `write`,
  or after the TLS layer has begun to read, breaks it (`ERR_TLS` from then on).

```xl
local server := &listener
while true {
    local got := listener.acceptTcp()
    if got.isErr() { break }
    local conn := new TcpStream(&ctx, -1)       // on the heap: the fiber outlives this loop round
    *conn = got.unwrap()
    ctx.spawn(move || {
        local shaken := server.handshake(conn)  // inside ctx.timeout in a real server
        delete conn
        if shaken.isOk() {
            local stream := shaken.unwrap()
            stream.write(String("hello\n"))
        }
    })
}
```

## Development

```sh
xl test                                        # build and run test/*.test.xl
xl run examples/tour.xl
test/run.sh                                    # what CI runs: -O0, -O2 and -O3, and the examples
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
- A TLS session ticket or key update counts as the TLS layer having begun to read: a timeout that lands right after one,
  before the data, breaks the stream. `peerState` takes in what has already come.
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
