# Ubuntu plus Mint's repo and base-files, which provides Mint's os-release.
# New Mint release: update both ARGs (Mint 22.3 = Ubuntu 24.04 + zena).
ARG UBUNTU_VERSION=26.04
FROM ubuntu:${UBUNTU_VERSION}

ARG MINT_CODENAME=zena
ARG pip_packages="ansible"
ENV container=docker DEBIAN_FRONTEND=noninteractive
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN apt-get update \
  && apt-get install -y --no-install-recommends ca-certificates curl \
  && curl -fsSL -o /tmp/linuxmint-keyring.deb \
       "http://packages.linuxmint.com/pool/main/l/linuxmint-keyring/linuxmint-keyring_2022.06.21_all.deb" \
  && apt-get install -y --no-install-recommends /tmp/linuxmint-keyring.deb \
  && rm /tmp/linuxmint-keyring.deb \
  && echo "deb http://packages.linuxmint.com ${MINT_CODENAME} main upstream import backport" \
       > /etc/apt/sources.list.d/official-package-repositories.list \
  && apt-get update \
  # Mint's base-files version sorts below Ubuntu's, so pin and hold it
  && mint_base_files=$(apt-cache madison base-files | awk -F'|' '/packages.linuxmint.com/ {gsub(/ /,"",$2); print $2; exit}') \
  && test -n "${mint_base_files}" \
  && apt-get install -y --no-install-recommends --allow-downgrades "base-files=${mint_base_files}" \
  && apt-mark hold base-files \
  # systemd stripping follows geerlingguy's images (see NOTICE)
  && apt-get install -y --no-install-recommends systemd systemd-sysv python3 python3-apt python3-pip sudo iproute2 \
  && rm -f /lib/systemd/system/multi-user.target.wants/* /etc/systemd/system/*.wants/* \
           /lib/systemd/system/local-fs.target.wants/* /lib/systemd/system/sockets.target.wants/*udev* \
           /lib/systemd/system/sockets.target.wants/*initctl* \
           /lib/systemd/system/sysinit.target.wants/systemd-tmpfiles-setup* \
           /lib/systemd/system/systemd-update-utmp* \
  && apt-get clean \
  && rm -rf /var/lib/apt/lists/* \
  # Mark lists stale so Ansible's apt cache_valid_time refreshes them on a fresh image
  && touch -d @0 /var/lib/apt/lists

RUN python3 -m pip install --no-cache-dir --break-system-packages $pip_packages

VOLUME ["/sys/fs/cgroup", "/tmp", "/run"]
CMD ["/lib/systemd/systemd"]
