#include "common.h"
#include <time.h>
static double now(void){struct timespec t;if(clock_gettime(CLOCK_MONOTONIC,&t)<0)die("clock_gettime");return t.tv_sec+t.tv_nsec/1e9;}
static int poll_child(pid_t p,int *st,double end){for(;;){pid_t r=waitpid(p,st,WNOHANG);if(r==p)return 1;if(r<0&&errno!=EINTR)die("waitpid");if(now()>=end)return 0;struct timespec t={0,10000000};nanosleep(&t,NULL);}}
int main(int argc,char **argv){if(argc<3){fprintf(stderr,"usage: mytimeout seconds program [args...]\n");return 2;}long sec=number(argv[1],1,86400);double end=now()+sec;pid_t p=spawn();if(!p){execvp(argv[2],argv+2);int e=errno;perror("execvp");_exit(e==ENOENT?127:126);}int st;if(poll_child(p,&st,end)){puts("completed within limit");return report(p,st);}puts("timeout: SIGTERM");if(kill(p,SIGTERM)<0&&errno!=ESRCH)die("kill");if(!poll_child(p,&st,now()+1)){puts("timeout: SIGKILL");if(kill(p,SIGKILL)<0&&errno!=ESRCH)die("kill");st=reap(p);}report(p,st);return 124;}
