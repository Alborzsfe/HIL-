function [ok,f,buffer,rtt]=hil_transfer(link,kind,seq,values,timeout,buffer)
% One paced request/response; no claim of real-time. Return f only if matched.
f=[];ok=false;rtt=NaN;tm=tic;write(link,hil_frame('encode',kind,seq,values),"uint8");
while toc(tm)<timeout
 n=link.NumBytesAvailable;if n,bytes=read(link,n,"uint8");else,bytes=uint8([]);end
 [found,g,buffer]=hil_receive_frame(buffer,bytes);
 if found
    if g.seq==seq&&g.type==kind+128,ok=true;f=g;rtt=toc(tm)*1e3;return;end
 else,pause(.0001);end
end
end

