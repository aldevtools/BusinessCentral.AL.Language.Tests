// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-saverecord-method
// Scope: in-scope
// local object: the triggers of the host Document, of the lines part and of their page extensions are what is under test
// Fixtures used: Assert, table "LT Y41 GK Row"; own objects 84443 to 84452 and 87066 to 87079
// Probe (al-runner issue 12249): which xRec does the OnAfterValidate of a page extension on an order lines part read when a PAGE EXTENSION of the host
//   Document declares page triggers? The hosts of corpus PR 2931 have triggers of their own and no page extension.
// Cells: Host_<triggers of the host's extension>_<what the control's OnValidate calls>. Each walk types two values on a new line, one on a second new line,
//   two on a stored line, one on the next line and one on a new line below them.
// Results: measured by the corpus CI of PR 2992 on 27.5, 28.5 and 29.0: the same values as XRecPartOrderPageShape.al (corpus PR 2931) has for the other hosts, so a page extension of the host changes none of them.
// Second part, cells Host_Order* (pages 87066 to 87078): the same question under a host with all triggers of the order page, RefreshOnActivate and
//   UpdatePropagation = Both (OrderNoProps: without these two properties), when page extensions of the HOST and of the PART declare page triggers together.
//   The part extension has OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, with or without OnModifyRecord, or only OnModifyRecord; one cell
//   group has two page extensions on both pages. Measured by the CI of corpus PR 3031 on 27.5, 28.5 and 29.0: the same values as the first part.
// Not measured: two extensions that both have OnAfterValidate on the control, an extension trigger that updates the page or changes Rec, the order of the triggers.
// BC versions: 27, 28, 29

table 84443 "TPE Line"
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

codeunit 84444 "TPE Log"
{
    SingleInstance = true;

    var
        XLog: Text;
        RanList: List of [Text];
        ModeNo: Integer;

    procedure Start(NewMode: Integer)
    begin
        XLog := '';
        Clear(RanList);
        ModeNo := NewMode;
    end;

    procedure Mode(): Integer
    begin
        exit(ModeNo);
    end;

    // '<where> <Rec.Q>,<xRec.Q>,<xRec."Line No.">,<Rec."Line No.">'
    procedure X(Where: Text; RecQ: Integer; XRecQ: Integer; XLine: Integer; LineNo: Integer)
    begin
        XLog += Where + ' ' + Format(RecQ) + ',' + Format(XRecQ) + ',' + Format(XLine, 0, 9) + ',' + Format(LineNo, 0, 9) + '; ';
    end;

    procedure Phase(Name: Text)
    begin
        XLog += '[' + Name + '] ';
    end;

    procedure XEntries(): Text
    begin
        exit(XLog);
    end;

    // The triggers of the page extensions that ran, each once.
    procedure Ran(Name: Text)
    begin
        if not RanList.Contains(Name) then
            RanList.Add(Name);
    end;

    procedure HasRun(Name: Text): Boolean
    begin
        exit(RanList.Contains(Name));
    end;
}

page 84445 "TPE Lines"
{
    PageType = ListPart;
    SourceTable = "TPE Line";
    AutoSplitKey = true;
    DelayedInsert = true;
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
        Log: Codeunit "TPE Log";

    trigger OnInit()
    begin
    end;

    trigger OnOpenPage()
    begin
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

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnModifyRecord(): Boolean
    begin
    end;

    trigger OnDeleteRecord(): Boolean
    begin
    end;

    procedure ShowTotals()
    begin
        Log.X('totals', Rec.Q, xRec.Q, xRec."Line No.", Rec."Line No.");
    end;
}

pageextension 84445 "TPE Lines Ext" extends "TPE Lines"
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

page 84446 "TPE Lines T"
{
    PageType = ListPart;
    SourceTable = "TPE Line";
    AutoSplitKey = true;
    DelayedInsert = true;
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
        Log: Codeunit "TPE Log";

    trigger OnInit()
    begin
    end;

    trigger OnOpenPage()
    begin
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

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnModifyRecord(): Boolean
    begin
    end;

    trigger OnDeleteRecord(): Boolean
    begin
    end;

    procedure ShowTotals()
    begin
        Log.X('totals', Rec.Q, xRec.Q, xRec."Line No.", Rec."Line No.");
    end;
}

pageextension 84446 "TPE Lines T Ext" extends "TPE Lines T"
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

    trigger OnOpenPage()
    begin
        Log.Ran('part OnOpenPage');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Ran('part OnAfterGetRecord');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Ran('part OnAfterGetCurrRecord');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Ran('part OnModifyRecord');
        exit(true);
    end;

    var
        Log: Codeunit "TPE Log";
}

page 84447 "TPE Doc 84447"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "TPE Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
}

pageextension 84447 "TPE Doc 84447 Ext" extends "TPE Doc 84447"
{
    trigger OnOpenPage()
    begin
        Log.Ran('host OnOpenPage');
    end;

    var
        Log: Codeunit "TPE Log";
}

page 84448 "TPE Doc 84448"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "TPE Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
}

pageextension 84448 "TPE Doc 84448 Ext" extends "TPE Doc 84448"
{
    trigger OnAfterGetRecord()
    begin
        Log.Ran('host OnAfterGetRecord');
    end;

    var
        Log: Codeunit "TPE Log";
}

page 84449 "TPE Doc 84449"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "TPE Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
}

pageextension 84449 "TPE Doc 84449 Ext" extends "TPE Doc 84449"
{
    trigger OnAfterGetCurrRecord()
    begin
        Log.Ran('host OnAfterGetCurrRecord');
    end;

    var
        Log: Codeunit "TPE Log";
}

page 84450 "TPE Doc 84450"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "TPE Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
}

