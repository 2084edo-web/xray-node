# Build Xray-core from source so the pinned Go dependency can be patched.
# Komuta security gate blocked the prebuilt image: github.com/pion/dtls/v3
# v3.1.5 has critical CVE-2026-135388 and CVE-2026-135389; upgrade to v3.1.14.
FROM golang:1.25-alpine AS builder
RUN apk add --no-cache git ca-certificates
WORKDIR /src
RUN git clone --depth 1 --branch v26.11.9 https://github.com/XTLS/Xray-core.git .
RUN go mod edit -require=github.com/pion/dtls/v3@v3.1.14 \
    && go mod tidy \
    && CGO_ENABLED=0 go build -trimpath -ldflags "-s -w" -o /usr/local/bin/xray ./main
FROM alpine:latest
RUN apk add --no-cache ca-certificates gettext
COPY --from=builder /usr/local/bin/xray /usr/local/bin/xray
COPY config.template.json /etc/xray/config.template.json
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
EXPOSE 10000
ENTRYPOINT ["/entrypoint.sh"]
