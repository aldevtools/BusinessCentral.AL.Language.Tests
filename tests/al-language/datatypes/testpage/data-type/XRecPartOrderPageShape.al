// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-saverecord-method
// Scope: in-scope
// local object: the properties and triggers of the host Document, of the lines part and of the lines table are what is under test
// Fixtures used: Assert, table "LT Y41 GK Row"; own tables, pages, page extensions and codeunits 99920 to 99940
// Pins (al-runner issue 12249) the xRec a page extension's OnAfterValidate reads when the host is shaped like the standard order page
//   and the part like its lines part.
// BC versions: 27, 28, 29

codeunit 99920 "PXF Log"
{
    SingleInstance = true;

    var
        XLog: Text;
        CLog: Text;
        ModeNo: Integer;

    procedure SetMode(NewMode: Integer)
    begin
        ModeNo := NewMode;
    end;

    procedure Mode(): Integer
    begin
        exit(ModeNo);
    end;

    // xRec entries: '<where> <Rec.Q>,<xRec.Q>,<xRec."Line No.">,<Rec."Line No.">'
    procedure X(Where: Text; RecQ: Integer; XRecQ: Integer; XLine: Integer; LineNo: Integer)
    begin
        XLog += Where + ' ' + Format(RecQ) + ',' + Format(XRecQ) + ',' + Format(XLine, 0, 9) + ',' + Format(LineNo, 0, 9) + '; ';
    end;

    // Calls: OnFindRecord's Which, OnNextRecord's steps, table triggers and OnModifyRecord.
    procedure C(Entry: Text)
    begin
        CLog += Entry + '; ';
    end;

    procedure Phase(Name: Text)
    begin
        XLog += '[' + Name + '] ';
        CLog += '[' + Name + '] ';
    end;

    procedure TakeX(): Text
    var
        Result: Text;
    begin
        Result := XLog;
        XLog := '';
        exit(Result);
    end;

    procedure TakeC(): Text
    var
        Result: Text;
    begin
        Result := CLog;
        CLog := '';
        exit(Result);
    end;
}

table 99920 "PXF Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Ref; Code[20]) { }
        field(4; Q; Integer) { }
    }

    keys { key(PK; "Doc No.", "Line No.") { Clustered = true; } }
}

table 99921 "PXF Line V"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Ref; Code[20]) { }
        field(4; Q; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "PXF Log";
            begin
                Log.C('tv ' + Format(Q) + ',' + Format(xRec.Q) + ',' + Format(xRec."Line No.", 0, 9));
            end;
        }
    }

    keys { key(PK; "Doc No.", "Line No.") { Clustered = true; } }
}

table 99922 "PXF Line I"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Ref; Code[20]) { }
        field(4; Q; Integer) { }
    }

    keys { key(PK; "Doc No.", "Line No.") { Clustered = true; } }

    trigger OnInsert()
    var
        Log: Codeunit "PXF Log";
    begin
        Log.C('ti ' + Format(Q));
    end;
}

table 99923 "PXF Line M"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Ref; Code[20]) { }
        field(4; Q; Integer) { }
    }

    keys { key(PK; "Doc No.", "Line No.") { Clustered = true; } }

    trigger OnModify()
    var
        Log: Codeunit "PXF Log";
    begin
        Log.C('tm ' + Format(Q) + ',' + Format(xRec.Q));
    end;
}

table 99924 "PXF Line A"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Ref; Code[20]) { }
        field(4; Q; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "PXF Log";
            begin
                Log.C('tv ' + Format(Q) + ',' + Format(xRec.Q) + ',' + Format(xRec."Line No.", 0, 9));
            end;
        }
    }

    keys { key(PK; "Doc No.", "Line No.") { Clustered = true; } }

    trigger OnInsert()
    var
        Log: Codeunit "PXF Log";
    begin
        Log.C('ti ' + Format(Q));
    end;

    trigger OnModify()
    var
        Log: Codeunit "PXF Log";
    begin
        Log.C('tm ' + Format(Q) + ',' + Format(xRec.Q));
    end;
}

page 99920 "PXF Lines"
{
    PageType = ListPart;
    SourceTable = "PXF Line";
    SourceTableView = where(Ref = filter(<> 'ZZZ'));
    AutoSplitKey = true;
    DelayedInsert = true;
    MultipleNewLines = true;
    LinksAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Ref; Rec.Ref) { ApplicationArea = All; }
                field(Q; Rec.Q)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.X('base', Rec.Q, xRec.Q, xRec."Line No.", Rec."Line No.");
                        case Log.Mode() of
                            2:
                                CurrPage.SaveRecord();
                            3:
                                CurrPage.Update(true);
                            4:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(false);
                                end;
                        end;
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "PXF Log";

    trigger OnInit()
    begin
    end;

    trigger OnOpenPage()
    begin
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.C('find ' + Which);
        Rec.AddLoadFields(Ref);
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
    end;

    trigger OnAfterGetCurrRecord()
    begin
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.C('mod ' + Format(Rec.Q) + ',' + Format(xRec.Q));
    end;

    trigger OnDeleteRecord(): Boolean
    begin
    end;

    procedure ShowTotals()
    begin
        Log.X('totals', Rec.Q, xRec.Q, xRec."Line No.", Rec."Line No.");
    end;
}

pageextension 99920 "PXF Lines Ext" extends "PXF Lines"
{
    layout
    {
        modify(Q)
        {
            trigger OnAfterValidate()
            begin
                ShowTotals();
            end;
        }
    }
}

