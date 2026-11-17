FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "file://tegra234-eezybot-pca9685.dtso"

python do_compile:append() {
    import os

    devicetree_compile(
        os.path.join(d.getVar("UNPACKDIR"), "tegra234-eezybot-pca9685.dtso"),
        expand_includes("DT_INCLUDE", d),
        d,
    )
}
