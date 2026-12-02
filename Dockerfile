FROM ubuntu:24.04 AS fetch
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl tar  && rm -rf /var/lib/apt/lists/*
WORKDIR /tmp/dist
RUN curl -fSL https://github.com/unobtanium-official/Unobtanium/releases/download/v0.11.5/unobtanium-0.11.5-x86-64-linux-gnu.tar.gz -o archive.tar.gz && echo "0212a6e8aa96477de2da5405618cf8f4adcd17e54914bb9a52fce8f2cbe4b52a  archive.tar.gz" | sha256sum -c - && mkdir -p /out /tmp/bin && tar -xf archive.tar.gz -C /out && install -m 0755 $(find /out -type f -name unobtaniumd | head -n1) /tmp/bin/unobtaniumd && install -m 0755 $(find /out -type f -name unobtanium-cli | head -n1) /tmp/bin/unobtanium-cli

FROM ubuntu:24.04
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl libstdc++6 && rm -rf /var/lib/apt/lists/*
RUN groupadd --gid 10001 unobtanium && useradd --uid 10001 --gid 10001 --create-home --home-dir /home/unobtanium --shell /usr/sbin/nologin unobtanium && mkdir -p /home/unobtanium/.unobtanium && chown -R 10001:10001 /home/unobtanium
COPY --from=fetch /tmp/bin/unobtaniumd /usr/local/bin/unobtaniumd
COPY --from=fetch /tmp/bin/unobtanium-cli /usr/local/bin/unobtanium-cli
COPY licenses/upstream-COPYING /usr/share/doc/unobtanium/upstream-COPYING
ENV HOME=/home/unobtanium
WORKDIR /home/unobtanium
COPY --chmod=755 docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
USER 10001:10001
VOLUME ["/home/unobtanium/.unobtanium"]
EXPOSE 65534
HEALTHCHECK --interval=5m --timeout=10s --start-period=2m --retries=3 CMD unobtanium-cli -datadir=/home/unobtanium/.unobtanium getblockcount >/dev/null || exit 1
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["-datadir=/home/unobtanium/.unobtanium", "-conf=/home/unobtanium/.unobtanium/unobtanium.conf", "-printtoconsole"]
