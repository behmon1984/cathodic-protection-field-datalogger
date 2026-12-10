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
	Dim anlocation As Location
	
	Private tim As Timer	
	Dim CloseAtNoProbe As Boolean=False
End Sub

Sub Globals
	'These global variables will be redeclared each time the activity is created.
	'These variables can only be accessed from this module.
	Dim startMode As Boolean=True
	Dim ABHelper As ACActionBar
	Private ActionBar As ACToolBarLight
	Dim Automate As Boolean=False
	
	Dim bgAutoNextON As ColorDrawable
	Dim bgAutoNextOFF As ColorDrawable
	Dim bgNormal As ColorDrawable
	Dim bgFocus As ColorDrawable
	Dim bgError As ColorDrawable
	
	Private pnlToolbar As Panel
	Private btnCCasing As RadioButton
	Private btnCTotal As RadioButton
	Private btnCTransOut As RadioButton
	Private spAnodes As Spinner
	Private pnl As Panel
	Private CLV1 As CustomListView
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
	
	Private btnInsert As Button
	
	Private btnVOn As RadioButton
	Private btnVOff As RadioButton
	Private btnVTransOUt As RadioButton
	
	Private lblVDT As Label
	Private lblVDC As Label
	Private lblVFrequency As Label
	Private lblVAC As Label
End Sub

