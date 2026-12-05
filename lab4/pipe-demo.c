#include "common.h"
int main(void){int fd[2];if(pipe(fd)<0)die("pipe");pid_t p=spawn();if(!p){close(fd[0]);const char *s="one\ntwo\nthree\n";write_all(fd[1],s,strlen(s));close(fd[1]);_exit(0);}close(fd[1]);copy_fd(fd[0],STDOUT_FILENO);close(fd[0]);puts("EOF");return report(p,reap(p));}
