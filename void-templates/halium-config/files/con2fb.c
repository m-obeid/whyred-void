/* Map virtual consoles to fb0 (FBIOPUT_CON2FBMAP), so fbcon attaches once the display is up */
#include <fcntl.h>
#include <linux/fb.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/ioctl.h>

int main(int argc, char **argv)
{
	int first = argc > 1 ? atoi(argv[1]) : 1;
	int last = argc > 2 ? atoi(argv[2]) : first;
	int fd = open("/dev/fb0", O_RDWR);
	if (fd < 0) {
		perror("/dev/fb0");
		return 1;
	}
	for (int c = first; c <= last; c++) {
		struct fb_con2fbmap map = { .console = c, .framebuffer = 0 };
		if (ioctl(fd, FBIOPUT_CON2FBMAP, &map))
			perror("FBIOPUT_CON2FBMAP");
	}
	return 0;
}
