// Fixtures of EmptyLookupValidate.al (runner issue 10118): what a page does when it opens over a view with no rows.
// "ELK Hdr" has a LookupPageId and logs every field OnValidate (the "No." one errors when ELK Log.SetFailNo is on);
// "ELK Plain" has no LookupPageId. "ELK Rev" has a primary key against field-number order ("No." = 3, then
// "Doc Type" = 1); its "Doc Type" OnValidate errors when ELK Log.SetFailDocType is on.
// One page per page type and property set; every trigger appends to the ELK Log.
// local object: page types, page properties and page triggers are what the tests check.
// ELK Subscribers logs the OnBefore/OnAfterValidateEvent of "No." and the OnNewRecordEvent of "ELK List".
// Probe: written against a local BC 29.0.54011.55816 service tier. BC versions: 27.5, 28.5, 29.0.

table 76580 "ELK Hdr"
{
    DataClassification = CustomerContent;
    LookupPageId = "ELK List";

    fields
    {
        field(1; "Doc Type"; Option)
        {
            OptionMembers = Quote,"Order";
            trigger OnValidate()
            var
                Log: Codeunit "ELK Log";
            begin
                Log.Add(StrSubstNo('T.VDT(%1,x=%2,cf=%3)', "Doc Type", xRec."Doc Type", CurrFieldNo));
            end;
        }
        field(3; "No."; Code[20])
        {
            trigger OnValidate()
            var
                Log: Codeunit "ELK Log";
            begin
                Log.Add(StrSubstNo('T.VNo(%1,x=%2,cf=%3)', "No.", xRec."No.", CurrFieldNo));
                if Log.FailNo() then
                    Error('ELK No. validate %1', "No.");
            end;
        }
        field(4; "Group Code"; Code[20])
        {
            trigger OnValidate()
            var
                Log: Codeunit "ELK Log";
            begin
                Log.Add(StrSubstNo('T.VG(%1,x=%2)', "Group Code", xRec."Group Code"));
                if Log.FailGroup() then
                    Error('ELK Group validate %1', "Group Code");
            end;
        }
        field(5; Descr; Text[30]) { }
    }

    keys
    {
        key(PK; "Doc Type", "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('T.Ins(' + Log.R(Rec) + ')');
    end;

    trigger OnModify()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('T.Mod(' + Log.R(Rec) + ')');
    end;
}

table 76581 "ELK Plain"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Doc Type"; Option)
        {
            OptionMembers = Quote,"Order";
        }
        field(3; "No."; Code[20])
        {
            trigger OnValidate()
            var
                Log: Codeunit "ELK Log";
            begin
                Log.Add(StrSubstNo('T.PVNo(%1,x=%2,cf=%3)', "No.", xRec."No.", CurrFieldNo));
                if Log.FailNo() then
                    Error('ELK Plain No. validate %1', "No.");
            end;
        }
        field(4; "Group Code"; Code[20]) { }
    }

    keys
    {
        key(PK; "Doc Type", "No.") { Clustered = true; }
    }
}

table 76582 "ELK Rev"
{
    // The primary key runs against field-number order: "No." (field 3) first, then "Doc Type" (field 1).
    DataClassification = CustomerContent;
    LookupPageId = "ELK Rev List";

    fields
    {
        field(1; "Doc Type"; Option)
        {
            OptionMembers = Quote,"Order";
            trigger OnValidate()
            var
                Log: Codeunit "ELK Log";
            begin
                Log.Add(StrSubstNo('T.RVDT(%1,x=%2,cf=%3)', "Doc Type", xRec."Doc Type", CurrFieldNo));
                if Log.FailDocType() then
                    Error('ELK Rev Doc Type validate %1', "Doc Type");
            end;
        }
        field(3; "No."; Code[20])
        {
            trigger OnValidate()
            var
                Log: Codeunit "ELK Log";
            begin
                Log.Add(StrSubstNo('T.RVNo(%1,x=%2,cf=%3)', "No.", xRec."No.", CurrFieldNo));
                if Log.FailNo() then
                    Error('ELK Rev No. validate %1', "No.");
            end;
        }
    }

    keys
    {
        key(PK; "No.", "Doc Type") { Clustered = true; }
    }
}

