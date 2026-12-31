FROM alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e
USER root
RUN set -eux; addgroup -g 1000 hhf; adduser -D -H -u 1000 -G hhf -s /sbin/nologin hhf; mkdir -p /work /home/hhf; chown 1000:1000 /work /home/hhf
ENV HOME=/home/hhf
WORKDIR /work
USER 1000:1000
ENTRYPOINT ["apk","--no-network","mkpkg"]
CMD ["--help"]
LABEL org.opencontainers.image.vendor="HHF Technology" org.opencontainers.image.title="HHF independent apk-build utility"
