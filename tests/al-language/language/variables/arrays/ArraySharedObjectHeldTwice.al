// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-arrays
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160), ALTFixtureCleanup
// BC versions: 27.5+
// local object: codeunits, tables, a page and a report whose own global variables are the subject; no shared fixture has them.
// Probe: written against al-runner issue 10653. ArraySharedObjectHolders.al shows that a reset goes through the object that holds the codeunit with
//   the array. This file measures who else sees it: a second variable on the held codeunit, temporary rows beside the array, and the codeunit
//   that is running while the object that holds it is reset. A read value is `<element 1/element 2>`, an Integer global and the number of rows.
//   It also measures a codeunit in the held one that no code has called yet, and the globals of xRec after ClearAll in OnModify. There `COL ASO Twice Inner`
//   reads its own element 2, followed by the value of the codeunit it holds.
codeunit 83147 "COL ASO Twice"
{
    var
        G: array[2] of TextBuilder;
        Counter: Integer;
        Rows: Record "COL ASO Row" temporary;

    procedure Fill(WithRow: Boolean)
    var
        X: TextBuilder;
    begin
        G[1].Append('a');
        X.Append('x');
        G[2] := X;
        Counter := 7;
        if WithRow then begin
            Rows.Id := 1;
            Rows.Insert();
        end;
    end;

    procedure Read(): Text
    begin
        exit('<' + G[1].ToText() + '/' + G[2].ToText() + '>,' + Format(Counter) + ',' + Format(Rows.Count()));
    end;

    procedure Bump()
    begin
        Counter += 1;
    end;

    procedure Touch()
    begin
        G[1].Append('c');
        Rows.Id := 2;
        Rows.Insert();
    end;
}

codeunit 83148 "COL ASO Twice Mid"
{
    var
        Held: Codeunit "COL ASO Twice";

    procedure Fill(WithRow: Boolean)
    begin
        Held.Fill(WithRow);
    end;

    procedure Read(): Text
    begin
        exit(Held.Read());
    end;

    procedure Hand(var H: Codeunit "COL ASO Twice")
    begin
        H := Held;
    end;
}

table 83084 "COL ASO Twice Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Payload; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    var
        Held: Codeunit "COL ASO Twice";
        G: array[2] of TextBuilder;
        Counter: Integer;
        Rows: Record "COL ASO Row" temporary;

    procedure Fill(WithRow: Boolean)
    var
        X: TextBuilder;
    begin
        G[1].Append('a');
        X.Append('x');
        G[2] := X;
        Counter := 7;
        if WithRow then begin
            Rows.Id := 1;
            Rows.Insert();
        end;
    end;

    procedure Read(): Text
    begin
        exit('<' + G[1].ToText() + '/' + G[2].ToText() + '>,' + Format(Counter) + ',' + Format(Rows.Count()));
    end;

    procedure Bump()
    begin
        Counter += 1;
    end;

    procedure Touch()
    begin
        G[1].Append('c');
        Rows.Id := 2;
        Rows.Insert();
    end;

    procedure FillHeld(WithRow: Boolean)
    begin
        Held.Fill(WithRow);
    end;

    procedure ReadHeld(): Text
    begin
        exit(Held.Read());
    end;

    procedure Hand(var H: Codeunit "COL ASO Twice")
    begin
        H := Held;
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;
}

codeunit 83149 "COL ASO Twice Owner"
{
    var
        Direct: Codeunit "COL ASO Twice";
        Mid: Codeunit "COL ASO Twice Mid";
        HeldRow: Record "COL ASO Twice Row";
        Running: Codeunit "COL ASO Twice Running";

    procedure FillHeld(Form: Text; WithRow: Boolean)
    begin
        case Form of
            'Codeunit':
                Direct.Fill(WithRow);
            'CodeunitTwoDown':
                Mid.Fill(WithRow);
            'Record':
                HeldRow.FillHeld(WithRow);
        end;
    end;

    procedure ReadHeld(Form: Text): Text
    begin
        case Form of
            'Codeunit':
                exit(Direct.Read());
            'CodeunitTwoDown':
                exit(Mid.Read());
            'Record':
                exit(HeldRow.ReadHeld());
        end;
    end;

    procedure Hand(Form: Text; var H: Codeunit "COL ASO Twice")
    begin
        case Form of
            'Codeunit':
                H := Direct;
            'CodeunitTwoDown':
                Mid.Hand(H);
            'Record':
                HeldRow.Hand(H);
        end;
    end;

    procedure Take(H: Codeunit "COL ASO Twice Running")
    begin
        Running := H;
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;
}

