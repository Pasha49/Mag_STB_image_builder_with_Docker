#!/bin/bash
set -e

# Unpacker imageupdate (Infomir MAG)
# Suport JFFS2 amd UBI/UBIFS images

# ./DEBUG_unpack.sh 254/imageupdate out/254 -img

EXTRACT_IMG=false
IMAGE_FILE=""
OUT_DIR="unpacked_firmware"

while [[ $# -gt 0 ]]; do
  case $1 in
    -img)
      EXTRACT_IMG=true
      shift
      ;;
    *)
      if [ -z "$IMAGE_FILE" ]; then
          IMAGE_FILE="$1"
      else
          OUT_DIR="$1"
      fi
      shift
      ;;
  esac
done

if [ -z "$IMAGE_FILE" ] || [ ! -f "$IMAGE_FILE" ]; then
    echo "Use: $0 [-img] <path_to_imageupdate> [path_out]"
    echo "  -img : Unpack .img files (need ubi_reader and/or jefferson)"
    exit 1
fi

echo " Unpacking: $IMAGE_FILE"

mkdir -p "$OUT_DIR"

HEADER_LINES=$(awk '/^Start data\.\.\./ {print NR; exit}' "$IMAGE_FILE")
if [ -z "$HEADER_LINES" ]; then
    echo "ERROR: String 'Start data...' mot found. Wrong file format."
    exit 1
fi

HEADER_SIZE=$(head -n "$HEADER_LINES" "$IMAGE_FILE" | wc -c)
echo "[INFO] Header size: $HEADER_SIZE bite"

head -n "$HEADER_LINES" "$IMAGE_FILE" > "$OUT_DIR/header.txt"
echo "---"

extract_section() {
    local name="$1"
    local out_name="$2"
    local default_offset="$3"

    local line=$(grep -a -E "^${name}[[:space:]]*size:" "$OUT_DIR/header.txt" | awk -F':' '{print $2}' | tr -d '\r')

    if [ -n "$line" ]; then
        local size=$(echo "$line" | awk '{print $1}')
        local offset=$(echo "$line" | awk '{print $2}')

        if [ -z "$offset" ]; then offset="$default_offset"; fi

        if [ -n "$size" ] && [ -n "$offset" ]; then
            echo " -> Extracting: $out_name"
            dd if="$IMAGE_FILE" of="$OUT_DIR/$out_name" bs=1M iflag=skip_bytes,count_bytes skip=$((HEADER_SIZE + offset)) count=$size status=none
        fi
    fi
}

K_SIZE=$(grep -a -E "^Kernel[[:space:]]*size:" "$OUT_DIR/header.txt" | awk -F':' '{print $2}' | awk '{print $1}' | tr -d '\r')

extract_section "Kernel"     "kernel.img"     "0"
if [ -n "$K_SIZE" ]; then
    extract_section "Image"      "rootfs.img"     "$K_SIZE"
fi

extract_section "Env"        "env.txt"        ""
extract_section "Userfs"     "userfs.img"     ""
extract_section "Bootstrap"  "bootstrap.img"  ""
extract_section "SecondBoot" "secondboot.img" ""
extract_section "Logotype"   "logo.bmp.gz"    ""

echo " Base upack done."

# Unpack (UBIFS / JFFS2)
if [ "$EXTRACT_IMG" = "true" ]; then
    echo " Unpacking .img files..."

    HAS_UBI=false
    HAS_JFFS2=false
    if command -v ubireader_extract_files &> /dev/null; then HAS_UBI=true; fi
    if command -v jefferson &> /dev/null; then HAS_JFFS2=true; fi

    if [ "$HAS_UBI" = "false" ] && [ "$HAS_JFFS2" = "false" ]; then
        echo "[ERROR] Tools not found:"
        echo "  pip3 install ubi_reader jefferson python-lzo"
        exit 1
    fi

    for img_name in "rootfs.img" "kernel.img" "userfs.img"; do
        IMG_PATH="$OUT_DIR/$img_name"
        if [ -f "$IMG_PATH" ]; then
            FOLDER_NAME="${img_name%.img}"
            DEST_DIR="$OUT_DIR/$FOLDER_NAME"

            rm -rf "$DEST_DIR"

            MAGIC=$(od -A n -t x1 -N 4 "$IMG_PATH" | tr -d ' \n')

            if [[ "$MAGIC" == "55424923" || "$MAGIC" == "31181006" ]]; then
                echo " -> Unpacking $img_name (UBI/UBIFS) в $DEST_DIR/ ..."
                if [ "$HAS_UBI" = "true" ]; then
                    if ubireader_extract_files -o "$DEST_DIR" "$IMG_PATH" > /dev/null 2>&1; then
                        echo "    [SUCCESS] UBIFS unpacked!"
                    else
                        echo "    [ERROR] with ubi_reader."
                    fi
                else
                    echo "    [SKIP] Need ubi_reader."
                fi

            elif [[ "$MAGIC" == "8519"* || "$MAGIC" == "1985"* ]]; then
                echo " -> Unpacking $img_name (JFFS2) to $DEST_DIR/ ..."
                if [ "$HAS_JFFS2" = "true" ]; then
                    if jefferson "$IMG_PATH" -d "$DEST_DIR" > "$OUT_DIR/jefferson_log_$FOLDER_NAME.txt" 2>&1; then
                        echo "    [SUCCESS] JFFS2 unpacked!"
                        rm -f "$OUT_DIR/jefferson_log_$FOLDER_NAME.txt"
                    else
                        echo "    [ERROR] with jefferson!"
                        echo "    --- Start error log ---"
                        cat "$OUT_DIR/jefferson_log_$FOLDER_NAME.txt" | sed 's/^/      /'
                        echo "    --- End error log ---"
                    fi
                else
                    echo "    [SKIP] Need jefferson."
                fi

            else
                echo " -> [SKIP] $img_name: Wrong format (Magic: $MAGIC)."
            fi
        fi
    done

    echo " Done!"
fi

