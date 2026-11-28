FROM debian:trixie

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        curl \
        dbus \
        devscripts \
        dpkg-dev \
        equivs \
        fakeroot \
        git \
        git-lfs \
        libclang-dev \
        libdbus-1-dev \
        libdisplay-info-dev \
        libexpat1-dev \
        libflatpak-dev \
        libfontconfig-dev \
        libfreetype-dev \
        libgbm-dev \
        libglvnd-dev \
        libgstreamer-plugins-base1.0-dev \
        libgstreamer1.0-dev \
        libinput-dev \
        libpam0g-dev \
        libpipewire-0.3-dev \
        libpixman-1-dev \
        libpulse-dev \
        libseat-dev \
        libssl-dev \
        libsystemd-dev \
        libwayland-dev \
        libxkbcommon-dev \
        lintian \
        lld \
        mold \
        quilt \
        rustup \
        sbuild \
        udev \
    && rm -rf /var/lib/apt/lists/* \
    && git lfs install --system --skip-repo

# trixie ships just 1.40, which cannot parse the `mod::recipe` dependencies
# used by upstream COSMIC justfiles. /usr/local/bin precedes /usr/bin in the
# build PATH, so this takes priority over the packaged Build-Depends copy.
ARG JUST_VERSION=1.59.0
ARG JUST_SHA256=409044617b6f06517c1035e55ca38c8c856ff8b650e41bc2aa1ef82d5903a23e
RUN curl -fsSL -o /tmp/just.tar.gz \
        "https://github.com/casey/just/releases/download/${JUST_VERSION}/just-${JUST_VERSION}-x86_64-unknown-linux-musl.tar.gz" \
    && echo "${JUST_SHA256}  /tmp/just.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/just.tar.gz -C /usr/local/bin just \
    && rm /tmp/just.tar.gz \
    && just --version

RUN useradd --create-home --shell /bin/bash builder

RUN mkdir -p /build && chown builder:builder /build

USER builder
ENV HOME=/home/builder
ENV PATH=/home/builder/.cargo/bin:${PATH}
RUN rustup default stable

WORKDIR /build
CMD ["/bin/bash"]
