# Linux Kernel bbappend (`linux-noble-nvidia-tegra`)

## Purpose

1. Enables kernel probe (`kprobes`) support in the NVIDIA Tegra Linux kernel for Jetson Orin platforms.
2. Enables the built-in NXP PCA9685 16-channel I2C PWM controller driver (`CONFIG_PWM_PCA9685`).

## Background & Rationale

### `kprobes.cfg`
- **Dependency Chain:** The build includes ROS 2 and MoveIt 2. MoveIt 2 relies on `tracetools` for instrumentation, which triggers the following dependency chain:
  ```
  tracetools -> lttng-tools -> lttng-modules
  ```
- **Build Failure:** `lttng-modules` (version 2.14+) requires `CONFIG_KPROBES` on Linux kernels $\ge$ 5.7.0. Without it, the build fails with:
  ```
  src/wrapper/kallsyms.c:20: #error "LTTng-modules requires CONFIG_KPROBES on kernels >= 5.7.0"
  ```
- **Default NVIDIA Configuration:** The default `defconfig` for the NVIDIA Tegra 6.8 kernel used for Orin has `# CONFIG_KPROBES is not set`, although prerequisites (`CONFIG_HAVE_KPROBES`, `CONFIG_TRACEPOINTS`, and `CONFIG_FTRACE`) are already enabled.

### `pca9685.cfg`
- Enables `CONFIG_PWM_PCA9685=y` so the PCA9685 servo driver board (configured via Device Tree overlay `tegra234-eezybot-pca9685.dtbo` on `/bus@0/i2c@c250000` at address `0x60`) binds to the kernel `pwm-pca9685` driver at boot and exposes `/sys/class/pwm/pwmchipN` for `eezybotarm_hardware`.

## Applied Changes

The configuration fragments [`kprobes.cfg`](./kprobes.cfg) and [`pca9685.cfg`](./pca9685.cfg) are added to `SRC_URI` in [`linux-noble-nvidia-tegra_%.bbappend`](./linux-noble-nvidia-tegra_%.bbappend):

```ini
CONFIG_KPROBES=y
CONFIG_KPROBE_EVENTS=y
```

```ini
CONFIG_PWM_PCA9685=y
```

This allows `lttng-modules` to compile cleanly without needing to strip out LTTng tracing or modify the ROS 2 MoveIt 2 dependency graph, and guarantees the PCA9685 PWM sysfs interface is ready before `eezybotarm.service` starts.
