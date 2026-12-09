# docker-linuxmint-ansible

A Linux Mint container image for testing Ansible roles with Molecule: `ghcr.io/artis3n/docker-linuxmint-ansible:latest`.

It's genuinely Mint: `/etc/os-release` comes from Mint's own `base-files` package, so Ansible reports
`ansible_distribution: Linux Mint` and roles take their Mint code paths. Images that start from Ubuntu
without Mint's `base-files` report `Ubuntu`, and only test Ubuntu.

| Tag | Mint | Base |
|---|---|---|
| `latest` | 22.3 (zena) | Ubuntu 24.04 (noble) |

The image boots systemd as PID 1 and has Ansible installed with pip. Mint publishes amd64 packages only, so
the image is amd64 only. A weekly workflow rebuilds and publishes it.

## Use

```sh
docker run --detach --privileged --cgroupns=host \
  --volume=/sys/fs/cgroup:/sys/fs/cgroup:rw \
  ghcr.io/artis3n/docker-linuxmint-ansible:latest
```

For Molecule, use the image with `privileged: true`, `cgroupns_mode: host` and the same cgroup volume.

## A new Mint release

Set both build arguments in the `Dockerfile`: `UBUNTU_VERSION` to the Ubuntu release the Mint release is
based on, and `MINT_CODENAME` to its codename (listed at <http://packages.linuxmint.com/dists/>).

## Develop

- `make build`, then `make test` to run the [goss](https://github.com/goss-org/goss) checks with `dgoss`
- `make lint` runs hadolint
