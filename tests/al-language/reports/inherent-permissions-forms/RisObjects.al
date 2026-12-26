// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Fixtures used: own objects of this file; RDLC layout: a copy of _fixtures/layouts/FixtureLayout.rdlc per report (an Xml save does not render it)
// Probe: al-runner issue 10589 (report properties). Measured in a standalone app on BC 28.5; 27.5 and 29.0 by the corpus CI.
// Facts:
//   - twin reports without and with InherentPermissions, InherentEntitlements and both, for the starts of RisTests.al.
// BC versions: 27 - 29

table 62100 "LT RIS Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[10]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 62101 "LT RIS Side"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

// The reports write through this publisher, so a test codeunit reads only what its own log instance collected.
codeunit 62100 "LT RIS Events"
{
    [IntegrationEvent(false, false)]
    procedure OnTag(Tag: Text)
    begin
    end;
}

codeunit 62101 "LT RIS Log"
{
    EventSubscriberInstance = Manual;

    var
        Entries: Text;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT RIS Events", OnTag, '', false, false)]
    local procedure Add(Tag: Text)
    begin
        Entries += Tag + '; ';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

report 62100 "LT RIS PN"
{
    UseRequestPage = false;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62101 "LT RIS PX"
{
    UseRequestPage = false;
    ProcessingOnly = true;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62102 "LT RIS PE"
{
    UseRequestPage = false;
    ProcessingOnly = true;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62103 "LT RIS PB"
{
    UseRequestPage = false;
    ProcessingOnly = true;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62104 "LT RIS SN"
{
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './_fixtures/layouts/FixtureLayout_LTRISSN.rdlc';

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62105 "LT RIS SX"
{
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './_fixtures/layouts/FixtureLayout_LTRISSX.rdlc';
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62106 "LT RIS SE"
{
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './_fixtures/layouts/FixtureLayout_LTRISSE.rdlc';
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62107 "LT RIS SB"
{
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './_fixtures/layouts/FixtureLayout_LTRISSB.rdlc';
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62108 "LT RIS LN"
{
    UseRequestPage = false;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            var
                Loaded: Boolean;
            begin
                Loaded := Row.AreFieldsLoaded(Txt);
                Events.OnTag('row' + Format(Row.Id) + ' loaded=' + Format(Loaded, 0, 2) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62109 "LT RIS LX"
{
    UseRequestPage = false;
    ProcessingOnly = true;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            var
                Loaded: Boolean;
            begin
                Loaded := Row.AreFieldsLoaded(Txt);
                Events.OnTag('row' + Format(Row.Id) + ' loaded=' + Format(Loaded, 0, 2) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62110 "LT RIS LE"
{
    UseRequestPage = false;
    ProcessingOnly = true;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            var
                Loaded: Boolean;
            begin
                Loaded := Row.AreFieldsLoaded(Txt);
                Events.OnTag('row' + Format(Row.Id) + ' loaded=' + Format(Loaded, 0, 2) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62111 "LT RIS LB"
{
    UseRequestPage = false;
    ProcessingOnly = true;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            var
                Loaded: Boolean;
            begin
                Loaded := Row.AreFieldsLoaded(Txt);
                Events.OnTag('row' + Format(Row.Id) + ' loaded=' + Format(Loaded, 0, 2) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62112 "LT RIS MN"
{
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './_fixtures/layouts/FixtureLayout_LTRISMN.rdlc';

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            var
                Loaded: Boolean;
            begin
                Loaded := Row.AreFieldsLoaded(Txt);
                Events.OnTag('row' + Format(Row.Id) + ' loaded=' + Format(Loaded, 0, 2) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62113 "LT RIS MX"
{
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './_fixtures/layouts/FixtureLayout_LTRISMX.rdlc';
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            var
                Loaded: Boolean;
            begin
                Loaded := Row.AreFieldsLoaded(Txt);
                Events.OnTag('row' + Format(Row.Id) + ' loaded=' + Format(Loaded, 0, 2) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62114 "LT RIS ME"
{
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './_fixtures/layouts/FixtureLayout_LTRISME.rdlc';
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            var
                Loaded: Boolean;
            begin
                Loaded := Row.AreFieldsLoaded(Txt);
                Events.OnTag('row' + Format(Row.Id) + ' loaded=' + Format(Loaded, 0, 2) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62115 "LT RIS MB"
{
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './_fixtures/layouts/FixtureLayout_LTRISMB.rdlc';
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            var
                Loaded: Boolean;
            begin
                Loaded := Row.AreFieldsLoaded(Txt);
                Events.OnTag('row' + Format(Row.Id) + ' loaded=' + Format(Loaded, 0, 2) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62116 "LT RIS ON"
{
    Caption = 'LT RIS Object';
    UseRequestPage = false;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
        Events.OnTag('oid ' + CurrReport.ObjectId(false).Replace('62116', '#') + ' / ' + CurrReport.ObjectId(true).Replace('62116', '#'));
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62117 "LT RIS OX"
{
    Caption = 'LT RIS Object';
    UseRequestPage = false;
    ProcessingOnly = true;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
        Events.OnTag('oid ' + CurrReport.ObjectId(false).Replace('62117', '#') + ' / ' + CurrReport.ObjectId(true).Replace('62117', '#'));
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62118 "LT RIS OE"
{
    Caption = 'LT RIS Object';
    UseRequestPage = false;
    ProcessingOnly = true;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
        Events.OnTag('oid ' + CurrReport.ObjectId(false).Replace('62118', '#') + ' / ' + CurrReport.ObjectId(true).Replace('62118', '#'));
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62119 "LT RIS OB"
{
    Caption = 'LT RIS Object';
    UseRequestPage = false;
    ProcessingOnly = true;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
        Events.OnTag('oid ' + CurrReport.ObjectId(false).Replace('62119', '#') + ' / ' + CurrReport.ObjectId(true).Replace('62119', '#'));
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62120 "LT RIS QN"
{
    Caption = 'LT RIS Object';
    UseRequestPage = false;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
        Events.OnTag('oid ' + CurrReport.ObjectId(false).Replace('62120', '#') + ' / ' + CurrReport.ObjectId(true).Replace('62120', '#'));
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62121 "LT RIS QX"
{
    Caption = 'LT RIS Object';
    UseRequestPage = false;
    ProcessingOnly = true;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
        Events.OnTag('oid ' + CurrReport.ObjectId(false).Replace('62121', '#') + ' / ' + CurrReport.ObjectId(true).Replace('62121', '#'));
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62122 "LT RIS QE"
{
    Caption = 'LT RIS Object';
    UseRequestPage = false;
    ProcessingOnly = true;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
        Events.OnTag('oid ' + CurrReport.ObjectId(false).Replace('62122', '#') + ' / ' + CurrReport.ObjectId(true).Replace('62122', '#'));
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62123 "LT RIS QB"
{
    Caption = 'LT RIS Object';
    UseRequestPage = false;
    ProcessingOnly = true;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
        Events.OnTag('oid ' + CurrReport.ObjectId(false).Replace('62123', '#') + ' / ' + CurrReport.ObjectId(true).Replace('62123', '#'));
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

reportextension 62100 "LT RIS Ext N" extends "LT RIS QN"
{
    trigger OnPreReport()
    var
        Events: Codeunit "LT RIS Events";
    begin
        Events.OnTag('ext oid ' + CurrReport.ObjectId(false).Replace('62120', '#') + ' / ' + CurrReport.ObjectId(true).Replace('62120', '#'));
    end;
}

reportextension 62101 "LT RIS Ext X" extends "LT RIS QX"
{
    trigger OnPreReport()
    var
        Events: Codeunit "LT RIS Events";
    begin
        Events.OnTag('ext oid ' + CurrReport.ObjectId(false).Replace('62121', '#') + ' / ' + CurrReport.ObjectId(true).Replace('62121', '#'));
    end;
}

reportextension 62102 "LT RIS Ext E" extends "LT RIS QE"
{
    trigger OnPreReport()
    var
        Events: Codeunit "LT RIS Events";
    begin
        Events.OnTag('ext oid ' + CurrReport.ObjectId(false).Replace('62122', '#') + ' / ' + CurrReport.ObjectId(true).Replace('62122', '#'));
    end;
}

reportextension 62103 "LT RIS Ext B" extends "LT RIS QB"
{
    trigger OnPreReport()
    var
        Events: Codeunit "LT RIS Events";
    begin
        Events.OnTag('ext oid ' + CurrReport.ObjectId(false).Replace('62123', '#') + ' / ' + CurrReport.ObjectId(true).Replace('62123', '#'));
    end;
}

report 62124 "LT RIS G2N"
{
    UseRequestPage = false;
    ProcessingOnly = true;
    Permissions = tabledata "LT RIS Row" = RIMD, tabledata "LT RIS Side" = RIMD;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62125 "LT RIS G2X"
{
    UseRequestPage = false;
    ProcessingOnly = true;
    Permissions = tabledata "LT RIS Row" = RIMD, tabledata "LT RIS Side" = RIMD;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62126 "LT RIS G2E"
{
    UseRequestPage = false;
    ProcessingOnly = true;
    Permissions = tabledata "LT RIS Row" = RIMD, tabledata "LT RIS Side" = RIMD;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62127 "LT RIS G2B"
{
    UseRequestPage = false;
    ProcessingOnly = true;
    Permissions = tabledata "LT RIS Row" = RIMD, tabledata "LT RIS Side" = RIMD;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62128 "LT RIS G3N"
{
    UseRequestPage = false;
    ProcessingOnly = true;
    Permissions = tabledata "LT RIS Row" = rd;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62129 "LT RIS G3X"
{
    UseRequestPage = false;
    ProcessingOnly = true;
    Permissions = tabledata "LT RIS Row" = rd;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62130 "LT RIS G3E"
{
    UseRequestPage = false;
    ProcessingOnly = true;
    Permissions = tabledata "LT RIS Row" = rd;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62131 "LT RIS G3B"
{
    UseRequestPage = false;
    ProcessingOnly = true;
    Permissions = tabledata "LT RIS Row" = rd;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Events.OnTag('preitem [' + Row.GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id) + ' iso=' + Format(Row.ReadIsolation()) + ' other=' + Format(Row.CurrentCompany() <> CompanyName(), 0, 2) + ' txt=' + Row.Txt);
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62132 "LT RIS K8N"
{
    DefaultRenderingLayout = L;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqA; ReqA) { ApplicationArea = All; }
                field(ReqB; ReqB) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            ReqA := 'a';
            Events.OnTag('open');
        end;
    }

    rendering
    {
        layout(L)
        {
            Type = RDLC;
            LayoutFile = './_fixtures/layouts/FixtureLayout_LTRISK8N.rdlc';
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
        ReqA: Text;
        ReqB: Text;
}

report 62133 "LT RIS K8X"
{
    DefaultRenderingLayout = L;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqA; ReqA) { ApplicationArea = All; }
                field(ReqB; ReqB) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            ReqA := 'a';
            Events.OnTag('open');
        end;
    }

    rendering
    {
        layout(L)
        {
            Type = RDLC;
            LayoutFile = './_fixtures/layouts/FixtureLayout_LTRISK8X.rdlc';
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
        ReqA: Text;
        ReqB: Text;
}

report 62134 "LT RIS K8E"
{
    DefaultRenderingLayout = L;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqA; ReqA) { ApplicationArea = All; }
                field(ReqB; ReqB) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            ReqA := 'a';
            Events.OnTag('open');
        end;
    }

    rendering
    {
        layout(L)
        {
            Type = RDLC;
            LayoutFile = './_fixtures/layouts/FixtureLayout_LTRISK8E.rdlc';
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
        ReqA: Text;
        ReqB: Text;
}

report 62135 "LT RIS K8B"
{
    DefaultRenderingLayout = L;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqA; ReqA) { ApplicationArea = All; }
                field(ReqB; ReqB) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            ReqA := 'a';
            Events.OnTag('open');
        end;
    }

    rendering
    {
        layout(L)
        {
            Type = RDLC;
            LayoutFile = './_fixtures/layouts/FixtureLayout_LTRISK8B.rdlc';
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
        ReqA: Text;
        ReqB: Text;
}

report 62136 "LT RIS K9N"
{
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './_fixtures/layouts/FixtureLayout_LTRISK9N.rdlc';

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id));
            end;
        }
        dataitem(Row2; "LT RIS Row")
        {
            column(Id2; Id) { }

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('second' + Format(Row2.Id));
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62137 "LT RIS K9X"
{
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './_fixtures/layouts/FixtureLayout_LTRISK9X.rdlc';
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id));
            end;
        }
        dataitem(Row2; "LT RIS Row")
        {
            column(Id2; Id) { }

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('second' + Format(Row2.Id));
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62138 "LT RIS K9E"
{
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './_fixtures/layouts/FixtureLayout_LTRISK9E.rdlc';
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id));
            end;
        }
        dataitem(Row2; "LT RIS Row")
        {
            column(Id2; Id) { }

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('second' + Format(Row2.Id));
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62139 "LT RIS K9B"
{
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './_fixtures/layouts/FixtureLayout_LTRISK9B.rdlc';
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIS Row")
        {
            column(Id; Id) { }

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('row' + Format(Row.Id));
            end;
        }
        dataitem(Row2; "LT RIS Row")
        {
            column(Id2; Id) { }

            trigger OnAfterGetRecord()
            begin
                Events.OnTag('second' + Format(Row2.Id));
            end;
        }
    }
    trigger OnInitReport()
    begin
        Events.OnTag('init');
    end;

    trigger OnPreReport()
    begin
        Events.OnTag('pre');
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIS Side";
    begin
        Side.Id := Side.Count() + 1;
        Side.Insert();
        Events.OnTag('post');
    end;

    var
        Events: Codeunit "LT RIS Events";
}

report 62140 "LT RIS Starter"
{
    UseRequestPage = false;
    ProcessingOnly = true;

    trigger OnPreReport()
    var
        Events: Codeunit "LT RIS Events";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Events.OnTag('starter');
        case Form of
            'RUN':
                Report.Run(Target, false);
            'MODAL':
                Report.RunModal(Target, false);
            'EXECUTE':
                Report.Execute(Target, '');
            'SAVEAS':
                begin
                    TempBlob.CreateOutStream(OutS);
                    Events.OnTag('saved=' + Format(Report.SaveAs(Target, '', ReportFormat::Xml, OutS), 0, 2) + ' output=' + Format(TempBlob.HasValue(), 0, 2));
                end;
        end;
        Events.OnTag('back');
    end;

    procedure Set(NewTarget: Integer; NewForm: Text)
    begin
        Target := NewTarget;
        Form := NewForm;
    end;

    var
        Target: Integer;
        Form: Text;
}
