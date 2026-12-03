# Contributing

Thanks for your interest in Lusterna. Bug reports, feature requests, and pull requests are welcome.

## Issues

Open a GitHub issue for bugs and feature requests. For a bug, include what you ran, what you expected, and what happened.

Report security vulnerabilities as described in [SECURITY.md](SECURITY.md), not in a public issue.

## Pull requests

1. Fork the repository and create a branch from `main`.
2. Keep the change focused, and add or update tests where relevant.
3. Run the tests (see below).
4. Open a pull request against `main` that describes the change and why it is needed.

## Development setup

The [README](README.md#requirements) lists the tools you need.

```sh
just setup   # check out and build Aeneas and Charon
just lint    # cargo fmt --check, cargo check, cargo clippy
just test    # Rust and Lean tests
```

CI also runs the integration tests on pull requests once a maintainer approves the run.

## License

By contributing, you agree that your contributions are licensed under the [MIT License](LICENSE).
