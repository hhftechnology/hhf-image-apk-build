#!/bin/sh
set -eu
image=${1:?usage: smoke.sh IMAGE}
test "$(docker image inspect "$image" --format '{{.Config.User}}')" = "1000:1000"
docker run --rm -i --network none --read-only --cap-drop ALL --security-opt no-new-privileges --tmpfs /tmp:rw,noexec,nodev,nosuid,mode=1777 --entrypoint /bin/sh "$image" -s <<'SCRIPT'
set -eu
test "$(id -u):$(id -g)" = 1000:1000
if touch /work/denied; then echo "unexpected root filesystem write" >&2; exit 1; fi
cd /tmp
mkdir -p root/usr/share/hhf
printf hhf > root/usr/share/hhf/fixture
apk --no-network mkpkg -F root -I name:hhf-smoke -I version:1.0.0-r0 -I arch:noarch -I description:fixture -I license:MIT -o fixture.apk
apk --no-network adbdump fixture.apk | grep -F 'name: hhf-smoke'
if apk --no-network verify fixture.apk; then echo 'unsigned package falsely trusted' >&2; exit 1; fi
mkdir unpack
# This fixture has just been generated internally, not fetched or installed. No production exception.
apk --no-network --allow-untrusted extract --no-chown --destination unpack fixture.apk
test "$(cat unpack/usr/share/hhf/fixture)" = hhf
echo 'PASS: offline rootless package generation, unsigned rejection, exact fixture extraction'
SCRIPT
