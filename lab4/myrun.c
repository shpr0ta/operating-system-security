#include "common.h"
int main(int argc,char **argv){if(argc<2){fprintf(stderr,"usage: myrun program [args...]\n");return 2;}pid_t p=spawn();if(!p){execvp(argv[1],argv+1);int e=errno;perror("execvp");_exit(e==ENOENT?127:126);}return report(p,reap(p));}
