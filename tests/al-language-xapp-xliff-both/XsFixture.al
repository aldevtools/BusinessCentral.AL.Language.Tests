// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-translations-overview
// A label, a table with a field caption and an option caption, and a report with a label column and a labels entry. This app ships
// a de-DE and a de-AT translation file in Translations/; tests/al-language/localization/app-xliff/XliffSiblingCulture.al reads them.
// The objects 65021 and 65022 also have units in the sv-SE, sv-FI and en-US files; XliffLockedLabel.al and XliffSwedishFinland.al in
// the same folder read them. Every target begins with the region of its file (DE, AT, SE, FI, US), every source with S.

// local object: this app ships a de-DE and a de-AT translation file, and a translation unit belongs to an object of its own app
codeunit 65190 "LT XS Both Labels"
{
    var
        SampleLbl: Label 'Source Label';

    procedure ReadLabel(): Text
    begin
        exit(SampleLbl);
    end;
}

// local object: field and option captions with a unit in this app's translation file(s)
table 65191 "LT XS Both Row"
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
report 65192 "LT XS Both Report"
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

// local object: Labels declared Locked with a unit in this app's translation files, each beside an unlocked twin with the same units
codeunit 65021 "LT XS Both Locked Labels"
{
    trigger OnRun()
    var
        OnRunLbl: Label 'S OnRun', Locked = true;
    begin
        OnRunText := OnRunLbl;
    end;

    var
        EveryLockedLbl: Label 'S Every', Locked = true;
        EveryFreeLbl: Label 'S Every';
        DeOnlyLockedLbl: Label 'S DeOnly', Locked = true;
        DeOnlyFreeLbl: Label 'S DeOnly';
        AtOnlyLockedLbl: Label 'S AtOnly', Locked = true;
        AtOnlyFreeLbl: Label 'S AtOnly';
        UsOnlyLockedLbl: Label 'S UsOnly', Locked = true;
        UsOnlyFreeLbl: Label 'S UsOnly';
        OldLockedLbl: Label 'S Old', Locked = true;
        OldFreeLbl: Label 'S Old';
        NotTrLockedLbl: Label 'S NotTr', Locked = true;
        NotTrFreeLbl: Label 'S NotTr';
        NoAttrLockedLbl: Label 'S NoAttr', Locked = true;
        NoAttrFreeLbl: Label 'S NoAttr';
        NoTextLockedLbl: Label 'S NoText', Locked = true;
        NoTextFreeLbl: Label 'S NoText';
        StateLockedLbl: Label 'S State', Locked = true;
        StateFreeLbl: Label 'S State';
        NoUnitLockedLbl: Label 'S NoUnit', Locked = true;
        NoUnitFreeLbl: Label 'S NoUnit';
        CommentFirstLbl: Label 'S CommentFirst', Comment = 'c', Locked = true;
        CommentLastLbl: Label 'S CommentLast', Locked = true, Comment = 'c';
        LengthFirstLbl: Label 'S LengthFirst', MaxLength = 14, Locked = true;
        LengthLastLbl: Label 'S LengthLast', Locked = true, MaxLength = 12;
        NotLockedLbl: Label 'S NotLocked', Locked = false;
        OnRunText: Text;

    procedure ReadLocked(): Text
    begin
        exit(EveryLockedLbl + '|' + DeOnlyLockedLbl + '|' + AtOnlyLockedLbl + '|' + UsOnlyLockedLbl + '|' + OldLockedLbl + '|' + NotTrLockedLbl + '|' + NoAttrLockedLbl + '|' + NoTextLockedLbl + '|' + StateLockedLbl + '|' + NoUnitLockedLbl);
    end;

    procedure ReadFree(): Text
    begin
        exit(EveryFreeLbl + '|' + DeOnlyFreeLbl + '|' + AtOnlyFreeLbl + '|' + UsOnlyFreeLbl + '|' + OldFreeLbl + '|' + NotTrFreeLbl + '|' + NoAttrFreeLbl + '|' + NoTextFreeLbl + '|' + StateFreeLbl + '|' + NoUnitFreeLbl);
    end;

    procedure ReadForms(): Text
    begin
        exit(CommentFirstLbl + '|' + CommentLastLbl + '|' + LengthFirstLbl + '|' + LengthLastLbl + '|' + NotLockedLbl);
    end;

    procedure ReadOnRun(): Text
    begin
        exit(OnRunText);
    end;

    procedure ReadUse(Use: Text): Text
    var
        Row: Record "LT XS Both Locale Row";
        Info: ErrorInfo;
        Json: JsonObject;
        Items: List of [Text];
        Parts: array[2] of Text;
        ShortCode: Code[20];
        Result: Text;
        UseLbl: Label 'S Use', Locked = true;
    begin
        case Use of
            'Assign':
                Result := UseLbl;
            'Code':
                begin
                    ShortCode := UseLbl;
                    Result := ShortCode;
                end;
            'Argument':
                Result := Echo(UseLbl);
            'Variant':
                Result := EchoVariant(UseLbl);
            'Format':
                Result := Format(UseLbl);
            'StrLen':
                Result := Format(StrLen(EveryLockedLbl), 0, 9);
            'Concat':
                Result := '<' + UseLbl + '>';
            'AddAssign':
                begin
                    Result := '<';
                    Result += UseLbl;
                end;
            'StrSubstNo':
                Result := StrSubstNo(UseLbl) + StrSubstNo('<%1>', UseLbl);
            'Equal':
                Result := Format(UseLbl = 'S Use', 0, 9);
            'Case':
                case 'S Use' of
                    UseLbl:
                        Result := 'source';
                    else
                        Result := 'other';
                end;
            'Error':
                begin
                    asserterror Error(UseLbl);
                    Result := GetLastErrorText();
                end;
            'ErrorInfo':
                begin
                    Info.Message := UseLbl;
                    Result := Info.Message;
                end;
            'Field':
                begin
                    Row.Note := UseLbl;
                    Result := Row.Note;
                end;
            'Validate':
                begin
                    Row.Validate(Note, UseLbl);
                    Result := Row.Note;
                end;
            'Filter':
                begin
                    Row.SetFilter(Note, UseLbl);
                    Result := Row.GetFilter(Note);
                end;
            'List':
                begin
                    Items.Add(UseLbl);
                    Result := Items.Get(1);
                end;
            'Array':
                begin
                    Parts[2] := UseLbl;
                    Result := Parts[2];
                end;
            'Json':
                begin
                    Json.Add('a', UseLbl);
                    Json.WriteTo(Result);
                end;
            'Exit':
                exit(UseLbl);
        end;
        exit(Result);
    end;

    local procedure Echo(Value: Text): Text
    begin
        exit(Value);
    end;

    local procedure EchoVariant(Value: Variant): Text
    begin
        exit(Format(Value));
    end;
}

