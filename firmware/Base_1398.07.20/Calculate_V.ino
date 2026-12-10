void ReadVoltageSensor(){
  //float vdc,vac,f;
  //vdc=ReadVoltageDC();
  //vac=ReadVoltageAC();
  //f=myRAvFreq.getAverage();
  
  ReadVoltages();
  // BLE output
  print("V:","Vdc\tVac\tf\n",false);
  print(String(myRAdc.getElement(0),2),String(myRAdc.getElement(0),5),false);
  print(";","\t",false);
  print(String(myRAac.getElement(0),2),String(myRAac.getElement(0),10),false);
  print(";","\t",false);
  print(String(myRAvFreq.getElement(0)),String(myRAvFreq.getElement(0)),true);

  
}

float arrayV[250];
unsigned long arrayT[250];

void CalibrateV(){
  unsigned int accu_V=0;
  float sum=0;
  unsigned long usum=0;


return;

  delay(2000);
  for (int j=0;j<250;j++){
    accu_V=readADC(CSdcPIN, DRDdcPIN, &setGaindc);
//    a=floor(accu_V);
//    b=(accu_V-a)*1000;
//    arrayV[j]=CalculateAnalog(a+b/1000.0, SelectedGaindc);///.0027509080;
    arrayV[j]=CalculateAnalog(accu_V, SelectedGaindc)/0.02469795;//39143;
    usum=usum+accu_V;
    delay(1);
  }

  sum=usum/250.0;
//  a=floor(sum);
//  b=(sum-a)*10000;
//  zero=a+b/10000.0;
  zero=floor(sum)-32767;//RoundI(sum,10000);
  Serial.print("zero= ");
  Serial.println(zero,6);
}

void ReadVoltages(){
  unsigned int accu_V=0;
  unsigned long usum=0;
  boolean st=false;
  int i=0, endi=0, num=0,k=0;
  byte cycle=0, cross=0;
  boolean bol, lastBol;
  float startV, sum=0;
  float maxV, minV, offset=0, offsets[5];
  byte loopcount=250;
  float vdc_0=0, vdc_1=0;
  unsigned int startT=0;

  for(int j=0;j<loopcount;j++){
      arrayV[j]=0;
      arrayT[j]=0;
  }

  for (int j=0;j<loopcount;j++){
    accu_V=readADC(CSdcPIN, DRDdcPIN, &setGaindc);
    //accu_V=AutoCalibration(accu_V, CSdcPIN, DRDdcPIN, &setGaindc, &SelectedGaindc, setFreqv);
    arrayV[j]=CalculateAnalog(accu_V, SelectedGaindc);///.02469795;
    arrayT[j]=accu_time;
    //sum=sum+arrayV[j];
    usum=usum+accu_V;
    delay(2);
  }
//  Serial.print("\n\n\n\n");
//for(int j=0;j<loopcount;j++){
//    Serial.print(arrayT[j]);
//    Serial.print("\t");
//    Serial.println(arrayV[j],5);
//}
//delay(10000);

//  Serial.print("USum= ");  
//  Serial.print(usum);  
//  Serial.print("\tZero= ");  
//  Serial.print(zero);  
sum=usum/(float)loopcount;//-zero;
//  Serial.print("\tAUsum= ");  
//  Serial.print(sum,4);
vdc_0=CalculateAnalog(sum, SelectedGaindc);///.02469795;//39143;
//  Serial.print("\tVoltage= ");
//  Serial.println(sum);
//myRAdc.addValue(vdc_0);
//myRAac.addValue(0);
//myRAvFreq.addValue(0);
//  delay(1000);
//  return;

//Serial.print("VDC= ");
//Serial.println(arrayV[0],5);
////Serial.print("\n\n\n\n");
//for(int j=0;j<loopcount;j++){
//    Serial.print(arrayT[j]);
//    Serial.print("\t");
//    Serial.println(arrayV[j],5);
//}
  
    // Normalize AC signal
    st=false;
    startV=arrayV[0];
    startT=arrayT[0];
    while(st==false){
      maxV=arrayV[0];
      minV=arrayV[0];
      sum=0;
      for(int j=0;j<loopcount;j++){
        if (maxV<arrayV[j]) maxV=arrayV[j];
        if (minV>arrayV[j]) minV=arrayV[j];
        sum=sum + arrayV[j];
      }
      offset=(abs(minV)-abs(maxV))/2.0;
      offsets[k]=offset;
      k=k+1;

      if (abs(offset)<=0.0001){
        vdc_1=((float)startV-((float)sum/(float)loopcount)); //(float)startV-(float)arrayV[0];
        st=true;
      }
      else {
        // add offset to all arrayV elements
        for(int j=0;j<loopcount;j++){
          arrayV[j] += offset;
        }
      }
    }
//Serial.print("\n\nstartV= ");
//Serial.println(startV,5);
//Serial.print("\n\n\n\n");
//for(int j=0;j<loopcount;j++){
//    Serial.print(arrayT[j]);
//    Serial.print("\t");
//    Serial.println(arrayV[j],5);
//}
//Serial.print("VDC_1= ");
//Serial.println(vdc_1,5);


    //startV=arrayV[0];
    st=false;
    cross=0;
    i=-1;
    while(st==false){
      i+=1;
          
      bol=arrayV[i]>startV;
//Serial.print(sgnV(arrayV[i]));
//Serial.print("\t");
//Serial.print(sgnV(arrayV[i+1]));
//Serial.print("\t\t");
      if(sgnV(arrayV[i]) != sgnV(arrayV[i+1])){
        cross+=1;
//        endi=i;
//        if (arrayT[i]-startT>1000000) st=true;
//        else cross+=1;
          //SaveCrossing(i-1,i);        //SaveCrossing(arrayV(i-1), arrayV(i)) to Save time&Voltage around of change sign point
        }
//      if(bol != lastBol){
//        lastBol=bol;
//        cycle+=1;
//        
//      }
      if ( i>=loopcount-2){
        st=true; // end of post prossesing arrayV
      }
//Serial.print(cycle);
//Serial.print("\t");
//Serial.print(i);
//Serial.print("\t");
//Serial.println(cross);
      //print("",0,".",0,false);
    }
      
    // AC signal is normalized and ready to calculate RMS
    sum=0;
    num=loopcount;
    for(int j=0;j<loopcount;j++){
      sum =sum + (arrayV[j]*arrayV[j]);
      //num+=1;
    }


    if (cross<=40) {
      // DC Signal
      myRAdc.addValue(vdc_0/0.02469795);
      myRAac.addValue(0);
      myRAvFreq.addValue(0);  
    }
    else{
      myRAdc.addValue(vdc_0/0.02469795);
      myRAac.addValue(sqrt(sum/0.02469795/(float)num));
      myRAvFreq.addValue(cross/2/((arrayT[249]-arrayT[0])/1000000.0));  

//      for(int j=0;j<loopcount;j++){
//        Serial.print(arrayT[j]);
//        Serial.print("\t");
//        Serial.println(arrayV[j],5);
//      }
    }
    
  //delay(5000);
}

void SaveCrossing(byte beforeCrossindex, byte afterCrossindex){
  crs_time[crs_indx]=arrayT[beforeCrossindex];
  crs_V[crs_indx]=arrayV[beforeCrossindex];

  crs_indx=crs_indx+1;
  crs_time[crs_indx]=arrayT[afterCrossindex];
  crs_V[crs_indx]=arrayV[afterCrossindex];

  if (crs_indx<2) crs_indx=2;
  else crs_indx=0;
}
