B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=8.5
@EndOfDesignText@
'Code module
'Subs in this code module will be accessible from all modules.
Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.
	Type btnLocation (Top As Int, Left As Int)
	Dim autorized As Boolean=False
End Sub


Sub SetCBDrawable2FromAssets(CB As Object,UncheckedImgFile As String,CheckedImgFile As String,Size As Int)
	Dim SLD As StateListDrawable
	SLD.Initialize
	Dim Unchecked,Checked As Bitmap
	Dim UncheckedBMD,CheckedBMD As BitmapDrawable
	Unchecked.Initialize(File.DirAssets,UncheckedImgFile)
	Checked.Initialize(File.DirAssets,CheckedImgFile)
	
	'Scale image
	Dim JO As JavaObject
	JO.InitializeStatic("android.graphics.Bitmap")
	
	UncheckedBMD.Initialize(JO.RunMethod("createScaledBitmap",Array As Object(Unchecked,Size,Size,True)))
	CheckedBMD.Initialize(JO.RunMethod("createScaledBitmap",Array As Object(Checked,Size,Size,True)))
	
	'Add to the StateList Drawable
	SLD.AddState(SLD.State_Checked,CheckedBMD)
	SLD.AddState(SLD.State_Unchecked,UncheckedBMD)
	SLD.AddCatchAllState(UncheckedBMD)
	'Add SLD To the Checkbox
	Dim JO As JavaObject = CB
	JO.RunMethod("setButtonDrawable",Array As Object(SLD))
	'CB.Background = SLD
End Sub

Sub GetInsertLocation() As btnLocation
	Dim result As btnLocation
	
	Dim Query As String=$"SELECT ConfigValue FROM MeasuringConfig WHERE MLID=0 AND ConfigTitle='InsertLocation'"$
	Dim cr As Cursor = Starter.sql.ExecQuery(Query)
	If cr.RowCount>0 Then
		cr.Position = 0
		Dim title As String=cr.GetString("ConfigValue")
		result.Top=title.SubString2(0,title.IndexOf(","))
		result.Left=title.SubString(title.IndexOf(",")+1)
	End If
	
	Return result
End Sub

Sub InsertMeasure(DT As String, MLID As Int, TitleID As Int, Desc As String, Value As String, Point As Location) As String
	If Value.Length=0 Or Value="" Or Value="NAN" Or (TitleID=6 And Value.Length<4) Then
		'Return "False"
	End If
	
	Dim Query As String=$"SELECT Count(*) FROM Measures WHERE MLID=${MLID} AND TitleID=${TitleID} AND DateTime='${DT}' AND Desc='${Desc}'"$
	Try
		Dim diffDistance As Double=CalculateDistance(Point)
		Dim StoredCount As String=Starter.sql.ExecQuerySingleResult(Query)
		If StoredCount>0 Then
			Starter.sql.ExecNonQuery($"UPDATE Measures SET Value= '${Value}', currLat='${Point.Latitude}', currLong='${Point.Longitude}', diffDistance=${diffDistance} WHERE MLID=${MLID} AND TitleID=${TitleID} AND DateTime='${DT}' AND Desc='${Desc}'"$)
		Else
			Starter.sql.ExecNonQuery2("INSERT INTO Measures(DateTime, MLID, TitleID, Value, Desc, currLat, currLong, diffDistance) VALUES(?, ?, ?, ?, ?, ?, ?, ?)", Array As Object(DT, MLID, TitleID, Value, Desc, Main.currLocation.Latitude, Main.currLocation.Longitude, diffDistance))
		End If
		Return "True"
	Catch
		Return LastException
	End Try
End Sub


Sub GPSEnable As Boolean
	If Main.gps1.GPSEnabled=False Then
		Msgbox("خود را فعال نمایید GPS لطفا ابتدا ", "موقعیت یاب")
		StartActivity(Main.gps1.LocationSettingsIntent)
		Return False
	Else
		Main.gps1.Start(1000, 1)
		Return True
	End If
End Sub
Sub CalculateDistance(Point As Location) As Double
	Dim result As Double=0
	If Main.currLocation.IsInitialized Then
		result=Point.DistanceTo(Main.currLocation)
	End If
	
	Return result
End Sub
