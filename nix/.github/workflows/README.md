# CI

```mermaid
flowchart TD
    dev[Feature bookmark] --> pr
    bot[Dependabot, weekly<br/>flake inputs + actions] --> cool[7-day cooldown] --> pr[Pull request]
    pr --> ci
    pr --> local[jj check<br/>aarch64-darwin]

    subgraph ci["CI: nix flake check, x86_64-linux + aarch64-linux"]
        fmt[Format<br/>nixfmt, ocamlformat, yamlfmt, mdformat]
        lint[Lint<br/>deadnix, statix, shellcheck, actionlint, zizmor]
        test[Build + tests]
    end

    ci --> review{Human review}
    local --> review
    review -->|merge commit| main[(main)]
```

## Dependabot pull requests

CI runs on Linux only: before merging, run `jj check` on the pull request to
cover aarch64-darwin.

```bash
jj git fetch
jj new <branch>@origin
jj check
```

Dependabot only updates direct flake inputs: make the inputs of an input
follow direct ones. The first `flake.lock`, written by `init`, takes the latest
revisions; the cooldown applies from the first update on.

Dependabot makes no security updates for flake inputs: for an urgent fix, run
`nix flake update <input>` without waiting for the cooldown.
