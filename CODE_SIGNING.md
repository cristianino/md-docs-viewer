# Code signing policy

Free code signing provided by [SignPath.io](https://signpath.io), certificate by [SignPath Foundation](https://signpath.org).

## What is signed

| Release file | Signature |
|---|---|
| `mdocs.exe` inside `mdocs_<version>_windows_amd64.zip` and `mdocs_<version>_windows_arm64.zip` | Authenticode, through SignPath (certificate by SignPath Foundation) |
| Every release file (all packages, the skill `.zip`) and the Docker images | Build provenance attestation (Sigstore), see [Verifying a release](https://github.com/cristianino/md-docs-viewer/wiki/Installation#verifying-a-release) |

Only binaries built from this repository are signed. mdocs has no installer and bundles no third-party executables: the Windows packages contain `mdocs.exe` plus text files (configuration, Markdown, the skill).

## How releases are built and signed

1. A maintainer creates a release tag (`vX.Y.Z`) on `master`, or runs the `release` workflow with that version.
2. The [`release`](.github/workflows/release.yml) workflow runs on GitHub-hosted runners. It runs the full CI, then builds the binaries from the tagged commit with [`scripts/build.sh`](scripts/build.sh). Windows binaries carry a version resource with product name `mdocs` and the release version.
3. The Windows binaries are uploaded as a workflow artifact and submitted to SignPath. SignPath checks that the request comes from this repository's workflow on GitHub, and that the product name and version match the [artifact configuration](.signpath/artifact-configuration.xml).
4. An approver reviews the request in SignPath and approves it by hand. Nothing is signed without that approval.
5. The signed binaries are packaged, hashed (`checksums.txt`), attested, and published as the GitHub release.

Build scripts and workflow files are source code: changes to them go through the same pull request review as any other change.

## Team roles

| Role | Members |
|---|---|
| Committers and reviewers | [Cristian Niño (@cristianino)](https://github.com/cristianino) |
| Approvers | [Cristian Niño (@cristianino)](https://github.com/cristianino) |

- **Committers** may change the source without extra review.
- **Reviewers** review every pull request from people who are not committers, including changes to build scripts and workflows.
- **Approvers** approve each signing request in SignPath.

All members use multi-factor authentication on GitHub and on SignPath. Only the members listed above have write access to the repository.

## Privacy policy

This program will not transfer any information to other networked systems unless specifically requested by the user or the person installing or operating it.

In detail:
- `mdocs serve` starts a web server on the address you choose (`localhost` by default). It serves your documents to whoever can reach that address.
- `mdocs build`, `mdocs export` and the **Download PDF** / **Download .drawio** buttons start a local Chrome or Chromium in headless mode. Chrome loads only the pages mdocs generates, plus any external resource (an image URL, for example) that your own Markdown files reference.
- Mermaid and the templates are embedded in the binary: no CDN is contacted.
- mdocs has no telemetry, no update checks and no analytics.

## Reporting a problem

If you find a signed binary that was not built from this repository, or any other problem with the signatures, open an issue or contact the maintainer through GitHub.
