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
		
	Private btnInsert As Button
	Private pnlLocation As Panel
	
	Private pnl As Panel
End Sub

Sub Activity_Create(FirstTime As Boolean)
	'Do not forget to load the layout file created with the visual designer. For example:
	Activity.LoadLayout("laySU_ChangeLocation")
	
	ABHelper.Initialize
	Dim xml As XmlLayoutBuilder
	Dim bd As BitmapDrawable
	bd = xml.GetDrawable("ic_cross")
	Activity.AddMenuItem3("انصراف", "Menu", bd.Bitmap, True)
	bd = xml.GetDrawable("ic_tick")
	Activity.AddMenuItem3("تایید", "Menu", bd.Bitmap, True)
	
	Dim bgFocus As ColorDrawable
	bgFocus.Initialize2(Colors.White, 5, 2, Colors.RGB(245,124,0))
	pnlLocation.Background=bgFocus

	Dim loc As btnLocation=PublicFunctions.GetInsertLocation
	btnInsert.Top=loc.Top
	btnInsert.Left=loc.Left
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
				Try
					Starter.sql.ExecNonQuery("UPDATE MeasuringConfig SET ConfigValue = '" & btnInsert.Top & "," & btnInsert.Left & "' WHERE MLID=0 AND ConfigTitle='InsertLocation'")
					ToastMessageShow("موقعیت دکمه ثبت با موفقیت ذخیره شد", False)
					Close
				Catch
					ToastMessageShow("خطا در ثبت تغییرات", True)
				End Try
			Case "انصراف"
				Close
		End Select
	End Sub
	Sub Close
		StartActivity(actUser)
		Activity.Finish
	End Sub
#End Region


Sub pnlLocation_Touch (Action As Int, X As Float, Y As Float)
	If Action=Activity.ACTION_DOWN Then
		btnInsert.Left=X -btnInsert.Width/2
		btnInsert.Top=Y -btnInsert.Height/2
	End If
End Sub
