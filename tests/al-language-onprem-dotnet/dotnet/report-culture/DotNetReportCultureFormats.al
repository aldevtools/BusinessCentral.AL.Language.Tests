// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-formatregion-property
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app
// local object: the FormatRegion property and the triggers and request pages of the reports 99438 and 99439 are under test
// Probe: the formats of the .NET culture that code of a report runs in, in every place of a report with a request page, and what
// happens when AL code changes them (CultureInfo.CurrentCulture.DateTimeFormat.ShortDatePattern, .NumberFormat.NumberDecimalSeparator).
// Area: the place of the write (the test, OnInitReport, the request page's OnInit, OnOpenPage, the request page handler, OnClosePage, OnPreReport,
// also after CurrReport.FormatRegion := de-DE or en-GB, OnAfterGetRecord) x a date pattern and a number separator x a report with
// FormatRegion = 'de-DE' and one without. Each cell reads the format in every later place, after the report and in the next run.
// An observation lists the places with the same text together: `OnInitReport, page OnInit: en-US 1/15/2023`.
// Measured on BC on Linux 29.0; the three versions of the CI run the same cells.
//   - The culture of a region is read-only: a write raises `Instance is read-only.` and changes nothing.
//   - Without a region the whole report and its request page have the session's own culture object: a write in any place counts in
//     every later one, after the report and in the next run.
//   - With the property the request page's OnInit still has the session's culture, as OnInitReport does; OnOpenPage, the handler and OnClosePage
//     have the region's.
//   - Other formats and Parse follow the region too (RcFormats_MoreTexts_*).
//   - A copy of the region's culture (Clone) can be changed, and a culture object that OnPreReport keeps gives the region's texts
//     after the report too (RcFormats_Copy_*).
//   - The list separator follows the region and is read-only there; RegionInfo.CurrentRegion stays US (RcFormats_Info_*, RcFormats_List_*).
// Possible Linux suspect: the long date of de-DE in RcFormats_NoWrite, RcFormats_MoreTexts_*, and AM/PM of en-GB in RcFormats_Copy_*.
// Not covered: a write in OnPreDataItem, OnPostDataItem and OnPostReport, other regions and other formats.
// BC versions: 27, 28, 29

dotnet
{
    assembly("mscorlib")
    {
        type("System.DateTime"; LtRfDateTime) { }
        type("System.Double"; LtRfDouble) { }
        type("System.Globalization.CultureInfo"; LtRfCulture) { }
        type("System.Globalization.DateTimeFormatInfo"; LtRfDateFormat) { }
        type("System.Globalization.NumberFormatInfo"; LtRfNumberFormat) { }
        type("System.Globalization.RegionInfo"; LtRfRegion) { }
        type("System.Globalization.TextInfo"; LtRfTextInfo) { }
    }
}

