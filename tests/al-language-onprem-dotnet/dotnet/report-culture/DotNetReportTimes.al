// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-formatregion-property
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app
// local object: the FormatRegion property, the triggers and the start of the reports and the events they raise are under test
// Probe: the culture and the character before AM and PM of .NET time texts in code of a report where the corpus did not read them yet
// (after corpus pull request 3143 and DotNetReportCulture.al).
// Area: a report without a region, every start (Run, RunModal, Execute, SaveAs, static and on a variable) x GlobalLanguage 1033 and 1031, and with a
// report extension, started by a trigger of another report, and with its request page shown; code outside a started run (the
// [ReportHandler] of RunRequestPage, the request page's OnInit, a SaveAs that is refused, a procedure of a report variable) x FormatRegion
// absent, de-DE, en-GB, en-US, fr-FR and ja-JP; the region (de-DE, en-GB, en-US) or language set on the variable before the procedure;
// a subscriber to the platform's SubstituteReport and to an event that each of these places raises; GlobalLanguage 1036, 2057, 1041 and
// 1025 in a test codeunit and in each of these places; Language 1031, or the region de-DE or en-GB, set in OnInitReport, OnOpenPage, OnPreReport,
// OnAfterGetRecord or on the variable, by start, and a second run of the variable.
// Each place reads CultureInfo.CurrentCulture.Name, DateTime.ToString() and ToString('t') of 2023-01-15 15:04:05. Places with the same texts stand together.
// Measured on BC on Linux 29.0; the three versions of the CI run the same cells.
//   - A report without a region has the session's culture in every place, with a plain space before PM, however it starts.
//   - Code of a report outside a started run has it too, whatever its FormatRegion property says, and so has OnInitReport. Only a region
//     set on the variable counts there, in the procedures of the report. The Language of the variable does not.
//   - No language changes any of this: not GlobalLanguage, nor the Language that the report, its request page or its variable sets.
//   - A region set on the variable or in OnInitReport counts from OnOpenPage on, one set on the request page from OnPreReport on, both also in the
//     report's procedures. One set in a trigger of the run counts for that trigger only, not for the next run. OnInitReport, the request page's
//     OnInit and a [ReportHandler] have the session's culture in each case.
//   - A Format of AL before the read changes the culture only after a region was set in a trigger of the run.
// Possible Linux suspect: U+0020 before PM (.NET's own en-US data have U+202F).
// A report with a layout renders nothing on Linux and OnPostReport does not run there: those cells leave OnPostReport out.
// Not covered: two layouts, an extension that adds one, a layout that the user selected.
// BC versions: 27, 28, 29

dotnet
{
    assembly("mscorlib")
    {
        type("System.DateTime"; LtRtDateTime) { }
        type("System.Globalization.CultureInfo"; LtRtCulture) { }
    }
}

codeunit 99449 "DOT RcTimes Log"
{
    SingleInstance = true;

    var
        Lines: Text;
        Places: Text;
        Last: Text;
        Raises: Boolean;
        Setting: Text;
        Formatting: Boolean;

    procedure Start(RaiseEvents: Boolean)
    begin
        Setting := '';
        Formatting := false;
        Lines := '';
        Places := '';
        Last := '';
        Raises := RaiseEvents;
    end;

    procedure FormatFirst()
    begin
        Formatting := true;
    end;

    procedure Formats(): Boolean
    begin
        exit(Formatting);
    end;

    procedure SetAt(Place: Text)
    begin
        Setting := Place;
    end;

    procedure Sets(Place: Text): Boolean
    begin
        exit(Setting = Place);
    end;

    procedure At(Place: Text)
    begin
        Add(Place);
        if Raises then
            InReportCode(Place);
    end;

    procedure Add(Place: Text)
    var
        Texts: Text;
    begin
        Texts := Here();
        if Texts = Last then begin
            Places += ', ' + Place;
            exit;
        end;
        CloseGroup();
        Last := Texts;
        Places := Place;
    end;

    procedure Take(): Text
    begin
        CloseGroup();
        exit(Lines);
    end;

    local procedure CloseGroup()
    begin
        if Places = '' then
            exit;
        if Lines <> '' then
            Lines += ' | ';
        Lines += Places + ': ' + Last;
        Places := '';
    end;

    // U+202F is written as <U+202F>, U+0020 stays a space.
    local procedure Here(): Text
    var
        Culture: DotNet LtRtCulture;
        Dn: DotNet LtRtDateTime;
        Raw: Text;
        Narrow: Text[1];
    begin
        Dn := Dn.DateTime(2023, 1, 15, 15, 4, 5);
        Raw := Culture.CurrentCulture.Name + ' [' + Dn.ToString() + '] [' + Dn.ToString('t') + ']';
        Narrow[1] := 8239;
        exit(Raw.Replace(Narrow, '<U+202F>'));
    end;

    [IntegrationEvent(false, false)]
    local procedure InReportCode(Place: Text)
    begin
    end;
}

codeunit 99455 "DOT RcTimes Subs"
{
    EventSubscriberInstance = Manual;

    var
        L: Codeunit "DOT RcTimes Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"DOT RcTimes Log", 'InReportCode', '', false, false)]
    local procedure OnInReportCode(Place: Text)
    begin
        L.Add('event in ' + Place);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SubstituteReport', '', false, false)]
    local procedure OnSubstituteReport(ReportId: Integer; RunMode: Option Normal,ParametersOnly,Execute,Print,SaveAs,RunModal; RequestPageXml: Text; RecordRef: RecordRef; var NewReportId: Integer)
    begin
        L.Add('SubstituteReport');
    end;
}

report 99457 "DOT RcTimes None"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnPreDataItem()
            begin
                L.At('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                L.At('OnAfterGetRecord');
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
        L.At('OnPreReport');
    end;

    trigger OnPostReport()
    begin
        L.At('OnPostReport');
    end;

    procedure Show()
    begin
        L.At('procedure');
    end;

    var
        L: Codeunit "DOT RcTimes Log";
}

