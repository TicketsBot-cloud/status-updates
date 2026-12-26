# Build container
FROM golang:1.26 AS builder

WORKDIR /build
COPY go.mod go.sum ./

RUN set -eux && \
    go mod download && \
    go mod verify

COPY . .

RUN set -eux && \
    CGO_ENABLED=0 GOOS=linux GOARCH=amd64 \
    go build \
    -tags=jsoniter \
    -trimpath \
    -o main cmd/status-updates/main.go

# Prod container
FROM alpine:3.25

RUN set -eux && \
    apk --no-cache upgrade && \
    adduser -D -H -u 1000 container

COPY --from=builder /build/main /srv/status-updates/main

USER 1000
WORKDIR /srv/status-updates

CMD ["/srv/status-updates/main"]
