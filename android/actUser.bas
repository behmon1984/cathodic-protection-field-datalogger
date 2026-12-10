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
	Dim avdQueryCondition As String
	
	Dim frmIndex, toIndex, loadStep=0 As Int
	
	Private tim As Timer
End Sub

Sub Globals
	'These global variables will be redeclared each time the activity is created.
	'These variables can only be accessed from this module.
	Dim ABHelper As ACActionBar
	Private ActionBar As ACToolBarLight
	
	Private readyToReload As Boolean=False
	
	Private pnl As Panel
	Private lblDBFile As Label
	Private btnBrowse As Button
	Private lblDBPath As Label
	Private btnCopyDB As Button
	Private btnExportDB As Button
	
	Private btnCPS As CheckBox
	Private btnPoint As CheckBox
	Private btnStationInsulation As CheckBox
	Private btnLineInsulation As CheckBox
	Private btnAnodeCurrent As CheckBox
	Private btnSearch As Button
	
	Private CLV1 As CustomListView
	Private lblName As B4XView
	Private lblType As B4XView
	Private lblDomain As B4XView
	Private lblAddress As B4XView
	Private lblDistance As Label
		
	Private lblLat As Label
	Private lblLong As Label
	
	Private lstLog As CustomListView
End Sub

Sub Activity_Create(FirstTime As Boolean)
	
	'Do not forget to load the layout file created with the visual designer. For example:
	Activity.LoadLayout("layUser")
	
	ABHelper.Initialize
	Dim xml As XmlLayoutBuilder
	Dim bd As BitmapDrawable
	bd = xml.GetDrawable("ic_changepass")
	Activity.AddMenuItem3("تغییر کلمه عبور", "Menu", bd.Bitmap, True)
	Activity.AddMenuItem("تغییر مکان دکمه ثبت","Menu")
	'Activity.AddMenuItem("راهنما", "Menu")
	'Activity.AddMenuItem("درباره", "Menu")
	Activity.AddMenuItem("ورود اطلاعات", "Menu")
	Activity.AddMenuItem("ارسال اطلاعات", "Menu")
	Activity.AddMenuItem("Board Log", "Menu")
	ABHelper.ShowUpIndicator = True
	
	PublicFunctions.SetCBDrawable2FromAssets(btnCPS, "CPS1.png", "CPS2.png", 48)
	PublicFunctions.SetCBDrawable2FromAssets(btnPoint, "Point1.png", "Point2.png", 48)
	PublicFunctions.SetCBDrawable2FromAssets(btnStationInsulation, "StationInsulation1.png", "StationInsulation2.png", 48)
	PublicFunctions.SetCBDrawable2FromAssets(btnLineInsulation, "LineInsulation1.png", "LineInsulation2.png", 48)
	PublicFunctions.SetCBDrawable2FromAssets(btnAnodeCurrent, "Anode1.png", "Anode2.png", 48)
	
	pnl.LoadLayout("laySU_List")
	
	
	
	tim.Initialize("tRefresh", 500)
End Sub

Sub Activity_Resume
	tim.Enabled=False
	readyToReload=True
	' Unlock screen
'	Dim r As Reflector
'	r.Target = r.GetActivity
'	r.Target = r.RunMethod("getWindow")
'	r.RunMethod2("addFlags", 6815872, "java.lang.int")
	
	ReloadList
End Sub
Sub Activity_Pause (UserClosed As Boolean)
	readyToReload=False
End Sub

#Region ActionBar
	Sub Activity_KeyPress (KeyCode As Int) As Boolean
		If KeyCode = KeyCodes.KEYCODE_BACK Then
			Activity_ActionBarHomeClick
		End If
		Return True
	End Sub
		
	Sub Activity_ActionBarHomeClick
		StopLog
		
		If pnl.NumberOfViews>1 Then
			For i=1 To pnl.NumberOfViews-1
				pnl.RemoveViewAt(1)	
			Next
		Else
			Dim msgResult As Int
			msgResult = Msgbox2("آیا میخواهید از برنامه خارج شوید؟","","بله","قفل","خیر",Null)
			If msgResult <> DialogResponse.NEGATIVE Then
				Main.ExitFlag = msgResult = DialogResponse.POSITIVE
				Activity.Finish
			End If
		End If
	End Sub
			
	Sub Menu_Click
		For i=1 To pnl.NumberOfViews-1
			If pnl.NumberOfViews>1 Then pnl.RemoveViewAt(1)
		Next

		Select Sender
			Case "تغییر مکان دکمه ثبت"
				StartActivity(actChangeLocation)
			Case "تغییر کلمه عبور"
				actChangePassword.RequesterActivity = "user"
				StartActivity(actChangePassword)
			Case "راهنما"
				pnl.LoadLayout("layHelp")
			Case "درباره"
				pnl.LoadLayout("layAbout")
			Case "ورود اطلاعات"
				pnl.LoadLayout("laySA_Import")
			Case "ارسال اطلاعات"
				pnl.LoadLayout("laySA_Exprot")
			Case "Board Log"
				pnl.LoadLayout("layUSBLog")
				StartLog
		End Select
	End Sub
