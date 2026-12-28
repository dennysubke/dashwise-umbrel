#!/bin/sh
set -eu
case "$TARGETARCH" in
 amd64) arch=amd64; pb=d62a9247e775c59fa1ef5154f43a0bd868c6bfb2bcee5cdeef05cf14f657bc83; st=acb71f616a2a94e3967f0f1924baac914c2527e65e95885038d297535e366ce8 ;;
 arm64) arch=arm64v8; pb=5716c6f02c8f8bdd10912f32c8fc3a5b613b0c8c858b3063597ac30a19e1ae78; st=1f84d2e5161c2e86a9b69d7bb73b457254d57d947fec46aea0e0007febea52f8 ;;
 *) exit 1 ;;
esac
curl -fsSL --retry 2 "https://github.com/pocketbase/pocketbase/releases/download/v0.30.4/pocketbase_0.30.4_linux_${TARGETARCH}.zip" -o /tmp/pb.zip
curl -fsSL --retry 2 "https://github.com/nicholas-fedor/shoutrrr/releases/download/v0.28.0/shoutrrr_linux_${arch}_0.28.0.tar.gz" -o /tmp/st.tgz
printf '%s  /tmp/pb.zip\n%s  /tmp/st.tgz\n' "$pb" "$st" | sha256sum -c -
unzip -j /tmp/pb.zip pocketbase LICENSE.md
mv LICENSE.md PocketBase-LICENSE.md
tar -xzf /tmp/st.tgz shoutrrr LICENSE.md THIRD_PARTY_NOTICES.md
mv LICENSE.md Shoutrrr-LICENSE.md
