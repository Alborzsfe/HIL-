#include "hil_protocol.h"
#include <stdio.h>
#include <math.h>
#include <stdlib.h>
int main(void) {
 FILE *plant=fopen("buck_simulink_trace.csv","r"),*ctl=fopen("buck_simulink_control.csv","r"),*out=fopen("buck_c_replay.csv","w");
 if(!plant||!ctl||!out)return 2;
 char line[512];fgets(line,sizeof line,plant);fgets(line,sizeof line,ctl);
 fprintf(out,"Time_s,ExpectedDuty_ppm,CDuty_ppm,AbsDifference_ppm\n");
 HilController c;hil_controller_init(&c,.010f);
 double t=0,i=0,v=0,tc,d,valid;int cnt=0,maxdiff=0,bad=0;
 int have=fscanf(plant,"%lf,%lf,%lf",&t,&i,&v)==3;
 while(fscanf(ctl,"%lf,%lf,%lf",&tc,&d,&valid)==3){
  while(have && t<tc-1e-8)have=fscanf(plant,"%lf,%lf,%lf",&t,&i,&v)==3;
  if(!have||fabs(t-tc)>1e-8||valid!=1)return 3;
  double ref=fmin(12.0,60.0*tc);
  HilFrame req={0},rsp={0};req.type=HIL_PI;req.seq=(uint16_t)(cnt+1);req.x=(int32_t)round(v*1000);req.y=(int32_t)round(i*1000);req.z=(int32_t)round(ref*1000);
  uint8_t bytes[HIL_SIZE];HilFrame decoded={0};hil_encode(&req,bytes);
  if(!hil_decode(bytes,&decoded)||!hil_reply(&c,&decoded,&rsp))return 4;
  int exp=(int)round(d*1000000),diff=abs(exp-rsp.x);
  if(diff>maxdiff)maxdiff=diff;if(diff>1)bad++;
  fprintf(out,"%.6f,%d,%d,%d\n",tc,exp,rsp.x,diff);cnt++;
 }
 fclose(plant);fclose(ctl);fclose(out);
 printf("C replay of actual Simulink trace: samples=%d, max_abs_duty_difference_ppm=%d, greater_than_1_ppm=%d\n",cnt,maxdiff,bad);
 return cnt==201&&bad==0?0:1;
}

