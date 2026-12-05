#include "common.h"
int main(int argc,char **argv){if(argc>2||(argc==2&&strcmp(argv[1],"missing")))return 2;char *args[]={"childinfo","alpha","beta",NULL};char *env[]={"LAB_MODE=demo","LAB_USER=student",NULL};printf("launcher PID=%ld\n",(long)getpid());fflush(stdout);execve(argc==2?"./nonexistent-lab4":"./childinfo",args,env);die("execve");}
