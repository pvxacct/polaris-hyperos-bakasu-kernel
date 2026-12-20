# Xiaomi MIX 2S (`polaris`) HyperOS Kernel + BakaSU

面向 **Xiaomi MIX 2S (`polaris`) / HyperOS (Android 13)** 的 4.9.276 定制内核源码仓库，内置 **全自动巡检 + 云编译 + 自动发布 GitHub Release** 工作流。

## 核心特性（对比官方 / 移植底包）

- **官方规范与硬件安全恢复**：对齐官方命名 `4.9.276-perf-gd5d1f875e6f9`、`builder@mi-server`，恢复 `CONFIG_UNMAP_KERNEL_AT_EL0=y`（KPTI）与 `CONFIG_HARDEN_BRANCH_PREDICTOR=y`，清空 DTB/DTS 中的 `mitigations=off / kpti=0 / ssbd=force-off / audit=0`。
- **BakaSU 手动 Hook 集成**：自动跟踪 [Baka-SU/BakaSU](https://github.com/Baka-SU/BakaSU) 上游并应用 `polaris/patches/bakasu-polaris.patch`（完整修复 4.9 `selinux_hide`、`-EBUSY` 延迟卸载兜底、保留 `Seccomp: 2`、`/metadata` 保护与最小化 Enforcing 白名单）。
- **HyperOS 硬件与外设内核级修复**：
  - 5GHz DFS 信道 Wi-Fi 心跳丢失防误断流（`qcacld-3.0`）
  - Android 13 蓝牙（UID `1002`）低优先级实时线程与唤醒定时器兼容
  - `pmi8998` 振动马达 `sysfs_leds` SELinux 标签直出
- **内存与流畅度基础**：开启 `LZ4`/`LZ4HC` ZRAM（默认 `lz4`）、`CONFIG_PSI=y`、`CONFIG_OVERLAY_FS=y`，附带纯 `sysfs`/`sysctl` 调优脚本 `polaris/scripts/polaris-tune.sh`。
- **内核级隐身增强**：`/proc/cmdline` 净化、`/proc/config.gz` 脱敏、`u:r:ksu:s0` AVC 审计静音、以及按 HMA-OSS 同步隐藏 UID 的优先级侧信道过滤（`prio-uid-ctl` + `sync-hidden-uids.sh`）。

## 自动更新机制（GitHub Actions）

- **每日自动巡检**：每天北京时间 `06:00`（`22:00 UTC`）自动查询 `Baka-SU/BakaSU` 中 `kernel/` 目录的最新提交（忽略仅改 Manager 翻译/UI 的提交，零无效构建）。
- **有更新自动编译发 Release**：若该 `kernel/` 提交尚未发布过 `bakasu-<sha>`，自动拉取最新 BakaSU、应用 4.9 适配补丁、命中 NDK 缓存编译并自动发布 **GitHub Release**（含 AnyKernel3 刷机包、`Image.gz-dtb`、`prio-uid-ctl`、`SHA256SUMS.txt` 与近期内核变更日志）。
- **补丁冲突自动建 Issue**：若上游重构导致 `polaris/patches/bakasu-polaris.patch` 无法应用，工作流会自动创建一个带冲突详情的 GitHub Issue 提醒人工适配。
- **手动触发**：随时可在 **Actions → Build Polaris BakaSU Kernel → Run workflow** 手动指定 `bakasu_ref` 并触发构建。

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
- `.github/workflows/build-bakasu.yml`：GitHub Actions 定时巡检与自动发版工作流
