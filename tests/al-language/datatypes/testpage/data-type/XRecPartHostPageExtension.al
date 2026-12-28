// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-saverecord-method
// Scope: in-scope
// local object: the triggers of the host Document, of the lines part and of their page extensions are what is under test
// Fixtures used: Assert, table "LT Y41 GK Row"; own objects 84443 to 84452
// Probe (al-runner issue 12249): which xRec does the OnAfterValidate of a page extension on an order lines part read when a PAGE EXTENSION of the host
//   Document declares page triggers? The hosts of corpus PR 2931 have triggers of their own and no page extension.
// Cells: Host_<triggers of the host's extension>_<what the control's OnValidate calls>. Each walk types two values on a new line, one on a second new line,
//   two on a stored line, one on the next line and one on a new line below them.
// Results: measured by the corpus CI of PR 2992 on 27.5, 28.5 and 29.0: the same values as corpus PR 2931 has for the other hosts, so a page extension of the host changes none of them.
// Not measured: an extension trigger that updates the page or changes Rec, the order of the triggers.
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
}