pageextension 84450 "TPE Doc 84450 Ext" extends "TPE Doc 84450"
{
    trigger OnOpenPage()
    begin
        Log.Ran('host OnOpenPage');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Ran('host OnAfterGetRecord');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Ran('host OnAfterGetCurrRecord');
    end;

    var
        Log: Codeunit "TPE Log";
}

page 84451 "TPE Doc 84451"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "TPE Lines T") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }

    trigger OnInit()
    begin
    end;

    trigger OnOpenPage()
    begin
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
}

pageextension 84451 "TPE Doc 84451 Ext" extends "TPE Doc 84451"
{
    trigger OnOpenPage()
    begin
        Log.Ran('host OnOpenPage');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Ran('host OnAfterGetRecord');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Ran('host OnAfterGetCurrRecord');
    end;

    var
        Log: Codeunit "TPE Log";
}

codeunit 84452 "TPE Host Extension Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "TPE Log";

    local procedure Initialize(Mode: Integer)
    var
        Head: Record "LT Y41 GK Row";
        Line: Record "TPE Line";
        i: Integer;
    begin
        Head.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Line.DeleteAll();
        for i := 1 to 2 do begin
            Line.Init();
            Line."Doc No." := 'H1';
            Line."Line No." := i * 10000;
            Line.Q := i;
            Line.Insert();
        end;
        Log.Start(Mode);
    end;

    local procedure Stored() Result: Text
    var
        Line: Record "TPE Line";
    begin
        if Line.FindSet() then
            repeat
                Result += Line."Doc No." + '/' + Format(Line."Line No.", 0, 9) + ' ' + Line.Ref + ' ' + Format(Line.Q) + '; ';
            until Line.Next() = 0;
    end;

    local procedure Check(Mode: Integer)
    begin
        if Mode = 1 then
            Assert.AreEqual(
                '[new] base 5,0,0,0; totals 5,0,0,0; base 6,5,0,0; totals 6,5,0,0; [second] base 5,0,0,0; totals 5,0,0,0; [stored] base 7,1,10000,10000; totals 7,1,10000,10000; base 8,7,10000,10000; totals 8,7,10000,10000; [next] base 9,2,20000,20000; totals 9,2,20000,20000; [below] base 5,0,0,0; totals 5,0,0,0; ',
                Log.XEntries(), 'Rec and xRec')
        else
            Assert.AreEqual(
                '[new] base 5,0,0,0; totals 5,0,0,10000; base 6,5,10000,10000; totals 6,5,10000,10000; [second] base 5,0,0,0; totals 5,0,0,20000; [stored] base 7,1,10000,10000; totals 7,1,10000,10000; base 8,7,10000,10000; totals 8,7,10000,10000; [next] base 9,2,20000,20000; totals 9,2,20000,20000; [below] base 5,0,0,0; totals 5,0,0,30000; ',
                Log.XEntries(), 'Rec and xRec');
        Assert.AreEqual('H1/10000  8; H1/20000  9; H1/30000  5; N1/10000 R1 6; N1/20000 R2 5; ', Stored(), 'stored lines');
    end;

    [Test]
    procedure Host_OpenPage_Nothing_LineNoStaysZero()
    // CLAIM: the host page has no trigger of its own and its extension declares OnOpenPage. After an OnValidate that does not save, OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Host_OpenPage(1);
    end;

    [Test]
    procedure Host_OpenPage_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: the host page has no trigger of its own and its extension declares OnOpenPage. After CurrPage.SaveRecord(), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_OpenPage(2);
    end;

    [Test]
    procedure Host_OpenPage_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: the host page has no trigger of its own and its extension declares OnOpenPage. After CurrPage.Update(true), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_OpenPage(3);
    end;

    [Test]
    procedure Host_OpenPage_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: the host page has no trigger of its own and its extension declares OnOpenPage. After CurrPage.SaveRecord() and Update(false), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_OpenPage(4);
    end;

    local procedure Host_OpenPage(Mode: Integer)
    var
        Doc: TestPage "TPE Doc 84447";
    begin
        Initialize(Mode);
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
        Assert.IsTrue(Log.HasRun('host OnOpenPage'), 'OnOpenPage of the host page extension ran');
        Check(Mode);
    end;

    [Test]
    procedure Host_AfterGetRecord_Nothing_LineNoStaysZero()
    // CLAIM: the host page has no trigger of its own and its extension declares OnAfterGetRecord. After an OnValidate that does not save, OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Host_AfterGetRecord(1);
    end;

    [Test]
    procedure Host_AfterGetRecord_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: the host page has no trigger of its own and its extension declares OnAfterGetRecord. After CurrPage.SaveRecord(), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_AfterGetRecord(2);
    end;

    [Test]
    procedure Host_AfterGetRecord_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: the host page has no trigger of its own and its extension declares OnAfterGetRecord. After CurrPage.Update(true), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_AfterGetRecord(3);
    end;

    [Test]
    procedure Host_AfterGetRecord_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: the host page has no trigger of its own and its extension declares OnAfterGetRecord. After CurrPage.SaveRecord() and Update(false), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_AfterGetRecord(4);
    end;

    local procedure Host_AfterGetRecord(Mode: Integer)
    var
        Doc: TestPage "TPE Doc 84448";
    begin
        Initialize(Mode);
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
        Assert.IsTrue(Log.HasRun('host OnAfterGetRecord'), 'OnAfterGetRecord of the host page extension ran');
        Check(Mode);
    end;

    [Test]
    procedure Host_AfterGetCurrRecord_Nothing_LineNoStaysZero()
    // CLAIM: the host page has no trigger of its own and its extension declares OnAfterGetCurrRecord. After an OnValidate that does not save, OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Host_AfterGetCurrRecord(1);
    end;

    [Test]
    procedure Host_AfterGetCurrRecord_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: the host page has no trigger of its own and its extension declares OnAfterGetCurrRecord. After CurrPage.SaveRecord(), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_AfterGetCurrRecord(2);
    end;

    [Test]
    procedure Host_AfterGetCurrRecord_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: the host page has no trigger of its own and its extension declares OnAfterGetCurrRecord. After CurrPage.Update(true), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_AfterGetCurrRecord(3);
    end;

    [Test]
    procedure Host_AfterGetCurrRecord_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: the host page has no trigger of its own and its extension declares OnAfterGetCurrRecord. After CurrPage.SaveRecord() and Update(false), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_AfterGetCurrRecord(4);
    end;

    local procedure Host_AfterGetCurrRecord(Mode: Integer)
    var
        Doc: TestPage "TPE Doc 84449";
    begin
        Initialize(Mode);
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
        Assert.IsTrue(Log.HasRun('host OnAfterGetCurrRecord'), 'OnAfterGetCurrRecord of the host page extension ran');
        Check(Mode);
    end;

    [Test]
    procedure Host_ThreeTriggers_Nothing_LineNoStaysZero()
    // CLAIM: the host page has no trigger of its own and its extension declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord. After an OnValidate that does not save, OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Host_ThreeTriggers(1);
    end;

    [Test]
    procedure Host_ThreeTriggers_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: the host page has no trigger of its own and its extension declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord. After CurrPage.SaveRecord(), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_ThreeTriggers(2);
    end;

    [Test]
    procedure Host_ThreeTriggers_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: the host page has no trigger of its own and its extension declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord. After CurrPage.Update(true), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_ThreeTriggers(3);
    end;

    [Test]
    procedure Host_ThreeTriggers_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: the host page has no trigger of its own and its extension declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord. After CurrPage.SaveRecord() and Update(false), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_ThreeTriggers(4);
    end;

    local procedure Host_ThreeTriggers(Mode: Integer)
    var
        Doc: TestPage "TPE Doc 84450";
    begin
        Initialize(Mode);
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
        Assert.IsTrue(Log.HasRun('host OnOpenPage'), 'OnOpenPage of the host page extension ran');
        Assert.IsTrue(Log.HasRun('host OnAfterGetRecord'), 'OnAfterGetRecord of the host page extension ran');
        Assert.IsTrue(Log.HasRun('host OnAfterGetCurrRecord'), 'OnAfterGetCurrRecord of the host page extension ran');
        Check(Mode);
    end;

    [Test]
    procedure Host_OwnAndThreeTriggers_Nothing_LineNoStaysZero()
    // CLAIM: the host page and its extension both declare page triggers, and so do the part and its extension. After an OnValidate that does not save, OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Host_OwnAndThreeTriggers(1);
    end;

    [Test]
    procedure Host_OwnAndThreeTriggers_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: the host page and its extension both declare page triggers, and so do the part and its extension. After CurrPage.SaveRecord(), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_OwnAndThreeTriggers(2);
    end;

    [Test]
    procedure Host_OwnAndThreeTriggers_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: the host page and its extension both declare page triggers, and so do the part and its extension. After CurrPage.Update(true), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_OwnAndThreeTriggers(3);
    end;

    [Test]
    procedure Host_OwnAndThreeTriggers_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: the host page and its extension both declare page triggers, and so do the part and its extension. After CurrPage.SaveRecord() and Update(false), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_OwnAndThreeTriggers(4);
    end;

    local procedure Host_OwnAndThreeTriggers(Mode: Integer)
    var
        Doc: TestPage "TPE Doc 84451";
    begin
        Initialize(Mode);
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
        Assert.IsTrue(Log.HasRun('host OnOpenPage'), 'OnOpenPage of the host page extension ran');
        Assert.IsTrue(Log.HasRun('host OnAfterGetRecord'), 'OnAfterGetRecord of the host page extension ran');
        Assert.IsTrue(Log.HasRun('host OnAfterGetCurrRecord'), 'OnAfterGetCurrRecord of the host page extension ran');
        Assert.IsTrue(Log.HasRun('part OnOpenPage'), 'OnOpenPage of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnAfterGetRecord'), 'OnAfterGetRecord of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnAfterGetCurrRecord'), 'OnAfterGetCurrRecord of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnModifyRecord'), 'OnModifyRecord of the part page extension ran');
        Check(Mode);
    end;

    [Test]
    procedure Host_Order_HostExt_PartExtModify_Nothing_LineNoStaysZero()
    // CLAIM: the host has the triggers and properties of the order page, its page extension declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, and the page extension of the part declares OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord. After an OnValidate that does not save, OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Host_Order_HostExt_PartExtModify(1);
    end;

    [Test]
    procedure Host_Order_HostExt_PartExtModify_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page, its page extension declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, and the page extension of the part declares OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord. After CurrPage.SaveRecord(), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_HostExt_PartExtModify(2);
    end;

    [Test]
    procedure Host_Order_HostExt_PartExtModify_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page, its page extension declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, and the page extension of the part declares OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord. After CurrPage.Update(true), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_HostExt_PartExtModify(3);
    end;

    [Test]
    procedure Host_Order_HostExt_PartExtModify_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page, its page extension declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, and the page extension of the part declares OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord. After CurrPage.SaveRecord() and Update(false), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_HostExt_PartExtModify(4);
    end;

    local procedure Host_Order_HostExt_PartExtModify(Mode: Integer)
    var
        Doc: TestPage "TPE Order 87070";
    begin
        Initialize(Mode);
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
        Assert.IsTrue(Log.HasRun('host OnOpenPage'), 'OnOpenPage of the host page extension ran');
        Assert.IsTrue(Log.HasRun('host OnAfterGetRecord'), 'OnAfterGetRecord of the host page extension ran');
        Assert.IsTrue(Log.HasRun('host OnAfterGetCurrRecord'), 'OnAfterGetCurrRecord of the host page extension ran');
        Assert.IsTrue(Log.HasRun('part OnOpenPage'), 'OnOpenPage of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnAfterGetRecord'), 'OnAfterGetRecord of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnAfterGetCurrRecord'), 'OnAfterGetCurrRecord of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnModifyRecord'), 'OnModifyRecord of the part page extension ran');
        Check(Mode);
    end;

    [Test]
    procedure Host_Order_HostExt_PartExt_Nothing_LineNoStaysZero()
    // CLAIM: the host has the triggers and properties of the order page, and the page extensions of the host and of the part both declare OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord. After an OnValidate that does not save, OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Host_Order_HostExt_PartExt(1);
    end;

    [Test]
    procedure Host_Order_HostExt_PartExt_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page, and the page extensions of the host and of the part both declare OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord. After CurrPage.SaveRecord(), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_HostExt_PartExt(2);
    end;

    [Test]
    procedure Host_Order_HostExt_PartExt_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page, and the page extensions of the host and of the part both declare OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord. After CurrPage.Update(true), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_HostExt_PartExt(3);
    end;

    [Test]
    procedure Host_Order_HostExt_PartExt_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page, and the page extensions of the host and of the part both declare OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord. After CurrPage.SaveRecord() and Update(false), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_HostExt_PartExt(4);
    end;

    local procedure Host_Order_HostExt_PartExt(Mode: Integer)
    var
        Doc: TestPage "TPE Order 87071";
    begin
        Initialize(Mode);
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
        Assert.IsTrue(Log.HasRun('host OnOpenPage'), 'OnOpenPage of the host page extension ran');
        Assert.IsTrue(Log.HasRun('host OnAfterGetRecord'), 'OnAfterGetRecord of the host page extension ran');
        Assert.IsTrue(Log.HasRun('host OnAfterGetCurrRecord'), 'OnAfterGetCurrRecord of the host page extension ran');
        Assert.IsTrue(Log.HasRun('part OnOpenPage'), 'OnOpenPage of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnAfterGetRecord'), 'OnAfterGetRecord of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnAfterGetCurrRecord'), 'OnAfterGetCurrRecord of the part page extension ran');
        Check(Mode);
    end;

    [Test]
    procedure Host_Order_HostExt_PartExtOnlyModify_Nothing_LineNoStaysZero()
    // CLAIM: the host has the triggers and properties of the order page, its page extension declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, and the page extension of the part declares only OnModifyRecord. After an OnValidate that does not save, OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Host_Order_HostExt_PartExtOnlyModify(1);
    end;

    [Test]
    procedure Host_Order_HostExt_PartExtOnlyModify_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page, its page extension declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, and the page extension of the part declares only OnModifyRecord. After CurrPage.SaveRecord(), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_HostExt_PartExtOnlyModify(2);
    end;

    [Test]
    procedure Host_Order_HostExt_PartExtOnlyModify_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page, its page extension declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, and the page extension of the part declares only OnModifyRecord. After CurrPage.Update(true), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_HostExt_PartExtOnlyModify(3);
    end;

    [Test]
    procedure Host_Order_HostExt_PartExtOnlyModify_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page, its page extension declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, and the page extension of the part declares only OnModifyRecord. After CurrPage.SaveRecord() and Update(false), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_HostExt_PartExtOnlyModify(4);
    end;

    local procedure Host_Order_HostExt_PartExtOnlyModify(Mode: Integer)
    var
        Doc: TestPage "TPE Order 87072";
    begin
        Initialize(Mode);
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
        Assert.IsTrue(Log.HasRun('host OnOpenPage'), 'OnOpenPage of the host page extension ran');
        Assert.IsTrue(Log.HasRun('host OnAfterGetRecord'), 'OnAfterGetRecord of the host page extension ran');
        Assert.IsTrue(Log.HasRun('host OnAfterGetCurrRecord'), 'OnAfterGetCurrRecord of the host page extension ran');
        Assert.IsTrue(Log.HasRun('part OnModifyRecord'), 'OnModifyRecord of the part page extension ran');
        Check(Mode);
    end;

    [Test]
    procedure Host_Order_HostExt_PartQuiet_Nothing_LineNoStaysZero()
    // CLAIM: the host has the triggers and properties of the order page, its page extension declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, and the page extension of the part declares no page trigger. After an OnValidate that does not save, OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Host_Order_HostExt_PartQuiet(1);
    end;

    [Test]
    procedure Host_Order_HostExt_PartQuiet_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page, its page extension declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, and the page extension of the part declares no page trigger. After CurrPage.SaveRecord(), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_HostExt_PartQuiet(2);
    end;

    [Test]
    procedure Host_Order_HostExt_PartQuiet_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page, its page extension declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, and the page extension of the part declares no page trigger. After CurrPage.Update(true), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_HostExt_PartQuiet(3);
    end;

    [Test]
    procedure Host_Order_HostExt_PartQuiet_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page, its page extension declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, and the page extension of the part declares no page trigger. After CurrPage.SaveRecord() and Update(false), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_HostExt_PartQuiet(4);
    end;

    local procedure Host_Order_HostExt_PartQuiet(Mode: Integer)
    var
        Doc: TestPage "TPE Order 87073";
    begin
        Initialize(Mode);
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
        Assert.IsTrue(Log.HasRun('host OnOpenPage'), 'OnOpenPage of the host page extension ran');
        Assert.IsTrue(Log.HasRun('host OnAfterGetRecord'), 'OnAfterGetRecord of the host page extension ran');
        Assert.IsTrue(Log.HasRun('host OnAfterGetCurrRecord'), 'OnAfterGetCurrRecord of the host page extension ran');
        Check(Mode);
    end;

    [Test]
    procedure Host_Order_NoHostExt_PartExtModify_Nothing_LineNoStaysZero()
    // CLAIM: the host has the triggers and properties of the order page and no page extension, and the page extension of the part declares OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord. After an OnValidate that does not save, OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Host_Order_NoHostExt_PartExtModify(1);
    end;

    [Test]
    procedure Host_Order_NoHostExt_PartExtModify_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page and no page extension, and the page extension of the part declares OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord. After CurrPage.SaveRecord(), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_NoHostExt_PartExtModify(2);
    end;

    [Test]
    procedure Host_Order_NoHostExt_PartExtModify_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page and no page extension, and the page extension of the part declares OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord. After CurrPage.Update(true), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_NoHostExt_PartExtModify(3);
    end;

    [Test]
    procedure Host_Order_NoHostExt_PartExtModify_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page and no page extension, and the page extension of the part declares OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord. After CurrPage.SaveRecord() and Update(false), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_NoHostExt_PartExtModify(4);
    end;

    local procedure Host_Order_NoHostExt_PartExtModify(Mode: Integer)
    var
        Doc: TestPage "TPE Order 87074";
    begin
        Initialize(Mode);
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
        Assert.IsTrue(Log.HasRun('part OnOpenPage'), 'OnOpenPage of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnAfterGetRecord'), 'OnAfterGetRecord of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnAfterGetCurrRecord'), 'OnAfterGetCurrRecord of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnModifyRecord'), 'OnModifyRecord of the part page extension ran');
        Check(Mode);
    end;

    [Test]
    procedure Host_Order_NoHostExt_PartExt_Nothing_LineNoStaysZero()
    // CLAIM: the host has the triggers and properties of the order page and no page extension, and the page extension of the part declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord. After an OnValidate that does not save, OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Host_Order_NoHostExt_PartExt(1);
    end;

    [Test]
    procedure Host_Order_NoHostExt_PartExt_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page and no page extension, and the page extension of the part declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord. After CurrPage.SaveRecord(), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_NoHostExt_PartExt(2);
    end;

    [Test]
    procedure Host_Order_NoHostExt_PartExt_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page and no page extension, and the page extension of the part declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord. After CurrPage.Update(true), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_NoHostExt_PartExt(3);
    end;

    [Test]
    procedure Host_Order_NoHostExt_PartExt_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page and no page extension, and the page extension of the part declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord. After CurrPage.SaveRecord() and Update(false), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_NoHostExt_PartExt(4);
    end;

    local procedure Host_Order_NoHostExt_PartExt(Mode: Integer)
    var
        Doc: TestPage "TPE Order 87075";
    begin
        Initialize(Mode);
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
        Assert.IsTrue(Log.HasRun('part OnOpenPage'), 'OnOpenPage of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnAfterGetRecord'), 'OnAfterGetRecord of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnAfterGetCurrRecord'), 'OnAfterGetCurrRecord of the part page extension ran');
        Check(Mode);
    end;

    [Test]
    procedure Host_Order_TwoHostExts_TwoPartExts_Nothing_LineNoStaysZero()
    // CLAIM: the host has the triggers and properties of the order page, two page extensions of the host each declare OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, and two page extensions of the part each declare OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord. After an OnValidate that does not save, OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Host_Order_TwoHostExts_TwoPartExts(1);
    end;

    [Test]
    procedure Host_Order_TwoHostExts_TwoPartExts_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page, two page extensions of the host each declare OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, and two page extensions of the part each declare OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord. After CurrPage.SaveRecord(), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_TwoHostExts_TwoPartExts(2);
    end;

    [Test]
    procedure Host_Order_TwoHostExts_TwoPartExts_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page, two page extensions of the host each declare OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, and two page extensions of the part each declare OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord. After CurrPage.Update(true), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_TwoHostExts_TwoPartExts(3);
    end;

    [Test]
    procedure Host_Order_TwoHostExts_TwoPartExts_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers and properties of the order page, two page extensions of the host each declare OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, and two page extensions of the part each declare OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord. After CurrPage.SaveRecord() and Update(false), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_Order_TwoHostExts_TwoPartExts(4);
    end;

    local procedure Host_Order_TwoHostExts_TwoPartExts(Mode: Integer)
    var
        Doc: TestPage "TPE Order 87076";
    begin
        Initialize(Mode);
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
        Assert.IsTrue(Log.HasRun('host OnOpenPage'), 'OnOpenPage of the host page extension ran');
        Assert.IsTrue(Log.HasRun('host OnAfterGetRecord'), 'OnAfterGetRecord of the host page extension ran');
        Assert.IsTrue(Log.HasRun('host OnAfterGetCurrRecord'), 'OnAfterGetCurrRecord of the host page extension ran');
        Assert.IsTrue(Log.HasRun('host2 OnOpenPage'), 'OnOpenPage of the second host page extension ran');
        Assert.IsTrue(Log.HasRun('host2 OnAfterGetRecord'), 'OnAfterGetRecord of the second host page extension ran');
        Assert.IsTrue(Log.HasRun('host2 OnAfterGetCurrRecord'), 'OnAfterGetCurrRecord of the second host page extension ran');
        Assert.IsTrue(Log.HasRun('part OnOpenPage'), 'OnOpenPage of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnAfterGetRecord'), 'OnAfterGetRecord of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnAfterGetCurrRecord'), 'OnAfterGetCurrRecord of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnModifyRecord'), 'OnModifyRecord of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part2 OnOpenPage'), 'OnOpenPage of the second part page extension ran');
        Assert.IsTrue(Log.HasRun('part2 OnAfterGetRecord'), 'OnAfterGetRecord of the second part page extension ran');
        Assert.IsTrue(Log.HasRun('part2 OnAfterGetCurrRecord'), 'OnAfterGetCurrRecord of the second part page extension ran');
        Assert.IsTrue(Log.HasRun('part2 OnModifyRecord'), 'OnModifyRecord of the second part page extension ran');
        Check(Mode);
    end;

    [Test]
    procedure Host_OrderNoProps_HostExt_PartExtModify_Nothing_LineNoStaysZero()
    // CLAIM: the host has the triggers of the order page, without RefreshOnActivate and UpdatePropagation = Both, its page extension declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, and the page extension of the part declares OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord. After an OnValidate that does not save, OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Host_OrderNoProps_HostExt_PartExtModify(1);
    end;

    [Test]
    procedure Host_OrderNoProps_HostExt_PartExtModify_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers of the order page, without RefreshOnActivate and UpdatePropagation = Both, its page extension declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, and the page extension of the part declares OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord. After CurrPage.SaveRecord(), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_OrderNoProps_HostExt_PartExtModify(2);
    end;

    [Test]
    procedure Host_OrderNoProps_HostExt_PartExtModify_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers of the order page, without RefreshOnActivate and UpdatePropagation = Both, its page extension declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, and the page extension of the part declares OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord. After CurrPage.Update(true), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_OrderNoProps_HostExt_PartExtModify(3);
    end;

    [Test]
    procedure Host_OrderNoProps_HostExt_PartExtModify_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers of the order page, without RefreshOnActivate and UpdatePropagation = Both, its page extension declares OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, and the page extension of the part declares OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord. After CurrPage.SaveRecord() and Update(false), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_OrderNoProps_HostExt_PartExtModify(4);
    end;

    local procedure Host_OrderNoProps_HostExt_PartExtModify(Mode: Integer)
    var
        Doc: TestPage "TPE Order 87077";
    begin
        Initialize(Mode);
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
        Assert.IsTrue(Log.HasRun('host OnOpenPage'), 'OnOpenPage of the host page extension ran');
        Assert.IsTrue(Log.HasRun('host OnAfterGetRecord'), 'OnAfterGetRecord of the host page extension ran');
        Assert.IsTrue(Log.HasRun('host OnAfterGetCurrRecord'), 'OnAfterGetCurrRecord of the host page extension ran');
        Assert.IsTrue(Log.HasRun('part OnOpenPage'), 'OnOpenPage of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnAfterGetRecord'), 'OnAfterGetRecord of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnAfterGetCurrRecord'), 'OnAfterGetCurrRecord of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnModifyRecord'), 'OnModifyRecord of the part page extension ran');
        Check(Mode);
    end;

    [Test]
    procedure Host_OrderNoProps_HostExt_PartExt_Nothing_LineNoStaysZero()
    // CLAIM: the host has the triggers of the order page, without RefreshOnActivate and UpdatePropagation = Both, and the page extensions of the host and of the part both declare OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord. After an OnValidate that does not save, OnAfterValidate reads the xRec of OnValidate, and on a new line Rec and xRec keep Line No. 0.
    begin
        Host_OrderNoProps_HostExt_PartExt(1);
    end;

    [Test]
    procedure Host_OrderNoProps_HostExt_PartExt_SaveRecord_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers of the order page, without RefreshOnActivate and UpdatePropagation = Both, and the page extensions of the host and of the part both declare OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord. After CurrPage.SaveRecord(), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_OrderNoProps_HostExt_PartExt(2);
    end;

    [Test]
    procedure Host_OrderNoProps_HostExt_PartExt_UpdateTrue_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers of the order page, without RefreshOnActivate and UpdatePropagation = Both, and the page extensions of the host and of the part both declare OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord. After CurrPage.Update(true), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_OrderNoProps_HostExt_PartExt(3);
    end;

    [Test]
    procedure Host_OrderNoProps_HostExt_PartExt_SaveThenUpdateFalse_OnlyRecGetsLineNo()
    // CLAIM: the host has the triggers of the order page, without RefreshOnActivate and UpdatePropagation = Both, and the page extensions of the host and of the part both declare OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord. After CurrPage.SaveRecord() and Update(false), OnAfterValidate reads the xRec of OnValidate, and on a new line only Rec has the new Line No.
    begin
        Host_OrderNoProps_HostExt_PartExt(4);
    end;

    local procedure Host_OrderNoProps_HostExt_PartExt(Mode: Integer)
    var
        Doc: TestPage "TPE Order 87078";
    begin
        Initialize(Mode);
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
        Assert.IsTrue(Log.HasRun('host OnOpenPage'), 'OnOpenPage of the host page extension ran');
        Assert.IsTrue(Log.HasRun('host OnAfterGetRecord'), 'OnAfterGetRecord of the host page extension ran');
        Assert.IsTrue(Log.HasRun('host OnAfterGetCurrRecord'), 'OnAfterGetCurrRecord of the host page extension ran');
        Assert.IsTrue(Log.HasRun('part OnOpenPage'), 'OnOpenPage of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnAfterGetRecord'), 'OnAfterGetRecord of the part page extension ran');
        Assert.IsTrue(Log.HasRun('part OnAfterGetCurrRecord'), 'OnAfterGetCurrRecord of the part page extension ran');
        Check(Mode);
    end;
}

