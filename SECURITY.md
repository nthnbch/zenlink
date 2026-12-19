# Security Policy

## Supported versions

Only the latest release receives fixes.

## Reporting a vulnerability

Please do not open a public issue. Use GitHub's private reporting instead:
[Report a vulnerability](../../security/advisories/new).

Include a description, the affected version, and steps to reproduce. You can expect a first
response within a week.

## Scope

ZenLink reads and rewrites the general pasteboard, can receive clicked links as the default
browser, and makes no network requests. Relevant reports include:

- clipboard content being read, kept, logged or transmitted when it should not be
- clicked links being opened somewhere other than the browser you chose
- crafted URLs that crash the app or lead it to rewrite a link into a different destination
- problems in the build or release process that could affect the distributed binary

## Verifying a download

Each release includes a `.sha256` file:

```sh
shasum -a 256 -c ZenLink-<version>.zip.sha256
```

Release binaries are ad-hoc signed and not notarized.
