#include "common.h"
static volatile sig_atomic_t usr,term;
static void handler(int s){if(s==SIGUSR1)usr=1;else if(s==SIGTERM)term=1;}
int main(void){sigset_t block,old;sigemptyset(&block);sigaddset(&block,SIGUSR1);sigaddset(&block,SIGTERM);if(sigprocmask(SIG_BLOCK,&block,&old)<0)die("sigprocmask");struct sigaction sa={0};sa.sa_handler=handler;sigemptyset(&sa.sa_mask);if(sigaction(SIGUSR1,&sa,NULL)<0||sigaction(SIGTERM,&sa,NULL)<0)die("sigaction");setvbuf(stdout,NULL,_IONBF,0);printf("ready PID=%ld\n",(long)getpid());sigdelset(&old,SIGUSR1);sigdelset(&old,SIGTERM);while(!term){if(usr){usr=0;puts("SIGUSR1 received");}if(!term&&!usr)sigsuspend(&old);}puts("SIGTERM received; exit");return 0;}
