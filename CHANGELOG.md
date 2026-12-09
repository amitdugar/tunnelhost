# Changes

The version is in `bin/tunnelhost` and in `th --version`. Numbers follow [semantic versioning](https://semver.org).

## 0.2.0 (2026-12-09)

- Start local ports at 28080 instead of 8080, so tunnels do not clash with local dev servers. Set `TUNNELHOST_PORT_START` to change it.
- `th save` skips ports that another program is listening on.

To move a tunnel saved by 0.1.0, delete it and save it again: `th delete -y web1-tunnel && th save web1 && th web web1`.

## 0.1.0 (2026-12-09)

First release.

- Open saved and one-off SSH tunnels. A busy local port moves to the next free one.
- Add servers to `~/.ssh/config`, and set up key login with `ssh-keygen` and `ssh-copy-id`.
- Save tunnels as `Host <server>-tunnel` entries.
- Give a saved tunnel a local `https://<server>/` address, using Apache and mkcert.
- Delete servers, tunnels and addresses.
- Run on macOS, Debian, Ubuntu, Fedora and RHEL.
- Show the version, and update with `th update`.
