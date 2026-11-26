#!/bin/bash

INTRO_DIR="$(cd "$(dirname "$0")" && pwd)" || exit 1

nasm -f bin "$INTRO_DIR/intro.asm" -o "$INTRO_DIR/intro.com" &&
exec dosbox-x \
  -conf "$INTRO_DIR/dosbox.conf" \
  -c "mount c \"$INTRO_DIR\"" \
  -c "c:" \
  -c "intro.com"
