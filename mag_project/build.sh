#!/bin/bash
set -e

CYAN='\033[1;36m'
RED='\033[1;31m'
NC='\033[0m' # No Color

# BUILD SETTINGS (can be overridden via -e in docker run)

MODEL=${MODEL:-250}
IMAGE_VERSION=${IMAGE_VERSION:-218}
IMAGE_DESC=${IMAGE_DESC:-"Docker_Build"}
OP_KEY=${OP_KEY:-"your_default_key_name"}
K_PASS=${K_PASS:-"your_default_key_pass"}
DEBUG_MODE=${DEBUG_MODE:-false}
INTERNAL_PORTAL=${INTERNAL_PORTAL:-"mini"} # Possible values: dev, mini

# Archive names in the deps/ folder
UTILS_FILE=${UTILS_FILE:-"Operator_utilities_STMicro.tar.gz"}
ROOTFS_FILE=${ROOTFS_FILE:-"mag${MODEL}_rootfs.tar.gz"}
PORTAL_FILE=${PORTAL_FILE:-"mag${MODEL}_portal-dev.tgz"}
KERNEL_FILE=${KERNEL_FILE:-"mag${MODEL}_vmlinux.bin.mag${MODEL}"}

#"

echo -e "${CYAN}========================================================================${NC}"
echo -e "${CYAN} FIRMWARE BUILD: MAG ${MODEL} (Ubuntu 16.04)${NC}"
echo -e "${CYAN} Version:        ${IMAGE_VERSION}${NC}"
echo -e "${CYAN} Description:    ${IMAGE_DESC}${NC}"
echo -e "${CYAN} Internal Portal:${INTERNAL_PORTAL}${NC}"
echo -e "${CYAN} Operator Key:   ${OP_KEY}${NC}"
echo -e "${CYAN}========================================================================${NC}"

if [ "$DEBUG_MODE" = "true" ]; then
    BUILD_DIR="/workspace/debug_build_mag${MODEL}"
    echo "[INFO] Debug mode enabled. Build directory: $BUILD_DIR"
else
    BUILD_DIR="/tmp/build_mag${MODEL}"
fi

echo -e "\n${CYAN}[STEP 1/10] Cleaning up and creating working directory...${NC}"
rm -rf "$BUILD_DIR" && mkdir -p "$BUILD_DIR" && cd "$BUILD_DIR"

echo -e "\n${CYAN}[STEP 2/10] Extracting operator utilities...${NC}"
tar -xzf "/workspace/deps/$UTILS_FILE"
UTILS_DIR=$(find . -maxdepth 1 -type d -name "*perator*util*" | head -n 1)
cd "$UTILS_DIR"

echo -e "\n${CYAN}[STEP 3/10] Preparing Root File System (RootFS)...${NC}"
mkdir -p rootfs_dir
tar -xzf "/workspace/deps/$ROOTFS_FILE" -C rootfs_dir --strip-components=1

echo -e "\n${CYAN}[STEP 4/10] Installing internal portal (Mode: $INTERNAL_PORTAL)...${NC}"
mkdir -p rootfs_dir/home/web/
if [ "$INTERNAL_PORTAL" = "dev" ]; then
    echo " -> Extracting full portal (dev)..."
    tar -xzf "/workspace/deps/$PORTAL_FILE" -C rootfs_dir/home/web/ --overwrite
    echo " -> Removing mini folder..."
    rm -rf rootfs_dir/home/web/mini
elif [ "$INTERNAL_PORTAL" = "mini" ]; then
    echo " -> Extracting lightweight portal (mini) only..."
    tar -xzf "/workspace/deps/$PORTAL_FILE" -C rootfs_dir/home/web/ --strip-components=1 "mini"
else
    echo -e "${RED} ERROR: Unknown INTERNAL_PORTAL mode=$INTERNAL_PORTAL. Use 'dev' or 'mini'.${NC}"
    exit 1
fi

echo -e "\n${CYAN}[STEP 5/10] Customizing RootFS (Passwords, Init scripts, Portal)...${NC}"
echo " -> Copying shadow (setting custom SSH passwords)"
cp "/workspace/provider/shadow" "rootfs_dir/etc/shadow"
chown root:root rootfs_dir/etc/shadow
chmod 600 rootfs_dir/etc/shadow

echo " -> Copying portals.json"
cp "/workspace/provider/portals.json" "rootfs_dir/home/default/portals.json"
chown root:root rootfs_dir/home/default/portals.json

echo " -> Integrating UserFS mount script into S99modules"
cat << 'EOF' >> rootfs_dir/etc/rcS.d/S99modules
mkdir -p /mnt/Userfs/data
chmod 755 /mnt/Userfs/data/
diff /home/default/portals.json /mnt/Userfs/data/portals.json
if [ "$?" != "0" ]; then
    cp -rf /home/default/portals.json /mnt/Userfs/data/
