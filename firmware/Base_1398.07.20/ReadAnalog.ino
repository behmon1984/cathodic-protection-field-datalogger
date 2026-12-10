unsigned int readADC(int CS, int DRDY, byte *Gain){
  unsigned int readedData;
  
  //SPI.beginTransaction(SPISettings(3000000, MSBFIRST, SPI_MODE3));
  digitalWrite(CS, LOW);
  
  //SPI.transfer(setCommReg);
  while(digitalRead(DRDY)==HIGH){
    print("",",",false);
  }
  accu_time=micros();
  dataReg=*Gain+40;
  SPI.transfer(dataReg);
  readedData=SPI.transfer16(0x00);
  digitalWrite(CS, HIGH);
  //SPI.endTransaction();
  
  //Serial.println(readedData);
  return readedData;
}

float CalculateAnalog(float val, byte SelectedGain){
  float vcc=4.934;
  //myRAvcc.addValue(readVcc()/1000.0-.04);
  //vcc=myRAvcc.getAverage();
  //return (((4.94)/SelectedGain/65535.0*val)-(2.47/SelectedGain));

  word uav;//=(word)floor(val);
//  Serial.print("\nVal=");
//  Serial.print(floor(val));
//  Serial.print("\tZero=");
//  Serial.print(zero,4);
//  Serial.print("\tVoltage=");
//  Serial.println(((floor(val)-32768.0)*vcc/65535.0)/(float)SelectedGain);
  return (((floor(val)-32767)*vcc/65535.0)/(float)SelectedGain);//-zero;
  
  uav=uav>>2;
  return ((uav-8191.5)*vcc/16383.0)/SelectedGain;
  
  uav=uav>>1;
  return ((uav-16383.5)*vcc/32767.0)/SelectedGain;
}

long readVcc() {
  long result;

  //not used on emonTx V3 - as Vcc is always 3.3V - eliminates bandgap error and need for calibration http://harizanov.com/2013/09/thoughts-on-avr-adc-accuracy/
  ADMUX = _BV(REFS0) | _BV(MUX4) | _BV(MUX3) | _BV(MUX2) | _BV(MUX1);
  ADCSRB &= ~_BV(MUX5);   // Without this the function always returns -1 on the ATmega2560 http://openenergymonitor.org/emon/node/2253#comment-11432
  
  delay(2);                                        // Wait for Vref to settle
  ADCSRA |= _BV(ADSC);                             // Convert
  while (bit_is_set(ADCSRA,ADSC));
  result = ADCL;
  result |= ADCH<<8;
  result = (1111925L / result);  //1100mV*1024 ADC steps http://openenergymonitor.org/emon/node/1186
  return result;
}
