#include "common.h"
int main(int argc,char **argv){if(argc>2)return 2;printf("PID=%ld PPID=%ld UID=%lu EUID=%lu\n",(long)getpid(),(long)getppid(),(unsigned long)getuid(),(unsigned long)geteuid());fflush(stdout);if(argc==2)sleep((unsigned)number(argv[1],0,120));return 0;}