page 99921 "PXF Lines V"
{
    PageType = ListPart;
    SourceTable = "PXF Line V";
    SourceTableView = where(Ref = filter(<> 'ZZZ'));
    AutoSplitKey = true;
    DelayedInsert = true;
    MultipleNewLines = true;
    LinksAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Ref; Rec.Ref) { ApplicationArea = All; }
                field(Q; Rec.Q)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.X('base', Rec.Q, xRec.Q, xRec."Line No.", Rec."Line No.");
                        case Log.Mode() of
                            2:
                                CurrPage.SaveRecord();
                            3:
                                CurrPage.Update(true);
                            4:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(false);
                                end;
                        end;
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "PXF Log";

    trigger OnInit()
    begin
    end;

    trigger OnOpenPage()
    begin
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.C('find ' + Which);
        Rec.AddLoadFields(Ref);
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
    end;

    trigger OnAfterGetCurrRecord()
    begin
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.C('mod ' + Format(Rec.Q) + ',' + Format(xRec.Q));
    end;

    trigger OnDeleteRecord(): Boolean
    begin
    end;

    procedure ShowTotals()
    begin
        Log.X('totals', Rec.Q, xRec.Q, xRec."Line No.", Rec."Line No.");
    end;
}

pageextension 99921 "PXF Lines V Ext" extends "PXF Lines V"
{
    layout
    {
        modify(Q)
        {
            trigger OnAfterValidate()
            begin
                ShowTotals();
            end;
        }
    }
}

page 99926 "PXF Lines I"
{
    PageType = ListPart;
    SourceTable = "PXF Line I";
    SourceTableView = where(Ref = filter(<> 'ZZZ'));
    AutoSplitKey = true;
    DelayedInsert = true;
    MultipleNewLines = true;
    LinksAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Ref; Rec.Ref) { ApplicationArea = All; }
                field(Q; Rec.Q)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.X('base', Rec.Q, xRec.Q, xRec."Line No.", Rec."Line No.");
                        case Log.Mode() of
                            2:
                                CurrPage.SaveRecord();
                            3:
                                CurrPage.Update(true);
                            4:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(false);
                                end;
                        end;
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "PXF Log";

    trigger OnInit()
    begin
    end;

    trigger OnOpenPage()
    begin
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.C('find ' + Which);
        Rec.AddLoadFields(Ref);
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
    end;

    trigger OnAfterGetCurrRecord()
    begin
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.C('mod ' + Format(Rec.Q) + ',' + Format(xRec.Q));
    end;

    trigger OnDeleteRecord(): Boolean
    begin
    end;

    procedure ShowTotals()
    begin
        Log.X('totals', Rec.Q, xRec.Q, xRec."Line No.", Rec."Line No.");
    end;
}

pageextension 99922 "PXF Lines I Ext" extends "PXF Lines I"
{
    layout
    {
        modify(Q)
        {
            trigger OnAfterValidate()
            begin
                ShowTotals();
            end;
        }
    }
}

page 99927 "PXF Lines M"
{
    PageType = ListPart;
    SourceTable = "PXF Line M";
    SourceTableView = where(Ref = filter(<> 'ZZZ'));
    AutoSplitKey = true;
    DelayedInsert = true;
    MultipleNewLines = true;
    LinksAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Ref; Rec.Ref) { ApplicationArea = All; }
                field(Q; Rec.Q)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.X('base', Rec.Q, xRec.Q, xRec."Line No.", Rec."Line No.");
                        case Log.Mode() of
                            2:
                                CurrPage.SaveRecord();
                            3:
                                CurrPage.Update(true);
                            4:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(false);
                                end;
                        end;
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "PXF Log";

    trigger OnInit()
    begin
    end;

    trigger OnOpenPage()
    begin
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.C('find ' + Which);
        Rec.AddLoadFields(Ref);
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
    end;

    trigger OnAfterGetCurrRecord()
    begin
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.C('mod ' + Format(Rec.Q) + ',' + Format(xRec.Q));
    end;

    trigger OnDeleteRecord(): Boolean
    begin
    end;

    procedure ShowTotals()
    begin
        Log.X('totals', Rec.Q, xRec.Q, xRec."Line No.", Rec."Line No.");
    end;
}

pageextension 99923 "PXF Lines M Ext" extends "PXF Lines M"
{
    layout
    {
        modify(Q)
        {
            trigger OnAfterValidate()
            begin
                ShowTotals();
            end;
        }
    }
}

page 99924 "PXF Lines A"
{
    PageType = ListPart;
    SourceTable = "PXF Line A";
    SourceTableView = where(Ref = filter(<> 'ZZZ'));
    AutoSplitKey = true;
    DelayedInsert = true;
    MultipleNewLines = true;
    LinksAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Ref; Rec.Ref) { ApplicationArea = All; }
                field(Q; Rec.Q)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.X('base', Rec.Q, xRec.Q, xRec."Line No.", Rec."Line No.");
                        case Log.Mode() of
                            2:
                                CurrPage.SaveRecord();
                            3:
                                CurrPage.Update(true);
                            4:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(false);
                                end;
                        end;
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "PXF Log";

    trigger OnInit()
    begin
    end;

    trigger OnOpenPage()
    begin
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.C('find ' + Which);
        Rec.AddLoadFields(Ref);
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
    end;

    trigger OnAfterGetCurrRecord()
    begin
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.C('mod ' + Format(Rec.Q) + ',' + Format(xRec.Q));
    end;

    trigger OnDeleteRecord(): Boolean
    begin
    end;

    procedure ShowTotals()
    begin
        Log.X('totals', Rec.Q, xRec.Q, xRec."Line No.", Rec."Line No.");
    end;
}

pageextension 99926 "PXF Lines A Ext" extends "PXF Lines A"
{
    layout
    {
        modify(Q)
        {
            trigger OnAfterValidate()
            begin
                ShowTotals();
            end;
        }
    }
}

