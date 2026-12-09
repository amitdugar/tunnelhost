# Changes

The version is in `bin/tunnelhost` and in `th --version`. Numbers follow [semantic versioning](https://semver.org).

## 0.5.0 (2026-12-09)

- `th key` uses the keys in your SSH agent, such as Bitwarden's or 1Password's. If key login already works, it offers to add the agent's keys to the server as spare keys, without a password.
- `th key` checks that each new key logs in on its own.
- `th key` installs keys itself, skipping keys the server already has. It no longer needs `ssh-copy-id`.

## 0.4.1 (2026-12-09)

- The page for a closed tunnel has a Copy button for the command.
- The page checks the tunnel in the background instead of reloading itself, so a text selection stays put. Without JavaScript, it still reloads every 3 seconds.

To get the new page, run `th web web1` again.

## 0.4.0 (2026-12-09)

- `th up web1` opens a saved tunnel in the background. `th down web1` closes it. `th down` closes every open saved tunnel. `th up` with no name lists the saved tunnels to pick from.
- When the tunnel is closed, `https://web1/` shows a page with the command that opens it. The page reloads every 3 seconds and shows the site once the tunnel is open.
- Messages suggest `th up` instead of keeping a terminal busy.

To get the new page for a site made by an earlier version, run `th web web1` again.

## 0.3.1 (2026-12-09)

- Sites pass the browser's address to the server, with `ProxyPreserveHost` and `X-Forwarded-Proto: https`. phpMyAdmin no longer warns about a mismatch between HTTPS on the server and the client.
- Apache now also needs `mod_headers`.

To update a site made by an earlier version, run `th web web1` again.

## 0.3.0 (2026-12-09)

- `th web1` opens the saved tunnel `web1-tunnel`. To open a one-off tunnel instead, give a port: `th web1 9000`.
- `th open` lists the saved tunnels and opens the one you pick.
- `th` with no arguments lists the saved tunnels after the help, and marks the open ones.
- Messages and the "tunnel is not open" page show the short form, `th web1`.

Sites made by 0.2.0 still show `th web1-tunnel` on that page. To update one, run `th web web1` again.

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
