byte acDetectorI=0;
byte dcDetectorI=0;
boolean acDetected=0;

void CalibrateI(){
  unsigned int accu_I=0;
  float sum=0;
  float arrayI[50];
  zero=0;
  
  for (int j=0;j<50;j++){
    accu_I=readADC(CSiPIN, DRDiPIN, &setGaini);
    arrayI[j]=CalculateAnalog(Round(accu_I,1000), SelectedGaini);
    sum=sum+arrayI[j];
    delay(4);
  }

  sum=sum/50.0;
  zero=RoundI(sum,1000);
}

float ReadCurrentSensor(bool Calibrate) {
  unsigned int data=0;
  unsigned long sum=0;
  float av=0;
  float current=0;
  int8_t sgn=0;
  float aav[50];
  int loopCount=50;
  if (Calibrate) {
    loopCount=100;
    delay(500);
  }
  
  print("","Gain: ", false);
  print("",String(SelectedGaini),false);
  for(int ii=0; ii<loopCount; ii++){
      data=readADC(CSiPIN, DRDiPIN, &setGaini);
      //data=AutoCalibration(data, CSiPIN, DRDiPIN, &setGaini, &SelectedGaini, setFreqi);
      sum=sum+data;
      //aav[ii]=CalculateAnalog(data, SelectedGaini);
      
//      sgn=sgnI(av, SelectedGaini);
//      if (sgn!=lstSignI && acDetected==0){
//        // Sign of current signal is changed
//        lstSignI=sgn;
//        acDetectorI=acDetectorI+1;
//      }
//      if (acDetectorI>2){
//        // AC signal is detected
//        acDetected=1;
//      }
      delay(5); 
  }
  av=sum/(float)loopCount;
  //myRAi.addValue(av);
  //av=myRAi.getAverage();

  print("","\nAverage= ",false);
  print("",String(av),false);
  av=CalculateAnalog(av, SelectedGaini);
//  av=0;
//  for(int i=0; i<50;i++){
//    av=av+aav[i];
//  }
//  av=av/(float)loopCount;
  print("","\nVoltage= ",false);
  print("",String(av, 3),true);
  print("C:","Current= ",false);
  current=CalculateCurrent(av);
  myRAi.addValue(current);
  current=myRAi.getAverage();
  //if (Calibrate){
  //  OffsetI=current;
  //}
  print(String(current,2),String(current,2) + "\n",false);
  print(";0","Frequency = 0",true);

  return current;
}

double CalculateCurrent(float volt){
  
  float I= RoundI((volt-1.206)/0.04,100);
  if (I>50) {
    I=0;
  }
  return I*2.0;
}
