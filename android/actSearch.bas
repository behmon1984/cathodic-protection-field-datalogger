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
	Private ActionBar As ACToolBarLight
	
	Private spDomains As ACSpinner
	Private txtOld As EditText
	Private chkAddress As ToggleButton
	Private chkName As ToggleButton
End Sub

Sub Activity_Create(FirstTime As Boolean)
	'Do not forget to load the layout file created with the visual designer. For example:
	Activity.LoadLayout("laySU_Search")

	Dim xml As XmlLayoutBuilder
	Dim bd As BitmapDrawable
	bd = xml.GetDrawable("ic_cross")
	Activity.AddMenuItem3("پاک کن", "Menu", bd.Bitmap, True)
	bd = xml.GetDrawable("ic_tick")
	Activity.AddMenuItem3("جستجو", "Menu", bd.Bitmap, True)

	spDomains.Add("انتخاب نشده")
	Dim cr As Cursor = Starter.sql.ExecQuery("SELECT * FROM Domains")
	For i = 0 To cr.RowCount - 1
		cr.Position = i
		spDomains.Add(cr.GetString("Domain"))
	Next
End Sub

Sub Activity_Resume
End Sub

Sub Activity_Pause (UserClosed As Boolean)
End Sub

#Region ActionBar
	Sub Activity_KeyPress (KeyCode As Int) As Boolean
		If KeyCode = KeyCodes.KEYCODE_BACK Then
			Cancel
		End If
		Return True
	End Sub
			
	Sub Menu_Click
		Select Sender
			Case "جستجو"
				Dim qr As String="-"
				If spDomains.SelectedIndex>0 Then
					qr = qr & " AND Domains.Domain='" & spDomains.SelectedItem & "'"
				End If
				If txtOld.Text.Length>0 Then
					If chkName.Checked Then
						qr = qr & " AND MeasuringList.Name LIKE '%" & txtOld.Text & "%'"
					End If
					If chkAddress.Checked Then
						qr = qr & " AND MeasuringList.Address LIKE '%" & txtOld.Text & "%'"
					End If
				End If
		
				If qr="-" Then
					ToastMessageShow("هیچ شرط جستجویی انتخاب نشده است",True)
					Return
				End If
				qr=qr.Replace("- AND ","")
		
				actUser.avdQueryCondition = qr
				Close
			Case "پاک کن"
				Cancel
		End Select
	End Sub
	Sub Cancel
		actUser.avdQueryCondition=""
		Close
	End Sub
	Sub Close
		StartActivity(actUser)
		Activity.Finish
	End Sub
#End Region

Sub chkName_CheckedChange(Checked As Boolean)
	If Checked Then
		chkName.Typeface = Typeface.DEFAULT_BOLD
	Else
		chkName.Typeface= Typeface.DEFAULT
	End If
End Sub
Sub chkAddress_CheckedChange(Checked As Boolean)
	If Checked Then
		chkAddress.Typeface = Typeface.DEFAULT_BOLD
	Else
		chkAddress.Typeface= Typeface.DEFAULT
	End If
End Sub