#!/bin/sh
# vendor.sh GERBIL: takes :std/git from a checkout of Gerbil into vendor/std
cd "$(dirname "$0")/.." && rm -rf vendor/std/git vendor/std/git.ss && cp -r "$1/src/std/git.ss" "$1/src/std/git" vendor/std/ && rm -f vendor/std/git/*-test* vendor/std/git/*.md && ls vendor/std vendor/std/git
