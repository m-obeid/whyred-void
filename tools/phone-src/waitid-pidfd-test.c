/* Reap a child through waitid(P_PIDFD), as GLib's child watch does */
#include <errno.h>
#include <stdio.h>
#include <string.h>
#include <sys/syscall.h>
#include <sys/wait.h>
#include <unistd.h>

#ifndef P_PIDFD
#define P_PIDFD 3
#endif

int main(void)
{
	pid_t child = fork();
	if (child == 0)
		_exit(7);

	int fd = syscall(434 /* pidfd_open */, child, 0);
	siginfo_t info = { 0 };
	int ret = waitid(P_PIDFD, fd, &info, WEXITED);
	printf("pidfd_open=%d waitid(P_PIDFD)=%d (%s) exit status=%d\n",
	       fd, ret, ret ? strerror(errno) : "ok", info.si_status);
	return ret != 0;
}
