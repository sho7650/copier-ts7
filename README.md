# copier-ts7

A [Copier](https://copier.readthedocs.io/) template for TypeScript 7 projects that can take in template updates later. It is the updatable version of [ts7-template](https://github.com/sho7650/ts7-template): the same stack, delivered with `copier update` instead of a one-time copy.

Generated projects use a Nix flake dev shell + direnv, Node.js 26, pnpm 12, TypeScript 7, Vitest 5 (80% coverage), oxlint + oxlint-tsgolint and oxfmt, with GitHub Actions CI. The design decisions are in [template/docs/template-decisions.md](template/docs/template-decisions.md).

## Requirements

- [Nix](https://nixos.org/download/) with flakes enabled
- [direnv](https://direnv.net/), ideally with [nix-direnv](https://github.com/nix-community/nix-direnv)

Supported systems: `aarch64-darwin`, `aarch64-linux`, `x86_64-linux`.

## Create a project

```sh
nix run github:sho7650/copier-ts7#copier -- copy gh:sho7650/copier-ts7 my-app
cd my-app && direnv allow
pnpm install          # creates pnpm-lock.yaml
git init -b main && git add -A && git commit -m "chore: initial commit from copier-ts7"
pnpm run check
```

Copier asks for:

| Question       | Default         | Notes                                                                  |
| -------------- | --------------- | ---------------------------------------------------------------------- |
| `project_name` | the folder name | npm package name rules; `@scope/name` is allowed                       |
| `description`  | empty           | optional; one line                                                     |
| `author_name`  | none (required) | one line; copyright holder in `LICENSE` and `author` in `package.json` |

The template needs copier 9.19.0 or later; `#copier` above is that copier, the same one generated projects use to update. No `--trust` is needed: the template runs no tasks, migrations or Jinja extensions.

## Update a project

In the generated project, with a clean working tree:

```sh
nix run .#update
```

Earlier answers are reused, so nothing is asked. Copier merges the template's changes into the project's files. `README.md`, `LICENSE`, `CLAUDE.md` and `docs/decisions.md` belong to the project and are never overwritten. Each release's changes are described in the [release notes](https://github.com/sho7650/copier-ts7/releases).

Projects generated from v0.1.0 have an update app whose copier is too old for the current template. Update them once with that template's copier, then commit the result: the new update app needs a file the update adds, and Nix only sees files that Git tracks.

```sh
nix run github:sho7650/copier-ts7#copier -- update --defaults
pnpm install && pnpm run check    # after resolving any conflicts
git add -A && git commit -m "chore: update from copier-ts7"
```

After that, `nix run .#update` works again.

## Developing the template

The files under `template/` become the generated project. The repository root holds `copier.yml`, the tests and this README, none of which are generated.

```sh
direnv allow                  # copier, bats, actionlint and jq
bats tests/generate.bats tests/questions.bats   # fast: generated files and answer validation
bats tests/                   # also builds and checks a generated project (slow)
```

The tests generate from a committed snapshot of the working tree, so uncommitted changes are tested too. CI runs the whole suite on every push to `main` and on pull requests.

Releases are tagged `vX.Y.Z` with notes on GitHub Releases; `copier update` follows the latest tag.

## License

[MIT](LICENSE)