page 99925 "PXF Next Lines"
{
    PageType = ListPart;
    SourceTable = "PXF Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    MultipleNewLines = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Ref; Rec.Ref) { ApplicationArea = All; }
                field(Q; Rec.Q)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.X('base', Rec.Q, xRec.Q, xRec."Line No.", Rec."Line No.");
                        CurrPage.Update(true);
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "PXF Log";

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.C('find ' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        Log.C('next ' + Format(Steps));
        exit(Rec.Next(Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.C('agr ' + Format(Rec."Line No.", 0, 9));
    end;

    procedure ShowTotals()
    begin
        Log.X('totals', Rec.Q, xRec.Q, xRec."Line No.", Rec."Line No.");
    end;
}

pageextension 99927 "PXF Next Lines Ext" extends "PXF Next Lines"
{
    layout
    {
        modify(Q)
        {
            trigger OnAfterValidate()
            begin
                ShowTotals();
            end;
        }
    }
}

// One difference of the order page each.
page 99930 "PXF Doc Refresh"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    RefreshOnActivate = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PXF Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
}

page 99931 "PXF Doc UpdProp"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PXF Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); UpdatePropagation = Both; }
        }
    }
}

page 99932 "PXF Doc Init"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PXF Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }

    trigger OnInit()
    begin
    end;
}

// No walk deletes a record: these tests show only that declaring OnDeleteRecord changes nothing, not what its SaveRecord() does.
page 99933 "PXF Doc Delete"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PXF Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }

    trigger OnDeleteRecord(): Boolean
    begin
        CurrPage.SaveRecord();
        exit(true);
    end;
}

page 99934 "PXF Doc Editable"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PXF Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                Editable = LinesEditable;
                Enabled = LinesEditable;
            }
        }
    }

    var
        LinesEditable: Boolean;

    trigger OnAfterGetCurrRecord()
    begin
        LinesEditable := true;
    end;
}

// Everything of the order page together.
page 99935 "PXF Doc All"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    SourceTableView = where(Name = filter(<> 'ZZZ'));
    RefreshOnActivate = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PXF Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                Editable = LinesEditable;
                Enabled = LinesEditable;
                UpdatePropagation = Both;
            }
        }
    }

    var
        LinesEditable: Boolean;

    trigger OnAfterGetCurrRecord()
    begin
        LinesEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        CurrPage.SaveRecord();
        exit(true);
    end;

    trigger OnInit()
    begin
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        xRec.Init();
    end;

    trigger OnOpenPage()
    begin
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(true);
    end;
}

page 99936 "PXF Doc V"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    RefreshOnActivate = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PXF Lines V") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); UpdatePropagation = Both; }
        }
    }
}

page 99937 "PXF Doc I"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    RefreshOnActivate = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PXF Lines I") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); UpdatePropagation = Both; }
        }
    }
}

page 99938 "PXF Doc M"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    RefreshOnActivate = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PXF Lines M") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); UpdatePropagation = Both; }
        }
    }
}

// Everything of the order page together, on the table with all three triggers.
page 99939 "PXF Doc A"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    SourceTableView = where(Name = filter(<> 'ZZZ'));
    RefreshOnActivate = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PXF Lines A")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                Editable = LinesEditable;
                Enabled = LinesEditable;
                UpdatePropagation = Both;
            }
        }
    }

    var
        LinesEditable: Boolean;

    trigger OnAfterGetCurrRecord()
    begin
        LinesEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        CurrPage.SaveRecord();
        exit(true);
    end;

    trigger OnInit()
    begin
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        xRec.Init();
    end;

    trigger OnOpenPage()
    begin
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(true);
    end;
}

page 99940 "PXF Doc Next"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PXF Next Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
}

