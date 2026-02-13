#include<stdio.h>
int n,m,ans=0,i1,j1,i2,j2;
int a[12][12];
int vis[12][12];
int dx[4]={0,-1,1,0};
int dy[4]={1,0,0,-1};
//当前位置为(x,y)
void dfs(int x,int y){
    int i,x1,y1;
    if(x==i2&&y==j2){
        ans++;
        return;
    }
    for(i=0;i<=3;i++){
        x1=x+dx[i];
        y1=y+dy[i];
        if(a[x1][y1]==0&&vis[x1][y1]==0){
            vis[x1][y1]=1;
            //保存i,x,y,x1,y1
            dfs(x1,y1);
            vis[x1][y1]=0;
        }
    }
}
int main(){
    int i,j;
    scanf("%d",&n);
    scanf("%d",&m);
    for(i=0;i<=n+1;i++){
        for(j=0;j<=m+1;j++){
            a[i][j]=1;
        }
    }
    for(i=1;i<=n;i++){
        for(j=1;j<=m;j++){
            scanf("%d",&a[i][j]);
        }
    }
    scanf("%d",&i1);
    scanf("%d",&j1);
    scanf("%d",&i2);
    scanf("%d",&j2);
    vis[i1][j1]=1;
    dfs(i1,j1);
    printf("%d",ans);
    return 0;
}