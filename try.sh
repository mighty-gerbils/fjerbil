pkg install -y gcc zstd curl >/dev/null; mkdir /z
curl -sSfL -o /zstd.tar.gz https://github.com/facebook/zstd/releases/download/v1.6.0/zstd-1.6.0.tar.gz; sha256 /zstd.tar.gz; tar xzf /zstd.tar.gz -C /z --strip-components=1
cat > mem.c <<'C'
#define _GNU_SOURCE
#include <sys/mman.h>
#include <unistd.h>
#include <stdio.h>
#include <errno.h>
#include <string.h>
extern char**environ;
int main(int c,char**v){int fd=memfd_create("x",MFD_CLOEXEC);char b[65536];int n;FILE*f=fopen("/bin/echo","r");while((n=fread(b,1,sizeof b,f))>0)write(fd,b,n);fexecve(fd,v,environ);printf("fexecve of a memfd: %s\n",strerror(errno));return 0;}
C
cc mem.c -o mem && ./mem hello
cat > prog.c <<'C'
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <pthread.h>
#include <netdb.h>
#include <signal.h>
static __thread int t=5; static char bss[3000000]; int data[100000]={1,2,3};
static void*f(void*x){t++;return (void*)(long)t;}
static void h(int s){printf("signal %d\n",s);}
extern char**environ;
int main(int c,char**v){int i,z=0;for(i=0;i<sizeof bss;i++)z|=bss[i];pthread_t p;void*r;pthread_create(&p,0,f,0);pthread_join(p,&r);
 char*m=malloc(50000000);memset(m,1,50000000);signal(SIGUSR1,h);raise(SIGUSR1);struct addrinfo*a;int g=getaddrinfo("github.com","443",0,&a);
 printf("args %d %s %s, HOME=%s, tls %d thread %ld, bss %d data %d, name %d, env %d\n",c,v[0],c>1?v[1]:"",getenv("HOME"),t,(long)r,z,data[2],g,environ[0]!=0);char*q=0;if(c>2)*q=1;return 7;}
C
gcc -O2 -static -no-pie prog.c -lpthread -o prog && ./prog a; echo $?
readelf -lW prog
gcc -O2 tools/pack/filter.c -o filter
code=$(readelf -SW prog | awk '{ sub(/^ *\[ *[0-9]+\] */, "") } $1 == ".text" { print $4, $5 }'); a=$((0x${code% *})); n=$((0x${code#* })); s=$(stat -f %z prog); echo $a $n $s
./filter prog parts $a $n $((s/4)) $((s/2)) $((s*3/4))
rm -f fj.zst; o=0; for e in $((s/4)) $((s/2)) $((s*3/4)) $s; do tail -c +$((o+1)) parts | head -c $((e-o)) | zstd -q --ultra -22 --content-size --stream-size=$((e-o)) >> fj.zst; o=$e; done
cp tools/pack/stub.c tools/pack/*.h tools/pack/packed.S .; l=/z/lib
gcc -O2 -DCODE=$a -DCODE_SIZE=$n -s -static -no-pie -ffunction-sections -fdata-sections -fno-asynchronous-unwind-tables -fno-unwind-tables -Wl,--gc-sections -Wl,-z,noseparate-code -Wl,--build-id=none -Wl,-Ttext-segment=0x70000000 \
  -I$l -DXXH_NAMESPACE=ZSTD_ -DZSTD_LEGACY_SUPPORT=0 -DZSTD_STRIP_ERROR_STRINGS=1 -DHUF_FORCE_DECOMPRESS_X1 -DZSTD_FORCE_DECOMPRESS_SEQUENCES_SHORT \
  stub.c packed.S $l/common/entropy_common.c $l/common/error_private.c $l/common/fse_decompress.c $l/common/xxhash.c $l/common/zstd_common.c $l/decompress/*.c $l/decompress/huf_decompress_amd64.S -lpthread -o packed-prog
ls -l prog fj.zst packed-prog; ./packed-prog a; echo $?; ./packed-prog a b; echo $?; sysctl kern.elf64.aslr
i=0; while [ $i -lt 200 ]; do ./packed-prog x >/dev/null; [ $? = 7 ] || echo bad; i=$((i+1)); done; echo 200 times
time sh -c 'for i in 1 2 3 4 5 6 7 8 9 10; do ./packed-prog >/dev/null; done'
