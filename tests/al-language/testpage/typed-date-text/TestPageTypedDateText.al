// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160)
// Area: a text given to TestPage SetValue (or Value :=) on a DateTime or a Date control, and what the control then holds.
//   Cells: years of one to five digits, two-digit years 00 to 99, 12-hour and 24-hour times, seconds, no time, other separators, ISO dates,
//   the words t, today, w and workdate, days and months that do not exist, the empty text; controls bound to a page variable, to a
//   table field on a card, on a list and on a page part, on a page without a source table and on a request page; a Date control with
//   ClosingDates; a Text, a Code, a typed value and a Variant given to SetValue; GlobalLanguage 1033 and 1031.
// Facts:
//   - A year of one or two digits is 20xx below 50 and 19xx from 50 on, for a DateTime and a Date control. A year of three or four
//     digits is taken as written and shown with four digits (0027); year 0 and a longer year are refused.
//   - A date without a time is its midnight. 24-hour times are read, and seconds are stored although the control does not show them.
//   - A refused text raises TestValidation: "The date is not valid." for a time without a date, for an hour 13 to 23 with PM and for
//     2027/02/04, and "The value ... can't be evaluated into type DateTime." for the others here.
//   - The error names an entry of up to 19 characters whole and one of 20 to 24 by its first and last 8 characters.
//   - AssertEquals compares with the text the control shows, not with the text that was typed.
//   - A Variant that holds a Text or a Code is not read as typed text: every text tried is refused with Evaluate:Conversion.
//   - Under GlobalLanguage 1031 the same texts are read, month first; the refusal is in German.
// More texts (words, other digit groups, a Date control): TestPageTypedDateTextMore.al.
// Existing pins: pages/controls/W2ValueControls.al (Date control: ISO text and the session's own format of six years),
//   types/TestFormatEvaluateTextContracts.al (the century rule of Evaluate into a Date).
// Not measured: other GlobalLanguages; under 1031 only the texts of its test.
// Probe: written against BC 28.5; the values were observed on BC and converted, never typed by hand.
// BC versions: 27.5+

// local object: the type, binding and ClosingDates property of these controls are under test
table 79167 "TP DateTime Text Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dt; DateTime) { }
        field(3; Dat; Date) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 79168 "TP DateTime Text Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "TP DateTime Text Row";

    layout
    {
        area(Content)
        {
            field(DtVarCtl; DtVar)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Stored := Local(DtVar);
                end;
            }
            field(DateVarCtl; DateVar)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Stored := Format(DateVar, 0, 9);
                end;
            }
            field(ClosingCtl; ClosingVar)
            {
                ApplicationArea = All;
                ClosingDates = true;

                trigger OnValidate()
                begin
                    Stored := Format(ClosingVar, 0, 9) + ' ' + Format(ClosingVar = ClosingDate(ClosingVar));
                end;
            }
            field(StoredCtl; Stored)
            {
                ApplicationArea = All;
            }
            field(DtCtl; Rec.Dt)
            {
                ApplicationArea = All;
            }
            field(DatCtl; Rec.Dat)
            {
                ApplicationArea = All;
            }
        }
    }

    var
        DtVar: DateTime;
        DateVar: Date;
        ClosingVar: Date;
        Stored: Text;

    local procedure Local(Value: DateTime): Text
    begin
        if Value = 0DT then
            exit('0DT');
        exit(Format(DT2Date(Value), 0, 9) + ' ' + Format(DT2Time(Value), 0, 9));
    end;
}

page 79169 "TP DateTime Text List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "TP DateTime Text Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id)
                {
                    ApplicationArea = All;
                }
                field(DtCtl; Rec.Dt)
                {
                    ApplicationArea = All;
                }
                field(DatCtl; Rec.Dat)
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}

report 79170 "TP DateTime Text Request"
{
    ProcessingOnly = true;
    ApplicationArea = All;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(DtVarCtl; DtVar)
                {
                    ApplicationArea = All;
                }
                field(DateVarCtl; DateVar)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        DtVar: DateTime;
        DateVar: Date;
}

page 79173 "TP DateTime Text Dialog"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(DtVarCtl; DtVar)
            {
                ApplicationArea = All;
            }
            field(DateVarCtl; DateVar)
            {
                ApplicationArea = All;
            }
        }
    }

    var
        DtVar: DateTime;
        DateVar: Date;
}

page 79174 "TP DateTime Text Part"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "TP DateTime Text Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DtCtl; Rec.Dt)
                {
                    ApplicationArea = All;
                }
                field(DatCtl; Rec.Dat)
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}

page 79175 "TP DateTime Text Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "TP DateTime Text Part")
            {
                ApplicationArea = All;
            }
        }
    }
}

