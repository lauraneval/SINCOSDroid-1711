# Security Policy

## Supported versions

Security fixes are made for the latest release only.

| Version | Supported |
|---|---|
| 1.0.x | Yes |
| < 1.0 | No |

## Reporting a vulnerability

Please **do not open a public issue** for security problems.

Report them privately through
[GitHub Security Advisories](https://github.com/lauraneval/SINCOSDroid-1711/security/advisories/new).
Include the affected version, the steps to reproduce and the impact you expect.

You can expect an acknowledgement within 3 working days and a status update
within 10 working days. We will credit you in the release notes unless you
prefer to stay anonymous.

## Scope

This repository holds only the mobile client. Report issues that live entirely
in the server (for example authorisation checks in the API) the same way; we
will forward them to the backend maintainers.

## Handling secrets

- Never commit keystores, `android/key.properties`, `.env` files or API tokens.
- Release signing credentials live only in GitHub Actions secrets.
- The app stores the session token in the platform's secure storage
  (the Keychain on iOS and Keystore-backed encryption on Android).
