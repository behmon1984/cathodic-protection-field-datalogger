float CalcVoltageFrequency() {
  unsigned long t1,t2;
  t1=crs_time[1]-(crs_time[1]-crs_time[0])/(crs_V[1]-crs_V[0])*crs_V[1];
  t2=crs_time[3]-(crs_time[3]-crs_time[2])/(crs_V[3]-crs_V[2])*crs_V[3];

  if(t2-t1==0) return 0;
  return (float)500000/(t2-t1);
}
