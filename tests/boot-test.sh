#!/bin/bash
# Boot the TridentOS ISO in QEMU without a screen and check the serial boot log.
# Usage: tests/boot-test.sh tridentos-0.1-amd64.iso   (needs qemu-system-x86 and xorriso)
set -euo pipefail
iso=${1:?usage: boot-test.sh ISO}
work=$(mktemp -d)
trap 'kill "${qemu_pid:-0}" 2>/dev/null || true; rm -rf "$work"' EXIT

# Boot the live kernel directly so its messages go to the serial port.
xorriso -osirrox on -indev "$iso" -extract /live/vmlinuz "$work/vmlinuz" -extract /live/initrd.img "$work/initrd.img" >/dev/null 2>&1
accel=(-machine accel=tcg)
[ -w /dev/kvm ] && accel=(-enable-kvm -cpu host)

rm -f serial.log
qemu-system-x86_64 "${accel[@]}" -m 3072 -smp 2 -cdrom "$iso" \
	-kernel "$work/vmlinuz" -initrd "$work/initrd.img" \
	-append "boot=live components console=ttyS0,115200 hostname=tridentos username=trident apparmor=1 security=apparmor systemd.unit=multi-user.target" \
	-display none -serial file:serial.log -no-reboot &
qemu_pid=$!

deadline=$((SECONDS + 1500))
until grep -q "tridentos login:" serial.log 2>/dev/null; do
	if ! kill -0 "$qemu_pid" 2>/dev/null; then echo "QEMU exited before the login prompt"; tail -50 serial.log; exit 1; fi
	if [ "$SECONDS" -gt "$deadline" ]; then echo "No login prompt within the time limit"; tail -80 serial.log; exit 1; fi
	sleep 10
done
echo "Reached the login prompt after ${SECONDS}s"
sleep 20 # let late services finish

fail=0
check() { # check "what" "pattern"
	if grep -qE "$2" serial.log; then echo "PASS: $1"; else echo "FAIL: $1"; fail=1; fi
}
check "AppArmor initialised by the kernel" "AppArmor: AppArmor initialized|apparmor=\"STATUS\"|Load AppArmor profiles"
check "firewall (ufw) started" "(Started|Finished) .*(ufw|Uncomplicated firewall)"
check "automatic security updates service started" "Started .*[Uu]nattended"
if grep -q "\[FAILED\]" serial.log; then echo "NOTE: some units failed:"; grep "\[FAILED\]" serial.log || true; fi
check "TridentOS branding in the boot banner" "Welcome to .*TridentOS"
exit "$fail"