#End Region


#Region Filter MeasuringList
	Sub btnCPS_CheckedChange(Checked As Boolean)
		ClearList
		LoadList
	End Sub
	Sub btnPoint_CheckedChange(Checked As Boolean)
		ClearList
		LoadList
	End Sub
	Sub btnStationInsulation_CheckedChange(Checked As Boolean)
		ClearList
		LoadList
	End Sub
	Sub btnLineInsulation_CheckedChange(Checked As Boolean)
		ClearList
		LoadList
	End Sub
	Sub btnAnodeCurrent_CheckedChange(Checked As Boolean)
		ClearList
		LoadList
	End Sub
	Sub btnSearch_Click
		StartActivity(actSearch)
	End Sub

	Sub ClearList
		CLV1.Clear
		loadStep=0
	End Sub
	public Sub LoadList
		LoadMeasurings(btnCPS.Checked, btnPoint.Checked, btnStationInsulation.Checked, btnLineInsulation.Checked, btnAnodeCurrent.Checked, avdQueryCondition, Main.pDT)
	End Sub
	Sub LoadMeasurings(CPS As Boolean, Points As Boolean, SI As Boolean, LI As Boolean, Anode As Boolean, AdvancedConditions As String, CurrentDate As String)
		If loadStep=-1 Then Return
		
		Dim Query As String
		If Main.currLocation.IsInitialized = False Then
			Query=$"SELECT MeasuringList.ID, MeasuringList.Name, MeasuringList.Address, MeasuringList.Type, Types.Types, Domains.Domain, IFNULL(MeasuringList.Lat,0) as Lat, IFNULL(MeasuringList.Long,0) as Long, '0' AS distance, IFNULL((SELECT MeasuringConfig.ConfigValue FROM MeasuringConfig WHERE MeasuringConfig.MLID = MeasuringList.ID AND MeasuringConfig.ConfigTitle = "MeasureRecord"),1)-(SELECT COUNT( * ) FROM Measures WHERE	Measures.MLID = MeasuringList.ID 	AND Measures.DateTime = "${CurrentDate}") AS CompleteCount, (SELECT COUNT( * ) FROM Measures WHERE	Measures.MLID = MeasuringList.ID 	AND Measures.DateTime = "${CurrentDate}") as MeasureCount FROM MeasuringList INNER JOIN Domains ON Domains.DomainID = MeasuringList.Domain INNER JOIN Types ON Types.TypeID = MeasuringList.Type []"$
		Else
			Query=$"SELECT MeasuringList.ID, MeasuringList.Name, MeasuringList.Address, MeasuringList.Type, Types.Types, Domains.Domain, IFNULL(MeasuringList.Lat,0) as Lat, IFNULL(MeasuringList.Long,0) as Long, ((IFNULL(MeasuringList.Lat,0)-${Main.currLocation.Latitude})*(IFNULL(MeasuringList.Lat,0)-${Main.currLocation.Latitude}) + (IFNULL(MeasuringList.Long,0) - ${Main.currLocation.Longitude})*(IFNULL(MeasuringList.Long,0) - ${Main.currLocation.Longitude}))*1000 As distance, IFNULL((SELECT MeasuringConfig.ConfigValue FROM MeasuringConfig WHERE MeasuringConfig.MLID = MeasuringList.ID AND MeasuringConfig.ConfigTitle = "MeasureRecord"),1)-(SELECT COUNT(*) FROM Measures WHERE	Measures.MLID = MeasuringList.ID AND Measures.DateTime = "${CurrentDate}") AS CompleteCount, (SELECT COUNT(*) FROM Measures WHERE Measures.MLID = MeasuringList.ID 	AND Measures.DateTime = "${CurrentDate}") AS MeasureCount FROM MeasuringList INNER JOIN Domains ON Domains.DomainID = MeasuringList.Domain INNER JOIN Types ON Types.TypeID = MeasuringList.Type []"$
		End If
		
		If CPS Then
			Query = Query & " OR Type LIKE '1%'" & " AND (" & AdvancedConditions & ")"
		End If
		If Points Then
			Query = Query & " OR Type LIKE '2%'" & " AND (" & AdvancedConditions & ")"
		End If
		If SI Then
			Query = Query & " OR Type LIKE '3%'" & " AND (" & AdvancedConditions & ")"
		End If
		If LI Then
			Query = Query & " OR Type LIKE '4%'" & " AND (" & AdvancedConditions & ")"
		End If
		If Anode Then
			Query = Query & " OR Type LIKE '5%'" & " AND (" & AdvancedConditions & ")"
		End If
		If Not(Query.Contains("OR")) And AdvancedConditions.Length>0 Then
			Query = Query & " WHERE (" & AdvancedConditions & ")"
		End If
		Query = Query.Replace("AND ()", "")
		If Query.Contains("OR") Then
			Query = Query.Replace("[] OR", "WHERE")
		Else
			Query = Query.Replace("[]", "")
		End If
		'Query = Query & " ORDER BY CompleteCount DESC, distance ASC, MeasuringList.Sorter ASC"
		Query = Query & " ORDER BY (CASE WHEN CompleteCount>0 AND MeasureCount>0 THEN 0	WHEN CompleteCount>0 And MeasureCount=0 Then 1 WHEN CompleteCount<=0 Then 2 End) Asc, distance Asc, MeasuringList.Sorter ASC"

		
		Dim cr As Cursor = Starter.sql.ExecQuery(Query)
		frmIndex=10*loadStep
		toIndex=10*loadStep+9
		If toIndex>cr.RowCount-1 Then 
			toIndex=cr.RowCount-1
			loadStep=-1
		End If
		For i = frmIndex To toIndex 'cr.RowCount - 1
			cr.Position = i
			Dim lat,lng As String
			lat=cr.GetString("Lat")
			lng=cr.GetString("Long")
			CLV1.Add(CreateItem(CLV1.AsView.Width, cr.GetString("Name"), cr.GetString("Types"), cr.GetString("Domain"), cr.GetString("Address"), lat, lng, cr.GetInt("CompleteCount"), cr.GetInt("MeasureCount")), cr.GetInt("ID"))
		Next
		
	End Sub
	Sub CreateItem(Width As Int, Name As String, Types As String, Domain As String, Address As String, locLat As String, locLong As String, CompleteCount As Int, MeasuredCount As Int) As Panel 
		Dim p As B4XView = xui.CreatePanel("")
		Dim height As Int = 110dip
		'If GetDeviceLayoutValues.ApproximateScreenSize < 4.5 Then height = 240dip
		p.SetLayoutAnimated(0, 0, 0, Width, height)
		p.LoadLayout("laySU_card")
		
		lblName.Text = Name
		lblType.Text ="نوع: " & Types
		lblDomain.Text = "محدوده: " & Domain
		lblAddress.Text = "آدرس: " & Address
		lblLat.Text=locLat
		lblLong.Text=locLong
		
		Dim point As Location
		point.Initialize2(locLat, locLong)
		lblDistance.Text="فاصله: " & Round(PublicFunctions.CalculateDistance(point)) & " متر"
		
		If CompleteCount<=0 Then ' Completed
			p.GetView(0).SetColorAndBorder(Colors.White, 5dip, Colors.RGB(0,128,0), 5dip)
			p.GetView(0).Color=Colors.RGB(0,200,0)			
		Else If MeasuredCount>0 Then ' Not Completed
			p.GetView(0).SetColorAndBorder(Colors.White, 5dip, Colors.RGB(245,124,0), 5dip)
			p.GetView(0).Color=Colors.RGB(250,170,50)
		End If
		
	'	SetColorStateList(lblAction1, xui.Color_LightGray, lblAction1.TextColor)
	'	SetColorStateList(lblAction2, xui.Color_LightGray, lblAction2.TextColor)
	'	ImageView1.SetBitmap(xui.LoadBitmapResize(File.DirAssets, Image, ImageView1.Width, ImageView1.Height, True))
		Return p
	End Sub
