B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Service
Version=8.3
@EndOfDesignText@
#Region  Service Attributes 
	#StartAtBoot: False
	#ExcludeFromLibrary: True
#End Region

Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.
	Dim sql As SQL
	
	Public manager As UsbManager
	Public usbserial As felUsbSerial
	Private bc As ByteConverter
	Private readAllow As Boolean=False
	
	Public activePanel As String=""
	Public SERconnected As Boolean=False
	Public SERvoltage As Boolean=True
	Public SERcurrent As Boolean=True
	
	Public Vdc = "0", Vac="0", F="0" As String
	Public I="0" As String
	Public raw As String
	
	Private gpsTimeShowMessage As Boolean=False
	Private gpsTimeSelected As Boolean=False
End Sub

Sub Service_Create
	'This is the program entry point.
	'This is a good place to load resources that are not specific to a single activity.
	If Main.gps1.IsInitialized=False Then
		Main.gps1.Initialize("gpseve")
	End If
	PublicFunctions.GPSEnable
	
	If File.Exists(File.DirInternal, "C2V.mp4")=False Then
		File.Copy(File.DirAssets, "C2V.mp4", File.DirInternal, "C2V.mp4")
	End If
	If File.Exists(File.DirInternal, "V2C.mp4")=False Then
		File.Copy(File.DirAssets, "V2C.mp4", File.DirInternal, "V2C.mp4")
	End If
	
	If File.Exists(File.DirInternal, "dlogger.db") = False Then
		File.Copy(File.DirAssets, "dlogger.db", File.DirInternal, "dlogger.db")
	End If
	sql.Initialize(File.DirInternal, "dlogger.db", False)
	
	manager.Initialize()
	
End Sub

Sub Service_Start (StartingIntent As Intent)
	' Waith for Board send activity

End Sub

Sub Service_TaskRemoved
	'This event will be raised when the user removes the app from the recent apps list.
End Sub

'Return true to allow the OS default exceptions handler to handle the uncaught exception.
Sub Application_Error (Error As Exception, StackTrace As String) As Boolean
	Return True
End Sub

Sub Service_Destroy

End Sub

Public Sub SerialInit
	Dim device As UsbDevice = manager.GetDevices(0) 'assuming that there is exactly one device
	usbserial.Initialize("serial", device, -1)
	usbserial.BaudRate = 9600
	usbserial.DataBits = usbserial.DATA_BITS_8
	usbserial.StartReading
	
	SERconnected=True
End Sub

Public Sub Disconnect
	usbserial.Close
	SERconnected=False
	Reset
End Sub
Public Sub Reset
	activePanel=""
	
	'SERvoltage=False
	Vdc="0"
	Vac="0"
	F="0"
	
	'SERcurrent=False
	I="0"
End Sub

Public Sub StartReading
	readAllow=True
End Sub
Public Sub StopReading
	readAllow=False
	Reset
End Sub

Private Sub serial_DataAvailable (Buffer() As Byte)
	If readAllow=False Then
		Return
	End If
	
	raw=bc.StringFromBytes(Buffer,"UTF8")
	ParseSER(raw)
End Sub

Private Sub ParseSER(readed As String)
	Dim su As StringFunctions
	su.Initialize

	If readed.Length<2 Then
		SERvoltage=False
		SERcurrent=False
		Return
	End If
	
	Select readed.SubString2(0,2)
		Case "Vc"
			SERvoltage=True
			SERcurrent=False
'			actTips.VideoName="C2V.mp4"
'			StartActivity(actTips)
		Case "Vd"
			SERvoltage=False
		Case "Ic"
			SERcurrent=True
			SERvoltage=False
'			actTips.VideoName="V2C.mp4"
'			StartActivity(actTips)
		Case "Id"
			SERcurrent=False
		Case "V:"
			SERvoltage=True
			SERcurrent=False
			Dim volt As List = su.Split(readed.Replace(CRLF,"").SubString(2),";")
			Vdc = volt.Get(0)
			Vac = volt.Get(1)
			F   = volt.Get(2)
		Case "C:"
			SERcurrent=True
			SERvoltage=False
			I   = su.Split(readed.SubString(2),";").Get(0)
			F   = 0
	End Select
End Sub

Public Sub ClearRaw
	raw=""
End Sub


Sub gpseve_LocationChanged(Location1 As Location)
	If Main.currLocation.IsInitialized Then
		Dim ReloadAllowed As Boolean= Location1.DistanceTo(Main.currLocation)>=1
		Main.currLocation = Location1
	Else
		Main.currLocation.Initialize2(Location1.Latitude,Location1.Longitude)
		ReloadAllowed=True
	End If
	If ReloadAllowed Then
		CallSub(actUser, "ReloadList")
		
		Try
			Dim gpsdate As String=CalendarUtil.PersianDate2(Main.currLocation)
			If gpsdate<>Main.pDT And gpsTimeShowMessage=False Then
				gpsTimeShowMessage=True
				Dim result As Int=Msgbox2("لطفا تاریخ صحیح را انتخاب نمایید","انتخاب تاریخ","",Main.pDT,gpsdate,Null)
				If gpsTimeSelected=False And result=DialogResponse.NEGATIVE Then
					gpsTimeSelected=True
				End If
			End If
			If gpsTimeSelected Then
				Main.pDT=gpsdate
			End If
		Catch
			ToastMessageShow("خطا در خواندن ساعت",True)
		End Try
	End If
End Sub