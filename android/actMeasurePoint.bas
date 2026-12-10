B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Activity
Version=8.5
@EndOfDesignText@
#Region  Activity Attributes 
	#FullScreen: False
	#IncludeTitle: False
	#Extends: android.support.v7.app.AppCompatActivity
#End Region

Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.
	Dim xui As XUI
	Dim MLID As Int
	'Dim MLType As Int
	Dim plocation As Location
	
	Private tim As Timer
	Dim CloseAtNoProbe As Boolean=False
End Sub

Sub Globals
	'These global variables will be redeclared each time the activity is created.
	'These variables can only be accessed from this module.
	Dim ABHelper As ACActionBar
	Private ActionBar As ACToolBarLight
	Dim Automate As Boolean=False
	
	Dim bgAutoNextON As ColorDrawable
	Dim bgAutoNextOFF As ColorDrawable
	Dim bgFocus As ColorDrawable
	Dim bgError As ColorDrawable
	
	Private pnlToolbar As Panel
	Private btnFirstVoltage As RadioButton
	Private btnSecondVoltage As RadioButton
	Private btnCasingVoltage As RadioButton
	Private btnOthersVoltage As RadioButton
	Private btnVoltageOff As RadioButton
	Private pnl As Panel
	Private CLV1 As CustomListView
	Private lblVDT As Label
	Private lblVDC As Label
	Private lblVAC As Label
	Private lblVFrequency As Label
	Private pnlVoltage As Panel
	Dim Desc As String
	
	Private lblMeasureAC As Label
	Private lblMeasureDC As Label
	Private lblMeasureVFrequency As Label
	Private txtMeasureDC As ACEditText
	Private txtMeasureAC As ACEditText
	Private txtMeasureVFrequency As ACEditText
	Private Editable As Boolean=False
	Private CurrentPanel as String=""
	
	Private btnInsert As Button
End Sub

Sub Activity_Create(FirstTime As Boolean)
	'Do not forget to load the layout file created with the visual designer. For example:
	Activity.LoadLayout("laySM_Point")
	
	ABHelper.Initialize
	ABHelper.ShowUpIndicator = True
	Dim xml As XmlLayoutBuilder
	Dim bd As BitmapDrawable
	bd = xml.GetDrawable("ic_cross")
	Activity.AddMenuItem3("انصراف", "Menu", bd.Bitmap, True)
	
	bgAutoNextON.Initialize2(Colors.RGB(184,134,11), 5, 3, Colors.Green)
	bgAutoNextOFF.Initialize2(Colors.RGB(184,134,11), 5, 3, Colors.Black)
	bgFocus.Initialize2(Colors.White, 5, 2, Colors.RGB(245,124,0))
	bgError.Initialize2(Colors.White, 5, 2, Colors.Red)
	
'	btnSecondVoltage.Visible=MLType=23 Or MLType=24
'	Dim Query As String=$"SELECT Types FROM Types WHERE TypeID=${MLType}"$
'	Dim cr As Cursor = Main.sql.ExecQuery(Query)
'	If cr.RowCount>0 Then
'		cr.Position = 0
'		Dim title As String=cr.GetString("Types")
'		ActionBar.SubTitle= title.SubString(title.IndexOf("-")+1)
'	End If
	PublicFunctions.SetCBDrawable2FromAssets(btnFirstVoltage, "V1tp1.png", "V1tp2.png", 48)
	PublicFunctions.SetCBDrawable2FromAssets(btnSecondVoltage, "V2tp1.png", "V2tp2.png", 48)
	PublicFunctions.SetCBDrawable2FromAssets(btnCasingVoltage, "VtpCs1.png", "VtpCs2.png", 48)
	PublicFunctions.SetCBDrawable2FromAssets(btnOthersVoltage, "VtpOP1.png", "VtpOP2.png", 48)
	PublicFunctions.SetCBDrawable2FromAssets(btnVoltageOff, "VtpOff1.png", "VtpOff2.png", 48)
	
	Dim loc As btnLocation=PublicFunctions.GetInsertLocation
	btnInsert.Top=loc.Top+btnInsert.Height
	btnInsert.Left=loc.Left
	
	pnlToolbar_LongClick
	
	CallSub(Starter, "StartReading")
	tim.Initialize("tRefresh", 300)
End Sub

