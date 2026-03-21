#!/bin/bash

#mag254

if [ -d "mag_project/deps" ]; then
    find mag_project/deps -mindepth 1 -not -name ".gitkeep" -delete
fi

cp -f deps/Operator_utilities_STMicro.tar.gz mag_project/deps/Operator_utilities_STMicro.tar.gz
cp -f deps/mag254_rootfs-0.2.18r24.tar.gz mag_project/deps/mag254_rootfs-0.2.18r24.tar.gz
cp -f deps/mag254_portal-dev-2024-08-08.tgz mag_project/deps/mag254_portal-dev.tgz
cp -f deps/mag254_vmlinux.bin.mag254 mag_project/deps/mag254_vmlinux.bin.mag254


cp -f provider/env.txt mag_project/provider/env.txt
cp -f provider/portals.json mag_project/provider/portals.json
cp -f provider/shadow mag_project/provider/shadow
cp -f provider/stb_custom.bin mag_project/provider/stb_custom.bin
cp -f provider/secret.key mag_project/provider/secret.key
cp -f provider/patch_24_254_libstbplayer.so mag_project/provider/libstbplayer.so
cp -rf provider/portal mag_project/provider/portal

#
