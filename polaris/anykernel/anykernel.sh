### AnyKernel3 Ramdisk Mod Script
## osm0sis @ xda-developers

properties() { '
kernel.string=Polaris BakaSU LZ4 PSI v2.3 (4.9.276) for Xiaomi MIX 2S (HyperOS)
do.devicecheck=1
do.modules=0
do.systemless=0
do.cleanup=1
do.cleanuponabort=0
device.name1=polaris
device.name2=
device.name3=
device.name4=
device.name5=
supported.versions=
supported.patchlevels=
supported.vendorpatchlevels=
'; }

boot_attributes() {
set_perm_recursive 0 0 755 644 $RAMDISK/*;
set_perm_recursive 0 0 750 750 $RAMDISK/init* $RAMDISK/sbin;
}

BLOCK=/dev/block/bootdevice/by-name/boot;
IS_SLOT_DEVICE=0;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;

. tools/ak3-core.sh;

dump_boot;

# Ensure SELinux enforcing so Seccomp: 2 and integrated kernel rules work out of the box
patch_cmdline "androidboot.selinux=permissive" "androidboot.selinux=enforcing";
patch_cmdline "buildvariant=userdebug" "buildvariant=user";

write_boot;
