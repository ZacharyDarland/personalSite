# syntax=docker/dockerfile:1

ARG ELIXIR_VERSION=1.20.5
ARG OTP_VERSION=28.5.0.9
ARG DEBIAN_VERSION=trixie-20261123-slim

ARG BUILDER_IMAGE="hexpm/elixir:${ELIXIR_VERSION}-erlang-${OTP_VERSION}-debian-${DEBIAN_VERSION}"
ARG RUNNER_IMAGE="debian:${DEBIAN_VERSION}"

# Shared base image with build tools + Hex/Rebar pre-installed once (reused by both dev and prod builder)
FROM ${BUILDER_IMAGE} AS base

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean \
    && apt-get update \
    && apt-get install -y --no-install-recommends build-essential git

WORKDIR /app

# Keep Hex/Rebar archives in /opt/mix (baked into layer) while HEX_HOME holds
# cached package tarballs & registry index via BuildKit cache mounts / dev volume
ENV MIX_HOME="/opt/mix" \
    HEX_HOME="/tmp/hex-home"

RUN mix local.hex --force \
    && mix local.rebar --force

# Development target used by docker-compose.yml (adds inotify-tools for Phoenix live reload)
FROM base AS dev

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update \
    && apt-get install -y --no-install-recommends inotify-tools

# Production builder stage
FROM base AS builder

ENV MIX_ENV="prod"

# Install Mix dependencies with persistent Hex download cache
COPY mix.exs mix.lock ./
RUN --mount=type=cache,id=zachary-hex,target=/tmp/hex-home \
    mix deps.get --only $MIX_ENV

RUN mkdir config

# Copy compile-time config files before compiling dependencies
COPY config/config.exs config/${MIX_ENV}.exs config/
RUN mix deps.compile

# Cache ~116 MB Tailwind + esbuild CLI binaries across rebuilds even if mix.lock/config changes
RUN --mount=type=cache,id=zachary-asset-bins,target=/tmp/asset-bins \
    cp -n /tmp/asset-bins/* _build/ 2>/dev/null || true \
    && mix assets.setup \
    && cp -u _build/tailwind-* _build/esbuild-* /tmp/asset-bins/ 2>/dev/null || true

# Copy only compile-time priv inputs (NimblePublisher markdown posts + gettext) before mix compile
COPY priv/posts priv/posts
COPY priv/gettext priv/gettext
COPY lib lib
RUN mix compile

# Copy static assets & frontend sources only before asset bundling/digesting
# (editing images, fonts, or robots.txt skips mix compile completely)
COPY priv/static priv/static
COPY assets assets
RUN mix assets.deploy

# Copy runtime-only files last (editing migrations or runtime.exs skips compile + assets.deploy)
COPY priv/repo priv/repo
COPY config/runtime.exs config/
COPY rel rel
RUN mix release

# Minimal production runner stage
FROM ${RUNNER_IMAGE} AS final

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean \
    && apt-get update \
    && apt-get install -y --no-install-recommends libstdc++6 openssl libncurses6 locales ca-certificates curl

# Set the locale
RUN sed -i '/en_US.UTF-8/s/^# //g' /etc/locale.gen \
    && locale-gen

ENV LANG=en_US.UTF-8 \
    LANGUAGE=en_US:en \
    LC_ALL=en_US.UTF-8 \
    MIX_ENV="prod"

WORKDIR "/app"
RUN chown nobody /app

# Only copy the final release from the builder stage
COPY --from=builder --chown=nobody:root /app/_build/${MIX_ENV}/rel/zachary_site ./

USER nobody

EXPOSE 4000

CMD ["/app/bin/server"]
