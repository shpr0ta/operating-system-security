#include "common.h"
int main(int argc,char **argv){if(argc>2||(argc==2&&strcmp(argv[1],"wait")))return 2;pid_t p=spawn();if(!p)_exit(7);printf("parent=%ld child=%ld mode=%s\n",(long)getpid(),(long)p,argc==2?"wait":"zombie");fflush(stdout);if(argc==2)report(p,reap(p));sleep(15);return 0;}