Sub Activity_Create(FirstTime As Boolean)	
	'Do not forget to load the layout file created with the visual designer. For example:
	Activity.LoadLayout("laySM_Anodes")
	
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
	
	PublicFunctions.SetCBDrawable2FromAssets(btnCCasing, "anCCasing1.png", "anCCasing2.png", 48)
	PublicFunctions.SetCBDrawable2FromAssets(btnCTotal, "anCTotal1.png", "anCTotal2.png", 48)
	PublicFunctions.SetCBDrawable2FromAssets(btnCTransOut, "anCTrans1.png", "anCTrans2.png", 48)
	spAnodes.Background=bgNormal
	PublicFunctions.SetCBDrawable2FromAssets(btnVOn, "anVOn1.png", "anVOn3.png", 48)
	PublicFunctions.SetCBDrawable2FromAssets(btnVOff, "anVOff1.png", "anVOff3.png", 48)
	PublicFunctions.SetCBDrawable2FromAssets(btnVTransOUt, "anVTOut1.png", "anVTOut3.png", 48)
	
	pnlToolbar_LongClick
	
	Dim loc As btnLocation=PublicFunctions.GetInsertLocation
	btnInsert.Top=loc.Top+btnInsert.Height
	btnInsert.Left=loc.Left
	
	spAnodes.Add("")
	For i =1 To 8
		spAnodes.Add($"جریان آند ${i}"$)
	Next
	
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
		btnCCasing.Checked = True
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

	Sub btnCCasing_CheckedChange(Checked As Boolean)
		If startMode=False Then
			spAnodes_ItemClick(-1,0)
		Else
			startMode=True
		End If
		Desc="anCCasing"
		LoadCurrentPanel(Checked, Desc)
		CurrentPanel="CCasing"
	End Sub
	Sub btnCTotal_CheckedChange(Checked As Boolean)
		spAnodes_ItemClick(-1,0)
		Desc="anCTotal"
		LoadCurrentPanel(Checked, Desc)
		CurrentPanel="CTotal"
	End Sub
	Sub btnCTransOut_CheckedChange(Checked As Boolean)
		spAnodes_ItemClick(-1,0)
		Desc="anCTOut"
		LoadCurrentPanel(Checked, Desc)
		CurrentPanel="CTransOut"
	End Sub
	Sub spAnodes_ItemClick (Position As Int, Value As Object)
		If Position<=0 Then
			btnCCasing.Checked= Position=0
			spAnodes.Background=bgNormal
			spAnodes.SelectedIndex=0
		Else
			btnCCasing.Checked=False
			btnCTotal.Checked=False
			btnCTransOut.Checked=False
			btnVOn.Checked=False
			btnVOff.Checked=False
			btnVTransOUt.Checked=False
			spAnodes.Background=bgFocus
			
			spAnodes.SelectedIndex=Position
			Desc="anNo" & Value
			LoadCurrentPanel(True, Desc)
			CurrentPanel="Anodes"
		End If
	End Sub
	
	Sub btnVOn_CheckedChange(Checked As Boolean)
		spAnodes_ItemClick(-1,0)
		Desc="anVOn"
		LoadVoltagePanel(Checked, Desc)
		CurrentPanel="VOn"
	End Sub
	Sub btnVOff_CheckedChange(Checked As Boolean)
		spAnodes_ItemClick(-1,0)
		Desc="anVOff"
		LoadVoltagePanel(Checked, Desc)
		CurrentPanel="VOff"
	End Sub
	Sub btnVTransOUt_CheckedChange(Checked As Boolean)
		spAnodes_ItemClick(-1,0)
		Desc="anVTOut"
		LoadVoltagePanel(Checked, Desc)
		CurrentPanel="VTransOUt"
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
	
	If btnVOn.Checked Or btnVOff.Checked Or btnVTransOUt.Checked Then
		If lblMeasureAC.Visible Then
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 1, Desc, lblMeasureAC.Text, anlocation)
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 2, Desc, lblMeasureDC.Text, anlocation)
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 3, Desc, lblMeasureVFrequency.Text, anlocation)
		Else
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 1, Desc, txtMeasureAC.Text, anlocation)
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 2, Desc, txtMeasureDC.Text, anlocation)
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 3, Desc, txtMeasureVFrequency.Text, anlocation)
		End If
	Else
		If lblMeasureCurrent.Visible Then
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 4, Desc, lblMeasureCurrent.Text, anlocation)
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 5, Desc, lblMeasureIFrequency.Text, anlocation)
		Else
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 4, Desc, txtMeasureCurrent.Text, anlocation)
			PublicFunctions.InsertMeasure(Main.pDT, MLID, 5, Desc, txtMeasureIFrequency.Text, anlocation)
		End If
	End If
	
	If Editable=False Then
		Editable=True
		Select Case CurrentPanel
			Case "CCasing","CTotal","CTransOut","Anodes"
				LoadCurrentPanel(True, Desc)
			Case "VOn","VOff", "VTransOUt"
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
		If btnCCasing.Checked Then
			btnCTotal.Checked=True
		Else If btnCTotal.Checked Then
			btnCTransOut.Checked=True
		Else If btnCTransOut.Checked Then
			btnCTransOut.Checked=False
			spAnodes_ItemClick(1,1)
			spAnodes.Background=bgFocus
		Else If btnVOn.Checked Then
			btnVOff.Checked=True
		Else If btnVOff.Checked Then
			btnVTransOUt.Checked=True
		Else If btnVTransOUt.Checked Then
			Close
			ToastMessageShow("ثبت شد", False)
		Else If btnCTransOut.Checked=False Then
			If spAnodes.SelectedIndex=spAnodes.Size-1 Then
				spAnodes.SelectedIndex=0
				btnVOn.Checked=True
			Else
				spAnodes.SelectedIndex = spAnodes.SelectedIndex+1
			End If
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
						
		btnCCasing.Enabled= Automate=False
		btnCTotal.Enabled= Automate=False
		btnCTransOut.Enabled= Automate=False
		spAnodes.Enabled= Automate=False
		btnVOn.Enabled= Automate=False
		btnVOff.Enabled= Automate=False
		btnVTransOUt.Enabled= Automate=False
	End Sub
#End Region

Sub tRefresh_Tick
	If Starter.activePanel="voltage" Then
		lblMeasureDC.Text=Starter.Vdc
		lblMeasureAC.Text=Starter.Vac
		lblMeasureVFrequency.Text=Starter.F
		txtMeasureDC.Text=Starter.Vdc
		txtMeasureAC.Text=Starter.Vac
		txtMeasureVFrequency.Text=Starter.F
	End If
	If Starter.activePanel="current" Then
		lblMeasureIFrequency.Text=Starter.F
		lblMeasureCurrent.Text=Starter.I
		txtMeasureIFrequency.Text=Starter.F
		txtMeasureCurrent.Text=Starter.I
	End If
End Sub