fi
EOF

# :)
#echo " -> Copying patched libstbplayer"
#cp -f "/workspace/provider/libstbplayer.so" "rootfs_dir/home/default/libstbplayer.so"

echo " -> Applying internal portal settings"
cp -rf "/workspace/provider/portal/home" "rootfs_dir/"

echo -e "\n${CYAN}[STEP 6/10] Preparing Kernel, Env, and Public Key...${NC}"
cp "/workspace/deps/$KERNEL_FILE" "images/vmlinux.bin.mag${MODEL}"
cp "/workspace/provider/env.txt" "images/env_mag${MODEL}.txt"

cp "/workspace/provider/stb_custom.bin" "rootfs_dir/usr/bin/stb_custom.bin"
chmod 755 rootfs_dir/usr/bin/stb_custom.bin

echo -e "\n${CYAN}[STEP 7/10] Configuring build profile (img_make.profile.mag${MODEL})...${NC}"
PROFILE_FILE="img_make.profile.mag${MODEL}"
echo " -> Setting operator key: $OP_KEY"
sed -i -r "s/export MAG200_OP_KEY=.*/export MAG200_OP_KEY=${OP_KEY}/g" "$PROFILE_FILE"

echo " -> Enabling UserFS section (USERFS_VERSION and USERFS_PATH)"
sed -i -r 's/^[#[:space:]]*export USERFS_VERSION/export USERFS_VERSION/g' "$PROFILE_FILE"
sed -i -r 's/^[#[:space:]]*export USERFS_PATH/export USERFS_PATH/g' "$PROFILE_FILE"

echo -e "\n${CYAN}[STEP 8/10] Configuring GPG environment and importing keys...${NC}"
echo -n "$K_PASS" > /tmp/gpg_pass
chmod 600 /tmp/gpg_pass

mkdir -p ~/.gnupg && chmod 700 ~/.gnupg
echo "allow-loopback-pinentry" > ~/.gnupg/gpg-agent.conf || true

mkdir -p /tmp/bin
cat << 'EOF' > /tmp/bin/gpg
#!/bin/bash
GPG_BIN="/usr/bin/gpg"
PASS_FILE="/tmp/gpg_pass"
GPG_VER=$($GPG_BIN --version | head -n 1 | awk '{print $3}')

if [[ "$GPG_VER" == 2.* ]]; then
    $GPG_BIN --batch --no-tty --yes --pinentry-mode loopback --passphrase-file "$PASS_FILE" "$@"
else
    $GPG_BIN --batch --no-tty --yes --passphrase-file "$PASS_FILE" "$@"
fi
EOF
chmod +x /tmp/bin/gpg
export PATH="/tmp/bin:$PATH"

echo " -> Importing STB_PUBLIC key..."
gpg --import stb_secbin.key || true

if ls /workspace/provider/*.key 1> /dev/null 2>&1; then
    echo " -> Importing custom secret keys..."
    gpg --allow-secret-key-import --import /workspace/provider/*.key
fi

echo -e "\n${CYAN}[STEP 9/10] Signing the firmware kernel...${NC}"
export MAG200_OP_KEY=$OP_KEY
if [ "$OP_KEY" != "STB_PUBLIC" ]; then
    if [ -x "./kernel_sign_${MODEL}_custom.sh" ]; then
        echo " -> Using custom script: kernel_sign_${MODEL}_custom.sh"
        bash ./kernel_sign_${MODEL}_custom.sh
    else
        echo " -> Using standard script with --custom flag"
        bash ./kernel_sign_${MODEL}.sh --custom || bash ./kernel_sign_${MODEL}.sh
    fi
else
    bash ./kernel_sign_${MODEL}.sh
fi

echo -e "\n${CYAN}[STEP 10/10] Generating final image (imageupdate)...${NC}"
bash ./img_make.sh "$IMAGE_VERSION" "$IMAGE_DESC" ./rootfs_dir "MAG${MODEL}" "./${PROFILE_FILE}"

echo -e "\n${CYAN}[FINISH] Saving results and cleaning up...${NC}"
RESULT_FILE="/workspace/imageupdate_mag${MODEL}_v${IMAGE_VERSION}"
cp imageupdate "$RESULT_FILE"
HOST_UID=$(stat -c "%u:%g" /workspace/build.sh)
chown $HOST_UID "$RESULT_FILE"

if [ "$DEBUG_MODE" = "false" ]; then
    rm -rf "/tmp/build_mag${MODEL}"
fi
echo -e "${CYAN}========================================================================${NC}"
echo -e "${CYAN} Build completed SUCCESSFULLY!${NC}"
echo -e "${CYAN} Output file: $RESULT_FILE${NC}"
echo -e "${CYAN}========================================================================${NC}"