Sub Activity_Resume
	tim.Enabled=True
	If CloseAtNoProbe Then
		CloseAtNoProbe=False
		Close
		Return
	End If
	
	If Starter.activePanel.Length>0 Then
		If Starter.activePanel="voltage" Then
			LoadVoltagePanel(True, Desc)
		End If
	Else
		btnFirstVoltage.Checked = True
	End If
End Sub

Sub Activity_Pause (UserClosed As Boolean)
End Sub

#Region ActionBar
	Sub Activity_KeyPress (KeyCode As Int) As Boolean
		If KeyCode = KeyCodes.KEYCODE_BACK Then
			Close
		End If
		Return True
	End Sub
			
	Sub Activity_ActionBarHomeClick
		Close
	End Sub
	Sub Menu_Click
		Select Sender
			Case "انصراف"
				Close
		End Select
	End Sub
		
	Sub Close
		tim.Enabled=False
		StartActivity(actUser)
		CallSub(Starter, "StopReading")
		Activity.Finish
	End Sub
#End Region

#Region History & Panels
	Sub LoadHistory(TitleCategury As Char, Dsc As String)
		Dim Query As String=$"SELECT Measures.DateTime, Measures.Value, MeasureTitles.Title FROM Measures INNER JOIN MeasureTitles ON MeasureTitles.MeasureTitleID = Measures.TitleID WHERE Measures.MLID = ${MLID} AND MeasureTitles.Category = '${TitleCategury}' AND Measures.Desc = '${Dsc}' ORDER BY Measures.DateTime DESC LIMIT "$
			
		CLV1.Clear
			
		Dim dt As String=""
		Dim Freq As String=0
		Select TitleCategury
			Case "V" 'VOLTAGE
				Dim cr As Cursor = Starter.sql.ExecQuery(Query & "9")
				Dim Vdc As String=0
				Dim Vac As String=0
				For i = 0 To cr.RowCount - 1 Step 3
					For j =i To i+2
						cr.Position = j
							
						Select cr.GetString("Title").SubString2(0,1)
							Case "D" 'DC
								Vdc= cr.GetString("Value")
							Case "A" 'AC
								Vac= cr.GetString("Value")
							Case "F" 'Voltage Frequency
								Freq= cr.GetString("Value")
						End Select
					Next
					dt=cr.GetString("DateTime")
					CLV1.Add(CreateVoltageItem(CLV1.AsView.Width, dt, Vdc,Vac,Freq), "")
				Next
		End Select
	End Sub
	Sub CreateVoltageItem(Width As Int, dt As String, Vdc As String, Vac As String, Freq As String) As Panel
		Dim p As B4XView = xui.CreatePanel("")
		Dim height As Int = 100dip
		'If GetDeviceLayoutValues.ApproximateScreenSize < 4.5 Then height = 240dip
		p.SetLayoutAnimated(0, 0, 0, Width, height)
		p.LoadLayout("historyCard_V")
				
		lblVDT.Text = dt
		lblVDC.Text = $"${Vdc} ولت"$
		lblVAC.Text = $"${Vac} ولت"$
		lblVFrequency.Text = $"${Freq} هرتز"$
		Return p
	End Sub
#End Region

#Region Load Measuring Panel & History
	Sub LoadVoltagePanel(Checked As Boolean, historyDsc As String)
		Dim historyDescription As String=historyDsc
		If Checked Then			
			Starter.activePanel="voltage"
			If Starter.SERvoltage=False Then
				actTips.VideoName="C2V.mp4"
				actTips.CallerActivity=Me
				StartActivity(actTips)
			End If
			
			If Editable=True Then
				historyDescription= historyDescription & "_m"
			End If
			
			If pnl.NumberOfViews>1 Then pnl.RemoveViewAt(1)
			pnl.LoadLayout("laySMg_Voltage")
			lblMeasureAC.Visible=Not(Editable)
			lblMeasureDC.Visible=Not(Editable)
			lblMeasureVFrequency.Visible=Not(Editable)
			txtMeasureAC.Visible=Editable
			txtMeasureDC.Visible=Editable
			txtMeasureVFrequency.Visible=Editable
			LoadHistory("V", historyDescription)
						
			lblMeasureAC.Background=bgFocus
			lblMeasureDC.Background=bgFocus
			lblMeasureVFrequency.Background=bgFocus
			txtMeasureAC.Background=bgFocus
			txtMeasureDC.Background=bgFocus
			txtMeasureVFrequency.Background=bgFocus
			
			txtMeasureAC.Text=0
			txtMeasureDC.Text=0
			txtMeasureVFrequency.Text=0
		End If
	End Sub
	
	Sub btnFirstVoltage_CheckedChange(Checked As Boolean)
		Desc="mPntVolt1"
		LoadVoltagePanel(Checked, Desc)
		CurrentPanel="FirstVoltage"
	End Sub
	Sub btnSecondVoltage_CheckedChange(Checked As Boolean)
		Desc="mPntVolt2"
		btnFirstVoltage_CheckedChange(True)
		CurrentPanel="SecondVoltage"
	End Sub
	Sub btnCasingVoltage_CheckedChange(Checked As Boolean)
		Desc="mPntVoltCasing"
		btnFirstVoltage_CheckedChange(True)
		CurrentPanel="CasingVoltage"
	End Sub
	Sub btnOthersVoltage_CheckedChange(Checked As Boolean)
		Desc="mPntVoltOthers"
		btnFirstVoltage_CheckedChange(True)
		CurrentPanel="OthersVoltage"
	End Sub
	Sub btnVoltageOff_CheckedChange(Checked As Boolean)
		Desc="mPntVoltOff"
		btnFirstVoltage_CheckedChange(True)
		CurrentPanel="VoltageOff"
	End Sub
