# docker-linuxmint-ansible

Linux Mint container image for testing Ansible roles with Molecule: `ghcr.io/artis3n/docker-linuxmint-ansible:latest`.

| Tag | Mint | Ubuntu base |
|---|---|---|
| `latest` | 22.3 (zena) | 24.04 (noble) |

Boots systemd as PID 1, with Ansible installed from pip. amd64 only, since Mint has no arm64 packages. Rebuilt weekly.

## Use

```sh
docker run --detach --privileged --cgroupns=host \
  --volume=/sys/fs/cgroup:/sys/fs/cgroup:rw \
  ghcr.io/artis3n/docker-linuxmint-ansible:latest
```

For Molecule, set `privileged: true`, `cgroupns_mode: host` and the same cgroup volume.

## New Mint release

Update `UBUNTU_VERSION` and `MINT_CODENAME` in the `Dockerfile`. Codenames are listed at <http://packages.linuxmint.com/dists/>.

## Develop

`make lint` runs hadolint. `make test` builds the image and runs the [goss](https://github.com/goss-org/goss) checks.
