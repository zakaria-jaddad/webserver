# syntax=docker/dockerfile:1

FROM ubuntu:22.04 AS builder

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /webserv

COPY Makefile ./
COPY includes ./includes
COPY src ./src

RUN make

FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    php-cgi \
    python3 \
    libstdc++6 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /webserv

COPY --from=builder /webserv/ft_webserver ./ft_webserver
COPY conf ./conf
COPY www ./www

RUN mkdir -p www/uploads www/cgi-bin/uploads www/cgi-bin/session_vault

EXPOSE 8080

HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=3 \
    CMD python3 -c "import socket; socket.create_connection(('127.0.0.1', 8080), 2).close()" || exit 1

CMD ["./ft_webserver", "conf/configExample.conf"]
