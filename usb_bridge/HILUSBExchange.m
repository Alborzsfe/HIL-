classdef HILUSBExchange < matlab.System
% Simulink normal/interpreted-mode proof of transport. Default is MOCK.
% Sends [x,y,z] as an echo request. Outputs [doubled x, valid, RTT ms].
properties (Nontunable)
 Mode = "mock"
 Port = "COM5"
 Baud = 115200
 Period = 0.010
 Timeout = 0.008
end
properties (Access=private)
 Link
 Seq = 0
 Buffer
end
methods (Access=protected)
 function setupImpl(obj)
    obj.Seq=0;obj.Buffer=uint8([]);
    if strcmpi(obj.Mode,"serial")
        assert(obj.Timeout<obj.Period,'Timeout must be less than period.');
        assert(any(strcmpi(serialportlist("available"),obj.Port)),'COM port not available.');
        obj.Link=serialport(obj.Port,obj.Baud,"Timeout",obj.Timeout,"DataBits",8,"Parity","none","StopBits",1,"FlowControl","none");
        flush(obj.Link);
    else,assert(strcmpi(obj.Mode,"mock"),'Select mock or serial.');end
 end
 function y=stepImpl(obj,u)
    obj.Seq=mod(obj.Seq+1,65536);req=hil_frame('encode',1,obj.Seq,u);y=[NaN;0;NaN];
    if strcmpi(obj.Mode,"mock")
        [ok,f]=hil_frame('decode',req);assert(ok);reply=hil_frame('encode',129,f.seq,[2*f.v(1) f.v(2:3)]);[ok,g]=hil_frame('decode',reply);assert(ok);
        y=[g.v(1);1;NaN];return
    end
    tm=tic;write(obj.Link,req,"uint8");
    while toc(tm)<obj.Timeout
        n=obj.Link.NumBytesAvailable;if n,bytes=read(obj.Link,n,"uint8");else,bytes=uint8([]);end
        [ok,f,obj.Buffer]=hil_receive_frame(obj.Buffer,bytes);
        if ok
            if f.type==129&&f.seq==obj.Seq&&f.v(1)==2*double(u(1)),y=[f.v(1);1;toc(tm)*1000];return;end
        else,pause(0.0001);end
    end
 end
 function resetImpl(obj),obj.Seq=0;obj.Buffer=uint8([]);end
 function releaseImpl(obj),obj.Link=[];end
 function s=getSampleTimeImpl(obj),s=createSampleTime(obj,'Type','Discrete','SampleTime',obj.Period);end
 function sz=getOutputSizeImpl(~),sz=[3 1];end
 function dt=getOutputDataTypeImpl(~),dt='double';end
 function c=isOutputComplexImpl(~),c=false;end
 function f=isOutputFixedSizeImpl(~),f=true;end
 function flag=isInputDirectFeedthroughImpl(~,~),flag=true;end
end
end