table 83085 "COL ASO Twice Owner Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Payload; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    var
        Direct: Codeunit "COL ASO Twice";
        Mid: Codeunit "COL ASO Twice Mid";
        HeldRow: Record "COL ASO Twice Row";
        Running: Codeunit "COL ASO Twice Running";
        G: array[2] of TextBuilder;
        Counter: Integer;
        Rows: Record "COL ASO Row" temporary;

    procedure FillHeld(Form: Text; WithRow: Boolean)
    begin
        case Form of
            'Codeunit':
                Direct.Fill(WithRow);
            'CodeunitTwoDown':
                Mid.Fill(WithRow);
            'Record':
                HeldRow.FillHeld(WithRow);
            'Own':
                Fill(WithRow);
        end;
    end;

    procedure ReadHeld(Form: Text): Text
    begin
        case Form of
            'Codeunit':
                exit(Direct.Read());
            'CodeunitTwoDown':
                exit(Mid.Read());
            'Record':
                exit(HeldRow.ReadHeld());
            'Own':
                exit(Read());
        end;
    end;

    procedure Hand(Form: Text; var H: Codeunit "COL ASO Twice")
    begin
        case Form of
            'Codeunit':
                H := Direct;
            'CodeunitTwoDown':
                Mid.Hand(H);
            'Record':
                HeldRow.Hand(H);
        end;
    end;

    procedure Take(H: Codeunit "COL ASO Twice Running")
    begin
        Running := H;
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;

    procedure Fill(WithRow: Boolean)
    var
        X: TextBuilder;
    begin
        G[1].Append('a');
        X.Append('x');
        G[2] := X;
        Counter := 7;
        if WithRow then begin
            Rows.Id := 1;
            Rows.Insert();
        end;
    end;

    procedure Read(): Text
    begin
        exit('<' + G[1].ToText() + '/' + G[2].ToText() + '>,' + Format(Counter) + ',' + Format(Rows.Count()));
    end;

    procedure Bump()
    begin
        Counter += 1;
    end;

    procedure Touch()
    begin
        G[1].Append('c');
        Rows.Id := 2;
        Rows.Insert();
    end;
}

table 83087 "COL ASO Twice Rows Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Payload; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    var
        Held: Codeunit "COL ASO Twice";
        Rows: Record "COL ASO Row" temporary;

    procedure Fill()
    begin
        Held.Fill(true);
        Rows.Id := 1;
        Rows.Insert();
    end;

    procedure Read(): Text
    begin
        exit(Held.Read() + ',' + Format(Rows.Count()));
    end;
}

page 83087 "COL ASO Twice Rows Card"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "COL ASO Twice Rows Row";

    layout
    {
        area(Content)
        {
            field(Payload; Rec.Payload) { }
            field(Shown; Shown) { }
        }
    }
    actions
    {
        area(Processing)
        {
            action(FillRow)
            {
                trigger OnAction()
                begin
                    Rec.Fill();
                end;
            }
            action(ShowRow)
            {
                trigger OnAction()
                begin
                    Shown := Rec.Read();
                end;
            }
        }
    }

    var
        Shown: Text;
}

codeunit 83157 "COL ASO Twice Inner"
{
    var
        G: array[2] of TextBuilder;
        Inner: Codeunit "COL ASO Twice";

    procedure Fill()
    begin
        G[1].Append('a');
    end;

    procedure BumpInner()
    begin
        Inner.Bump();
    end;

    procedure Read(): Text
    begin
        exit(G[2].ToText() + Inner.Read());
    end;
}

codeunit 83158 "COL ASO Twice Inner Stash"
{
    SingleInstance = true;

    var
        Kept: Codeunit "COL ASO Twice Inner";

    procedure Keep(H: Codeunit "COL ASO Twice Inner")
    begin
        Kept := H;
    end;

    procedure BumpInner()
    begin
        Kept.BumpInner();
    end;

    procedure Read(): Text
    begin
        exit(Kept.Read());
    end;
}

table 83088 "COL ASO Twice Inner Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Payload; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    var
        Held: Codeunit "COL ASO Twice Inner";

    procedure Fill()
    begin
        Held.Fill();
    end;

    procedure Hand(var H: Codeunit "COL ASO Twice Inner")
    begin
        H := Held;
    end;

    procedure Read(): Text
    begin
        exit(Held.Read());
    end;
}

page 83088 "COL ASO Twice Inner Card"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "COL ASO Twice Inner Row";

    layout
    {
        area(Content)
        {
            field(Payload; Rec.Payload) { }
            field(Shown; Shown) { }
        }
    }
    actions
    {
        area(Processing)
        {
            action(FillAndKeep)
            {
                trigger OnAction()
                var
                    H: Codeunit "COL ASO Twice Inner";
                    Stash: Codeunit "COL ASO Twice Inner Stash";
                begin
                    Rec.Fill();
                    Rec.Hand(H);
                    Stash.Keep(H);
                end;
            }
            action(ShowRow)
            {
                trigger OnAction()
                begin
                    Shown := Rec.Read();
                end;
            }
        }
    }

    var
        Shown: Text;
}

