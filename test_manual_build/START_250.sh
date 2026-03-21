#!/bin/bash

sudo docker run --rm -v "$PWD"/mag_project:/workspace \
  -e MODEL=250 \
  -e OP_KEY=123 \
  -e K_PASS="123" \
  -e DEBUG_MODE=true \
  -e IMAGE_DESC="123_mag250_C_218r24.0" \
  -e ROOTFS_FILE="mag250_rootfs-0.2.18r24.tar.gz" \
  -e INTERNAL_PORTAL=mini \
  mag-builder /workspace/build.sh

#-e INTERNAL_PORTAL=dev
