# Xiaomi MIX 2S (`polaris`) HyperOS Kernel + BakaSU

面向 **Xiaomi MIX 2S (`polaris`) / HyperOS (Android 13)** 的 4.9.276 定制内核源码仓库，内置完整的 **GitHub Actions 一键同步最新 BakaSU 云编译工作流**。

## 核心特性（对比官方 / 移植底包）

- **官方规范与硬件安全恢复**：对齐官方命名 `4.9.276-perf-gd5d1f875e6f9`、`builder@mi-server`，恢复 `CONFIG_UNMAP_KERNEL_AT_EL0=y`（KPTI）与 `CONFIG_HARDEN_BRANCH_PREDICTOR=y`，清空 DTB/DTS 中的 `mitigations=off / kpti=0 / ssbd=force-off / audit=0`。
- **BakaSU 手动 Hook 集成**：支持动态拉取最新 [Baka-SU/BakaSU](https://github.com/Baka-SU/BakaSU) 并自动应用 `polaris/patches/bakasu-polaris.patch`（完整修复 4.9 `selinux_hide`、`-EBUSY` 延迟卸载兜底、保留 `Seccomp: 2`、`/metadata` 保护与最小化 Enforcing 白名单）。
- **HyperOS 硬件与外设内核级修复**：
  - 5GHz DFS 信道 Wi-Fi 心跳丢失防误断流（`qcacld-3.0`）
  - Android 13 蓝牙（UID `1002`）低优先级实时线程与唤醒定时器兼容
  - `pmi8998` 振动马达 `sysfs_leds` SELinux 标签直出
- **内存与流畅度基础**：开启 `LZ4`/`LZ4HC` ZRAM（默认 `lz4`）、`CONFIG_PSI=y`、`CONFIG_OVERLAY_FS=y`，附带纯 `sysfs`/`sysctl` 调优脚本 `polaris/scripts/polaris-tune.sh`。
- **内核级隐身增强**：`/proc/cmdline` 净化、`/proc/config.gz` 脱敏、`u:r:ksu:s0` AVC 审计静音、以及按 HMA-OSS 同步隐藏 UID 的优先级侧信道过滤（`prio-uid-ctl` + `sync-hidden-uids.sh`）。

## 一键更新最新 BakaSU 内核（GitHub Actions）

1. 打开本仓库的 **Actions** → **Build Polaris BakaSU Kernel** → 点击 **Run workflow**。
2. `bakasu_ref` 默认 `main`（自动拉取 `Baka-SU/BakaSU` 最新提交，也可填指定 tag 或 commit SHA）。
3. 勾选 `publish_release` 可直接生成带刷机包的 Release；否则可在本次 Run 底部的 **Artifacts** 下载 `AK3-polaris-hyperos-4.9.276-perf-bakasu-<sha>-<date>.zip`。
4. 通过 KernelSU/BakaSU 管理器或 Recovery 刷入 AnyKernel3 zip 即可。

## 本地 WSL 一键更新编译

```bash
NDK_DIR=/path/to/android-ndk-r21e ./polaris/scripts/build-local.sh
# 指定特定 BakaSU 提交：
BAKASU_REF=<commit-or-tag> ./polaris/scripts/build-local.sh
```

## 目录说明

- `arch/arm64/configs/polaris_hyperos_bakasu_defconfig`：完整实机验证过的内核配置
- `polaris/patches/bakasu-polaris.patch`：BakaSU 4.9 适配补丁（CI 与本地脚本自动打入）
- `polaris/dtb/polaris-hyperos-clean.dtb`：净化 `bootargs` 后的 HyperOS DTB
- `polaris/anykernel/anykernel.sh`：AnyKernel3 刷机脚本
- `polaris/tools/prio-uid-ctl.c` & `polaris/scripts/sync-hidden-uids.sh`：隐藏 UID 优先级同步工具
- `polaris/scripts/polaris-tune.sh`：MIX 2S HyperOS 流畅性调优开机脚本
- `.github/workflows/build-bakasu.yml`：GitHub Actions 自动云编译工作流
