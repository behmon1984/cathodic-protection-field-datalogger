static inline int8_t sgnI(unsigned int val, byte GainI) {
  return val<1515821*GainI;
  
//  if (val < 0) return -1;
//  if (val==0) return 0;
//  return 1;
}

static inline int8_t sgnV(float val) {
  if (val < 0) return -1;
  if (val==0) return 0;
  return 1;
}


void print(String strNormal, String strDebug, boolean ln){
//return;
  if (noPrint==true) return;
  
  if (debugMode){
    if (strDebug=="") return;
    Serial.print(strDebug);
    if (ln) Serial.print("\n");
  }
  else{
    if (strNormal=="") return;
    Serial.print(strNormal);
    if (ln) Serial.print("\n");
  }
}

float Round(unsigned int accu, word accuracy){
  word a,b;
  
  a=floor(accu);
  b=(accu-a)*accuracy;
  return a+b/(float)accuracy;
}
float RoundI(float accu, word accuracy){
  int a;
  int b;
  
  if (accu>0) {
    a=floor(accu);
    b=(accu-a)*accuracy;
    return a+b/(float)accuracy;
  }
  else{
    a=floor(accu);
    b=(accu-a)*accuracy;
    return a+b/(float)accuracy;
  }
}