page 87066 "TPE Lines Three"
{
    PageType = ListPart;
    SourceTable = "TPE Line";
    AutoSplitKey = true;
    DelayedInsert = true;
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
        Log: Codeunit "TPE Log";

    trigger OnInit()
    begin
    end;

    trigger OnOpenPage()
    begin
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

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnModifyRecord(): Boolean
    begin
    end;

    trigger OnDeleteRecord(): Boolean
    begin
    end;

    procedure ShowTotals()
    begin
        Log.X('totals', Rec.Q, xRec.Q, xRec."Line No.", Rec."Line No.");
    end;
}

pageextension 87066 "TPE Lines Three Ext" extends "TPE Lines Three"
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

    trigger OnOpenPage()
    begin
        Log.Ran('part OnOpenPage');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Ran('part OnAfterGetRecord');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Ran('part OnAfterGetCurrRecord');
    end;

    var
        Log: Codeunit "TPE Log";
}

page 87067 "TPE Lines Two Ext"
{
    PageType = ListPart;
    SourceTable = "TPE Line";
    AutoSplitKey = true;
    DelayedInsert = true;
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
        Log: Codeunit "TPE Log";

    trigger OnInit()
    begin
    end;

    trigger OnOpenPage()
    begin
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

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnModifyRecord(): Boolean
    begin
    end;

    trigger OnDeleteRecord(): Boolean
    begin
    end;

    procedure ShowTotals()
    begin
        Log.X('totals', Rec.Q, xRec.Q, xRec."Line No.", Rec."Line No.");
    end;
}