report 99458 "DOT RcTimes De"
{
    ProcessingOnly = true;
    FormatRegion = 'de-DE';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnPreDataItem()
            begin
                if L.Formats() then
                    if Format(1.5) = '' then;
                L.At('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                if L.Formats() then
                    if Format(1.5) = '' then;
                L.At('OnAfterGetRecord');
            end;

            trigger OnPostDataItem()
            begin
                if L.Formats() then
                    if Format(1.5) = '' then;
                L.At('OnPostDataItem');
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            if L.Formats() then
                if Format(1.5) = '' then;
            L.At('page OnInit');
        end;

        trigger OnOpenPage()
        begin
            if L.Formats() then
                if Format(1.5) = '' then;
            L.At('OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            if L.Formats() then
                if Format(1.5) = '' then;
            L.At('OnClosePage');
        end;
    }

    trigger OnInitReport()
    begin
        if L.Formats() then
            if Format(1.5) = '' then;
        L.At('OnInitReport');
    end;

    trigger OnPreReport()
    begin
        if L.Formats() then
            if Format(1.5) = '' then;
        L.At('OnPreReport');
    end;

    trigger OnPostReport()
    begin
        if L.Formats() then
            if Format(1.5) = '' then;
        L.At('OnPostReport');
    end;

    procedure Show()
    begin
        if L.Formats() then
            if Format(1.5) = '' then;
        L.At('procedure');
    end;

    var
        L: Codeunit "DOT RcTimes Log";
}

report 99459 "DOT RcTimes Gb"
{
    ProcessingOnly = true;
    FormatRegion = 'en-GB';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnPreDataItem()
            begin
                L.At('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                L.At('OnAfterGetRecord');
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
        L.At('OnPreReport');
    end;

    trigger OnPostReport()
    begin
        L.At('OnPostReport');
    end;

    procedure Show()
    begin
        L.At('procedure');
    end;

    var
        L: Codeunit "DOT RcTimes Log";
}

report 99474 "DOT RcTimes Us"
{
    ProcessingOnly = true;
    FormatRegion = 'en-US';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnPreDataItem()
            begin
                L.At('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                L.At('OnAfterGetRecord');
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
        L.At('OnPreReport');
    end;

    trigger OnPostReport()
    begin
        L.At('OnPostReport');
    end;

    procedure Show()
    begin
        L.At('procedure');
    end;

    var
        L: Codeunit "DOT RcTimes Log";
}

report 99479 "DOT RcTimes Fr"
{
    ProcessingOnly = true;
    FormatRegion = 'fr-FR';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnPreDataItem()
            begin
                L.At('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                L.At('OnAfterGetRecord');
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
        L.At('OnPreReport');
    end;

    trigger OnPostReport()
    begin
        L.At('OnPostReport');
    end;

    procedure Show()
    begin
        L.At('procedure');
    end;

    var
        L: Codeunit "DOT RcTimes Log";
}

report 99481 "DOT RcTimes Ja"
{
    ProcessingOnly = true;
    FormatRegion = 'ja-JP';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnPreDataItem()
            begin
                L.At('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                L.At('OnAfterGetRecord');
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
        L.At('OnPreReport');
    end;

    trigger OnPostReport()
    begin
        L.At('OnPostReport');
    end;

    procedure Show()
    begin
        L.At('procedure');
    end;

    var
        L: Codeunit "DOT RcTimes Log";
}

report 99494 "DOT RcTimes Set"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnPreDataItem()
            begin
                if L.Formats() then
                    if Format(1.5) = '' then;
                L.At('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                if L.Formats() then
                    if Format(1.5) = '' then;
                L.At('OnAfterGetRecord');
                if L.Sets('OnAfterGetRecord language') then
                    CurrReport.Language := 1031;
                if L.Sets('OnAfterGetRecord de-DE') then
                    CurrReport.FormatRegion := 'de-DE';
                if L.Sets('OnAfterGetRecord en-GB') then
                    CurrReport.FormatRegion := 'en-GB';
            end;

            trigger OnPostDataItem()
            begin
                if L.Formats() then
                    if Format(1.5) = '' then;
                L.At('OnPostDataItem');
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            if L.Formats() then
                if Format(1.5) = '' then;
            L.At('page OnInit');
        end;

        trigger OnOpenPage()
        begin
            if L.Formats() then
                if Format(1.5) = '' then;
            L.At('OnOpenPage');
            if L.Sets('OnOpenPage language') then
                CurrReport.Language := 1031;
            if L.Sets('OnOpenPage de-DE') then
                CurrReport.FormatRegion := 'de-DE';
            if L.Sets('OnOpenPage en-GB') then
                CurrReport.FormatRegion := 'en-GB';
        end;

        trigger OnClosePage()
        begin
            if L.Formats() then
                if Format(1.5) = '' then;
            L.At('OnClosePage');
        end;
    }

    trigger OnInitReport()
    begin
        if L.Formats() then
            if Format(1.5) = '' then;
        L.At('OnInitReport');
        if L.Sets('OnInitReport language') then
            CurrReport.Language := 1031;
        if L.Sets('OnInitReport de-DE') then
            CurrReport.FormatRegion := 'de-DE';
        if L.Sets('OnInitReport en-GB') then
            CurrReport.FormatRegion := 'en-GB';
    end;

    trigger OnPreReport()
    begin
        if L.Formats() then
            if Format(1.5) = '' then;
        L.At('OnPreReport');
        if L.Sets('OnPreReport language') then
            CurrReport.Language := 1031;
        if L.Sets('OnPreReport de-DE') then
            CurrReport.FormatRegion := 'de-DE';
        if L.Sets('OnPreReport en-GB') then
            CurrReport.FormatRegion := 'en-GB';
    end;

    trigger OnPostReport()
    begin
        if L.Formats() then
            if Format(1.5) = '' then;
        L.At('OnPostReport');
    end;

    procedure Show()
    begin
        if L.Formats() then
            if Format(1.5) = '' then;
        L.At('procedure');
    end;

    var
        L: Codeunit "DOT RcTimes Log";
}

report 99499 "DOT RcTimes SetData"
{

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            column(Number; Number) { }

            trigger OnPreDataItem()
            begin
                L.At('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                L.At('OnAfterGetRecord');
                if L.Sets('OnAfterGetRecord language') then
                    CurrReport.Language := 1031;
                if L.Sets('OnAfterGetRecord de-DE') then
                    CurrReport.FormatRegion := 'de-DE';
                if L.Sets('OnAfterGetRecord en-GB') then
                    CurrReport.FormatRegion := 'en-GB';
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
            if L.Sets('OnOpenPage language') then
                CurrReport.Language := 1031;
            if L.Sets('OnOpenPage de-DE') then
                CurrReport.FormatRegion := 'de-DE';
            if L.Sets('OnOpenPage en-GB') then
                CurrReport.FormatRegion := 'en-GB';
        end;

        trigger OnClosePage()
        begin
            L.At('OnClosePage');
        end;
    }

    trigger OnInitReport()
    begin
        L.At('OnInitReport');
        if L.Sets('OnInitReport language') then
            CurrReport.Language := 1031;
        if L.Sets('OnInitReport de-DE') then
            CurrReport.FormatRegion := 'de-DE';
        if L.Sets('OnInitReport en-GB') then
            CurrReport.FormatRegion := 'en-GB';
    end;

    trigger OnPreReport()
    begin
        L.At('OnPreReport');
        if L.Sets('OnPreReport language') then
            CurrReport.Language := 1031;
        if L.Sets('OnPreReport de-DE') then
            CurrReport.FormatRegion := 'de-DE';
        if L.Sets('OnPreReport en-GB') then
            CurrReport.FormatRegion := 'en-GB';
    end;

    trigger OnPostReport()
    begin
        L.At('OnPostReport');
    end;

    procedure Show()
    begin
        L.At('procedure');
    end;

    var
        L: Codeunit "DOT RcTimes Log";
}

report 99482 "DOT RcTimes Data"
{

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            column(Number; Number) { }

            trigger OnPreDataItem()
            begin
                L.At('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                L.At('OnAfterGetRecord');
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
        L.At('OnPreReport');
    end;

    trigger OnPostReport()
    begin
        L.At('OnPostReport');
    end;

    procedure Show()
    begin
        L.At('procedure');
    end;

    var
        L: Codeunit "DOT RcTimes Log";
}

report 99483 "DOT RcTimes Plain"
{

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            column(Number; Number) { }

            trigger OnPreDataItem()
            begin
                L.At('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                L.At('OnAfterGetRecord');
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
        L.At('OnPreReport');
    end;

    trigger OnPostReport()
    begin
        L.At('OnPostReport');
    end;

    procedure Show()
    begin
        L.At('procedure');
    end;

    var
        L: Codeunit "DOT RcTimes Log";
}

reportextension 99484 "DOT RcTimes Ext" extends "DOT RcTimes Plain"
{
    dataset
    {
        modify(Row)
        {
            trigger OnAfterAfterGetRecord()
            begin
                L2.At('ext OnAfterAfterGetRecord');
            end;
        }
    }

    trigger OnPreReport()
    begin
        L2.At('ext OnPreReport');
    end;

    trigger OnPostReport()
    begin
        L2.At('ext OnPostReport');
    end;

    var
        L2: Codeunit "DOT RcTimes Log";
}

report 99485 "DOT RcTimes PoBase"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnPreDataItem()
            begin
                L.At('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                L.At('OnAfterGetRecord');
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
        L.At('OnPreReport');
    end;

    trigger OnPostReport()
    begin
        L.At('OnPostReport');
    end;

    procedure Show()
    begin
        L.At('procedure');
    end;

    var
        L: Codeunit "DOT RcTimes Log";
}

reportextension 99486 "DOT RcTimes PoExt" extends "DOT RcTimes PoBase"
{
    dataset
    {
        modify(Row)
        {
            trigger OnAfterAfterGetRecord()
            begin
                L2.At('ext OnAfterAfterGetRecord');
            end;
        }
    }

    trigger OnPreReport()
    begin
        L2.At('ext OnPreReport');
    end;

    trigger OnPostReport()
    begin
        L2.At('ext OnPostReport');
    end;

    var
        L2: Codeunit "DOT RcTimes Log";
}

report 99487 "DOT RcTimes Outer"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnPreDataItem()
            begin
                L.At('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                L.At('OnAfterGetRecord');
                Report.Run(Report::"DOT RcTimes None", false);
                L.At('after the inner run');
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
        L.At('OnPreReport');
    end;

    trigger OnPostReport()
    begin
        L.At('OnPostReport');
    end;

    procedure Show()
    begin
        L.At('procedure');
    end;

    var
        L: Codeunit "DOT RcTimes Log";
}

report 99488 "DOT RcTimes Layout"
{
    DefaultLayout = RDLC;
    RDLCLayout = './dotnet/report-culture/DotNetReportTimes.rdl';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            column(Number; Number) { }

            trigger OnPreDataItem()
            begin
                L.At('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                L.At('OnAfterGetRecord');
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
        L.At('OnPreReport');
    end;

    trigger OnPostReport()
    begin
        L.At('OnPostReport');
    end;

    procedure Show()
    begin
        L.At('procedure');
    end;

    var
        L: Codeunit "DOT RcTimes Log";
}

report 99489 "DOT RcTimes Word"
{
    DefaultRenderingLayout = Layout;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            column(Number; Number) { }

            trigger OnPreDataItem()
            begin
                L.At('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                L.At('OnAfterGetRecord');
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

    rendering
    {
        layout(Layout)
        {
            Type = Word;
            LayoutFile = './dotnet/report-culture/DotNetReportTimes.docx';
        }
    }

    trigger OnInitReport()
    begin
        L.At('OnInitReport');
    end;

    trigger OnPreReport()
    begin
        L.At('OnPreReport');
    end;

    trigger OnPostReport()
    begin
        L.At('OnPostReport');
    end;

    procedure Show()
    begin
        L.At('procedure');
    end;

    var
        L: Codeunit "DOT RcTimes Log";
}

report 99492 "DOT RcTimes Excel"
{
    DefaultRenderingLayout = Layout;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            column(Number; Number) { }

            trigger OnPreDataItem()
            begin
                L.At('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                L.At('OnAfterGetRecord');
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

    rendering
    {
        layout(Layout)
        {
            Type = Excel;
            LayoutFile = './dotnet/report-culture/DotNetReportTimes.xlsx';
        }
    }

    trigger OnInitReport()
    begin
        L.At('OnInitReport');
    end;

    trigger OnPreReport()
    begin
        L.At('OnPreReport');
    end;

    trigger OnPostReport()
    begin
        L.At('OnPostReport');
    end;

    procedure Show()
    begin
        L.At('procedure');
    end;

    var
        L: Codeunit "DOT RcTimes Log";
}

report 99493 "DOT RcTimes Custom"
{
    DefaultRenderingLayout = Layout;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            column(Number; Number) { }

            trigger OnPreDataItem()
            begin
                L.At('OnPreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                L.At('OnAfterGetRecord');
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

    rendering
    {
        layout(Layout)
        {
            Type = Custom;
            LayoutFile = './dotnet/report-culture/DotNetReportTimes.txt';
            MimeType = 'text/plain';
        }
    }

    trigger OnInitReport()
    begin
        L.At('OnInitReport');
    end;

    trigger OnPreReport()
    begin
        L.At('OnPreReport');
    end;

    trigger OnPostReport()
    begin
        L.At('OnPostReport');
    end;

    procedure Show()
    begin
        L.At('procedure');
    end;

    var
        L: Codeunit "DOT RcTimes Log";
}

codeunit 99456 "DOT RcTimes Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "DOT RcTimes Log";

    [Test]
    procedure RcTimes_NoRegion_Run()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        Report.Run(Report::"DOT RcTimes None", false);
        Obs.Observe('1033', L.Take());
        GlobalLanguage(1031);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes None", false);
        Obs.Observe('1031', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1031', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoRegion_RunModal()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        Report.RunModal(Report::"DOT RcTimes None", false);
        Obs.Observe('1033', L.Take());
        GlobalLanguage(1031);
        L.Start(false);
        Report.RunModal(Report::"DOT RcTimes None", false);
        Obs.Observe('1031', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1031', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoRegion_VariableRun()
    var
        Obs: Codeunit "Probe Observer";
        R: Report "DOT RcTimes None";
    begin
        L.Start(false);
        Clear(R);
        R.UseRequestPage(false);
        R.Run();
        Obs.Observe('1033', L.Take());
        GlobalLanguage(1031);
        L.Start(false);
        Clear(R);
        R.UseRequestPage(false);
        R.Run();
        Obs.Observe('1031', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1031', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoRegion_VariableRunModal()
    var
        Obs: Codeunit "Probe Observer";
        R: Report "DOT RcTimes None";
    begin
        L.Start(false);
        Clear(R);
        R.UseRequestPage(false);
        R.RunModal();
        Obs.Observe('1033', L.Take());
        GlobalLanguage(1031);
        L.Start(false);
        Clear(R);
        R.UseRequestPage(false);
        R.RunModal();
        Obs.Observe('1031', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1031', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoRegion_Execute()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        Report.Execute(Report::"DOT RcTimes None", '');
        Obs.Observe('1033', L.Take());
        GlobalLanguage(1031);
        L.Start(false);
        Report.Execute(Report::"DOT RcTimes None", '');
        Obs.Observe('1031', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1031', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoRegion_SaveAsXml()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        Report.SaveAs(Report::"DOT RcTimes Data", '', ReportFormat::Xml, Out);
        Obs.Observe('1033', L.Take());
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoRegion_SaveAsXml_Language1031()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        GlobalLanguage(1031);
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        Report.SaveAs(Report::"DOT RcTimes Data", '', ReportFormat::Xml, Out);
        Obs.Observe('1031', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1031', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoRegion_VariableSaveAsXml()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
        D: Report "DOT RcTimes Data";
    begin
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        Clear(D);
        D.SaveAs('', ReportFormat::Xml, Out);
        Obs.Observe('1033', L.Take());
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoRegion_VariableSaveAsXml_Language1031()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
        D: Report "DOT RcTimes Data";
    begin
        GlobalLanguage(1031);
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        Clear(D);
        D.SaveAs('', ReportFormat::Xml, Out);
        Obs.Observe('1031', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1031', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoRegion_Extension_SaveAsXml()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        Report.SaveAs(Report::"DOT RcTimes Plain", '', ReportFormat::Xml, Out);
        Obs.Observe('1033', L.Take());
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, ext OnPreReport, OnPreDataItem, OnAfterGetRecord, ext OnAfterAfterGetRecord, OnPostDataItem, OnPostReport, ext OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoRegion_Extension_SaveAsXml_Language1031()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        GlobalLanguage(1031);
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        Report.SaveAs(Report::"DOT RcTimes Plain", '', ReportFormat::Xml, Out);
        Obs.Observe('1031', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1031', 'OnInitReport, page OnInit, OnPreReport, ext OnPreReport, OnPreDataItem, OnAfterGetRecord, ext OnAfterAfterGetRecord, OnPostDataItem, OnPostReport, ext OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoRegion_Extension_Run()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        Report.Run(Report::"DOT RcTimes PoBase", false);
        Obs.Observe('1033', L.Take());
        GlobalLanguage(1031);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes PoBase", false);
        Obs.Observe('1031', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, ext OnPreReport, OnPreDataItem, OnAfterGetRecord, ext OnAfterAfterGetRecord, OnPostDataItem, OnPostReport, ext OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1031', 'OnInitReport, page OnInit, OnPreReport, ext OnPreReport, OnPreDataItem, OnAfterGetRecord, ext OnAfterAfterGetRecord, OnPostDataItem, OnPostReport, ext OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoRegion_RunByTrigger()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        Report.Run(Report::"DOT RcTimes Outer", false);
        Obs.Observe('1033', L.Take());
        GlobalLanguage(1031);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes Outer", false);
        Obs.Observe('1031', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport, after the inner run, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1031', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport, after the inner run, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageNone')]
    procedure RcTimes_NoRegion_RequestPageShown()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        Report.Run(Report::"DOT RcTimes None", true);
        Obs.Observe('1033', L.Take());
        GlobalLanguage(1031);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes None", true);
        Obs.Observe('1031', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1031', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoLayout_SaveAsPdf()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Data", '', ReportFormat::Pdf, Out) then;
        Obs.Observe('1033', L.Take());
        Obs.Expect('1033', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoLayout_SaveAsWord()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Data", '', ReportFormat::Word, Out) then;
        Obs.Observe('1033', L.Take());
        Obs.Expect('1033', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoLayout_SaveAsExcel()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Data", '', ReportFormat::Excel, Out) then;
        Obs.Observe('1033', L.Take());
        Obs.Expect('1033', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoLayout_SaveAsHtml()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Data", '', ReportFormat::Html, Out) then;
        Obs.Observe('1033', L.Take());
        Obs.Expect('1033', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoLayout_SaveAsXml_RecordRef()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
        Row: Record Integer;
        Ref: RecordRef;
    begin
        Row.SetRange(Number, 1);
        Ref.GetTable(Row);
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Data", '', ReportFormat::Xml, Out, Ref) then;
        Obs.Observe('1033', L.Take());
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoLayout_SaveAsXml_File()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        if TrySaveAsXml(Report::"DOT RcTimes Data") then;
        Obs.Observe('1033', L.Take());
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoLayout_SaveAsPdf_RecordRef()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
        Row: Record Integer;
        Ref: RecordRef;
    begin
        Row.SetRange(Number, 1);
        Ref.GetTable(Row);
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Data", '', ReportFormat::Pdf, Out, Ref) then;
        Obs.Observe('1033', L.Take());
        Obs.Expect('1033', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoLayout_SaveAsPdf_File()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        if TrySaveAsPdf(Report::"DOT RcTimes Data") then;
        Obs.Observe('1033', L.Take());
        Obs.Expect('1033', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoLayout_Run()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        if TryRun(Report::"DOT RcTimes Data") then;
        Obs.Observe('1033', L.Take());
        Obs.Expect('1033', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoLayout_RunModal()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        if TryRunModal(Report::"DOT RcTimes Data") then;
        Obs.Observe('1033', L.Take());
        Obs.Expect('1033', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_NoLayout_Execute()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        if TryExecute(Report::"DOT RcTimes Data") then;
        Obs.Observe('1033', L.Take());
        Obs.Expect('1033', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Layout_SaveAsXml()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Layout", '', ReportFormat::Xml, Out) then;
        Obs.Observe('1033', L.Take());
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Layout_SaveAsPdf()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Layout", '', ReportFormat::Pdf, Out) then;
        Obs.Observe('1033', L.Take().Replace(', OnPostReport', ''));
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Layout_SaveAsWord()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Layout", '', ReportFormat::Word, Out) then;
        Obs.Observe('1033', L.Take().Replace(', OnPostReport', ''));
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Layout_SaveAsExcel()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Layout", '', ReportFormat::Excel, Out) then;
        Obs.Observe('1033', L.Take().Replace(', OnPostReport', ''));
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Layout_SaveAsHtml()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Layout", '', ReportFormat::Html, Out) then;
        Obs.Observe('1033', L.Take().Replace(', OnPostReport', ''));
        Obs.Expect('1033', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Layout_SaveAsXml_RecordRef()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
        Row: Record Integer;
        Ref: RecordRef;
    begin
        Row.SetRange(Number, 1);
        Ref.GetTable(Row);
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Layout", '', ReportFormat::Xml, Out, Ref) then;
        Obs.Observe('1033', L.Take());
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Layout_SaveAsXml_File()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        if TrySaveAsXml(Report::"DOT RcTimes Layout") then;
        Obs.Observe('1033', L.Take());
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Layout_SaveAsPdf_RecordRef()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
        Row: Record Integer;
        Ref: RecordRef;
    begin
        Row.SetRange(Number, 1);
        Ref.GetTable(Row);
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Layout", '', ReportFormat::Pdf, Out, Ref) then;
        Obs.Observe('1033', L.Take().Replace(', OnPostReport', ''));
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Layout_SaveAsPdf_File()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        if TrySaveAsPdf(Report::"DOT RcTimes Layout") then;
        Obs.Observe('1033', L.Take().Replace(', OnPostReport', ''));
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Layout_Run()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        if TryRun(Report::"DOT RcTimes Layout") then;
        Obs.Observe('1033', L.Take().Replace(', OnPostReport', ''));
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Layout_RunModal()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        if TryRunModal(Report::"DOT RcTimes Layout") then;
        Obs.Observe('1033', L.Take().Replace(', OnPostReport', ''));
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Layout_Execute()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        if TryExecute(Report::"DOT RcTimes Layout") then;
        Obs.Observe('1033', L.Take().Replace(', OnPostReport', ''));
        Obs.Expect('1033', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_WordLayout()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
        R: Report "DOT RcTimes Word";
    begin
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Word", '', ReportFormat::Xml, Out) then;
        Obs.Observe('Xml', L.Take());
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Word", '', ReportFormat::Word, Out) then;
        Obs.Observe('own', L.Take().Replace(', OnPostReport', ''));
        L.Start(false);
        if TryRun(Report::"DOT RcTimes Word") then;
        Obs.Observe('Run', L.Take().Replace(', OnPostReport', ''));
        L.Start(false);
        if TryRunModal(Report::"DOT RcTimes Word") then;
        Obs.Observe('RunModal', L.Take().Replace(', OnPostReport', ''));
        L.Start(false);
        if TryExecute(Report::"DOT RcTimes Word") then;
        Obs.Observe('Execute', L.Take().Replace(', OnPostReport', ''));
        L.Start(false);
        R.Show();
        Obs.Observe('procedure', L.Take());
        Obs.Expect('Xml', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('own', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Run', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('RunModal', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Execute', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('procedure', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_ExcelLayout()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
        R: Report "DOT RcTimes Excel";
    begin
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Excel", '', ReportFormat::Xml, Out) then;
        Obs.Observe('Xml', L.Take());
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Excel", '', ReportFormat::Excel, Out) then;
        Obs.Observe('own', L.Take().Replace(', OnPostReport', ''));
        L.Start(false);
        if TryRun(Report::"DOT RcTimes Excel") then;
        Obs.Observe('Run', L.Take().Replace(', OnPostReport', ''));
        L.Start(false);
        if TryRunModal(Report::"DOT RcTimes Excel") then;
        Obs.Observe('RunModal', L.Take().Replace(', OnPostReport', ''));
        L.Start(false);
        if TryExecute(Report::"DOT RcTimes Excel") then;
        Obs.Observe('Execute', L.Take().Replace(', OnPostReport', ''));
        L.Start(false);
        R.Show();
        Obs.Observe('procedure', L.Take());
        Obs.Expect('Xml', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('own', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Run', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('RunModal', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Execute', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('procedure', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_CustomLayout()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
        R: Report "DOT RcTimes Custom";
    begin
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Custom", '', ReportFormat::Xml, Out) then;
        Obs.Observe('Xml', L.Take());
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Custom", '', ReportFormat::Pdf, Out) then;
        Obs.Observe('own', L.Take().Replace(', OnPostReport', ''));
        L.Start(false);
        if TryRun(Report::"DOT RcTimes Custom") then;
        Obs.Observe('Run', L.Take().Replace(', OnPostReport', ''));
        L.Start(false);
        if TryRunModal(Report::"DOT RcTimes Custom") then;
        Obs.Observe('RunModal', L.Take().Replace(', OnPostReport', ''));
        L.Start(false);
        if TryExecute(Report::"DOT RcTimes Custom") then;
        Obs.Observe('Execute', L.Take().Replace(', OnPostReport', ''));
        L.Start(false);
        R.Show();
        Obs.Observe('procedure', L.Take());
        Obs.Expect('Xml', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('own', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Run', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('RunModal', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Execute', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('procedure', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Layout_VariableProcedure()
    var
        Obs: Codeunit "Probe Observer";
        R: Report "DOT RcTimes Layout";
    begin
        L.Start(false);
        R.Show();
        Obs.Observe('1033', L.Take());
        Obs.Expect('1033', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleLayout')]
    procedure RcTimes_Layout_Handler_RunRequestPage()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        if Report.RunRequestPage(Report::"DOT RcTimes Layout") = '' then;
        Obs.Observe('1033', L.Take());
        Obs.Expect('1033', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleNone,HandleDe,HandleGb,HandleUs,HandleFr,HandleJa')]
    procedure RcTimes_Handler_RunRequestPage()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        if Report.RunRequestPage(Report::"DOT RcTimes None") = '' then;
        Obs.Observe('None', L.Take());
        L.Start(false);
        if Report.RunRequestPage(Report::"DOT RcTimes De") = '' then;
        Obs.Observe('De', L.Take());
        L.Start(false);
        if Report.RunRequestPage(Report::"DOT RcTimes Gb") = '' then;
        Obs.Observe('Gb', L.Take());
        L.Start(false);
        if Report.RunRequestPage(Report::"DOT RcTimes Us") = '' then;
        Obs.Observe('Us', L.Take());
        L.Start(false);
        if Report.RunRequestPage(Report::"DOT RcTimes Fr") = '' then;
        Obs.Observe('Fr', L.Take());
        L.Start(false);
        if Report.RunRequestPage(Report::"DOT RcTimes Ja") = '' then;
        Obs.Observe('Ja', L.Take());
        Obs.Expect('None', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('De', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Gb', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Us', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Fr', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Ja', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_RefusedSaveAs()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        L.Start(false);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes None", '', ReportFormat::Xml, Out) then;
        Obs.Observe('None', L.Take());
        L.Start(false);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes De", '', ReportFormat::Xml, Out) then;
        Obs.Observe('De', L.Take());
        L.Start(false);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Gb", '', ReportFormat::Xml, Out) then;
        Obs.Observe('Gb', L.Take());
        L.Start(false);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Us", '', ReportFormat::Xml, Out) then;
        Obs.Observe('Us', L.Take());
        L.Start(false);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Fr", '', ReportFormat::Xml, Out) then;
        Obs.Observe('Fr', L.Take());
        L.Start(false);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Ja", '', ReportFormat::Xml, Out) then;
        Obs.Observe('Ja', L.Take());
        Obs.Expect('None', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('De', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Gb', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Us', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Fr', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Ja', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_VariableProcedure()
    var
        Obs: Codeunit "Probe Observer";
        RNone: Report "DOT RcTimes None";
        RDe: Report "DOT RcTimes De";
        RGb: Report "DOT RcTimes Gb";
        RUs: Report "DOT RcTimes Us";
        RFr: Report "DOT RcTimes Fr";
        RJa: Report "DOT RcTimes Ja";
    begin
        L.Start(false);
        RNone.Show();
        Obs.Observe('None', L.Take());
        L.Start(false);
        RDe.Show();
        Obs.Observe('De', L.Take());
        L.Start(false);
        RGb.Show();
        Obs.Observe('Gb', L.Take());
        L.Start(false);
        RUs.Show();
        Obs.Observe('Us', L.Take());
        L.Start(false);
        RFr.Show();
        Obs.Observe('Fr', L.Take());
        L.Start(false);
        RJa.Show();
        Obs.Observe('Ja', L.Take());
        Obs.Expect('None', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('De', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Gb', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Us', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Fr', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Ja', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_VariableProcedure_Language1031()
    var
        Obs: Codeunit "Probe Observer";
        RNone: Report "DOT RcTimes None";
        RDe: Report "DOT RcTimes De";
        RGb: Report "DOT RcTimes Gb";
        RUs: Report "DOT RcTimes Us";
        RFr: Report "DOT RcTimes Fr";
        RJa: Report "DOT RcTimes Ja";
    begin
        GlobalLanguage(1031);
        L.Start(false);
        RNone.Show();
        Obs.Observe('None', L.Take());
        L.Start(false);
        RDe.Show();
        Obs.Observe('De', L.Take());
        L.Start(false);
        RGb.Show();
        Obs.Observe('Gb', L.Take());
        L.Start(false);
        RUs.Show();
        Obs.Observe('Us', L.Take());
        L.Start(false);
        RFr.Show();
        Obs.Observe('Fr', L.Take());
        L.Start(false);
        RJa.Show();
        Obs.Observe('Ja', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('None', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('De', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Gb', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Us', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Fr', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('Ja', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_VariableProcedure_RegionSet()
    var
        Obs: Codeunit "Probe Observer";
        RNone: Report "DOT RcTimes None";
    begin
        Clear(RNone);
        L.Start(false);
        RNone.FormatRegion := 'de-DE';
        RNone.Show();
        L.Add('after');
        Obs.Observe('de-DE', L.Take());
        Clear(RNone);
        L.Start(false);
        RNone.FormatRegion := 'en-GB';
        RNone.Show();
        L.Add('after');
        Obs.Observe('en-GB', L.Take());
        Clear(RNone);
        L.Start(false);
        RNone.FormatRegion := 'en-US';
        RNone.Show();
        L.Add('after');
        Obs.Observe('en-US', L.Take());
        Obs.Expect('de-DE', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | procedure: de-DE [15.01.2023 15:04:05] [15:04] | after: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('en-GB', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | procedure: en-GB [15/01/2023 15:04:05] [15:04] | after: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('en-US', 'OnInitReport, page OnInit, procedure, after: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_VariableProcedure_LanguageSet()
    var
        Obs: Codeunit "Probe Observer";
        RNone: Report "DOT RcTimes None";
    begin
        L.Start(false);
        RNone.Language := 1031;
        RNone.Show();
        L.Add('after');
        Obs.Observe('1031', L.Take());
        Obs.Expect('1031', 'OnInitReport, page OnInit, procedure, after: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_VariableProcedure_AfterRun()
    var
        Obs: Codeunit "Probe Observer";
        RDe: Report "DOT RcTimes De";
    begin
        L.Start(false);
        RDe.UseRequestPage(false);
        RDe.Run();
        RDe.Show();
        Obs.Observe('De', L.Take());
        Obs.Expect('De', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: de-DE [15.01.2023 15:04:05] [15:04] | OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleNone,HandleDe')]
    procedure RcTimes_Subscriber_RunRequestPage()
    var
        Obs: Codeunit "Probe Observer";
        Subs: Codeunit "DOT RcTimes Subs";
    begin
        BindSubscription(Subs);
        L.Start(true);
        if Report.RunRequestPage(Report::"DOT RcTimes None") = '' then;
        Obs.Observe('None', L.Take());
        L.Start(true);
        if Report.RunRequestPage(Report::"DOT RcTimes De") = '' then;
        Obs.Observe('De', L.Take());
        UnbindSubscription(Subs);
        Obs.Expect('None', 'SubstituteReport, OnInitReport, event in OnInitReport, page OnInit, event in page OnInit, handler, event in handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('De', 'SubstituteReport, OnInitReport, event in OnInitReport, page OnInit, event in page OnInit, handler, event in handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Subscriber_RefusedSaveAs()
    var
        Obs: Codeunit "Probe Observer";
        Subs: Codeunit "DOT RcTimes Subs";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        BindSubscription(Subs);
        L.Start(true);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes None", '', ReportFormat::Xml, Out) then;
        Obs.Observe('None', L.Take());
        L.Start(true);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes De", '', ReportFormat::Xml, Out) then;
        Obs.Observe('De', L.Take());
        UnbindSubscription(Subs);
        Obs.Expect('None', 'SubstituteReport, OnInitReport, event in OnInitReport, page OnInit, event in page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('De', 'SubstituteReport, OnInitReport, event in OnInitReport, page OnInit, event in page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Subscriber_VariableProcedure()
    var
        Obs: Codeunit "Probe Observer";
        Subs: Codeunit "DOT RcTimes Subs";
        RNone: Report "DOT RcTimes None";
        RDe: Report "DOT RcTimes De";
    begin
        BindSubscription(Subs);
        L.Start(true);
        RNone.Show();
        Obs.Observe('None', L.Take());
        L.Start(true);
        RDe.Show();
        Obs.Observe('De', L.Take());
        UnbindSubscription(Subs);
        Obs.Expect('None', 'OnInitReport, event in OnInitReport, page OnInit, event in page OnInit, procedure, event in procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('De', 'OnInitReport, event in OnInitReport, page OnInit, event in page OnInit, procedure, event in procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Subscriber_Run()
    var
        Obs: Codeunit "Probe Observer";
        Subs: Codeunit "DOT RcTimes Subs";
    begin
        BindSubscription(Subs);
        L.Start(true);
        Report.Run(Report::"DOT RcTimes None", false);
        Obs.Observe('None', L.Take());
        UnbindSubscription(Subs);
        Obs.Expect('None', 'SubstituteReport, OnInitReport, event in OnInitReport, page OnInit, event in page OnInit, OnPreReport, event in OnPreReport, OnPreDataItem, event in OnPreDataItem, OnAfterGetRecord, event in OnAfterGetRecord, OnPostDataItem, event in OnPostDataItem, OnPostReport, event in OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Subscriber_Run_PropertyDe()
    var
        Obs: Codeunit "Probe Observer";
        Subs: Codeunit "DOT RcTimes Subs";
    begin
        BindSubscription(Subs);
        L.Start(true);
        Report.Run(Report::"DOT RcTimes De", false);
        Obs.Observe('De', L.Take());
        UnbindSubscription(Subs);
        Obs.Expect('De', 'SubstituteReport, OnInitReport, event in OnInitReport, page OnInit, event in page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, event in OnPreReport, OnPreDataItem, event in OnPreDataItem, OnAfterGetRecord, event in OnAfterGetRecord, OnPostDataItem, event in OnPostDataItem, OnPostReport, event in OnPostReport: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Languages_NoReport()
    var
        Obs: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1036);
        L.Start(false);
        L.At('test codeunit');
        Obs.Observe('1036', L.Take());
        GlobalLanguage(2057);
        L.Start(false);
        L.At('test codeunit');
        Obs.Observe('2057', L.Take());
        GlobalLanguage(1041);
        L.Start(false);
        L.At('test codeunit');
        Obs.Observe('1041', L.Take());
        GlobalLanguage(1025);
        L.Start(false);
        L.At('test codeunit');
        Obs.Observe('1025', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1036', 'test codeunit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('2057', 'test codeunit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1041', 'test codeunit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1025', 'test codeunit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Languages_Run()
    var
        Obs: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1036);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes None", false);
        Obs.Observe('1036', L.Take());
        GlobalLanguage(2057);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes None", false);
        Obs.Observe('2057', L.Take());
        GlobalLanguage(1041);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes None", false);
        Obs.Observe('1041', L.Take());
        GlobalLanguage(1025);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes None", false);
        Obs.Observe('1025', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1036', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('2057', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1041', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1025', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Languages_VariableRunModal()
    var
        Obs: Codeunit "Probe Observer";
        R: Report "DOT RcTimes None";
    begin
        GlobalLanguage(1036);
        L.Start(false);
        Clear(R);
        R.UseRequestPage(false);
        R.RunModal();
        Obs.Observe('1036', L.Take());
        GlobalLanguage(2057);
        L.Start(false);
        Clear(R);
        R.UseRequestPage(false);
        R.RunModal();
        Obs.Observe('2057', L.Take());
        GlobalLanguage(1041);
        L.Start(false);
        Clear(R);
        R.UseRequestPage(false);
        R.RunModal();
        Obs.Observe('1041', L.Take());
        GlobalLanguage(1025);
        L.Start(false);
        Clear(R);
        R.UseRequestPage(false);
        R.RunModal();
        Obs.Observe('1025', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1036', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('2057', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1041', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1025', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Languages_Execute()
    var
        Obs: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1036);
        L.Start(false);
        Report.Execute(Report::"DOT RcTimes None", '');
        Obs.Observe('1036', L.Take());
        GlobalLanguage(2057);
        L.Start(false);
        Report.Execute(Report::"DOT RcTimes None", '');
        Obs.Observe('2057', L.Take());
        GlobalLanguage(1041);
        L.Start(false);
        Report.Execute(Report::"DOT RcTimes None", '');
        Obs.Observe('1041', L.Take());
        GlobalLanguage(1025);
        L.Start(false);
        Report.Execute(Report::"DOT RcTimes None", '');
        Obs.Observe('1025', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1036', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('2057', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1041', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1025', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Languages_SaveAsXml()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        GlobalLanguage(1036);
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        Report.SaveAs(Report::"DOT RcTimes Data", '', ReportFormat::Xml, Out);
        Obs.Observe('1036', L.Take());
        GlobalLanguage(2057);
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        Report.SaveAs(Report::"DOT RcTimes Data", '', ReportFormat::Xml, Out);
        Obs.Observe('2057', L.Take());
        GlobalLanguage(1041);
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        Report.SaveAs(Report::"DOT RcTimes Data", '', ReportFormat::Xml, Out);
        Obs.Observe('1041', L.Take());
        GlobalLanguage(1025);
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        Report.SaveAs(Report::"DOT RcTimes Data", '', ReportFormat::Xml, Out);
        Obs.Observe('1025', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1036', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('2057', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1041', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1025', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Languages_Extension_Run()
    var
        Obs: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1036);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes PoBase", false);
        Obs.Observe('1036', L.Take());
        GlobalLanguage(2057);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes PoBase", false);
        Obs.Observe('2057', L.Take());
        GlobalLanguage(1041);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes PoBase", false);
        Obs.Observe('1041', L.Take());
        GlobalLanguage(1025);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes PoBase", false);
        Obs.Observe('1025', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1036', 'OnInitReport, page OnInit, OnPreReport, ext OnPreReport, OnPreDataItem, OnAfterGetRecord, ext OnAfterAfterGetRecord, OnPostDataItem, OnPostReport, ext OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('2057', 'OnInitReport, page OnInit, OnPreReport, ext OnPreReport, OnPreDataItem, OnAfterGetRecord, ext OnAfterAfterGetRecord, OnPostDataItem, OnPostReport, ext OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1041', 'OnInitReport, page OnInit, OnPreReport, ext OnPreReport, OnPreDataItem, OnAfterGetRecord, ext OnAfterAfterGetRecord, OnPostDataItem, OnPostReport, ext OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1025', 'OnInitReport, page OnInit, OnPreReport, ext OnPreReport, OnPreDataItem, OnAfterGetRecord, ext OnAfterAfterGetRecord, OnPostDataItem, OnPostReport, ext OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Languages_RunByTrigger()
    var
        Obs: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1036);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes Outer", false);
        Obs.Observe('1036', L.Take());
        GlobalLanguage(2057);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes Outer", false);
        Obs.Observe('2057', L.Take());
        GlobalLanguage(1041);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes Outer", false);
        Obs.Observe('1041', L.Take());
        GlobalLanguage(1025);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes Outer", false);
        Obs.Observe('1025', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1036', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport, after the inner run, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('2057', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport, after the inner run, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1041', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport, after the inner run, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1025', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport, after the inner run, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageNone')]
    procedure RcTimes_Languages_RequestPageShown()
    var
        Obs: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1036);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes None", true);
        Obs.Observe('1036', L.Take());
        GlobalLanguage(2057);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes None", true);
        Obs.Observe('2057', L.Take());
        GlobalLanguage(1041);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes None", true);
        Obs.Observe('1041', L.Take());
        GlobalLanguage(1025);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes None", true);
        Obs.Observe('1025', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1036', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('2057', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1041', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1025', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Languages_Layout_SaveAsPdf()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        GlobalLanguage(1036);
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Layout", '', ReportFormat::Pdf, Out) then;
        Obs.Observe('1036', L.Take().Replace(', OnPostReport', ''));
        GlobalLanguage(2057);
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Layout", '', ReportFormat::Pdf, Out) then;
        Obs.Observe('2057', L.Take().Replace(', OnPostReport', ''));
        GlobalLanguage(1041);
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Layout", '', ReportFormat::Pdf, Out) then;
        Obs.Observe('1041', L.Take().Replace(', OnPostReport', ''));
        GlobalLanguage(1025);
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes Layout", '', ReportFormat::Pdf, Out) then;
        Obs.Observe('1025', L.Take().Replace(', OnPostReport', ''));
        GlobalLanguage(1033);
        Obs.Expect('1036', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('2057', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1041', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1025', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleNone')]
    procedure RcTimes_Languages_Handler_RunRequestPage()
    var
        Obs: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1036);
        L.Start(false);
        if Report.RunRequestPage(Report::"DOT RcTimes None") = '' then;
        Obs.Observe('1036', L.Take());
        GlobalLanguage(2057);
        L.Start(false);
        if Report.RunRequestPage(Report::"DOT RcTimes None") = '' then;
        Obs.Observe('2057', L.Take());
        GlobalLanguage(1041);
        L.Start(false);
        if Report.RunRequestPage(Report::"DOT RcTimes None") = '' then;
        Obs.Observe('1041', L.Take());
        GlobalLanguage(1025);
        L.Start(false);
        if Report.RunRequestPage(Report::"DOT RcTimes None") = '' then;
        Obs.Observe('1025', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1036', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('2057', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1041', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1025', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Languages_RefusedSaveAs()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        GlobalLanguage(1036);
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes None", '', ReportFormat::Xml, Out) then;
        Obs.Observe('1036', L.Take());
        GlobalLanguage(2057);
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes None", '', ReportFormat::Xml, Out) then;
        Obs.Observe('2057', L.Take());
        GlobalLanguage(1041);
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes None", '', ReportFormat::Xml, Out) then;
        Obs.Observe('1041', L.Take());
        GlobalLanguage(1025);
        L.Start(false);
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes None", '', ReportFormat::Xml, Out) then;
        Obs.Observe('1025', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1036', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('2057', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1041', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1025', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Languages_VariableProcedure()
    var
        Obs: Codeunit "Probe Observer";
        RNone: Report "DOT RcTimes None";
    begin
        GlobalLanguage(1036);
        L.Start(false);
        RNone.Show();
        Obs.Observe('1036', L.Take());
        GlobalLanguage(2057);
        L.Start(false);
        RNone.Show();
        Obs.Observe('2057', L.Take());
        GlobalLanguage(1041);
        L.Start(false);
        RNone.Show();
        Obs.Observe('1041', L.Take());
        GlobalLanguage(1025);
        L.Start(false);
        RNone.Show();
        Obs.Observe('1025', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1036', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('2057', 'procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1041', 'procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1025', 'procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Languages_Subscriber_Run()
    var
        Obs: Codeunit "Probe Observer";
        Subs: Codeunit "DOT RcTimes Subs";
    begin
        GlobalLanguage(1036);
        L.Start(false);
        BindSubscription(Subs);
        L.Start(true);
        Report.Run(Report::"DOT RcTimes None", false);
        UnbindSubscription(Subs);
        Obs.Observe('1036', L.Take());
        GlobalLanguage(2057);
        L.Start(false);
        BindSubscription(Subs);
        L.Start(true);
        Report.Run(Report::"DOT RcTimes None", false);
        UnbindSubscription(Subs);
        Obs.Observe('2057', L.Take());
        GlobalLanguage(1041);
        L.Start(false);
        BindSubscription(Subs);
        L.Start(true);
        Report.Run(Report::"DOT RcTimes None", false);
        UnbindSubscription(Subs);
        Obs.Observe('1041', L.Take());
        GlobalLanguage(1025);
        L.Start(false);
        BindSubscription(Subs);
        L.Start(true);
        Report.Run(Report::"DOT RcTimes None", false);
        UnbindSubscription(Subs);
        Obs.Observe('1025', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1036', 'SubstituteReport, OnInitReport, event in OnInitReport, page OnInit, event in page OnInit, OnPreReport, event in OnPreReport, OnPreDataItem, event in OnPreDataItem, OnAfterGetRecord, event in OnAfterGetRecord, OnPostDataItem, event in OnPostDataItem, OnPostReport, event in OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('2057', 'SubstituteReport, OnInitReport, event in OnInitReport, page OnInit, event in page OnInit, OnPreReport, event in OnPreReport, OnPreDataItem, event in OnPreDataItem, OnAfterGetRecord, event in OnAfterGetRecord, OnPostDataItem, event in OnPostDataItem, OnPostReport, event in OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1041', 'SubstituteReport, OnInitReport, event in OnInitReport, page OnInit, event in page OnInit, OnPreReport, event in OnPreReport, OnPreDataItem, event in OnPreDataItem, OnAfterGetRecord, event in OnAfterGetRecord, OnPostDataItem, event in OnPostDataItem, OnPostReport, event in OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('1025', 'SubstituteReport, OnInitReport, event in OnInitReport, page OnInit, event in page OnInit, OnPreReport, event in OnPreReport, OnPreDataItem, event in OnPreDataItem, OnAfterGetRecord, event in OnAfterGetRecord, OnPostDataItem, event in OnPostDataItem, OnPostReport, event in OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Languages_Run_PropertyDe()
    var
        Obs: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1036);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes De", false);
        Obs.Observe('1036', L.Take());
        GlobalLanguage(2057);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes De", false);
        Obs.Observe('2057', L.Take());
        GlobalLanguage(1041);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes De", false);
        Obs.Observe('1041', L.Take());
        GlobalLanguage(1025);
        L.Start(false);
        Report.Run(Report::"DOT RcTimes De", false);
        Obs.Observe('1025', L.Take());
        GlobalLanguage(1033);
        Obs.Expect('1036', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Expect('2057', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Expect('1041', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Expect('1025', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_LanguageSet_RunRequestPage()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        L.SetAt('OnInitReport language');
        if Report.RunRequestPage(Report::"DOT RcTimes Set") = '' then;
        Obs.Observe('OnInitReport language', L.Take());
        Obs.Expect('OnInitReport language', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_RegionSet_RunRequestPage()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        L.SetAt('OnInitReport de-DE');
        if Report.RunRequestPage(Report::"DOT RcTimes Set") = '' then;
        Obs.Observe('OnInitReport de-DE', L.Take());
        L.Start(false);
        L.SetAt('OnInitReport en-GB');
        if Report.RunRequestPage(Report::"DOT RcTimes Set") = '' then;
        Obs.Observe('OnInitReport en-GB', L.Take());
        Obs.Expect('OnInitReport de-DE', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnOpenPage, page handler, OnClosePage: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Expect('OnInitReport en-GB', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnOpenPage, page handler, OnClosePage: en-GB [15/01/2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSet')]
    procedure RcTimes_LanguageSet_RunRequestPage_Handler()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        L.SetAt('OnInitReport language');
        if Report.RunRequestPage(Report::"DOT RcTimes Set") = '' then;
        Obs.Observe('OnInitReport language', L.Take());
        Obs.Expect('OnInitReport language', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSet')]
    procedure RcTimes_RegionSet_RunRequestPage_Handler()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        L.SetAt('OnInitReport de-DE');
        if Report.RunRequestPage(Report::"DOT RcTimes Set") = '' then;
        Obs.Observe('OnInitReport de-DE', L.Take());
        L.Start(false);
        L.SetAt('OnInitReport en-GB');
        if Report.RunRequestPage(Report::"DOT RcTimes Set") = '' then;
        Obs.Observe('OnInitReport en-GB', L.Take());
        Obs.Expect('OnInitReport de-DE', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('OnInitReport en-GB', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_LanguageSet_VariableRunRequestPage()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        L.SetAt('OnInitReport language');
        Clear(S);
        if S.RunRequestPage() = '' then;
        Obs.Observe('OnInitReport language', L.Take());
        Obs.Expect('OnInitReport language', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_RegionSet_VariableRunRequestPage()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        L.SetAt('OnInitReport de-DE');
        Clear(S);
        if S.RunRequestPage() = '' then;
        Obs.Observe('OnInitReport de-DE', L.Take());
        L.Start(false);
        L.SetAt('OnInitReport en-GB');
        Clear(S);
        if S.RunRequestPage() = '' then;
        Obs.Observe('OnInitReport en-GB', L.Take());
        Obs.Expect('OnInitReport de-DE', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnOpenPage, page handler, OnClosePage: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Expect('OnInitReport en-GB', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnOpenPage, page handler, OnClosePage: en-GB [15/01/2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_LanguageSet_Run()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        L.SetAt('OnInitReport language');
        Report.Run(Report::"DOT RcTimes Set", false);
        Obs.Observe('OnInitReport language', L.Take());
        L.Start(false);
        L.SetAt('OnPreReport language');
        Report.Run(Report::"DOT RcTimes Set", false);
        Obs.Observe('OnPreReport language', L.Take());
        L.Start(false);
        L.SetAt('OnAfterGetRecord language');
        Report.Run(Report::"DOT RcTimes Set", false);
        Obs.Observe('OnAfterGetRecord language', L.Take());
        Obs.Expect('OnInitReport language', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('OnPreReport language', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('OnAfterGetRecord language', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_RegionSet_Run()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        L.SetAt('OnInitReport de-DE');
        Report.Run(Report::"DOT RcTimes Set", false);
        Obs.Observe('OnInitReport de-DE', L.Take());
        L.Start(false);
        L.SetAt('OnInitReport en-GB');
        Report.Run(Report::"DOT RcTimes Set", false);
        Obs.Observe('OnInitReport en-GB', L.Take());
        L.Start(false);
        L.SetAt('OnPreReport de-DE');
        Report.Run(Report::"DOT RcTimes Set", false);
        Obs.Observe('OnPreReport de-DE', L.Take());
        L.Start(false);
        L.SetAt('OnPreReport en-GB');
        Report.Run(Report::"DOT RcTimes Set", false);
        Obs.Observe('OnPreReport en-GB', L.Take());
        L.Start(false);
        L.SetAt('OnAfterGetRecord de-DE');
        Report.Run(Report::"DOT RcTimes Set", false);
        Obs.Observe('OnAfterGetRecord de-DE', L.Take());
        L.Start(false);
        L.SetAt('OnAfterGetRecord en-GB');
        Report.Run(Report::"DOT RcTimes Set", false);
        Obs.Observe('OnAfterGetRecord en-GB', L.Take());
        Obs.Expect('OnInitReport de-DE', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Expect('OnInitReport en-GB', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-GB [15/01/2023 15:04:05] [15:04]');
        Obs.Expect('OnPreReport de-DE', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('OnPreReport en-GB', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('OnAfterGetRecord de-DE', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('OnAfterGetRecord en-GB', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_LanguageSet_Run_PageShown()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        L.SetAt('OnInitReport language');
        Report.Run(Report::"DOT RcTimes Set", true);
        Obs.Observe('OnInitReport language', L.Take());
        L.Start(false);
        L.SetAt('OnOpenPage language');
        Report.Run(Report::"DOT RcTimes Set", true);
        Obs.Observe('OnOpenPage language', L.Take());
        Obs.Expect('OnInitReport language', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('OnOpenPage language', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_RegionSet_Run_PageShown()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        L.SetAt('OnInitReport de-DE');
        Report.Run(Report::"DOT RcTimes Set", true);
        Obs.Observe('OnInitReport de-DE', L.Take());
        L.Start(false);
        L.SetAt('OnInitReport en-GB');
        Report.Run(Report::"DOT RcTimes Set", true);
        Obs.Observe('OnInitReport en-GB', L.Take());
        L.Start(false);
        L.SetAt('OnOpenPage de-DE');
        Report.Run(Report::"DOT RcTimes Set", true);
        Obs.Observe('OnOpenPage de-DE', L.Take());
        L.Start(false);
        L.SetAt('OnOpenPage en-GB');
        Report.Run(Report::"DOT RcTimes Set", true);
        Obs.Observe('OnOpenPage en-GB', L.Take());
        Obs.Expect('OnInitReport de-DE', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnOpenPage, page handler, OnClosePage, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Expect('OnInitReport en-GB', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnOpenPage, page handler, OnClosePage, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-GB [15/01/2023 15:04:05] [15:04]');
        Obs.Expect('OnOpenPage de-DE', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Expect('OnOpenPage en-GB', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-GB [15/01/2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_LanguageSet_VariableRunModal()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        L.SetAt('OnInitReport language');
        Clear(S);
        S.UseRequestPage(false);
        S.RunModal();
        Obs.Observe('OnInitReport language', L.Take());
        L.Start(false);
        L.SetAt('OnPreReport language');
        Clear(S);
        S.UseRequestPage(false);
        S.RunModal();
        Obs.Observe('OnPreReport language', L.Take());
        Obs.Expect('OnInitReport language', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('OnPreReport language', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_RegionSet_VariableRunModal()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        L.SetAt('OnInitReport de-DE');
        Clear(S);
        S.UseRequestPage(false);
        S.RunModal();
        Obs.Observe('OnInitReport de-DE', L.Take());
        L.Start(false);
        L.SetAt('OnInitReport en-GB');
        Clear(S);
        S.UseRequestPage(false);
        S.RunModal();
        Obs.Observe('OnInitReport en-GB', L.Take());
        L.Start(false);
        L.SetAt('OnPreReport de-DE');
        Clear(S);
        S.UseRequestPage(false);
        S.RunModal();
        Obs.Observe('OnPreReport de-DE', L.Take());
        L.Start(false);
        L.SetAt('OnPreReport en-GB');
        Clear(S);
        S.UseRequestPage(false);
        S.RunModal();
        Obs.Observe('OnPreReport en-GB', L.Take());
        Obs.Expect('OnInitReport de-DE', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Expect('OnInitReport en-GB', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-GB [15/01/2023 15:04:05] [15:04]');
        Obs.Expect('OnPreReport de-DE', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('OnPreReport en-GB', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_LanguageSet_Execute()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        L.SetAt('OnInitReport language');
        Report.Execute(Report::"DOT RcTimes Set", '');
        Obs.Observe('OnInitReport language', L.Take());
        L.Start(false);
        L.SetAt('OnPreReport language');
        Report.Execute(Report::"DOT RcTimes Set", '');
        Obs.Observe('OnPreReport language', L.Take());
        Obs.Expect('OnInitReport language', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('OnPreReport language', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_RegionSet_Execute()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        L.SetAt('OnInitReport de-DE');
        Report.Execute(Report::"DOT RcTimes Set", '');
        Obs.Observe('OnInitReport de-DE', L.Take());
        L.Start(false);
        L.SetAt('OnInitReport en-GB');
        Report.Execute(Report::"DOT RcTimes Set", '');
        Obs.Observe('OnInitReport en-GB', L.Take());
        L.Start(false);
        L.SetAt('OnPreReport de-DE');
        Report.Execute(Report::"DOT RcTimes Set", '');
        Obs.Observe('OnPreReport de-DE', L.Take());
        L.Start(false);
        L.SetAt('OnPreReport en-GB');
        Report.Execute(Report::"DOT RcTimes Set", '');
        Obs.Observe('OnPreReport en-GB', L.Take());
        Obs.Expect('OnInitReport de-DE', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Expect('OnInitReport en-GB', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-GB [15/01/2023 15:04:05] [15:04]');
        Obs.Expect('OnPreReport de-DE', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('OnPreReport en-GB', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_LanguageSet_SaveAsXml()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        L.Start(false);
        L.SetAt('OnInitReport language');
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes SetData", '', ReportFormat::Xml, Out) then;
        Obs.Observe('OnInitReport language', L.Take());
        L.Start(false);
        L.SetAt('OnPreReport language');
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes SetData", '', ReportFormat::Xml, Out) then;
        Obs.Observe('OnPreReport language', L.Take());
        Obs.Expect('OnInitReport language', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('OnPreReport language', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_RegionSet_SaveAsXml()
    var
        Obs: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        L.Start(false);
        L.SetAt('OnInitReport de-DE');
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes SetData", '', ReportFormat::Xml, Out) then;
        Obs.Observe('OnInitReport de-DE', L.Take());
        L.Start(false);
        L.SetAt('OnInitReport en-GB');
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes SetData", '', ReportFormat::Xml, Out) then;
        Obs.Observe('OnInitReport en-GB', L.Take());
        L.Start(false);
        L.SetAt('OnPreReport de-DE');
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes SetData", '', ReportFormat::Xml, Out) then;
        Obs.Observe('OnPreReport de-DE', L.Take());
        L.Start(false);
        L.SetAt('OnPreReport en-GB');
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if Report.SaveAs(Report::"DOT RcTimes SetData", '', ReportFormat::Xml, Out) then;
        Obs.Observe('OnPreReport en-GB', L.Take());
        Obs.Expect('OnInitReport de-DE', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Expect('OnInitReport en-GB', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-GB [15/01/2023 15:04:05] [15:04]');
        Obs.Expect('OnPreReport de-DE', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('OnPreReport en-GB', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_LanguageSet_VariableProcedure()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        L.SetAt('OnInitReport language');
        Clear(S);
        S.Show();
        Obs.Observe('OnInitReport language', L.Take());
        Obs.Expect('OnInitReport language', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_RegionSet_VariableProcedure()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        L.SetAt('OnInitReport de-DE');
        Clear(S);
        S.Show();
        Obs.Observe('OnInitReport de-DE', L.Take());
        L.Start(false);
        L.SetAt('OnInitReport en-GB');
        Clear(S);
        S.Show();
        Obs.Observe('OnInitReport en-GB', L.Take());
        Obs.Expect('OnInitReport de-DE', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | procedure: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Expect('OnInitReport en-GB', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | procedure: en-GB [15/01/2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_LanguageSet_SecondRun()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        L.SetAt('OnPreReport language');
        Clear(S);
        S.UseRequestPage(false);
        S.Run();
        L.Start(false);
        S.UseRequestPage(false);
        S.Run();
        Obs.Observe('OnPreReport language', L.Take());
        Obs.Expect('OnPreReport language', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_RegionSet_SecondRun()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        L.SetAt('OnPreReport de-DE');
        Clear(S);
        S.UseRequestPage(false);
        S.Run();
        L.Start(false);
        S.UseRequestPage(false);
        S.Run();
        Obs.Observe('OnPreReport de-DE', L.Take());
        L.Start(false);
        L.SetAt('OnPreReport en-GB');
        Clear(S);
        S.UseRequestPage(false);
        S.Run();
        L.Start(false);
        S.UseRequestPage(false);
        S.Run();
        Obs.Observe('OnPreReport en-GB', L.Take());
        Obs.Expect('OnPreReport de-DE', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('OnPreReport en-GB', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_VariableLanguage_RunRequestPage()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.Language := 1031;
        if S.RunRequestPage() = '' then;
        Obs.Observe('1031', L.Take());
        Obs.Expect('1031', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_VariableRegionDe_RunRequestPage()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.FormatRegion := 'de-DE';
        if S.RunRequestPage() = '' then;
        Obs.Observe('de-DE', L.Take());
        Obs.Expect('de-DE', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnOpenPage, page handler, OnClosePage: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_VariableRegionGb_RunRequestPage()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.FormatRegion := 'en-GB';
        if S.RunRequestPage() = '' then;
        Obs.Observe('en-GB', L.Take());
        Obs.Expect('en-GB', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnOpenPage, page handler, OnClosePage: en-GB [15/01/2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSet')]
    procedure RcTimes_VariableLanguage_RunRequestPage_Handler()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.Language := 1031;
        if S.RunRequestPage() = '' then;
        Obs.Observe('1031', L.Take());
        Obs.Expect('1031', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSet')]
    procedure RcTimes_VariableRegionDe_RunRequestPage_Handler()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.FormatRegion := 'de-DE';
        if S.RunRequestPage() = '' then;
        Obs.Observe('de-DE', L.Take());
        Obs.Expect('de-DE', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSet')]
    procedure RcTimes_VariableRegionGb_RunRequestPage_Handler()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.FormatRegion := 'en-GB';
        if S.RunRequestPage() = '' then;
        Obs.Observe('en-GB', L.Take());
        Obs.Expect('en-GB', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_VariableLanguage_Run()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.Language := 1031;
        S.UseRequestPage(false);
        S.Run();
        Obs.Observe('1031', L.Take());
        Obs.Expect('1031', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_VariableRegionDe_Run()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.FormatRegion := 'de-DE';
        S.UseRequestPage(false);
        S.Run();
        Obs.Observe('de-DE', L.Take());
        Obs.Expect('de-DE', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_VariableRegionGb_Run()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.FormatRegion := 'en-GB';
        S.UseRequestPage(false);
        S.Run();
        Obs.Observe('en-GB', L.Take());
        Obs.Expect('en-GB', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-GB [15/01/2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_VariableLanguage_Run_PageShown()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.Language := 1031;
        S.Run();
        Obs.Observe('1031', L.Take());
        Obs.Expect('1031', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_VariableRegionDe_Run_PageShown()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.FormatRegion := 'de-DE';
        S.Run();
        Obs.Observe('de-DE', L.Take());
        Obs.Expect('de-DE', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnOpenPage, page handler, OnClosePage, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_VariableRegionGb_Run_PageShown()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.FormatRegion := 'en-GB';
        S.Run();
        Obs.Observe('en-GB', L.Take());
        Obs.Expect('en-GB', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnOpenPage, page handler, OnClosePage, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-GB [15/01/2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_VariableLanguage_RunModal()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.Language := 1031;
        S.UseRequestPage(false);
        S.RunModal();
        Obs.Observe('1031', L.Take());
        Obs.Expect('1031', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_VariableRegionDe_RunModal()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.FormatRegion := 'de-DE';
        S.UseRequestPage(false);
        S.RunModal();
        Obs.Observe('de-DE', L.Take());
        Obs.Expect('de-DE', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_VariableRegionGb_RunModal()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.FormatRegion := 'en-GB';
        S.UseRequestPage(false);
        S.RunModal();
        Obs.Observe('en-GB', L.Take());
        Obs.Expect('en-GB', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-GB [15/01/2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_VariableLanguage_Execute()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.Language := 1031;
        S.Execute('');
        Obs.Observe('1031', L.Take());
        Obs.Expect('1031', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_VariableRegionDe_Execute()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.FormatRegion := 'de-DE';
        S.Execute('');
        Obs.Observe('de-DE', L.Take());
        Obs.Expect('de-DE', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_VariableRegionGb_Execute()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.FormatRegion := 'en-GB';
        S.Execute('');
        Obs.Observe('en-GB', L.Take());
        Obs.Expect('en-GB', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-GB [15/01/2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_VariableLanguage_SaveAsXml()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes SetData";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        L.Start(false);
        S.Language := 1031;
        Clear(Blob);
        Blob.CreateOutStream(Out);
        S.SaveAs('', ReportFormat::Xml, Out);
        Obs.Observe('1031', L.Take());
        Obs.Expect('1031', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_VariableRegionDe_SaveAsXml()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes SetData";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        L.Start(false);
        S.FormatRegion := 'de-DE';
        Clear(Blob);
        Blob.CreateOutStream(Out);
        S.SaveAs('', ReportFormat::Xml, Out);
        Obs.Observe('de-DE', L.Take());
        Obs.Expect('de-DE', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_VariableRegionGb_SaveAsXml()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes SetData";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        L.Start(false);
        S.FormatRegion := 'en-GB';
        Clear(Blob);
        Blob.CreateOutStream(Out);
        S.SaveAs('', ReportFormat::Xml, Out);
        Obs.Observe('en-GB', L.Take());
        Obs.Expect('en-GB', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-GB [15/01/2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_VariableLanguage_RefusedSaveAs()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        L.Start(false);
        S.Language := 1031;
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if S.SaveAs('', ReportFormat::Xml, Out) then;
        Obs.Observe('1031', L.Take());
        Obs.Expect('1031', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_VariableRegionDe_RefusedSaveAs()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        L.Start(false);
        S.FormatRegion := 'de-DE';
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if S.SaveAs('', ReportFormat::Xml, Out) then;
        Obs.Observe('de-DE', L.Take());
        Obs.Expect('de-DE', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_VariableRegionGb_RefusedSaveAs()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        L.Start(false);
        S.FormatRegion := 'en-GB';
        Clear(Blob);
        Blob.CreateOutStream(Out);
        if S.SaveAs('', ReportFormat::Xml, Out) then;
        Obs.Observe('en-GB', L.Take());
        Obs.Expect('en-GB', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSet')]
    procedure RcTimes_VariableLanguage_ProcedureAfterRunRequestPage()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.Language := 1031;
        if S.RunRequestPage() = '' then;
        S.Show();
        Obs.Observe('1031', L.Take());
        Obs.Expect('1031', 'OnInitReport, page OnInit, handler, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSet')]
    procedure RcTimes_VariableRegionDe_ProcedureAfterRunRequestPage()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.FormatRegion := 'de-DE';
        if S.RunRequestPage() = '' then;
        S.Show();
        Obs.Observe('de-DE', L.Take());
        Obs.Expect('de-DE', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | procedure: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSet')]
    procedure RcTimes_VariableRegionGb_ProcedureAfterRunRequestPage()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        L.Start(false);
        S.FormatRegion := 'en-GB';
        if S.RunRequestPage() = '' then;
        S.Show();
        Obs.Observe('en-GB', L.Take());
        Obs.Expect('en-GB', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | procedure: en-GB [15/01/2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_RegionSet_RunRequestPage_OnOpenPage()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        L.SetAt('OnOpenPage de-DE');
        if Report.RunRequestPage(Report::"DOT RcTimes Set") = '' then;
        Obs.Observe('OnOpenPage de-DE', L.Take());
        L.Start(false);
        L.SetAt('OnOpenPage en-GB');
        if Report.RunRequestPage(Report::"DOT RcTimes Set") = '' then;
        Obs.Observe('OnOpenPage en-GB', L.Take());
        Obs.Expect('OnOpenPage de-DE', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Expect('OnOpenPage en-GB', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Format_Run_None()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        S.UseRequestPage(false);
        S.Run();
        Obs.Observe('none', L.Take());
        Obs.Expect('none', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Format_Run_LanguageInOnInitReport()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        L.SetAt('OnInitReport language');
        S.UseRequestPage(false);
        S.Run();
        Obs.Observe('language in OnInitReport', L.Take());
        Obs.Expect('language in OnInitReport', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Format_Run_LanguageInOnPreReport()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        L.SetAt('OnPreReport language');
        S.UseRequestPage(false);
        S.Run();
        Obs.Observe('language in OnPreReport', L.Take());
        Obs.Expect('language in OnPreReport', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Format_Run_LanguageOfTheVariable()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        S.Language := 1031;
        S.UseRequestPage(false);
        S.Run();
        Obs.Observe('Language of the variable', L.Take());
        Obs.Expect('Language of the variable', 'OnInitReport, page OnInit, OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Format_Run_RegionInOnInitReport()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        L.SetAt('OnInitReport de-DE');
        S.UseRequestPage(false);
        S.Run();
        Obs.Observe('region in OnInitReport', L.Take());
        Obs.Expect('region in OnInitReport', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Format_Run_RegionInOnPreReport()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        L.SetAt('OnPreReport de-DE');
        S.UseRequestPage(false);
        S.Run();
        Obs.Observe('region in OnPreReport', L.Take());
        Obs.Expect('region in OnPreReport', 'OnInitReport, page OnInit, OnPreReport: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Format_Run_RegionOfTheVariable()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        S.FormatRegion := 'de-DE';
        S.UseRequestPage(false);
        S.Run();
        Obs.Observe('region of the variable', L.Take());
        Obs.Expect('region of the variable', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_Format_RunRequestPage_None()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        if S.RunRequestPage() = '' then;
        Obs.Observe('none', L.Take());
        Obs.Expect('none', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_Format_RunRequestPage_LanguageInOnInitReport()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        L.SetAt('OnInitReport language');
        if S.RunRequestPage() = '' then;
        Obs.Observe('language in OnInitReport', L.Take());
        Obs.Expect('language in OnInitReport', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_Format_RunRequestPage_LanguageInOnPreReport()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        L.SetAt('OnPreReport language');
        if S.RunRequestPage() = '' then;
        Obs.Observe('language in OnPreReport', L.Take());
        Obs.Expect('language in OnPreReport', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_Format_RunRequestPage_LanguageOfTheVariable()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        S.Language := 1031;
        if S.RunRequestPage() = '' then;
        Obs.Observe('Language of the variable', L.Take());
        Obs.Expect('Language of the variable', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_Format_RunRequestPage_RegionInOnInitReport()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        L.SetAt('OnInitReport de-DE');
        if S.RunRequestPage() = '' then;
        Obs.Observe('region in OnInitReport', L.Take());
        Obs.Expect('region in OnInitReport', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnOpenPage, page handler, OnClosePage: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_Format_RunRequestPage_RegionInOnPreReport()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        L.SetAt('OnPreReport de-DE');
        if S.RunRequestPage() = '' then;
        Obs.Observe('region in OnPreReport', L.Take());
        Obs.Expect('region in OnPreReport', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_Format_RunRequestPage_RegionOfTheVariable()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        S.FormatRegion := 'de-DE';
        if S.RunRequestPage() = '' then;
        Obs.Observe('region of the variable', L.Take());
        Obs.Expect('region of the variable', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnOpenPage, page handler, OnClosePage: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSet')]
    procedure RcTimes_Format_RunRequestPage_Handler_None()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        if S.RunRequestPage() = '' then;
        Obs.Observe('none', L.Take());
        Obs.Expect('none', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSet')]
    procedure RcTimes_Format_RunRequestPage_Handler_LanguageInOnInitReport()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        L.SetAt('OnInitReport language');
        if S.RunRequestPage() = '' then;
        Obs.Observe('language in OnInitReport', L.Take());
        Obs.Expect('language in OnInitReport', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSet')]
    procedure RcTimes_Format_RunRequestPage_Handler_LanguageInOnPreReport()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        L.SetAt('OnPreReport language');
        if S.RunRequestPage() = '' then;
        Obs.Observe('language in OnPreReport', L.Take());
        Obs.Expect('language in OnPreReport', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSet')]
    procedure RcTimes_Format_RunRequestPage_Handler_LanguageOfTheVariable()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        S.Language := 1031;
        if S.RunRequestPage() = '' then;
        Obs.Observe('Language of the variable', L.Take());
        Obs.Expect('Language of the variable', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSet')]
    procedure RcTimes_Format_RunRequestPage_Handler_RegionInOnInitReport()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        L.SetAt('OnInitReport de-DE');
        if S.RunRequestPage() = '' then;
        Obs.Observe('region in OnInitReport', L.Take());
        Obs.Expect('region in OnInitReport', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSet')]
    procedure RcTimes_Format_RunRequestPage_Handler_RegionInOnPreReport()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        L.SetAt('OnPreReport de-DE');
        if S.RunRequestPage() = '' then;
        Obs.Observe('region in OnPreReport', L.Take());
        Obs.Expect('region in OnPreReport', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSet')]
    procedure RcTimes_Format_RunRequestPage_Handler_RegionOfTheVariable()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        S.FormatRegion := 'de-DE';
        if S.RunRequestPage() = '' then;
        Obs.Observe('region of the variable', L.Take());
        Obs.Expect('region of the variable', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Format_VariableProcedure_None()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        S.Show();
        Obs.Observe('none', L.Take());
        Obs.Expect('none', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Format_VariableProcedure_LanguageInOnInitReport()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        L.SetAt('OnInitReport language');
        S.Show();
        Obs.Observe('language in OnInitReport', L.Take());
        Obs.Expect('language in OnInitReport', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Format_VariableProcedure_LanguageInOnPreReport()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        L.SetAt('OnPreReport language');
        S.Show();
        Obs.Observe('language in OnPreReport', L.Take());
        Obs.Expect('language in OnPreReport', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Format_VariableProcedure_LanguageOfTheVariable()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        S.Language := 1031;
        S.Show();
        Obs.Observe('Language of the variable', L.Take());
        Obs.Expect('Language of the variable', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Format_VariableProcedure_RegionInOnInitReport()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        L.SetAt('OnInitReport de-DE');
        S.Show();
        Obs.Observe('region in OnInitReport', L.Take());
        Obs.Expect('region in OnInitReport', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | procedure: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Format_VariableProcedure_RegionInOnPreReport()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        L.SetAt('OnPreReport de-DE');
        S.Show();
        Obs.Observe('region in OnPreReport', L.Take());
        Obs.Expect('region in OnPreReport', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Format_VariableProcedure_RegionOfTheVariable()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes Set";
    begin
        Clear(S);
        L.Start(false);
        L.FormatFirst();
        S.FormatRegion := 'de-DE';
        S.Show();
        Obs.Observe('region of the variable', L.Take());
        Obs.Expect('region of the variable', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | procedure: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Format_Run_PropertyDe()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes De";
    begin
        L.Start(false);
        L.FormatFirst();
        S.UseRequestPage(false);
        S.Run();
        Obs.Observe('De', L.Take());
        Obs.Expect('De', 'OnInitReport, page OnInit: en-US [1/15/2023 3:04:05 PM] [3:04 PM] | OnPreReport, OnPreDataItem, OnAfterGetRecord, OnPostDataItem, OnPostReport: de-DE [15.01.2023 15:04:05] [15:04]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDe')]
    procedure RcTimes_Format_RunRequestPage_Handler_PropertyDe()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes De";
    begin
        L.Start(false);
        L.FormatFirst();
        if S.RunRequestPage() = '' then;
        Obs.Observe('De', L.Take());
        Obs.Expect('De', 'OnInitReport, page OnInit, handler: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    procedure RcTimes_Format_VariableProcedure_PropertyDe()
    var
        Obs: Codeunit "Probe Observer";
        S: Report "DOT RcTimes De";
    begin
        L.Start(false);
        L.FormatFirst();
        S.Show();
        Obs.Observe('De', L.Take());
        Obs.Expect('De', 'OnInitReport, page OnInit, procedure: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('PageSet')]
    procedure RcTimes_LanguageSet_RunRequestPage_OnOpenPage()
    var
        Obs: Codeunit "Probe Observer";
    begin
        L.Start(false);
        L.SetAt('OnOpenPage language');
        if Report.RunRequestPage(Report::"DOT RcTimes Set") = '' then;
        Obs.Observe('OnOpenPage language', L.Take());
        Obs.Expect('OnOpenPage language', 'OnInitReport, page OnInit, OnOpenPage, page handler, OnClosePage: en-US [1/15/2023 3:04:05 PM] [3:04 PM]');
        Obs.Verify();
    end;

    [ReportHandler]
    procedure HandleNone(var Handled: Report "DOT RcTimes None")
    begin
        L.At('handler');
    end;

    [ReportHandler]
    procedure HandleDe(var Handled: Report "DOT RcTimes De")
    begin
        L.At('handler');
    end;

    [ReportHandler]
    procedure HandleGb(var Handled: Report "DOT RcTimes Gb")
    begin
        L.At('handler');
    end;

    [ReportHandler]
    procedure HandleUs(var Handled: Report "DOT RcTimes Us")
    begin
        L.At('handler');
    end;

    [ReportHandler]
    procedure HandleFr(var Handled: Report "DOT RcTimes Fr")
    begin
        L.At('handler');
    end;

    [ReportHandler]
    procedure HandleJa(var Handled: Report "DOT RcTimes Ja")
    begin
        L.At('handler');
    end;

    [ReportHandler]
    procedure HandleSet(var Handled: Report "DOT RcTimes Set")
    begin
        L.At('handler');
    end;

    [TryFunction]
    local procedure TryRun(Id: Integer)
    begin
        Report.Run(Id, false);
    end;

    [TryFunction]
    local procedure TryRunModal(Id: Integer)
    begin
        Report.RunModal(Id, false);
    end;

    [TryFunction]
    local procedure TryExecute(Id: Integer)
    begin
        Report.Execute(Id, '');
    end;

    [TryFunction]
    local procedure TrySaveAsXml(Id: Integer)
    begin
        if Report.SaveAsXml(Id, TemporaryPath() + 'DotRcTimes.xml') then;
    end;

    [TryFunction]
    local procedure TrySaveAsPdf(Id: Integer)
    begin
        if Report.SaveAsPdf(Id, TemporaryPath() + 'DotRcTimes.pdf') then;
    end;

    [ReportHandler]
    procedure HandleLayout(var Handled: Report "DOT RcTimes Layout")
    begin
        L.At('handler');
    end;

    [RequestPageHandler]
    procedure PageNone(var RequestPage: TestRequestPage "DOT RcTimes None")
    begin
        L.At('page handler');
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure PageSet(var RequestPage: TestRequestPage "DOT RcTimes Set")
    begin
        L.At('page handler');
        RequestPage.OK().Invoke();
    end;
}
