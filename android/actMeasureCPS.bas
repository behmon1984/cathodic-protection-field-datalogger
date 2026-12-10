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
	Dim MLType As Int
	Dim slocation As Location
	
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
	Dim bgNormal As ColorDrawable
	Dim bgFocus As ColorDrawable
	Dim bgError As ColorDrawable
	
	Private pnlDestructive As Panel
	Private pnlGeneral As Panel
	Private btnPointVoltage As RadioButton
	Private btnAnodeCurrent As RadioButton
	Private btnBFVoltage As RadioButton
	Private btnBFIOP As RadioButton
	Private btnBFTransVoltage As RadioButton
	Private btnBFTransCurrent As RadioButton
	Private chkPN As ToggleButton
	Private btnCounter As RadioButton
	Private pnl As Panel
	Private CLV1 As CustomListView
	Private lblVDT As Label
	Private lblVDC As Label
	Private lblVAC As Label
	Private lblVFrequency As Label
	Private pnlVoltage As Panel
	Private lblIDT As Label
	Private lblICurrent As Label
	Private lblIFrequency As Label
	Private lblMeasureAC As Label
	Private lblMeasureDC As Label
	Private lblMeasureVFrequency As Label
	Private lblMeasureIFrequency As Label
	Private lblMeasureCurrent As Label
	Private txtMeasureCurrent As ACEditText
	Private txtMeasureIFrequency As ACEditText
	Private txtMeasureDC As ACEditText
	Private txtMeasureAC As ACEditText
	Private txtMeasureVFrequency As ACEditText
	Private Editable As Boolean=False
	Private CurrentPanel As String=""
	Dim Desc As String
	
	Private txtCounterT1 As EditText
	Private txtCounterT2 As EditText
	Private txtCounterTt As EditText
	Private txtCounterT3 As EditText
	Private lblCntDT As Label
	Private lblCounterTt As Label
	Private lblCounterT1 As Label
	Private lblCounterT2 As Label
	Private lblCounterT3 As Label
	Private btnInsert As Button

End Sub

