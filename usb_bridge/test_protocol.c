#include "hil_protocol.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <limits.h>
#define CHECK(x) do{ if(!(x)){fprintf(stderr,"FAIL line %d\n",__LINE__);return 1;} }while(0)
int main(void){
 HilFrame f={HIL_ECHO,42,10,-1234,INT32_MIN},out,resp;
 HilParser p={0};HilController c;uint8_t b[HIL_SIZE];hil_controller_init(&c,.01f);
 CHECK(hil_crc((const uint8_t*)"123456789",9)==0x29b1);hil_encode(&f,b);CHECK(hil_decode(b,&out));CHECK(out.type==f.type&&out.seq==42&&out.x==10&&out.y==-1234&&out.z==INT32_MIN);
 printf("GOLDEN_HEX=");for(int i=0;i<HIL_SIZE;i++)printf("%02X",b[i]);printf("\n");
 for(int n=0;n<1000;n++){f.seq=(uint16_t)n;f.x=n;hil_encode(&f,b);int hit=0;for(int j=0;j<HIL_SIZE;j++)hit+=hil_feed(&p,b[j],&out);CHECK(hit==1&&out.seq==f.seq);CHECK(hil_reply(&c,&out,&resp)&&resp.x==2*n);}
 hil_encode(&f,b);b[9]^=1;for(int j=0;j<HIL_SIZE;j++)CHECK(!hil_feed(&p,b[j],&out));CHECK(p.invalid>=1);
 hil_encode(&f,b);CHECK(!hil_feed(&p,0x33,&out));int hit=0;for(int j=0;j<HIL_SIZE;j++)hit+=hil_feed(&p,b[j],&out);CHECK(hit==1);
 f.type=HIL_PI;f.seq=65535;f.x=5000;f.y=1000;f.z=12000;CHECK(hil_reply(&c,&f,&resp)&&resp.x>=0&&resp.x<=1000000);
 float integ=c.integral;int32_t duty=resp.x;CHECK(hil_reply(&c,&f,&resp)&&resp.x==duty&&c.integral==integ);
 f.seq=0;CHECK(hil_reply(&c,&f,&resp));f.seq=65534;CHECK(!hil_reply(&c,&f,&resp));f.seq=1;f.z=25000;CHECK(!hil_reply(&c,&f,&resp));f.type=HIL_RESET;CHECK(hil_reply(&c,&f,&resp)&&!c.have_last&&c.integral==0);
 for(int k=0;k<2000;k++){f.type=HIL_PI;f.seq=(uint16_t)k;f.x=(k&1)?12000:0;f.y=0;f.z=24000;CHECK(hil_reply(&c,&f,&resp)&&resp.x>=0&&resp.x<=1000000);}
 printf("PASS CRC, signed-endian, 1000 frames, corrupt-frame rejection/resync, echo, PI duplicate/wrap/stale/range/reset and 2000 saturation checks.\n");return 0;
}

