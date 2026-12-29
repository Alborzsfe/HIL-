#include "hil_protocol.h"
#include <string.h>
#include <limits.h>
static void u16put(uint8_t *p,uint16_t v){p[0]=(uint8_t)v;p[1]=(uint8_t)(v>>8);}
static uint16_t u16get(const uint8_t *p){return (uint16_t)((uint16_t)p[0] | ((uint16_t)p[1]<<8));}
static void i32put(uint8_t *p,int32_t v){uint32_t a=(uint32_t)v;for(int k=0;k<4;k++)p[k]=(uint8_t)(a>>(8*k));}
static int32_t i32get(const uint8_t *p){uint32_t a=0;for(int k=0;k<4;k++)a|=(uint32_t)p[k]<<(8*k);return a>INT32_MAX? (int32_t)(-(int64_t)(UINT32_MAX-a)-1):(int32_t)a;}
uint16_t hil_crc(const uint8_t *b,size_t n){
 uint16_t c=0xffff;for(size_t i=0;i<n;i++){c^=(uint16_t)b[i]<<8;for(int k=0;k<8;k++)c=(uint16_t)((c&0x8000)?((c<<1)^0x1021):(c<<1));}return c;
}
void hil_encode(const HilFrame *f,uint8_t o[HIL_SIZE]){o[0]=0xa5;o[1]=0x5a;o[2]=f->type;o[3]=HIL_VERSION;u16put(o+4,f->seq);i32put(o+6,f->x);i32put(o+10,f->y);i32put(o+14,f->z);u16put(o+18,hil_crc(o,18));}
int hil_decode(const uint8_t b[HIL_SIZE],HilFrame *f){
 if(b[0]!=0xa5||b[1]!=0x5a||b[3]!=HIL_VERSION||u16get(b+18)!=hil_crc(b,18))return 0;
 f->type=b[2];f->seq=u16get(b+4);f->x=i32get(b+6);f->y=i32get(b+10);f->z=i32get(b+14);return 1;
}
int hil_feed(HilParser *p,uint8_t byte,HilFrame *out){
 if(p->n==0&&byte!=0xa5)return 0;
 if(p->n==1&&byte!=0x5a){p->n=byte==0xa5?1:0;return 0;}
 p->buf[p->n++]=byte;if(p->n<HIL_SIZE)return 0;
 if(hil_decode(p->buf,out)){p->n=0;return 1;}
 p->invalid++;size_t keep=0;
 for(size_t i=1;i+1<HIL_SIZE;i++)if(p->buf[i]==0xa5&&p->buf[i+1]==0x5a){keep=HIL_SIZE-i;memmove(p->buf,p->buf+i,keep);break;}
 if(!keep&&p->buf[HIL_SIZE-1]==0xa5){p->buf[0]=0xa5;keep=1;}p->n=keep;return 0;
}
static float clamp(float x,float low,float hi){return x<low?low:x>hi?hi:x;}
void hil_controller_init(HilController *c,float dt){memset(c,0,sizeof(*c));c->kp=0.02f;c->ki=0.6f;c->vin=24.0f;c->dt=dt;}
int hil_reply(HilController *c,const HilFrame *r,HilFrame *s){
 if(r->type!=HIL_ECHO&&r->type!=HIL_PI&&r->type!=HIL_RESET)return 0;
 s->type=(uint8_t)(r->type|0x80);s->seq=r->seq;s->x=s->y=s->z=0;
 if(r->type==HIL_RESET){float dt=c->dt;hil_controller_init(c,dt);return 1;}
 if(r->type==HIL_ECHO){int64_t x=(int64_t)r->x*2;if(x>INT32_MAX||x<INT32_MIN)return 0;s->x=(int32_t)x;s->y=r->y;s->z=r->z;return 1;}
 if(c->have_last){uint16_t delta=(uint16_t)(r->seq-c->last);if(delta==0){*s=c->cached;return 1;}if(delta>=0x8000u)return 0;}
 if(r->x< -5000||r->x>40000||r->z<0||r->z>24000||r->y< -30000||r->y>30000)return 0;
 float ref=(float)r->z/1000.0f,v=(float)r->x/1000.0f,err=ref-v;
 float ii=clamp(c->integral+c->ki*c->dt*err,-1.0f,1.0f);
 float d=ref/c->vin+c->kp*err+ii;
 if((d>=0&&d<=1)||(d>1&&err<0)||(d<0&&err>0))c->integral=ii;
 d=clamp(ref/c->vin+c->kp*err+c->integral,0,1);
 s->x=(int32_t)(d*1000000.0f+0.5f);
 c->last=r->seq;c->have_last=1;c->cached=*s;return 1;
}


