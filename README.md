# Mag STB image builder with Docker

Firmware builder for MAG250/MAG254 STBs using Docker. Official Infomir documentation and scripts require Ubuntu 16.04, which is used within the Docker image.

## Configuration and files

The `provider` directory contains examples of configuration files and environment variables (`*.example`). The following files are required for the build process:

- `provider/.env_250` or `provider/.env_254` — Docker environment variables containing the firmware version, description, key data, and build mode.
- `provider/env.txt` — STB environment variables ([Documentation](https://wiki.infomir.eu/eng/set-top-box/for-developers/stb-linux-webkit/customization/most-used-variables)).
- `provider/portals.json` — A list of portals (used if more than two portals are needed, to avoid configuring them manually in `env.txt`).
- `stb_custom.bin` — Operator's public key, which will be placed on the STB.
- `secret.key` — Operator's private key, which will be imported into Docker.

Optional files:
- `provider/portal` — Inner portal settings.
- `shadow` — A file containing the pre-configured SSH password for the STB.

## Preparation and build process

Build the Docker image (run once):

```bash
./0_docker_image.sh
```
Download build artifacts (or use the existing ones from the `deps_original` directory):
```bash
./1_prepare_deps.sh
```
Build the firmware. `./START_250_254.sh {STB model(s)}`. Examples:
```bash
./START_250_254.sh 250
./START_250_254.sh 254
./START_250_254.sh 250 254
```
The final image file will be generated in the `mag_project` directory. If the `DEBUG_MODE` variable is enabled, a directory containing the rootfs of the built image will be created next to it. You can clean up all generated directories after the build by running the `./CLEAR_DEBUG.sh` script.
Signing with a public key (`OP_KEY=STB_PUBLIC`) for the transitional image, after which signing with an operator key is performed. ([Documentation](https://wiki.infomir.eu/eng/set-top-box/for-developers/stb-linux-webkit/customization/image-making-on-example-of-mag254/customimage-preparing-making-for-mag254)).
