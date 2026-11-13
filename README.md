# README

# setup for Raspberry Pi 4

setup

    bitbake-setup init configs/rpi4-wrynose.conf.json

or non-interactive :

    bitbake-setup init --non-interactive configs/rpi4-wrynose.conf.json rpi4 machine/raspberrypi4-64 distro/poky

# build

source the line output by bit-bake-setup

    source bitbake-builds/rpi4-raspberrypi4-64-poky/build/init-build-env

build

    bitbake core-image-minimal
