#include <algorithm>
#include <array>
#include <cassert>
#include <cstdio>
#include <set>
#include <vector>
using namespace std;
using Code=array<int,8>;
int pop(int x){return __builtin_popcount((unsigned)x);}
int sz[256],dp[256][256],ok[8][2][8];
vector<int> big, halves[256], peel[256];
set<Code> reps;
int nc=0, countLabels=0, best=0;
void grow(Code C,int n){
  if(n<8){
    for(int x=C[n-1]+1;x<64;x++){
      int i=0;
      while(i<n && pop(C[i]^x)>=3) i++;
      if(i==n){C[n]=x; grow(C,n+1);}
    }
    return;
  }
  ++nc;
  Code bestC=C;
  array<int,6> p={0,1,2,3,4,5};
  do{
    if(*max_element(p.begin(),p.begin()+3)>2) continue;
    Code T{};
    for(int i=0;i<8;i++) for(int j=0;j<6;j++)
      T[i]|=((C[i]>>p[j])&1)<<j;
    sort(T.begin(),T.end());
    bestC=min(bestC,T);
  }while(next_permutation(p.begin(),p.end()));
  reps.insert(bestC);
}
// For each row subset A and L output pattern G, find all
// columns admitting at least one common R label on these rows.
// A separate depth-limited search. A subproblem with no feasible
// protocol at that depth scores -1. Empty branches are unnecessary.
int mark[5][256][256], score[5][256][256], epoch;
bool leaf[256][256];
int bounded(int d,int A,int B){
  int cap=min(sz[A],sz[B])>2 ? sz[A]*sz[B] : 0;
  if(leaf[A][B])return cap;
  if(!d)return -1;
  if(mark[d][A][B]==epoch)return score[d][A][B];
  mark[d][A][B]=epoch;
  int &ans=score[d][A][B];
  ans=-1;
  for(int side=0;side<2;side++){
    int m=side?B:A;
    for(int s=(m-1)&m;s;s=(s-1)&m){
      if(s>(m^s))continue;
      int x=side?bounded(d-1,A,s):bounded(d-1,s,B);
      if(x<0)continue;
      int y=side?bounded(d-1,A,m^s):bounded(d-1,m^s,B);
      if(y>=0)ans=max(ans,x+y);
      if(ans==cap)return ans;
    }
  }
  return ans;
}
int peak2=-1,peak3=-1,peak4=-1;
int solve(Code C){
  ++epoch;
  for(int a=0;a<8;a++) for(int b=0;b<8;b++){
    int h=a+8*b, d=7;
    for(int c:C) d=min(d,pop(h^c));
    assert(d<=2);
    for(int l=0;l<2;l++){
      int choices=0;
      for(int r=0;r<4;r++) if(pop(h^C[4*l+r])==d) choices|=1<<r;
      ok[a][l][b]=choices;
    }
  }
  for(int A=1;A<256;A++){
    bool fits[256]={};
    for(int G=A;;G=(G-1)&A){
      int B=0;
      for(int b=0;b<8;b++){
        int possible=15;
        for(int t=A;t && possible;t&=t-1){
          int a=__builtin_ctz((unsigned)t);
          possible &= ok[a][(G>>a)&1][b];
        }
        if(possible) B|=1<<b;
      }
      if(!fits[B])
        for(int t=B;t;t=(t-1)&B) fits[t]=true;
      if(!G) break;
    }
    copy(fits,fits+256,leaf[A]);
    if(sz[A]<3)continue;
    for(int B:big){
      int &v=dp[A][B];
      if(fits[B]){v=sz[A]*sz[B];continue;}
      v=0;
      for(int X:peel[A])v=max(v,dp[X][B]);
      for(int Y:peel[B])v=max(v,dp[A][Y]);
      for(int X:halves[A])v=max(v,dp[X][B]+dp[A^X][B]);
      for(int Y:halves[B])v=max(v,dp[A][Y]+dp[A][B^Y]);
    }
  }
  peak2=max(peak2,bounded(2,255,255));
  peak3=max(peak3,bounded(3,255,255));
  // Only test depth four to witness the unrestricted optimum.
  if(dp[255][255]>peak4 && dp[255][255]>=36)
    peak4=max(peak4,bounded(4,255,255));
  return dp[255][255];
}
int main(){
  for(int m=0;m<256;m++){
    sz[m]=pop(m);
    if(sz[m]<3)continue;
    big.push_back(m);
    for(int t=(m-1)&m;t;t=(t-1)&m){
      if(sz[t]<3)continue;
      if(sz[m^t]==1)peel[m].push_back(t);
      if(sz[m^t]>=3 && t<(m^t))halves[m].push_back(t);
    }
  }
  grow(Code{},1);
  for(Code C:reps){
    int hi=0;
    for(int L=1;L<256;L+=2)if(sz[L]==4){
      Code T{};int i=0,j=4;
      for(int a=0;a<8;a++)if(L>>a&1)T[i++]=C[a];else T[j++]=C[a];
      do{
        hi=max(hi,solve(T));countLabels++;
      }while(next_permutation(T.begin()+4,T.end()));
    }
    best=max(best,hi);
    for(int c:C)printf("%d ",c);
    printf("maxArea=%d\n",hi);
  }
  printf("codes=%d reps=%zu labels=%d minConcentrated=%d\n",
         nc,reps.size(),countLabels,64-best);
  printf("best non-concentrated counts at depth <=2, <=3, <=4: %d %d %d (-1 infeasible)\n",peak2,peak3,peak4);
  assert(peak2==-1 && peak3==16 && peak4==best && best==36);
  assert(nc==30 && reps.size()==3 && countLabels==2520);
}