pageextension 87067 "TPE Lines Two Ext Ext" extends "TPE Lines Two Ext"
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

    trigger OnOpenPage()
    begin
        Log.Ran('part OnOpenPage');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Ran('part OnAfterGetRecord');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Ran('part OnAfterGetCurrRecord');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Ran('part OnModifyRecord');
        exit(true);
    end;

    var
        Log: Codeunit "TPE Log";
}

pageextension 87068 "TPE Lines Two Ext Ext2" extends "TPE Lines Two Ext"
{
    trigger OnOpenPage()
    begin
        Log.Ran('part2 OnOpenPage');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Ran('part2 OnAfterGetRecord');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Ran('part2 OnAfterGetCurrRecord');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Ran('part2 OnModifyRecord');
        exit(true);
    end;

    var
        Log: Codeunit "TPE Log";
}

page 87069 "TPE Lines Modify"
{
    PageType = ListPart;
    SourceTable = "TPE Line";
    AutoSplitKey = true;
    DelayedInsert = true;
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
        Log: Codeunit "TPE Log";

    trigger OnInit()
    begin
    end;

    trigger OnOpenPage()
    begin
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

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnModifyRecord(): Boolean
    begin
    end;

    trigger OnDeleteRecord(): Boolean
    begin
    end;

    procedure ShowTotals()
    begin
        Log.X('totals', Rec.Q, xRec.Q, xRec."Line No.", Rec."Line No.");
    end;
}

