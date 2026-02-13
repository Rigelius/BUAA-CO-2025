#include<stdio.h>
int fib(int x){
    if(x==0||x==1)return 1;
    return fib(x-1)+fib(x-2);
}
int main(){
    int n;
    scanf("%d",&n);
    printf("%d",fib(n));
    return 0;
}
//0 1 2 3 4 5 6
//1 1 2 3 5 8 13