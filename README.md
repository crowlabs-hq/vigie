# vigie

> [!NOTE]
> This is an experimental project. Feedback and bug reports are welcome!

**vigie** is a unikernel that monitors websites and serves a minimalist webpage showing their status. It's a **Solo5** unikernel (no MirageOS), built with mkernel, mnet, mhttp and vifu.

<p align="center">
  <img src="assets/vigie-screenshot.png" alt="The vigie page, with two websites up and one down" width="600">
</p>

A website is considered up if it answers with a **2xx** status, after redirects.

## Build

Clone this repository:

```sh
git clone https://github.com/crowlabs-hq/vigie
cd vigie
```

Create the opam switch with **OCaml 5.4.0** and build the **.hvt**:
```sh
opam switch create . 5.4.0 --no-install
eval $(opam env)
opam install . --deps-only
make vigie.hvt
```

## Run

### Configuration

Configure the network. Run this again after each reboot of the host, since the
interface and the firewall rules aren't permanent:

```sh
# Inside 'vigie' directory
sudo ./scripts/net-conf.sh
```

This [net-conf.sh](./scripts/net-conf.sh) script creates the `tap0` interface,
lets the unikernel reach the Internet (routing, NAT and firewall rules) and
forwards port 8090 of the host to the page. The page is then served at
http://10.0.0.2/ from the host, and at `http://<host IP>:8090/` from other
machines. If your host's network interface **isn't** named `eth0`, **change it in the script first**.


Create the disk for persistence (history of each website):
```sh
truncate -s 1M disk.img
```

### Launch

Launch the unikernel with solo5:

```sh
# To run in the background with 'nohup' tool you can:
# nohup <command> > vigie.log 2>&1 &

solo5-hvt --net:service=tap0 --block:history=disk.img vigie.hvt \
  --ipv4=10.0.0.2/24 --ipv4-gateway=10.0.0.1 \
  --site blog=https://example.com \
  --site forgejo=https://git.example.com
```

Or use [deploy.sh](./scripts/deploy.sh) directly to run it in the background: first replace the
`--site` options with your own services, then from the root of the project you can:

```sh
./scripts/deploy.sh
# or
./scripts/deploy.sh stop
```

The history is saved in `disk.img` after each check. To add or remove a website,
restart the unikernel with other `--site` options and the same `disk.img`. The
history of a removed website is deleted.

## Usage

`--help` lists every option, including some that aren't in the table below, such as the DNS server and the log levels.

| Option                 | Default  | Purpose                                     |
| ---------------------- | -------- | ------------------------------------------- |
| `--net:service=TAP`    | required | Solo5 option: host interface to attach      |
| `--block:history=FILE` | required | Solo5 option: file that stores the history  |
| `--ipv4=CIDR`          | required | Address of the unikernel                    |
| `--ipv4-gateway=IP`    | none     | Needed to reach websites outside the subnet |
| `--site NAME=URL`      | required | Website to monitor, repeatable              |
| `--interval=SECONDS`   | 60       | Pause between two checks of a website       |
| `--timeout=SECONDS`    | 10       | Maximum duration of a check                 |
| `--port=PORT`          | 80       | Port the page is served on                  |

## License

This project is licensed under the **Apache License 2.0**. See the [LICENSE](./LICENSE) file for details.
