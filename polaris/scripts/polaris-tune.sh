#!/system/bin/sh
# Polaris (SDM845) HyperOS Smoothness Tuning
# Pure sysfs/sysctl tuning — zero system property overrides, zero root-hiding side effects.

write_val() {
    [ -w "$1" ] && echo "$2" > "$1" 2>/dev/null
}

(
    sleep 15

    # 1. UFS 2.1 I/O Scheduler: low-latency deadline
    for b in sda sde; do
        Q="/sys/block/$b/queue"
        if [ -d "$Q" ]; then
            write_val "$Q/scheduler" "deadline"
            write_val "$Q/read_ahead_kb" "128"
            write_val "$Q/nr_requests" "128"
            write_val "$Q/rq_affinity" "2"
            write_val "$Q/iostats" "0"
            write_val "$Q/add_random" "0"
            if [ -d "$Q/iosched" ]; then
                write_val "$Q/iosched/read_expire" "100"
                write_val "$Q/iosched/write_expire" "500"
                write_val "$Q/iosched/writes_starved" "4"
                write_val "$Q/iosched/fifo_batch" "16"
            fi
        fi
    done

    # 2. CPU Schedutil & Touch Input Boost
    write_val /sys/module/cpu_boost/parameters/input_boost_freq "0:1324800 4:1286400"
    write_val /sys/module/cpu_boost/parameters/input_boost_ms "120"

    write_val /sys/devices/system/cpu/cpufreq/policy0/schedutil/up_rate_limit_us "500"
    write_val /sys/devices/system/cpu/cpufreq/policy0/schedutil/down_rate_limit_us "30000"
    write_val /sys/devices/system/cpu/cpufreq/policy0/schedutil/hispeed_freq "1324800"
    write_val /sys/devices/system/cpu/cpufreq/policy0/schedutil/hispeed_load "80"

    write_val /sys/devices/system/cpu/cpufreq/policy4/schedutil/up_rate_limit_us "500"
    write_val /sys/devices/system/cpu/cpufreq/policy4/schedutil/down_rate_limit_us "30000"
    write_val /sys/devices/system/cpu/cpufreq/policy4/schedutil/hispeed_freq "1612800"
    write_val /sys/devices/system/cpu/cpufreq/policy4/schedutil/hispeed_load "85"

    # 3. Qualcomm WALT Scheduler Migration (downmigrate must be set before upmigrate)
    write_val /proc/sys/kernel/sched_downmigrate "60"
    write_val /proc/sys/kernel/sched_upmigrate "75"
    write_val /proc/sys/kernel/sched_group_downmigrate "70"
    write_val /proc/sys/kernel/sched_group_upmigrate "85"
    write_val /proc/sys/kernel/sched_schedstats "0"

    # 4. CPU cgroup priority weights
    write_val /dev/cpuctl/top-app/cpu.shares "4096"
    write_val /dev/cpuctl/foreground/cpu.shares "2048"
    write_val /dev/cpuctl/system-background/cpu.shares "512"
    write_val /dev/cpuctl/background/cpu.shares "256"
    write_val /dev/cpuctl/dex2oat/cpu.shares "256"

    # 5. VM / LZ4 ZRAM tuning
    write_val /proc/sys/vm/page-cluster "0"
    write_val /proc/sys/vm/vfs_cache_pressure "80"
) &
