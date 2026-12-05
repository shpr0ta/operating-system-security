#ifndef COMMON_H
#define COMMON_H
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <signal.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <limits.h>
static inline void die(const char *s){perror(s);exit(EXIT_FAILURE);}
static inline long number(const char *s,long min,long max){char *end;errno=0;long v=strtol(s,&end,10);if(errno||end==s||*end||v<min||v>max){fprintf(stderr,"invalid number: %s\n",s);exit(2);}return v;}
static inline pid_t spawn(void){pid_t p=fork();if(p<0)die("fork");return p;}
static inline int reap(pid_t p){int st;while(waitpid(p,&st,0)<0){if(errno!=EINTR)die("waitpid");}return st;}
static inline int report(pid_t p,int st){if(WIFEXITED(st)){printf("PID=%ld exit=%d\n",(long)p,WEXITSTATUS(st));return WEXITSTATUS(st);}if(WIFSIGNALED(st)){printf("PID=%ld signal=%d\n",(long)p,WTERMSIG(st));return 128+WTERMSIG(st);}return 1;}
static inline void write_all(int fd,const void *buf,size_t n){const char *p=buf;while(n){ssize_t k=write(fd,p,n);if(k<0&&errno==EINTR)continue;if(k<=0)die("write");p+=k;n-=(size_t)k;}}
static inline void copy_fd(int src,int dst){char b[4096];for(;;){ssize_t n=read(src,b,sizeof b);if(n<0&&errno==EINTR)continue;if(n<0)die("read");if(!n)break;write_all(dst,b,(size_t)n);}}
#endif
