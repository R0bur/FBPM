Rem ================================================================================
Rem
Rem    FreeBASIC Programmer's Monitor (FBPM)
Rem    Copyright (C) 2026 Ihar S. Areshchankau
Rem
Rem    This program is free software: you can redistribute it and/or modify
Rem    it under the terms of the GNU General Public License as published by
Rem    the Free Software Foundation, either version 3 of the License, or
Rem    (at your option) any later version.
Rem
Rem    This program is distributed in the hope that it will be useful,
Rem    but WITHOUT ANY WARRANTY; without even the implied warranty of
Rem    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
Rem    GNU General Public License for more details.
Rem
Rem    You should have received a copy of the GNU General Public License
Rem    along with this program.  If not, see <https://www.gnu.org/licenses/>.
Rem
Rem ================================================================================
#include once "dir.bi"
#include once "file.bi"
Declare Function menuConfirm (ByRef As Const String) As Integer
Declare Function menuOption (ByRef As Const String, () As Const String, ByRef As Const String, ByVal As UInteger) As Integer
Declare Function menuInputFileName (ByRef As Const String, ByRef As Const String, ByRef As Const String) As String
Declare Function menuInputDirName (ByRef As Const String, ByRef As Const String, ByRef As Const String) As String
Declare Function menuChooseFile (ByRef As Const String, ByRef As Const String, ByRef As Const String, ByRef As Const String, ByRef As Const String) As String
#ifdef __FB_WIN32__
Declare Function U82W (ByRef As Const String) ByRef As WString
#define S4P(S) U82W(S)
#else
#define S4P(S) (S)
#endif
#ifdef __FB_UNIX__
Const PATHSEPARATOR As String = "/", EVHOME As String = "HOME"
#else
Const PATHSEPARATOR As String = "\", EVHOME As String = "UserProfile"
#endif
#define WaitForAnyKey Print S4P (Phrases(20)): Sleep: GetKey
Rem =============
Rem Main program.
Rem =============
Const ConfigFileName As String = ".fbpm", LangFileName As String = "fbpm.lng", _
	HL1 As String = "----------------------------------------", _
	HL2 As String = "========================================"
Dim Shared Phrases(41) As String
Dim SavedCurDir As String, HomeDir As String, WorkDir As String, WorkFile As String, EditorProgram As String, CompilerProgram As String
Dim Opt0 As UInteger, Opt1 As UInteger, I As Integer, S As String, FName As String, FNumb As Integer, Res As Integer
Rem --------------
Rem Load settings.
Rem --------------
SavedCurDir = CurDir
HomeDir = Environ (EVHOME)
FName = HomeDir + PATHSEPARATOR + ConfigFileName
If FileExists (FName) Then
	FNumb = FreeFile
	Open FName For Input As #FNumb
	Line Input #FNumb, EditorProgram
	Line Input #FNumb, CompilerProgram
	Line Input #FNumb, WorkDir
	Close #FNumb
End If
If WorkDir <> "" Then ChDir WorkDir
Rem ------------------------------------------
Rem Prepare localized user interface messages.
Rem ------------------------------------------
For I As Integer = LBound (Phrases) To UBound (Phrases)
	Read Phrases(I)
Next I
FName = ExePath + PATHSEPARATOR + LangFileName
If FileExists (FName) Then
	FNumb = FreeFile
	Open FName For Input As #FNumb
	For I = LBound (Phrases) To UBound (Phrases)
		Do
			Input #FNumb, Phrases(I)
		Loop Until Left (Phrases(I), 1) <> "#"
	Next I
	Close #FNumb