codeunit 99440 "DOT RcFormats Log"
{
    SingleInstance = true;

    var
        Lines: Text;
        Places: Text;
        Texts: Text;
        Kinds: Text;
        WritePlace: Text;
        WriteKind: Text;
        SetterRegion: Text;
        Kept: DotNet LtRfCulture;

    // `Kind` ('date' or 'number') is written at the first visit of `Place`; `Region` is set with CurrReport.FormatRegion at the start of OnPreReport.
    procedure Start(Place: Text; Kind: Text; Region: Text)
    begin
        Lines := '';
        Places := '';
        Texts := '';
        WritePlace := Place;
        WriteKind := Kind;
        if Kind <> '' then
            Kinds := Kind;
        SetterRegion := Region;
    end;

    procedure ForgetKind()
    begin
        Kinds := '';
    end;

    procedure Setter(): Text
    begin
        exit(SetterRegion);
    end;

    procedure Take(): Text
    begin
        CloseGroup();
        exit(Lines);
    end;

    procedure At(Place: Text)
    var
        Culture: DotNet LtRfCulture;
    begin
        if (Kinds = 'copy') and (Place in ['before', 'OnPreReport']) then
            Kept := Culture.CurrentCulture;
        if (Place = WritePlace) and (WriteKind <> '') then begin
            if TryWrite(WriteKind) then
                Place += ' written'
            else
                Place += ' not written (' + GetLastErrorText() + ')';
            WriteKind := '';
        end;
        if Here() <> Texts then begin
            CloseGroup();
            Texts := Here();
            Places := Place;
        end else
            Places += ', ' + Place;
    end;

    local procedure CloseGroup()
    begin
        if Places = '' then
            exit;
        if Lines <> '' then
            Lines += ' | ';
        Lines += Places + ': ' + Texts;
        Places := '';
        Texts := '';
    end;

    [TryFunction]
    local procedure TryWrite(Kind: Text)
    begin
        case Kind of
            'date':
                WriteDate('yyyy_MM_dd');
            'number':
                WriteNumber('#');
            'list':
                WriteList('#');
        end;
    end;

    procedure WriteList(Separator: Text)
    var
        Culture: DotNet LtRfCulture;
        TextInfo: DotNet LtRfTextInfo;
    begin
        TextInfo := Culture.CurrentCulture.TextInfo;
        TextInfo.ListSeparator := Separator;
    end;

    procedure WriteDate(Pattern: Text)
    var
        Culture: DotNet LtRfCulture;
        DateFormat: DotNet LtRfDateFormat;
    begin
        DateFormat := Culture.CurrentCulture.DateTimeFormat;
        DateFormat.ShortDatePattern := Pattern;
    end;

    procedure WriteNumber(Separator: Text)
    var
        Culture: DotNet LtRfCulture;
        NumberFormat: DotNet LtRfNumberFormat;
    begin
        NumberFormat := Culture.CurrentCulture.NumberFormat;
        NumberFormat.NumberDecimalSeparator := Separator;
    end;

    // The current culture with the short date or with -1234567.5, whichever the test writes the format of.
    local procedure Here(): Text
    var
        Culture: DotNet LtRfCulture;
        Dn: DotNet LtRfDateTime;
        Number: DotNet LtRfDouble;
    begin
        Dn := Dn.DateTime(2023, 1, 15, 15, 4, 5);
        Number := Number.Parse('-1234567.5', Culture.InvariantCulture);
        if Kinds = 'date' then
            exit(Culture.CurrentCulture.Name + ' ' + Dn.ToString('d'));
        if Kinds = 'more' then
            exit(More());
        if Kinds = 'copy' then
            exit(Copied());
        if Kinds = 'info' then
            exit(Info());
        if Kinds = 'list' then
            exit(Culture.CurrentCulture.Name + ' ' + Culture.CurrentCulture.TextInfo.ListSeparator);
        if Kinds = 'number' then
            exit(Culture.CurrentCulture.Name + ' ' + Number.ToString('N1'));
        exit(Culture.CurrentCulture.Name + ' [' + Number.ToString('N1') + '] [' + Number.ToString() + '] [' + Dn.ToString() + '] [' + Dn.ToString('D') + ']');
    end;

    // A changed copy of the current culture, the culture itself after that, its AM/PM, and the culture object that was kept last.
    local procedure Copied(): Text
    var
        Culture: DotNet LtRfCulture;
        Copy: DotNet LtRfCulture;
        DateFormat: DotNet LtRfDateFormat;
        NumberFormat: DotNet LtRfNumberFormat;
        Dn: DotNet LtRfDateTime;
        Number: DotNet LtRfDouble;
        Result: Text;
    begin
        Dn := Dn.DateTime(2023, 1, 15, 15, 4, 5);
        Number := Number.Parse('1234.5', Culture.InvariantCulture);
        Copy := Culture.CurrentCulture.Clone();
        DateFormat := Copy.DateTimeFormat;
        DateFormat.ShortDatePattern := 'yyyy_MM_dd';
        NumberFormat := Copy.NumberFormat;
        NumberFormat.NumberDecimalSeparator := '#';
        Result := Copy.Name + ' [' + Dn.ToString('d', Copy) + '] [' + Dn.ToString('dddd', Copy) + '] [' + Number.ToString('N1', Copy) + ']';
        Result += ' [' + Dn.ToString('d') + '] [' + Number.ToString() + '] [' + Dn.ToString('tt') + ']';
        exit(Result + ' kept ' + Kept.Name + ' [' + Dn.ToString('d', Kept) + '] [' + Number.ToString(Kept) + ']');
    end;

    // Settings of the culture beside its formats, and the region .NET derives from the current culture.
    local procedure Info(): Text
    var
        Culture: DotNet LtRfCulture;
        Region: DotNet LtRfRegion;
        Result: Text;
    begin
        Culture := Culture.CurrentCulture;
        Result := Culture.Name + ' [' + Culture.TextInfo.ListSeparator + '] [' + Culture.Parent.Name + ']';
        if Culture.IsReadOnly then
            Result += ' read-only';
        exit(Result + ' region ' + Region.CurrentRegion.Name + ' [' + Region.CurrentRegion.CurrencySymbol + ']');
    end;

    // Other standard and custom formats, and texts read back: 2023-01-15 15:04:05, 1234.5, `03/04/2023`, `1,234.5`.
    local procedure More(): Text
    var
        Culture: DotNet LtRfCulture;
        Dn: DotNet LtRfDateTime;
        Number: DotNet LtRfDouble;
        Result: Text;
        Form: Text;
    begin
        Dn := Dn.DateTime(2023, 1, 15, 15, 4, 5);
        Number := Number.Parse('1234.5', Culture.InvariantCulture);
        Result := Culture.CurrentCulture.Name;
        foreach Form in 'f;F;g;G;M;Y;ddd;MMM;dd/MM/yyyy;HH:mm;yyyy-MM-dd'.Split(';') do
            Result += ' [' + Dn.ToString(Form) + ']';
        foreach Form in 'N0;F2;E2;#,##0.00'.Split(';') do
            Result += ' [' + Number.ToString(Form) + ']';
        Dn := Dn.Parse('03/04/2023');
        Number := Number.Parse('1,234');
        exit(Result + ' [month ' + Dn.ToString('%M') + '] [' + Number.ToString('0.000', Culture.InvariantCulture) + ']');
    end;
}