#End Region

Sub CLV1_ItemClick (Index As Int, Value As Object)
	If PublicFunctions.GPSEnable=False Then
		Return
	End If
	
	Dim Query As String="SELECT Type, IFNULL(Lat,0) as Lat, IFNULL(Long,0) as Long FROM MeasuringList WHERE ID=" & Value
	Dim cr As Cursor = Starter.sql.ExecQuery(Query)
	If cr.RowCount>0 Then
		cr.Position = 0
		Dim loc As Location
		loc.Initialize2(cr.GetString("Lat"), cr.GetString("Long"))
		
		Starter.activePanel=""
		Select cr.GetInt("Type")
			Case 10,11 ' ایستگاه حفاظت
				actMeasureCPS.MLID=Value
				actMeasureCPS.MLType=cr.GetInt("Type")
				actMeasureCPS.slocation=loc
				StartActivity(actMeasureCPS)
			Case 20 ' نقاط اندازه گیری
				actMeasurePoint.MLID=Value
				'actMeasurePoint.MLType=cr.GetInt("Type")
				actMeasurePoint.plocation=loc
				StartActivity(actMeasurePoint)
			Case 30,31 ' اتصال عایقی ایستگاه
				actMeasureStationInsulation.MLID=Value
				actMeasureStationInsulation.MLType=cr.GetInt("Type")
				actMeasureStationInsulation.silocation=loc
				StartActivity(actMeasureStationInsulation)
			Case 40 ' اتصال عایقی خط
				actLineInsulation.MLID=Value
				'actLineInsulation.MLType=cr.GetInt("Type")
				actLineInsulation.lilocation=loc
				StartActivity(actLineInsulation)
			Case 50 ' آند
				actAnodes.MLID=Value
				actAnodes.anlocation=loc
				StartActivity(actAnodes)
		End Select
	Else
		Msgbox("خطا در خواندن اطلاعات","خطا")
	End If