// Each test walks the four ends of the control's OnValidate (1 nothing, 2 SaveRecord, 3 Update(true), 4 SaveRecord and Update(false)):
// on a new document a new line (quantity 5, then 6) and a second line; on the stored document H1 the first line (7, then 8), the next
// stored line (9) and a new line below (5).
codeunit 99921 "PXF Order Shape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "PXF Log";

    // Seed clears the tables a walk reads.
    local procedure Initialize()
    begin
        Log.TakeX();
        Log.TakeC();
    end;

    local procedure Seed(TableNo: Integer; LineCount: Integer)
    var
        Head: Record "LT Y41 GK Row";
        Line: RecordRef;
        i: Integer;
    begin
        Head.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Line.Open(TableNo);
        Line.DeleteAll();
        for i := 1 to LineCount do begin
            Line.Init();
            Line.Field(1).Value := 'H1';
            Line.Field(2).Value := i * 10000;
            Line.Field(4).Value := i;
            Line.Insert();
        end;
    end;

    local procedure Stored(TableNo: Integer): Text
    var
        Line: RecordRef;
        Result: Text;
    begin
        Line.Open(TableNo);
        if Line.FindSet() then
            repeat
                Result += Format(Line.Field(1).Value) + '/' + Format(Line.Field(2).Value, 0, 9) + ' ' + Format(Line.Field(3).Value) + ' ' + Format(Line.Field(4).Value) + '; ';
            until Line.Next() = 0;
        exit(Result);
    end;

    local procedure Start(TableNo: Integer; Mode: Integer)
    begin
        Initialize();
        Seed(TableNo, 2);
        Log.SetMode(Mode);
    end;

    local procedure Check(TableNo: Integer; Mode: Integer)
    begin
        // The xRec entries are the same for every host and table; they depend only on whether the control's OnValidate saves.
        if Mode = 1 then
            Assert.AreEqual(
                '[new] base 5,0,0,0; totals 5,0,0,0; base 6,5,0,0; totals 6,5,0,0; [second] base 5,0,0,0; totals 5,0,0,0; [stored] base 7,1,10000,10000; totals 7,1,10000,10000; base 8,7,10000,10000; totals 8,7,10000,10000; [next] base 9,2,20000,20000; totals 9,2,20000,20000; [below] base 5,0,0,0; totals 5,0,0,0; ',
                Log.TakeX(), 'Rec and xRec')
        else
            Assert.AreEqual(
                '[new] base 5,0,0,0; totals 5,0,0,10000; base 6,5,10000,10000; totals 6,5,10000,10000; [second] base 5,0,0,0; totals 5,0,0,20000; [stored] base 7,1,10000,10000; totals 7,1,10000,10000; base 8,7,10000,10000; totals 8,7,10000,10000; [next] base 9,2,20000,20000; totals 9,2,20000,20000; [below] base 5,0,0,0; totals 5,0,0,30000; ',
                Log.TakeX(), 'Rec and xRec');
        Assert.AreEqual(ExpectedCalls(TableNo, Mode), Log.TakeC(), 'trigger calls');
        Assert.AreEqual('H1/10000  8; H1/20000  9; H1/30000  5; N1/10000 R1 6; N1/20000 R2 5; ', Stored(TableNo), 'stored lines');
    end;

    // Modes 3 and 4 make the same calls.
    local procedure ExpectedCalls(TableNo: Integer; Mode: Integer): Text
    begin
        case TableNo of
            Database::"PXF Line":
                case Mode of
                    1:
                        exit('find =><; find =><; [new] find =><; [second] find =><; find =; [stored] [next] mod 8,1; find =; [below] mod 9,2; ');
                    2:
                        exit('find =><; find =><; [new] find =><; mod 6,5; [second] find =><; find =; [stored] mod 7,1; mod 8,7; [next] find =; mod 9,2; [below] ');
                    else
                        exit('find =><; find =><; [new] find =><; find =>; find =; mod 6,5; find =>; find =; [second] find =>; find =; find =><; find =; [stored] mod 7,1; find =>; find =; mod 8,7; find =>; find =; [next] find =; mod 9,2; find =>; find =; [below] find =>; find =; ');
                end;
            Database::"PXF Line V":
                case Mode of
                    1:
                        exit('find =><; find =><; [new] find =><; tv 5,0,0; tv 6,5,0; [second] tv 5,0,0; find =><; find =; [stored] tv 7,1,10000; tv 8,7,10000; [next] mod 8,1; find =; tv 9,2,20000; [below] mod 9,2; tv 5,0,0; ');
                    2:
                        exit('find =><; find =><; [new] find =><; tv 5,0,0; tv 6,5,10000; mod 6,5; [second] tv 5,0,0; find =><; find =; [stored] tv 7,1,10000; mod 7,1; tv 8,7,10000; mod 8,7; [next] find =; tv 9,2,20000; mod 9,2; [below] tv 5,0,0; ');
                    else
                        exit('find =><; find =><; [new] find =><; tv 5,0,0; find =>; find =; tv 6,5,10000; mod 6,5; find =>; find =; [second] tv 5,0,0; find =>; find =; find =><; find =; [stored] tv 7,1,10000; mod 7,1; find =>; find =; tv 8,7,10000; mod 8,7; find =>; find =; [next] find =; tv 9,2,20000; mod 9,2; find =>; find =; [below] tv 5,0,0; find =>; find =; ');
                end;
            Database::"PXF Line I":
                case Mode of
                    1:
                        exit('find =><; find =><; [new] find =><; [second] ti 6; ti 5; find =><; find =; [stored] [next] mod 8,1; find =; [below] mod 9,2; ti 5; ');
                    2:
                        exit('find =><; find =><; [new] find =><; ti 5; mod 6,5; [second] ti 5; find =><; find =; [stored] mod 7,1; mod 8,7; [next] find =; mod 9,2; [below] ti 5; ');
                    else
                        exit('find =><; find =><; [new] find =><; ti 5; find =>; find =; mod 6,5; find =>; find =; [second] ti 5; find =>; find =; find =><; find =; [stored] mod 7,1; find =>; find =; mod 8,7; find =>; find =; [next] find =; mod 9,2; find =>; find =; [below] ti 5; find =>; find =; ');
                end;
            Database::"PXF Line M":
                case Mode of
                    1:
                        exit('find =><; find =><; [new] find =><; [second] find =><; find =; [stored] [next] mod 8,1; tm 8,1; find =; [below] mod 9,2; tm 9,2; ');
                    2:
                        exit('find =><; find =><; [new] find =><; mod 6,5; tm 6,5; [second] find =><; find =; [stored] mod 7,1; tm 7,1; mod 8,7; tm 8,7; [next] find =; mod 9,2; tm 9,2; [below] ');
                    else
                        exit('find =><; find =><; [new] find =><; find =>; find =; mod 6,5; tm 6,5; find =>; find =; [second] find =>; find =; find =><; find =; [stored] mod 7,1; tm 7,1; find =>; find =; mod 8,7; tm 8,7; find =>; find =; [next] find =; mod 9,2; tm 9,2; find =>; find =; [below] find =>; find =; ');
                end;
            Database::"PXF Line A":
                case Mode of
                    1:
                        exit('find =><; find =><; [new] find =><; tv 5,0,0; tv 6,5,0; [second] ti 6; tv 5,0,0; ti 5; find =><; find =; [stored] tv 7,1,10000; tv 8,7,10000; [next] mod 8,1; tm 8,1; find =; tv 9,2,20000; [below] mod 9,2; tm 9,2; tv 5,0,0; ti 5; ');
                    2:
                        exit('find =><; find =><; [new] find =><; tv 5,0,0; ti 5; tv 6,5,10000; mod 6,5; tm 6,5; [second] tv 5,0,0; ti 5; find =><; find =; [stored] tv 7,1,10000; mod 7,1; tm 7,1; tv 8,7,10000; mod 8,7; tm 8,7; [next] find =; tv 9,2,20000; mod 9,2; tm 9,2; [below] tv 5,0,0; ti 5; ');
                    else
                        exit('find =><; find =><; [new] find =><; tv 5,0,0; ti 5; find =>; find =; tv 6,5,10000; mod 6,5; tm 6,5; find =>; find =; [second] tv 5,0,0; ti 5; find =>; find =; find =><; find =; [stored] tv 7,1,10000; mod 7,1; tm 7,1; find =>; find =; tv 8,7,10000; mod 8,7; tm 8,7; find =>; find =; [next] find =; tv 9,2,20000; mod 9,2; tm 9,2; find =>; find =; [below] tv 5,0,0; ti 5; find =>; find =; ');
                end;
        end;
    end;

    [Test]
    procedure Host_RefreshOnActivate_Nothing_LineNoStaysZero()
    // CLAIM: a host with RefreshOnActivate, after OnValidate that does not save: OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Host_RefreshOnActivate(1);
    end;

    [Test]
    procedure Host_RefreshOnActivate_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: a host with RefreshOnActivate, after CurrPage.SaveRecord(): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_RefreshOnActivate(2);
    end;

    [Test]
    procedure Host_RefreshOnActivate_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: a host with RefreshOnActivate, after CurrPage.Update(true): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_RefreshOnActivate(3);
    end;

    [Test]
    procedure Host_RefreshOnActivate_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: a host with RefreshOnActivate, after CurrPage.SaveRecord() and Update(false): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_RefreshOnActivate(4);
    end;

    local procedure Host_RefreshOnActivate(Mode: Integer)
    var
        Doc: TestPage "PXF Doc Refresh";
    begin
        Start(Database::"PXF Line", Mode);
        Doc.OpenNew();
        Doc."No.".SetValue('N1');
        Log.Phase('new');
        Doc.Lines.Ref.SetValue('R1');
        Doc.Lines.Q.SetValue(5);
        Doc.Lines.Q.SetValue(6);
        Log.Phase('second');
        Doc.Lines.New();
        Doc.Lines.Ref.SetValue('R2');
        Doc.Lines.Q.SetValue(5);
        Doc.Close();
        Doc.OpenEdit();
        Doc.GoToKey('H1');
        Doc.Lines.First();
        Log.Phase('stored');
        Doc.Lines.Q.SetValue(7);
        Doc.Lines.Q.SetValue(8);
        Log.Phase('next');
        Doc.Lines.Next();
        Doc.Lines.Q.SetValue(9);
        Log.Phase('below');
        Doc.Lines.New();
        Doc.Lines.Q.SetValue(5);
        Doc.Close();
        Check(Database::"PXF Line", Mode);
    end;

    [Test]
    procedure Host_UpdatePropagationBoth_Nothing_LineNoStaysZero()
    // CLAIM: a part with UpdatePropagation = Both, after OnValidate that does not save: OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Host_UpdatePropagationBoth(1);
    end;

    [Test]
    procedure Host_UpdatePropagationBoth_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: a part with UpdatePropagation = Both, after CurrPage.SaveRecord(): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_UpdatePropagationBoth(2);
    end;

    [Test]
    procedure Host_UpdatePropagationBoth_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: a part with UpdatePropagation = Both, after CurrPage.Update(true): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_UpdatePropagationBoth(3);
    end;

    [Test]
    procedure Host_UpdatePropagationBoth_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: a part with UpdatePropagation = Both, after CurrPage.SaveRecord() and Update(false): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_UpdatePropagationBoth(4);
    end;

    local procedure Host_UpdatePropagationBoth(Mode: Integer)
    var
        Doc: TestPage "PXF Doc UpdProp";
    begin
        Start(Database::"PXF Line", Mode);
        Doc.OpenNew();
        Doc."No.".SetValue('N1');
        Log.Phase('new');
        Doc.Lines.Ref.SetValue('R1');
        Doc.Lines.Q.SetValue(5);
        Doc.Lines.Q.SetValue(6);
        Log.Phase('second');
        Doc.Lines.New();
        Doc.Lines.Ref.SetValue('R2');
        Doc.Lines.Q.SetValue(5);
        Doc.Close();
        Doc.OpenEdit();
        Doc.GoToKey('H1');
        Doc.Lines.First();
        Log.Phase('stored');
        Doc.Lines.Q.SetValue(7);
        Doc.Lines.Q.SetValue(8);
        Log.Phase('next');
        Doc.Lines.Next();
        Doc.Lines.Q.SetValue(9);
        Log.Phase('below');
        Doc.Lines.New();
        Doc.Lines.Q.SetValue(5);
        Doc.Close();
        Check(Database::"PXF Line", Mode);
    end;

    [Test]
    procedure Host_OnInit_Nothing_LineNoStaysZero()
    // CLAIM: a host with OnInit, after OnValidate that does not save: OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Host_OnInit(1);
    end;

    [Test]
    procedure Host_OnInit_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: a host with OnInit, after CurrPage.SaveRecord(): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_OnInit(2);
    end;

    [Test]
    procedure Host_OnInit_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: a host with OnInit, after CurrPage.Update(true): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_OnInit(3);
    end;

    [Test]
    procedure Host_OnInit_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: a host with OnInit, after CurrPage.SaveRecord() and Update(false): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_OnInit(4);
    end;

    local procedure Host_OnInit(Mode: Integer)
    var
        Doc: TestPage "PXF Doc Init";
    begin
        Start(Database::"PXF Line", Mode);
        Doc.OpenNew();
        Doc."No.".SetValue('N1');
        Log.Phase('new');
        Doc.Lines.Ref.SetValue('R1');
        Doc.Lines.Q.SetValue(5);
        Doc.Lines.Q.SetValue(6);
        Log.Phase('second');
        Doc.Lines.New();
        Doc.Lines.Ref.SetValue('R2');
        Doc.Lines.Q.SetValue(5);
        Doc.Close();
        Doc.OpenEdit();
        Doc.GoToKey('H1');
        Doc.Lines.First();
        Log.Phase('stored');
        Doc.Lines.Q.SetValue(7);
        Doc.Lines.Q.SetValue(8);
        Log.Phase('next');
        Doc.Lines.Next();
        Doc.Lines.Q.SetValue(9);
        Log.Phase('below');
        Doc.Lines.New();
        Doc.Lines.Q.SetValue(5);
        Doc.Close();
        Check(Database::"PXF Line", Mode);
    end;

    [Test]
    procedure Host_OnDeleteRecord_Nothing_LineNoStaysZero()
    // CLAIM: a host that declares OnDeleteRecord (no line is deleted here, so the trigger does not run), after OnValidate that does not save: OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Host_OnDeleteRecord(1);
    end;

    [Test]
    procedure Host_OnDeleteRecord_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: a host that declares OnDeleteRecord (no line is deleted here, so the trigger does not run), after CurrPage.SaveRecord(): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_OnDeleteRecord(2);
    end;

    [Test]
    procedure Host_OnDeleteRecord_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: a host that declares OnDeleteRecord (no line is deleted here, so the trigger does not run), after CurrPage.Update(true): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_OnDeleteRecord(3);
    end;

    [Test]
    procedure Host_OnDeleteRecord_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: a host that declares OnDeleteRecord (no line is deleted here, so the trigger does not run), after CurrPage.SaveRecord() and Update(false): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_OnDeleteRecord(4);
    end;

    local procedure Host_OnDeleteRecord(Mode: Integer)
    var
        Doc: TestPage "PXF Doc Delete";
    begin
        Start(Database::"PXF Line", Mode);
        Doc.OpenNew();
        Doc."No.".SetValue('N1');
        Log.Phase('new');
        Doc.Lines.Ref.SetValue('R1');
        Doc.Lines.Q.SetValue(5);
        Doc.Lines.Q.SetValue(6);
        Log.Phase('second');
        Doc.Lines.New();
        Doc.Lines.Ref.SetValue('R2');
        Doc.Lines.Q.SetValue(5);
        Doc.Close();
        Doc.OpenEdit();
        Doc.GoToKey('H1');
        Doc.Lines.First();
        Log.Phase('stored');
        Doc.Lines.Q.SetValue(7);
        Doc.Lines.Q.SetValue(8);
        Log.Phase('next');
        Doc.Lines.Next();
        Doc.Lines.Q.SetValue(9);
        Log.Phase('below');
        Doc.Lines.New();
        Doc.Lines.Q.SetValue(5);
        Doc.Close();
        Check(Database::"PXF Line", Mode);
    end;

    [Test]
    procedure Host_PartEditableVariable_Nothing_LineNoStaysZero()
    // CLAIM: a part whose Editable and Enabled are a variable, after OnValidate that does not save: OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Host_PartEditableVariable(1);
    end;

    [Test]
    procedure Host_PartEditableVariable_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: a part whose Editable and Enabled are a variable, after CurrPage.SaveRecord(): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_PartEditableVariable(2);
    end;

    [Test]
    procedure Host_PartEditableVariable_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: a part whose Editable and Enabled are a variable, after CurrPage.Update(true): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_PartEditableVariable(3);
    end;

    [Test]
    procedure Host_PartEditableVariable_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: a part whose Editable and Enabled are a variable, after CurrPage.SaveRecord() and Update(false): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_PartEditableVariable(4);
    end;

    local procedure Host_PartEditableVariable(Mode: Integer)
    var
        Doc: TestPage "PXF Doc Editable";
    begin
        Start(Database::"PXF Line", Mode);
        Doc.OpenNew();
        Doc."No.".SetValue('N1');
        Log.Phase('new');
        Doc.Lines.Ref.SetValue('R1');
        Doc.Lines.Q.SetValue(5);
        Doc.Lines.Q.SetValue(6);
        Log.Phase('second');
        Doc.Lines.New();
        Doc.Lines.Ref.SetValue('R2');
        Doc.Lines.Q.SetValue(5);
        Doc.Close();
        Doc.OpenEdit();
        Doc.GoToKey('H1');
        Doc.Lines.First();
        Log.Phase('stored');
        Doc.Lines.Q.SetValue(7);
        Doc.Lines.Q.SetValue(8);
        Log.Phase('next');
        Doc.Lines.Next();
        Doc.Lines.Q.SetValue(9);
        Log.Phase('below');
        Doc.Lines.New();
        Doc.Lines.Q.SetValue(5);
        Doc.Close();
        Check(Database::"PXF Line", Mode);
    end;

    [Test]
    procedure Host_AllOfTheOrderPage_Nothing_LineNoStaysZero()
    // CLAIM: a host with all properties and triggers of the order page, after OnValidate that does not save: OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Host_AllOfTheOrderPage(1);
    end;

    [Test]
    procedure Host_AllOfTheOrderPage_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: a host with all properties and triggers of the order page, after CurrPage.SaveRecord(): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_AllOfTheOrderPage(2);
    end;

    [Test]
    procedure Host_AllOfTheOrderPage_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: a host with all properties and triggers of the order page, after CurrPage.Update(true): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_AllOfTheOrderPage(3);
    end;

    [Test]
    procedure Host_AllOfTheOrderPage_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: a host with all properties and triggers of the order page, after CurrPage.SaveRecord() and Update(false): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_AllOfTheOrderPage(4);
    end;

    local procedure Host_AllOfTheOrderPage(Mode: Integer)
    var
        Doc: TestPage "PXF Doc All";
    begin
        Start(Database::"PXF Line", Mode);
        Doc.OpenNew();
        Doc."No.".SetValue('N1');
        Log.Phase('new');
        Doc.Lines.Ref.SetValue('R1');
        Doc.Lines.Q.SetValue(5);
        Doc.Lines.Q.SetValue(6);
        Log.Phase('second');
        Doc.Lines.New();
        Doc.Lines.Ref.SetValue('R2');
        Doc.Lines.Q.SetValue(5);
        Doc.Close();
        Doc.OpenEdit();
        Doc.GoToKey('H1');
        Doc.Lines.First();
        Log.Phase('stored');
        Doc.Lines.Q.SetValue(7);
        Doc.Lines.Q.SetValue(8);
        Log.Phase('next');
        Doc.Lines.Next();
        Doc.Lines.Q.SetValue(9);
        Log.Phase('below');
        Doc.Lines.New();
        Doc.Lines.Q.SetValue(5);
        Doc.Close();
        Check(Database::"PXF Line", Mode);
    end;

    [Test]
    procedure Table_OnValidate_Nothing_LineNoStaysZero()
    // CLAIM: a table with OnValidate, after OnValidate that does not save: OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Table_OnValidate(1);
    end;

    [Test]
    procedure Table_OnValidate_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: a table with OnValidate, after CurrPage.SaveRecord(): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Table_OnValidate(2);
    end;

    [Test]
    procedure Table_OnValidate_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: a table with OnValidate, after CurrPage.Update(true): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Table_OnValidate(3);
    end;

    [Test]
    procedure Table_OnValidate_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: a table with OnValidate, after CurrPage.SaveRecord() and Update(false): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Table_OnValidate(4);
    end;

    local procedure Table_OnValidate(Mode: Integer)
    var
        Doc: TestPage "PXF Doc V";
    begin
        Start(Database::"PXF Line V", Mode);
        Doc.OpenNew();
        Doc."No.".SetValue('N1');
        Log.Phase('new');
        Doc.Lines.Ref.SetValue('R1');
        Doc.Lines.Q.SetValue(5);
        Doc.Lines.Q.SetValue(6);
        Log.Phase('second');
        Doc.Lines.New();
        Doc.Lines.Ref.SetValue('R2');
        Doc.Lines.Q.SetValue(5);
        Doc.Close();
        Doc.OpenEdit();
        Doc.GoToKey('H1');
        Doc.Lines.First();
        Log.Phase('stored');
        Doc.Lines.Q.SetValue(7);
        Doc.Lines.Q.SetValue(8);
        Log.Phase('next');
        Doc.Lines.Next();
        Doc.Lines.Q.SetValue(9);
        Log.Phase('below');
        Doc.Lines.New();
        Doc.Lines.Q.SetValue(5);
        Doc.Close();
        Check(Database::"PXF Line V", Mode);
    end;

    [Test]
    procedure Table_OnInsert_Nothing_LineNoStaysZero()
    // CLAIM: a table with OnInsert, after OnValidate that does not save: OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Table_OnInsert(1);
    end;

    [Test]
    procedure Table_OnInsert_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: a table with OnInsert, after CurrPage.SaveRecord(): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Table_OnInsert(2);
    end;

    [Test]
    procedure Table_OnInsert_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: a table with OnInsert, after CurrPage.Update(true): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Table_OnInsert(3);
    end;

    [Test]
    procedure Table_OnInsert_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: a table with OnInsert, after CurrPage.SaveRecord() and Update(false): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Table_OnInsert(4);
    end;

    local procedure Table_OnInsert(Mode: Integer)
    var
        Doc: TestPage "PXF Doc I";
    begin
        Start(Database::"PXF Line I", Mode);
        Doc.OpenNew();
        Doc."No.".SetValue('N1');
        Log.Phase('new');
        Doc.Lines.Ref.SetValue('R1');
        Doc.Lines.Q.SetValue(5);
        Doc.Lines.Q.SetValue(6);
        Log.Phase('second');
        Doc.Lines.New();
        Doc.Lines.Ref.SetValue('R2');
        Doc.Lines.Q.SetValue(5);
        Doc.Close();
        Doc.OpenEdit();
        Doc.GoToKey('H1');
        Doc.Lines.First();
        Log.Phase('stored');
        Doc.Lines.Q.SetValue(7);
        Doc.Lines.Q.SetValue(8);
        Log.Phase('next');
        Doc.Lines.Next();
        Doc.Lines.Q.SetValue(9);
        Log.Phase('below');
        Doc.Lines.New();
        Doc.Lines.Q.SetValue(5);
        Doc.Close();
        Check(Database::"PXF Line I", Mode);
    end;

    [Test]
    procedure Table_OnModify_Nothing_LineNoStaysZero()
    // CLAIM: a table with OnModify, after OnValidate that does not save: OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Table_OnModify(1);
    end;

    [Test]
    procedure Table_OnModify_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: a table with OnModify, after CurrPage.SaveRecord(): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Table_OnModify(2);
    end;

    [Test]
    procedure Table_OnModify_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: a table with OnModify, after CurrPage.Update(true): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Table_OnModify(3);
    end;

    [Test]
    procedure Table_OnModify_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: a table with OnModify, after CurrPage.SaveRecord() and Update(false): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Table_OnModify(4);
    end;

    local procedure Table_OnModify(Mode: Integer)
    var
        Doc: TestPage "PXF Doc M";
    begin
        Start(Database::"PXF Line M", Mode);
        Doc.OpenNew();
        Doc."No.".SetValue('N1');
        Log.Phase('new');
        Doc.Lines.Ref.SetValue('R1');
        Doc.Lines.Q.SetValue(5);
        Doc.Lines.Q.SetValue(6);
        Log.Phase('second');
        Doc.Lines.New();
        Doc.Lines.Ref.SetValue('R2');
        Doc.Lines.Q.SetValue(5);
        Doc.Close();
        Doc.OpenEdit();
        Doc.GoToKey('H1');
        Doc.Lines.First();
        Log.Phase('stored');
        Doc.Lines.Q.SetValue(7);
        Doc.Lines.Q.SetValue(8);
        Log.Phase('next');
        Doc.Lines.Next();
        Doc.Lines.Q.SetValue(9);
        Log.Phase('below');
        Doc.Lines.New();
        Doc.Lines.Q.SetValue(5);
        Doc.Close();
        Check(Database::"PXF Line M", Mode);
    end;

    [Test]
    procedure Table_AllThree_AllOfTheOrderPage_Nothing_LineNoStaysZero()
    // CLAIM: a table with all three triggers under a host with everything of the order page, after OnValidate that does not save: OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Table_AllThree_AllOfTheOrderPage(1);
    end;

    [Test]
    procedure Table_AllThree_AllOfTheOrderPage_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: a table with all three triggers under a host with everything of the order page, after CurrPage.SaveRecord(): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Table_AllThree_AllOfTheOrderPage(2);
    end;

    [Test]
    procedure Table_AllThree_AllOfTheOrderPage_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: a table with all three triggers under a host with everything of the order page, after CurrPage.Update(true): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Table_AllThree_AllOfTheOrderPage(3);
    end;

    [Test]
    procedure Table_AllThree_AllOfTheOrderPage_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: a table with all three triggers under a host with everything of the order page, after CurrPage.SaveRecord() and Update(false): OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Table_AllThree_AllOfTheOrderPage(4);
    end;

    local procedure Table_AllThree_AllOfTheOrderPage(Mode: Integer)
    var
        Doc: TestPage "PXF Doc A";
    begin
        Start(Database::"PXF Line A", Mode);
        Doc.OpenNew();
        Doc."No.".SetValue('N1');
        Log.Phase('new');
        Doc.Lines.Ref.SetValue('R1');
        Doc.Lines.Q.SetValue(5);
        Doc.Lines.Q.SetValue(6);
        Log.Phase('second');
        Doc.Lines.New();
        Doc.Lines.Ref.SetValue('R2');
        Doc.Lines.Q.SetValue(5);
        Doc.Close();
        Doc.OpenEdit();
        Doc.GoToKey('H1');
        Doc.Lines.First();
        Log.Phase('stored');
        Doc.Lines.Q.SetValue(7);
        Doc.Lines.Q.SetValue(8);
        Log.Phase('next');
        Doc.Lines.Next();
        Doc.Lines.Q.SetValue(9);
        Log.Phase('below');
        Doc.Lines.New();
        Doc.Lines.Q.SetValue(5);
        Doc.Close();
        Check(Database::"PXF Line A", Mode);
    end;

    // OnFindRecord's Which and the OnNextRecord calls of the refresh that CurrPage.Update(true) makes: one line, two lines (first
    // and second changed), a new line below two and the first line of an empty part. Row 0 is a new line.
    local procedure UpdateOnStored(LineCount: Integer; Row: Integer; ExpectedX: Text; ExpectedCalls: Text; ExpectedLines: Text)
    var
        Doc: TestPage "PXF Doc Next";
    begin
        Initialize();
        Seed(Database::"PXF Line", LineCount);
        Doc.OpenEdit();
        Doc.GoToKey('H1');
        // An empty part stands on its blank new line already.
        if LineCount > 0 then begin
            Doc.Lines.First();
            if Row = 2 then
                Doc.Lines.Next();
            if Row = 0 then begin
                Doc.Lines.Last();
                Doc.Lines.New();
            end;
        end;
        Log.TakeX();
        Log.TakeC();
        Doc.Lines.Q.SetValue(7);
        Assert.AreEqual(ExpectedX, Log.TakeX(), 'Rec and xRec');
        Assert.AreEqual(ExpectedCalls, Log.TakeC(), 'trigger calls');
        Doc.Close();
        Assert.AreEqual(ExpectedLines, Stored(Database::"PXF Line"), 'stored lines');
    end;

    [Test]
    procedure Refresh_UpdateTrue_OneLine_FindsThenSteps()
    // CLAIM: CurrPage.Update(true) on the only line, changed: OnFindRecord('=>') runs once, then OnNextRecord forward and back.
    begin
        UpdateOnStored(1, 1, 'base 7,1,10000,10000; totals 7,1,10000,10000; ', 'find =>; agr 10000; next 1; next -1; ', 'H1/10000  7; ');
    end;

    [Test]
    procedure Refresh_UpdateTrue_FirstOfTwo_FindsThenSteps()
    // CLAIM: CurrPage.Update(true) on the first of two lines, changed: OnFindRecord('=>') runs once, then OnNextRecord forward and back.
    begin
        UpdateOnStored(2, 1, 'base 7,1,10000,10000; totals 7,1,10000,10000; ',
            'find =>; agr 10000; next 1; agr 20000; next 1; agr 10000; next -1; ', 'H1/10000  7; H1/20000  2; ');
    end;

    [Test]
    procedure Refresh_UpdateTrue_SecondOfTwo_ReadsLineThenFinds()
    // CLAIM: CurrPage.Update(true) on the second of two lines, changed: OnAfterGetRecord of that line runs, then OnFindRecord('=>') runs once, then OnNextRecord forward and back.
    begin
        UpdateOnStored(2, 2, 'base 7,2,20000,20000; totals 7,2,20000,20000; ',
            'agr 20000; find =>; agr 20000; next 1; next -1; agr 10000; next -1; ', 'H1/10000  1; H1/20000  7; ');
    end;

    [Test]
    procedure Refresh_UpdateTrue_NewLineBelowTwo_FindsThenSteps()
    // CLAIM: CurrPage.Update(true) on a new line below two lines: OnFindRecord('=>') runs once, then OnNextRecord forward and back.
    begin
        UpdateOnStored(2, 0, 'base 7,0,0,0; totals 7,0,0,30000; ',
            'find =>; agr 30000; next 1; next -1; agr 20000; next -1; agr 10000; next -1; ', 'H1/10000  1; H1/20000  2; H1/30000  7; ');
    end;

    [Test]
    procedure Refresh_UpdateTrue_NewLineInEmptyPart_FindsThenSteps()
    // CLAIM: CurrPage.Update(true) on the first line of an empty part: OnFindRecord('=>') runs once, then OnNextRecord forward and back.
    begin
        UpdateOnStored(0, 0, 'base 7,0,0,0; totals 7,0,0,10000; ', 'find =>; agr 10000; next 1; next -1; ', 'H1/10000  7; ');
    end;
}
