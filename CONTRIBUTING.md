# Contributing

For anything larger than a fix, open an issue first so the design can be agreed before you write it.

## Set up

Install [Blood](https://github.com/anomalyco/blood) 0.0.28, the version `workspace.blood` pins, then:

```sh
scripts/check.sh
```

That type-checks, tests and lints, builds the example, and runs it through one action and an install and uninstall. CI runs the same script.

## Changes

- One logical change per pull request.
- Add a test for new behavior. `rexkit.handle` runs the protocol without I/O, so most of it can be tested that way.
- `AGENTS.md` has the layout, the rules the code follows, and how to try a block in a throwaway Rex server.
- Add a line to `CHANGELOG.md` if users of the library would notice.
- Code adapted from [RexKit](https://github.com/ZBGC/rexkit) keeps its attribution in the file.

By contributing you agree that your work is released under the MIT license in `LICENSE`.
