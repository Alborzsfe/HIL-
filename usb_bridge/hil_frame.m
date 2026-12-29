function varargout=hil_frame(action,varargin)
% Fixed 20 byte framing, CRC-16/CCITT-FALSE; little-endian fields.
switch action
case 'encode'
    type=varargin{1};seq=varargin{2};v=varargin{3};
    assert(numel(v)==3 && all(isfinite(double(v))) && all(double(v)>=double(intmin('int32'))) && all(double(v)<=double(intmax('int32'))));
    b=uint8([165 90 type 1 0 0 zeros(1,14)]);
    b(5:6)=pack(uint32(seq),2);
    for k=1:3, b(7+4*(k-1):10+4*(k-1))=pack(typecast(int32(v(k)),'uint32'),4); end
    b(19:20)=pack(uint32(crc(b(1:18))),2);varargout={b};
case 'decode'
    b=uint8(varargin{1}(:).');ok=numel(b)==20;
    if ok, ok=isequal(b(1:2),uint8([165 90])) && b(4)==1 && uint16(unpack(b(19:20)))==crc(b(1:18));end
    f=struct('type',0,'seq',0,'v',[0 0 0]);
    if ok
       f.type=double(b(3));f.seq=double(unpack(b(5:6)));
       for k=1:3,f.v(k)=double(typecast(unpack(b(7+4*(k-1):10+4*(k-1))),'int32'));end
    end
    varargout={ok,f};
case 'crc',varargout={crc(uint8(varargin{1}))};
otherwise,error('Unknown action');
end
end
function b=pack(x,n)
b=zeros(1,n,'uint8');for i=1:n,b(i)=uint8(bitand(bitshift(x,-8*(i-1)),uint32(255)));end
end
function x=unpack(b)
x=uint32(0);for i=1:numel(b),x=bitor(x,bitshift(uint32(b(i)),8*(i-1)));end
end
function c=crc(b)
c=uint16(65535);for z=reshape(b,1,[]),c=bitxor(c,bitshift(uint16(z),8));for i=1:8
    if bitand(c,uint16(32768)),c=bitxor(bitshift(c,1),uint16(4129));else,c=bitshift(c,1);end
end,end
end

