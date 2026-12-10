#include <SPI.h>
#include "RunningAverage.h"

const int CSiPIN = 49; //36
const int DRDiPIN = 48; //26
const int CSdcPIN = 34;//34
const int DRDdcPIN = 32;//32
const int CSacPIN = 49;//49
const int DRDacPIN = 48;//48
const int PortCpin = 45;
const int PortCcom = 43;
const int PortVpin = 37;
const int PortVcom = 35;


byte setFreqv = 179;
byte setFreqi = 96;
byte dataReg=60;
byte setGaini = 17; 
byte SelectedGaini=1;
byte setGaindc = 17; 
byte SelectedGaindc=1;
byte setGainac = 17; 
byte SelectedGainac=1;

boolean PortCSel=0;
boolean PortVSel=0;

RunningAverage myRAi(1);
RunningAverage myRAdc(1);
RunningAverage myRAac(1);
RunningAverage myRAvFreq(1);
RunningAverage myRAvcc(3);

float zero=0;
float five;
long vRef=5000;

int8_t lstSignI=0;
unsigned long accu_time;

unsigned long crs_time[4];
float crs_V[4];
int8_t crs_indx=0;

boolean debugMode=false;
boolean noPrint=false;

void setup() {

  // put your setup code here, to run once:
  pinMode(CSiPIN, OUTPUT);
  pinMode(DRDiPIN, INPUT);
  digitalWrite(CSiPIN, HIGH);
  pinMode(CSdcPIN, OUTPUT);
  pinMode(DRDdcPIN, INPUT);
  digitalWrite(CSdcPIN, HIGH);
  pinMode(CSacPIN, OUTPUT);
  pinMode(DRDacPIN, INPUT);
  digitalWrite(CSacPIN, HIGH);
  
  pinMode(PortCcom, OUTPUT);
  pinMode(PortCpin, INPUT_PULLUP);
  pinMode(PortVcom, OUTPUT);
  pinMode(PortVpin, INPUT_PULLUP);

  digitalWrite(PortCcom, LOW);
  digitalWrite(PortVcom, LOW);
  
  Serial.begin(9600);
  SPI.begin();


  setGaini=setGaini-1;
  //while (five=20480 || five ==0 || five==65535){
    five=calibrate("Setup I", CSiPIN, DRDiPIN, setGaini, &SelectedGaini, setFreqi);
    //delay(1000);
  //}
  setGaindc=setGaindc-1;
//  zero=calibrate("Setup Vdc", CSdcPIN, DRDdcPIN, setGaindc, &SelectedGaindc, setFreqv);
//  Serial.println(zero);
//  delay(5000);
//  setFreqv=240;
//  five=calibrate("Setup Vdc", CSdcPIN, DRDdcPIN, setGaindc, &SelectedGaindc, setFreqv);
//  Serial.println(five);
  setFreqv=120;
  zero=calibrate("Setup Vdc", CSdcPIN, DRDdcPIN, setGaindc, &SelectedGaindc, setFreqv);
  zero=zero-32767;
//  setGainac=setGainac-1;
//  calibrate("Setup Vac", CSacPIN, DRDacPIN, setGainac, &SelectedGainac);
  
}

void loop() { 
  
  // put your main code here, to run repeatedly:
  int PCpin = digitalRead(PortCpin);
  int PVpin = digitalRead(PortVpin);

  //print("",String(readVcc()),true);

  if (PCpin==LOW && PortCSel==0){
    print("Ic","Ic",true);
    PortCSel=1;
    myRAi.clear();
    //print("",String(ReadCurrentSensor(true),5),true);
    CalibrateI();
  }
  else if (PCpin==HIGH && PortCSel==1){
    print("Id","Id",true);
    PortCSel=0;
  }

  if (PVpin==LOW && PortVSel==0){
    print("Vc","Vc",true);
    PortVSel=1;
    myRAdc.clear();
    myRAac.clear();
    CalibrateV();
  }
  else if (PVpin==HIGH && PortVSel==1){
    print("Vd","Vd",true);
    PortVSel=0;
  }
  
  if (PCpin==LOW) {ReadCurrentSensor(false);}
  else if (PVpin==LOW) {ReadVoltageSensor();}
  else {StandBy(0,0);}

  delay(2000);
}
