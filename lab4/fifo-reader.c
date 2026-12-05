#include "common.h"
#include <fcntl.h>
#include <sys/stat.h>
int main(void){int fd=open("lab4.fifo",O_RDONLY|O_NOFOLLOW);if(fd<0)die("open");struct stat st;if(fstat(fd,&st)<0)die("fstat");if(!S_ISFIFO(st.st_mode)){fprintf(stderr,"not FIFO\n");close(fd);return 1;}copy_fd(fd,STDOUT_FILENO);close(fd);puts("EOF");return 0;}