pageextension 87069 "TPE Lines Modify Ext" extends "TPE Lines Modify"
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

    trigger OnModifyRecord(): Boolean
    begin
        Log.Ran('part OnModifyRecord');
        exit(true);
    end;

    var
        Log: Codeunit "TPE Log";
}

page 87070 "TPE Order 87070"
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
            part(Lines; "TPE Lines T")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                Editable = LinesEditable;
                Enabled = LinesEditable;
                UpdatePropagation = Both;
            }
        }
    }

    trigger OnInit()
    begin
    end;

    trigger OnOpenPage()
    begin
    end;

    trigger OnAfterGetRecord()
    begin
    end;

    trigger OnAfterGetCurrRecord()
    begin
        LinesEditable := true;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        xRec.Init();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        CurrPage.SaveRecord();
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(true);
    end;

    var
        LinesEditable: Boolean;
}

pageextension 87070 "TPE Order 87070 Ext" extends "TPE Order 87070"
{
    trigger OnOpenPage()
    begin
        Log.Ran('host OnOpenPage');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Ran('host OnAfterGetRecord');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Ran('host OnAfterGetCurrRecord');
    end;

    var
        Log: Codeunit "TPE Log";
}

page 87071 "TPE Order 87071"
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
            part(Lines; "TPE Lines Three")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                Editable = LinesEditable;
                Enabled = LinesEditable;
                UpdatePropagation = Both;
            }
        }
    }

    trigger OnInit()
    begin
    end;

    trigger OnOpenPage()
    begin
    end;

    trigger OnAfterGetRecord()
    begin
    end;

    trigger OnAfterGetCurrRecord()
    begin
        LinesEditable := true;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        xRec.Init();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        CurrPage.SaveRecord();
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(true);
    end;

    var
        LinesEditable: Boolean;
}

