# Changelog

## [3.11.1](https://github.com/vim-test/vim-test/compare/v3.11.0...v3.11.1) (2027-01-01)


### Bug Fixes

* define s:yarn_command in vuetestutils ([#972](https://github.com/vim-test/vim-test/issues/972)) ([594b7c4](https://github.com/vim-test/vim-test/commit/594b7c4293a6967cc47e7e02163a0588929d3cb7))
* **go:** leave target architecture build tags to Go ([#979](https://github.com/vim-test/vim-test/issues/979)) ([1684bf6](https://github.com/vim-test/vim-test/commit/1684bf601b433df7367f6b865add277bb3fe802d))

## [3.11.0](https://github.com/vim-test/vim-test/compare/v3.10.0...v3.11.0) (2026-12-22)


### Features

* **ruby:** add a runner for test-unit ([#966](https://github.com/vim-test/vim-test/issues/966)) ([6d969cf](https://github.com/vim-test/vim-test/commit/6d969cf10d22021365fad8ebd7520cf1c697dec6))


### Bug Fixes

* **go:** leave OS build tags to Go ([#963](https://github.com/vim-test/vim-test/issues/963)) ([0a8efcf](https://github.com/vim-test/vim-test/commit/0a8efcf1100508698297ab690017193c80dca3fb))

## [3.10.0](https://github.com/vim-test/vim-test/compare/v3.9.0...v3.10.0) (2026-12-14)


### Features

* Support named Testify subtests in Delve TestNearest ([#954](https://github.com/vim-test/vim-test/issues/954)) ([a21dbad](https://github.com/vim-test/vim-test/commit/a21dbad19299f610065887ef3b39b2523a17b772))

## [3.9.0](https://github.com/vim-test/vim-test/compare/v3.8.0...v3.9.0) (2026-12-04)


### Features

* disable color for TAP runner when strategy can't display it ([#942](https://github.com/vim-test/vim-test/issues/942)) ([d33babd](https://github.com/vim-test/vim-test/commit/d33babd18faa8c6fd73a47ce4db328da18f8d178))


### Bug Fixes

* ngtest name pattern (vim-test[#951](https://github.com/vim-test/vim-test/issues/951)) ([#952](https://github.com/vim-test/vim-test/issues/952)) ([5310cda](https://github.com/vim-test/vim-test/commit/5310cdab265585de860c31832c5fac4548afe637))

## [3.8.0](https://github.com/vim-test/vim-test/compare/v3.7.0...v3.8.0) (2026-11-05)


### Features

* Add vim-test-rex strategy ([#934](https://github.com/vim-test/vim-test/issues/934)) ([cb0efa3](https://github.com/vim-test/vim-test/commit/cb0efa3d0477bd4a754e4727e122a81a8360bd6a))


### Bug Fixes

* double escaping in Jest nearest test names ([#935](https://github.com/vim-test/vim-test/issues/935)) ([c7380e6](https://github.com/vim-test/vim-test/commit/c7380e6df9fc99db541affeb53293be5bb003206))
* preserve quoting when sending commands to ToggleTerm ([#936](https://github.com/vim-test/vim-test/issues/936)) ([6b93d68](https://github.com/vim-test/vim-test/commit/6b93d68c960608c73e26ea3582112c221838b881))

## [3.7.0](https://github.com/vim-test/vim-test/compare/v3.6.0...v3.7.0) (2026-11-04)


### Features

* add ghostty strategy ([#885](https://github.com/vim-test/vim-test/issues/885)) ([45f0450](https://github.com/vim-test/vim-test/commit/45f0450005d57cd0cb3bf5560534b59437ba71a8))
* add pytest.ini as a Python root marker ([#933](https://github.com/vim-test/vim-test/issues/933)) ([fe5de45](https://github.com/vim-test/vim-test/commit/fe5de45f059f30b18df9990ad99169f3cd2d2a70))

## [3.6.0](https://github.com/vim-test/vim-test/compare/v3.5.0...v3.6.0) (2026-10-30)


### Features

* language root marker detection ([#912](https://github.com/vim-test/vim-test/issues/912)) ([5bf1a7f](https://github.com/vim-test/vim-test/commit/5bf1a7f512e6f5d58497b52bae667c67d538a7a3))

## [3.5.0](https://github.com/vim-test/vim-test/compare/v3.4.0...v3.5.0) (2026-10-05)


### Features

* Add tsx and `TestNearest` support to node:test runner ([#918](https://github.com/vim-test/vim-test/issues/918)) ([79e9550](https://github.com/vim-test/vim-test/commit/79e9550c2337001a470bd8c87378dc8d4e8b9f4c))

## [3.4.0](https://github.com/vim-test/vim-test/compare/v3.3.1...v3.4.0) (2026-09-11)


### Features

* add vim-test-herdr strategy ([#916](https://github.com/vim-test/vim-test/issues/916)) ([032a68c](https://github.com/vim-test/vim-test/commit/032a68c71053f6f99c768ab0b5a119d97d6e1f9b))


### Bug Fixes

* correct endif in Ember runner ([#913](https://github.com/vim-test/vim-test/issues/913)) ([2831d66](https://github.com/vim-test/vim-test/commit/2831d66ccfa98293e99c8b5228344591ae117679))
* remove duplicate for test#scala#blooptest#test_file ([#915](https://github.com/vim-test/vim-test/issues/915)) ([619cf09](https://github.com/vim-test/vim-test/commit/619cf091565d05e5b16042ef9ba4dd13eda9b023))

## [3.3.1](https://github.com/vim-test/vim-test/compare/v3.3.0...v3.3.1) (2026-05-29)


### Bug Fixes

* escape spaces for busted --filter ([#909](https://github.com/vim-test/vim-test/issues/909)) ([d29ec99](https://github.com/vim-test/vim-test/commit/d29ec9976fd6b684488c908e6c7c72a3a7a0cb7f))

## [3.3.0](https://github.com/vim-test/vim-test/compare/v3.2.0...v3.3.0) (2026-05-07)


### Features

* add support for zig test having an identifier as a name ([#907](https://github.com/vim-test/vim-test/issues/907)) ([e0836df](https://github.com/vim-test/vim-test/commit/e0836dfbff601155d44af933cc1465e173f2dd8d))


### Bug Fixes

* calculation of last_position['line'] ([#905](https://github.com/vim-test/vim-test/issues/905)) ([b7ef5aa](https://github.com/vim-test/vim-test/commit/b7ef5aaae75bed49c10953f953ab07a5cdfb4c8d))
* make TestNearest search both directions for zig ([#903](https://github.com/vim-test/vim-test/issues/903)) ([e312c0e](https://github.com/vim-test/vim-test/commit/e312c0ef80c514cb0d516e2646d609bb920d8c02))

## [3.2.0](https://github.com/vim-test/vim-test/compare/v3.1.0...v3.2.0) (2026-05-06)


### Features

* Checking for multiline import statements in js/ts files ([#893](https://github.com/vim-test/vim-test/issues/893)) ([af35d53](https://github.com/vim-test/vim-test/commit/af35d532c649b47579e79852e5eca2945d85c837))

## [3.1.0](https://github.com/vim-test/vim-test/compare/v3.0.1...v3.1.0) (2026-04-13)


### Features

* add support for TypeScript with node:test runner ([#898](https://github.com/vim-test/vim-test/issues/898)) ([bca5139](https://github.com/vim-test/vim-test/commit/bca51394b5febc6e50492d88e8e124f5c5147087))


### Bug Fixes

* escape TestNearest for Flutter runner ([#900](https://github.com/vim-test/vim-test/issues/900)) ([bdd3400](https://github.com/vim-test/vim-test/commit/bdd3400bb9e64d541eadb9d22e38d17556d696dd))

## [3.0.1](https://github.com/vim-test/vim-test/compare/v3.0.0...v3.0.1) (2026-04-10)


### Bug Fixes

* detect PHP Behat using behat.yml or behat.yml.dist ([#896](https://github.com/vim-test/vim-test/issues/896)) ([316be18](https://github.com/vim-test/vim-test/commit/316be18a2dec1f235efa29e46e3b7698f033bf85))
