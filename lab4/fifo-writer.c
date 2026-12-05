#include "common.h"
#include <fcntl.h>
#include <sys/stat.h>
int main(void){if(mkfifo("lab4.fifo",0600)<0&&errno!=EEXIST)die("mkfifo");struct stat st;if(lstat("lab4.fifo",&st)<0)die("lstat");if(!S_ISFIFO(st.st_mode)||st.st_uid!=getuid()||(st.st_mode&077)){fprintf(stderr,"unsafe FIFO\n");return 1;}signal(SIGPIPE,SIG_IGN);int fd=open("lab4.fifo",O_WRONLY|O_NOFOLLOW);if(fd<0)die("open");if(fstat(fd,&st)<0)die("fstat");if(!S_ISFIFO(st.st_mode)){close(fd);return 1;}const char *s="first\nsecond\nthird\n";write_all(fd,s,strlen(s));close(fd);return 0;}