#End Region
Sub btnInsert_Click
	If PublicFunctions.GPSEnable=False Then
		ToastMessageShow("دستگاه خود را روشن نمایید GPS لطفا ", False)
		Return
	End If
	If Starter.SERconnected=False Then
		ToastMessageShow("عدم ارتباط با بورد. لطفا از روشن بودن بورد اطمینان حاصل نمایید", True)
		'Return
	End If
	
	If lblMeasureAC.Visible Then
		PublicFunctions.InsertMeasure(Main.pDT, MLID, 1, Desc, lblMeasureAC.Text, plocation)
		PublicFunctions.InsertMeasure(Main.pDT, MLID, 2, Desc, lblMeasureDC.Text, plocation)
		PublicFunctions.InsertMeasure(Main.pDT, MLID, 3, Desc, lblMeasureVFrequency.Text, plocation)
	Else
		PublicFunctions.InsertMeasure(Main.pDT, MLID, 1, Desc, txtMeasureAC.Text, plocation)
		PublicFunctions.InsertMeasure(Main.pDT, MLID, 2, Desc, txtMeasureDC.Text, plocation)
		PublicFunctions.InsertMeasure(Main.pDT, MLID, 3, Desc, txtMeasureVFrequency.Text, plocation)
	End If
	
	If Editable=False Then
		Editable=True
		LoadVoltagePanel(True, Desc)
		ToastMessageShow("ثبت شد", False)
	Else
		Editable=False
		If Automate Then
			AutoNext
		Else
			LoadVoltagePanel(True, Desc)
			ToastMessageShow("ثبت شد", False)
		End If
	End If
End Sub
#Region Automatic Next
	Sub AutoNext
		'If btnSecondVoltage.Visible And btnFirstVoltage.Checked Then
		If btnFirstVoltage.Checked Then
			btnSecondVoltage.Checked=True
		Else If btnSecondVoltage.Checked Then
			btnCasingVoltage.Checked=True
		Else If btnCasingVoltage.Checked Then
			btnOthersVoltage.Checked=True
		Else If btnOthersVoltage.Checked Then
			btnVoltageOff.Checked=True
		Else If btnVoltageOff.Checked Then
			Close
			ToastMessageShow("ثبت شد", False)
		End If
	End Sub
	Sub pnlToolbar_LongClick
		Automate = Not(Automate)
		If Automate Then
			ToastMessageShow("حالت اتوماتیک فعال شد",False)
			pnlToolbar.Background=bgAutoNextON
		Else
			ToastMessageShow("حالت اتوماتیک غیرفعال شد",False)
			pnlToolbar.Background=bgAutoNextOFF
		End If
			
		btnFirstVoltage.Enabled= Automate=False
		btnSecondVoltage.Enabled= Automate=False
		btnCasingVoltage.Enabled= Automate=False
		btnOthersVoltage.Enabled= Automate=False
		btnVoltageOff.Enabled= Automate=False
	End Sub
#End Region

Sub tRefresh_Tick
	lblMeasureDC.Text=Starter.Vdc
	lblMeasureAC.Text=Starter.Vac
	lblMeasureVFrequency.Text=Starter.F
'	txtMeasureDC.Text=Starter.Vdc
'	txtMeasureAC.Text=Starter.Vac
'	txtMeasureVFrequency.Text=Starter.F
End Sub