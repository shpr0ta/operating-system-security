#include "common.h"
int main(void){char *args[]={"lab4-demo-alias",NULL};char *env[]={"LAB_MODE=audit",NULL};execve("./audit-target",args,env);die("execve");}