table 83089 "COL ASO Twice XRec"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Step; Integer) { }
        field(3; Seen; Text[50]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    var
        G: array[2] of TextBuilder;
        Counter: Integer;
        Rows: Record "COL ASO Row" temporary;

    trigger OnModify()
    begin
        case Step of
            1:
                xRec.Fill(false);
            2:
                begin
                    xRec.Fill(false);
                    ClearAll();
                end;
            3:
                Seen := CopyStr(xRec.Read(), 1, MaxStrLen(Seen));
        end;
    end;

    procedure Fill(WithRow: Boolean)
    var
        X: TextBuilder;
    begin
        G[1].Append('a');
        X.Append('x');
        G[2] := X;
        Counter := 7;
        if WithRow then begin
            Rows.Id := 1;
            Rows.Insert();
        end;
    end;

    procedure Read(): Text
    begin
        exit('<' + G[1].ToText() + '/' + G[2].ToText() + '>,' + Format(Counter) + ',' + Format(Rows.Count()));
    end;

    procedure Bump()
    begin
        Counter += 1;
    end;

    procedure Touch()
    begin
        G[1].Append('c');
        Rows.Id := 2;
        Rows.Insert();
    end;
}

table 83086 "COL ASO Twice Run Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Payload; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    var
        Held: Codeunit "COL ASO Twice Run";

    procedure RunHeld(var R: Record "COL ASO Twice Row")
    begin
        Held.Run(R);
    end;

    procedure ReadHeld(): Text
    begin
        exit(Held.Read());
    end;
}

tableextension 83085 "COL ASO Twice Owner Row Ext" extends "COL ASO Twice Owner Row"
{
    procedure DoClearAllExt()
    begin
        ClearAll();
    end;
}

codeunit 83150 "COL ASO Twice Stash"
{
    SingleInstance = true;

    var
        Kept: Codeunit "COL ASO Twice";

    procedure Keep(H: Codeunit "COL ASO Twice")
    begin
        Kept := H;
    end;

    procedure Read(): Text
    begin
        exit(Kept.Read());
    end;

    procedure Touch()
    begin
        Kept.Touch();
    end;
}

page 83085 "COL ASO Twice Card"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "COL ASO Twice Owner Row";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { }
            field(Payload; Rec.Payload) { }
            field(FormName; FormName) { }
            field(WithRow; WithRow) { }
            field(Shown; Shown) { }
        }
    }
    actions
    {
        area(Processing)
        {
            action(SetKey)
            {
                trigger OnAction()
                begin
                    Rec.Id := 9;
                end;
            }
            action(FillRow)
            {
                trigger OnAction()
                begin
                    Rec.FillHeld(FormName, WithRow);
                end;
            }
            action(KeepHeld)
            {
                trigger OnAction()
                var
                    H: Codeunit "COL ASO Twice";
                    Stash: Codeunit "COL ASO Twice Stash";
                begin
                    Rec.Hand(FormName, H);
                    Stash.Keep(H);
                end;
            }
            action(ShowRow)
            {
                trigger OnAction()
                begin
                    Shown := Rec.ReadHeld(FormName);
                end;
            }
        }
    }

    var
        FormName: Text;
        WithRow: Boolean;
        Shown: Text;
        Direct: Codeunit "COL ASO Twice";
        Mid: Codeunit "COL ASO Twice Mid";
        HeldRow: Record "COL ASO Twice Row";
        Running: Codeunit "COL ASO Twice Running";

    procedure FillHeld(Form: Text; WithRow: Boolean)
    begin
        case Form of
            'Codeunit':
                Direct.Fill(WithRow);
            'CodeunitTwoDown':
                Mid.Fill(WithRow);
            'Record':
                HeldRow.FillHeld(WithRow);
        end;
    end;

    procedure ReadHeld(Form: Text): Text
    begin
        case Form of
            'Codeunit':
                exit(Direct.Read());
            'CodeunitTwoDown':
                exit(Mid.Read());
            'Record':
                exit(HeldRow.ReadHeld());
        end;
    end;

    procedure Hand(Form: Text; var H: Codeunit "COL ASO Twice")
    begin
        case Form of
            'Codeunit':
                H := Direct;
            'CodeunitTwoDown':
                Mid.Hand(H);
            'Record':
                HeldRow.Hand(H);
        end;
    end;

    procedure Take(H: Codeunit "COL ASO Twice Running")
    begin
        Running := H;
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;
}

pageextension 83085 "COL ASO Twice Card Ext" extends "COL ASO Twice Card"
{
    procedure DoClearAllExt()
    begin
        ClearAll();
    end;
}

report 83086 "COL ASO Twice Report"
{
    ProcessingOnly = true;

    var
        Direct: Codeunit "COL ASO Twice";
        Mid: Codeunit "COL ASO Twice Mid";
        HeldRow: Record "COL ASO Twice Row";
        Running: Codeunit "COL ASO Twice Running";

    procedure FillHeld(Form: Text; WithRow: Boolean)
    begin
        case Form of
            'Codeunit':
                Direct.Fill(WithRow);
            'CodeunitTwoDown':
                Mid.Fill(WithRow);
            'Record':
                HeldRow.FillHeld(WithRow);
        end;
    end;

    procedure ReadHeld(Form: Text): Text
    begin
        case Form of
            'Codeunit':
                exit(Direct.Read());
            'CodeunitTwoDown':
                exit(Mid.Read());
            'Record':
                exit(HeldRow.ReadHeld());
        end;
    end;

    procedure Hand(Form: Text; var H: Codeunit "COL ASO Twice")
    begin
        case Form of
            'Codeunit':
                H := Direct;
            'CodeunitTwoDown':
                Mid.Hand(H);
            'Record':
                HeldRow.Hand(H);
        end;
    end;

    procedure Take(H: Codeunit "COL ASO Twice Running")
    begin
        Running := H;
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;
}

