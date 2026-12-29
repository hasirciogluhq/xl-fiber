# Changelog

## [0.8.3](https://github.com/hasirciogluhq/xl-fiber/compare/v0.8.2...v0.8.3) (2026-12-29)


### Bug Fixes

* name the package by its address ([5daeaf5](https://github.com/hasirciogluhq/xl-fiber/commit/5daeaf55e3721df89331dd408414e333a56322ad))

## [0.8.2](https://github.com/hasirciogluhq/xl-fiber/compare/v0.8.1...v0.8.2) (2026-12-29)


### Bug Fixes

* **ci:** publish release tags to the package index ([b50a2d9](https://github.com/hasirciogluhq/xl-fiber/commit/b50a2d9cf96b464955ae4f3f71929fce43fc30fa))

## [0.8.1](https://github.com/hasirciogluhq/xl-fiber/compare/v0.8.0...v0.8.1) (2026-12-29)


### Bug Fixes

* use xl-color v0.2.3 ([#19](https://github.com/hasirciogluhq/xl-fiber/issues/19)) ([6d5cb36](https://github.com/hasirciogluhq/xl-fiber/commit/6d5cb36a89a1df6ed1c3c12e911d064e40c88d68))

## [0.8.0](https://github.com/hasirciogluhq/xl-fiber/compare/v0.7.1...v0.8.0) (2026-12-26)


### Features

* TLS configuration per connection, client handshake, timeout inside shield ([a06ad59](https://github.com/hasirciogluhq/xl-fiber/commit/a06ad5951ec0fb2a7339faa3471b28f17e2b1dc7))

## [0.7.1](https://github.com/hasirciogluhq/xl-fiber/compare/v0.7.0...v0.7.1) (2026-12-26)


### Performance

* fewer system calls per request ([d00e739](https://github.com/hasirciogluhq/xl-fiber/commit/d00e739ab2339513c45521a7f465728565a2c75d))

## [0.7.0](https://github.com/hasirciogluhq/xl-fiber/compare/v0.6.0...v0.7.0) (2026-12-26)


### Features

* park idle connections without a fiber, add shutdownRead ([36323c8](https://github.com/hasirciogluhq/xl-fiber/commit/36323c8f9a85d7864871b974345b317ed320d17f))

## [0.6.0](https://github.com/hasirciogluhq/xl-fiber/compare/v0.5.0...v0.6.0) (2026-12-26)


### Features

* str writes, peerState for idle connections, TCP_NODELAY on all TCP ([08a31d7](https://github.com/hasirciogluhq/xl-fiber/commit/08a31d74b21901935bd3407c35d43500f14c97b5))

## [0.5.0](https://github.com/hasirciogluhq/xl-fiber/compare/v0.4.0...v0.5.0) (2026-12-26)


### ⚠ BREAKING CHANGES

* HttpServer, fiberContext and src/http.xl are removed. Trusted roots are those of xl-xls, so std's trustSetBundle no longer affects TlsStream. A TLS stream that ends without close_notify gives ERR_TRUNCATED. TlsListener takes TlsCredentials of xl-xls.

### Features

* take TLS from xl-xls and remove the HTTP server ([91838d5](https://github.com/hasirciogluhq/xl-fiber/commit/91838d53040aeb64af0d1e2fa60913fa4d853974))

## [0.4.0](https://github.com/hasirciogluhq/xl-fiber/compare/v0.3.0...v0.4.0) (2026-12-26)


### Features

* **http:** HttpServer.maxBody, the limit of a request body ([#12](https://github.com/hasirciogluhq/xl-fiber/issues/12)) ([fb18e2b](https://github.com/hasirciogluhq/xl-fiber/commit/fb18e2ba312b5ca175de5c59927d9faa9848623d))

## [0.3.0](https://github.com/hasirciogluhq/xl-fiber/compare/v0.2.1...v0.3.0) (2026-12-25)


### Features

* TLS, Unix domain sockets and parallel connects ([#10](https://github.com/hasirciogluhq/xl-fiber/issues/10)) ([9578af3](https://github.com/hasirciogluhq/xl-fiber/commit/9578af3fb292e4b5ff52465ef82b6e4c373d9e78))

## [0.2.1](https://github.com/hasirciogluhq/xl-fiber/compare/v0.2.0...v0.2.1) (2026-12-25)


### Bug Fixes

* keep the sources in src/ ([#8](https://github.com/hasirciogluhq/xl-fiber/issues/8)) ([bb20362](https://github.com/hasirciogluhq/xl-fiber/commit/bb20362171a7c972ade80ecd28a9ce831d524b83))

## [0.2.0](https://github.com/hasirciogluhq/xl-fiber/compare/v0.1.0...v0.2.0) (2026-12-25)


### Features

* **http:** serve any router, and end idle connections as soon as the server closes ([f3699a9](https://github.com/hasirciogluhq/xl-fiber/commit/f3699a9ea6610caf78ca7a05688dfbdbf03a66c2))

## 0.1.0 (2026-12-25)


### Features

* cancellation, timeouts, select, task groups, futures and synchronisation ([fdcf460](https://github.com/hasirciogluhq/xl-fiber/commit/fdcf4608fae812057d059b727942bdec3b62def3))
* **http:** an HTTP server with a fiber for each connection ([ef81a2c](https://github.com/hasirciogluhq/xl-fiber/commit/ef81a2c685455baa733526f58b7196ee1b1be767))
* **net:** TCP and UDP for fibers ([38f6fb0](https://github.com/hasirciogluhq/xl-fiber/commit/38f6fb0c488a6fcf278a797b3f812378f2f02661))
* Runtime on several threads, a pool for blocking calls and SharedChannel ([662ba16](https://github.com/hasirciogluhq/xl-fiber/commit/662ba1656efe21228d0d08c839224a1abf492a6a))


### Bug Fixes

* **context:** the switch assembles with the current xlc ([3b8adb7](https://github.com/hasirciogluhq/xl-fiber/commit/3b8adb711424ad8686cba024796f040ffcd0f45f))