codeunit 79171 "TP DateTime Text Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        RequestText: Text;

    [Test]
    procedure DateTimeControl_SetValue_TwoDigitYear00To30_Is20xx()
    begin
        Initialize();
        TryVar('02/04/00 05:06 PM');
        TryVar('02/04/01 05:06 PM');
        TryVar('02/04/27 05:06 PM');
        TryVar('02/04/29 05:06 PM');
        TryVar('02/04/30 05:06 PM');
        Observer.Expect('02/04/00 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/00 05:06 PM|value', '2/4/2000 5:06 PM');
        Observer.Expect('02/04/00 05:06 PM|stored', '2000-02-04 17:06:00');
        Observer.Expect('02/04/01 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/01 05:06 PM|value', '2/4/2001 5:06 PM');
        Observer.Expect('02/04/01 05:06 PM|stored', '2001-02-04 17:06:00');
        Observer.Expect('02/04/27 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/27 05:06 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 05:06 PM|stored', '2027-02-04 17:06:00');
        Observer.Expect('02/04/29 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/29 05:06 PM|value', '2/4/2029 5:06 PM');
        Observer.Expect('02/04/29 05:06 PM|stored', '2029-02-04 17:06:00');
        Observer.Expect('02/04/30 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/30 05:06 PM|value', '2/4/2030 5:06 PM');
        Observer.Expect('02/04/30 05:06 PM|stored', '2030-02-04 17:06:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_TwoDigitYear31To99_TurnsTo19xxAt50()
    begin
        Initialize();
        TryVar('02/04/31 05:06 PM');
        TryVar('02/04/32 05:06 PM');
        TryVar('02/04/49 05:06 PM');
        TryVar('02/04/50 05:06 PM');
        TryVar('02/04/75 05:06 PM');
        TryVar('02/04/99 05:06 PM');
        Observer.Expect('02/04/31 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/31 05:06 PM|value', '2/4/2031 5:06 PM');
        Observer.Expect('02/04/31 05:06 PM|stored', '2031-02-04 17:06:00');
        Observer.Expect('02/04/32 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/32 05:06 PM|value', '2/4/2032 5:06 PM');
        Observer.Expect('02/04/32 05:06 PM|stored', '2032-02-04 17:06:00');
        Observer.Expect('02/04/49 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/49 05:06 PM|value', '2/4/2049 5:06 PM');
        Observer.Expect('02/04/49 05:06 PM|stored', '2049-02-04 17:06:00');
        Observer.Expect('02/04/50 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/50 05:06 PM|value', '2/4/1950 5:06 PM');
        Observer.Expect('02/04/50 05:06 PM|stored', '1950-02-04 17:06:00');
        Observer.Expect('02/04/75 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/75 05:06 PM|value', '2/4/1975 5:06 PM');
        Observer.Expect('02/04/75 05:06 PM|stored', '1975-02-04 17:06:00');
        Observer.Expect('02/04/99 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/99 05:06 PM|value', '2/4/1999 5:06 PM');
        Observer.Expect('02/04/99 05:06 PM|stored', '1999-02-04 17:06:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_YearOfOneDigitIs20xx_OfThreeDigitsAsWritten()
    begin
        Initialize();
        TryVar('02/04/7 05:06 PM');
        TryVar('02/04/027 05:06 PM');
        TryVar('02/04/127 05:06 PM');
        TryVar('02/04/999 05:06 PM');
        Observer.Expect('02/04/7 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/7 05:06 PM|value', '2/4/2007 5:06 PM');
        Observer.Expect('02/04/7 05:06 PM|stored', '2007-02-04 17:06:00');
        Observer.Expect('02/04/027 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/027 05:06 PM|value', '2/4/0027 5:06 PM');
        Observer.Expect('02/04/027 05:06 PM|stored', '0027-02-04 17:06:00');
        Observer.Expect('02/04/127 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/127 05:06 PM|value', '2/4/0127 5:06 PM');
        Observer.Expect('02/04/127 05:06 PM|stored', '0127-02-04 17:06:00');
        Observer.Expect('02/04/999 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/999 05:06 PM|value', '2/4/0999 5:06 PM');
        Observer.Expect('02/04/999 05:06 PM|stored', '0999-02-04 17:06:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_YearOfFourDigitsAsWritten_OfFiveRefused()
    begin
        Initialize();
        TryVar('02/04/0027 05:06 PM');
        TryVar('02/04/1752 05:06 PM');
        TryVar('02/04/1753 05:06 PM');
        TryVar('02/04/1754 05:06 PM');
        TryVar('02/04/2027 05:06 PM');
        TryVar('02/04/9999 05:06 PM');
        TryVar('02/04/12027 05:06 PM');
        Observer.Expect('02/04/0027 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/0027 05:06 PM|value', '2/4/0027 5:06 PM');
        Observer.Expect('02/04/0027 05:06 PM|stored', '0027-02-04 17:06:00');
        Observer.Expect('02/04/1752 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/1752 05:06 PM|value', '2/4/1752 5:06 PM');
        Observer.Expect('02/04/1752 05:06 PM|stored', '1752-02-04 17:06:00');
        Observer.Expect('02/04/1753 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/1753 05:06 PM|value', '2/4/1753 5:06 PM');
        Observer.Expect('02/04/1753 05:06 PM|stored', '1753-02-04 17:06:00');
        Observer.Expect('02/04/1754 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/1754 05:06 PM|value', '2/4/1754 5:06 PM');
        Observer.Expect('02/04/1754 05:06 PM|stored', '1754-02-04 17:06:00');
        Observer.Expect('02/04/2027 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/2027 05:06 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/2027 05:06 PM|stored', '2027-02-04 17:06:00');
        Observer.Expect('02/04/9999 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/9999 05:06 PM|value', '2/4/9999 5:06 PM');
        Observer.Expect('02/04/9999 05:06 PM|stored', '9999-02-04 17:06:00');
        Observer.Expect('02/04/12027 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/12...05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/04/12027 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/12027 05:06 PM|code', 'TestValidation');
        Observer.Expect('02/04/12027 05:06 PM|value', '');
        Observer.Expect('02/04/12027 05:06 PM|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_LeadingZerosAndBlanks_Accepted()
    begin
        Initialize();
        TryVar('2/4/27 5:06 PM');
        TryVar(' 02/04/27 05:06 PM ');
        TryVar('02/04/27  05:06 PM');
        Observer.Expect('2/4/27 5:06 PM|ok', 'Yes');
        Observer.Expect('2/4/27 5:06 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('2/4/27 5:06 PM|stored', '2027-02-04 17:06:00');
        Observer.Expect(' 02/04/27 05:06 PM |ok', 'Yes');
        Observer.Expect(' 02/04/27 05:06 PM |value', '2/4/2027 5:06 PM');
        Observer.Expect(' 02/04/27 05:06 PM |stored', '2027-02-04 17:06:00');
        Observer.Expect('02/04/27  05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/27  05:06 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27  05:06 PM|stored', '2027-02-04 17:06:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_TwoDigitYear24HourTime_AcceptedBelow24()
    begin
        Initialize();
        TryVar('02/04/27 17:06');
        TryVar('02/04/27 17:06:07');
        TryVar('02/04/27 05:06');
        TryVar('02/04/27 00:06');
        TryVar('02/04/27 25:00');
        TryVar('02/04/27 24:00');
        Observer.Expect('02/04/27 17:06|ok', 'Yes');
        Observer.Expect('02/04/27 17:06|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 17:06|stored', '2027-02-04 17:06:00');
        Observer.Expect('02/04/27 17:06:07|ok', 'Yes');
        Observer.Expect('02/04/27 17:06:07|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 17:06:07|stored', '2027-02-04 17:06:07');
        Observer.Expect('02/04/27 05:06|ok', 'Yes');
        Observer.Expect('02/04/27 05:06|value', '2/4/2027 5:06 AM');
        Observer.Expect('02/04/27 05:06|stored', '2027-02-04 05:06:00');
        Observer.Expect('02/04/27 00:06|ok', 'Yes');
        Observer.Expect('02/04/27 00:06|value', '2/4/2027 12:06 AM');
        Observer.Expect('02/04/27 00:06|stored', '2027-02-04 00:06:00');
        Observer.Expect('02/04/27 25:00|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/27 25:00'' is not an acceptable value for ''DtVarCtl''. The value "02/04/27 25:00" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/27 25:00|code', 'TestValidation');
        Observer.Expect('02/04/27 25:00|value', '');
        Observer.Expect('02/04/27 25:00|stored', '');
        Observer.Expect('02/04/27 24:00|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/27 24:00'' is not an acceptable value for ''DtVarCtl''. The value "02/04/27 24:00" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/27 24:00|code', 'TestValidation');
        Observer.Expect('02/04/27 24:00|value', '');
        Observer.Expect('02/04/27 24:00|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_TimeWithSeconds_StoresThem()
    begin
        Initialize();
        TryVar('02/04/27 05:06:07 PM');
        TryVar('02/04/27 05:06:07.123 PM');
        TryVar('02/04/27 05:60 PM');
        TryVar('02/04/27 05:06:60 PM');
        Observer.Expect('02/04/27 05:06:07 PM|ok', 'Yes');
        Observer.Expect('02/04/27 05:06:07 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 05:06:07 PM|stored', '2027-02-04 17:06:07');
        Observer.Expect('02/04/27 05:06:07.123 PM|ok', 'Yes');
        Observer.Expect('02/04/27 05:06:07.123 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 05:06:07.123 PM|stored', '2027-02-04 17:06:07.123');
        Observer.Expect('02/04/27 05:60 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/27 05:60 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/04/27 05:60 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/27 05:60 PM|code', 'TestValidation');
        Observer.Expect('02/04/27 05:60 PM|value', '');
        Observer.Expect('02/04/27 05:60 PM|stored', '');
        Observer.Expect('02/04/27 05:06:60 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/27...06:60 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/04/27 05:06:60 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/27 05:06:60 PM|code', 'TestValidation');
        Observer.Expect('02/04/27 05:06:60 PM|value', '');
        Observer.Expect('02/04/27 05:06:60 PM|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_AmPmSpellings_Accepted()
    begin
        Initialize();
        TryVar('02/04/27 5:06 pm');
        TryVar('02/04/27 5:06PM');
        TryVar('02/04/27 12:00 AM');
        TryVar('02/04/27 12:00 PM');
        Observer.Expect('02/04/27 5:06 pm|ok', 'Yes');
        Observer.Expect('02/04/27 5:06 pm|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 5:06 pm|stored', '2027-02-04 17:06:00');
        Observer.Expect('02/04/27 5:06PM|ok', 'Yes');
        Observer.Expect('02/04/27 5:06PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 5:06PM|stored', '2027-02-04 17:06:00');
        Observer.Expect('02/04/27 12:00 AM|ok', 'Yes');
        Observer.Expect('02/04/27 12:00 AM|value', '2/4/2027 12:00 AM');
        Observer.Expect('02/04/27 12:00 AM|stored', '2027-02-04 00:00:00');
        Observer.Expect('02/04/27 12:00 PM|ok', 'Yes');
        Observer.Expect('02/04/27 12:00 PM|value', '2/4/2027 12:00 PM');
        Observer.Expect('02/04/27 12:00 PM|stored', '2027-02-04 12:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_AmPmWithHour0Accepted_WithHour13Refused()
    begin
        Initialize();
        TryVar('02/04/27 13:00 PM');
        TryVar('02/04/27 0:30 AM');
        TryVar('02/04/27 13:00 AM');
        TryVar('02/04/27 0:30 PM');
        Observer.Expect('02/04/27 13:00 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/27 13:00 PM'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('02/04/27 13:00 PM|code', 'TestValidation');
        Observer.Expect('02/04/27 13:00 PM|value', '');
        Observer.Expect('02/04/27 13:00 PM|stored', '');
        Observer.Expect('02/04/27 0:30 AM|ok', 'Yes');
        Observer.Expect('02/04/27 0:30 AM|value', '2/4/2027 12:30 AM');
        Observer.Expect('02/04/27 0:30 AM|stored', '2027-02-04 00:30:00');
        Observer.Expect('02/04/27 13:00 AM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/27 13:00 AM'' is not an acceptable value for ''DtVarCtl''. The value "02/04/27 13:00 AM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/27 13:00 AM|code', 'TestValidation');
        Observer.Expect('02/04/27 13:00 AM|value', '');
        Observer.Expect('02/04/27 13:00 AM|stored', '');
        Observer.Expect('02/04/27 0:30 PM|ok', 'Yes');
        Observer.Expect('02/04/27 0:30 PM|value', '2/4/2027 12:30 PM');
        Observer.Expect('02/04/27 0:30 PM|stored', '2027-02-04 12:30:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_DateWithoutTime_IsMidnight()
    begin
        Initialize();
        TryVar('02/04/27');
        TryVar('02/04/2027');
        TryVar('2/4/27');
        TryVar('02/04/31');
        Observer.Expect('02/04/27|ok', 'Yes');
        Observer.Expect('02/04/27|value', '2/4/2027 12:00 AM');
        Observer.Expect('02/04/27|stored', '2027-02-04 00:00:00');
        Observer.Expect('02/04/2027|ok', 'Yes');
        Observer.Expect('02/04/2027|value', '2/4/2027 12:00 AM');
        Observer.Expect('02/04/2027|stored', '2027-02-04 00:00:00');
        Observer.Expect('2/4/27|ok', 'Yes');
        Observer.Expect('2/4/27|value', '2/4/2027 12:00 AM');
        Observer.Expect('2/4/27|stored', '2027-02-04 00:00:00');
        Observer.Expect('02/04/31|ok', 'Yes');
        Observer.Expect('02/04/31|value', '2/4/2031 12:00 AM');
        Observer.Expect('02/04/31|stored', '2031-02-04 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_OtherDateSeparators_Accepted()
    begin
        Initialize();
        TryVar('02-04-27 05:06 PM');
        TryVar('02.04.27 05:06 PM');
        Observer.Expect('02-04-27 05:06 PM|ok', 'Yes');
        Observer.Expect('02-04-27 05:06 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('02-04-27 05:06 PM|stored', '2027-02-04 17:06:00');
        Observer.Expect('02.04.27 05:06 PM|ok', 'Yes');
        Observer.Expect('02.04.27 05:06 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('02.04.27 05:06 PM|stored', '2027-02-04 17:06:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_YearFirst_OnlyIsoAccepted()
    begin
        Initialize();
        TryVar('2027-02-04');
        TryVar('2027-02-04 17:06');
        TryVar('2027-02-04 05:06 PM');
        TryVar('27-02-04 05:06 PM');
        TryVar('2027/02/04 05:06 PM');
        Observer.Expect('2027-02-04|ok', 'Yes');
        Observer.Expect('2027-02-04|value', '2/4/2027 12:00 AM');
        Observer.Expect('2027-02-04|stored', '2027-02-04 00:00:00');
        Observer.Expect('2027-02-04 17:06|ok', 'Yes');
        Observer.Expect('2027-02-04 17:06|value', '2/4/2027 5:06 PM');
        Observer.Expect('2027-02-04 17:06|stored', '2027-02-04 17:06:00');
        Observer.Expect('2027-02-04 05:06 PM|ok', 'Yes');
        Observer.Expect('2027-02-04 05:06 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('2027-02-04 05:06 PM|stored', '2027-02-04 17:06:00');
        Observer.Expect('27-02-04 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''27-02-04 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "27-02-04 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('27-02-04 05:06 PM|code', 'TestValidation');
        Observer.Expect('27-02-04 05:06 PM|value', '');
        Observer.Expect('27-02-04 05:06 PM|stored', '');
        Observer.Expect('2027/02/04 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''2027/02/04 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('2027/02/04 05:06 PM|code', 'TestValidation');
        Observer.Expect('2027/02/04 05:06 PM|value', '');
        Observer.Expect('2027/02/04 05:06 PM|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_TwoDigitYearDayThatDoesNotExist_Refused()
    begin
        Initialize();
        TryVar('02/30/27 05:06 PM');
        TryVar('02/29/27 05:06 PM');
        TryVar('04/31/27 05:06 PM');
        TryVar('02/32/27 05:06 PM');
        TryVar('02/00/27 05:06 PM');
        Observer.Expect('02/30/27 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30/27 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/30/27 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30/27 05:06 PM|code', 'TestValidation');
        Observer.Expect('02/30/27 05:06 PM|value', '');
        Observer.Expect('02/30/27 05:06 PM|stored', '');
        Observer.Expect('02/29/27 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/29/27 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/29/27 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/29/27 05:06 PM|code', 'TestValidation');
        Observer.Expect('02/29/27 05:06 PM|value', '');
        Observer.Expect('02/29/27 05:06 PM|stored', '');
        Observer.Expect('04/31/27 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''04/31/27 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "04/31/27 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('04/31/27 05:06 PM|code', 'TestValidation');
        Observer.Expect('04/31/27 05:06 PM|value', '');
        Observer.Expect('04/31/27 05:06 PM|stored', '');
        Observer.Expect('02/32/27 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/32/27 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/32/27 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/32/27 05:06 PM|code', 'TestValidation');
        Observer.Expect('02/32/27 05:06 PM|value', '');
        Observer.Expect('02/32/27 05:06 PM|stored', '');
        Observer.Expect('02/00/27 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/00/27 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/00/27 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/00/27 05:06 PM|code', 'TestValidation');
        Observer.Expect('02/00/27 05:06 PM|value', '');
        Observer.Expect('02/00/27 05:06 PM|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_TwoDigitYearLeapDay_Accepted()
    begin
        Initialize();
        TryVar('02/29/28 05:06 PM');
        TryVar('02/29/00 05:06 PM');
        TryVar('02/29/32 05:06 PM');
        TryVar('02/29/96 05:06 PM');
        Observer.Expect('02/29/28 05:06 PM|ok', 'Yes');
        Observer.Expect('02/29/28 05:06 PM|value', '2/29/2028 5:06 PM');
        Observer.Expect('02/29/28 05:06 PM|stored', '2028-02-29 17:06:00');
        Observer.Expect('02/29/00 05:06 PM|ok', 'Yes');
        Observer.Expect('02/29/00 05:06 PM|value', '2/29/2000 5:06 PM');
        Observer.Expect('02/29/00 05:06 PM|stored', '2000-02-29 17:06:00');
        Observer.Expect('02/29/32 05:06 PM|ok', 'Yes');
        Observer.Expect('02/29/32 05:06 PM|value', '2/29/2032 5:06 PM');
        Observer.Expect('02/29/32 05:06 PM|stored', '2032-02-29 17:06:00');
        Observer.Expect('02/29/96 05:06 PM|ok', 'Yes');
        Observer.Expect('02/29/96 05:06 PM|value', '2/29/1996 5:06 PM');
        Observer.Expect('02/29/96 05:06 PM|stored', '1996-02-29 17:06:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_MonthThatDoesNotExist_Refused()
    begin
        Initialize();
        TryVar('13/04/27 05:06 PM');
        TryVar('00/04/27 05:06 PM');
        TryVar('27/02/04 05:06 PM');
        Observer.Expect('13/04/27 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''13/04/27 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "13/04/27 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('13/04/27 05:06 PM|code', 'TestValidation');
        Observer.Expect('13/04/27 05:06 PM|value', '');
        Observer.Expect('13/04/27 05:06 PM|stored', '');
        Observer.Expect('00/04/27 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''00/04/27 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "00/04/27 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('00/04/27 05:06 PM|code', 'TestValidation');
        Observer.Expect('00/04/27 05:06 PM|value', '');
        Observer.Expect('00/04/27 05:06 PM|stored', '');
        Observer.Expect('27/02/04 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''27/02/04 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "27/02/04 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('27/02/04 05:06 PM|code', 'TestValidation');
        Observer.Expect('27/02/04 05:06 PM|value', '');
        Observer.Expect('27/02/04 05:06 PM|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_FourDigitYearDayThatDoesNotExist_Refused()
    begin
        Initialize();
        TryVar('02/30/2027 05:06 PM');
        TryVar('02/29/2027 05:06 PM');
        TryVar('02/29/2028 05:06 PM');
        TryVar('02/29/1900 05:06 PM');
        Observer.Expect('02/30/2027 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30/2027 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/30/2027 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30/2027 05:06 PM|code', 'TestValidation');
        Observer.Expect('02/30/2027 05:06 PM|value', '');
        Observer.Expect('02/30/2027 05:06 PM|stored', '');
        Observer.Expect('02/29/2027 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/29/2027 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/29/2027 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/29/2027 05:06 PM|code', 'TestValidation');
        Observer.Expect('02/29/2027 05:06 PM|value', '');
        Observer.Expect('02/29/2027 05:06 PM|stored', '');
        Observer.Expect('02/29/2028 05:06 PM|ok', 'Yes');
        Observer.Expect('02/29/2028 05:06 PM|value', '2/29/2028 5:06 PM');
        Observer.Expect('02/29/2028 05:06 PM|stored', '2028-02-29 17:06:00');
        Observer.Expect('02/29/1900 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/29/1900 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/29/1900 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/29/1900 05:06 PM|code', 'TestValidation');
        Observer.Expect('02/29/1900 05:06 PM|value', '');
        Observer.Expect('02/29/1900 05:06 PM|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_TimeWithoutDate_DateNotValid()
    begin
        Initialize();
        TryRelative('05:06 PM');
        TryRelative('17:06');
        Observer.Expect('05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''05:06 PM'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('05:06 PM|code', 'TestValidation');
        Observer.Expect('05:06 PM|stored', '');
        Observer.Expect('17:06|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''17:06'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('17:06|code', 'TestValidation');
        Observer.Expect('17:06|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_TodayAndW_AreDates()
    begin
        Initialize();
        TryRelative('t');
        TryRelative('today');
        TryRelative('w');
        TryRelative('t 05:06 PM');
        TryRelative('today 05:06 PM');
        Observer.Expect('t|ok', 'Yes');
        Observer.Expect('t|stored', '<today> 00:00:00');
        Observer.Expect('today|ok', 'Yes');
        Observer.Expect('today|stored', '<today> 00:00:00');
        Observer.Expect('w|ok', 'Yes');
        Observer.Expect('w|stored', '<workdate> 00:00:00');
        Observer.Expect('t 05:06 PM|ok', 'Yes');
        Observer.Expect('t 05:06 PM|stored', '<today> 17:06:00');
        Observer.Expect('today 05:06 PM|ok', 'Yes');
        Observer.Expect('today 05:06 PM|stored', '<today> 17:06:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_EmptyText_Is0DT()
    begin
        Initialize();
        TryVar('');
        TryVar(' ');
        Observer.Expect('|ok', 'Yes');
        Observer.Expect('|value', '');
        Observer.Expect('|stored', '0DT');
        Observer.Expect(' |ok', 'Yes');
        Observer.Expect(' |value', '');
        Observer.Expect(' |stored', '0DT');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeField_SetValueOnCard_TwoDigitYear_StoredWithCentury()
    begin
        Initialize();
        TryField('02/04/00 05:06 PM');
        TryField('02/04/27 05:06 PM');
        TryField('02/04/30 05:06 PM');
        TryField('02/04/31 05:06 PM');
        TryField('02/04/99 05:06 PM');
        Observer.Expect('02/04/00 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/00 05:06 PM|value', '2/4/2000 5:06 PM');
        Observer.Expect('02/04/00 05:06 PM|row', '2000-02-04 17:06:00');
        Observer.Expect('02/04/27 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/27 05:06 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 05:06 PM|row', '2027-02-04 17:06:00');
        Observer.Expect('02/04/30 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/30 05:06 PM|value', '2/4/2030 5:06 PM');
        Observer.Expect('02/04/30 05:06 PM|row', '2030-02-04 17:06:00');
        Observer.Expect('02/04/31 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/31 05:06 PM|value', '2/4/2031 5:06 PM');
        Observer.Expect('02/04/31 05:06 PM|row', '2031-02-04 17:06:00');
        Observer.Expect('02/04/99 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/99 05:06 PM|value', '2/4/1999 5:06 PM');
        Observer.Expect('02/04/99 05:06 PM|row', '1999-02-04 17:06:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeField_SetValueOnCard_OtherSpellings_PerText()
    begin
        Initialize();
        TryField('02/04/27');
        TryField('02/04/27 17:06');
        TryField('02/04/27 05:06:07 PM');
        TryField('02/30/27 05:06 PM');
        TryField('2027-02-04 17:06');
        Observer.Expect('02/04/27|ok', 'Yes');
        Observer.Expect('02/04/27|value', '2/4/2027 12:00 AM');
        Observer.Expect('02/04/27|row', '2027-02-04 00:00:00');
        Observer.Expect('02/04/27 17:06|ok', 'Yes');
        Observer.Expect('02/04/27 17:06|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 17:06|row', '2027-02-04 17:06:00');
        Observer.Expect('02/04/27 05:06:07 PM|ok', 'Yes');
        Observer.Expect('02/04/27 05:06:07 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 05:06:07 PM|row', '2027-02-04 17:06:07');
        Observer.Expect('02/30/27 05:06 PM|text', 'Validation error for Field: DtCtl,  Message = ''Your entry of ''02/30/27 05:06 PM'' is not an acceptable value for ''Dt''. The value "02/30/27 05:06 PM" can''t be evaluated into type DateTime. (Select Refresh to discard errors)''');
        Observer.Expect('02/30/27 05:06 PM|code', 'TestValidation');
        Observer.Expect('02/30/27 05:06 PM|value', '');
        Observer.Expect('02/30/27 05:06 PM|row', '0DT');
        Observer.Expect('2027-02-04 17:06|ok', 'Yes');
        Observer.Expect('2027-02-04 17:06|value', '2/4/2027 5:06 PM');
        Observer.Expect('2027-02-04 17:06|row', '2027-02-04 17:06:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeField_SetValueOnList_TwoDigitYear_StoredWithCentury()
    begin
        Initialize();
        TryList('02/04/27 05:06 PM');
        TryList('02/04/30 05:06 PM');
        TryList('02/04/31 05:06 PM');
        TryList('02/04/27');
        TryList('02/04/27 17:06');
        TryList('02/30/27 05:06 PM');
        Observer.Expect('02/04/27 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/27 05:06 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 05:06 PM|row', '2027-02-04 17:06:00');
        Observer.Expect('02/04/30 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/30 05:06 PM|value', '2/4/2030 5:06 PM');
        Observer.Expect('02/04/30 05:06 PM|row', '2030-02-04 17:06:00');
        Observer.Expect('02/04/31 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/31 05:06 PM|value', '2/4/2031 5:06 PM');
        Observer.Expect('02/04/31 05:06 PM|row', '2031-02-04 17:06:00');
        Observer.Expect('02/04/27|ok', 'Yes');
        Observer.Expect('02/04/27|value', '2/4/2027 12:00 AM');
        Observer.Expect('02/04/27|row', '2027-02-04 00:00:00');
        Observer.Expect('02/04/27 17:06|ok', 'Yes');
        Observer.Expect('02/04/27 17:06|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 17:06|row', '2027-02-04 17:06:00');
        Observer.Expect('02/30/27 05:06 PM|text', 'Validation error for Field: DtCtl,  Message = ''Your entry of ''02/30/27 05:06 PM'' is not an acceptable value for ''Dt''. The value "02/30/27 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30/27 05:06 PM|code', 'TestValidation');
        Observer.Expect('02/30/27 05:06 PM|value', '');
        Observer.Expect('02/30/27 05:06 PM|row', '0DT');
        Observer.Verify();
    end;

    [Test]
    procedure DateControl_SetValue_TwoDigitYear00To30_Is20xx()
    begin
        Initialize();
        TryDate('02/04/00');
        TryDate('02/04/01');
        TryDate('02/04/27');
        TryDate('02/04/29');
        TryDate('02/04/30');
        Observer.Expect('02/04/00|ok', 'Yes');
        Observer.Expect('02/04/00|value', '2/4/2000');
        Observer.Expect('02/04/00|stored', '2000-02-04');
        Observer.Expect('02/04/01|ok', 'Yes');
        Observer.Expect('02/04/01|value', '2/4/2001');
        Observer.Expect('02/04/01|stored', '2001-02-04');
        Observer.Expect('02/04/27|ok', 'Yes');
        Observer.Expect('02/04/27|value', '2/4/2027');
        Observer.Expect('02/04/27|stored', '2027-02-04');
        Observer.Expect('02/04/29|ok', 'Yes');
        Observer.Expect('02/04/29|value', '2/4/2029');
        Observer.Expect('02/04/29|stored', '2029-02-04');
        Observer.Expect('02/04/30|ok', 'Yes');
        Observer.Expect('02/04/30|value', '2/4/2030');
        Observer.Expect('02/04/30|stored', '2030-02-04');
        Observer.Verify();
    end;

    [Test]
    procedure DateControl_SetValue_TwoDigitYear31To99_TurnsTo19xxAt50()
    begin
        Initialize();
        TryDate('02/04/31');
        TryDate('02/04/32');
        TryDate('02/04/49');
        TryDate('02/04/50');
        TryDate('02/04/75');
        TryDate('02/04/99');
        Observer.Expect('02/04/31|ok', 'Yes');
        Observer.Expect('02/04/31|value', '2/4/2031');
        Observer.Expect('02/04/31|stored', '2031-02-04');
        Observer.Expect('02/04/32|ok', 'Yes');
        Observer.Expect('02/04/32|value', '2/4/2032');
        Observer.Expect('02/04/32|stored', '2032-02-04');
        Observer.Expect('02/04/49|ok', 'Yes');
        Observer.Expect('02/04/49|value', '2/4/2049');
        Observer.Expect('02/04/49|stored', '2049-02-04');
        Observer.Expect('02/04/50|ok', 'Yes');
        Observer.Expect('02/04/50|value', '2/4/1950');
        Observer.Expect('02/04/50|stored', '1950-02-04');
        Observer.Expect('02/04/75|ok', 'Yes');
        Observer.Expect('02/04/75|value', '2/4/1975');
        Observer.Expect('02/04/75|stored', '1975-02-04');
        Observer.Expect('02/04/99|ok', 'Yes');
        Observer.Expect('02/04/99|value', '2/4/1999');
        Observer.Expect('02/04/99|stored', '1999-02-04');
        Observer.Verify();
    end;

    [Test]
    procedure DateControl_SetValue_OtherYearsAndDays_PerText()
    begin
        Initialize();
        TryDate('02/04/7');
        TryDate('02/04/027');
        TryDate('02/04/127');
        TryDate('02/30/27');
        TryDate('02/29/28');
        TryDate('13/04/27');
        Observer.Expect('02/04/7|ok', 'Yes');
        Observer.Expect('02/04/7|value', '2/4/2007');
        Observer.Expect('02/04/7|stored', '2007-02-04');
        Observer.Expect('02/04/027|ok', 'Yes');
        Observer.Expect('02/04/027|value', '2/4/0027');
        Observer.Expect('02/04/027|stored', '0027-02-04');
        Observer.Expect('02/04/127|ok', 'Yes');
        Observer.Expect('02/04/127|value', '2/4/0127');
        Observer.Expect('02/04/127|stored', '0127-02-04');
        Observer.Expect('02/30/27|text', 'Validation error for Field: DateVarCtl,  Message = ''Your entry of ''02/30/27'' is not an acceptable value for ''DateVarCtl''. The format of the Date ''02/30/27'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.''');
        Observer.Expect('02/30/27|code', 'TestValidation');
        Observer.Expect('02/30/27|value', '');
        Observer.Expect('02/30/27|stored', '');
        Observer.Expect('02/29/28|ok', 'Yes');
        Observer.Expect('02/29/28|value', '2/29/2028');
        Observer.Expect('02/29/28|stored', '2028-02-29');
        Observer.Expect('13/04/27|text', 'Validation error for Field: DateVarCtl,  Message = ''Your entry of ''13/04/27'' is not an acceptable value for ''DateVarCtl''. The format of the Date ''13/04/27'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.''');
        Observer.Expect('13/04/27|code', 'TestValidation');
        Observer.Expect('13/04/27|value', '');
        Observer.Expect('13/04/27|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_ValueAssignment_TwoDigitYear_AsSetValue()
    var
        Pg: TestPage "TP DateTime Text Card";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.DtVarCtl.Value := '02/04/27 05:06 PM';
        Observer.Observe('27|value', Pg.DtVarCtl.Value());
        Observer.Observe('27|stored', Pg.StoredCtl.Value());
        Pg.DtVarCtl.Value := '02/04/31 05:06 PM';
        Observer.Observe('31|value', Pg.DtVarCtl.Value());
        Observer.Observe('31|stored', Pg.StoredCtl.Value());
        asserterror Pg.DtVarCtl.Value := '02/30/27 05:06 PM';
        Observer.ObserveError('bad');
        Observer.Observe('bad|value', Pg.DtVarCtl.Value());
        Observer.Observe('bad|stored', Pg.StoredCtl.Value());
        Observer.Expect('27|value', '2/4/2027 5:06 PM');
        Observer.Expect('27|stored', '2027-02-04 17:06:00');
        Observer.Expect('31|value', '2/4/2031 5:06 PM');
        Observer.Expect('31|stored', '2031-02-04 17:06:00');
        Observer.Expect('bad|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30/27 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/30/27 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('bad|code', 'TestValidation');
        Observer.Expect('bad|value', '2/4/2031 5:06 PM');
        Observer.Expect('bad|stored', '2031-02-04 17:06:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_AssertEquals_ComparesShownTextNotTypedText()
    var
        Pg: TestPage "TP DateTime Text Card";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.DtVarCtl.SetValue('02/04/27 05:06 PM');
        Observer.Observe('shown', Format(TryAssertEquals(Pg, '2/4/2027 5:06 PM')));
        Observer.Observe('typed', Format(TryAssertEquals(Pg, '02/04/27 05:06 PM')));
        Observer.Observe('datetime', Format(TryAssertEqualsDt(Pg, CreateDateTime(20270204D, 170600T))));
        Observer.Observe('AsDateTime', Format(Pg.DtVarCtl.AsDateTime() = CreateDateTime(20270204D, 170600T)));
        Observer.Expect('shown', 'Yes');
        Observer.Expect('typed', 'No');
        Observer.Expect('datetime', 'Yes');
        Observer.Expect('AsDateTime', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RequestHandler')]
    procedure DateTimeControl_SetValueOnRequestPage_TwoDigitYear_AsOnPage()
    begin
        Initialize();
        TryRequest('02/04/27 05:06 PM');
        TryRequest('02/04/30 05:06 PM');
        TryRequest('02/04/31 05:06 PM');
        TryRequest('02/04/27');
        TryRequest('02/04/27 17:06');
        TryRequest('02/30/27 05:06 PM');
        Observer.Expect('02/04/27 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/27 05:06 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/30 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/30 05:06 PM|value', '2/4/2030 5:06 PM');
        Observer.Expect('02/04/31 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/31 05:06 PM|value', '2/4/2031 5:06 PM');
        Observer.Expect('02/04/27|ok', 'Yes');
        Observer.Expect('02/04/27|value', '2/4/2027 12:00 AM');
        Observer.Expect('02/04/27 17:06|ok', 'Yes');
        Observer.Expect('02/04/27 17:06|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/30/27 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30/27 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/30/27 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30/27 05:06 PM|code', 'TestValidation');
        Observer.Expect('02/30/27 05:06 PM|value', '');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure RequestHandler(var Req: TestRequestPage "TP DateTime Text Request")
    var
        Ok: Boolean;
    begin
        Ok := SetRequest(Req, RequestText);
        ObserveOutcome(RequestText, Ok);
        Observer.Observe(RequestText + '|value', Req.DtVarCtl.Value());
        Req.Cancel().Invoke();
    end;

    [Test]
    procedure DateTimeControl_SetValue_DateWithoutTime_OtherYearsAndDays()
    begin
        Initialize();
        TryVar('02/04/75');
        TryVar('02/04/0027');
        TryVar('02/30/27');
        TryVar('02/29/2027');
        TryVar('13/04/27');
        TryVar('2027-02-30');
        Observer.Expect('02/04/75|ok', 'Yes');
        Observer.Expect('02/04/75|value', '2/4/1975 12:00 AM');
        Observer.Expect('02/04/75|stored', '1975-02-04 00:00:00');
        Observer.Expect('02/04/0027|ok', 'Yes');
        Observer.Expect('02/04/0027|value', '2/4/0027 12:00 AM');
        Observer.Expect('02/04/0027|stored', '0027-02-04 00:00:00');
        Observer.Expect('02/30/27|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30/27'' is not an acceptable value for ''DtVarCtl''. The value "02/30/27" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30/27|code', 'TestValidation');
        Observer.Expect('02/30/27|value', '');
        Observer.Expect('02/30/27|stored', '');
        Observer.Expect('02/29/2027|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/29/2027'' is not an acceptable value for ''DtVarCtl''. The value "02/29/2027" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/29/2027|code', 'TestValidation');
        Observer.Expect('02/29/2027|value', '');
        Observer.Expect('02/29/2027|stored', '');
        Observer.Expect('13/04/27|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''13/04/27'' is not an acceptable value for ''DtVarCtl''. The value "13/04/27" can''t be evaluated into type DateTime.''');
        Observer.Expect('13/04/27|code', 'TestValidation');
        Observer.Expect('13/04/27|value', '');
        Observer.Expect('13/04/27|stored', '');
        Observer.Expect('2027-02-30|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''2027-02-30'' is not an acceptable value for ''DtVarCtl''. The value "2027-02-30" can''t be evaluated into type DateTime.''');
        Observer.Expect('2027-02-30|code', 'TestValidation');
        Observer.Expect('2027-02-30|value', '');
        Observer.Expect('2027-02-30|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_FourDigitYearOtherTimes_Accepted()
    begin
        Initialize();
        TryVar('02/04/2027 17:06');
        TryVar('2/4/2027 17:06:07');
        TryVar('02/04/2027 5:06');
        TryVar('02/04/2027 1706');
        TryVar('02/04/2027 5:06pm');
        TryVar('02/04/2027 0:30 AM');
        Observer.Expect('02/04/2027 17:06|ok', 'Yes');
        Observer.Expect('02/04/2027 17:06|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/2027 17:06|stored', '2027-02-04 17:06:00');
        Observer.Expect('2/4/2027 17:06:07|ok', 'Yes');
        Observer.Expect('2/4/2027 17:06:07|value', '2/4/2027 5:06 PM');
        Observer.Expect('2/4/2027 17:06:07|stored', '2027-02-04 17:06:07');
        Observer.Expect('02/04/2027 5:06|ok', 'Yes');
        Observer.Expect('02/04/2027 5:06|value', '2/4/2027 5:06 AM');
        Observer.Expect('02/04/2027 5:06|stored', '2027-02-04 05:06:00');
        Observer.Expect('02/04/2027 1706|ok', 'Yes');
        Observer.Expect('02/04/2027 1706|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/2027 1706|stored', '2027-02-04 17:06:00');
        Observer.Expect('02/04/2027 5:06pm|ok', 'Yes');
        Observer.Expect('02/04/2027 5:06pm|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/2027 5:06pm|stored', '2027-02-04 17:06:00');
        Observer.Expect('02/04/2027 0:30 AM|ok', 'Yes');
        Observer.Expect('02/04/2027 0:30 AM|value', '2/4/2027 12:30 AM');
        Observer.Expect('02/04/2027 0:30 AM|stored', '2027-02-04 00:30:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_24HourTimeOnDayThatDoesNotExist_Refused()
    begin
        Initialize();
        TryVar('02/30/27 17:06');
        TryVar('02/30/2027 17:06');
        TryVar('13/04/27 17:06:07');
        TryVar('2027-02-30 17:06');
        TryVar('2027-13-04 17:06');
        Observer.Expect('02/30/27 17:06|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30/27 17:06'' is not an acceptable value for ''DtVarCtl''. The value "02/30/27 17:06" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30/27 17:06|code', 'TestValidation');
        Observer.Expect('02/30/27 17:06|value', '');
        Observer.Expect('02/30/27 17:06|stored', '');
        Observer.Expect('02/30/2027 17:06|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30/2027 17:06'' is not an acceptable value for ''DtVarCtl''. The value "02/30/2027 17:06" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30/2027 17:06|code', 'TestValidation');
        Observer.Expect('02/30/2027 17:06|value', '');
        Observer.Expect('02/30/2027 17:06|stored', '');
        Observer.Expect('13/04/27 17:06:07|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''13/04/27 17:06:07'' is not an acceptable value for ''DtVarCtl''. The value "13/04/27 17:06:07" can''t be evaluated into type DateTime.''');
        Observer.Expect('13/04/27 17:06:07|code', 'TestValidation');
        Observer.Expect('13/04/27 17:06:07|value', '');
        Observer.Expect('13/04/27 17:06:07|stored', '');
        Observer.Expect('2027-02-30 17:06|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''2027-02-30 17:06'' is not an acceptable value for ''DtVarCtl''. The value "2027-02-30 17:06" can''t be evaluated into type DateTime.''');
        Observer.Expect('2027-02-30 17:06|code', 'TestValidation');
        Observer.Expect('2027-02-30 17:06|value', '');
        Observer.Expect('2027-02-30 17:06|stored', '');
        Observer.Expect('2027-13-04 17:06|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''2027-13-04 17:06'' is not an acceptable value for ''DtVarCtl''. The value "2027-13-04 17:06" can''t be evaluated into type DateTime.''');
        Observer.Expect('2027-13-04 17:06|code', 'TestValidation');
        Observer.Expect('2027-13-04 17:06|value', '');
        Observer.Expect('2027-13-04 17:06|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_IsoDateWithTime_PerTime()
    begin
        Initialize();
        TryVar('2027-02-04 17:06:07');
        TryVar('2027-02-04 5:06 pm');
        TryVar('2027-02-04 25:00');
        TryVar('2027-02-04 13:00 PM');
        TryVar('0027-02-04 17:06');
        Observer.Expect('2027-02-04 17:06:07|ok', 'Yes');
        Observer.Expect('2027-02-04 17:06:07|value', '2/4/2027 5:06 PM');
        Observer.Expect('2027-02-04 17:06:07|stored', '2027-02-04 17:06:07');
        Observer.Expect('2027-02-04 5:06 pm|ok', 'Yes');
        Observer.Expect('2027-02-04 5:06 pm|value', '2/4/2027 5:06 PM');
        Observer.Expect('2027-02-04 5:06 pm|stored', '2027-02-04 17:06:00');
        Observer.Expect('2027-02-04 25:00|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''2027-02-04 25:00'' is not an acceptable value for ''DtVarCtl''. The value "2027-02-04 25:00" can''t be evaluated into type DateTime.''');
        Observer.Expect('2027-02-04 25:00|code', 'TestValidation');
        Observer.Expect('2027-02-04 25:00|value', '');
        Observer.Expect('2027-02-04 25:00|stored', '');
        Observer.Expect('2027-02-04 13:00 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''2027-02-04 13:00 PM'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('2027-02-04 13:00 PM|code', 'TestValidation');
        Observer.Expect('2027-02-04 13:00 PM|value', '');
        Observer.Expect('2027-02-04 13:00 PM|stored', '');
        Observer.Expect('0027-02-04 17:06|ok', 'Yes');
        Observer.Expect('0027-02-04 17:06|value', '2/4/0027 5:06 PM');
        Observer.Expect('0027-02-04 17:06|stored', '0027-02-04 17:06:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_PmWithHour13To23_DateNotValid()
    begin
        Initialize();
        TryVar('02/04/27 12:30 PM');
        TryVar('02/04/27 13:30 PM');
        TryVar('02/04/27 23:00 PM');
        TryVar('02/04/27 24:00 PM');
        TryVar('02/04/2027 13:00:00 PM');
        TryVar('02/30/27 13:00 PM');
        Observer.Expect('02/04/27 12:30 PM|ok', 'Yes');
        Observer.Expect('02/04/27 12:30 PM|value', '2/4/2027 12:30 PM');
        Observer.Expect('02/04/27 12:30 PM|stored', '2027-02-04 12:30:00');
        Observer.Expect('02/04/27 13:30 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/27 13:30 PM'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('02/04/27 13:30 PM|code', 'TestValidation');
        Observer.Expect('02/04/27 13:30 PM|value', '');
        Observer.Expect('02/04/27 13:30 PM|stored', '');
        Observer.Expect('02/04/27 23:00 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/27 23:00 PM'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('02/04/27 23:00 PM|code', 'TestValidation');
        Observer.Expect('02/04/27 23:00 PM|value', '');
        Observer.Expect('02/04/27 23:00 PM|stored', '');
        Observer.Expect('02/04/27 24:00 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/27 24:00 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/04/27 24:00 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/27 24:00 PM|code', 'TestValidation');
        Observer.Expect('02/04/27 24:00 PM|value', '');
        Observer.Expect('02/04/27 24:00 PM|stored', '');
        Observer.Expect('02/04/2027 13:00:00 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/20...00:00 PM'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('02/04/2027 13:00:00 PM|code', 'TestValidation');
        Observer.Expect('02/04/2027 13:00:00 PM|value', '');
        Observer.Expect('02/04/2027 13:00:00 PM|stored', '');
        Observer.Expect('02/30/27 13:00 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30/27 13:00 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/30/27 13:00 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30/27 13:00 PM|code', 'TestValidation');
        Observer.Expect('02/30/27 13:00 PM|value', '');
        Observer.Expect('02/30/27 13:00 PM|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_DateWordsAnyCaseWithTime_Accepted()
    begin
        Initialize();
        TryRelative('T');
        TryRelative('TODAY');
        TryRelative('W');
        TryRelative('workdate');
        TryRelative('w 05:06 PM');
        TryRelative('t 17:06');
        TryRelative('today 17:06:07');
        TryRelative('t 25:00');
        Observer.Expect('T|ok', 'Yes');
        Observer.Expect('T|stored', '<today> 00:00:00');
        Observer.Expect('TODAY|ok', 'Yes');
        Observer.Expect('TODAY|stored', '<today> 00:00:00');
        Observer.Expect('W|ok', 'Yes');
        Observer.Expect('W|stored', '<workdate> 00:00:00');
        Observer.Expect('workdate|ok', 'Yes');
        Observer.Expect('workdate|stored', '<workdate> 00:00:00');
        Observer.Expect('w 05:06 PM|ok', 'Yes');
        Observer.Expect('w 05:06 PM|stored', '<workdate> 17:06:00');
        Observer.Expect('t 17:06|ok', 'Yes');
        Observer.Expect('t 17:06|stored', '<today> 17:06:00');
        Observer.Expect('today 17:06:07|ok', 'Yes');
        Observer.Expect('today 17:06:07|stored', '<today> 17:06:07');
        Observer.Expect('t 25:00|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''t 25:00'' is not an acceptable value for ''DtVarCtl''. The value "t 25:00" can''t be evaluated into type DateTime.''');
        Observer.Expect('t 25:00|code', 'TestValidation');
        Observer.Expect('t 25:00|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_RefusedEntryOf21To24_NamedShortened()
    begin
        Initialize();
        TryVar('02/30/2027 5:06:07 PM');
        TryVar('02/30/2027 05:06:07 PM');
        TryVar('2/30/27 05:06:07.123 PM');
        TryVar('02/30/27 05:06:07.123 PM');
        Observer.Expect('02/30/2027 5:06:07 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30/20...06:07 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/30/2027 5:06:07 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30/2027 5:06:07 PM|code', 'TestValidation');
        Observer.Expect('02/30/2027 5:06:07 PM|value', '');
        Observer.Expect('02/30/2027 5:06:07 PM|stored', '');
        Observer.Expect('02/30/2027 05:06:07 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30/20...06:07 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/30/2027 05:06:07 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30/2027 05:06:07 PM|code', 'TestValidation');
        Observer.Expect('02/30/2027 05:06:07 PM|value', '');
        Observer.Expect('02/30/2027 05:06:07 PM|stored', '');
        Observer.Expect('2/30/27 05:06:07.123 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''2/30/27 ...7.123 PM'' is not an acceptable value for ''DtVarCtl''. The value "2/30/27 05:06:07.123 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('2/30/27 05:06:07.123 PM|code', 'TestValidation');
        Observer.Expect('2/30/27 05:06:07.123 PM|value', '');
        Observer.Expect('2/30/27 05:06:07.123 PM|stored', '');
        Observer.Expect('02/30/27 05:06:07.123 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30/27...7.123 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/30/27 05:06:07.123 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30/27 05:06:07.123 PM|code', 'TestValidation');
        Observer.Expect('02/30/27 05:06:07.123 PM|value', '');
        Observer.Expect('02/30/27 05:06:07.123 PM|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_RefusedEntry_NamedWithItsBlanks()
    begin
        Initialize();
        TryVar(' 02/30/27 05:06 PM ');
        Observer.Expect(' 02/30/27 05:06 PM |text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of '' 02/30/27 05:06 PM '' is not an acceptable value for ''DtVarCtl''. The value "02/30/27 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect(' 02/30/27 05:06 PM |code', 'TestValidation');
        Observer.Expect(' 02/30/27 05:06 PM |value', '');
        Observer.Expect(' 02/30/27 05:06 PM |stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_YearZeroOrOfSixDigits_PerText()
    begin
        Initialize();
        TryVar('02/04/0000 05:06 PM');
        TryVar('02/04/000 05:06 PM');
        TryVar('02/04/120270 05:06 PM');
        TryVar('02/04/12027');
        TryVar('02/04/12027 17:06');
        Observer.Expect('02/04/0000 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/0000 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/04/0000 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/0000 05:06 PM|code', 'TestValidation');
        Observer.Expect('02/04/0000 05:06 PM|value', '');
        Observer.Expect('02/04/0000 05:06 PM|stored', '');
        Observer.Expect('02/04/000 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/000 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/04/000 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/000 05:06 PM|code', 'TestValidation');
        Observer.Expect('02/04/000 05:06 PM|value', '');
        Observer.Expect('02/04/000 05:06 PM|stored', '');
        Observer.Expect('02/04/120270 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/12...05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/04/120270 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/120270 05:06 PM|code', 'TestValidation');
        Observer.Expect('02/04/120270 05:06 PM|value', '');
        Observer.Expect('02/04/120270 05:06 PM|stored', '');
        Observer.Expect('02/04/12027|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/12027'' is not an acceptable value for ''DtVarCtl''. The value "02/04/12027" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/12027|code', 'TestValidation');
        Observer.Expect('02/04/12027|value', '');
        Observer.Expect('02/04/12027|stored', '');
        Observer.Expect('02/04/12027 17:06|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/12027 17:06'' is not an acceptable value for ''DtVarCtl''. The value "02/04/12027 17:06" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/12027 17:06|code', 'TestValidation');
        Observer.Expect('02/04/12027 17:06|value', '');
        Observer.Expect('02/04/12027 17:06|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_FirstAndLastDay_PerText()
    begin
        Initialize();
        TryVar('1/1/0001 12:00 AM');
        TryVar('1/2/0001 12:00 AM');
        TryVar('12/31/9999 11:59 PM');
        TryVar('12/31/9999 11:59:59 PM');
        Observer.Expect('1/1/0001 12:00 AM|ok', 'Yes');
        Observer.Expect('1/1/0001 12:00 AM|value', '');
        Observer.Expect('1/1/0001 12:00 AM|stored', '0DT');
        Observer.Expect('1/2/0001 12:00 AM|ok', 'Yes');
        Observer.Expect('1/2/0001 12:00 AM|value', '1/2/0001 12:00 AM');
        Observer.Expect('1/2/0001 12:00 AM|stored', '0001-01-02 00:00:00');
        Observer.Expect('12/31/9999 11:59 PM|ok', 'Yes');
        Observer.Expect('12/31/9999 11:59 PM|value', '12/31/9999 11:59 PM');
        Observer.Expect('12/31/9999 11:59 PM|stored', '9999-12-31 23:59:00');
        Observer.Expect('12/31/9999 11:59:59 PM|ok', 'Yes');
        Observer.Expect('12/31/9999 11:59:59 PM|value', '12/31/9999 11:59 PM');
        Observer.Expect('12/31/9999 11:59:59 PM|stored', '9999-12-31 23:59:59');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_MinuteOrSecondOfOneDigit_PerText()
    begin
        Initialize();
        TryVar('2/4/27 5:6 PM');
        TryVar('2/4/2027 5:6 PM');
        TryVar('2/4/27 17:6');
        TryVar('2/4/27 5:06:7 PM');
        TryVar('2/4/27 17:06:7');
        TryVar('2/4/27 5:06:07.5 PM');
        Observer.Expect('2/4/27 5:6 PM|ok', 'Yes');
        Observer.Expect('2/4/27 5:6 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('2/4/27 5:6 PM|stored', '2027-02-04 17:06:00');
        Observer.Expect('2/4/2027 5:6 PM|ok', 'Yes');
        Observer.Expect('2/4/2027 5:6 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('2/4/2027 5:6 PM|stored', '2027-02-04 17:06:00');
        Observer.Expect('2/4/27 17:6|ok', 'Yes');
        Observer.Expect('2/4/27 17:6|value', '2/4/2027 5:06 PM');
        Observer.Expect('2/4/27 17:6|stored', '2027-02-04 17:06:00');
        Observer.Expect('2/4/27 5:06:7 PM|ok', 'Yes');
        Observer.Expect('2/4/27 5:06:7 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('2/4/27 5:06:7 PM|stored', '2027-02-04 17:06:07');
        Observer.Expect('2/4/27 17:06:7|ok', 'Yes');
        Observer.Expect('2/4/27 17:06:7|value', '2/4/2027 5:06 PM');
        Observer.Expect('2/4/27 17:06:7|stored', '2027-02-04 17:06:07');
        Observer.Expect('2/4/27 5:06:07.5 PM|ok', 'Yes');
        Observer.Expect('2/4/27 5:06:07.5 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('2/4/27 5:06:07.5 PM|stored', '2027-02-04 17:06:07.5');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_OtherSeparatorsWithOneDigitOrFourDigitYear_Accepted()
    begin
        Initialize();
        TryVar('2-4-27 5:06 PM');
        TryVar('2.4.27 17:06');
        TryVar('02-04-2027 05:06 PM');
        TryVar('02.04.2027 17:06');
        TryVar('02-04-27');
        TryVar('2.4.2027');
        Observer.Expect('2-4-27 5:06 PM|ok', 'Yes');
        Observer.Expect('2-4-27 5:06 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('2-4-27 5:06 PM|stored', '2027-02-04 17:06:00');
        Observer.Expect('2.4.27 17:06|ok', 'Yes');
        Observer.Expect('2.4.27 17:06|value', '2/4/2027 5:06 PM');
        Observer.Expect('2.4.27 17:06|stored', '2027-02-04 17:06:00');
        Observer.Expect('02-04-2027 05:06 PM|ok', 'Yes');
        Observer.Expect('02-04-2027 05:06 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('02-04-2027 05:06 PM|stored', '2027-02-04 17:06:00');
        Observer.Expect('02.04.2027 17:06|ok', 'Yes');
        Observer.Expect('02.04.2027 17:06|value', '2/4/2027 5:06 PM');
        Observer.Expect('02.04.2027 17:06|stored', '2027-02-04 17:06:00');
        Observer.Expect('02-04-27|ok', 'Yes');
        Observer.Expect('02-04-27|value', '2/4/2027 12:00 AM');
        Observer.Expect('02-04-27|stored', '2027-02-04 00:00:00');
        Observer.Expect('2.4.2027|ok', 'Yes');
        Observer.Expect('2.4.2027|value', '2/4/2027 12:00 AM');
        Observer.Expect('2.4.2027|stored', '2027-02-04 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_OtherSeparatorsDayThatDoesNotExist_Refused()
    begin
        Initialize();
        TryVar('02-30-27 05:06 PM');
        TryVar('30.12.2027 17:06');
        TryVar('02-30-2027');
        TryVar('02.30.27');
        Observer.Expect('02-30-27 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02-30-27 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "02-30-27 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02-30-27 05:06 PM|code', 'TestValidation');
        Observer.Expect('02-30-27 05:06 PM|value', '');
        Observer.Expect('02-30-27 05:06 PM|stored', '');
        Observer.Expect('30.12.2027 17:06|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''30.12.2027 17:06'' is not an acceptable value for ''DtVarCtl''. The value "30.12.2027 17:06" can''t be evaluated into type DateTime.''');
        Observer.Expect('30.12.2027 17:06|code', 'TestValidation');
        Observer.Expect('30.12.2027 17:06|value', '');
        Observer.Expect('30.12.2027 17:06|stored', '');
        Observer.Expect('02-30-2027|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02-30-2027'' is not an acceptable value for ''DtVarCtl''. The value "02-30-2027" can''t be evaluated into type DateTime.''');
        Observer.Expect('02-30-2027|code', 'TestValidation');
        Observer.Expect('02-30-2027|value', '');
        Observer.Expect('02-30-2027|stored', '');
        Observer.Expect('02.30.27|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02.30.27'' is not an acceptable value for ''DtVarCtl''. The value "02.30.27" can''t be evaluated into type DateTime.''');
        Observer.Expect('02.30.27|code', 'TestValidation');
        Observer.Expect('02.30.27|value', '');
        Observer.Expect('02.30.27|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_IsoDateOneDigitOrMilliseconds_PerText()
    begin
        Initialize();
        TryVar('2027-2-4 17:06');
        TryVar('2027-02-04 17:06:07.123');
        TryVar('2027-02-04 1706');
        TryVar('2027-02-04 5:06');
        TryVar('2027-02-04 24:00');
        Observer.Expect('2027-2-4 17:06|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''2027-2-4 17:06'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('2027-2-4 17:06|code', 'TestValidation');
        Observer.Expect('2027-2-4 17:06|value', '');
        Observer.Expect('2027-2-4 17:06|stored', '');
        Observer.Expect('2027-02-04 17:06:07.123|ok', 'Yes');
        Observer.Expect('2027-02-04 17:06:07.123|value', '2/4/2027 5:06 PM');
        Observer.Expect('2027-02-04 17:06:07.123|stored', '2027-02-04 17:06:07.123');
        Observer.Expect('2027-02-04 1706|ok', 'Yes');
        Observer.Expect('2027-02-04 1706|value', '2/4/2027 5:06 PM');
        Observer.Expect('2027-02-04 1706|stored', '2027-02-04 17:06:00');
        Observer.Expect('2027-02-04 5:06|ok', 'Yes');
        Observer.Expect('2027-02-04 5:06|value', '2/4/2027 5:06 AM');
        Observer.Expect('2027-02-04 5:06|stored', '2027-02-04 05:06:00');
        Observer.Expect('2027-02-04 24:00|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''2027-02-04 24:00'' is not an acceptable value for ''DtVarCtl''. The value "2027-02-04 24:00" can''t be evaluated into type DateTime.''');
        Observer.Expect('2027-02-04 24:00|code', 'TestValidation');
        Observer.Expect('2027-02-04 24:00|value', '');
        Observer.Expect('2027-02-04 24:00|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_24HourTimeMinute60OrMilliseconds_PerText()
    begin
        Initialize();
        TryVar('02/04/27 17:60');
        TryVar('02/04/27 17:06:60');
        TryVar('02/04/27 17:06:07.123');
        TryVar('02/04/27 2400');
        TryVar('02/04/27 1760');
        TryVar('02/04/27 23:59:59');
        Observer.Expect('02/04/27 17:60|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/27 17:60'' is not an acceptable value for ''DtVarCtl''. The value "02/04/27 17:60" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/27 17:60|code', 'TestValidation');
        Observer.Expect('02/04/27 17:60|value', '');
        Observer.Expect('02/04/27 17:60|stored', '');
        Observer.Expect('02/04/27 17:06:60|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/27 17:06:60'' is not an acceptable value for ''DtVarCtl''. The value "02/04/27 17:06:60" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/27 17:06:60|code', 'TestValidation');
        Observer.Expect('02/04/27 17:06:60|value', '');
        Observer.Expect('02/04/27 17:06:60|stored', '');
        Observer.Expect('02/04/27 17:06:07.123|ok', 'Yes');
        Observer.Expect('02/04/27 17:06:07.123|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 17:06:07.123|stored', '2027-02-04 17:06:07.123');
        Observer.Expect('02/04/27 2400|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/27 2400'' is not an acceptable value for ''DtVarCtl''. The value "02/04/27 2400" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/27 2400|code', 'TestValidation');
        Observer.Expect('02/04/27 2400|value', '');
        Observer.Expect('02/04/27 2400|stored', '');
        Observer.Expect('02/04/27 1760|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/27 1760'' is not an acceptable value for ''DtVarCtl''. The value "02/04/27 1760" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/27 1760|code', 'TestValidation');
        Observer.Expect('02/04/27 1760|value', '');
        Observer.Expect('02/04/27 1760|stored', '');
        Observer.Expect('02/04/27 23:59:59|ok', 'Yes');
        Observer.Expect('02/04/27 23:59:59|value', '2/4/2027 11:59 PM');
        Observer.Expect('02/04/27 23:59:59|stored', '2027-02-04 23:59:59');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_AmPmSpacing_PerText()
    begin
        Initialize();
        TryVar('2/4/27 5:06  PM');
        TryVar('2/4/27 5:06 Pm');
        TryVar('2/4/27 5:06am');
        TryVar('2/4/27 12:06am');
        TryVar('2/4/27 13:06pm');
        TryVar('2/4/2027 17:06:07 pm');
        Observer.Expect('2/4/27 5:06  PM|ok', 'Yes');
        Observer.Expect('2/4/27 5:06  PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('2/4/27 5:06  PM|stored', '2027-02-04 17:06:00');
        Observer.Expect('2/4/27 5:06 Pm|ok', 'Yes');
        Observer.Expect('2/4/27 5:06 Pm|value', '2/4/2027 5:06 PM');
        Observer.Expect('2/4/27 5:06 Pm|stored', '2027-02-04 17:06:00');
        Observer.Expect('2/4/27 5:06am|ok', 'Yes');
        Observer.Expect('2/4/27 5:06am|value', '2/4/2027 5:06 AM');
        Observer.Expect('2/4/27 5:06am|stored', '2027-02-04 05:06:00');
        Observer.Expect('2/4/27 12:06am|ok', 'Yes');
        Observer.Expect('2/4/27 12:06am|value', '2/4/2027 12:06 AM');
        Observer.Expect('2/4/27 12:06am|stored', '2027-02-04 00:06:00');
        Observer.Expect('2/4/27 13:06pm|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''2/4/27 13:06pm'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('2/4/27 13:06pm|code', 'TestValidation');
        Observer.Expect('2/4/27 13:06pm|value', '');
        Observer.Expect('2/4/27 13:06pm|stored', '');
        Observer.Expect('2/4/2027 17:06:07 pm|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''2/4/2027...06:07 pm'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('2/4/2027 17:06:07 pm|code', 'TestValidation');
        Observer.Expect('2/4/2027 17:06:07 pm|value', '');
        Observer.Expect('2/4/2027 17:06:07 pm|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValueOnPageWithoutSourceTable_AsOnCard()
    var
        Pg: TestPage "TP DateTime Text Dialog";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.DtVarCtl.SetValue('02/04/27 05:06 PM');
        Observer.Observe('27', Pg.DtVarCtl.Value());
        Pg.DtVarCtl.SetValue('02/04/50 17:06');
        Observer.Observe('50', Pg.DtVarCtl.Value());
        Pg.DtVarCtl.SetValue('02/04/27');
        Observer.Observe('no time', Pg.DtVarCtl.Value());
        asserterror Pg.DtVarCtl.SetValue('02/30/27 05:06 PM');
        Observer.ObserveError('bad');
        Pg.DateVarCtl.SetValue('02/04/31');
        Observer.Observe('date 31', Pg.DateVarCtl.Value());
        Pg.DateVarCtl.SetValue('02/04/50');
        Observer.Observe('date 50', Pg.DateVarCtl.Value());
        Observer.Expect('27', '2/4/2027 5:06 PM');
        Observer.Expect('50', '2/4/1950 5:06 PM');
        Observer.Expect('no time', '2/4/2027 12:00 AM');
        Observer.Expect('bad|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30/27 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/30/27 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('bad|code', 'TestValidation');
        Observer.Expect('date 31', '2/4/2031');
        Observer.Expect('date 50', '2/4/1950');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeField_SetValueOnPagePart_AsOnList()
    var
        Pg: TestPage "TP DateTime Text Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Lines.First();
        Pg.Lines.DtCtl.SetValue('02/04/27 05:06 PM');
        Observer.Observe('27', Pg.Lines.DtCtl.Value());
        Pg.Lines.DtCtl.SetValue('02/04/50 17:06');
        Observer.Observe('50', Pg.Lines.DtCtl.Value());
        Pg.Lines.DtCtl.SetValue('02/04/27');
        Observer.Observe('no time', Pg.Lines.DtCtl.Value());
        Pg.Lines.DatCtl.SetValue('02/04/31');
        Observer.Observe('date 31', Pg.Lines.DatCtl.Value());
        asserterror Pg.Lines.DtCtl.SetValue('02/30/27 05:06 PM');
        Observer.ObserveError('bad');
        Observer.Expect('27', '2/4/2027 5:06 PM');
        Observer.Expect('50', '2/4/1950 5:06 PM');
        Observer.Expect('no time', '2/4/2027 12:00 AM');
        Observer.Expect('date 31', '2/4/2031');
        Observer.Expect('bad|text', 'Validation error for Field: DtCtl,  Message = ''Your entry of ''02/30/27 05:06 PM'' is not an acceptable value for ''Dt''. The value "02/30/27 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('bad|code', 'TestValidation');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValueOfCodeOrTypedValue_ReadAsTextOrKept()
    var
        Pg: TestPage "TP DateTime Text Card";
        TypedCode: Code[20];
    begin
        Initialize();
        Pg.OpenEdit();
        TypedCode := '02/04/31 17:06';
        Pg.DtVarCtl.SetValue(TypedCode);
        Observer.Observe('code', Pg.DtVarCtl.Value());
        Pg.DtVarCtl.SetValue(CreateDateTime(20310204D, 170600T));
        Observer.Observe('datetime', Pg.DtVarCtl.Value());
        TypedCode := '02/04/31';
        Pg.DateVarCtl.SetValue(TypedCode);
        Observer.Observe('code date', Pg.DateVarCtl.Value());
        Observer.Expect('code', '2/4/2031 5:06 PM');
        Observer.Expect('datetime', '2/4/2031 5:06 PM');
        Observer.Expect('code date', '2/4/2031');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValueOfVariantHoldingText_Refused()
    begin
        Initialize();
        TryVariant('02/04/27 05:06 PM');
        TryVariant('02/04/2027 05:06 PM');
        TryVariant('2/4/2027 5:06 PM');
        TryVariant('02/04/27 17:06');
        TryVariant('02/04/27');
        TryVariant('2027-02-04');
        TryVariant('2027-02-04 17:06');
        TryVariant('t');
        TryVariant('');
        TryVariant('2027-02-04T17:06:00Z');
        Observer.Expect('02/04/27 05:06 PM|text', 'The value "02/04/27 05:06 PM" can''t be evaluated into type DateTime.');
        Observer.Expect('02/04/27 05:06 PM|code', 'Evaluate:Conversion');
        Observer.Expect('02/04/27 05:06 PM|value', '');
        Observer.Expect('02/04/2027 05:06 PM|text', 'The value "02/04/2027 05:06 PM" can''t be evaluated into type DateTime.');
        Observer.Expect('02/04/2027 05:06 PM|code', 'Evaluate:Conversion');
        Observer.Expect('02/04/2027 05:06 PM|value', '');
        Observer.Expect('2/4/2027 5:06 PM|text', 'The value "2/4/2027 5:06 PM" can''t be evaluated into type DateTime.');
        Observer.Expect('2/4/2027 5:06 PM|code', 'Evaluate:Conversion');
        Observer.Expect('2/4/2027 5:06 PM|value', '');
        Observer.Expect('02/04/27 17:06|text', 'The value "02/04/27 17:06" can''t be evaluated into type DateTime.');
        Observer.Expect('02/04/27 17:06|code', 'Evaluate:Conversion');
        Observer.Expect('02/04/27 17:06|value', '');
        Observer.Expect('02/04/27|text', 'The value "02/04/27" can''t be evaluated into type DateTime.');
        Observer.Expect('02/04/27|code', 'Evaluate:Conversion');
        Observer.Expect('02/04/27|value', '');
        Observer.Expect('2027-02-04|text', 'The value "2027-02-04" can''t be evaluated into type DateTime.');
        Observer.Expect('2027-02-04|code', 'Evaluate:Conversion');
        Observer.Expect('2027-02-04|value', '');
        Observer.Expect('2027-02-04 17:06|text', 'The value "2027-02-04 17:06" can''t be evaluated into type DateTime.');
        Observer.Expect('2027-02-04 17:06|code', 'Evaluate:Conversion');
        Observer.Expect('2027-02-04 17:06|value', '');
        Observer.Expect('t|text', 'The value "t" can''t be evaluated into type DateTime.');
        Observer.Expect('t|code', 'Evaluate:Conversion');
        Observer.Expect('t|value', '');
        Observer.Expect('|text', 'The value "" can''t be evaluated into type DateTime.');
        Observer.Expect('|code', 'Evaluate:Conversion');
        Observer.Expect('|value', '');
        Observer.Expect('2027-02-04T17:06:00Z|text', 'The value "2027-02-04T17:06:00Z" can''t be evaluated into type DateTime.');
        Observer.Expect('2027-02-04T17:06:00Z|code', 'Evaluate:Conversion');
        Observer.Expect('2027-02-04T17:06:00Z|value', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeField_SetValueOfVariantHoldingText_Refused()
    var
        Card: TestPage "TP DateTime Text Card";
        List: TestPage "TP DateTime Text List";
        Dialog: TestPage "TP DateTime Text Dialog";
        Typed: Variant;
        TypedCode: Code[20];
    begin
        Initialize();
        Typed := '02/04/27 05:06 PM';
        Card.OpenEdit();
        Card.First();
        asserterror Card.DtCtl.SetValue(Typed);
        Observer.ObserveError('card');
        Observer.Observe('card|value', Card.DtCtl.Value());
        Card.Close();
        List.OpenEdit();
        List.First();
        asserterror List.DtCtl.SetValue(Typed);
        Observer.ObserveError('list');
        List.Close();
        Dialog.OpenEdit();
        asserterror Dialog.DtVarCtl.SetValue(Typed);
        Observer.ObserveError('dialog');
        Typed := '02/04/31';
        asserterror Dialog.DateVarCtl.SetValue(Typed);
        Observer.ObserveError('dialog date');
        TypedCode := '02/04/27 05:06 PM';
        Typed := TypedCode;
        asserterror Dialog.DtVarCtl.SetValue(Typed);
        Observer.ObserveError('dialog code');
        Dialog.Close();
        Observer.Expect('card|text', 'The value "02/04/27 05:06 PM" can''t be evaluated into type DateTime.');
        Observer.Expect('card|code', 'Evaluate:Conversion');
        Observer.Expect('card|value', '');
        Observer.Expect('list|text', 'The value "02/04/27 05:06 PM" can''t be evaluated into type DateTime.');
        Observer.Expect('list|code', 'Evaluate:Conversion');
        Observer.Expect('dialog|text', 'The value "02/04/27 05:06 PM" can''t be evaluated into type DateTime.');
        Observer.Expect('dialog|code', 'Evaluate:Conversion');
        Observer.Expect('dialog date|text', 'The format of the Date ''02/04/31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('dialog date|code', 'Evaluate:Conversion');
        Observer.Expect('dialog code|text', 'The value "02/04/27 05:06 PM" can''t be evaluated into type DateTime.');
        Observer.Expect('dialog code|code', 'Evaluate:Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure DateField_SetValueOfVariantHoldingText_Refused()
    var
        Card: TestPage "TP DateTime Text Card";
        List: TestPage "TP DateTime Text List";
        Typed: Variant;
    begin
        Initialize();
        Typed := '02/04/31';
        Card.OpenEdit();
        Card.First();
        asserterror Card.DatCtl.SetValue(Typed);
        Observer.ObserveError('card');
        Observer.Observe('card|value', Card.DatCtl.Value());
        asserterror Card.ClosingCtl.SetValue(Typed);
        Observer.ObserveError('closing dates');
        Card.Close();
        List.OpenEdit();
        List.First();
        asserterror List.DatCtl.SetValue(Typed);
        Observer.ObserveError('list');
        List.Close();
        Observer.Expect('card|text', 'The format of the Date ''02/04/31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('card|code', 'Evaluate:Conversion');
        Observer.Expect('card|value', '');
        Observer.Expect('closing dates|text', 'The format of the Date ''02/04/31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('closing dates|code', 'Evaluate:Conversion');
        Observer.Expect('list|text', 'The format of the Date ''02/04/31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('list|code', 'Evaluate:Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure DateControl_SetValueOfVariantHoldingText_Refused()
    begin
        Initialize();
        TryDateVariant('02/04/27');
        TryDateVariant('02/04/31');
        TryDateVariant('02/04/50');
        TryDateVariant('02/04/2027');
        TryDateVariant('2027-02-04');
        Observer.Expect('02/04/27|text', 'The format of the Date ''02/04/27'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('02/04/27|code', 'Evaluate:Conversion');
        Observer.Expect('02/04/27|value', '');
        Observer.Expect('02/04/31|text', 'The format of the Date ''02/04/31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('02/04/31|code', 'Evaluate:Conversion');
        Observer.Expect('02/04/31|value', '');
        Observer.Expect('02/04/50|text', 'The format of the Date ''02/04/50'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('02/04/50|code', 'Evaluate:Conversion');
        Observer.Expect('02/04/50|value', '');
        Observer.Expect('02/04/2027|text', 'The format of the Date ''02/04/2027'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('02/04/2027|code', 'Evaluate:Conversion');
        Observer.Expect('02/04/2027|value', '');
        Observer.Expect('2027-02-04|text', 'The format of the Date ''2027-02-04'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('2027-02-04|code', 'Evaluate:Conversion');
        Observer.Expect('2027-02-04|value', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValueUnderGlobalLanguage1031_MonthFirst()
    var
        Pg: TestPage "TP DateTime Text Card";
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1031);
        Pg.OpenEdit();
        Observer.Observe('27|set', Format(SetVar(Pg, '02/04/27 05:06 PM'), 0, 9));
        Observer.Observe('27', Pg.DtVarCtl.Value());
        Observer.Observe('31|set', Format(SetVar(Pg, '02/04/31 17:06'), 0, 9));
        Observer.Observe('31', Pg.DtVarCtl.Value());
        Observer.Observe('bad|set', Format(SetVar(Pg, '02/30/27 05:06 PM'), 0, 9));
        Observer.ObserveError('bad');
        Observer.Observe('date 31|set', Format(SetDate(Pg, '02/04/31'), 0, 9));
        Observer.Observe('date 31', Pg.DateVarCtl.Value());
        GlobalLanguage(Before);
        Observer.Expect('27|set', 'true');
        Observer.Expect('27', '2/4/2027 5:06 PM');
        Observer.Expect('31|set', 'true');
        Observer.Expect('31', '2/4/2031 5:06 PM');
        Observer.Expect('bad|set', 'false');
        Observer.Expect('bad|text', 'Überprüfungsfehler für das Feld ''DtVarCtl''. Fehlermeldung: Your entry of ''02/30/27 05:06 PM'' is not an acceptable value for ''DtVarCtl''. Der Wert „02/30/27 05:06 PM“ kann nicht in Typ DateTime ausgewertet werden.');
        Observer.Expect('bad|code', 'TestValidation');
        Observer.Expect('date 31|set', 'true');
        Observer.Expect('date 31', '2/4/2031');
        Observer.Verify();
    end;

    [Test]
    procedure DateField_SetValueOnCard_TwoDigitYear_StoredWithCentury()
    begin
        Initialize();
        TryDateField('02/04/27');
        TryDateField('02/04/31');
        TryDateField('02/04/49');
        TryDateField('02/04/50');
        Observer.Expect('02/04/27|ok', 'Yes');
        Observer.Expect('02/04/27|value', '2/4/2027');
        Observer.Expect('02/04/27|row', '2027-02-04');
        Observer.Expect('02/04/31|ok', 'Yes');
        Observer.Expect('02/04/31|value', '2/4/2031');
        Observer.Expect('02/04/31|row', '2031-02-04');
        Observer.Expect('02/04/49|ok', 'Yes');
        Observer.Expect('02/04/49|value', '2/4/2049');
        Observer.Expect('02/04/49|row', '2049-02-04');
        Observer.Expect('02/04/50|ok', 'Yes');
        Observer.Expect('02/04/50|value', '2/4/1950');
        Observer.Expect('02/04/50|row', '1950-02-04');
        Observer.Verify();
    end;

    [Test]
    procedure DateField_SetValueOnList_TwoDigitYear_StoredWithCentury()
    begin
        Initialize();
        TryDateList('02/04/27');
        TryDateList('02/04/31');
        TryDateList('02/04/49');
        TryDateList('02/04/50');
        Observer.Expect('02/04/27|ok', 'Yes');
        Observer.Expect('02/04/27|value', '2/4/2027');
        Observer.Expect('02/04/27|row', '2027-02-04');
        Observer.Expect('02/04/31|ok', 'Yes');
        Observer.Expect('02/04/31|value', '2/4/2031');
        Observer.Expect('02/04/31|row', '2031-02-04');
        Observer.Expect('02/04/49|ok', 'Yes');
        Observer.Expect('02/04/49|value', '2/4/2049');
        Observer.Expect('02/04/49|row', '2049-02-04');
        Observer.Expect('02/04/50|ok', 'Yes');
        Observer.Expect('02/04/50|value', '2/4/1950');
        Observer.Expect('02/04/50|row', '1950-02-04');
        Observer.Verify();
    end;

    [Test]
    procedure ClosingDatesControl_SetValue_TwoDigitYear_SameCentury()
    begin
        Initialize();
        TryClosing('02/04/31');
        TryClosing('02/04/50');
        TryClosing('C02/04/27');
        TryClosing('C02/04/31');
        TryClosing('C02/04/49');
        TryClosing('C02/04/50');
        Observer.Expect('02/04/31|ok', 'Yes');
        Observer.Expect('02/04/31|value', '2/4/2031');
        Observer.Expect('02/04/31|stored', '2031-02-04 No');
        Observer.Expect('02/04/50|ok', 'Yes');
        Observer.Expect('02/04/50|value', '2/4/1950');
        Observer.Expect('02/04/50|stored', '1950-02-04 No');
        Observer.Expect('C02/04/27|ok', 'Yes');
        Observer.Expect('C02/04/27|value', 'C2/4/2027');
        Observer.Expect('C02/04/27|stored', '2027-02-04 Yes');
        Observer.Expect('C02/04/31|ok', 'Yes');
        Observer.Expect('C02/04/31|value', 'C2/4/2031');
        Observer.Expect('C02/04/31|stored', '2031-02-04 Yes');
        Observer.Expect('C02/04/49|ok', 'Yes');
        Observer.Expect('C02/04/49|value', 'C2/4/2049');
        Observer.Expect('C02/04/49|stored', '2049-02-04 Yes');
        Observer.Expect('C02/04/50|ok', 'Yes');
        Observer.Expect('C02/04/50|value', 'C2/4/1950');
        Observer.Expect('C02/04/50|stored', '1950-02-04 Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RequestDateHandler')]
    procedure DateControl_SetValueOnRequestPage_TwoDigitYear_AsOnPage()
    begin
        Initialize();
        TryRequest('02/04/27');
        TryRequest('02/04/31');
        TryRequest('02/04/49');
        TryRequest('02/04/50');
        Observer.Expect('02/04/27|ok', 'Yes');
        Observer.Expect('02/04/27|value', '2/4/2027');
        Observer.Expect('02/04/31|ok', 'Yes');
        Observer.Expect('02/04/31|value', '2/4/2031');
        Observer.Expect('02/04/49|ok', 'Yes');
        Observer.Expect('02/04/49|value', '2/4/2049');
        Observer.Expect('02/04/50|ok', 'Yes');
        Observer.Expect('02/04/50|value', '2/4/1950');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure RequestDateHandler(var Req: TestRequestPage "TP DateTime Text Request")
    begin
        ObserveOutcome(RequestText, SetRequestDate(Req, RequestText));
        Observer.Observe(RequestText + '|value', Req.DateVarCtl.Value());
        Req.Cancel().Invoke();
    end;

    // ---- helpers: one fresh page per attempt; a refused text is observed instead of ending the test ----

    local procedure Initialize()
    var
        Row: Record "TP DateTime Text Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
    end;

    local procedure ObserveOutcome(Input: Text; Ok: Boolean)
    begin
        if Ok then
            Observer.Observe(Input + '|ok', 'Yes')
        else
            Observer.ObserveError(Input);
    end;

    local procedure TryVar(Input: Text)
    var
        Pg: TestPage "TP DateTime Text Card";
    begin
        Pg.OpenEdit();
        ObserveOutcome(Input, SetVar(Pg, Input));
        Observer.Observe(Input + '|value', Pg.DtVarCtl.Value());
        Observer.Observe(Input + '|stored', Pg.StoredCtl.Value());
        Pg.Close();
    end;

    local procedure TryVariant(Input: Text)
    var
        Pg: TestPage "TP DateTime Text Card";
        Typed: Variant;
    begin
        Typed := Input;
        Pg.OpenEdit();
        ObserveOutcome(Input, SetVariant(Pg, Typed));
        Observer.Observe(Input + '|value', Pg.DtVarCtl.Value());
        Pg.Close();
    end;

    local procedure TryDateVariant(Input: Text)
    var
        Pg: TestPage "TP DateTime Text Card";
        Typed: Variant;
    begin
        Typed := Input;
        Pg.OpenEdit();
        ObserveOutcome(Input, SetDateVariant(Pg, Typed));
        Observer.Observe(Input + '|value', Pg.DateVarCtl.Value());
        Pg.Close();
    end;

    // The date the client fills in depends on the day of the run: only its relation to that day is observed.
    local procedure TryRelative(Input: Text)
    var
        Pg: TestPage "TP DateTime Text Card";
        Stored: Text;
    begin
        Pg.OpenEdit();
        ObserveOutcome(Input, SetVar(Pg, Input));
        Stored := Pg.StoredCtl.Value();
        Stored := Stored.Replace(Format(Today(), 0, 9), '<today>').Replace(Format(WorkDate(), 0, 9), '<workdate>');
        Stored := Stored.Replace(Format(Date2DMY(Today(), 3)) + '-', '<this year>-');
        Observer.Observe(Input + '|stored', Stored);
        Pg.Close();
    end;

    local procedure TryDate(Input: Text)
    var
        Pg: TestPage "TP DateTime Text Card";
    begin
        Pg.OpenEdit();
        ObserveOutcome(Input, SetDate(Pg, Input));
        Observer.Observe(Input + '|value', Pg.DateVarCtl.Value());
        Observer.Observe(Input + '|stored', Pg.StoredCtl.Value());
        Pg.Close();
    end;

    local procedure TryField(Input: Text)
    var
        Row: Record "TP DateTime Text Row";
        Pg: TestPage "TP DateTime Text Card";
    begin
        Row.Get(1);
        Row.Dt := 0DT;
        Row.Modify();
        Commit();
        Pg.OpenEdit();
        Pg.GoToRecord(Row);
        ObserveOutcome(Input, SetField(Pg, Input));
        Observer.Observe(Input + '|value', Pg.DtCtl.Value());
        Pg.Close();
        ObserveRow(Input);
    end;

    local procedure TryList(Input: Text)
    var
        Row: Record "TP DateTime Text Row";
        Pg: TestPage "TP DateTime Text List";
    begin
        Row.Get(1);
        Row.Dt := 0DT;
        Row.Modify();
        Commit();
        Pg.OpenEdit();
        Pg.GoToRecord(Row);
        ObserveOutcome(Input, SetList(Pg, Input));
        Observer.Observe(Input + '|value', Pg.DtCtl.Value());
        Pg.Close();
        ObserveRow(Input);
    end;

    local procedure ObserveRow(Input: Text)
    var
        Row: Record "TP DateTime Text Row";
    begin
        Row.Get(1);
        if Row.Dt = 0DT then
            Observer.Observe(Input + '|row', '0DT')
        else
            Observer.Observe(Input + '|row', Format(DT2Date(Row.Dt), 0, 9) + ' ' + Format(DT2Time(Row.Dt), 0, 9));
    end;

    local procedure TryClosing(Input: Text)
    var
        Pg: TestPage "TP DateTime Text Card";
    begin
        Pg.OpenEdit();
        ObserveOutcome(Input, SetClosing(Pg, Input));
        Observer.Observe(Input + '|value', Pg.ClosingCtl.Value());
        Observer.Observe(Input + '|stored', Pg.StoredCtl.Value());
        Pg.Close();
    end;

    local procedure TryDateField(Input: Text)
    var
        Row: Record "TP DateTime Text Row";
        Pg: TestPage "TP DateTime Text Card";
    begin
        Row.Get(1);
        Row.Dat := 0D;
        Row.Modify();
        Commit();
        Pg.OpenEdit();
        Pg.GoToRecord(Row);
        ObserveOutcome(Input, SetDateField(Pg, Input));
        Observer.Observe(Input + '|value', Pg.DatCtl.Value());
        Pg.Close();
        ObserveDateRow(Input);
    end;

    local procedure TryDateList(Input: Text)
    var
        Row: Record "TP DateTime Text Row";
        Pg: TestPage "TP DateTime Text List";
    begin
        Row.Get(1);
        Row.Dat := 0D;
        Row.Modify();
        Commit();
        Pg.OpenEdit();
        Pg.GoToRecord(Row);
        ObserveOutcome(Input, SetDateList(Pg, Input));
        Observer.Observe(Input + '|value', Pg.DatCtl.Value());
        Pg.Close();
        ObserveDateRow(Input);
    end;

    local procedure ObserveDateRow(Input: Text)
    var
        Row: Record "TP DateTime Text Row";
    begin
        Row.Get(1);
        Observer.Observe(Input + '|row', Format(Row.Dat, 0, 9));
    end;

    [TryFunction]
    local procedure SetClosing(var Pg: TestPage "TP DateTime Text Card"; Input: Text)
    begin
        Pg.ClosingCtl.SetValue(Input);
    end;

    [TryFunction]
    local procedure SetDateField(var Pg: TestPage "TP DateTime Text Card"; Input: Text)
    begin
        Pg.DatCtl.SetValue(Input);
    end;

    [TryFunction]
    local procedure SetDateList(var Pg: TestPage "TP DateTime Text List"; Input: Text)
    begin
        Pg.DatCtl.SetValue(Input);
    end;

    [TryFunction]
    local procedure SetRequestDate(var Req: TestRequestPage "TP DateTime Text Request"; Input: Text)
    begin
        Req.DateVarCtl.SetValue(Input);
    end;

    local procedure TryRequest(Input: Text)
    var
        Request: Report "TP DateTime Text Request";
    begin
        RequestText := Input;
        Request.RunModal();
    end;

    [TryFunction]
    local procedure SetVar(var Pg: TestPage "TP DateTime Text Card"; Input: Text)
    begin
        Pg.DtVarCtl.SetValue(Input);
    end;

    [TryFunction]
    local procedure SetVariant(var Pg: TestPage "TP DateTime Text Card"; Typed: Variant)
    begin
        Pg.DtVarCtl.SetValue(Typed);
    end;

    [TryFunction]
    local procedure SetDateVariant(var Pg: TestPage "TP DateTime Text Card"; Typed: Variant)
    begin
        Pg.DateVarCtl.SetValue(Typed);
    end;

    [TryFunction]
    local procedure SetDate(var Pg: TestPage "TP DateTime Text Card"; Input: Text)
    begin
        Pg.DateVarCtl.SetValue(Input);
    end;

    [TryFunction]
    local procedure SetField(var Pg: TestPage "TP DateTime Text Card"; Input: Text)
    begin
        Pg.DtCtl.SetValue(Input);
    end;

    [TryFunction]
    local procedure SetList(var Pg: TestPage "TP DateTime Text List"; Input: Text)
    begin
        Pg.DtCtl.SetValue(Input);
    end;

    [TryFunction]
    local procedure SetRequest(var Req: TestRequestPage "TP DateTime Text Request"; Input: Text)
    begin
        Req.DtVarCtl.SetValue(Input);
    end;

    [TryFunction]
    local procedure TryAssertEquals(var Pg: TestPage "TP DateTime Text Card"; Expected: Text)
    begin
        Pg.DtVarCtl.AssertEquals(Expected);
    end;

    [TryFunction]
    local procedure TryAssertEqualsDt(var Pg: TestPage "TP DateTime Text Card"; Expected: DateTime)
    begin
        Pg.DtVarCtl.AssertEquals(Expected);
    end;
}