End If
Rem ---------------------------------
Rem Menu loop for the user interface.
Rem ---------------------------------
Dim MainMenuOptions(...) As String = {Phrases(14), Phrases(1), Phrases(2), Phrases(3), Phrases(4), Phrases(5)}
Dim FileMenuOptions(...) As String = {Phrases(6), Phrases(7), Phrases(8), Phrases(9)}
Dim ConfigMenuOptions(...) As String = {Phrases(6), Phrases(10), Phrases(11), Phrases(12), Phrases(13)}
Do
	Opt0 = menuOption (Phrases(0), MainMenuOptions(), Phrases(15) + " [1-5,0]", 100)
	Select Case Opt0
		Case 1:
			FName = WorkFile
			Exec EditorProgram, FName
		Case 2:
			FName = WorkFile
			FNumb = FreeFile
			S = CompilerProgram + " " + FName
			Print S
			Open Pipe S For Input As #FNumb
			While EOF (FNumb) <> -1
				Line Input #FNumb, S
				Print "FBC> "; S
			Wend
			Close #FNumb
			WaitForAnyKey
		Case 3:
			Print S4P (Phrases(16))
			Print "> ";
			Line Input S
			Rem Create name of executable.
			#ifdef __FB_UNIX__
				FName = "." + PATHSEPARATOR + Left (WorkFile, InStrRev (WorkFile, ".") - 1)
			#else
				FName = Left (WorkFile, InStrRev (WorkFile, ".")) + "exe"
			#endif
			Rem Run executable.
			Print S4P (Phrases(17)); FName
			Print HL2
			Res = Exec (FName, S)
			Print HL2
			Print S4P (Phrases(18))
			Print S4P (Phrases(19)); Res
			WaitForAnyKey
		Case 4:
			Do
				Opt1 = menuOption (MainMenuOptions(4), FileMenuOptions(), Phrases(15) +" [1-3,0]", 0)
				Select Case Opt1
					Case 1:
						
						Print S4P (Phrases(25));
						If WorkFile = "" Then Print S4P (Phrases(21)) Else Print WorkFile
						S = menuChooseFile ("*", Phrases(15), Phrases(22), Phrases(23), Phrases(24))
						If S <> "" Then
							WorkFile = S
							Print S4P (Phrases(25)); WorkFile
							WaitForAnyKey
						End If
					Case 2:
						Print S4P (Phrases(25));
						If WorkFile = "" Then Print S4P (Phrases(21)) Else Print WorkFile
						S = menuInputFileName (HomeDir, Phrases(26), "")
						If S <> "" Then
							FName = S
							If 0 = FileExists (FName) Then
								FNumb = FreeFile
								Open FName For Output As #FNumb
								Close #FNumb
								WorkFile = S
								Print S4P (Phrases(25)); WorkFile
								WaitForAnyKey
							Else
								Print S4P (Phrases(27))
								WaitForAnyKey
							End If
						End If
					Case 3:
						Print S4P (Phrases(28))
						S = menuChooseFile (WorkDir + PATHSEPARATOR + "*", Phrases(15), Phrases(22), Phrases(23), Phrases(24))
						If "" <> S Then
							Print S4P (Phrases(29)); S
							If menuConfirm (Phrases(30)) Then
								FName = S
								Res = Kill (FName)
								Rem WARNING Print S4P (Phrases (Iif (0 = Res, 31, 32)))
								If 0 = Res Then Print S4P (Phrases(31)) Else Print S4P (Phrases(32))
								WaitForAnyKey
							End If
						End If
				End Select
			Loop Until Opt1 = 0
		Case 5: 
			Do
				Opt1 = menuOption (MainMenuOptions(5), ConfigMenuOptions(), Phrases(15) + " [1-4,0]", 0)
				Select Case Opt1
					Case 1:
						Print S4P (Phrases(33));
						If EditorProgram = "" Then Print S4P (Phrases(21)) Else Print EditorProgram
						S = menuInputFileName (HomeDir, Phrases(34), Phrases(35))
						If S <> "" Then
							EditorProgram = S
						End If
					Case 2:
						Print S4P (Phrases(36));
						If CompilerProgram = "" Then Print S4P (Phrases(21)) Else Print CompilerProgram
						S = menuInputFileName (HomeDir, Phrases(37), Phrases(35))
						If S <> "" Then
							CompilerProgram = S
						End If
					Case 3:
						Print S4P (Phrases(38));
						If WorkDir = "" Then Print S4P (Phrases(21)) Else Print WorkDir
						S = menuInputDirName (HomeDir, Phrases(39), Phrases(40))
						If S <> "" Then
							WorkDir = S
							ChDir WorkDir
						End If
					Case 4:
						FName = HomeDir + "/" + ConfigFileName
						FNumb = FreeFile
						Open FName For Output As #FNumb
						Print #FNumb, EditorProgram
						Print #FNumb, CompilerProgram
						Print #FNumb, WorkDir
						Close #FNumb
						Print S4P (Phrases(41))
						WaitForAnyKey
				End Select
			Loop Until Opt1 = 0
	End Select
