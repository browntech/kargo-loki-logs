# syntax=docker/dockerfile:1

# The build stage runs on the build host's platform and cross-compiles with
# GOOS/GOARCH, so a multi-platform build needs no QEMU.
FROM --platform=$BUILDPLATFORM golang:1.27.4@sha256:6c84d962396dfb090cedb41e7ec9e9f979888641bb159a317a2bcb11c4f99bd5 AS build
WORKDIR /src
COPY go.mod ./
RUN go mod download
COPY cmd/ cmd/
COPY internal/ internal/
ARG TARGETOS
ARG TARGETARCH
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH \
    go build -trimpath -ldflags="-s -w" -o /out/kargo-loki-logs ./cmd/kargo-loki-logs

FROM gcr.io/distroless/static-debian13:nonroot@sha256:8ce6dd87e9823c5b48dcfb2c8604714ccb351ce59607327bcc4957448da279b5
COPY --from=build /out/kargo-loki-logs /kargo-loki-logs
USER 65532:65532
EXPOSE 8080
ENTRYPOINT ["/kargo-loki-logs"]
