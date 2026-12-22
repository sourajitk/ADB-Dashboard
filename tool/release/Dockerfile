# Everything the local release needs besides macOS and Windows themselves:
# Flutter with the Linux build tools, and gh for uploading. Nothing of this is
# installed on the computer. The base sets the oldest Linux the app runs on, so
# keep it in step with .github/workflows/release.yml.
FROM ubuntu:24.04

RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    ca-certificates curl git unzip xz-utils zip \
    clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev gh \
  && rm -rf /var/lib/apt/lists/*

# A clone picks the SDK for the CPU it runs on, arm64 included.
ARG FLUTTER_VERSION
RUN git clone --depth 1 --branch "$FLUTTER_VERSION" \
    https://github.com/flutter/flutter.git /opt/flutter \
  && /opt/flutter/bin/flutter config --no-analytics --enable-linux-desktop \
  && /opt/flutter/bin/flutter precache --linux --no-android --no-ios --no-web \
    --no-macos --no-windows
ENV PATH="/opt/flutter/bin:$PATH" PUB_CACHE=/pub-cache
WORKDIR /work
