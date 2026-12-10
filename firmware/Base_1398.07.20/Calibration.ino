unsigned int AutoCalibration(unsigned int idata, int CS, int DRDY, byte *Gain, byte *selGain, byte FreqData){
  unsigned int data=idata;
  byte gain=*Gain;

  while(data>=65200){
    if (*selGain==1) {*Gain=20;}
    *Gain=*Gain-1;
    gain=*Gain;
    data=calibrate("Decrease", CS, DRDY, gain, selGain, FreqData);
  }
  if( (*selGain==1 && ((data<=49100 && data>=32767)||(data<=32767 && data>=16435))) || (*selGain==2 && ((data<=34770 && data>=32767)||(data<=32767 && data>=30765))) || (*selGain==32 && ((data<=40700 && data>=32767)||(data<=32767 && data>=24835))) ){
    switch (*selGain){
      case 1:
        *Gain=17;
        break;
      case 2:
        *Gain=18;
        break;
      case 32:
        *Gain=19;
        break;
    }
    gain=*Gain;
    data=calibrate("Increase", CS, DRDY, gain, selGain, FreqData);
  }

  return data;
}

unsigned int calibrate(String from, int CS, int DRDY, byte Gain, byte *selGain, byte FreqData) {
  unsigned int calibrateData=0;
  int timeout=0;

  print("","Calibration Started: ",false);
  print("",String(from),true);
  
  //SPI.beginTransaction(SPISettings(3000000, MSBFIRST, SPI_MODE3));
  digitalWrite(CS, LOW);
  print("","  SPI Begin",true);
  SPI.transfer(Gain); //Activate Setup Register
  SPI.transfer(FreqData); //Set frequency
  print("","  Wait for DRDY pin to LOW",false);
  while(digitalRead(DRDY)==HIGH) {
    delay(1);
    print("","*",false);
    timeout+=1;
    if (timeout>100) {
      timeout=0;
      //return 0;
    }
  }
  print("","\n  Read Calibrated Data",true);
  dataReg=Gain+40;
  SPI.transfer(dataReg);
  calibrateData=SPI.transfer16(0x00);
  
  digitalWrite(CS, HIGH);
  //SPI.endTransaction();
  print("","  Calibrated data: ",false);
  print("",String(calibrateData),true);

  switch (Gain) {
    case 16:
      *selGain=1;
      break;
    case 17:
      *selGain=2;
      break;
    case 18:
      *selGain=32;
      break;
    case 19:
      *selGain=128;
      break;
  }
  print("","  Gain: ",false);
  print("",String(*selGain),true);
  print("","End of Calibration.\n\n",true);

  return calibrateData;
}