pageextension 87071 "TPE Order 87071 Ext" extends "TPE Order 87071"
{
    trigger OnOpenPage()
    begin
        Log.Ran('host OnOpenPage');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Ran('host OnAfterGetRecord');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Ran('host OnAfterGetCurrRecord');
    end;

    var
        Log: Codeunit "TPE Log";
}

page 87072 "TPE Order 87072"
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
            part(Lines; "TPE Lines Modify")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                Editable = LinesEditable;
                Enabled = LinesEditable;
                UpdatePropagation = Both;
            }
        }
    }

    trigger OnInit()
    begin
    end;

    trigger OnOpenPage()
    begin
    end;

    trigger OnAfterGetRecord()
    begin
    end;

    trigger OnAfterGetCurrRecord()
    begin
        LinesEditable := true;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        xRec.Init();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        CurrPage.SaveRecord();
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(true);
    end;

    var
        LinesEditable: Boolean;
}

pageextension 87072 "TPE Order 87072 Ext" extends "TPE Order 87072"
{
    trigger OnOpenPage()
    begin
        Log.Ran('host OnOpenPage');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Ran('host OnAfterGetRecord');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Ran('host OnAfterGetCurrRecord');
    end;

    var
        Log: Codeunit "TPE Log";
}

page 87073 "TPE Order 87073"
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
            part(Lines; "TPE Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                Editable = LinesEditable;
                Enabled = LinesEditable;
                UpdatePropagation = Both;
            }
        }
    }

    trigger OnInit()
    begin
    end;

    trigger OnOpenPage()
    begin
    end;

    trigger OnAfterGetRecord()
    begin
    end;

    trigger OnAfterGetCurrRecord()
    begin
        LinesEditable := true;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        xRec.Init();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        CurrPage.SaveRecord();
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(true);
    end;

    var
        LinesEditable: Boolean;
}

