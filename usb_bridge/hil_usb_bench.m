function T=hil_usb_bench(port,baud,n,period_s,timeout_s)
% Real USB/COM round trip. Run only after firmware is uploaded on board.
% Example: hil_usb_bench("COM5",115200,1000,0.01,0.008)
arguments
 port (1,1) string
 baud (1,1) double=115200
 n (1,1) double {mustBeInteger,mustBePositive}=1000
 period_s (1,1) double {mustBePositive}=0.01
 timeout_s (1,1) double {mustBePositive}=0.008
end
assert(timeout_s<period_s,'Timeout must be shorter than request period.');
assert(n<=65535,'Use at most 65535 requests per batch.');
assert(any(strcmpi(serialportlist("available"),port)),'Requested COM port is not available.');
s=serialport(port,baud,"Timeout",timeout_s,"DataBits",8,"Parity","none","StopBits",1,"FlowControl","none");
flush(s);pause(0.1);buffer=uint8([]);start=tic;
seq=(1:n)';sent=NaN(n,1);rtt=NaN(n,1);valid=false(n,1);badCRC=zeros(n,1);unmatched=zeros(n,1);
for k=1:n
 target=(k-1)*period_s;while toc(start)<target,pause(0.0002);end
 sent(k)=toc(start);tm=tic;write(s,hil_frame('encode',1,k,[k 0 0]),"uint8");
 while toc(tm)<timeout_s
   nb=s.NumBytesAvailable;if nb>0,bytes=read(s,nb,"uint8");else,bytes=uint8([]);end
   [ok,f,buffer,bc]=hil_receive_frame(buffer,bytes);badCRC(k)=badCRC(k)+bc;
   if ok
      if f.seq==k && f.type==129 && f.v(1)==2*k
         rtt(k)=toc(tm)*1000;valid(k)=true;break;
      else,unmatched(k)=unmatched(k)+1;end
   else,pause(0.0001);end
 end
end
clear s
T=table(seq,sent,rtt,valid,badCRC,unmatched,'VariableNames',{'Seq','Sent_s','RTT_ms','Valid','CRCRejected','Unmatched'});
writetable(T,'usb_roundtrip.csv');fprintf('Valid %d / %d; timeouts/no valid response %d. RTT includes host/transport/MCU work; not one-way latency.\n',nnz(valid),n,nnz(~valid));
if any(valid),v=sort(rtt(valid));fprintf('Mean RTT %.3f ms; P99 %.3f ms; Max %.3f ms\n',mean(v),v(ceil(numel(v)*.99)),v(end));end
end