Sub Activity_Create(FirstTime As Boolean)
	'Do not forget to load the layout file created with the visual designer. For example:
	Activity.LoadLayout("laySM_CPS")
	
	ABHelper.Initialize
	ABHelper.ShowUpIndicator = True
	Dim xml As XmlLayoutBuilder
	Dim bd As BitmapDrawable
	bd = xml.GetDrawable("ic_cross")
	Activity.AddMenuItem3("انصراف", "Menu", bd.Bitmap, True)
	
	bgAutoNextON.Initialize2(Colors.RGB(184,134,11), 5, 3, Colors.Green)
	bgAutoNextOFF.Initialize2(Colors.RGB(184,134,11), 5, 3, Colors.Black)
	bgNormal.Initialize2(Colors.White, 5, 2, Colors.Gray)
	bgFocus.Initialize2(Colors.White, 5, 2, Colors.RGB(245,124,0))
	bgError.Initialize2(Colors.White, 5, 2, Colors.Red)
		
	pnlDestructive.Visible = MLType=11
	pnlGeneral.Visible = pnlDestructive.Visible=False
	If pnlDestructive.Visible Then
		ActionBar.SubTitle="ایستگاه فناشونده"
		
		PublicFunctions.SetCBDrawable2FromAssets(btnPointVoltage, "Vtp1.png", "Vtp2.png", 48)
		PublicFunctions.SetCBDrawable2FromAssets(btnAnodeCurrent, "CAnode1.png", "CAnode2.png", 48)
	Else
		ActionBar.SubTitle="ایستگاه حفاظت"
		
		PublicFunctions.SetCBDrawable2FromAssets(btnBFVoltage, "Vdp1.png", "Vdp2.png", 48)
		PublicFunctions.SetCBDrawable2FromAssets(btnBFIOP, "VTOff1.png", "VTOff2.png", 48)
		PublicFunctions.SetCBDrawable2FromAssets(btnBFTransVoltage, "VTOut1.png", "VTOut2.png", 48)
		PublicFunctions.SetCBDrawable2FromAssets(btnBFTransCurrent, "CTOut1.png", "CTOut2.png", 48)
		PublicFunctions.SetCBDrawable2FromAssets(chkPN, "PNbefore.png", "PNafter.png", 48)
		PublicFunctions.SetCBDrawable2FromAssets(btnCounter, "Counter1.png", "Counter2.png", 48)
	End If
	
	Dim loc As btnLocation=PublicFunctions.GetInsertLocation
	btnInsert.Top=loc.Top+btnInsert.Height
	btnInsert.Left=loc.Left
	
	pnlGeneral_LongClick

	CallSub(Starter, "StartReading")
	tim.Initialize("tRefresh", 100)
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
		If pnlDestructive.Visible Then
			btnPointVoltage.Checked = True
		Else
			btnBFVoltage.Checked = True
		End If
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
	Sub LoadCounterPanel(Checked As Boolean)
		If Checked Then
			If pnl.NumberOfViews>1 Then pnl.RemoveViewAt(1)
			pnl.LoadLayout("laySMg_Counter")
			LoadHistory("T", "Cnt")
			
			txtCounterT1.Background=bgFocus
			txtCounterT1.RequestFocus
		End If
	End Sub

	Sub btnPointVoltage_CheckedChange(Checked As Boolean)
		Desc="PntVolt"
		LoadVoltagePanel(Checked, Desc)
		CurrentPanel="PointVoltage"
	End Sub
	Sub btnAnodeCurrent_CheckedChange(Checked As Boolean)
		Desc="AndCurr"
		LoadCurrentPanel(Checked, Desc)
		CurrentPanel="AnodeCurrent"
	End Sub

	Sub btnBFVoltage_CheckedChange(Checked As Boolean)
		If chkPN.Checked Then
			Desc = "AF-DP"
			PublicFunctions.SetCBDrawable2FromAssets(btnBFVoltage, "Vdp1.png", "Vdp3.png", 48)
		Else
			Desc = "BF-DP"
			PublicFunctions.SetCBDrawable2FromAssets(btnBFVoltage, "Vdp1.png", "Vdp2.png", 48)
		End If
		LoadVoltagePanel(Checked, Desc)
		CurrentPanel="BFVoltage"
	End Sub
	Sub btnBFIOP_CheckedChange(Checked As Boolean)
		If chkPN.Checked Then
			Desc = "AF-OfT"
			PublicFunctions.SetCBDrawable2FromAssets(btnBFIOP, "VTOff1.png", "VTOff3.png", 48)
		Else
			Desc = "BF-OfT"
			PublicFunctions.SetCBDrawable2FromAssets(btnBFIOP, "VTOff1.png", "VTOff2.png", 48)
		End If
		LoadVoltagePanel(Checked, Desc)
		CurrentPanel="BFIOP"
	End Sub
	Sub btnBFTransVoltage_CheckedChange(Checked As Boolean)
		If chkPN.Checked Then
			Desc = "AF-TV"
			PublicFunctions.SetCBDrawable2FromAssets(btnBFTransVoltage, "VTOut1.png", "VTOut3.png", 48)
		Else
			Desc = "BF-TV"
			PublicFunctions.SetCBDrawable2FromAssets(btnBFTransVoltage, "VTOut1.png", "VTOut2.png", 48)
		End If
		LoadVoltagePanel(Checked, Desc)
		CurrentPanel="BFTransVoltage"
	End Sub
	Sub btnBFTransCurrent_CheckedChange(Checked As Boolean)
		If chkPN.Checked Then
			Desc = "AF-TC"
			PublicFunctions.SetCBDrawable2FromAssets(btnBFTransCurrent, "CTOut1.png", "CTOut3.png", 48)
		Else
			Desc = "BF-TC"
			PublicFunctions.SetCBDrawable2FromAssets(btnBFTransCurrent, "CTOut1.png", "CTOut2.png", 48)
		End If
		LoadCurrentPanel(Checked, Desc)
		CurrentPanel="BFTransCurrent"
	End Sub
	Sub btnCounter_CheckedChange(Checked As Boolean)
		LoadCounterPanel(Checked)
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
			Case "T" 'COUNTER
				Dim cr As Cursor = Starter.sql.ExecQuery(Query & "3")
				For i = 0 To cr.RowCount - 1
					cr.Position = i
					CLV1.Add(CreateCounterItem(CLV1.AsView.Width, cr.GetString("DateTime"), cr.GetString("Value")), "")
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
	Sub CreateCounterItem(Width As Int, dt As String, Counter As String) As Panel
		Dim p As B4XView = xui.CreatePanel("")
		Dim height As Int = 70dip
		'If GetDeviceLayoutValues.ApproximateScreenSize < 4.5 Then height = 240dip
		p.SetLayoutAnimated(0, 0, 0, Width, height)
		p.LoadLayout("historyCard_Cnt")
			
		lblCntDT.Text = dt
		
		Dim sf As StringFunctions
		sf.Initialize
		Dim lstCounter As List=sf.Split(Counter,",")
		lblCounterT1.Text = "Total: " & lstCounter.Get(0)
		lblCounterT2.Text = "T1: " & lstCounter.Get(1)
		lblCounterT3.Text = "T2: " & lstCounter.Get(2)
		lblCounterTt.Text = "T3: " & lstCounter.Get(3)
	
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
	
	If btnAnodeCurrent.Checked Or btnBFTransCurrent.Checked Then
		If lblMeasureCurrent.Visible Then
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 4, Desc, lblMeasureCurrent.Text, slocation)
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 5, Desc, lblMeasureIFrequency.Text, slocation)
		Else
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 4, Desc, txtMeasureCurrent.Text, slocation)
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 5, Desc, txtMeasureIFrequency.Text, slocation)
		End If
	Else If btnCounter.Checked Then
		PublicFunctions.InsertMeasure(Main.pDT, MLID, 6, Desc, $"${txtCounterT1.Text},${txtCounterT2.Text},${txtCounterT3.Text},${txtCounterTt.Text}"$, slocation)
	Else
		If lblMeasureAC.Visible Then
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 1, Desc, lblMeasureAC.Text, slocation)
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 2, Desc, lblMeasureDC.Text, slocation)
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 3, Desc, lblMeasureVFrequency.Text, slocation)
		Else
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 1, Desc, txtMeasureAC.Text, slocation)
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 2, Desc, txtMeasureDC.Text, slocation)
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 3, Desc, txtMeasureVFrequency.Text, slocation)
		End If
	End If
		
	If Editable=False Then
		Editable=True
		Select Case CurrentPanel
			Case "AnodeCurrent","BFTransCurrent"
				LoadCurrentPanel(True, Desc)
			Case Else '"PointVoltage","BFVoltage","BFIOP","BFTransVoltage"
				LoadVoltagePanel(True, Desc)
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
		If pnlGeneral.Visible Then
			If btnBFVoltage.Checked Then
				btnBFIOP.Checked = True
			Else If btnBFIOP.Checked Then
				btnBFTransVoltage.Checked=True
			Else If btnBFTransVoltage.Checked Then
				btnBFTransCurrent.Checked=True
			Else If btnBFTransCurrent.Checked Then
				If chkPN.Checked=False Then
					chkPN.Checked=True
					btnBFVoltage.Checked=True
				Else
					btnCounter.Checked=True
				End If
			Else If btnCounter.Checked Then
				Close
				ToastMessageShow("ثبت شد", False)
			End If
		Else
			If btnPointVoltage.Checked Then
				btnAnodeCurrent.Checked=True
			Else If btnAnodeCurrent.Checked Then
				Close
				ToastMessageShow("ثبت شد", False)
			End If
		End If
	End Sub
	Sub pnlGeneral_LongClick
		Automate = Not(Automate)
		If Automate Then
			ToastMessageShow("حالت اتوماتیک فعال شد",False)
			pnlDestructive.Background=bgAutoNextON
			pnlGeneral.Background=bgAutoNextON
		Else
			ToastMessageShow("حالت اتوماتیک غیرفعال شد",False)
			pnlDestructive.Background=bgAutoNextOFF
			pnlGeneral.Background=bgAutoNextOFF
		End If
		
		btnPointVoltage.Enabled= Automate=False
		btnAnodeCurrent.Enabled= Automate=False
		btnBFVoltage.Enabled= Automate=False
		btnBFIOP.Enabled= Automate=False
		btnBFTransVoltage.Enabled= Automate=False
		btnBFTransCurrent.Enabled= Automate=False
		chkPN.Enabled= Automate=False
		btnCounter.Enabled= Automate=False
	End Sub
	Sub pnlDestructive_LongClick
		pnlGeneral_LongClick
	End Sub
#End Region


#Region Coubters Focus
	Sub txtCounterT1_FocusChanged (HasFocus As Boolean)
		If HasFocus Then
			txtCounterT1.Background = bgFocus
		Else
			txtCounterT1.Background = bgNormal
		End If
	End Sub
	Sub txtCounterT2_FocusChanged (HasFocus As Boolean)
		If HasFocus Then
			txtCounterT2.Background = bgFocus
		Else
			txtCounterT2.Background = bgNormal
		End If
	End Sub
	Sub txtCounterT3_FocusChanged (HasFocus As Boolean)
		If HasFocus Then
			txtCounterT3.Background = bgFocus
		Else
			txtCounterT3.Background = bgNormal
		End If
	End Sub
	Sub txtCounterTt_FocusChanged (HasFocus As Boolean)
		If HasFocus Then
			txtCounterTt.Background = bgFocus
		Else
			txtCounterTt.Background = bgNormal
		End If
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