Loop Until Opt0 = 0
Rem Restore environment.
ChDir SavedCurDir
End
Rem =======================================================
Rem Ask for confirmation.
Rem Call: msgRequest - confirmation message.
Rem        It must include information about the available
Rem        response options: 1 - yes, 0 - no.
Rem Return: -1 - accepted,
Rem           0 - rejected.
Rem =======================================================
Private Function menuConfirm (ByRef msgRequest As Const String) As Integer
	Dim S As String
	Print S4P (msgRequest);
	Input S
	menuConfirm = Iif (S = "1", -1, 0)
End Function
Rem ========================================================
Rem Display a list of options and ask for one of them.
Rem Call: Title - caption,
Rem        Options - array of options,
Rem        Request - request message text,
Rem        DefOpt - default option number.
Rem Return: selected option.
Rem ================================================================
Private Function menuOption (ByRef Title As Const String, Options() As Const String, ByRef Request As Const String, ByVal DefOpt As UInteger) As Integer
	Dim LB As UInteger, UB As UInteger, I As UInteger, Opt As String
	LB = LBound (Options)
	UB = UBound (Options)
	Cls
	Color 2, 0
	Print "#"; HL2
	Print "#  "; S4P (Title)
	Print "#"; HL2
	For I = LB + 1 To UB
		Print "# ";I; ". "; S4P (Options(I))
	Next I
	Print "#"; HL1
	Print "# "; LB; ". "; S4P (Options(LB))
	Print "#"; HL2
	Print S4P (Request);
	Color 7, 0
	Input Opt
	menuOption = Iif ("" = Opt, DefOpt, Val (Opt))
End Function
Rem ================================================================
Rem Enter the file path.
Rem Call: HomeDir - home directory path,
Rem       msgRequest - message text for entering the file path,
Rem       msgFileNotExists - error message when no file is found.
Rem Return: Entered file path or empty string if it is not provided.
Rem Note. If msgFileNotExists is an empty string, then entering
Rem             the name of a non-existent file is allowed.
Rem ================================================================
Private Function menuInputFileName (ByRef HomeDir As Const String, ByRef msgRequest As Const String, ByRef msgFileNotExists As Const String) As String
	Dim S As String
	Print S4P (msgRequest)
	Print "> ";
	Line Input S
	If S <> "" Then
		If Left (S, 1) = "~" Then S = HomeDir + Mid (S, 2)
		If 0 = FileExists (S) AndAlso "" <> msgFileNotExists Then
			Print S4P (msgFileNotExists); S
			WaitForAnyKey
			S = ""
		End If
	End If
	menuInputFileName = S
End Function
Rem =====================================================================
Rem Enter the directory path.
Rem Call: HomeDir - home directory path,
Rem       msgRequest - message text for entering the directory path,
Rem       msgDirNotExists - error message when no directory is found.
Rem Return: Entered directory path or empty string if it is not provided.
Rem Note. If msgDirNotExists is an empty string, then entering the name
Rem             of a non-existent file is allowed.
Rem =====================================================================
Private Function menuInputDirName (ByRef HomeDir As Const String, ByRef msgRequest As Const String, ByRef msgDirNotExists As Const String) As String
	Dim S As String
	Print S4P (msgRequest)
	Print "> ";
	Line Input S
	If S <> "" Then
		If Left (S, 1) = "~" Then S = HomeDir + Mid (S, 2)
		If msgDirNotExists <> "" AndAlso Dir (S, fbDirectory) = "" Then
			Print S4P (msgDirNotExists); S
			WaitForAnyKey
			S = ""
		End If
	End If
	menuInputDirName = S
