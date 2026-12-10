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
	Dim lilocation As Location
	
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
	Private btnConnectedVoltage As RadioButton
	Private btnVoltage1 As RadioButton
	Private btnVoltage2 As RadioButton
	Private btnCurrent As RadioButton
	Private btnVoltageOff As RadioButton
	Private pnl As Panel
	Private CLV1 As CustomListView
	Private lblVDT As Label
	Private lblVDC As Label
	Private lblVAC As Label
	Private lblVFrequency As Label
	Private lblIDT As Label
	Private lblICurrent As Label
	Private lblIFrequency As Label
	Private pnlVoltage As Panel
	Private lblMeasureCurrent As Label
	Private lblMeasureIFrequency As Label
	Private lblMeasureAC As Label
	Private lblMeasureDC As Label
	Private lblMeasureVFrequency As Label
	Private txtMeasureCurrent As ACEditText
	Private txtMeasureIFrequency As ACEditText
	Private txtMeasureDC As ACEditText
	Private txtMeasureAC As ACEditText
	Private txtMeasureVFrequency As ACEditText
	Private Editable As Boolean=False
	Private CurrentPanel As String=""
	
	Dim Desc As String
	
	Private btnInsert As Button
	
End Sub

Sub Activity_Create(FirstTime As Boolean)
	'Do not forget to load the layout file created with the visual designer. For example:
	Activity.LoadLayout("laySM_LineInsulation")
	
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
	
	PublicFunctions.SetCBDrawable2FromAssets(btnConnectedVoltage, "liConnVolt1.png", "liConnVolt2.png", 48)
	PublicFunctions.SetCBDrawable2FromAssets(btnVoltage1, "liVolt11.png", "liVolt12.png", 48)
	PublicFunctions.SetCBDrawable2FromAssets(btnVoltage2, "liVolt21.png", "liVolt22.png", 48)
	PublicFunctions.SetCBDrawable2FromAssets(btnCurrent, "liCurr1.png", "liCurr2.png", 48)
	PublicFunctions.SetCBDrawable2FromAssets(btnVoltageOff, "livoltoff1.png", "livoltoff2.png", 48)
	
	pnlToolbar_LongClick
	
	Dim loc As btnLocation=PublicFunctions.GetInsertLocation
	btnInsert.Top=loc.Top+btnInsert.Height
	btnInsert.Left=loc.Left
	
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
		Else If Starter.activePanel="current" Then
			LoadCurrentPanel(True, Desc)
		End If
	Else
		btnConnectedVoltage.Checked = True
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
	Sub LoadCurrentPanel(Checked As Boolean, historyDsc As String)
		Dim historyDescription As String=historyDsc
		If Checked Then
			Starter.activePanel="current"
			If Starter.SERcurrent=False Then
				actTips.VideoName="V2C.mp4"
				actTips.CallerActivity=Me
				StartActivity(actTips)
			End If
			
			If Editable=True Then
				historyDescription= historyDescription & "_m"
			End If
			
			If pnl.NumberOfViews>1 Then pnl.RemoveViewAt(1)
			pnl.LoadLayout("laySMg_Current")
			lblMeasureCurrent.Visible=Not(Editable)
			lblMeasureIFrequency.Visible=Not(Editable)
			txtMeasureCurrent.Visible=Editable
			txtMeasureIFrequency.Visible=Editable
			LoadHistory("C", historyDescription)
					
			lblMeasureCurrent.Background=bgFocus
			lblMeasureIFrequency.Background=bgFocus
			txtMeasureCurrent.Background=bgFocus
			txtMeasureIFrequency.Background=bgFocus
			
			txtMeasureCurrent.Text=0
			txtMeasureIFrequency.Text=0
		End If
	End Sub
			
	Sub btnConnectedVoltage_CheckedChange(Checked As Boolean)
		Desc="liConnVolt"
		LoadVoltagePanel(Checked, Desc)
		CurrentPanel="ConnectedVoltage"
	End Sub
	Sub btnVoltage1_CheckedChange(Checked As Boolean)
		Desc="liVolt1"
		LoadVoltagePanel(Checked, Desc)
		CurrentPanel="Voltage1"
	End Sub
	Sub btnVoltage2_CheckedChange(Checked As Boolean)
		Desc="liVolt2"
		LoadVoltagePanel(Checked, Desc)
		CurrentPanel="Voltage2"
	End Sub
	Sub btnCurrent_CheckedChange(Checked As Boolean)
		Desc="liCurr"
		LoadCurrentPanel(Checked, Desc)
		CurrentPanel="Current"
	End Sub
	Sub btnVoltageOff_CheckedChange(Checked As Boolean)
		Desc="liVoltOff"
		LoadVoltagePanel(Checked, Desc)
		CurrentPanel="VoltageOff"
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
			Case "C" 'CURRENT
				Dim cr As Cursor = Starter.sql.ExecQuery(Query & "6")
				Dim Current As String=0
				For i = 0 To cr.RowCount - 1 Step 2
					For j =i To i+1
						cr.Position = j
								
						Select cr.GetString("Title").SubString2(0,1)
							Case "C" 'Current
								Current= cr.GetString("Value")
							Case "F" 'Current Frequency
								Freq= cr.GetString("Value")
						End Select
					Next
					dt=cr.GetString("DateTime")
					CLV1.Add(CreateCurrentItem(CLV1.AsView.Width, dt, Current, Freq), "")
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
	Sub CreateCurrentItem(Width As Int, dt As String, I As String, Freq As String) As Panel
		Dim p As B4XView = xui.CreatePanel("")
		Dim height As Int = 100dip
		'If GetDeviceLayoutValues.ApproximateScreenSize < 4.5 Then height = 240dip
		p.SetLayoutAnimated(0, 0, 0, Width, height)
		p.LoadLayout("historyCard_I")
				
		lblIDT.Text = dt
		lblICurrent.Text = $"${I} آمپر"$
		lblIFrequency.Text = $"${Freq} هرتز"$
		Return p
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
	
	If btnCurrent.Checked Then
		If lblMeasureCurrent.Visible Then
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 4, Desc, lblMeasureCurrent.Text, lilocation)
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 5, Desc, lblMeasureIFrequency.Text, lilocation)
		Else
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 4, Desc, txtMeasureCurrent.Text, lilocation)
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 5, Desc, txtMeasureIFrequency.Text, lilocation)
		End If
	Else
		If lblMeasureAC.Visible Then
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 1, Desc, lblMeasureAC.Text, lilocation)
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 2, Desc, lblMeasureDC.Text, lilocation)
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 3, Desc, lblMeasureVFrequency.Text, lilocation)
		Else
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 1, Desc, txtMeasureAC.Text, lilocation)
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 2, Desc, txtMeasureDC.Text, lilocation)
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 3, Desc, txtMeasureVFrequency.Text, lilocation)
		End If
	End If
	
	If Editable=False Then
		Editable=True
		Select Case CurrentPanel
			Case "Current"
				LoadVoltagePanel(True, Desc)
			Case Else '"ConnectedVoltage","Voltage1","Voltage2","VoltageOff"
				LoadCurrentPanel(True, Desc)
		End Select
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
		If btnConnectedVoltage.Checked Then
			btnVoltage1.Checked=True
		Else If btnVoltage1.Checked Then
			btnVoltage2.Checked=True
		Else If btnVoltage2.Checked Then
			btnCurrent.Checked=True
		Else If btnCurrent.Checked Then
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
					
		btnConnectedVoltage.Enabled= Automate=False
		btnVoltage1.Enabled= Automate=False
		btnVoltage2.Enabled= Automate=False
		btnCurrent.Enabled= Automate=False
		btnVoltageOff.Enabled= Automate=False
	End Sub
#End Region

Sub tRefresh_Tick
	If Starter.activePanel="voltage" Then
		lblMeasureDC.Text=Starter.Vdc
		lblMeasureAC.Text=Starter.Vac
		lblMeasureVFrequency.Text=Starter.F
'		txtMeasureDC.Text=Starter.Vdc
'		txtMeasureAC.Text=Starter.Vac
'		txtMeasureVFrequency.Text=Starter.F
	End If
	If Starter.activePanel="current" Then
		lblMeasureIFrequency.Text=Starter.F
		lblMeasureCurrent.Text=Starter.I
'		txtMeasureIFrequency.Text=Starter.F
'		txtMeasureCurrent.Text=Starter.I
	End If
End Sub