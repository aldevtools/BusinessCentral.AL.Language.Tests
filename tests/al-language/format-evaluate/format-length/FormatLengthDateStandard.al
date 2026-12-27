// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-joker-integer-string-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); helper codeunit 96388 "FLN Fmt" (FormatLengthHelper.al); table 87290 "FLN Date Row"
//   (FormatLengthDateStringMore.al, a row in memory only)
// Area: Format(Date, Length, StandardFormat) for Date values, lengths and standard formats no test measured together. AL Runner refuses
//   them ("Format of Date with length 6 in standard format 6 (not pinned)").
//   - a defined Date (2 January 2022): formats 1 to 7 with Length shorter than, equal to and longer than the text, both signs; format 8;
//   - a closing Date: formats 1, 2, 4 and 7, the same lengths;
//   - 0D: formats 3 to 8;
//   - format 6 on a Date field of a record, on a literal and as a StrSubstNo argument.
// Already pinned elsewhere: formats 1 to 4 of a defined Date (15 January 2024) with Length 3, -3, exact and 30
//   (format-evaluate/format-length/FormatLengthNeighbors.al: Date_Length_OtherFormats). The cells below for formats 1 to 4 use another date
//   and add the longer negative Length. Formats 0 and 9 of a defined or closing Date with a Length, and 0D under formats 0, 1, 2 and 9
//   (datatypes/system/format/FLNDateLengths.Codeunit.al: DefinedDate_Length, DefinedDate_Length_Number, ClosingDate_Length,
//   ClosingDate_Length_Number, UndefinedDate_Length_Number).
// Not covered: a closing Date under formats 3, 5, 6 and 8 (no test pins its text without a Length).
// Expected texts: the text the corpus pins without a Length (types/TestFormatEvaluateTextContracts.al: Format_Date_StandardFormats,
//   Format_Date_Format8_DoesNotExist; types/date-time/Format.al: the '0D fmt' lines; localization/global-language/
//   GlobalLanguageClosingDate.al: ClosingDate_FormatEvaluate_English1033), then the Length rule of FormatLengthDateString.al and
//   FLNDateLengths.Codeunit.al: a shorter Length cuts to the first |Length| characters, a longer positive one pads on the left, a
//   longer negative one keeps the text.
// Values: not observed on a local BC. They follow from the tests above; the corpus CI run of this file is the measurement.
// BC versions: 27.5, 28.5, 29.0