End Function
Rem ==========================================================
Rem Choose a file.
Rem Call: Mask - file name mask,
Rem        msgChooseFile - message about file choice,
Rem        msgRefusalToChoose - message for refusal to choose,
Rem        msgMore - message for 'More...',
Rem        msgEndOfList - message indicating end of list.
Rem Return: name of the selected file or an empty string.
Rem ==========================================================
Private Function menuChooseFile (ByRef PathAndMask As Const String, ByRef msgChooseFile As Const String, ByRef msgRefusalToChoose As Const String, ByRef msgMore As Const String, ByRef msgEndOfList As Const String) As String
	Const N As UInteger = 9
	Dim FNames(N) As String, FName As String, I As UInteger, J As UInteger, S As String
	FNames(0) = msgRefusalToChoose
	FName = Dir (PathAndMask)
	Do
		Rem Filling the array with file names.
		I = 1
		While "" <> FName AndAlso I <= N
			FNames(I) = FName
			FName = Dir
			I += 1
		WEnd
		Rem Display the file selection menu.
		Print HL2
		Print "0. "; S4P (FNames(0))
		Print HL1
		For J = 1 To I - 1
			Print J; ". "; FNames(J)
		Next J
		Print HL1
		If I > N Then
			Print N + 1; ". "; S4P (msgMore)
		Else
			Print S4P (msgEndOfList)
		EndIf
		Print HL2
		Rem Retrieve the answer and process it.
		Do
			Print S4P (msgChooseFile);
			Input S
			J = Val (S)
		Loop Until J < I OrElse (I > N AndAlso J = I)
	Loop Until J < I
	menuChooseFile = Iif (J > 0, FNames(J), "")
End Function
#ifdef __FB_WIN32__
#include once "windows.bi"
Rem ===================================================================================
Rem The FreeBASIC compiler passes through source code encoded in UTF-8 without BOM
Rem and treats it as ASCII text without converting it to its internal UNICODE format.
Rem Therefore, String type literals preserve UTF-8 encoding. This function converts
Rem a string containing text in UTF-8 to the two-byte UNICODE format known as WideChar.
Rem Call: S - string encoded in UTF-8.
Rem Return: string encoded in WideChar.
Rem ===================================================================================
Public Function U82W (ByRef S As Const String) ByRef As WString
	Static U82WBUF As WString * 1024
	MultiByteToWideChar (CP_UTF8, 0, StrPtr (S), -1, VarPtr (U82WBUF), SizeOf (U82WBUF) \ SizeOf (WString) - 1)
	U82W = U82WBUF
End Function
#endif
Rem ===============================
Rem Phrases for the user interface.
Rem ===============================
Data _
	"FreeBASIC Programmer's Monitor, V0.01", _
	"Edit", _
	"Compile", _
	"Run", _
	"File...", _
	"Settings...", _
	"Back", _
	"Open", _
	"Create", _
	"Delete", _
	_	
	"Editor", _
	"Compiler", _
	"Working directory", _
	"Save", _
	"Exit", _
	"Your choise", _
	"Enter command line arguments:", _
	"Starting: ", _
	"Execution completed.", _
	"Exit code: ", _
	_	
	"Press any key...", _
	"NOTHING", _
	"Cancel", _
	"More...", _
	"End of list", _
	"Current file: ", _
	"Enter source file name:", _
	"This file already exists.", _
	"Select file to delete.", _
	"Selected file: ", _
	_
	"Are you sure to delete it (0-no, 1-yes)", _
	"File deleted.", _
	"File deletion error.", _
	"Current editor: ", _
	"Enter the path to the editor executable:", _
	"File not found: ", _
	"Current compiler: ", _
	"Enter the path to the compiler executable:", _
	"Current work directory: ", _
	"Enter the path to the work directory:", _
	_
	"Directory not found: ", _
	"Settings saved."