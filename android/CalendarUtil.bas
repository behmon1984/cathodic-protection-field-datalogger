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
	
	'Dim weekDayNames() As String = Array As String("شنبه","یکشنبه","دوشنبه","سه شنبه3","چهارشنبه","پنجشنبه","جمعه")
	'Dim monthNames() As String = Array As String("فروردین","اردیبهشت","خرداد","تیر","مرداد","شهریور","مهر","آبان","آذر","دی","بهمن","اسفند")
	'Dim strWeekDay As String= ""
	'Dim strMonth As String= ""
	Dim day As Int
	Dim month As Int
	Dim year As Int
	Dim ld As Int
	Dim gregorianYear As Int
	Dim gregorianMonth As Int
	'Dim gregorianDate As Int= 0
	'Dim WeekDay As Int

	Dim buf1() As Int= Array As Int(0,31,59,90,120,151,181,212,243,273,304,334)
	Dim buf2() As Int= Array As Int(0,31,60, 91,121,152,182, 213, 244, 274,305,335)
End Sub

Sub PersianDate As String
	Return ConvertToJalali(DateTime.GetYear(DateTime.Now), DateTime.GetMonth(DateTime.Now), DateTime.GetDayOfMonth(DateTime.Now), DateTime.GetDayOfWeek(DateTime.Now))
End Sub
Sub PersianDate2(gpsLoc As Location) As String
	Return ConvertToJalali(DateTime.GetYear(gpsLoc.Time), DateTime.GetMonth(gpsLoc.Time), DateTime.GetDayOfMonth(gpsLoc.Time), DateTime.GetDayOfWeek(gpsLoc.Time))
	'Return DateTime.GetYear(gpsLoc.Time) & " " & DateTime.GetMonth(gpsLoc.Time) & " " & DateTime.GetDayOfMonth(gpsLoc.Time) & " " & DateTime.GetDayOfWeek(gpsLoc.Time)
End Sub

private Sub ConvertToJalali(inYear As Int, inMonth As Int, inDay As Int, inWDay As Int) As String
	gregorianYear=inYear
	gregorianMonth= inMonth
	'WeekDay= inWDay
	
	If (gregorianYear Mod 4) <> 0 Then
		func1(inDay)
	Else
		func2(inDay)
	End If
	
	'strMonth = monthNames(month-1)
	'strWeekDay = weekDayNames(WeekDay-1)
	Dim SF As StringFunctions
	SF.Initialize
	Return year & "/" & SF.Pad(month,"0",2,False) & "/" & SF.Pad(day,"0",2,False)
End Sub

Private Sub func1(inday As Int)
    day = buf1(gregorianMonth - 1) + inday
    If day > 79 Then
        day = day - 79
    	If (day <= 186) Then
	        Dim day2 As Int= day
	        month = (day2 / 31) + 1
	        day = (day2 Mod 31)
            If day2 Mod 31 = 0 Then
                 month = month-1
                 day = 31
            End If    
            year = gregorianYear - 621
        Else
            Dim day2 As Int= day - 186
            month = (day2 / 30) + 7
            day = (day2 Mod 30)
            If(day2 Mod 30 = 0) Then
                month = (day2 / 30) + 6
                day = 30
            End If
            year = gregorianYear - 621
        End If
    Else
		If gregorianYear > 1996 And gregorianYear Mod 4 = 1 Then
			ld = 11
		Else
			ld=10
		End If
        Dim day2 As Int= day + ld
        month = (day2 / 30) + 10
        day = (day2 Mod 30)
        If day2 Mod 30 = 0 Then
            month=month-1
            day = 30
        End If
		year = gregorianYear - 622
	End If
End Sub

Private Sub func2(inday As Int)
    day = buf2(gregorianMonth - 1) + inday
	If gregorianYear >= 1996 Then
		ld=79
	Else
		ld=80
	End If
    If day > ld Then
        day = day - ld
        If day <= 186 Then
            Dim day2 As Int= day
            month = (day2 / 31) + 1
            day = (day2 Mod 31)
            If day2 Mod 31 = 0 Then
                month=month-1
                day = 31
            End If
            year = gregorianYear - 621
        Else
            Dim day2 As Int= day - 186
            month = (day2 / 30) + 7
            day = (day2 Mod 30)
            If day2 Mod 30 = 0 Then
                month=month-1
                day = 30
            End If
            year = gregorianYear - 621
        End If
    Else
        Dim day2 As Int= day + 10
        month = (day2 / 30) + 10
        day = (day2 Mod 30)
        If day2 Mod 30=0 Then
            month=month-1
            day = 30
        End If
        year = gregorianYear - 622
    End If
End Sub