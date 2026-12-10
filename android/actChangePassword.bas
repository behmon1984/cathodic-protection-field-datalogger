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
	Dim RequesterActivity As String
End Sub

Sub Globals
	'These global variables will be redeclared each time the activity is created.
	'These variables can only be accessed from this module.
	Private ActionBar As ACToolBarLight
	
	Dim bgNormal As ColorDrawable
	Dim bgFocus As ColorDrawable
	Dim bgError As ColorDrawable
	
	Private txtNew As EditText
	Private txtConfirm As EditText
End Sub

Sub Activity_Create(FirstTime As Boolean)
	'Do not forget to load the layout file created with the visual designer. For example:
	Activity.LoadLayout("layChangePassword")

	Dim xml As XmlLayoutBuilder
	Dim bd As BitmapDrawable
	bd = xml.GetDrawable("ic_cross")
	Activity.AddMenuItem3("انصراف", "Menu", bd.Bitmap, True)
	bd = xml.GetDrawable("ic_tick")
	Activity.AddMenuItem3("تایید", "Menu", bd.Bitmap, True)
	
	bgNormal.Initialize2(Colors.White, 5, 2, Colors.Gray)
	bgFocus.Initialize2(Colors.White, 5, 2, Colors.RGB(245,124,0))
	bgError.Initialize2(Colors.White, 5, 2, Colors.Red)
	txtNew.Background = bgNormal
	txtConfirm.Background = bgNormal

	txtNew.RequestFocus
End Sub

Sub Activity_Resume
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
				
	Sub Menu_Click
		Select Sender
			Case "تایید"
				If ValidateNewPassword = False Then
					Return
				End If

				If ChangePassword("user", txtNew.Text) Then
					Close
				End If
			Case "انصراف"
				Close
		End Select
	End Sub
	Sub Close
		Select RequesterActivity
			Case "admin"
				StartActivity(actAdmin)
			Case "user"
				StartActivity(actUser)
			Case "login"
				StartActivity(Main)
		End Select
		Activity.Finish
	End Sub
#End Region
#Region Change Password
	Sub ValidateNewPassword As Boolean
		If txtNew.Text <> txtConfirm.Text Then
			txtConfirm.Background=bgError
			ToastMessageShow("رمز جدید و تکرار آن یکسان نیستند",True)
			Return False
		Else
			Return True
		End If
	End Sub
	Sub ChangePassword(User As String, Password As String) As Boolean
		Try
			Starter.sql.ExecNonQuery("UPDATE Login SET Password = '" & Password & "' WHERE User = '" & User & "'")
			ToastMessageShow("کلمه عبور با موفقیت تغییر کرد", True)
			Return True
		Catch
			ToastMessageShow("خطا در ثبت تغییرات", True)
			Return False
		End Try
	End Sub
#End Region

#Region EditText Change
Sub txtNew_TextChanged (Old As String, New As String)
	If New.Length > 10 Then
		txtNew.Text = Old
		txtNew.SelectionStart = txtNew.Text.Length
		txtNew.Background = bgError
	Else
		txtNew.Background = bgNormal
	End If
End Sub

Sub txtConfirm_TextChanged (Old As String, New As String)
	If New.Length > 10 Then
		txtConfirm.Text = Old
		txtConfirm.SelectionStart = txtConfirm.Text.Length
		txtConfirm.Background = bgError
	Else
		txtConfirm.Background = bgNormal
	End If
End Sub
#End Region

#Region EditText Got Focus
Sub txtNew_FocusChanged (HasFocus As Boolean)
	If HasFocus Then
		txtNew.Background = bgFocus
	Else
		txtNew.Background = bgNormal
	End If
End Sub

Sub txtConfirm_FocusChanged (HasFocus As Boolean)
	If HasFocus Then
		txtConfirm.Background = bgFocus
	Else
		txtConfirm.Background = bgNormal
	End If
End Sub
#End Region