// local object: a Locked Label as a global and as a local of this kind of object, with a unit in this app's translation files
table 65021 "LT XS Both Locale Row"
{
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Note; Text[50]) { }
        field(3; Checked; Text[50])
        {
            trigger OnValidate()
            var
                ValidateLbl: Label 'S Validate', Locked = true;
            begin
                Checked := ValidateLbl;
            end;
        }
        field(10; "Every"; Integer)
        {
            Caption = 'S Every';
        }
        field(20; "Every Kind"; Option)
        {
            Caption = 'S Every Kind';
            OptionMembers = First,Second;
            OptionCaption = 'S Every first,S Every second';
        }
        field(11; "FiOnly"; Integer)
        {
            Caption = 'S FiOnly';
        }
        field(21; "FiOnly Kind"; Option)
        {
            Caption = 'S FiOnly Kind';
            OptionMembers = First,Second;
            OptionCaption = 'S FiOnly first,S FiOnly second';
        }
        field(12; "SeOnly"; Integer)
        {
            Caption = 'S SeOnly';
        }
        field(22; "SeOnly Kind"; Option)
        {
            Caption = 'S SeOnly Kind';
            OptionMembers = First,Second;
            OptionCaption = 'S SeOnly first,S SeOnly second';
        }
        field(13; "UsOnly"; Integer)
        {
            Caption = 'S UsOnly';
        }
        field(23; "UsOnly Kind"; Option)
        {
            Caption = 'S UsOnly Kind';
            OptionMembers = First,Second;
            OptionCaption = 'S UsOnly first,S UsOnly second';
        }
        field(14; "FiOld"; Integer)
        {
            Caption = 'S FiOld';
        }
        field(24; "FiOld Kind"; Option)
        {
            Caption = 'S FiOld Kind';
            OptionMembers = First,Second;
            OptionCaption = 'S FiOld first,S FiOld second';
        }
        field(15; "SeOld"; Integer)
        {
            Caption = 'S SeOld';
        }
        field(25; "SeOld Kind"; Option)
        {
            Caption = 'S SeOld Kind';
            OptionMembers = First,Second;
            OptionCaption = 'S SeOld first,S SeOld second';
        }
        field(16; "SeNoAttr"; Integer)
        {
            Caption = 'S SeNoAttr';
        }
        field(26; "SeNoAttr Kind"; Option)
        {
            Caption = 'S SeNoAttr Kind';
            OptionMembers = First,Second;
            OptionCaption = 'S SeNoAttr first,S SeNoAttr second';
        }
        field(17; "NoUnit"; Integer)
        {
            Caption = 'S NoUnit';
        }
        field(27; "NoUnit Kind"; Option)
        {
            Caption = 'S NoUnit Kind';
            OptionMembers = First,Second;
            OptionCaption = 'S NoUnit first,S NoUnit second';
        }
    }
    keys
    {
        key(PK; Id) { }
    }

    var
        GlobalLbl: Label 'S table global', Locked = true;

    procedure ReadPlace(): Text
    var
        LocalLbl: Label 'S table local', Locked = true;
    begin
        exit(GlobalLbl + '|' + LocalLbl);
    end;
}