End Sub

public Sub ReloadList
	If readyToReload=False Then
		Return
	End If
	
	ClearList
	LoadList
End Sub

#Region Import/Export
Sub btnBrowse_Click
	Dim fd As FileDialog
	fd.TextColor = Colors.black
	fd.FastScroll = True
	'fd.ShowOnlyFolders = True
	fd.FilePath =File.Combine(File.DirRootExternal,"/Download/") ' also sets ChosenName to an emtpy string
	fd.FileFilter = ".db" ' for example or ".jpg,.png" for multiple file types
	If fd.Show("فایل پایگاه داده را انتخاب نمایید", "قبول", "انصراف", "", Null) = DialogResponse.POSITIVE Then
		lblDBPath.Text=fd.FilePath
		lblDBFile.Text=fd.ChosenName
		btnCopyDB.Enabled=True
	Else
		lblDBPath.Text=""
		lblDBFile.Text=""
		btnCopyDB.Enabled=False
	End If
End Sub

Sub btnCopyDB_Click
	If Msgbox2("این عملیات تمامی اطلاعات قبلی نرم افزار را پاک میکند. آیا ادامه میدهید؟","ورود اطلاعات","بله","","خیر",Null)=DialogResponse.POSITIVE Then
		If File.Exists(lblDBPath.Text, lblDBFile.Text) Then
			Try
				File.Copy(lblDBPath.Text, lblDBFile.Text, File.DirInternal, "dlogger.db")
				ToastMessageShow("ورود اطلاعات با موفقیت انجام شد. برای ادامه باید از نرم افزار خارج شوید",True)
			Catch
				'Log(LastException)
				ToastMessageShow(LastException, True)
			End Try
		End If
	End If
	
End Sub

Sub btnExportDB_Click
	File.Copy(lblDBPath.Text, lblDBFile.Text, File.Combine(File.DirRootExternal,"/Download/"), "dlogger-backup.db")
End Sub

Sub btnBrowseInternal_Click
	Dim fd As FileDialog
	fd.TextColor = Colors.black
	fd.FastScroll = True
	'fd.ShowOnlyFolders = True
	fd.FilePath =File.DirInternal ' also sets ChosenName to an emtpy string
	fd.FileFilter = ".db" ' for example or ".jpg,.png" for multiple file types
	If fd.Show("فایل پایگاه داده را انتخاب نمایید", "قبول", "انصراف", "", Null) = DialogResponse.POSITIVE Then
		lblDBPath.Text=fd.FilePath
		lblDBFile.Text=fd.ChosenName
		btnExportDB.Enabled=True
	Else
		lblDBPath.Text=""
		lblDBFile.Text=""
		btnExportDB.Enabled=False
	End If
End Sub

#End region

#region USB Log
	Sub StartLog
		CallSub(Starter,"StartReading")
		tim.Enabled=True
	End Sub
	Sub StopLog
		If tim.Enabled Then
			tim.Enabled=False
			CallSub(Starter,"StopReading")
		End If
	End Sub
	Sub tRefresh_Tick
		If Starter.raw.Length>0 Then 
			lstLog.AddTextItem(Starter.raw.Replace(CRLF,""),Starter.raw.Replace(CRLF,""))
			lstLog.JumpToItem(lstLog.Size)
			CallSub(Starter,"ClearRaw")
		End If
	End Sub
	
	Sub btnSaveLog_Click
		StopLog
		
		Dim lst As List
		lst.Initialize
		For i = 0 To lstLog.Size-1
			lst.Add(lstLog.GetValue(i))
		Next
		File.WriteList(File.Combine(File.DirRootExternal,"/Download/"), "dLogger-Log.txt", lst)
		ToastMessageShow("فایل لاگ در فولدر دانلود ذخیره شد",True)
		
		Activity_ActionBarHomeClick
	End Sub
	Sub btnClose_Click
		Activity_ActionBarHomeClick
	End Sub
#End Region




