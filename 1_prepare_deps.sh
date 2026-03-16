#!/bin/bash

#mag250/254

#operator utils
wget https://soft.infomir.com/stb/sdk/Operator_utilities_STMicro.tar.gz -O deps/Operator_utilities_STMicro.tar.gz

#rootfs
#wget https://soft.infomir.com/mag250/release/0.2.18r24/rootfs-0.2.18r24.tar.gz -O deps/250_rootfs-0.2.18r24.tar.gz
wget https://soft.infomir.com/stb/archive/250/release/0.2.18r24/rootfs-0.2.18r24.tar.gz -O deps/mag250_rootfs-0.2.18r24.tar.gz
wget https://soft.infomir.com/stb/archive/254/release/0.2.18r24/rootfs-0.2.18r24.tar.gz -O deps/mag254_rootfs-0.2.18r24.tar.gz

#portal
wget https://soft.infomir.com/stb/archive/250/release/0.2.18r24/portal-dev-2024-08-08.tgz -O deps/mag250_portal-dev-2024-08-08.tgz
wget https://soft.infomir.com/stb/archive/254/release/0.2.18r24/portal-dev-2024-08-08.tgz -O deps/mag254_portal-dev-2024-08-08.tgz

#kernel
wget https://soft.infomir.com/stb/archive/250/release/0.2.18r24/vmlinux.bin.mag250 -O deps/mag250_vmlinux.bin.mag250
wget https://soft.infomir.com/stb/archive/254/release/0.2.18r24/vmlinux.bin.mag254 -O deps/mag254_vmlinux.bin.mag254