// local object: a Locked Label as a global and as a local of this kind of object, with a unit in this app's translation files
page 65021 "LT XS Both Locale Page"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT XS Both Locale Row";

    var
        GlobalLbl: Label 'S page global', Locked = true;

    procedure ReadPlace(): Text
    var
        LocalLbl: Label 'S page local', Locked = true;
    begin
        exit(GlobalLbl + '|' + LocalLbl);
    end;
}

// local object: a Locked Label as a global and as a local of this kind of object, with a unit in this app's translation files
report 65021 "LT XS Both Locale Report"
{
    ProcessingOnly = true;
    UsageCategory = None;

    var
        GlobalLbl: Label 'S report global', Locked = true;

    procedure ReadPlace(): Text
    var
        LocalLbl: Label 'S report local', Locked = true;
    begin
        exit(GlobalLbl + '|' + LocalLbl);
    end;
}

// local object: a Locked Label as a global and as a local of this kind of object, with a unit in this app's translation files
xmlport 65021 "LT XS Both Locale Port"
{
    UseRequestPage = false;

    schema
    {
        textelement(root) { }
    }

    var
        GlobalLbl: Label 'S xmlport global', Locked = true;

    procedure ReadPlace(): Text
    var
        LocalLbl: Label 'S xmlport local', Locked = true;
    begin
        exit(GlobalLbl + '|' + LocalLbl);
    end;
}

// local object: a Locked Label as a global and as a local of this kind of object, with a unit in this app's translation files
tableextension 65021 "LT XS Both Locale Tab Ext" extends "LT XS Both Locale Row"
{
    var
        ExtGlobalLbl: Label 'S Exttableextension global', Locked = true;

    procedure ExtReadPlace(): Text
    var
        ExtLocalLbl: Label 'S Exttableextension local', Locked = true;
    begin
        exit(ExtGlobalLbl + '|' + ExtLocalLbl);
    end;
}

// local object: a Locked Label as a global and as a local of this kind of object, with a unit in this app's translation files
pageextension 65021 "LT XS Both Locale Pag Ext" extends "LT XS Both Locale Page"
{
    var
        ExtGlobalLbl: Label 'S Extpageextension global', Locked = true;

    procedure ExtReadPlace(): Text
    var
        ExtLocalLbl: Label 'S Extpageextension local', Locked = true;
    begin
        exit(ExtGlobalLbl + '|' + ExtLocalLbl);
    end;
}

// local object: a Locked Label as a global and as a local of this kind of object, with a unit in this app's translation files
reportextension 65021 "LT XS Both Locale Rep Ext" extends "LT XS Both Locale Report"
{
    var
        ExtGlobalLbl: Label 'S Extreportextension global', Locked = true;

    procedure ExtReadPlace(): Text
    var
        ExtLocalLbl: Label 'S Extreportextension local', Locked = true;
    begin
        exit(ExtGlobalLbl + '|' + ExtLocalLbl);
    end;
}

