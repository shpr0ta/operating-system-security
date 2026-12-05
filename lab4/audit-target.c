#include "common.h"
int main(int argc,char **argv){(void)argc;printf("PID=%ld argv[0]=%s\n",(long)getpid(),argv[0]);fflush(stdout);sleep(20);return 0;}