codeunit 83151 "COL ASO Twice Running"
{
    var
        G: array[2] of TextBuilder;
        Counter: Integer;

    local procedure Fill()
    var
        X: TextBuilder;
    begin
        G[1].Append('a');
        X.Append('x');
        G[2] := X;
        Counter := 7;
    end;

    local procedure State(): Text
    begin
        exit('<' + G[1].ToText() + '/' + G[2].ToText() + '>,' + Format(Counter));
    end;

    procedure ClearRecord(var R: Record "COL ASO Twice Owner Row"): Text
    begin
        Fill();
        Clear(R);
        exit(State());
    end;

    procedure ResetRecord(var R: Record "COL ASO Twice Owner Row"): Text
    begin
        Fill();
        R.Reset();
        exit(State());
    end;

    procedure ClearAllInTable(var R: Record "COL ASO Twice Owner Row"): Text
    begin
        Fill();
        R.DoClearAll();
        exit(State());
    end;

    procedure ClearAllInCodeunit(var O: Codeunit "COL ASO Twice Owner"): Text
    begin
        Fill();
        O.DoClearAll();
        exit(State());
    end;
}

codeunit 83152 "COL ASO Twice Run"
{
    TableNo = "COL ASO Twice Row";

    var
        G: array[2] of TextBuilder;

    trigger OnRun()
    var
        X: TextBuilder;
    begin
        G[1].Append('a');
        X.Append('x');
        G[2] := X;
    end;

    procedure Read(): Text
    begin
        exit(G[1].ToText() + '/' + G[2].ToText());
    end;
}

codeunit 83153 "COL ASO Twice Run Owner"
{
    var
        Held: Codeunit "COL ASO Twice Run";

    procedure RunAndClearAll(var R: Record "COL ASO Twice Row"): Text
    begin
        Held.Run(R);
        ClearAll();
        exit(Held.Read());
    end;
}

