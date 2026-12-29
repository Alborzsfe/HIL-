import csv,sys,time,pathlib
out=pathlib.Path(sys.argv[1]); stop=pathlib.Path(sys.argv[2])
start=time.perf_counter(); cpu0=time.process_time(); last=0; x=1
with out.open("w",newline="") as f:
 w=csv.writer(f);w.writerow(["elapsed_s","cpu_s","average_core_fraction"]);f.flush()
 while time.perf_counter()-start < 900 and not stop.exists():
  t=time.perf_counter();until=t+0.07
  while time.perf_counter()<until:
   x=(1664525*x+1013904223)&0xffffffff
  remaining=.1-(time.perf_counter()-t)
  if remaining>0:time.sleep(remaining)
  elapsed=time.perf_counter()-start
  if elapsed-last>=1:
   cpu=time.process_time()-cpu0
   w.writerow([round(elapsed,4),round(cpu,4),round(cpu/elapsed,4)]);f.flush();last=elapsed
 elapsed=time.perf_counter()-start;cpu=time.process_time()-cpu0;w.writerow([elapsed,cpu,cpu/max(elapsed,.001)]);f.flush()