pageextension 87073 "TPE Order 87073 Ext" extends "TPE Order 87073"
{
    trigger OnOpenPage()
    begin
        Log.Ran('host OnOpenPage');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Ran('host OnAfterGetRecord');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Ran('host OnAfterGetCurrRecord');
    end;

    var
        Log: Codeunit "TPE Log";
}

page 87074 "TPE Order 87074"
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
            part(Lines; "TPE Lines T")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                Editable = LinesEditable;
                Enabled = LinesEditable;
                UpdatePropagation = Both;
            }
        }
    }

    trigger OnInit()
    begin
    end;

    trigger OnOpenPage()
    begin
    end;

    trigger OnAfterGetRecord()
    begin
    end;

    trigger OnAfterGetCurrRecord()
    begin
        LinesEditable := true;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        xRec.Init();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        CurrPage.SaveRecord();
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(true);
    end;

    var
        LinesEditable: Boolean;
}

page 87075 "TPE Order 87075"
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
            part(Lines; "TPE Lines Three")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                Editable = LinesEditable;
                Enabled = LinesEditable;
                UpdatePropagation = Both;
            }
        }
    }

    trigger OnInit()
    begin
    end;

    trigger OnOpenPage()
    begin
    end;

    trigger OnAfterGetRecord()
    begin
    end;

    trigger OnAfterGetCurrRecord()
    begin
        LinesEditable := true;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        xRec.Init();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        CurrPage.SaveRecord();
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(true);
    end;

    var
        LinesEditable: Boolean;
}

