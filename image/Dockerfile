# Frozen starter app image: the workspace every task starts from.
# Build from the repo root: make image
FROM node:24-trixie-slim@sha256:83079001d4ca6bf276035aa1c7b819b9542fc87a858a4fdc52ccc014bbf92143 AS node

FROM golang:1.27-trixie@sha256:0265811751813d84b20ece57dc7af6c2f9832595c5e8dc3d138f05aca9f9bf28

ARG TARGETARCH
ARG HURL_VERSION=8.1.0
ARG HURL_SHA256_AMD64=b497e7ab328100c507f1f3323ebe7cc5990d831ae4f9473b74d40b02971da4ca
ARG HURL_SHA256_ARM64=33c39409d4a24febb91d3766d3a5cb4074b7b86ad89d612f26fa35ab5e8cec79

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
 && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx \
 && ln -s ../lib/node_modules/corepack/dist/corepack.js /usr/local/bin/corepack \
 && corepack enable yarn

RUN apt-get update && apt-get upgrade -y --no-install-recommends \
 && apt-get install -y --no-install-recommends curl ca-certificates git make procps libxml2 \
 && rm -rf /var/lib/apt/lists/* \
 && case "$TARGETARCH" in \
      amd64) arch=x86_64; sum=$HURL_SHA256_AMD64 ;; \
      arm64) arch=aarch64; sum=$HURL_SHA256_ARM64 ;; \
      *) echo "unsupported arch $TARGETARCH" >&2; exit 1 ;; \
    esac \
 && curl -fsSL -o /tmp/hurl.tgz "https://github.com/Orange-OpenSource/hurl/releases/download/${HURL_VERSION}/hurl-${HURL_VERSION}-${arch}-unknown-linux-gnu.tar.gz" \
 && echo "$sum  /tmp/hurl.tgz" | sha256sum -c - \
 && tar -xzf /tmp/hurl.tgz -C /tmp \
 && install -m 0755 /tmp/hurl-${HURL_VERSION}-${arch}-unknown-linux-gnu/bin/hurl /usr/local/bin/hurl \
 && rm -rf /tmp/hurl*

WORKDIR /app
COPY app/api/go.mod app/api/go.sum api/
RUN cd api && go mod download
COPY app/web/package.json app/web/yarn.lock web/
RUN cd web && yarn install --frozen-lockfile --ignore-scripts && yarn cache clean
COPY app/ ./
COPY image/commit-msg.txt /tmp/commit-msg.txt
RUN (cd api && go build ./...) \
 && git config --global user.email "starter@example.invalid" \
 && git config --global user.name "starter" \
 && git init -q -b main && git add -A && git commit -q -F /tmp/commit-msg.txt \
 && rm /tmp/commit-msg.txt
# Login shells (bash -l, as Codex runs commands) reset PATH from /etc/profile; keep Go on it for every agent.
RUN printf 'export PATH=/go/bin:/usr/local/go/bin:$PATH\n' > /etc/profile.d/go.sh
