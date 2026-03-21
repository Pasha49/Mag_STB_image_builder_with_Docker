#!/bin/bash



sudo docker run --rm -v "$PWD"/mag_project:/workspace mag-builder rm -rf /workspace/debug_build_mag250
sudo docker run --rm -v "$PWD"/mag_project:/workspace mag-builder rm -rf /workspace/debug_build_mag254
