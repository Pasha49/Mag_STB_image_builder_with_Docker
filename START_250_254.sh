#!/bin/bash

MODELS=("$@")

if [ ${#MODELS[@]} -eq 0 ]; then
    echo "Use: $0 <model1> [model2] ..."
    echo "Exsmple: $0 250 254"
    exit 1
fi

for MODEL in "${MODELS[@]}"; do
    ENV_FILE="provider/.env_${MODEL}"

    if [ ! -f "$ENV_FILE" ]; then
        echo "Error: File $ENV_FILE not found! Skip $MODEL."
        continue
    fi

    "$PWD"/2_copy_${MODEL}.sh

    sudo docker run --rm --env-file "$ENV_FILE" -v "$PWD"/mag_project:/workspace \
      -e MODEL="$MODEL" \
      -e INTERNAL_PORTAL=mini \
      mag-builder /workspace/build.sh
done

