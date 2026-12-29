function [ok,f,buffer,invalid]=hil_receive_frame(buffer,bytes)
% Streaming parser; tolerate segmented/coalesced reads, noise and bad CRC.
buffer=[uint8(buffer(:).') uint8(bytes(:).')];ok=false;f=[];invalid=0;
while numel(buffer)>=2
    i=find(buffer(1:end-1)==165 & buffer(2:end)==90,1);
    if isempty(i),buffer=buffer(end)*(buffer(end)==165);if buffer==0,buffer=uint8([]);end;return;end
    buffer=buffer(i:end);
    if numel(buffer)<20,return;end
    [v,c]=hil_frame('decode',buffer(1:20));
    if v,ok=true;f=c;buffer=buffer(21:end);return;end
    invalid=invalid+1;buffer=buffer(2:end);
end
if numel(buffer)==1&&buffer~=165,buffer=uint8([]);end
end

