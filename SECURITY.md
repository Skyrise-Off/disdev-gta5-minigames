# Security policy

disdev-gta5-minigames is a client-side FiveM resource: it has no server code, no database, no web request and no telemetry. The result of a minigame is decided on the player's computer, so a script that uses it must check everything again on its server (see [docs/api.md](docs/api.md#security-never-trust-the-result)).

## Reporting a problem

Please report privately, not in a public issue, anything such as:

- a way to make the resource run something unexpected on a player's computer or on the server;
- a file in this repository that runs something unexpected;
- personal data that should not be published.

Report it through [GitHub private vulnerability reporting](https://github.com/Skyrise-Off/disdev-gta5-minigames/security/advisories/new) or a ticket on the [DisDev Discord](https://discord.gg/DrSNm7w7tP) (#open-a-ticket). We answer within a few days and publish a fix as soon as the problem is confirmed.

A minigame that behaves differently from the game is not a security issue: open a normal [issue](https://github.com/Skyrise-Off/disdev-gta5-minigames/issues/new/choose).

## Supported versions

Only the latest release and the `main` branch are maintained.
