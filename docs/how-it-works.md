# How tunnelhost works

`https://web1/` on your computer reaches port 80 on the server `web1`. Five parts make that work.

| Part | Example | Role |
|---|---|---|
| Saved tunnel | `Host web1-tunnel` in `~/.ssh/config`, with `LocalForward 127.0.0.1:28080 localhost:80` | Carries traffic from your port 28080 to the server's port 80 |
| Hosts entry | `127.0.0.1 web1  # tunnelhost` in `/etc/hosts` | Sends the browser to your own computer for `web1` |
| Apache site | `tunnelhost-web1.conf` | Passes `https://web1/` to `127.0.0.1:28080` |
| Certificate | `tunnelhost-web1.pem`, made by mkcert | Lets the browser trust `https://web1/` |
| The server | Its own web server on port 80 | Receives the request as if it came from the server itself |

The server sees each request coming from `localhost`. Pages that the server limits to itself, such as phpMyAdmin with `Require local`, open through the tunnel and stay closed to everyone else.

The site sends the browser's address to the server: the `Host` header stays `web1`, and `X-Forwarded-Proto` says `https`. Apps that check for HTTPS, such as phpMyAdmin, then see the connection as secure and build `https://web1/` links.

When the tunnel is closed, nothing listens on port 28080. Apache then shows a page with the command that opens the tunnel, so the address works only while the tunnel is open. The page checks every 3 seconds and loads the site once the tunnel answers.

`th up` starts `ssh -f -N`, which runs in the background. `th down` finds the `ssh` process that listens on the tunnel's local port, and stops it.

Each saved tunnel uses its own local port. Several tunnels can be open at once.

## Security

- Tunnels listen on `127.0.0.1` only. Other computers on your network cannot use them.
- Apache listens on every network. Each tunnelhost site accepts requests from `127.0.0.1` and `::1` only, so other computers on the same Wi-Fi cannot reach your servers through it.
- `th` backs up `~/.ssh/config` before each change, to `~/.ssh/config.bak-<date-time>`. It backs up `/etc/hosts` to `/etc/hosts.bak-tunnelhost`.
- Certificate keys get mode 600.
- `th web` and `th unweb` use `sudo` for `/etc/hosts`. On Linux they also use it for the Apache folders.
- Never share or commit mkcert's root key, in the folder that `mkcert -CAROOT` prints. Anyone with that key can make certificates your computer trusts for any website.

## Platform differences

| | macOS | Debian, Ubuntu | Fedora, RHEL |
|---|---|---|---|
| Apache sites | `$(brew --prefix)/etc/httpd/extra/vhosts.d` | `/etc/apache2/sites-available`, enabled with `a2ensite` | `/etc/httpd/conf.d` |
| Apache reload | `apachectl -k graceful` | `systemctl reload apache2` | `systemctl reload httpd` |
| Needs `sudo` for Apache | No. Homebrew Apache runs as you. | Yes | Yes |
| DNS cache flush | `dscacheutil`, `mDNSResponder` | `resolvectl`, if present | `resolvectl`, if present |
| Busy-port check | `lsof` | `lsof`, or `ss` | `lsof`, or `ss` |