page 87076 "TPE Order 87076"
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
            part(Lines; "TPE Lines Two Ext")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                Editable = LinesEditable;
                Enabled = LinesEditable;
                UpdatePropagation = Both;
            }
        }
    }

    trigger OnInit()
    begin
    end;

    trigger OnOpenPage()
    begin
    end;

    trigger OnAfterGetRecord()
    begin
    end;

    trigger OnAfterGetCurrRecord()
    begin
        LinesEditable := true;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        xRec.Init();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        CurrPage.SaveRecord();
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(true);
    end;

    var
        LinesEditable: Boolean;
}

pageextension 87076 "TPE Order 87076 Ext" extends "TPE Order 87076"
{
    trigger OnOpenPage()
    begin
        Log.Ran('host OnOpenPage');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Ran('host OnAfterGetRecord');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Ran('host OnAfterGetCurrRecord');
    end;

    var
        Log: Codeunit "TPE Log";
}

pageextension 87079 "TPE Order 87076 Ext2" extends "TPE Order 87076"
{
    trigger OnOpenPage()
    begin
        Log.Ran('host2 OnOpenPage');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Ran('host2 OnAfterGetRecord');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Ran('host2 OnAfterGetCurrRecord');
    end;

    var
        Log: Codeunit "TPE Log";
}

page 87077 "TPE Order 87077"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "TPE Lines T")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                Editable = LinesEditable;
                Enabled = LinesEditable;
            }
        }
    }

    trigger OnInit()
    begin
    end;

    trigger OnOpenPage()
    begin
    end;

    trigger OnAfterGetRecord()
    begin
    end;

    trigger OnAfterGetCurrRecord()
    begin
        LinesEditable := true;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        xRec.Init();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        CurrPage.SaveRecord();
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(true);
    end;

    var
        LinesEditable: Boolean;
}

pageextension 87077 "TPE Order 87077 Ext" extends "TPE Order 87077"
{
    trigger OnOpenPage()
    begin
        Log.Ran('host OnOpenPage');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Ran('host OnAfterGetRecord');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Ran('host OnAfterGetCurrRecord');
    end;

    var
        Log: Codeunit "TPE Log";
}

page 87078 "TPE Order 87078"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "TPE Lines Three")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                Editable = LinesEditable;
                Enabled = LinesEditable;
            }
        }
    }

    trigger OnInit()
    begin
    end;

    trigger OnOpenPage()
    begin
    end;

    trigger OnAfterGetRecord()
    begin
    end;

    trigger OnAfterGetCurrRecord()
    begin
        LinesEditable := true;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        xRec.Init();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        CurrPage.SaveRecord();
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(true);
    end;

    var
        LinesEditable: Boolean;
}

pageextension 87078 "TPE Order 87078 Ext" extends "TPE Order 87078"
{
    trigger OnOpenPage()
    begin
        Log.Ran('host OnOpenPage');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Ran('host OnAfterGetRecord');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Ran('host OnAfterGetCurrRecord');
    end;

    var
        Log: Codeunit "TPE Log";
}
