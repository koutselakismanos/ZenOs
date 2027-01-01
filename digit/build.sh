#!/bin/bash
# Makes zen-digit.sh: one file that turns a Fedora computer with Hyprland into Digit with our additions.
# usage: digit/build.sh > zen-digit.sh
cd "$(dirname "$0")" || exit 1
sed '/^__PATCH__$/,$d' install.in
echo __PATCH__
cat patches/*.patch | gzip -9n | base64
