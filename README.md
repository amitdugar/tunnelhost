# tunnelhost

Reach a server's private web pages, such as phpMyAdmin or an admin panel, as `https://<server>/` on your own computer. The pages stay closed to the internet. You reach them through an SSH tunnel, and the address works only while the tunnel is open.

```
th up web1
```

Then go to `https://web1/` or `https://web1/phpmyadmin/`.

`th` is the short name for `tunnelhost`. Both names run the same command. Runs on macOS and Linux.

## Requirements

| Need | macOS | Debian, Ubuntu | Fedora, RHEL |
|---|---|---|---|
| Tunnels | OpenSSH (built in) | `openssh-client` | `openssh-clients` |
| `https://<server>/` addresses | Homebrew `httpd`, `mkcert` | `apache2`, `mkcert`, `libnss3-tools` | `httpd`, `mod_ssl`, `mkcert`, `nss-tools` |

For `https://<server>/` addresses, Apache must load `mod_proxy`, `mod_proxy_http`, `mod_ssl` and `mod_headers`, and listen on ports 80 and 443.

- On macOS, uncomment the four `LoadModule` lines in `$(brew --prefix)/etc/httpd/httpd.conf`. Make Apache include `extra/vhosts.d/*.conf`.
- On Debian and Ubuntu, run `sudo a2enmod proxy proxy_http ssl headers`.
- On Fedora, `mod_ssl` adds the SSL module. The proxy modules load by default.

Run `mkcert -install` once, so your browsers trust the certificates.

## How to install

```
git clone https://github.com/amitdugar/tunnelhost.git
cd tunnelhost
./install.sh
```

`install.sh` links `tunnelhost` and `th` into `~/.local/bin`, or `~/bin` if only that folder is on your `PATH`. To install into another folder, pass it: `./install.sh /usr/local/bin`.

To complete server names after `th` in zsh, add this line to `~/.zshrc`:

```
compdef th=ssh tunnelhost=ssh
```

## How to add a server

1. Add the server and set up key login:

   ```
   th add web1 root@203.0.113.10
   ```

   If key login does not work yet, `th` offers to add your key to the server. The server asks for its password once. `th` uses the keys in your SSH agent first, such as Bitwarden's or 1Password's. If the agent has none, it uses your key in `~/.ssh`. If you have no key at all, it offers to make one.

2. Save a tunnel to the server's port 80:

   ```
   th save web1
   ```

   This saves `web1-tunnel` on the first free local port from 28080.

3. Give the tunnel a web address:

   ```
   th web web1
   ```

   This step asks for your password, to change `/etc/hosts`.

To set up several servers at once, run `th web web1 web2 web3`.

If the server is already in `~/.ssh/config`, skip step 1.

## How to add a spare key from a password manager

A key in a password manager is a backup: if you lose your computer, the key is still in your vault.

1. Turn on the password manager's SSH agent. In Bitwarden, open Settings, then turn on "Enable SSH agent".
2. Create an SSH key in the vault.
3. Point ssh at the agent. For Bitwarden, add this line to `~/.zshrc`:

   ```
   export SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock"
   ```

   If Bitwarden came from the Mac App Store, use this line instead:

   ```
   export SSH_AUTH_SOCK="$HOME/Library/Containers/com.bitwarden.desktop/Data/.bitwarden-ssh-agent.sock"
   ```

   Open a new terminal. Run `ssh-add -L` to check that it lists the key.

4. Add the key to the server:

   ```
   th key web1
   ```

   ```
   Key login to web1 works.
   web1 does not have 1 key(s) from Bitwarden:
     ssh-ed25519 my-vault-key
   Add them, as spare keys? [y/N] y
   Added 1 key(s) to ~/.ssh/authorized_keys on web1.
   Checked: my-vault-key logs in to web1.
   ```

`th key` logs in with the new key alone, to check that it works. If you run it again, it adds nothing.

## How to open and close a tunnel

```
th up web1
```

```
Opened web1-tunnel: https://web1/
Close with: th down web1
```

The tunnel runs in the background, so the terminal stays free. To open the address in your browser too, run `th up -o web1`.

To close it, run `th down web1`. To close every open tunnel, run `th down`.

If you open `https://web1/` while the tunnel is closed, the page shows the command to open it, with a Copy button. The page checks every 3 seconds and shows the site as soon as the tunnel is open.

To keep a tunnel in the terminal instead, run `th web1`. Press Ctrl-C to close it.

If you do not remember the name, run `th up` with no name. It lists the saved tunnels and asks which one to open:

```
Saved tunnels:
   1  web1-tunnel          https://web1/
   2  db1-tunnel           127.0.0.1:28090 -> port 3306
Open which one? [1-2]
```

`th` with no arguments also lists the saved tunnels, after the help. It marks the open ones.

A saved tunnel is a normal `~/.ssh/config` entry, so `ssh -N web1-tunnel` opens it too.

## How to open a one-off tunnel

```
th web1 9000            # http://localhost:9000 reaches web1's port 80
th web1 3307 3306       # MySQL on 127.0.0.1:3307 reaches web1's port 3306
```

If the local port is busy, `th` uses the next free one. If `web1` has no saved tunnel, `th web1` opens a one-off tunnel from port 28080.

## How to check your setup

```
th list
```

```
NAME             ADDRESS               TUNNEL                               WEB
web1             root@203.0.113.10
web1-tunnel      root@203.0.113.10     127.0.0.1:28080 -> localhost:80       https://web1/
```

`th list` and `th` with no arguments show which tunnels are open.

## How to remove a server

```
th delete web1
```

This deletes `web1`, `web1-tunnel` and the `https://web1/` address. To delete only the tunnel, run `th delete web1-tunnel`. To remove only the address, run `th unweb web1`.

## How to update

```
th update
th --version
```

## Settings

| Variable | Default | Description |
|---|---|---|
| `TUNNELHOST_VHOSTS_DIR` | macOS: `$(brew --prefix)/etc/httpd/extra/vhosts.d`. Debian: `/etc/apache2/sites-available`. Fedora: `/etc/httpd/conf.d` | Folder for the Apache sites |
| `TUNNELHOST_CERTS_DIR` | macOS: `$(brew --prefix)/etc/httpd/certs`. Linux: `~/.local/share/tunnelhost/certs` | Folder for the certificates |
| `TUNNELHOST_PORT_START` | `28080` | First local port for saved and one-off tunnels |
| `TUNNELHOST_HOSTS_FILE` | `/etc/hosts` | File that maps the server names to 127.0.0.1 |

## More

- [How it works](docs/how-it-works.md), including the security rules
- [Changes](CHANGELOG.md)
- `th --help` lists every command

## License

MIT. See [LICENSE](LICENSE).
