#!/bin/bash

if [ -d "mag_project/deps" ]; then
    find mag_project/deps -mindepth 1 -not -name ".gitkeep" -delete
fi

if [ -d "mag_project/provider" ]; then
    find mag_project/provider -mindepth 1 -not -name ".gitkeep" -delete
fi

sudo docker run --rm -v "$PWD"/mag_project:/workspace mag-builder rm -rf /workspace/debug_build_mag250
sudo docker run --rm -v "$PWD"/mag_project:/workspace mag-builder rm -rf /workspace/debug_build_mag254