report 99438 "DOT RcFormats De"
{
    ProcessingOnly = true;
    FormatRegion = 'de-DE';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            trigger OnPreDataItem()
            begin
                L.At('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                if Number = 1 then
                    L.At('OnAfterGetRecord 1')
                else
                    L.At('OnAfterGetRecord 2');
            end;

            trigger OnPostDataItem()
            begin
                L.At('OnPostDataItem');
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            L.At('page OnInit');
        end;

        trigger OnOpenPage()
        begin
            L.At('OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            L.At('OnClosePage');
        end;
    }

    trigger OnInitReport()
    begin
        L.At('OnInitReport');
    end;

    trigger OnPreReport()
    begin
        if L.Setter() <> '' then
            CurrReport.FormatRegion := L.Setter();
        L.At('OnPreReport');
        L.At('OnPreReport again');
    end;

    trigger OnPostReport()
    begin
        L.At('OnPostReport');
    end;

    var
        L: Codeunit "DOT RcFormats Log";
}

report 99439 "DOT RcFormats None"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            trigger OnPreDataItem()
            begin
                L.At('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                if Number = 1 then
                    L.At('OnAfterGetRecord 1')
                else
                    L.At('OnAfterGetRecord 2');
            end;

            trigger OnPostDataItem()
            begin
                L.At('OnPostDataItem');
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            L.At('page OnInit');
        end;

        trigger OnOpenPage()
        begin
            L.At('OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            L.At('OnClosePage');
        end;
    }

    trigger OnInitReport()
    begin
        L.At('OnInitReport');
    end;

    trigger OnPreReport()
    begin
        if L.Setter() <> '' then
            CurrReport.FormatRegion := L.Setter();
        L.At('OnPreReport');
        L.At('OnPreReport again');
    end;

    trigger OnPostReport()
    begin
        L.At('OnPostReport');
    end;

    var
        L: Codeunit "DOT RcFormats Log";
}

codeunit 99441 "DOT RcFormats Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "DOT RcFormats Log";

    local procedure Both(Place: Text; Kind: Text; var Obs: Codeunit "Probe Observer")
    begin
        L.ForgetKind();
        RunOne('de-DE', Report::"DOT RcFormats De", Place, Kind, '', Obs);
        RunOne('none', Report::"DOT RcFormats None", Place, Kind, '', Obs);
    end;

    // A run with the write, the culture after it, and a second run without a write. Then the session's settings are put back.
    local procedure RunOne(Name: Text; Id: Integer; Place: Text; Kind: Text; Region: Text; var Obs: Codeunit "Probe Observer")
    begin
        L.Start(Place, Kind, Region);
        L.At('before');
        Report.Run(Id, true);
        L.At('after');
        Obs.Observe(Name, L.Take());
        L.Start('', '', Region);
        Report.Run(Id, true);
        L.At('after');
        Obs.Observe(Name + ', next run', L.Take());
        L.WriteDate('M/d/yyyy');
        L.WriteNumber('.');
        L.WriteList(',');
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_NoWrite()
    var
        Obs: Codeunit "Probe Observer";
    begin
        Both('', '', Obs);
        Obs.Expect('de-DE', 'before, OnInitReport, page OnInit: en-US [-1,234,567.5] [-1234567.5] [1/15/2023 3:04:05 PM] [Sunday, January 15, 2023] | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE [-1.234.567,5] [-1234567,5] [15.01.2023 15:04:05] [Sonntag, 15. Januar 2023] | after: en-US [-1,234,567.5] [-1234567.5] [1/15/2023 3:04:05 PM] [Sunday, January 15, 2023]');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US [-1,234,567.5] [-1234567.5] [1/15/2023 3:04:05 PM] [Sunday, January 15, 2023] | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE [-1.234.567,5] [-1234567,5] [15.01.2023 15:04:05] [Sonntag, 15. Januar 2023] | after: en-US [-1,234,567.5] [-1234567.5] [1/15/2023 3:04:05 PM] [Sunday, January 15, 2023]');
        Obs.Expect('none', 'before, OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US [-1,234,567.5] [-1234567.5] [1/15/2023 3:04:05 PM] [Sunday, January 15, 2023]');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US [-1,234,567.5] [-1234567.5] [1/15/2023 3:04:05 PM] [Sunday, January 15, 2023]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_Date_OnInitReport()
    var
        Obs: Codeunit "Probe Observer";
    begin
        Both('OnInitReport', 'date', Obs);
        Obs.Expect('de-DE', 'before: en-US 1/15/2023 | OnInitReport written, page OnInit: en-US 2023_01_15 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE 15.01.2023 | after: en-US 2023_01_15');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US 2023_01_15 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE 15.01.2023 | after: en-US 2023_01_15');
        Obs.Expect('none', 'before: en-US 1/15/2023 | OnInitReport written, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US 2023_01_15');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US 2023_01_15');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_Number_OnInitReport()
    var
        Obs: Codeunit "Probe Observer";
    begin
        Both('OnInitReport', 'number', Obs);
        Obs.Expect('de-DE', 'before: en-US -1,234,567.5 | OnInitReport written, page OnInit: en-US -1,234,567#5 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE -1.234.567,5 | after: en-US -1,234,567#5');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US -1,234,567#5 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE -1.234.567,5 | after: en-US -1,234,567#5');
        Obs.Expect('none', 'before: en-US -1,234,567.5 | OnInitReport written, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US -1,234,567#5');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US -1,234,567#5');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_Date_PageOnInit()
    var
        Obs: Codeunit "Probe Observer";
    begin
        Both('page OnInit', 'date', Obs);
        Obs.Expect('de-DE', 'before, OnInitReport: en-US 1/15/2023 | page OnInit written: en-US 2023_01_15 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE 15.01.2023 | after: en-US 2023_01_15');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US 2023_01_15 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE 15.01.2023 | after: en-US 2023_01_15');
        Obs.Expect('none', 'before, OnInitReport: en-US 1/15/2023 | page OnInit written, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US 2023_01_15');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US 2023_01_15');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_Number_PageOnInit()
    var
        Obs: Codeunit "Probe Observer";
    begin
        Both('page OnInit', 'number', Obs);
        Obs.Expect('de-DE', 'before, OnInitReport: en-US -1,234,567.5 | page OnInit written: en-US -1,234,567#5 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE -1.234.567,5 | after: en-US -1,234,567#5');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US -1,234,567#5 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE -1.234.567,5 | after: en-US -1,234,567#5');
        Obs.Expect('none', 'before, OnInitReport: en-US -1,234,567.5 | page OnInit written, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US -1,234,567#5');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US -1,234,567#5');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_Date_OnOpenPage()
    var
        Obs: Codeunit "Probe Observer";
    begin
        Both('OnOpenPage', 'date', Obs);
        Obs.Expect('de-DE', 'before, OnInitReport, page OnInit: en-US 1/15/2023 | OnOpenPage not written (A call to System.Globalization.DateTimeFormatInfo.ShortDatePattern failed with this message: Instance is read-only.), handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE 15.01.2023 | after: en-US 1/15/2023');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US 1/15/2023 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE 15.01.2023 | after: en-US 1/15/2023');
        Obs.Expect('none', 'before, OnInitReport, page OnInit: en-US 1/15/2023 | OnOpenPage written, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US 2023_01_15');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US 2023_01_15');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_Number_OnOpenPage()
    var
        Obs: Codeunit "Probe Observer";
    begin
        Both('OnOpenPage', 'number', Obs);
        Obs.Expect('de-DE', 'before, OnInitReport, page OnInit: en-US -1,234,567.5 | OnOpenPage not written (A call to System.Globalization.NumberFormatInfo.NumberDecimalSeparator failed with this message: Instance is read-only.), handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE -1.234.567,5 | after: en-US -1,234,567.5');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US -1,234,567.5 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE -1.234.567,5 | after: en-US -1,234,567.5');
        Obs.Expect('none', 'before, OnInitReport, page OnInit: en-US -1,234,567.5 | OnOpenPage written, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US -1,234,567#5');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US -1,234,567#5');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_Date_Handler()
    var
        Obs: Codeunit "Probe Observer";
    begin
        Both('handler', 'date', Obs);
        Obs.Expect('de-DE', 'before, OnInitReport, page OnInit: en-US 1/15/2023 | OnOpenPage, handler not written (A call to System.Globalization.DateTimeFormatInfo.ShortDatePattern failed with this message: Instance is read-only.), OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE 15.01.2023 | after: en-US 1/15/2023');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US 1/15/2023 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE 15.01.2023 | after: en-US 1/15/2023');
        Obs.Expect('none', 'before, OnInitReport, page OnInit, OnOpenPage: en-US 1/15/2023 | handler written, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US 2023_01_15');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US 2023_01_15');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_Number_Handler()
    var
        Obs: Codeunit "Probe Observer";
    begin
        Both('handler', 'number', Obs);
        Obs.Expect('de-DE', 'before, OnInitReport, page OnInit: en-US -1,234,567.5 | OnOpenPage, handler not written (A call to System.Globalization.NumberFormatInfo.NumberDecimalSeparator failed with this message: Instance is read-only.), OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE -1.234.567,5 | after: en-US -1,234,567.5');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US -1,234,567.5 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE -1.234.567,5 | after: en-US -1,234,567.5');
        Obs.Expect('none', 'before, OnInitReport, page OnInit, OnOpenPage: en-US -1,234,567.5 | handler written, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US -1,234,567#5');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US -1,234,567#5');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_Date_OnClosePage()
    var
        Obs: Codeunit "Probe Observer";
    begin
        Both('OnClosePage', 'date', Obs);
        Obs.Expect('de-DE', 'before, OnInitReport, page OnInit: en-US 1/15/2023 | OnOpenPage, handler, OnClosePage not written (A call to System.Globalization.DateTimeFormatInfo.ShortDatePattern failed with this message: Instance is read-only.), OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE 15.01.2023 | after: en-US 1/15/2023');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US 1/15/2023 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE 15.01.2023 | after: en-US 1/15/2023');
        Obs.Expect('none', 'before, OnInitReport, page OnInit, OnOpenPage, handler: en-US 1/15/2023 | OnClosePage written, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US 2023_01_15');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US 2023_01_15');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_Number_OnClosePage()
    var
        Obs: Codeunit "Probe Observer";
    begin
        Both('OnClosePage', 'number', Obs);
        Obs.Expect('de-DE', 'before, OnInitReport, page OnInit: en-US -1,234,567.5 | OnOpenPage, handler, OnClosePage not written (A call to System.Globalization.NumberFormatInfo.NumberDecimalSeparator failed with this message: Instance is read-only.), OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE -1.234.567,5 | after: en-US -1,234,567.5');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US -1,234,567.5 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE -1.234.567,5 | after: en-US -1,234,567.5');
        Obs.Expect('none', 'before, OnInitReport, page OnInit, OnOpenPage, handler: en-US -1,234,567.5 | OnClosePage written, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US -1,234,567#5');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US -1,234,567#5');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_Date_OnPreReport()
    var
        Obs: Codeunit "Probe Observer";
    begin
        Both('OnPreReport', 'date', Obs);
        Obs.Expect('de-DE', 'before, OnInitReport, page OnInit: en-US 1/15/2023 | OnOpenPage, handler, OnClosePage, OnPreReport not written (A call to System.Globalization.DateTimeFormatInfo.ShortDatePattern failed with this message: Instance is read-only.), OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE 15.01.2023 | after: en-US 1/15/2023');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US 1/15/2023 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE 15.01.2023 | after: en-US 1/15/2023');
        Obs.Expect('none', 'before, OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage: en-US 1/15/2023 | OnPreReport written, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US 2023_01_15');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US 2023_01_15');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_Number_OnPreReport()
    var
        Obs: Codeunit "Probe Observer";
    begin
        Both('OnPreReport', 'number', Obs);
        Obs.Expect('de-DE', 'before, OnInitReport, page OnInit: en-US -1,234,567.5 | OnOpenPage, handler, OnClosePage, OnPreReport not written (A call to System.Globalization.NumberFormatInfo.NumberDecimalSeparator failed with this message: Instance is read-only.), OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE -1.234.567,5 | after: en-US -1,234,567.5');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US -1,234,567.5 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE -1.234.567,5 | after: en-US -1,234,567.5');
        Obs.Expect('none', 'before, OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage: en-US -1,234,567.5 | OnPreReport written, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US -1,234,567#5');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US -1,234,567#5');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_Date_OnAfterGetRecord()
    var
        Obs: Codeunit "Probe Observer";
    begin
        Both('OnAfterGetRecord 1', 'date', Obs);
        Obs.Expect('de-DE', 'before, OnInitReport, page OnInit: en-US 1/15/2023 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1 not written (A call to System.Globalization.DateTimeFormatInfo.ShortDatePattern failed with this message: Instance is read-only.), OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE 15.01.2023 | after: en-US 1/15/2023');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US 1/15/2023 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE 15.01.2023 | after: en-US 1/15/2023');
        Obs.Expect('none', 'before, OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem: en-US 1/15/2023 | OnAfterGetRecord 1 written, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US 2023_01_15');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US 2023_01_15');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_Number_OnAfterGetRecord()
    var
        Obs: Codeunit "Probe Observer";
    begin
        Both('OnAfterGetRecord 1', 'number', Obs);
        Obs.Expect('de-DE', 'before, OnInitReport, page OnInit: en-US -1,234,567.5 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1 not written (A call to System.Globalization.NumberFormatInfo.NumberDecimalSeparator failed with this message: Instance is read-only.), OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE -1.234.567,5 | after: en-US -1,234,567.5');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US -1,234,567.5 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE -1.234.567,5 | after: en-US -1,234,567.5');
        Obs.Expect('none', 'before, OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem: en-US -1,234,567.5 | OnAfterGetRecord 1 written, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US -1,234,567#5');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US -1,234,567#5');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_Date_Session()
    var
        Obs: Codeunit "Probe Observer";
    begin
        Both('before', 'date', Obs);
        Obs.Expect('de-DE', 'before written, OnInitReport, page OnInit: en-US 2023_01_15 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE 15.01.2023 | after: en-US 2023_01_15');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US 2023_01_15 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE 15.01.2023 | after: en-US 2023_01_15');
        Obs.Expect('none', 'before written, OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US 2023_01_15');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US 2023_01_15');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_Number_Session()
    var
        Obs: Codeunit "Probe Observer";
    begin
        Both('before', 'number', Obs);
        Obs.Expect('de-DE', 'before written, OnInitReport, page OnInit: en-US -1,234,567#5 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE -1.234.567,5 | after: en-US -1,234,567#5');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US -1,234,567#5 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE -1.234.567,5 | after: en-US -1,234,567#5');
        Obs.Expect('none', 'before written, OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US -1,234,567#5');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US -1,234,567#5');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_Date_SetterdeDE()
    var
        Obs: Codeunit "Probe Observer";
    begin
        RunOne('none', Report::"DOT RcFormats None", 'OnPreReport', 'date', 'de-DE', Obs);
        RunOne('de-DE', Report::"DOT RcFormats De", 'OnPreReport', 'date', 'de-DE', Obs);
        Obs.Expect('none', 'before, OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage: en-US 1/15/2023 | OnPreReport not written (A call to System.Globalization.DateTimeFormatInfo.ShortDatePattern failed with this message: Instance is read-only.), OnPreReport again: de-DE 15.01.2023 | OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US 1/15/2023');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage: en-US 1/15/2023 | OnPreReport, OnPreReport again: de-DE 15.01.2023 | OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US 1/15/2023');
        Obs.Expect('de-DE', 'before, OnInitReport, page OnInit: en-US 1/15/2023 | OnOpenPage, handler, OnClosePage, OnPreReport not written (A call to System.Globalization.DateTimeFormatInfo.ShortDatePattern failed with this message: Instance is read-only.), OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE 15.01.2023 | after: en-US 1/15/2023');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US 1/15/2023 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE 15.01.2023 | after: en-US 1/15/2023');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_Number_SetterdeDE()
    var
        Obs: Codeunit "Probe Observer";
    begin
        RunOne('none', Report::"DOT RcFormats None", 'OnPreReport', 'number', 'de-DE', Obs);
        RunOne('de-DE', Report::"DOT RcFormats De", 'OnPreReport', 'number', 'de-DE', Obs);
        Obs.Expect('none', 'before, OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage: en-US -1,234,567.5 | OnPreReport not written (A call to System.Globalization.NumberFormatInfo.NumberDecimalSeparator failed with this message: Instance is read-only.), OnPreReport again: de-DE -1.234.567,5 | OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US -1,234,567.5');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage: en-US -1,234,567.5 | OnPreReport, OnPreReport again: de-DE -1.234.567,5 | OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US -1,234,567.5');
        Obs.Expect('de-DE', 'before, OnInitReport, page OnInit: en-US -1,234,567.5 | OnOpenPage, handler, OnClosePage, OnPreReport not written (A call to System.Globalization.NumberFormatInfo.NumberDecimalSeparator failed with this message: Instance is read-only.), OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE -1.234.567,5 | after: en-US -1,234,567.5');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US -1,234,567.5 | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE -1.234.567,5 | after: en-US -1,234,567.5');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_Date_SetterenGB()
    var
        Obs: Codeunit "Probe Observer";
    begin
        RunOne('none', Report::"DOT RcFormats None", 'OnPreReport', 'date', 'en-GB', Obs);
        RunOne('de-DE', Report::"DOT RcFormats De", 'OnPreReport', 'date', 'en-GB', Obs);
        Obs.Expect('none', 'before, OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage: en-US 1/15/2023 | OnPreReport not written (A call to System.Globalization.DateTimeFormatInfo.ShortDatePattern failed with this message: Instance is read-only.), OnPreReport again: en-GB 15/01/2023 | OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US 1/15/2023');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage: en-US 1/15/2023 | OnPreReport, OnPreReport again: en-GB 15/01/2023 | OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US 1/15/2023');
        Obs.Expect('de-DE', 'before, OnInitReport, page OnInit: en-US 1/15/2023 | OnOpenPage, handler, OnClosePage: de-DE 15.01.2023 | OnPreReport not written (A call to System.Globalization.DateTimeFormatInfo.ShortDatePattern failed with this message: Instance is read-only.), OnPreReport again: en-GB 15/01/2023 | OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE 15.01.2023 | after: en-US 1/15/2023');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US 1/15/2023 | OnOpenPage, handler, OnClosePage: de-DE 15.01.2023 | OnPreReport, OnPreReport again: en-GB 15/01/2023 | OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE 15.01.2023 | after: en-US 1/15/2023');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_Number_SetterenGB()
    var
        Obs: Codeunit "Probe Observer";
    begin
        RunOne('none', Report::"DOT RcFormats None", 'OnPreReport', 'number', 'en-GB', Obs);
        RunOne('de-DE', Report::"DOT RcFormats De", 'OnPreReport', 'number', 'en-GB', Obs);
        Obs.Expect('none', 'before, OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage: en-US -1,234,567.5 | OnPreReport not written (A call to System.Globalization.NumberFormatInfo.NumberDecimalSeparator failed with this message: Instance is read-only.), OnPreReport again: en-GB -1,234,567.5 | OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US -1,234,567.5');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage: en-US -1,234,567.5 | OnPreReport, OnPreReport again: en-GB -1,234,567.5 | OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US -1,234,567.5');
        Obs.Expect('de-DE', 'before, OnInitReport, page OnInit: en-US -1,234,567.5 | OnOpenPage, handler, OnClosePage: de-DE -1.234.567,5 | OnPreReport not written (A call to System.Globalization.NumberFormatInfo.NumberDecimalSeparator failed with this message: Instance is read-only.), OnPreReport again: en-GB -1,234,567.5 | OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE -1.234.567,5 | after: en-US -1,234,567.5');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US -1,234,567.5 | OnOpenPage, handler, OnClosePage: de-DE -1.234.567,5 | OnPreReport, OnPreReport again: en-GB -1,234,567.5 | OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE -1.234.567,5 | after: en-US -1,234,567.5');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe')]
    procedure RcFormats_MoreTexts_PropertyDe()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start('', 'more', '');
        Report.Run(Report::"DOT RcFormats De", true);
        Obs.Observe('texts', L.Take());
        Obs.Expect('texts', 'OnInitReport, page OnInit: en-US [Sunday, January 15, 2023 3:04 PM] [Sunday, January 15, 2023 3:04:05 PM] [1/15/2023 3:04 PM] [1/15/2023 3:04:05 PM] [January 15] [January 2023] [Sun] [Jan] [15/01/2023] [15:04] [2023-01-15] [1,234] [1234.50] [1.23E+003] [1,234.50] [month 3] [1234.000] | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE [Sonntag, 15. Januar 2023 15:04] [Sonntag, 15. Januar 2023 15:04:05] [15.01.2023 15:04] [15.01.2023 15:04:05] [15. Januar] [Januar 2023] [So] [Jan] [15.01.2023] [15:04] [2023-01-15] [1.234] [1234,50] [1,23E+003] [1.234,50] [month 4] [1.234]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerNone')]
    procedure RcFormats_MoreTexts_SetterEnGB()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start('', 'more', 'en-GB');
        Report.Run(Report::"DOT RcFormats None", true);
        Obs.Observe('texts', L.Take());
        Obs.Expect('texts', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage: en-US [Sunday, January 15, 2023 3:04 PM] [Sunday, January 15, 2023 3:04:05 PM] [1/15/2023 3:04 PM] [1/15/2023 3:04:05 PM] [January 15] [January 2023] [Sun] [Jan] [15/01/2023] [15:04] [2023-01-15] [1,234] [1234.50] [1.23E+003] [1,234.50] [month 3] [1234.000] | OnPreReport, OnPreReport again: en-GB [15 January 2023 15:04] [15 January 2023 15:04:05] [15/01/2023 15:04] [15/01/2023 15:04:05] [15 January] [January 2023] [Sun] [Jan] [15/01/2023] [15:04] [2023-01-15] [1,234] [1234.50] [1.23E+003] [1,234.50] [month 4] [1234.000] | OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: en-US [Sunday, January 15, 2023 3:04 PM] [Sunday, January 15, 2023 3:04:05 PM] [1/15/2023 3:04 PM] [1/15/2023 3:04:05 PM] [January 15] [January 2023] [Sun] [Jan] [15/01/2023] [15:04] [2023-01-15] [1,234] [1234.50] [1.23E+003] [1,234.50] [month 3] [1234.000]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerNone')]
    procedure RcFormats_MoreTexts_SetterDe()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start('', 'more', 'de-DE');
        Report.Run(Report::"DOT RcFormats None", true);
        Obs.Observe('texts', L.Take());
        Obs.Expect('texts', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage: en-US [Sunday, January 15, 2023 3:04 PM] [Sunday, January 15, 2023 3:04:05 PM] [1/15/2023 3:04 PM] [1/15/2023 3:04:05 PM] [January 15] [January 2023] [Sun] [Jan] [15/01/2023] [15:04] [2023-01-15] [1,234] [1234.50] [1.23E+003] [1,234.50] [month 3] [1234.000] | OnPreReport, OnPreReport again: de-DE [Sonntag, 15. Januar 2023 15:04] [Sonntag, 15. Januar 2023 15:04:05] [15.01.2023 15:04] [15.01.2023 15:04:05] [15. Januar] [Januar 2023] [So] [Jan] [15.01.2023] [15:04] [2023-01-15] [1.234] [1234,50] [1,23E+003] [1.234,50] [month 4] [1.234] | OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: en-US [Sunday, January 15, 2023 3:04 PM] [Sunday, January 15, 2023 3:04:05 PM] [1/15/2023 3:04 PM] [1/15/2023 3:04:05 PM] [January 15] [January 2023] [Sun] [Jan] [15/01/2023] [15:04] [2023-01-15] [1,234] [1234.50] [1.23E+003] [1,234.50] [month 3] [1234.000]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe')]
    procedure RcFormats_Copy_PropertyDe()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start('', 'copy', '');
        L.At('before');
        Report.Run(Report::"DOT RcFormats De", true);
        L.At('after');
        Obs.Observe('texts', L.Take());
        Obs.Expect('texts', 'before, OnInitReport, page OnInit: en-US [2023_01_15] [Sunday] [1,234#5] [1/15/2023] [1234.5] [PM] kept en-US [1/15/2023] [1234.5] | OnOpenPage, handler, OnClosePage: de-DE [2023_01_15] [Sonntag] [1.234#5] [15.01.2023] [1234,5] [PM] kept en-US [1/15/2023] [1234.5] | OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE [2023_01_15] [Sonntag] [1.234#5] [15.01.2023] [1234,5] [PM] kept de-DE [15.01.2023] [1234,5] | after: en-US [2023_01_15] [Sunday] [1,234#5] [1/15/2023] [1234.5] [PM] kept de-DE [15.01.2023] [1234,5]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerNone')]
    procedure RcFormats_Copy_SetterEnGB()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start('', 'copy', 'en-GB');
        L.At('before');
        Report.Run(Report::"DOT RcFormats None", true);
        L.At('after');
        Obs.Observe('texts', L.Take());
        Obs.Expect('texts', 'before, OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage: en-US [2023_01_15] [Sunday] [1,234#5] [1/15/2023] [1234.5] [PM] kept en-US [1/15/2023] [1234.5] | OnPreReport, OnPreReport again: en-GB [2023_01_15] [Sunday] [1,234#5] [15/01/2023] [1234.5] [pm] kept en-GB [15/01/2023] [1234.5] | OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US [2023_01_15] [Sunday] [1,234#5] [1/15/2023] [1234.5] [PM] kept en-GB [15/01/2023] [1234.5]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerNone')]
    procedure RcFormats_Copy_SetterDe()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start('', 'copy', 'de-DE');
        L.At('before');
        Report.Run(Report::"DOT RcFormats None", true);
        L.At('after');
        Obs.Observe('texts', L.Take());
        Obs.Expect('texts', 'before, OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage: en-US [2023_01_15] [Sunday] [1,234#5] [1/15/2023] [1234.5] [PM] kept en-US [1/15/2023] [1234.5] | OnPreReport, OnPreReport again: de-DE [2023_01_15] [Sonntag] [1.234#5] [15.01.2023] [1234,5] [PM] kept de-DE [15.01.2023] [1234,5] | OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US [2023_01_15] [Sunday] [1,234#5] [1/15/2023] [1234.5] [PM] kept de-DE [15.01.2023] [1234,5]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe')]
    procedure RcFormats_Info_PropertyDe()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start('', 'info', '');
        L.At('before');
        Report.Run(Report::"DOT RcFormats De", true);
        L.At('after');
        Obs.Observe('texts', L.Take());
        Obs.Expect('texts', 'before, OnInitReport, page OnInit: en-US [,] [en] region US [$] | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE [;] [de] read-only region US [$] | after: en-US [,] [en] region US [$]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerNone')]
    procedure RcFormats_Info_SetterEnGB()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start('', 'info', 'en-GB');
        L.At('before');
        Report.Run(Report::"DOT RcFormats None", true);
        L.At('after');
        Obs.Observe('texts', L.Take());
        Obs.Expect('texts', 'before, OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage: en-US [,] [en] region US [$] | OnPreReport, OnPreReport again: en-GB [,] [en] read-only region US [$] | OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US [,] [en] region US [$]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerNone')]
    procedure RcFormats_Info_SetterDe()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start('', 'info', 'de-DE');
        L.At('before');
        Report.Run(Report::"DOT RcFormats None", true);
        L.At('after');
        Obs.Observe('texts', L.Take());
        Obs.Expect('texts', 'before, OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage: en-US [,] [en] region US [$] | OnPreReport, OnPreReport again: de-DE [;] [de] read-only region US [$] | OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US [,] [en] region US [$]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_List_OnPreReport()
    var
        Obs: Codeunit "Probe Observer";
    begin
        Both('OnPreReport', 'list', Obs);
        Obs.Expect('de-DE', 'before, OnInitReport, page OnInit: en-US , | OnOpenPage, handler, OnClosePage, OnPreReport not written (A call to System.Globalization.TextInfo.ListSeparator failed with this message: Instance is read-only.), OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE ; | after: en-US ,');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US , | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE ; | after: en-US ,');
        Obs.Expect('none', 'before, OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage: en-US , | OnPreReport written, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US #');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US #');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandlerDe,PageHandlerNone')]
    procedure RcFormats_List_OnOpenPage()
    var
        Obs: Codeunit "Probe Observer";
    begin
        Both('OnOpenPage', 'list', Obs);
        Obs.Expect('de-DE', 'before, OnInitReport, page OnInit: en-US , | OnOpenPage not written (A call to System.Globalization.TextInfo.ListSeparator failed with this message: Instance is read-only.), handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE ; | after: en-US ,');
        Obs.Expect('de-DE, next run', 'OnInitReport, page OnInit: en-US , | OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport: de-DE ; | after: en-US ,');
        Obs.Expect('none', 'before, OnInitReport, page OnInit: en-US , | OnOpenPage written, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US #');
        Obs.Expect('none, next run', 'OnInitReport, page OnInit, OnOpenPage, handler, OnClosePage, OnPreReport, OnPreReport again, OnPreDataItem, OnAfterGetRecord 1, OnAfterGetRecord 2, OnPostDataItem, OnPostReport, after: en-US #');
        Obs.Verify();
    end;

    [RequestPageHandler]
    procedure PageHandlerDe(var ReqPage: TestRequestPage "DOT RcFormats De")
    begin
        L.At('handler');
        ReqPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure PageHandlerNone(var ReqPage: TestRequestPage "DOT RcFormats None")
    begin
        L.At('handler');
        ReqPage.OK().Invoke();
    end;
}