// local object: enum captions with units in this app's Swedish and English translation files
enum 65021 "LT XS Both Locale Kind"
{
    Extensible = false;

    value(0; "Every")
    {
        Caption = 'S Every';
    }
    value(1; "FiOnly")
    {
        Caption = 'S FiOnly';
    }
    value(2; "SeOnly")
    {
        Caption = 'S SeOnly';
    }
    value(3; "UsOnly")
    {
        Caption = 'S UsOnly';
    }
    value(4; "FiOld")
    {
        Caption = 'S FiOld';
    }
    value(5; "SeOld")
    {
        Caption = 'S SeOld';
    }
    value(6; "SeNoAttr")
    {
        Caption = 'S SeNoAttr';
    }
    value(7; "NoUnit")
    {
        Caption = 'S NoUnit';
    }
}

// local object: query columns over the captions of this app's table
query 65021 "LT XS Both Locale Query"
{
    elements
    {
        dataitem(Row; "LT XS Both Locale Base")
        {
            column(EveryColumn; "Every") { }
            column(FiOnlyColumn; "FiOnly") { }
            column(SeOnlyColumn; "SeOnly") { }
            column(UsOnlyColumn; "UsOnly") { }
            column(FiOldColumn; "FiOld") { }
            column(SeOldColumn; "SeOld") { }
            column(SeNoAttrColumn; "SeNoAttr") { }
            column(NoUnitColumn; "NoUnit") { }
        }
    }
}

// local object: a table a query can read (the row table above is temporary), with captions in this app's Swedish and English files
table 65022 "LT XS Both Locale Base"
{
    Caption = 'S Base';

    fields
    {
        field(1; Id; Integer) { }
        field(10; "Every"; Integer)
        {
            Caption = 'S Every';
        }
        field(11; "FiOnly"; Integer)
        {
            Caption = 'S FiOnly';
        }
        field(12; "SeOnly"; Integer)
        {
            Caption = 'S SeOnly';
        }
        field(13; "UsOnly"; Integer)
        {
            Caption = 'S UsOnly';
        }
        field(14; "FiOld"; Integer)
        {
            Caption = 'S FiOld';
        }
        field(15; "SeOld"; Integer)
        {
            Caption = 'S SeOld';
        }
        field(16; "SeNoAttr"; Integer)
        {
            Caption = 'S SeNoAttr';
        }
        field(17; "NoUnit"; Integer)
        {
            Caption = 'S NoUnit';
        }
    }
    keys
    {
        key(PK; Id) { }
    }
}

// local object: control captions with units in this app's Swedish and English files, on a page no extension extends
page 65022 "LT XS Both Locale Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT XS Both Locale Base";

    layout
    {
        area(Content)
        {
            field("Every"; Rec."Every") { }
            field("Every Own"; Rec."Every")
            {
                Caption = 'S Every Own';
            }
            field("FiOnly"; Rec."FiOnly") { }
            field("FiOnly Own"; Rec."FiOnly")
            {
                Caption = 'S FiOnly Own';
            }
            field("SeOnly"; Rec."SeOnly") { }
            field("SeOnly Own"; Rec."SeOnly")
            {
                Caption = 'S SeOnly Own';
            }
            field("UsOnly"; Rec."UsOnly") { }
            field("UsOnly Own"; Rec."UsOnly")
            {
                Caption = 'S UsOnly Own';
            }
            field("FiOld"; Rec."FiOld") { }
            field("FiOld Own"; Rec."FiOld")
            {
                Caption = 'S FiOld Own';
            }
            field("SeOld"; Rec."SeOld") { }
            field("SeOld Own"; Rec."SeOld")
            {
                Caption = 'S SeOld Own';
            }
            field("SeNoAttr"; Rec."SeNoAttr") { }
            field("SeNoAttr Own"; Rec."SeNoAttr")
            {
                Caption = 'S SeNoAttr Own';
            }
            field("NoUnit"; Rec."NoUnit") { }
            field("NoUnit Own"; Rec."NoUnit")
            {
                Caption = 'S NoUnit Own';
            }
        }
    }
}

// No file has a unit for its captions: used by XliffSwedishFinland.al.
enum 65022 "LT XS Both Locale Plain Kind"
{
    value(0; First) { Caption = 'S First'; }
    value(1; Second) { Caption = 'S Second'; }
}