codeunit 83154 "COL ASO Twice Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ClearAllInCodeunit_HoldsCodeunit_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Codeunit "COL ASO Twice Owner";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('Codeunit', false);
        O.Hand('Codeunit', H);
        Observer.Observe('before', H.Read());
        O.DoClearAll();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('Codeunit'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_HoldsCodeunit_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Codeunit "COL ASO Twice Owner";
    begin
        Initialize();

        O.FillHeld('Codeunit', true);
        Observer.Observe('before', O.ReadHeld('Codeunit'));
        O.DoClearAll();
        Observer.Observe('held', O.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_HoldsCodeunitTwoDown_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Codeunit "COL ASO Twice Owner";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('CodeunitTwoDown', false);
        O.Hand('CodeunitTwoDown', H);
        Observer.Observe('before', H.Read());
        O.DoClearAll();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('CodeunitTwoDown'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_HoldsCodeunitTwoDown_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Codeunit "COL ASO Twice Owner";
    begin
        Initialize();

        O.FillHeld('CodeunitTwoDown', true);
        Observer.Observe('before', O.ReadHeld('CodeunitTwoDown'));
        O.DoClearAll();
        Observer.Observe('held', O.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_HoldsRecord_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Codeunit "COL ASO Twice Owner";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('Record', false);
        O.Hand('Record', H);
        Observer.Observe('before', H.Read());
        O.DoClearAll();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('Record'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_HoldsRecord_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Codeunit "COL ASO Twice Owner";
    begin
        Initialize();

        O.FillHeld('Record', true);
        Observer.Observe('before', O.ReadHeld('Record'));
        O.DoClearAll();
        Observer.Observe('held', O.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_HoldsCodeunit_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('Codeunit', false);
        O.Hand('Codeunit', H);
        Observer.Observe('before', H.Read());
        O.DoClearAll();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('Codeunit'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_HoldsCodeunit_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
    begin
        Initialize();

        O.FillHeld('Codeunit', true);
        Observer.Observe('before', O.ReadHeld('Codeunit'));
        O.DoClearAll();
        Observer.Observe('held', O.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_HoldsCodeunitTwoDown_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('CodeunitTwoDown', false);
        O.Hand('CodeunitTwoDown', H);
        Observer.Observe('before', H.Read());
        O.DoClearAll();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('CodeunitTwoDown'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_HoldsCodeunitTwoDown_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
    begin
        Initialize();

        O.FillHeld('CodeunitTwoDown', true);
        Observer.Observe('before', O.ReadHeld('CodeunitTwoDown'));
        O.DoClearAll();
        Observer.Observe('held', O.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_HoldsRecord_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('Record', false);
        O.Hand('Record', H);
        Observer.Observe('before', H.Read());
        O.DoClearAll();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('Record'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_HoldsRecord_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
    begin
        Initialize();

        O.FillHeld('Record', true);
        Observer.Observe('before', O.ReadHeld('Record'));
        O.DoClearAll();
        Observer.Observe('held', O.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_HoldsCodeunit_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('Codeunit', false);
        O.Hand('Codeunit', H);
        Observer.Observe('before', H.Read());
        O.DoClearAllExt();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('Codeunit'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_HoldsCodeunit_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
    begin
        Initialize();

        O.FillHeld('Codeunit', true);
        Observer.Observe('before', O.ReadHeld('Codeunit'));
        O.DoClearAllExt();
        Observer.Observe('held', O.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_HoldsCodeunitTwoDown_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('CodeunitTwoDown', false);
        O.Hand('CodeunitTwoDown', H);
        Observer.Observe('before', H.Read());
        O.DoClearAllExt();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('CodeunitTwoDown'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_HoldsCodeunitTwoDown_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
    begin
        Initialize();

        O.FillHeld('CodeunitTwoDown', true);
        Observer.Observe('before', O.ReadHeld('CodeunitTwoDown'));
        O.DoClearAllExt();
        Observer.Observe('held', O.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_HoldsRecord_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('Record', false);
        O.Hand('Record', H);
        Observer.Observe('before', H.Read());
        O.DoClearAllExt();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('Record'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_HoldsRecord_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
    begin
        Initialize();

        O.FillHeld('Record', true);
        Observer.Observe('before', O.ReadHeld('Record'));
        O.DoClearAllExt();
        Observer.Observe('held', O.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsCodeunit_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('Codeunit', false);
        O.Hand('Codeunit', H);
        Observer.Observe('before', H.Read());
        Clear(O);
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('Codeunit'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsCodeunit_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
    begin
        Initialize();

        O.FillHeld('Codeunit', true);
        Observer.Observe('before', O.ReadHeld('Codeunit'));
        Clear(O);
        Observer.Observe('held', O.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsCodeunitTwoDown_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('CodeunitTwoDown', false);
        O.Hand('CodeunitTwoDown', H);
        Observer.Observe('before', H.Read());
        Clear(O);
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('CodeunitTwoDown'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsCodeunitTwoDown_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
    begin
        Initialize();

        O.FillHeld('CodeunitTwoDown', true);
        Observer.Observe('before', O.ReadHeld('CodeunitTwoDown'));
        Clear(O);
        Observer.Observe('held', O.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsRecord_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('Record', false);
        O.Hand('Record', H);
        Observer.Observe('before', H.Read());
        Clear(O);
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('Record'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsRecord_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
    begin
        Initialize();

        O.FillHeld('Record', true);
        Observer.Observe('before', O.ReadHeld('Record'));
        Clear(O);
        Observer.Observe('held', O.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_HoldsCodeunit_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('Codeunit', false);
        O.Hand('Codeunit', H);
        Observer.Observe('before', H.Read());
        O.Reset();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('Codeunit'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_HoldsCodeunit_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
    begin
        Initialize();

        O.FillHeld('Codeunit', true);
        Observer.Observe('before', O.ReadHeld('Codeunit'));
        O.Reset();
        Observer.Observe('held', O.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_HoldsCodeunitTwoDown_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('CodeunitTwoDown', false);
        O.Hand('CodeunitTwoDown', H);
        Observer.Observe('before', H.Read());
        O.Reset();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('CodeunitTwoDown'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_HoldsCodeunitTwoDown_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
    begin
        Initialize();

        O.FillHeld('CodeunitTwoDown', true);
        Observer.Observe('before', O.ReadHeld('CodeunitTwoDown'));
        O.Reset();
        Observer.Observe('held', O.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_HoldsRecord_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('Record', false);
        O.Hand('Record', H);
        Observer.Observe('before', H.Read());
        O.Reset();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('Record'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_HoldsRecord_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
    begin
        Initialize();

        O.FillHeld('Record', true);
        Observer.Observe('before', O.ReadHeld('Record'));
        O.Reset();
        Observer.Observe('held', O.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_HoldsCodeunit_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Page "COL ASO Twice Card";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('Codeunit', false);
        O.Hand('Codeunit', H);
        Observer.Observe('before', H.Read());
        O.DoClearAll();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('Codeunit'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_HoldsCodeunit_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Page "COL ASO Twice Card";
    begin
        Initialize();

        O.FillHeld('Codeunit', true);
        Observer.Observe('before', O.ReadHeld('Codeunit'));
        O.DoClearAll();
        Observer.Observe('held', O.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_HoldsCodeunitTwoDown_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Page "COL ASO Twice Card";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('CodeunitTwoDown', false);
        O.Hand('CodeunitTwoDown', H);
        Observer.Observe('before', H.Read());
        O.DoClearAll();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('CodeunitTwoDown'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_HoldsCodeunitTwoDown_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Page "COL ASO Twice Card";
    begin
        Initialize();

        O.FillHeld('CodeunitTwoDown', true);
        Observer.Observe('before', O.ReadHeld('CodeunitTwoDown'));
        O.DoClearAll();
        Observer.Observe('held', O.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_HoldsRecord_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Page "COL ASO Twice Card";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('Record', false);
        O.Hand('Record', H);
        Observer.Observe('before', H.Read());
        O.DoClearAll();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('Record'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_HoldsRecord_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Page "COL ASO Twice Card";
    begin
        Initialize();

        O.FillHeld('Record', true);
        Observer.Observe('before', O.ReadHeld('Record'));
        O.DoClearAll();
        Observer.Observe('held', O.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_HoldsCodeunit_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Page "COL ASO Twice Card";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('Codeunit', false);
        O.Hand('Codeunit', H);
        Observer.Observe('before', H.Read());
        O.DoClearAllExt();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('Codeunit'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_HoldsCodeunit_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Page "COL ASO Twice Card";
    begin
        Initialize();

        O.FillHeld('Codeunit', true);
        Observer.Observe('before', O.ReadHeld('Codeunit'));
        O.DoClearAllExt();
        Observer.Observe('held', O.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_HoldsCodeunitTwoDown_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Page "COL ASO Twice Card";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('CodeunitTwoDown', false);
        O.Hand('CodeunitTwoDown', H);
        Observer.Observe('before', H.Read());
        O.DoClearAllExt();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('CodeunitTwoDown'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_HoldsCodeunitTwoDown_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Page "COL ASO Twice Card";
    begin
        Initialize();

        O.FillHeld('CodeunitTwoDown', true);
        Observer.Observe('before', O.ReadHeld('CodeunitTwoDown'));
        O.DoClearAllExt();
        Observer.Observe('held', O.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_HoldsRecord_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Page "COL ASO Twice Card";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('Record', false);
        O.Hand('Record', H);
        Observer.Observe('before', H.Read());
        O.DoClearAllExt();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('Record'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_HoldsRecord_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Page "COL ASO Twice Card";
    begin
        Initialize();

        O.FillHeld('Record', true);
        Observer.Observe('before', O.ReadHeld('Record'));
        O.DoClearAllExt();
        Observer.Observe('held', O.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsCodeunit_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Report "COL ASO Twice Report";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('Codeunit', false);
        O.Hand('Codeunit', H);
        Observer.Observe('before', H.Read());
        O.DoClearAll();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('Codeunit'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsCodeunit_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Report "COL ASO Twice Report";
    begin
        Initialize();

        O.FillHeld('Codeunit', true);
        Observer.Observe('before', O.ReadHeld('Codeunit'));
        O.DoClearAll();
        Observer.Observe('held', O.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsCodeunitTwoDown_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Report "COL ASO Twice Report";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('CodeunitTwoDown', false);
        O.Hand('CodeunitTwoDown', H);
        Observer.Observe('before', H.Read());
        O.DoClearAll();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('CodeunitTwoDown'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsCodeunitTwoDown_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Report "COL ASO Twice Report";
    begin
        Initialize();

        O.FillHeld('CodeunitTwoDown', true);
        Observer.Observe('before', O.ReadHeld('CodeunitTwoDown'));
        O.DoClearAll();
        Observer.Observe('held', O.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsRecord_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        O: Report "COL ASO Twice Report";
        H: Codeunit "COL ASO Twice";
    begin
        Initialize();

        O.FillHeld('Record', false);
        O.Hand('Record', H);
        Observer.Observe('before', H.Read());
        O.DoClearAll();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', O.ReadHeld('Record'));
        H.Bump();
        Observer.Observe('bumped', O.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/a>,0,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Expect('bumped', '<a/a>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsRecord_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        O: Report "COL ASO Twice Report";
    begin
        Initialize();

        O.FillHeld('Record', true);
        Observer.Observe('before', O.ReadHeld('Record'));
        O.DoClearAll();
        Observer.Observe('held', O.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsCodeunit_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Twice Owner Row";
        Card: TestPage "COL ASO Twice Card";
        Stash: Codeunit "COL ASO Twice Stash";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('Codeunit');
        Card.FillRow.Invoke();
        Card.KeepHeld.Invoke();
        Observer.Observe('before', Stash.Read());
        Card.Payload.SetValue(5);
        Observer.Observe('second', Stash.Read());
        Card.ShowRow.Invoke();
        Observer.Observe('held', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/x>,7,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsCodeunit_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Twice Owner Row";
        Card: TestPage "COL ASO Twice Card";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('Codeunit');
        Card.WithRow.SetValue(true);
        Card.FillRow.Invoke();
        Card.ShowRow.Invoke();
        Observer.Observe('before', Card.Shown.Value());
        Card.Payload.SetValue(5);
        Card.ShowRow.Invoke();
        Observer.Observe('held', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsCodeunitTwoDown_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Twice Owner Row";
        Card: TestPage "COL ASO Twice Card";
        Stash: Codeunit "COL ASO Twice Stash";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('CodeunitTwoDown');
        Card.FillRow.Invoke();
        Card.KeepHeld.Invoke();
        Observer.Observe('before', Stash.Read());
        Card.Payload.SetValue(5);
        Observer.Observe('second', Stash.Read());
        Card.ShowRow.Invoke();
        Observer.Observe('held', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/x>,7,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsCodeunitTwoDown_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Twice Owner Row";
        Card: TestPage "COL ASO Twice Card";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('CodeunitTwoDown');
        Card.WithRow.SetValue(true);
        Card.FillRow.Invoke();
        Card.ShowRow.Invoke();
        Observer.Observe('before', Card.Shown.Value());
        Card.Payload.SetValue(5);
        Card.ShowRow.Invoke();
        Observer.Observe('held', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsRecord_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Twice Owner Row";
        Card: TestPage "COL ASO Twice Card";
        Stash: Codeunit "COL ASO Twice Stash";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('Record');
        Card.FillRow.Invoke();
        Card.KeepHeld.Invoke();
        Observer.Observe('before', Stash.Read());
        Card.Payload.SetValue(5);
        Observer.Observe('second', Stash.Read());
        Card.ShowRow.Invoke();
        Observer.Observe('held', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,7,0');
        Observer.Expect('second', '<a/x>,7,0');
        Observer.Expect('held', '<a/a>,0,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsRecord_TemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Twice Owner Row";
        Card: TestPage "COL ASO Twice Card";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('Record');
        Card.WithRow.SetValue(true);
        Card.FillRow.Invoke();
        Card.ShowRow.Invoke();
        Observer.Observe('before', Card.Shown.Value());
        Card.Payload.SetValue(5);
        Card.ShowRow.Invoke();
        Observer.Observe('held', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_OwnTemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "COL ASO Twice Row";
    begin
        Initialize();

        R.Fill(true);
        Observer.Observe('before', R.Read());
        Clear(R);
        Observer.Observe('after', R.Read());
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('after', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_OwnTemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "COL ASO Twice Row";
    begin
        Initialize();

        R.Fill(true);
        Observer.Observe('before', R.Read());
        R.Reset();
        Observer.Observe('after', R.Read());
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('after', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_OwnTemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "COL ASO Twice Row";
    begin
        Initialize();

        R.Fill(true);
        Observer.Observe('before', R.Read());
        R.DoClearAll();
        Observer.Observe('after', R.Read());
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('after', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_CalledByTheHeldCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
        C: Codeunit "COL ASO Twice Running";
    begin
        Initialize();

        O.Take(C);
        Observer.Observe('inside', C.ClearRecord(O));
        Observer.Expect('inside', '<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_CalledByTheHeldCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
        C: Codeunit "COL ASO Twice Running";
    begin
        Initialize();

        O.Take(C);
        Observer.Observe('inside', C.ResetRecord(O));
        Observer.Expect('inside', '<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_CalledByTheHeldCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        O: Record "COL ASO Twice Owner Row";
        C: Codeunit "COL ASO Twice Running";
    begin
        Initialize();

        O.Take(C);
        Observer.Observe('inside', C.ClearAllInTable(O));
        Observer.Expect('inside', '<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_CalledByTheHeldCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        O: Codeunit "COL ASO Twice Owner";
        C: Codeunit "COL ASO Twice Running";
    begin
        Initialize();

        O.Take(C);
        Observer.Observe('inside', C.ClearAllInCodeunit(O));
        Observer.Expect('inside', '<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsCodeunit_SecondVariableWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Twice Owner Row";
        Card: TestPage "COL ASO Twice Card";
        Stash: Codeunit "COL ASO Twice Stash";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('Codeunit');
        Card.FillRow.Invoke();
        Card.KeepHeld.Invoke();
        Card.Payload.SetValue(5);
        Stash.Touch();
        Observer.Observe('second', Stash.Read());
        Card.ShowRow.Invoke();
        Observer.Observe('held', Card.Shown.Value());
        Card.Close();
        Observer.Expect('second', '<ac/x>,7,1');
        Observer.Expect('held', '<ac/ac>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure PageSave_SourceTableHoldsCodeunit_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Twice Owner Row";
        Card: TestPage "COL ASO Twice Card";
        Stash: Codeunit "COL ASO Twice Stash";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('Codeunit');
        Card.Payload.SetValue(5);
        Card.FillRow.Invoke();
        Card.KeepHeld.Invoke();
        Card.Close();
        Observer.Observe('second', Stash.Read());
        Observer.Expect('second', '<a/x>,7,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageNewRowKeySetByAction_SourceTableHoldsCodeunit_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Twice Owner Row";
        Card: TestPage "COL ASO Twice Card";
        Stash: Codeunit "COL ASO Twice Stash";
    begin
        Initialize();

        Row.DeleteAll();
        Card.OpenNew();
        Card.FormName.SetValue('Codeunit');
        Card.FillRow.Invoke();
        Card.KeepHeld.Invoke();
        Card.SetKey.Invoke();
        Observer.Observe('second', Stash.Read());
        Card.ShowRow.Invoke();
        Observer.Observe('held', Card.Shown.Value());
        Card.Close();
        Observer.Expect('second', '<a/x>,7,0');
        Observer.Expect('held', '<a/x>,7,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageNewRowKeyTyped_SourceTableHoldsCodeunit_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Twice Owner Row";
        Card: TestPage "COL ASO Twice Card";
        Stash: Codeunit "COL ASO Twice Stash";
    begin
        Initialize();

        Row.DeleteAll();
        Card.OpenNew();
        Card.Id.SetValue(8);
        Card.FormName.SetValue('Codeunit');
        Card.FillRow.Invoke();
        Card.KeepHeld.Invoke();
        Observer.Observe('second', Stash.Read());
        Card.ShowRow.Invoke();
        Observer.Observe('held', Card.Shown.Value());
        Card.Close();
        Observer.Expect('second', '<a/x>,7,0');
        Observer.Expect('held', '<a/x>,7,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_OwnTemporaryRows()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Twice Owner Row";
        Card: TestPage "COL ASO Twice Card";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('Own');
        Card.WithRow.SetValue(true);
        Card.FillRow.Invoke();
        Card.ShowRow.Invoke();
        Observer.Observe('before', Card.Shown.Value());
        Card.Payload.SetValue(5);
        Card.ShowRow.Invoke();
        Observer.Observe('held', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,7,1');
        Observer.Expect('held', '<a/a>,0,1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsCodeunitThatRanOnARecord()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "COL ASO Twice Row";
        O: Record "COL ASO Twice Run Row";
    begin
        Initialize();

        R.Fill(false);
        O.RunHeld(R);
        Clear(O);
        Observer.Observe('held', O.ReadHeld());
        Observer.Observe('record', R.Read());
        Observer.Expect('held', 'a/a');
        Observer.Expect('record', '<a/x>,7,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_HoldsCodeunitThatRanOnARecord()
    var
        Observer: Codeunit "Probe Observer";
        O: Codeunit "COL ASO Twice Run Owner";
        R: Record "COL ASO Twice Row";
    begin
        Initialize();

        R.Fill(false);
        Observer.Observe('held', O.RunAndClearAll(R));
        Observer.Observe('record', R.Read());
        Observer.Expect('held', 'a/a');
        Observer.Expect('record', '<a/x>,7,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_OwnTemporaryRows_ArrayInHeldCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "COL ASO Twice Rows Row";
    begin
        Initialize();

        R.Fill();
        Observer.Observe('before', R.Read());
        Clear(R);
        Observer.Observe('after', R.Read());
        Observer.Expect('before', '<a/x>,7,1,1');
        Observer.Expect('after', '<a/a>,0,1,1');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_OwnTemporaryRows_ArrayInHeldCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "COL ASO Twice Rows Row";
    begin
        Initialize();

        R.Fill();
        Observer.Observe('before', R.Read());
        R.Reset();
        Observer.Observe('after', R.Read());
        Observer.Expect('before', '<a/x>,7,1,1');
        Observer.Expect('after', '<a/a>,0,1,1');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_OwnTemporaryRows_ArrayInHeldCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Twice Rows Row";
        Card: TestPage "COL ASO Twice Rows Card";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FillRow.Invoke();
        Card.ShowRow.Invoke();
        Observer.Observe('before', Card.Shown.Value());
        Card.Payload.SetValue(5);
        Card.ShowRow.Invoke();
        Observer.Observe('after', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,7,1,1');
        Observer.Expect('after', '<a/a>,0,1,1');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_UnusedCodeunitInHeldCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Twice Inner Row";
        Card: TestPage "COL ASO Twice Inner Card";
        Stash: Codeunit "COL ASO Twice Inner Stash";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FillAndKeep.Invoke();
        Card.Payload.SetValue(5);
        Stash.BumpInner();
        Observer.Observe('second', Stash.Read());
        Card.ShowRow.Invoke();
        Observer.Observe('held', Card.Shown.Value());
        Card.Close();
        Observer.Expect('second', 'a</>,1,0');
        Observer.Expect('held', 'a</>,0,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_UnusedCodeunitInHeldCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Twice Inner Row";
        H: Codeunit "COL ASO Twice Inner";
    begin
        Initialize();

        Row.Fill();
        Row.Hand(H);
        Clear(Row);
        H.BumpInner();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', Row.Read());
        Observer.Expect('second', 'a</>,1,0');
        Observer.Expect('held', 'a</>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_UnusedCodeunitInHeldCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Twice Inner Row";
        H: Codeunit "COL ASO Twice Inner";
    begin
        Initialize();

        Row.Fill();
        Row.Hand(H);
        Row.Reset();
        H.BumpInner();
        Observer.Observe('second', H.Read());
        Observer.Observe('held', Row.Read());
        Observer.Expect('second', 'a</>,1,0');
        Observer.Expect('held', 'a</>,1,0');
        Observer.Verify();
    end;

    [Test]
    procedure XRecGlobals_AfterNothingInOnModify()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Twice XRec";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Row.Step := 1;
        Row.Modify(true);
        Row.Step := 3;
        Row.Modify(true);
        Observer.Observe('seen', Row.Seen);
        Observer.Expect('seen', '<a/x>,7,0');
        Observer.Verify();
    end;

    [Test]
    procedure XRecGlobals_AfterClearAllInOnModify()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Twice XRec";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Row.Step := 2;
        Row.Modify(true);
        Row.Step := 3;
        Row.Modify(true);
        Observer.Observe('seen', Row.Seen);
        Observer.Expect('seen', '<a/x>,7,0');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
    end;
}
