// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-translations-overview
// A label, a table with a field caption and an option caption, and a report with a label column and a labels entry. This app ships
// only a de-DE translation file in Translations/; tests/al-language/localization/app-xliff/XliffSiblingCulture.al reads them.

// local object: this app ships only a de-DE translation file, and a translation unit belongs to an object of its own app
codeunit 65182 "LT XS De De Labels"
{
    var
        SampleLbl: Label 'Source Label';

    procedure ReadLabel(): Text
    begin
        exit(SampleLbl);
    end;
}

// local object: field and option captions with a unit in this app's translation file(s)
table 65183 "LT XS De De Row"
{
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer)
        {
            Caption = 'Source Field';
        }
        field(2; Kind; Option)
        {
            OptionMembers = First,Second;
            OptionCaption = 'Source First,Source Second';
        }
    }
    keys
    {
        key(PK; Id) { }
    }
}

// local object: a report label column and a labels entry with a unit in this app's translation file(s)
report 65184 "LT XS De De Report"
{
    UsageCategory = None;
    ProcessingOnly = false;

    dataset
    {
        dataitem(Header; Integer)
        {
            DataItemTableView = where(Number = const(1));

            column(LabelColumn; ReportLbl) { }

            trigger OnAfterGetRecord()
            begin
                CurrReport.Language := LanguageId;
                CurrReport.FormatRegion := RegionCode;
            end;
        }
    }

    labels
    {
        SectionLabel = 'Source Section Label';
    }

    var
        LanguageId: Integer;
        RegionCode: Text[80];
        ReportLbl: Label 'Source Report Label';

    procedure SetLanguage(NewLanguageId: Integer; NewRegionCode: Text[80])
    begin
        LanguageId := NewLanguageId;
        RegionCode := NewRegionCode;
    end;
}
