classdef HILUSBPI < matlab.System
% Software PI mirror or real serial controller. No claim of hard real-time.
% u=[Vout volts; iL amperes; Vref volts]; y=[applied duty; valid; RTT ms].
properties (Nontunable)
 Mode="mock"
 Port="COM5"
 Baud=115200
 Period=.010
 Timeout=.008
end
properties (Access=private)
 Link
 Seq=0
 Buffer
 LastDuty=0
 Integral=single(0)
end
methods (Access=protected)
 function setupImpl(obj)
    obj.Seq=0;obj.Buffer=uint8([]);obj.LastDuty=0;obj.Integral=single(0);
    if strcmpi(obj.Mode,"serial")
        assert(abs(obj.Period-.010)<1e-12,'Firmware adapter PI uses 10 ms control; update both sides together.');
        assert(obj.Timeout<obj.Period,'Timeout must be less than period.');
        assert(any(strcmpi(serialportlist("available"),obj.Port)),'COM port not available.');
        obj.Link=serialport(obj.Port,obj.Baud,"Timeout",obj.Timeout,"DataBits",8,"Parity","none","StopBits",1,"FlowControl","none");
        flush(obj.Link);pause(.1);
        [ok,~,obj.Buffer]=hil_transfer(obj.Link,3,0,[0 0 0],max(.02,obj.Timeout),obj.Buffer);
        assert(ok,'Controller RESET handshake failed.');
    else,assert(strcmpi(obj.Mode,"mock"),'Select mock or serial.');end
 end
 function y=stepImpl(obj,u)
    obj.Seq=mod(obj.Seq+1,65536);vals=round(double(u(:).')*1000);ok=false;rtt=NaN;
    if all(isfinite(vals))&&numel(vals)==3&&vals(1)>=-5000&&vals(1)<=40000&&vals(2)>=-30000&&vals(2)<=30000&&vals(3)>=0&&vals(3)<=24000
       if strcmpi(obj.Mode,"mock")
          [ok,f]=hil_frame('decode',hil_frame('encode',2,obj.Seq,vals));
          if ok
             ref=single(f.v(3))/single(1000);err=ref-single(f.v(1))/single(1000);
             candidate=min(single(1),max(single(-1),obj.Integral+single(.6)*single(obj.Period)*err));
             d=ref/single(24)+single(.02)*err+candidate;
             if (d>=0&&d<=1)||(d>1&&err<0)||(d<0&&err>0),obj.Integral=candidate;end
             d=min(single(1),max(single(0),ref/single(24)+single(.02)*err+obj.Integral));
             [ok,response]=hil_frame('decode',hil_frame('encode',130,obj.Seq,[double(round(d*single(1e6))) 0 0]));
          end
       else
          [ok,response,obj.Buffer,rtt]=hil_transfer(obj.Link,2,obj.Seq,vals,obj.Timeout,obj.Buffer);
       end
       if ok&&response.v(1)>=0&&response.v(1)<=1000000,obj.LastDuty=response.v(1)/1e6;else,ok=false;end
    end
    y=[obj.LastDuty;double(ok);rtt];
 end
 function resetImpl(obj),obj.Seq=0;obj.LastDuty=0;obj.Integral=single(0);obj.Buffer=uint8([]);end
 function releaseImpl(obj),obj.Link=[];end
 function s=getSampleTimeImpl(obj),s=createSampleTime(obj,'Type','Discrete','SampleTime',obj.Period);end
 function sz=getOutputSizeImpl(~),sz=[3 1];end
 function dt=getOutputDataTypeImpl(~),dt='double';end
 function c=isOutputComplexImpl(~),c=false;end
 function f=isOutputFixedSizeImpl(~),f=true;end
 function flag=isInputDirectFeedthroughImpl(~,~),flag=true;end
end
end

