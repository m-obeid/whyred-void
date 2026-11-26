/* Reboot into the bootloader (fastboot): reboot(2) with RESTART2 and the "bootloader" argument */
#include <linux/reboot.h>
#include <stdio.h>
#include <sys/syscall.h>
#include <unistd.h>

int main(int argc, char **argv)
{
	const char *target = argc > 1 ? argv[1] : "bootloader";

	sync();
	syscall(SYS_reboot, LINUX_REBOOT_MAGIC1, LINUX_REBOOT_MAGIC2,
		LINUX_REBOOT_CMD_RESTART2, target);
	perror("reboot");
	return 1;
}
