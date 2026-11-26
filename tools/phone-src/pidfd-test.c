/* Open a pidfd for ourselves and print its fdinfo, as polkit does */
#include <stdio.h>
#include <sys/syscall.h>
#include <stdlib.h>
#include <unistd.h>

int main(int argc, char **argv)
{
	char path[64], buf[512];
	int target = argc > 1 ? atoi(argv[1]) : getpid();
	int fd = syscall(434 /* pidfd_open */, target, 0);
	printf("pidfd_open(%d) = %d\n", target, fd);
	if (fd < 0) {
		perror("pidfd_open");
		return 1;
	}
	snprintf(path, sizeof path, "/proc/self/fdinfo/%d", fd);
	FILE *f = fopen(path, "r");
	while (f && fgets(buf, sizeof buf, f))
		fputs(buf, stdout);
	return 0;
}
