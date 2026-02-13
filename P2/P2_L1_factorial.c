#include<stdio.h>
int ans[1010];
void f(int n){
    // int ans[1010];
    ans[0]=1;
    int l,i,j,carry,temp;
    //ans=ans*i
    for(i=l=1;i<=n;i++){
        carry=0;
        for(j=0;j<l;j++){
            temp=ans[j]*i+carry;
            ans[j]=temp%10;
            carry=temp/10;
        }
        while(carry>0){
            ans[l]=carry%10;
            l++;
            carry/=10;
        }
    }
    for(j=l-1;j>=0;j--)printf("%d",ans[j]);
}
int main()
{
    int n;
    scanf("%d",&n);
    f(n);
    return 0;
}