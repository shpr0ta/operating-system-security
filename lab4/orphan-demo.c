#include "common.h"
#include <time.h>
int main(void){setvbuf(stdout,NULL,_IONBF,0);int fd[2];if(pipe(fd)<0)die("pipe");pid_t p=spawn();if(!p){close(fd[0]);pid_t old=getppid();printf("child=%ld old PPID=%ld\n",(long)getpid(),(long)old);write_all(fd[1],"R",1);close(fd[1]);struct timespec t={0,10000000};while(getppid()==old)nanosleep(&t,NULL);printf("child=%ld new PPID=%ld\n",(long)getpid(),(long)getppid());sleep(3);_exit(0);}close(fd[1]);char b;ssize_t n;do{n=read(fd[0],&b,1);}while(n<0&&errno==EINTR);close(fd[0]);if(n!=1)return 1;printf("parent=%ld exits\n",(long)getpid());return 0;}
