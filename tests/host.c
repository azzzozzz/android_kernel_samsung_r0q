// SPDX-License-Identifier: GPL-2.0
/* Execute the actual patched function with mock single-threaded kernel primitives. */
#include <assert.h>
#include <errno.h>
#include <limits.h>
#include <stdbool.h>
#include <stdio.h>
#include <string.h>
#include <linux/close_range.h>
#define N 192U
#define NR_OPEN_MAX (1U << 20)
#define CLONE_FILES 1024
#define min(a,b) ((a)<(b)?(a):(b))
#define swap(a,b) do { __typeof__(a) tmp=(a); (a)=(b); (b)=tmp; } while(0)
struct fdtable { unsigned max_fds; bool close_on_exec[N]; bool open[N]; };
struct files_struct {struct fdtable tab; int file_lock;};
struct task_struct {struct files_struct *files;};
struct file {int dummy;};
static struct file handle;
static struct files_struct shared,copy;
static struct task_struct task;
static bool sharing,fail_alloc;
static unsigned puts_count;
#define current (&task)
#define files_fdtable(f) (&(f)->tab)
#define rcu_read_lock() ((void)0)
#define rcu_read_unlock() ((void)0)
#define task_lock(x) ((void)0)
#define task_unlock(x) ((void)0)
#define cond_resched() ((void)0)
static void spin_lock(int *p){assert(!*p);*p=1;}
static void spin_unlock(int *p){assert(*p);*p=0;}
static void bitmap_set(bool *map,unsigned from,unsigned n){
 assert(shared.file_lock||copy.file_lock);
 assert(n>0 && from<N && n<=N-from);
 for(unsigned i=0;i<n;i++) map[from+i]=true;
}
static int unshare_fd(unsigned flags,unsigned cap,struct files_struct **ret){
 assert(flags==CLONE_FILES);
 if(!sharing) return 0;
 if(fail_alloc) return -ENOMEM;
 copy=shared;
 for(unsigned i=cap;i<N;i++) copy.tab.open[i]=false;
 *ret=&copy;return 0;
}
static struct file *pick_file(struct files_struct *f,unsigned i){
 assert(i<N);
 if(!f->tab.open[i]) return NULL;
 f->tab.open[i]=false;return &handle;
}
static void filp_close(struct file *h,struct files_struct *f){assert(h==&handle && f);}
static void put_files_struct(struct files_struct *f){assert(f==&shared);puts_count++;}
#include "function.inc"
int main(void){
 unsigned ends[]={0,1,3,31,63,64,65,127,128,190,191,192,193,UINT_MAX};
 unsigned flags[]={0,2,4,6,1,8,UINT_MAX};
 unsigned tested=0;
 for(unsigned a=0;a<sizeof ends/sizeof *ends;a++)
 for(unsigned b=0;b<sizeof ends/sizeof *ends;b++)
 for(unsigned c=0;c<sizeof flags/sizeof *flags;c++)
 for(unsigned mode=0;mode<3;mode++){
  unsigned lo=ends[a],hi=ends[b],fl=flags[c];
  sharing=mode!=0;fail_alloc=mode==2;
  puts_count=0;shared=(struct files_struct){.tab.max_fds=N};task.files=&shared;
  for(unsigned i=0;i<N;i++){shared.tab.open[i]=(i%7)!=0;shared.tab.close_on_exec[i]=(i%11)==0;}
  struct files_struct orig=shared;
  int expected=(lo>hi || (fl&~6U))?-EINVAL:((fl&2)&&fail_alloc)?-ENOMEM:0;
  assert(__close_range(lo,hi,fl)==expected);
  bool split=!expected && sharing && (fl&2);
  assert(task.files==(split?&copy:&shared));
  assert(puts_count==split && !task.files->file_lock);
  if(split||expected) assert(!memcmp(&shared,&orig,sizeof orig));
  for(unsigned i=0;i<N;i++){
   bool hit=!expected && i>=lo && i<=hi;
   bool open=orig.tab.open[i] && !(hit && !(fl&4));
   assert(task.files->tab.open[i]==open);
   if(open) assert(task.files->tab.close_on_exec[i]==(orig.tab.close_on_exec[i]||(hit&&(fl&4))));
  }
  tested++;
 }
 printf("PASS: %u host cases with mocked kernel primitives\n",tested);
}
