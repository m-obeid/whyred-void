/* Mount procfs through /proc/self/fd/N of an O_PATH fd, as bubblewrap does */
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <sys/mount.h>
#include <sys/stat.h>

int main(void)
{
	char target[64];

	mkdir("/tmp/mlt", 0755);
	if (mount("none", "/tmp/mlt", "tmpfs", 0, NULL))
		perror("tmpfs");
	mkdir("/tmp/mlt/proc", 0755);

	int fd = open("/tmp/mlt/proc", O_PATH | O_NOFOLLOW | O_CLOEXEC);
	snprintf(target, sizeof target, "/proc/self/fd/%d", fd);
	int r = mount("proc", target, "proc", MS_NOSUID | MS_NODEV | MS_NOEXEC, NULL);
	printf("proc via %s: %s\n", target, r ? strerror(errno) : "ok");

	r = mount("proc", "/tmp/mlt/proc", "proc", MS_NOSUID | MS_NODEV | MS_NOEXEC, NULL);
	printf("proc via plain path: %s\n", r ? strerror(errno) : "ok");
	return 0;
}
