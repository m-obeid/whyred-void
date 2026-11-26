/* Ask statx for the mount ID, as flatpak's libglnx does */
#define _GNU_SOURCE
#include <fcntl.h>
#include <stdio.h>
#include <sys/stat.h>

int main(void)
{
	struct statx stx;
	if (statx(AT_FDCWD, "/", AT_SYMLINK_NOFOLLOW, STATX_TYPE | STATX_INO | STATX_MNT_ID, &stx)) {
		perror("statx");
		return 1;
	}
	printf("mask=0x%x mnt_id %s (%llu)\n", stx.stx_mask,
	       (stx.stx_mask & STATX_MNT_ID) ? "present" : "missing",
	       (unsigned long long)stx.stx_mnt_id);
	return !(stx.stx_mask & STATX_MNT_ID);
}
