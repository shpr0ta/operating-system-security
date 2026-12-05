#include "common.h"
#include <pthread.h>
#include <sys/syscall.h>
static pthread_mutex_t lock=PTHREAD_MUTEX_INITIALIZER;static int shared;
static void check(int e){if(e){errno=e;die("pthread");}}
static void *worker(void *arg){(void)arg;check(pthread_mutex_lock(&lock));shared++;printf("PID=%ld TID=%ld shared=%d address=%p\n",(long)getpid(),syscall(SYS_gettid),shared,(void*)&shared);fflush(stdout);check(pthread_mutex_unlock(&lock));sleep(15);return NULL;}
int main(void){pthread_t t[3];printf("main PID=%ld TID=%ld\n",(long)getpid(),syscall(SYS_gettid));for(int i=0;i<3;i++)check(pthread_create(&t[i],NULL,worker,NULL));for(int i=0;i<3;i++)check(pthread_join(t[i],NULL));printf("final shared=%d\n",shared);check(pthread_mutex_destroy(&lock));return 0;}
