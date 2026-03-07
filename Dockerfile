FROM golang:1.26-alpine AS builder

RUN apk add --no-cache git make curl jq

WORKDIR /build

RUN git clone --depth 1 --branch $(curl -s https://api.github.com/repos/coredns/coredns/releases/latest | jq -r ".tag_name") \
        https://github.com/coredns/coredns.git

WORKDIR /build/coredns

RUN sed -i 's/^errors:errors/errors:errors\nrrl:github.com\/coredns\/rrl\/plugins\/rrl/' plugin.cfg
RUN make

FROM alpine:3.20
RUN apk add --no-cache ca-certificates
COPY --from=builder /build/coredns/coredns /coredns

EXPOSE 53 53/udp
ENTRYPOINT ["/coredns"]
