#include "common.h"
#include <sys/ipc.h>
#include <sys/shm.h>
int main(void){int id=shmget(IPC_PRIVATE,4096,IPC_CREAT|0600);if(id<0)die("shmget");char *p=shmat(id,NULL,0);if(p==(void*)-1){int e=errno;shmctl(id,IPC_RMID,NULL);errno=e;die("shmat");}strcpy(p,"Hello from System V shared memory");if(shmdt(p)<0){int e=errno;shmctl(id,IPC_RMID,NULL);errno=e;die("shmdt");}printf("%d\n",id);return 0;}
