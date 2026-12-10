B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Activity
Version=8.5
@EndOfDesignText@
#Region  Activity Attributes 
	#FullScreen: False
	#IncludeTitle: True
#End Region

Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.
	Dim VideoName As String
	dim CallerActivity as Object
	
End Sub

Sub Globals
	'These global variables will be redeclared each time the activity is created.
	'These variables can only be accessed from this module.
	
	Dim vvv As VideoViewExt
	Private pnlTips As Panel

	Private btnOK As Button
End Sub

Sub Activity_Create(FirstTime As Boolean)
	'Do not forget to load the layout file created with the visual designer. For example:
	vvv.Initialize("vid")
	Activity.LoadLayout("layTips")
	
	LoadVideo
End Sub

Sub Activity_Resume
	btnOK.Enabled=True
End Sub

Sub Activity_Pause (UserClosed As Boolean)

End Sub
Sub Activity_KeyPress (KeyCode As Int) As Boolean
	If KeyCode = KeyCodes.KEYCODE_BACK Then
		If btnOK.Enabled Then
			btnOK_Click
		End If
	End If
	Return True
End Sub

Private Sub LoadVideo()
	vvv.LoadVideo(File.DirInternal,VideoName)
	pnlTips.AddView(vvv,0,0,pnlTips.Width,pnlTips.Height)
	pnlTips.Visible=True
	vvv.Play
End Sub
Sub vid_Complete
	
End Sub

Sub btnOK_Click
	Select VideoName
		Case "C2V.mp4"
			If Starter.SERvoltage=False Then
				vvv.Play
				Return
			End If
		Case "V2C.mp4"
			If Starter.SERcurrent=False Then
				vvv.Play
				Return
			End If
	End Select
	
	Close
End Sub


Sub btnOK_LongClick
		Select CallerActivity
		Case actAnodes
			actAnodes.CloseAtNoProbe=True
		Case actLineInsulation
			actLineInsulation.CloseAtNoProbe=True
		Case actMeasureCPS
			actMeasureCPS.CloseAtNoProbe=True
		Case actMeasurePoint
			actMeasurePoint.CloseAtNoProbe=True
		Case actMeasureStationInsulation
			actMeasureStationInsulation.CloseAtNoProbe=True
	End Select
	
	Close
End Sub

Private Sub Close
	pnlTips.Visible=False
	Activity.Finish
End Sub