# 1. Dependency updates with Dependabot

## Context

Projects created from these templates pin two kinds of dependencies: flake
inputs, locked in `flake.lock`, and GitHub Actions, pinned by commit SHA.
Both must be updated regularly, yet a revision published only hours ago may be
broken or compromised: an update should wait a minimum age and be reviewed
before it reaches `main`.

Renovate and Dependabot both handle the two kinds, with a minimum age per
update; Renovate is a third-party app with write access to the repositories,
whereas Dependabot is built into GitHub.

## Decision

Dependabot updates `flake.lock` (`nix` ecosystem) and the GitHub Actions
(`github-actions` ecosystem), configured in `.github/dependabot.yml` with a
cooldown, and its pull requests are never merged automatically.
The cooldown is 7 days, long enough for most compromised or broken revisions
to be detected and withdrawn upstream.

## Consequences

No third-party app gets write access and no custom workflow has to be
maintained; Dependabot pull requests run the CI like any other.
Dependabot makes no security updates for flake inputs: an urgent fix waits for
the cooldown unless the input is updated by hand with
`nix flake update <input>`.
How Dependabot dates a flake input revision is undocumented, so the cooldown
is checked on a test repository before it is relied upon.