page 76580 "ELK List"
{
    PageType = List;
    SourceTable = "ELK Hdr";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Doc Type"; Rec."Doc Type") { ApplicationArea = All; }
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Log: Codeunit "ELK Log";
                    begin
                        Log.Add('L.CVNo(' + Rec."No." + ')');
                    end;
                }
                field("Group Code"; Rec."Group Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('L.Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('L.Open(' + Log.R(Rec) + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('L.New(' + Log.R(Rec) + ',below=' + Format(BelowxRec) + ')');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('L.AGR(' + Log.R(Rec) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('L.AGCR(' + Log.R(Rec) + ')');
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('L.Close');
    end;
}

page 76581 "ELK List Ed"
{
    PageType = List;
    SourceTable = "ELK Hdr";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Doc Type"; Rec."Doc Type") { ApplicationArea = All; }
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Log: Codeunit "ELK Log";
                    begin
                        Log.Add('E.CVNo(' + Rec."No." + ')');
                    end;
                }
                field("Group Code"; Rec."Group Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('E.Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('E.Open(' + Log.R(Rec) + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('E.New(' + Log.R(Rec) + ',below=' + Format(BelowxRec) + ')');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('E.AGR(' + Log.R(Rec) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('E.AGCR(' + Log.R(Rec) + ')');
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('E.Close');
    end;
}

page 76582 "ELK List NoIns"
{
    PageType = List;
    SourceTable = "ELK Hdr";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Doc Type"; Rec."Doc Type") { ApplicationArea = All; }
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Log: Codeunit "ELK Log";
                    begin
                        Log.Add('N.CVNo(' + Rec."No." + ')');
                    end;
                }
                field("Group Code"; Rec."Group Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('N.Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('N.Open(' + Log.R(Rec) + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('N.New(' + Log.R(Rec) + ',below=' + Format(BelowxRec) + ')');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('N.AGR(' + Log.R(Rec) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('N.AGCR(' + Log.R(Rec) + ')');
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('N.Close');
    end;
}

page 76583 "ELK List Temp"
{
    PageType = List;
    SourceTable = "ELK Hdr";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Doc Type"; Rec."Doc Type") { ApplicationArea = All; }
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Log: Codeunit "ELK Log";
                    begin
                        Log.Add('M.CVNo(' + Rec."No." + ')');
                    end;
                }
                field("Group Code"; Rec."Group Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('M.Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('M.Open(' + Log.R(Rec) + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('M.New(' + Log.R(Rec) + ',below=' + Format(BelowxRec) + ')');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('M.AGR(' + Log.R(Rec) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('M.AGCR(' + Log.R(Rec) + ')');
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('M.Close');
    end;
}

page 76584 "ELK Card"
{
    PageType = Card;
    SourceTable = "ELK Hdr";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Doc Type"; Rec."Doc Type") { ApplicationArea = All; }
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Log: Codeunit "ELK Log";
                    begin
                        Log.Add('C.CVNo(' + Rec."No." + ')');
                    end;
                }
                field("Group Code"; Rec."Group Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('C.Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('C.Open(' + Log.R(Rec) + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('C.New(' + Log.R(Rec) + ',below=' + Format(BelowxRec) + ')');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('C.AGR(' + Log.R(Rec) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('C.AGCR(' + Log.R(Rec) + ')');
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('C.Close');
    end;
}

page 76585 "ELK Plain List"
{
    PageType = List;
    SourceTable = "ELK Plain";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Doc Type"; Rec."Doc Type") { ApplicationArea = All; }
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Log: Codeunit "ELK Log";
                    begin
                        Log.Add('P.CVNo(' + Rec."No." + ')');
                    end;
                }
                field("Group Code"; Rec."Group Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('P.Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('P.Open(' + Log.RP(Rec) + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('P.New(' + Log.RP(Rec) + ',below=' + Format(BelowxRec) + ')');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('P.AGR(' + Log.RP(Rec) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('P.AGCR(' + Log.RP(Rec) + ')');
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('P.Close');
    end;
}