codeunit 93841 "FLN Date Std Lengths"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Standard formats 5 and 6 (text of 6 characters; Format(D, 6, 6) is the reporter's shape).
    [Test]
    procedure DefinedDate_Std5_Std6_Length()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        D: Date;
        SavedLanguage: Integer;
    begin
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        D := 20220102D;
        Observer.Observe('N=5 plain', '[' + Format(D, 0, 5) + ']');
        Observer.Observe('L=3 N=5', F.Date(D, 3, 5));
        Observer.Observe('L=-3 N=5', F.Date(D, -3, 5));
        Observer.Observe('L=6 N=5', F.Date(D, 6, 5));
        Observer.Observe('L=-6 N=5', F.Date(D, -6, 5));
        Observer.Observe('L=10 N=5', F.Date(D, 10, 5));
        Observer.Observe('L=-10 N=5', F.Date(D, -10, 5));
        Observer.Observe('N=6 plain', '[' + Format(D, 0, 6) + ']');
        Observer.Observe('L=3 N=6', F.Date(D, 3, 6));
        Observer.Observe('L=-3 N=6', F.Date(D, -3, 6));
        Observer.Observe('L=6 N=6', F.Date(D, 6, 6));
        Observer.Observe('L=-6 N=6', F.Date(D, -6, 6));
        Observer.Observe('L=10 N=6', F.Date(D, 10, 6));
        Observer.Observe('L=-10 N=6', F.Date(D, -10, 6));
        GlobalLanguage(SavedLanguage);
        Observer.Expect('N=5 plain', '[010222]');
        Observer.Expect('L=3 N=5', '[010]');
        Observer.Expect('L=-3 N=5', '[010]');
        Observer.Expect('L=6 N=5', '[010222]');
        Observer.Expect('L=-6 N=5', '[010222]');
        Observer.Expect('L=10 N=5', '[    010222]');
        Observer.Expect('L=-10 N=5', '[010222]');
        Observer.Expect('N=6 plain', '[220102]');
        Observer.Expect('L=3 N=6', '[220]');
        Observer.Expect('L=-3 N=6', '[220]');
        Observer.Expect('L=6 N=6', '[220102]');
        Observer.Expect('L=-6 N=6', '[220102]');
        Observer.Expect('L=10 N=6', '[    220102]');
        Observer.Expect('L=-10 N=6', '[220102]');
        Observer.Verify();
    end;

    // Standard formats 1, 2 and 3.
    [Test]
    procedure DefinedDate_Std1_Std2_Std3_Length()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        D: Date;
        SavedLanguage: Integer;
    begin
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        D := 20220102D;
        Observer.Observe('N=1 plain', '[' + Format(D, 0, 1) + ']');
        Observer.Observe('L=3 N=1', F.Date(D, 3, 1));
        Observer.Observe('L=-3 N=1', F.Date(D, -3, 1));
        Observer.Observe('L=8 N=1', F.Date(D, 8, 1));
        Observer.Observe('L=-8 N=1', F.Date(D, -8, 1));
        Observer.Observe('L=12 N=1', F.Date(D, 12, 1));
        Observer.Observe('L=-12 N=1', F.Date(D, -12, 1));
        Observer.Observe('N=2 plain', '[' + Format(D, 0, 2) + ']');
        Observer.Observe('L=3 N=2', F.Date(D, 3, 2));
        Observer.Observe('L=-3 N=2', F.Date(D, -3, 2));
        Observer.Observe('L=7 N=2', F.Date(D, 7, 2));
        Observer.Observe('L=-7 N=2', F.Date(D, -7, 2));
        Observer.Observe('L=11 N=2', F.Date(D, 11, 2));
        Observer.Observe('L=-11 N=2', F.Date(D, -11, 2));
        Observer.Observe('N=3 plain', '[' + Format(D, 0, 3) + ']');
        Observer.Observe('L=3 N=3', F.Date(D, 3, 3));
        Observer.Observe('L=-3 N=3', F.Date(D, -3, 3));
        Observer.Observe('L=8 N=3', F.Date(D, 8, 3));
        Observer.Observe('L=-8 N=3', F.Date(D, -8, 3));
        Observer.Observe('L=12 N=3', F.Date(D, 12, 3));
        Observer.Observe('L=-12 N=3', F.Date(D, -12, 3));
        GlobalLanguage(SavedLanguage);
        Observer.Expect('N=1 plain', '[01/02/22]');
        Observer.Expect('L=3 N=1', '[01/]');
        Observer.Expect('L=-3 N=1', '[01/]');
        Observer.Expect('L=8 N=1', '[01/02/22]');
        Observer.Expect('L=-8 N=1', '[01/02/22]');
        Observer.Expect('L=12 N=1', '[    01/02/22]');
        Observer.Expect('L=-12 N=1', '[01/02/22]');
        Observer.Expect('N=2 plain', '[010222D]');
        Observer.Expect('L=3 N=2', '[010]');
        Observer.Expect('L=-3 N=2', '[010]');
        Observer.Expect('L=7 N=2', '[010222D]');
        Observer.Expect('L=-7 N=2', '[010222D]');
        Observer.Expect('L=11 N=2', '[    010222D]');
        Observer.Expect('L=-11 N=2', '[010222D]');
        Observer.Expect('N=3 plain', '[22/01/02]');
        Observer.Expect('L=3 N=3', '[22/]');
        Observer.Expect('L=-3 N=3', '[22/]');
        Observer.Expect('L=8 N=3', '[22/01/02]');
        Observer.Expect('L=-8 N=3', '[22/01/02]');
        Observer.Expect('L=12 N=3', '[    22/01/02]');
        Observer.Expect('L=-12 N=3', '[22/01/02]');
        Observer.Verify();
    end;

    // Standard formats 4 and 7 (month names, GlobalLanguage 1033).
    [Test]
    procedure DefinedDate_Std4_Std7_Length()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        D: Date;
        SavedLanguage: Integer;
    begin
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        D := 20220102D;
        Observer.Observe('N=4 plain', '[' + Format(D, 0, 4) + ']');
        Observer.Observe('L=3 N=4', F.Date(D, 3, 4));
        Observer.Observe('L=-3 N=4', F.Date(D, -3, 4));
        Observer.Observe('L=15 N=4', F.Date(D, 15, 4));
        Observer.Observe('L=-15 N=4', F.Date(D, -15, 4));
        Observer.Observe('L=19 N=4', F.Date(D, 19, 4));
        Observer.Observe('L=-19 N=4', F.Date(D, -19, 4));
        Observer.Observe('N=7 plain', '[' + Format(D, 0, 7) + ']');
        Observer.Observe('L=3 N=7', F.Date(D, 3, 7));
        Observer.Observe('L=-3 N=7', F.Date(D, -3, 7));
        Observer.Observe('L=11 N=7', F.Date(D, 11, 7));
        Observer.Observe('L=-11 N=7', F.Date(D, -11, 7));
        Observer.Observe('L=15 N=7', F.Date(D, 15, 7));
        Observer.Observe('L=-15 N=7', F.Date(D, -15, 7));
        GlobalLanguage(SavedLanguage);
        Observer.Expect('N=4 plain', '[January 2, 2022]');
        Observer.Expect('L=3 N=4', '[Jan]');
        Observer.Expect('L=-3 N=4', '[Jan]');
        Observer.Expect('L=15 N=4', '[January 2, 2022]');
        Observer.Expect('L=-15 N=4', '[January 2, 2022]');
        Observer.Expect('L=19 N=4', '[    January 2, 2022]');
        Observer.Expect('L=-19 N=4', '[January 2, 2022]');
        Observer.Expect('N=7 plain', '[Jan 2, 2022]');
        Observer.Expect('L=3 N=7', '[Jan]');
        Observer.Expect('L=-3 N=7', '[Jan]');
        Observer.Expect('L=11 N=7', '[Jan 2, 2022]');
        Observer.Expect('L=-11 N=7', '[Jan 2, 2022]');
        Observer.Expect('L=15 N=7', '[    Jan 2, 2022]');
        Observer.Expect('L=-15 N=7', '[Jan 2, 2022]');
        Observer.Verify();
    end;

    // Standard format 8 does not exist for a Date: a Length does not change the error.
    [Test]
    procedure DefinedDate_Std8_Length_Error()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        D: Date;
        SavedLanguage: Integer;
    begin
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        D := 20220102D;
        Observer.Observe('L=3 N=8', F.Date(D, 3, 8));
        Observer.Observe('L=-3 N=8', F.Date(D, -3, 8));
        Observer.Observe('L=6 N=8', F.Date(D, 6, 8));
        Observer.Observe('L=-6 N=8', F.Date(D, -6, 8));
        Observer.Observe('L=12 N=8', F.Date(D, 12, 8));
        Observer.Observe('L=-12 N=8', F.Date(D, -12, 8));
        GlobalLanguage(SavedLanguage);
        Observer.Expect('L=3 N=8', 'ERR Standard format number 8 does not exist for the type ''Date''. | InvalidStandardFormat');
        Observer.Expect('L=-3 N=8', 'ERR Standard format number 8 does not exist for the type ''Date''. | InvalidStandardFormat');
        Observer.Expect('L=6 N=8', 'ERR Standard format number 8 does not exist for the type ''Date''. | InvalidStandardFormat');
        Observer.Expect('L=-6 N=8', 'ERR Standard format number 8 does not exist for the type ''Date''. | InvalidStandardFormat');
        Observer.Expect('L=12 N=8', 'ERR Standard format number 8 does not exist for the type ''Date''. | InvalidStandardFormat');
        Observer.Expect('L=-12 N=8', 'ERR Standard format number 8 does not exist for the type ''Date''. | InvalidStandardFormat');
        Observer.Verify();
    end;

    // A closing date, standard formats 1 and 2.
    [Test]
    procedure ClosingDate_Std1_Std2_Length()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        D: Date;
        SavedLanguage: Integer;
    begin
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        D := ClosingDate(20220102D);
        Observer.Observe('C N=1 plain', '[' + Format(D, 0, 1) + ']');
        Observer.Observe('C L=3 N=1', F.Date(D, 3, 1));
        Observer.Observe('C L=-3 N=1', F.Date(D, -3, 1));
        Observer.Observe('C L=9 N=1', F.Date(D, 9, 1));
        Observer.Observe('C L=-9 N=1', F.Date(D, -9, 1));
        Observer.Observe('C L=13 N=1', F.Date(D, 13, 1));
        Observer.Observe('C L=-13 N=1', F.Date(D, -13, 1));
        Observer.Observe('C N=2 plain', '[' + Format(D, 0, 2) + ']');
        Observer.Observe('C L=3 N=2', F.Date(D, 3, 2));
        Observer.Observe('C L=-3 N=2', F.Date(D, -3, 2));
        Observer.Observe('C L=8 N=2', F.Date(D, 8, 2));
        Observer.Observe('C L=-8 N=2', F.Date(D, -8, 2));
        Observer.Observe('C L=12 N=2', F.Date(D, 12, 2));
        Observer.Observe('C L=-12 N=2', F.Date(D, -12, 2));
        GlobalLanguage(SavedLanguage);
        Observer.Expect('C N=1 plain', '[C01/02/22]');
        Observer.Expect('C L=3 N=1', '[C01]');
        Observer.Expect('C L=-3 N=1', '[C01]');
        Observer.Expect('C L=9 N=1', '[C01/02/22]');
        Observer.Expect('C L=-9 N=1', '[C01/02/22]');
        Observer.Expect('C L=13 N=1', '[    C01/02/22]');
        Observer.Expect('C L=-13 N=1', '[C01/02/22]');
        Observer.Expect('C N=2 plain', '[010222CD]');
        Observer.Expect('C L=3 N=2', '[010]');
        Observer.Expect('C L=-3 N=2', '[010]');
        Observer.Expect('C L=8 N=2', '[010222CD]');
        Observer.Expect('C L=-8 N=2', '[010222CD]');
        Observer.Expect('C L=12 N=2', '[    010222CD]');
        Observer.Expect('C L=-12 N=2', '[010222CD]');
        Observer.Verify();
    end;

    // A closing date, standard formats 4 (the letter stands before the day) and 7 (no letter).
    [Test]
    procedure ClosingDate_Std4_Std7_Length()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        D: Date;
        SavedLanguage: Integer;
    begin
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        D := ClosingDate(20220102D);
        Observer.Observe('C N=4 plain', '[' + Format(D, 0, 4) + ']');
        Observer.Observe('C L=3 N=4', F.Date(D, 3, 4));
        Observer.Observe('C L=-3 N=4', F.Date(D, -3, 4));
        Observer.Observe('C L=16 N=4', F.Date(D, 16, 4));
        Observer.Observe('C L=-16 N=4', F.Date(D, -16, 4));
        Observer.Observe('C L=20 N=4', F.Date(D, 20, 4));
        Observer.Observe('C L=-20 N=4', F.Date(D, -20, 4));
        Observer.Observe('C N=7 plain', '[' + Format(D, 0, 7) + ']');
        Observer.Observe('C L=3 N=7', F.Date(D, 3, 7));
        Observer.Observe('C L=-3 N=7', F.Date(D, -3, 7));
        Observer.Observe('C L=11 N=7', F.Date(D, 11, 7));
        Observer.Observe('C L=-11 N=7', F.Date(D, -11, 7));
        Observer.Observe('C L=15 N=7', F.Date(D, 15, 7));
        Observer.Observe('C L=-15 N=7', F.Date(D, -15, 7));
        GlobalLanguage(SavedLanguage);
        Observer.Expect('C N=4 plain', '[January C2, 2022]');
        Observer.Expect('C L=3 N=4', '[Jan]');
        Observer.Expect('C L=-3 N=4', '[Jan]');
        Observer.Expect('C L=16 N=4', '[January C2, 2022]');
        Observer.Expect('C L=-16 N=4', '[January C2, 2022]');
        Observer.Expect('C L=20 N=4', '[    January C2, 2022]');
        Observer.Expect('C L=-20 N=4', '[January C2, 2022]');
        Observer.Expect('C N=7 plain', '[Jan 2, 2022]');
        Observer.Expect('C L=3 N=7', '[Jan]');
        Observer.Expect('C L=-3 N=7', '[Jan]');
        Observer.Expect('C L=11 N=7', '[Jan 2, 2022]');
        Observer.Expect('C L=-11 N=7', '[Jan 2, 2022]');
        Observer.Expect('C L=15 N=7', '[    Jan 2, 2022]');
        Observer.Expect('C L=-15 N=7', '[Jan 2, 2022]');
        Observer.Verify();
    end;

    // 0D under the standard formats no test measured with a Length. Format(0D, 0, 8) gives no error.
    [Test]
    procedure UndefinedDate_Std3_To_Std8_Length()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        D: Date;
        SavedLanguage: Integer;
    begin
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        D := 0D;
        Observer.Observe('0D N=3 plain', '[' + Format(D, 0, 3) + ']');
        Observer.Observe('0D L=3 N=3', F.Date(D, 3, 3));
        Observer.Observe('0D L=-3 N=3', F.Date(D, -3, 3));
        Observer.Observe('0D L=12 N=3', F.Date(D, 12, 3));
        Observer.Observe('0D N=4 plain', '[' + Format(D, 0, 4) + ']');
        Observer.Observe('0D L=3 N=4', F.Date(D, 3, 4));
        Observer.Observe('0D L=-3 N=4', F.Date(D, -3, 4));
        Observer.Observe('0D L=12 N=4', F.Date(D, 12, 4));
        Observer.Observe('0D N=5 plain', '[' + Format(D, 0, 5) + ']');
        Observer.Observe('0D L=3 N=5', F.Date(D, 3, 5));
        Observer.Observe('0D L=-3 N=5', F.Date(D, -3, 5));
        Observer.Observe('0D L=12 N=5', F.Date(D, 12, 5));
        Observer.Observe('0D N=6 plain', '[' + Format(D, 0, 6) + ']');
        Observer.Observe('0D L=3 N=6', F.Date(D, 3, 6));
        Observer.Observe('0D L=-3 N=6', F.Date(D, -3, 6));
        Observer.Observe('0D L=12 N=6', F.Date(D, 12, 6));
        Observer.Observe('0D N=7 plain', '[' + Format(D, 0, 7) + ']');
        Observer.Observe('0D L=3 N=7', F.Date(D, 3, 7));
        Observer.Observe('0D L=-3 N=7', F.Date(D, -3, 7));
        Observer.Observe('0D L=12 N=7', F.Date(D, 12, 7));
        Observer.Observe('0D N=8 plain', '[' + Format(D, 0, 8) + ']');
        Observer.Observe('0D L=3 N=8', F.Date(D, 3, 8));
        Observer.Observe('0D L=-3 N=8', F.Date(D, -3, 8));
        Observer.Observe('0D L=12 N=8', F.Date(D, 12, 8));
        GlobalLanguage(SavedLanguage);
        Observer.Expect('0D N=3 plain', '[]');
        Observer.Expect('0D L=3 N=3', '[   ]');
        Observer.Expect('0D L=-3 N=3', '[]');
        Observer.Expect('0D L=12 N=3', '[            ]');
        Observer.Expect('0D N=4 plain', '[]');
        Observer.Expect('0D L=3 N=4', '[   ]');
        Observer.Expect('0D L=-3 N=4', '[]');
        Observer.Expect('0D L=12 N=4', '[            ]');
        Observer.Expect('0D N=5 plain', '[]');
        Observer.Expect('0D L=3 N=5', '[   ]');
        Observer.Expect('0D L=-3 N=5', '[]');
        Observer.Expect('0D L=12 N=5', '[            ]');
        Observer.Expect('0D N=6 plain', '[]');
        Observer.Expect('0D L=3 N=6', '[   ]');
        Observer.Expect('0D L=-3 N=6', '[]');
        Observer.Expect('0D L=12 N=6', '[            ]');
        Observer.Expect('0D N=7 plain', '[]');
        Observer.Expect('0D L=3 N=7', '[   ]');
        Observer.Expect('0D L=-3 N=7', '[]');
        Observer.Expect('0D L=12 N=7', '[            ]');
        Observer.Expect('0D N=8 plain', '[]');
        Observer.Expect('0D L=3 N=8', '[   ]');
        Observer.Expect('0D L=-3 N=8', '[]');
        Observer.Expect('0D L=12 N=8', '[            ]');
        Observer.Verify();
    end;

    // The caller's shape: the value is a Date field of a record, also as a StrSubstNo argument.
    [Test]
    procedure DateField_And_StrSubstNo_Std6_Length()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        Row: Record "FLN Date Row";
        D: Date;
        SavedLanguage: Integer;
    begin
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        D := 20220102D;
        Row."Doc Date" := D;
        Observer.Observe('field N=6 plain', '[' + Format(Row."Doc Date", 0, 6) + ']');
        Observer.Observe('field L=3 N=6', '[' + Format(Row."Doc Date", 3, 6) + ']');
        Observer.Observe('field L=-3 N=6', '[' + Format(Row."Doc Date", -3, 6) + ']');
        Observer.Observe('field L=6 N=6', '[' + Format(Row."Doc Date", 6, 6) + ']');
        Observer.Observe('field L=-6 N=6', '[' + Format(Row."Doc Date", -6, 6) + ']');
        Observer.Observe('field L=10 N=6', '[' + Format(Row."Doc Date", 10, 6) + ']');
        Observer.Observe('field L=-10 N=6', '[' + Format(Row."Doc Date", -10, 6) + ']');
        Observer.Observe('field L=4 N=6', '[' + Format(Row."Doc Date", 4, 6) + ']');
        Observer.Observe('field L=-4 N=6', '[' + Format(Row."Doc Date", -4, 6) + ']');
        Observer.Observe('literal L=6 N=6', '[' + Format(20220102D, 6, 6) + ']');
        // StrSubstNo gets the finished text of Format: these cells only show that the substitution keeps the padding.
        Observer.Observe('StrSubstNo field L=6 N=6', StrSubstNo('[%1]', Format(Row."Doc Date", 6, 6)));
        Observer.Observe('StrSubstNo variable L=6 N=6', StrSubstNo('[%1]', Format(D, 6, 6)));
        Observer.Observe('StrSubstNo field L=-6 N=6', StrSubstNo('[%1]', Format(Row."Doc Date", -6, 6)));
        Observer.Observe('StrSubstNo variable L=-6 N=6', StrSubstNo('[%1]', Format(D, -6, 6)));
        Observer.Observe('StrSubstNo field L=4 N=6', StrSubstNo('[%1]', Format(Row."Doc Date", 4, 6)));
        Observer.Observe('StrSubstNo variable L=4 N=6', StrSubstNo('[%1]', Format(D, 4, 6)));
        Observer.Observe('StrSubstNo field L=10 N=6', StrSubstNo('[%1]', Format(Row."Doc Date", 10, 6)));
        Observer.Observe('StrSubstNo variable L=10 N=6', StrSubstNo('[%1]', Format(D, 10, 6)));
        Observer.Observe('StrSubstNo field L=-10 N=6', StrSubstNo('[%1]', Format(Row."Doc Date", -10, 6)));
        Observer.Observe('StrSubstNo variable L=-10 N=6', StrSubstNo('[%1]', Format(D, -10, 6)));
        GlobalLanguage(SavedLanguage);
        Observer.Expect('field N=6 plain', '[220102]');
        Observer.Expect('field L=3 N=6', '[220]');
        Observer.Expect('field L=-3 N=6', '[220]');
        Observer.Expect('field L=6 N=6', '[220102]');
        Observer.Expect('field L=-6 N=6', '[220102]');
        Observer.Expect('field L=10 N=6', '[    220102]');
        Observer.Expect('field L=-10 N=6', '[220102]');
        Observer.Expect('field L=4 N=6', '[2201]');
        Observer.Expect('field L=-4 N=6', '[2201]');
        Observer.Expect('literal L=6 N=6', '[220102]');
        Observer.Expect('StrSubstNo field L=6 N=6', '[220102]');
        Observer.Expect('StrSubstNo variable L=6 N=6', '[220102]');
        Observer.Expect('StrSubstNo field L=-6 N=6', '[220102]');
        Observer.Expect('StrSubstNo variable L=-6 N=6', '[220102]');
        Observer.Expect('StrSubstNo field L=4 N=6', '[2201]');
        Observer.Expect('StrSubstNo variable L=4 N=6', '[2201]');
        Observer.Expect('StrSubstNo field L=10 N=6', '[    220102]');
        Observer.Expect('StrSubstNo variable L=10 N=6', '[    220102]');
        Observer.Expect('StrSubstNo field L=-10 N=6', '[220102]');
        Observer.Expect('StrSubstNo variable L=-10 N=6', '[220102]');
        Observer.Verify();
    end;

    // A blank Date field under standard format 6.
    // StrSubstNo gets the finished text of Format: the StrSubstNo cells only show that the substitution keeps the padding.
    [Test]
    procedure UndefinedDateField_Std6_Length()
    var
        Observer: Codeunit "Probe Observer";
        F: Codeunit "FLN Fmt";
        Row: Record "FLN Date Row";
        SavedLanguage: Integer;
    begin
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Observer.Observe('0D field L=3 N=6', '[' + Format(Row."Doc Date", 3, 6) + ']');
        Observer.Observe('0D field StrSubstNo L=3 N=6', StrSubstNo('[%1]', Format(Row."Doc Date", 3, 6)));
        Observer.Observe('0D field L=-3 N=6', '[' + Format(Row."Doc Date", -3, 6) + ']');
        Observer.Observe('0D field StrSubstNo L=-3 N=6', StrSubstNo('[%1]', Format(Row."Doc Date", -3, 6)));
        Observer.Observe('0D field L=6 N=6', '[' + Format(Row."Doc Date", 6, 6) + ']');
        Observer.Observe('0D field StrSubstNo L=6 N=6', StrSubstNo('[%1]', Format(Row."Doc Date", 6, 6)));
        Observer.Observe('0D field L=-6 N=6', '[' + Format(Row."Doc Date", -6, 6) + ']');
        Observer.Observe('0D field StrSubstNo L=-6 N=6', StrSubstNo('[%1]', Format(Row."Doc Date", -6, 6)));
        Observer.Observe('0D field L=10 N=6', '[' + Format(Row."Doc Date", 10, 6) + ']');
        Observer.Observe('0D field StrSubstNo L=10 N=6', StrSubstNo('[%1]', Format(Row."Doc Date", 10, 6)));
        Observer.Observe('0D field L=-10 N=6', '[' + Format(Row."Doc Date", -10, 6) + ']');
        Observer.Observe('0D field StrSubstNo L=-10 N=6', StrSubstNo('[%1]', Format(Row."Doc Date", -10, 6)));
        GlobalLanguage(SavedLanguage);
        Observer.Expect('0D field L=3 N=6', '[   ]');
        Observer.Expect('0D field StrSubstNo L=3 N=6', '[   ]');
        Observer.Expect('0D field L=-3 N=6', '[]');
        Observer.Expect('0D field StrSubstNo L=-3 N=6', '[]');
        Observer.Expect('0D field L=6 N=6', '[      ]');
        Observer.Expect('0D field StrSubstNo L=6 N=6', '[      ]');
        Observer.Expect('0D field L=-6 N=6', '[]');
        Observer.Expect('0D field StrSubstNo L=-6 N=6', '[]');
        Observer.Expect('0D field L=10 N=6', '[          ]');
        Observer.Expect('0D field StrSubstNo L=10 N=6', '[          ]');
        Observer.Expect('0D field L=-10 N=6', '[]');
        Observer.Expect('0D field StrSubstNo L=-10 N=6', '[]');
        Observer.Verify();
    end;
}
