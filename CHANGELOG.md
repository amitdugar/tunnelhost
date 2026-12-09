# Changes

The version is in `bin/tunnelhost` and in `th --version`. Numbers follow [semantic versioning](https://semver.org).

## 0.1.0 (2026-12-09)

First release.

- Open saved and one-off SSH tunnels. A busy local port moves to the next free one.
- Add servers to `~/.ssh/config`, and set up key login with `ssh-keygen` and `ssh-copy-id`.
- Save tunnels as `Host <server>-tunnel` entries.
- Give a saved tunnel a local `https://<server>/` address, using Apache and mkcert.
- Delete servers, tunnels and addresses.
- Run on macOS, Debian, Ubuntu, Fedora and RHEL.
- Show the version, and update with `th update`.