page 76586 "ELK Worksheet"
{
    PageType = Worksheet;
    SourceTable = "ELK Hdr";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Doc Type"; Rec."Doc Type") { ApplicationArea = All; }
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        Log: Codeunit "ELK Log";
                    begin
                        Log.Add('W.CVNo(' + Rec."No." + ')');
                    end;
                }
                field("Group Code"; Rec."Group Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('W.Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('W.Open(' + Log.R(Rec) + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('W.New(' + Log.R(Rec) + ',below=' + Format(BelowxRec) + ')');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('W.AGR(' + Log.R(Rec) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('W.AGCR(' + Log.R(Rec) + ')');
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('W.Close');
    end;
}

page 76587 "ELK Rev List"
{
    PageType = List;
    SourceTable = "ELK Rev";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Doc Type"; Rec."Doc Type") { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('R.Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('R.Open(' + Log.RR(Rec) + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('R.New(' + Log.RR(Rec) + ',below=' + Format(BelowxRec) + ')');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('R.AGR(' + Log.RR(Rec) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('R.AGCR(' + Log.RR(Rec) + ')');
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('R.Close');
    end;
}

codeunit 76580 "ELK Log"
{
    SingleInstance = true;

    var
        LogText: Text;
        FailNoFlag: Boolean;
        FailGroupFlag: Boolean;
        FailDocTypeFlag: Boolean;

    procedure Reset()
    begin
        LogText := '';
        FailNoFlag := false;
        FailGroupFlag := false;
        FailDocTypeFlag := false;
    end;

    procedure Add(Entry: Text)
    begin
        if LogText <> '' then
            LogText += ';';
        LogText += Entry;
    end;

    procedure Value(): Text
    begin
        exit(LogText);
    end;

    procedure SetFailNo(NewValue: Boolean)
    begin
        FailNoFlag := NewValue;
    end;

    procedure SetFailGroup(NewValue: Boolean)
    begin
        FailGroupFlag := NewValue;
    end;

    procedure FailNo(): Boolean
    begin
        exit(FailNoFlag);
    end;

    procedure FailGroup(): Boolean
    begin
        exit(FailGroupFlag);
    end;

    procedure SetFailDocType(NewValue: Boolean)
    begin
        FailDocTypeFlag := NewValue;
    end;

    procedure FailDocType(): Boolean
    begin
        exit(FailDocTypeFlag);
    end;

    procedure R(Hdr: Record "ELK Hdr"): Text
    begin
        exit(StrSubstNo('%1/%2/%3', Hdr."Doc Type", Hdr."No.", Hdr."Group Code"));
    end;

    procedure RP(Plain: Record "ELK Plain"): Text
    begin
        exit(StrSubstNo('%1/%2/%3', Plain."Doc Type", Plain."No.", Plain."Group Code"));
    end;

    procedure RR(Rev: Record "ELK Rev"): Text
    begin
        exit(StrSubstNo('%1/%2', Rev."No.", Rev."Doc Type"));
    end;
}

codeunit 76581 "ELK Subscribers"
{
    [EventSubscriber(ObjectType::Table, Database::"ELK Hdr", 'OnBeforeValidateEvent', 'No.', false, false)]
    local procedure HdrOnBeforeValidateNo(var Rec: Record "ELK Hdr"; var xRec: Record "ELK Hdr"; CurrFieldNo: Integer)
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('S.BVNo(' + Rec."No." + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"ELK Hdr", 'OnAfterValidateEvent', 'No.', false, false)]
    local procedure HdrOnAfterValidateNo(var Rec: Record "ELK Hdr"; var xRec: Record "ELK Hdr"; CurrFieldNo: Integer)
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('S.AVNo(' + Rec."No." + ')');
    end;

    [EventSubscriber(ObjectType::Page, Page::"ELK List", 'OnNewRecordEvent', '', false, false)]
    local procedure ListOnNewRecord(var Rec: Record "ELK Hdr"; BelowxRec: Boolean; var xRec: Record "ELK Hdr")
    var
        Log: Codeunit "ELK Log";
    begin
        Log.Add('S.LNew(' + Rec."No." + ')');
    end;
}
