/* Replay bubblewrap's setup steps before its procfs mount, to find what 4.19 refuses */
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <sched.h>
#include <stdio.h>
#include <string.h>
#include <sys/mount.h>
#include <sys/stat.h>
#include <sys/syscall.h>
#include <sys/wait.h>
#include <unistd.h>

static void step(const char *what, int r)
{
	printf("%-44s %s\n", what, r ? strerror(errno) : "ok");
}

int main(int argc, char **argv)
{
	int bind_old_proc = argc > 1 && argv[1][0] == '1';
	char target[64];

	step("mount / rslave", mount(NULL, "/", NULL, MS_REC | MS_SLAVE, NULL));
	step("tmpfs on /tmp", mount("tmpfs", "/tmp", "tmpfs", MS_NOSUID | MS_NODEV, NULL));
	chdir("/tmp");
	mkdir("newroot", 0755);
	mkdir("oldroot", 0755);
	step("bind newroot onto itself", mount("newroot", "newroot", NULL, MS_BIND | MS_REC, NULL));
	step("pivot_root", syscall(SYS_pivot_root, "/tmp", "oldroot"));
	chdir("/");
	mkdir("proc", 0755);
	if (bind_old_proc)
		step("bind oldroot/proc on proc", mount("oldroot/proc", "proc", NULL, MS_BIND | MS_REC, NULL));
	mkdir("/newroot/proc", 0755);
	int fd = open("/newroot/proc", O_PATH | O_NOFOLLOW | O_CLOEXEC);
	snprintf(target, sizeof target, "%s/self/fd/%d", bind_old_proc ? "/proc" : "/oldroot/proc", fd);
	step(target, mount("proc", target, "proc", MS_NOSUID | MS_NODEV | MS_NOEXEC, NULL));
	return 0;
}
