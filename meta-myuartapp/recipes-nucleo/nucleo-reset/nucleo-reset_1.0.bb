SUMMARY = "Reset the Nucleo board"
DESCRIPTION = "Command to reset the Nucleo board in the atoBench project"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

SRC_URI = "file://nucleo_reset"

RDEPENDS:${PN} = "raspi-utils"

S = "${UNPACKDIR}"

do_install() {
    install -d ${D}${bindir}
    install -m 0755 ${S}/nucleo_reset ${D}${bindir}/nucleo-reset
}

inherit allarch

COMPATIBLE_MACHINE = "^rpi$"