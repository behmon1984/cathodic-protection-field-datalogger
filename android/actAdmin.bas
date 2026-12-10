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

End Sub

Sub Globals
	'These global variables will be redeclared each time the activity is created.
	'These variables can only be accessed from this module.
	Dim ABHelper As ACActionBar
	Private ActionBar As ACToolBarLight
	
	Private pnl As Panel
'	Private lblEmptyMsg As Label
	Private lblDBFile As Label
	Private btnBrowse As Button
	Private lblDBPath As Label
	Private btnCopyDB As Button
	Private btnExportDB As Button
End Sub

Sub Activity_Create(FirstTime As Boolean)
	'Do not forget to load the layout file created with the visual designer. For example:
	Activity.LoadLayout("layAdmin")

	ABHelper.Initialize
	
	Dim xml As XmlLayoutBuilder
	Dim bd As BitmapDrawable
	bd = xml.GetDrawable("ic_import")
	Activity.AddMenuItem3("ورود اطلاعات", "Menu", bd.Bitmap, True)
	bd = xml.GetDrawable("ic_export")
	Activity.AddMenuItem3("ارسال اطلاعات", "Menu", bd.Bitmap, True)
	Activity.AddMenuItem("تغییر کلمه عبور", "Menu")
	Activity.AddMenuItem("راهنما", "Menu")
	Activity.AddMenuItem("درباره", "Menu")
	ABHelper.ShowUpIndicator = True
End Sub

Sub Activity_Resume
'	lblEmptyMsg.Visible = True
End Sub

Sub Activity_Pause (UserClosed As Boolean)

End Sub

#Region ActionBar
	Sub Activity_KeyPress (KeyCode As Int) As Boolean
		If KeyCode = KeyCodes.KEYCODE_BACK Then
			Activity_ActionBarHomeClick
		End If
		Return True
	End Sub
	
	Sub Activity_ActionBarHomeClick
'	If lblEmptyMsg.Visible = False Then
		If pnl.NumberOfViews>1 Then
			pnl.RemoveViewAt(1)
			'lblEmptyMsg.Visible = True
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
		If pnl.NumberOfViews>1 Then
			pnl.RemoveViewAt(1)
		End If
'		lblEmptyMsg.Visible = False
		Select Sender
			Case "تغییر کلمه عبور"
				actChangePassword.RequesterActivity = "admin"
				StartActivity(actChangePassword)
			Case "ورود اطلاعات"
				pnl.LoadLayout("laySA_Import")
			Case "ارسال اطلاعات"
				pnl.LoadLayout("laySA_Exprot")
			Case "راهنما"
				pnl.LoadLayout("layHelp")
			Case "درباره"
				pnl.LoadLayout("layAbout")
		End Select
	End Sub
#End Region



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