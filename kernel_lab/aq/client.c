#define _GNU_SOURCE
#include <arpa/inet.h>
#include <netinet/tcp.h>
#include <poll.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#include <stdint.h>
#include <assert.h>
#define C 32
#define LEN 256
#define MAX 5000000
#define RATE 8000
typedef long long ns;
static ns now(void) {
    struct timespec t;
    assert(!clock_gettime(CLOCK_MONOTONIC,&t));
    return t.tv_sec*1000000000LL+t.tv_nsec;
}
static struct pollfd sock[C];
static int pending[C],offset[C];
static unsigned char tx[C][LEN],rx[C][LEN];
static ns sent[C],due[C],rtt[MAX],lag[MAX],total[MAX];
static int cmp(const void *x,const void *y) {
    ns a=*(const ns*)x,b=*(const ns*)y;
    return (a>b)-(a<b);
}
static void stats(ns *v,int n,FILE *f,const char *metric) {
    qsort(v,n,sizeof(ns),cmp);
    if(f) for(int i=0;i<n;) {
        ns us=(v[i]+999)/1000;
        int j=i+1;
        while(j<n && (v[j]+999)/1000==us) j++;
        fprintf(f,"%s,%lld,%d\n",metric,us,j-i); i=j;
    }
}
static void issue(int i,int seq,ns scheduled) {
    assert(!pending[i]);
    memcpy(tx[i],&seq,sizeof(seq));
    sent[i]=now(); due[i]=scheduled?scheduled:sent[i];
    assert(send(sock[i].fd,tx[i],LEN,MSG_NOSIGNAL)==LEN);
    offset[i]=0; pending[i]=1;
}
static void run(const char *name,int secs,int fixed,const char *prefix) {
    puts(name); fflush(stdout);
    char go[12]; assert(fgets(go,sizeof(go),stdin));
    ns start=now(), stop=start+secs*1000000000LL;
    int n=0, issued=0;
    if(!fixed) for(int i=0;i<C;i++) issue(i,issued++,0);
    while(1) {
        ns t=now(), delay=1000000000LL;
        if(fixed) {
            while(issued<secs*RATE && !pending[issued%C]) {
                ns target=start+issued*(1000000000LL/RATE);
                if(target>t) {delay=target-t;break;}
                issue(issued%C,issued,target); issued++;
            }
            if(n==secs*RATE) break;
        } else if(n==issued) break;
        struct timespec wait={delay/1000000000LL,delay%1000000000LL};
        int ready=ppoll(sock,C,&wait,NULL);
        assert(ready>=0 && t<stop+30000000000LL);
        for(int i=0;i<C && ready;i++) if(sock[i].revents) {
            ready--; assert(pending[i]);
            int k=recv(sock[i].fd,rx[i]+offset[i],LEN-offset[i],0);
            assert(k>0); offset[i]+=k;
            if(offset[i]!=LEN) continue;
            ns end=now();
            assert(!memcmp(tx[i],rx[i],LEN) && n<MAX);
            rtt[n]=end-sent[i]; lag[n]=sent[i]-due[i]; total[n]=end-due[i]; n++;
            pending[i]=0;
            if(!fixed && end<stop) issue(i,issued++,0);
        }
    }
    ns elapsed=now()-start;
    FILE *f=NULL;
    if(!strcmp(name,"fixed") || !strcmp(name,"busy")) {
        char path[1024]; snprintf(path,sizeof(path),"%s-%s.hist",prefix,name);
        f=fopen(path,"w"); assert(f);
    }
    // Signal completion before sorting to keep GC window aligned with traffic.
    printf("%d,%lld\n",n,elapsed); fflush(stdout);
    if(f) {
        char path[1024]; snprintf(path,sizeof(path),"%s-%s.quantiles",prefix,name);
        FILE *q=fopen(path,"w"); assert(q);
        for(int j=0;j<3;j++) {
            ns *v=j==0?rtt:j==1?lag:total;
            const char *metric=j==0?"rtt":j==1?"lag":"total";
            stats(v,n,f,metric);
            fprintf(q,"%s,%lld,%lld,%lld,%lld\n",metric,v[(n-1)/2],v[(99LL*n-1)/100],v[(999LL*n-1)/1000],v[n-1]);
        }
        fclose(q); fclose(f);
    }
}
int main(int argc,char **argv) {
    assert(argc==3);
    struct sockaddr_in addr={.sin_family=AF_INET,.sin_port=htons(atoi(argv[1])),.sin_addr.s_addr=htonl(INADDR_LOOPBACK)};
    for(int i=0;i<C;i++) {
        sock[i].fd=socket(AF_INET,SOCK_STREAM,0); sock[i].events=POLLIN;
        int yes=1; assert(!setsockopt(sock[i].fd,IPPROTO_TCP,TCP_NODELAY,&yes,sizeof(yes)));
        assert(!connect(sock[i].fd,(void*)&addr,sizeof(addr)));
        for(int j=0;j<LEN;j++) tx[i][j]=(unsigned char)(i+j);
    }
    run("warm",6,0,argv[2]); run("settle",2,1,argv[2]);
    run("fixed",12,1,argv[2]); run("busy",6,0,argv[2]);
    return 0;
}
