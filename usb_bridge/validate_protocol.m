function validate_protocol()
assert(hil_frame('crc',uint8('123456789'))==uint16(hex2dec('29B1')));
f=hil_frame('encode',1,42,[10 -1234 double(intmin('int32'))]);[ok,d]=hil_frame('decode',f);assert(ok&&d.seq==42&&isequal(d.v,[10 -1234 double(intmin('int32'))]));
fprintf('GOLDEN_HEX=%s\n',sprintf('%02X',f));
for k=1:1000
    f=hil_frame('encode',1,k,[k 0 0]);[ok,d]=hil_frame('decode',f);assert(ok&&d.seq==k&&d.v(1)==k);
    reply=hil_frame('encode',129,d.seq,[2*d.v(1) d.v(2:3)]);[ok,d]=hil_frame('decode',reply);assert(ok&&d.v(1)==2*k);
end
f=hil_frame('encode',1,1,[10 0 0]);f_bad=f;f_bad(7)=bitxor(f_bad(7),uint8(1));[ok,~,buf,n]=hil_receive_frame(uint8([]),[uint8([9 8]) f_bad f(1:5)]);assert(~ok&&n==1);[ok,d,buf]=hil_receive_frame(buf,f(6:end));assert(ok&&isempty(buf)&&d.v(1)==10);
[ok,d,buf]=hil_receive_frame(uint8([]),[f f]);assert(ok&&d.seq==1&&numel(buf)==20);[ok,~,buf]=hil_receive_frame(buf,uint8([]));assert(ok&&isempty(buf));
fprintf('PASS MATLAB: CRC, signed framing, 1000 encoded request-response pairs, corrupt-frame recovery, fragmented and concatenated stream. MOCK ONLY.\n');
end

