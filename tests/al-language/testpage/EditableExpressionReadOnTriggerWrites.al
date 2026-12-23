// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope (Cloud)
// local object: the page shapes around a repeater control with an Editable expression, and what their OnAfterGetRecord writes, are what is under test
// Fixtures used: Probe Observer (codeunit 69160); own table 70002, codeunits 70006, 70007, 70009, 70018 and 70021, pages
//   70000 to 70005, 70007, 70008 and 70010, test codeunit 70026
// Probe (al-runner issue 5808): a TestPage opens a Worksheet whose repeater has a control with Editable = IsOrderRow, so the
//   client reads past its window of 20 rows (EditableExpressionReadOnEdges.al). Here:
//   - OnAfterGetRecord writes the SOURCE table: Modify of the row 200 further on, directly, through Codeunit.Run by id and by
//     instance, and through Validate; a delete of rows 250 to 280 through Codeunit.Run and through a filtered Truncate; a
//     delete of every row through Codeunit.Run and through Truncate. (Writes to another table: EditableReadOnOtherTableWrite.al.)
//   - an action on row 1 after the client read a second block (GoToKey(390), Next, First) or was on the last row (Last, First),
//     with 60 and 99 rows: what the refresh reads.
//   Rows (table 70002): row i of N has Line No. 10 * i, Kind (i - 1) mod 3 (Header, Order, Comment), Quantity i.
//   The log (codeunit 70021): n=<OnAfterGetRecord runs>, then R<line no> for OnAfterGetRecord (W<line no> when the row's
//   Quantity is already 1000 or more) and C<line no> for OnAfterGetCurrRecord, in order; a run of one kind over rows that
//   follow each other (Line No. + 10) is <kind><first>-<last>. tables = the row count and the rows with Quantity 1000 or more.
// Result (27.5, 28.5 and 29.0, alike unless said here):
//   - a Modify of a later row, in any of the four forms, changes no run count; the rows read after the write show the new value;
//   - deleted later rows are skipped and the read goes on to the rows behind them;
//   - when the row trigger of the first row deletes every row, it runs once; 27.5 and 28.5 show an empty page, 29.0 still
//     shows row 10;
//   - the refresh of row 1 after an action reads the same rows after a second block read and after Last as right after the open.
// Not measured: a tree or a part with a writing row trigger; a report or a page run from the trigger; OnAfterGetCurrRecord
//   writing; a writing trigger together with an action; a refresh from row 2 or later while the client holds 60 rows. A row
//   trigger that raises an error on a row read on has no test: the test stops with an uncatchable FormAbortException
//   "Page <page name> has to close." (observed on 27.5, 28.5 and 29.0).
// BC versions: 27, 28, 29

table 70002 "TP RT Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(3; Kind; Option) { OptionMembers = Header,Order,Comment; }
        field(5; Quantity; Integer) { }
        field(7; Chain; Integer)
        {
            trigger OnValidate()
            var
                Other: Record "TP RT Row";
            begin
                if Other.Get("Line No." + 200) then begin
                    Other.Quantity += 1000;
                    Other.Modify();
                end;
            end;
        }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }

    procedure AddRow(LineNo: Integer; Index: Integer)
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec.Kind := (Index - 1) mod 3;
        Rec.Quantity := Index;
        Rec.Insert();
    end;
}

codeunit 70006 "TP RT Bump"
{
    TableNo = "TP RT Row";

    trigger OnRun()
    var
        Other: Record "TP RT Row";
    begin
        if Other.Get(Rec."Line No." + 200) then begin
            Other.Quantity += 1000;
            Other.Modify();
        end;
    end;
}

codeunit 70007 "TP RT Drop Later"
{
    trigger OnRun()
    var
        Other: Record "TP RT Row";
    begin
        Other.SetRange("Line No.", 250, 280);
        Other.DeleteAll();
    end;
}

codeunit 70009 "TP RT Wipe"
{
    trigger OnRun()
    var
        Other: Record "TP RT Row";
    begin
        Other.DeleteAll();
    end;
}

codeunit 70018 "TP RT State"
{
    procedure Digest(): Text
    var
        Row: Record "TP RT Row";
        Changed: Text;
    begin
        if Row.FindSet() then
            repeat
                if Row.Quantity >= 1000 then
                    Changed += Format(Row."Line No.", 0, 9) + '=' + Format(Row.Quantity, 0, 9) + ',';
            until Row.Next() = 0;
        exit('rows ' + Format(Row.Count(), 0, 9) + ' changed [' + Changed + ']');
    end;
}

codeunit 70021 "TP RT Log"
{
    SingleInstance = true;

    var
        Kinds: List of [Text];
        Nums: List of [Integer];
        PendingLineNo: Integer;

    procedure Add(Kind: Text; LineNo: Integer)
    begin
        Kinds.Add(Kind);
        Nums.Add(LineNo);
    end;

    procedure AddRow(LineNo: Integer; Quantity: Integer)
    begin
        if Quantity >= 1000 then
            Add('W', LineNo)
        else
            Add('R', LineNo);
    end;

    procedure Take() Taken: Text
    var
        i: Integer;
        j: Integer;
        Runs: Integer;
        Last: Integer;
    begin
        i := 1;
        while i <= Kinds.Count() do begin
            Last := Nums.Get(i);
            j := i + 1;
            while Follows(j, Kinds.Get(i), Last) do begin
                Last := Nums.Get(j);
                j += 1;
            end;
            if Kinds.Get(i) <> 'C' then
                Runs += j - i;
            if Last = Nums.Get(i) then
                Taken += Kinds.Get(i) + Format(Last, 0, 9) + ';'
            else
                Taken += Kinds.Get(i) + Format(Nums.Get(i), 0, 9) + '-' + Format(Last, 0, 9) + ';';
            i := j;
        end;
        Clear(Kinds);
        Clear(Nums);
        Taken := 'n=' + Format(Runs, 0, 9) + ' ' + Taken;
    end;

    local procedure Follows(j: Integer; Kind: Text; Last: Integer): Boolean
    begin
        if j > Kinds.Count() then
            exit(false);
        exit((Kinds.Get(j) = Kind) and (Nums.Get(j) = Last + 10));
    end;

    procedure Reset()
    begin
        Clear(Kinds);
        Clear(Nums);
        PendingLineNo := 0;
    end;

    procedure SetPendingLineNo(LineNo: Integer)
    begin
        PendingLineNo := LineNo;
    end;

    procedure PendingLine(): Integer
    begin
        exit(PendingLineNo);
    end;
}

page 70000 "TP RT DirectMod"
{
    PageType = Worksheet;
    SourceTable = "TP RT Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity) { ApplicationArea = All; Editable = IsOrderRow; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Row: Record "TP RT Row";
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.AddRow(Rec."Line No.", Rec.Quantity);
        if Row.Get(Rec."Line No." + 200) then begin
            Row.Quantity += 1000;
            Row.Modify();
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C', Rec."Line No.");
    end;

    var
        TriggerLog: Codeunit "TP RT Log";
        IsOrderRow: Boolean;
}

page 70001 "TP RT RunIdMod"
{
    PageType = Worksheet;
    SourceTable = "TP RT Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity) { ApplicationArea = All; Editable = IsOrderRow; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Row: Record "TP RT Row";
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.AddRow(Rec."Line No.", Rec.Quantity);
        Row := Rec;
        Codeunit.Run(Codeunit::"TP RT Bump", Row);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C', Rec."Line No.");
    end;

    var
        TriggerLog: Codeunit "TP RT Log";
        IsOrderRow: Boolean;
}

page 70002 "TP RT RunInstMod"
{
    PageType = Worksheet;
    SourceTable = "TP RT Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity) { ApplicationArea = All; Editable = IsOrderRow; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Row: Record "TP RT Row";
        Bump: Codeunit "TP RT Bump";
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.AddRow(Rec."Line No.", Rec.Quantity);
        Row := Rec;
        Bump.Run(Row);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C', Rec."Line No.");
    end;

    var
        TriggerLog: Codeunit "TP RT Log";
        IsOrderRow: Boolean;
}

page 70003 "TP RT RunIdDelAll"
{
    PageType = Worksheet;
    SourceTable = "TP RT Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity) { ApplicationArea = All; Editable = IsOrderRow; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.AddRow(Rec."Line No.", Rec.Quantity);
        if Rec."Line No." = 10 then
            Codeunit.Run(Codeunit::"TP RT Drop Later");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C', Rec."Line No.");
    end;

    var
        TriggerLog: Codeunit "TP RT Log";
        IsOrderRow: Boolean;
}

page 70004 "TP RT RunIdWipe"
{
    PageType = Worksheet;
    SourceTable = "TP RT Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity) { ApplicationArea = All; Editable = IsOrderRow; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.AddRow(Rec."Line No.", Rec.Quantity);
        if Rec."Line No." = 10 then
            Codeunit.Run(Codeunit::"TP RT Wipe");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C', Rec."Line No.");
    end;

    var
        TriggerLog: Codeunit "TP RT Log";
        IsOrderRow: Boolean;
}

page 70005 "TP RT ValidateMod"
{
    PageType = Worksheet;
    SourceTable = "TP RT Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity) { ApplicationArea = All; Editable = IsOrderRow; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.AddRow(Rec."Line No.", Rec.Quantity);
        Rec.Validate(Chain, Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C', Rec."Line No.");
    end;

    var
        TriggerLog: Codeunit "TP RT Log";
        IsOrderRow: Boolean;
}

page 70007 "TP RT TruncLater"
{
    PageType = Worksheet;
    SourceTable = "TP RT Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity) { ApplicationArea = All; Editable = IsOrderRow; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Row: Record "TP RT Row";
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.AddRow(Rec."Line No.", Rec.Quantity);
        if Rec."Line No." = 10 then begin
            Row.SetRange("Line No.", 250, 280);
            Row.Truncate();
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C', Rec."Line No.");
    end;

    var
        TriggerLog: Codeunit "TP RT Log";
        IsOrderRow: Boolean;
}

page 70008 "TP RT TruncAll"
{
    PageType = Worksheet;
    SourceTable = "TP RT Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity) { ApplicationArea = All; Editable = IsOrderRow; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Row: Record "TP RT Row";
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.AddRow(Rec."Line No.", Rec.Quantity);
        if Rec."Line No." = 10 then
            Row.Truncate();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C', Rec."Line No.");
    end;

    var
        TriggerLog: Codeunit "TP RT Log";
        IsOrderRow: Boolean;
}

page 70010 "TP RT Actions"
{
    PageType = Worksheet;
    SourceTable = "TP RT Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity) { ApplicationArea = All; Editable = IsOrderRow; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(InsertRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    InsertPending();
                end;
            }
            action(InsertRowUpdate)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    InsertPending();
                    CurrPage.Update(false);
                end;
            }
            action(FlipEdit)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    IsOrderRow := not IsOrderRow;
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        IsOrderRow := Rec.Kind = Rec.Kind::Order;
        TriggerLog.AddRow(Rec."Line No.", Rec.Quantity);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        TriggerLog.Add('C', Rec."Line No.");
    end;

    local procedure InsertPending()
    var
        Row: Record "TP RT Row";
    begin
        Row.AddRow(TriggerLog.PendingLine(), 2);
    end;

    var
        TriggerLog: Codeunit "TP RT Log";
        IsOrderRow: Boolean;
}

codeunit 70026 "TP RT Trigger Writes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        TriggerLog: Codeunit "TP RT Log";

    local procedure Initialize(RowCount: Integer)
    var
        Row: Record "TP RT Row";
        i: Integer;
    begin
        Clear(Observer);
        Row.DeleteAll();
        for i := 1 to RowCount do
            Row.AddRow(10 * i, i);
        TriggerLog.Reset();
    end;

    // The value of the step, the triggers it ran and the table state after it.
    local procedure Observe(Step: Text; Result: Text)
    var
        State: Codeunit "TP RT State";
    begin
        Observer.Observe(Step, Result);
        Observer.Observe(Step + ' log', TriggerLog.Take());
        Observer.Observe(Step + ' tables', State.Digest());
    end;

    [Test]
    procedure DirectMod30_OpenLast()
    var
        P: TestPage "TP RT DirectMod";
    begin
        Initialize(30);
        P.OpenEdit();
        Observe('open', Format(true, 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        P.Close();
        Observer.Expect('open', 'true|10/1');
        Observer.Expect('open log', 'n=34 R10-200;R10;R200;W210-300;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 30 changed [210=4021,220=1022,230=1023,240=1024,250=1025,260=1026,270=1027,280=1028,290=1029,300=1030,]');
        Observer.Expect('last', 'true|300/1030');
        Observer.Expect('last log', 'n=2 W300;W300;C300;');
        Observer.Expect('last tables', 'rows 30 changed [210=4021,220=1022,230=1023,240=1024,250=1025,260=1026,270=1027,280=1028,290=1029,300=1030,]');
        Observer.Verify();
    end;

    [Test]
    procedure DirectMod60_OpenLast()
    var
        P: TestPage "TP RT DirectMod";
    begin
        Initialize(60);
        P.OpenEdit();
        Observe('open', Format(true, 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        P.Close();
        Observer.Expect('open', 'true|10/1');
        Observer.Expect('open log', 'n=44 R10-200;R10;R200;W210-400;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 60 changed [210=4021,220=1022,230=1023,240=1024,250=1025,260=1026,270=1027,280=1028,290=1029,300=1030,310=1031,320=1032,330=1033,340=1034,350=1035,360=1036,370=1037,380=1038,390=1039,400=2040,410=1041,420=1042,430=1043,440=1044,450=1045,460=1046,470=1047,480=1048,490=1049,500=1050,510=1051,520=1052,530=1053,540=1054,550=1055,560=1056,570=1057,580=1058,590=1059,600=1060,]');
        Observer.Expect('last', 'true|600/2060');
        Observer.Expect('last log', 'n=22 W400-600;W600;C600;');
        Observer.Expect('last tables', 'rows 60 changed [210=4021,220=1022,230=1023,240=1024,250=1025,260=1026,270=1027,280=1028,290=1029,300=1030,310=1031,320=1032,330=1033,340=1034,350=1035,360=1036,370=1037,380=1038,390=1039,400=2040,410=1041,420=1042,430=1043,440=1044,450=1045,460=1046,470=1047,480=1048,490=1049,500=1050,510=1051,520=1052,530=1053,540=1054,550=1055,560=1056,570=1057,580=1058,590=1059,600=2060,]');
        Observer.Verify();
    end;

    [Test]
    procedure RunIdMod30_OpenLast()
    var
        P: TestPage "TP RT RunIdMod";
    begin
        Initialize(30);
        P.OpenEdit();
        Observe('open', Format(true, 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        P.Close();
        Observer.Expect('open', 'true|10/1');
        Observer.Expect('open log', 'n=34 R10-200;R10;R200;W210-300;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 30 changed [210=4021,220=1022,230=1023,240=1024,250=1025,260=1026,270=1027,280=1028,290=1029,300=1030,]');
        Observer.Expect('last', 'true|300/1030');
        Observer.Expect('last log', 'n=2 W300;W300;C300;');
        Observer.Expect('last tables', 'rows 30 changed [210=4021,220=1022,230=1023,240=1024,250=1025,260=1026,270=1027,280=1028,290=1029,300=1030,]');
        Observer.Verify();
    end;

    [Test]
    procedure RunIdMod60_OpenLast()
    var
        P: TestPage "TP RT RunIdMod";
    begin
        Initialize(60);
        P.OpenEdit();
        Observe('open', Format(true, 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        P.Close();
        Observer.Expect('open', 'true|10/1');
        Observer.Expect('open log', 'n=44 R10-200;R10;R200;W210-400;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 60 changed [210=4021,220=1022,230=1023,240=1024,250=1025,260=1026,270=1027,280=1028,290=1029,300=1030,310=1031,320=1032,330=1033,340=1034,350=1035,360=1036,370=1037,380=1038,390=1039,400=2040,410=1041,420=1042,430=1043,440=1044,450=1045,460=1046,470=1047,480=1048,490=1049,500=1050,510=1051,520=1052,530=1053,540=1054,550=1055,560=1056,570=1057,580=1058,590=1059,600=1060,]');
        Observer.Expect('last', 'true|600/2060');
        Observer.Expect('last log', 'n=22 W400-600;W600;C600;');
        Observer.Expect('last tables', 'rows 60 changed [210=4021,220=1022,230=1023,240=1024,250=1025,260=1026,270=1027,280=1028,290=1029,300=1030,310=1031,320=1032,330=1033,340=1034,350=1035,360=1036,370=1037,380=1038,390=1039,400=2040,410=1041,420=1042,430=1043,440=1044,450=1045,460=1046,470=1047,480=1048,490=1049,500=1050,510=1051,520=1052,530=1053,540=1054,550=1055,560=1056,570=1057,580=1058,590=1059,600=2060,]');
        Observer.Verify();
    end;

    [Test]
    procedure RunInstMod30_OpenLast()
    var
        P: TestPage "TP RT RunInstMod";
    begin
        Initialize(30);
        P.OpenEdit();
        Observe('open', Format(true, 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        P.Close();
        Observer.Expect('open', 'true|10/1');
        Observer.Expect('open log', 'n=34 R10-200;R10;R200;W210-300;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 30 changed [210=4021,220=1022,230=1023,240=1024,250=1025,260=1026,270=1027,280=1028,290=1029,300=1030,]');
        Observer.Expect('last', 'true|300/1030');
        Observer.Expect('last log', 'n=2 W300;W300;C300;');
        Observer.Expect('last tables', 'rows 30 changed [210=4021,220=1022,230=1023,240=1024,250=1025,260=1026,270=1027,280=1028,290=1029,300=1030,]');
        Observer.Verify();
    end;

    [Test]
    procedure RunInstMod60_OpenLast()
    var
        P: TestPage "TP RT RunInstMod";
    begin
        Initialize(60);
        P.OpenEdit();
        Observe('open', Format(true, 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        P.Close();
        Observer.Expect('open', 'true|10/1');
        Observer.Expect('open log', 'n=44 R10-200;R10;R200;W210-400;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 60 changed [210=4021,220=1022,230=1023,240=1024,250=1025,260=1026,270=1027,280=1028,290=1029,300=1030,310=1031,320=1032,330=1033,340=1034,350=1035,360=1036,370=1037,380=1038,390=1039,400=2040,410=1041,420=1042,430=1043,440=1044,450=1045,460=1046,470=1047,480=1048,490=1049,500=1050,510=1051,520=1052,530=1053,540=1054,550=1055,560=1056,570=1057,580=1058,590=1059,600=1060,]');
        Observer.Expect('last', 'true|600/2060');
        Observer.Expect('last log', 'n=22 W400-600;W600;C600;');
        Observer.Expect('last tables', 'rows 60 changed [210=4021,220=1022,230=1023,240=1024,250=1025,260=1026,270=1027,280=1028,290=1029,300=1030,310=1031,320=1032,330=1033,340=1034,350=1035,360=1036,370=1037,380=1038,390=1039,400=2040,410=1041,420=1042,430=1043,440=1044,450=1045,460=1046,470=1047,480=1048,490=1049,500=1050,510=1051,520=1052,530=1053,540=1054,550=1055,560=1056,570=1057,580=1058,590=1059,600=2060,]');
        Observer.Verify();
    end;

    [Test]
    procedure RunIdDelAll30_OpenLast()
    var
        P: TestPage "TP RT RunIdDelAll";
    begin
        Initialize(30);
        P.OpenEdit();
        Observe('open', Format(true, 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        P.Close();
        Observer.Expect('open', 'true|10/1');
        Observer.Expect('open log', 'n=30 R10-200;R10;R200-240;R290-300;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 26 changed []');
        Observer.Expect('last', 'true|300/30');
        Observer.Expect('last log', 'n=2 R300;R300;C300;');
        Observer.Expect('last tables', 'rows 26 changed []');
        Observer.Verify();
    end;

    [Test]
    procedure RunIdDelAll60_OpenLast()
    var
        P: TestPage "TP RT RunIdDelAll";
    begin
        Initialize(60);
        P.OpenEdit();
        Observe('open', Format(true, 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        P.Close();
        Observer.Expect('open', 'true|10/1');
        Observer.Expect('open log', 'n=44 R10-200;R10;R200-240;R290-440;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 56 changed []');
        Observer.Expect('last', 'true|600/60');
        Observer.Expect('last log', 'n=18 R440-600;R600;C600;');
        Observer.Expect('last tables', 'rows 56 changed []');
        Observer.Verify();
    end;

    [Test]
    procedure RunIdWipe30_OpenLast()
    var
        P: TestPage "TP RT RunIdWipe";
    begin
        Initialize(30);
        P.OpenEdit();
        Observe('open', Format(true, 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        P.Close();
#if BC29PLUS // BC 29 still shows the first row after the trigger deleted every row; 27.5 and 28.5 show an empty page
        Observer.Expect('open', 'true|10/1');
#else
        Observer.Expect('open', 'true|/');
#endif
        Observer.Expect('open log', 'n=1 R10;');
        Observer.Expect('open tables', 'rows 0 changed []');
#if BC29PLUS
        Observer.Expect('last', 'true|10/1');
#else
        Observer.Expect('last', 'false|/');
#endif
        Observer.Expect('last log', 'n=0 ');
        Observer.Expect('last tables', 'rows 0 changed []');
        Observer.Verify();
    end;

    [Test]
    procedure RunIdWipe60_OpenLast()
    var
        P: TestPage "TP RT RunIdWipe";
    begin
        Initialize(60);
        P.OpenEdit();
        Observe('open', Format(true, 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        P.Close();
#if BC29PLUS // BC 29 still shows the first row after the trigger deleted every row; 27.5 and 28.5 show an empty page
        Observer.Expect('open', 'true|10/1');
#else
        Observer.Expect('open', 'true|/');
#endif
        Observer.Expect('open log', 'n=1 R10;');
        Observer.Expect('open tables', 'rows 0 changed []');
#if BC29PLUS
        Observer.Expect('last', 'true|10/1');
#else
        Observer.Expect('last', 'false|/');
#endif
        Observer.Expect('last log', 'n=0 ');
        Observer.Expect('last tables', 'rows 0 changed []');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateMod30_OpenLast()
    var
        P: TestPage "TP RT ValidateMod";
    begin
        Initialize(30);
        P.OpenEdit();
        Observe('open', Format(true, 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        P.Close();
        Observer.Expect('open', 'true|10/1');
        Observer.Expect('open log', 'n=34 R10-200;R10;R200;W210-300;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 30 changed [210=4021,220=1022,230=1023,240=1024,250=1025,260=1026,270=1027,280=1028,290=1029,300=1030,]');
        Observer.Expect('last', 'true|300/1030');
        Observer.Expect('last log', 'n=2 W300;W300;C300;');
        Observer.Expect('last tables', 'rows 30 changed [210=4021,220=1022,230=1023,240=1024,250=1025,260=1026,270=1027,280=1028,290=1029,300=1030,]');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateMod60_OpenLast()
    var
        P: TestPage "TP RT ValidateMod";
    begin
        Initialize(60);
        P.OpenEdit();
        Observe('open', Format(true, 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        P.Close();
        Observer.Expect('open', 'true|10/1');
        Observer.Expect('open log', 'n=44 R10-200;R10;R200;W210-400;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 60 changed [210=4021,220=1022,230=1023,240=1024,250=1025,260=1026,270=1027,280=1028,290=1029,300=1030,310=1031,320=1032,330=1033,340=1034,350=1035,360=1036,370=1037,380=1038,390=1039,400=2040,410=1041,420=1042,430=1043,440=1044,450=1045,460=1046,470=1047,480=1048,490=1049,500=1050,510=1051,520=1052,530=1053,540=1054,550=1055,560=1056,570=1057,580=1058,590=1059,600=1060,]');
        Observer.Expect('last', 'true|600/2060');
        Observer.Expect('last log', 'n=22 W400-600;W600;C600;');
        Observer.Expect('last tables', 'rows 60 changed [210=4021,220=1022,230=1023,240=1024,250=1025,260=1026,270=1027,280=1028,290=1029,300=1030,310=1031,320=1032,330=1033,340=1034,350=1035,360=1036,370=1037,380=1038,390=1039,400=2040,410=1041,420=1042,430=1043,440=1044,450=1045,460=1046,470=1047,480=1048,490=1049,500=1050,510=1051,520=1052,530=1053,540=1054,550=1055,560=1056,570=1057,580=1058,590=1059,600=2060,]');
        Observer.Verify();
    end;

    [Test]
    procedure TruncLater30_OpenLast()
    var
        P: TestPage "TP RT TruncLater";
    begin
        Initialize(30);
        P.OpenEdit();
        Observe('open', Format(true, 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        P.Close();
        Observer.Expect('open', 'true|10/1');
        Observer.Expect('open log', 'n=30 R10-200;R10;R200-240;R290-300;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 26 changed []');
        Observer.Expect('last', 'true|300/30');
        Observer.Expect('last log', 'n=2 R300;R300;C300;');
        Observer.Expect('last tables', 'rows 26 changed []');
        Observer.Verify();
    end;

    [Test]
    procedure TruncLater60_OpenLast()
    var
        P: TestPage "TP RT TruncLater";
    begin
        Initialize(60);
        P.OpenEdit();
        Observe('open', Format(true, 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        P.Close();
        Observer.Expect('open', 'true|10/1');
        Observer.Expect('open log', 'n=44 R10-200;R10;R200-240;R290-440;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 56 changed []');
        Observer.Expect('last', 'true|600/60');
        Observer.Expect('last log', 'n=18 R440-600;R600;C600;');
        Observer.Expect('last tables', 'rows 56 changed []');
        Observer.Verify();
    end;

    [Test]
    procedure TruncAll30_OpenLast()
    var
        P: TestPage "TP RT TruncAll";
    begin
        Initialize(30);
        P.OpenEdit();
        Observe('open', Format(true, 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        P.Close();
#if BC29PLUS // BC 29 still shows the first row after the trigger deleted every row; 27.5 and 28.5 show an empty page
        Observer.Expect('open', 'true|10/1');
#else
        Observer.Expect('open', 'true|/');
#endif
        Observer.Expect('open log', 'n=1 R10;');
        Observer.Expect('open tables', 'rows 0 changed []');
#if BC29PLUS
        Observer.Expect('last', 'true|10/1');
#else
        Observer.Expect('last', 'false|/');
#endif
        Observer.Expect('last log', 'n=0 ');
        Observer.Expect('last tables', 'rows 0 changed []');
        Observer.Verify();
    end;

    [Test]
    procedure TruncAll60_OpenLast()
    var
        P: TestPage "TP RT TruncAll";
    begin
        Initialize(60);
        P.OpenEdit();
        Observe('open', Format(true, 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value() + '/' + P.QtyCtl.Value());
        P.Close();
#if BC29PLUS // BC 29 still shows the first row after the trigger deleted every row; 27.5 and 28.5 show an empty page
        Observer.Expect('open', 'true|10/1');
#else
        Observer.Expect('open', 'true|/');
#endif
        Observer.Expect('open log', 'n=1 R10;');
        Observer.Expect('open tables', 'rows 0 changed []');
#if BC29PLUS
        Observer.Expect('last', 'true|10/1');
#else
        Observer.Expect('last', 'false|/');
#endif
        Observer.Expect('last log', 'n=0 ');
        Observer.Expect('last tables', 'rows 0 changed []');
        Observer.Verify();
    end;

    [Test]
    procedure Act60_block_ins()
    var
        P: TestPage "TP RT Actions";
    begin
        Initialize(60);
        TriggerLog.SetPendingLineNo(5);
        P.OpenEdit();
        Observe('open', P.LineCtl.Value());
        P.GoToKey(390);
        P.Next();
        Observe('block', P.LineCtl.Value());
        P.First();
        Observe('before', P.LineCtl.Value());
        P.InsertRow.Invoke();
        Observe('action', P.LineCtl.Value());
        Observe('gotokey5', Format(P.GoToKey(5), 0, 9) + '|' + P.LineCtl.Value());
        Observe('first', Format(P.First(), 0, 9) + '|' + P.LineCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value());
        P.Close();
        Observer.Expect('open', '10');
        Observer.Expect('open log', 'n=44 R10-200;R10;R200-400;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 60 changed []');
        Observer.Expect('block', '400');
        Observer.Expect('block log', 'n=99 R20;R20;C20;R30;R30;C30;R40;R40;C40;R50;R50;C50;R60;R60;C60;R70;R70;C70;R80;R80;C80;R90;R90;C90;R100;R100;C100;R110;R110;C110;R120;R120;C120;R130;R130;C130;R140;R140;C140;R150;R150;C150;R160;R160;C160;R170;R170;C170;R180;R180;C180;R190;R190;C190;R200;R200;C200;R210;R210;C210;R220;R220;C220;R230;R230;C230;R240;R240;C240;R250;R250;C250;R260;R260;C260;R270;R270;C270;R280;R280;C280;R290;R290;C290;R300;R300;C300;R310;R310;C310;R320;R320;C320;R330;R330;C330;R340;R340;C340;R350;R350;C350;R360;R360;C360;R370;R370;C370;R380;R380;C380;R390;R390;C390;R400-600;R400;R400;C400;');
        Observer.Expect('block tables', 'rows 60 changed []');
        Observer.Expect('before', '10');
        Observer.Expect('before log', 'n=2 R10;R10;C10;');
        Observer.Expect('before tables', 'rows 60 changed []');
        Observer.Expect('action', '10');
        Observer.Expect('action log', 'n=48 R10;R10;R10-200;R10;R5;R10;R200-400;R10;R10;C10;');
        Observer.Expect('action tables', 'rows 61 changed []');
        Observer.Expect('gotokey5', 'true|5');
        Observer.Expect('gotokey5 log', 'n=2 R5;R5;C5;');
        Observer.Expect('gotokey5 tables', 'rows 61 changed []');
        Observer.Expect('first', 'true|5');
        Observer.Expect('first log', 'n=0 ');
        Observer.Expect('first tables', 'rows 61 changed []');
        Observer.Expect('last', 'true|600');
        Observer.Expect('last log', 'n=22 R400-600;R600;C600;');
        Observer.Expect('last tables', 'rows 61 changed []');
        Observer.Verify();
    end;

    [Test]
    procedure Act60_block_flip()
    var
        P: TestPage "TP RT Actions";
    begin
        Initialize(60);
        TriggerLog.SetPendingLineNo(5);
        P.OpenEdit();
        Observe('open', P.LineCtl.Value());
        P.GoToKey(390);
        P.Next();
        Observe('block', P.LineCtl.Value());
        P.First();
        Observe('before', P.LineCtl.Value());
        P.FlipEdit.Invoke();
        Observe('action', P.LineCtl.Value());
        Observe('editable', Format(P.QtyCtl.Editable(), 0, 9));
        Observe('first', Format(P.First(), 0, 9) + '|' + P.LineCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value());
        P.Close();
        Observer.Expect('open', '10');
        Observer.Expect('open log', 'n=44 R10-200;R10;R200-400;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 60 changed []');
        Observer.Expect('block', '400');
        Observer.Expect('block log', 'n=99 R20;R20;C20;R30;R30;C30;R40;R40;C40;R50;R50;C50;R60;R60;C60;R70;R70;C70;R80;R80;C80;R90;R90;C90;R100;R100;C100;R110;R110;C110;R120;R120;C120;R130;R130;C130;R140;R140;C140;R150;R150;C150;R160;R160;C160;R170;R170;C170;R180;R180;C180;R190;R190;C190;R200;R200;C200;R210;R210;C210;R220;R220;C220;R230;R230;C230;R240;R240;C240;R250;R250;C250;R260;R260;C260;R270;R270;C270;R280;R280;C280;R290;R290;C290;R300;R300;C300;R310;R310;C310;R320;R320;C320;R330;R330;C330;R340;R340;C340;R350;R350;C350;R360;R360;C360;R370;R370;C370;R380;R380;C380;R390;R390;C390;R400-600;R400;R400;C400;');
        Observer.Expect('block tables', 'rows 60 changed []');
        Observer.Expect('before', '10');
        Observer.Expect('before log', 'n=2 R10;R10;C10;');
        Observer.Expect('before tables', 'rows 60 changed []');
        Observer.Expect('action', '10');
        Observer.Expect('action log', 'n=46 R10;R10;R10-200;R10;R200-400;R10;R10;C10;');
        Observer.Expect('action tables', 'rows 60 changed []');
        Observer.Expect('editable', 'false');
        Observer.Expect('editable log', 'n=0 ');
        Observer.Expect('editable tables', 'rows 60 changed []');
        Observer.Expect('first', 'true|10');
        Observer.Expect('first log', 'n=0 ');
        Observer.Expect('first tables', 'rows 60 changed []');
        Observer.Expect('last', 'true|600');
        Observer.Expect('last log', 'n=22 R400-600;R600;C600;');
        Observer.Expect('last tables', 'rows 60 changed []');
        Observer.Verify();
    end;

    [Test]
    procedure Act60_block_insupd()
    var
        P: TestPage "TP RT Actions";
    begin
        Initialize(60);
        TriggerLog.SetPendingLineNo(5);
        P.OpenEdit();
        Observe('open', P.LineCtl.Value());
        P.GoToKey(390);
        P.Next();
        Observe('block', P.LineCtl.Value());
        P.First();
        Observe('before', P.LineCtl.Value());
        P.InsertRowUpdate.Invoke();
        Observe('action', P.LineCtl.Value());
        Observe('gotokey5', Format(P.GoToKey(5), 0, 9) + '|' + P.LineCtl.Value());
        Observe('first', Format(P.First(), 0, 9) + '|' + P.LineCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value());
        P.Close();
        Observer.Expect('open', '10');
        Observer.Expect('open log', 'n=44 R10-200;R10;R200-400;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 60 changed []');
        Observer.Expect('block', '400');
        Observer.Expect('block log', 'n=99 R20;R20;C20;R30;R30;C30;R40;R40;C40;R50;R50;C50;R60;R60;C60;R70;R70;C70;R80;R80;C80;R90;R90;C90;R100;R100;C100;R110;R110;C110;R120;R120;C120;R130;R130;C130;R140;R140;C140;R150;R150;C150;R160;R160;C160;R170;R170;C170;R180;R180;C180;R190;R190;C190;R200;R200;C200;R210;R210;C210;R220;R220;C220;R230;R230;C230;R240;R240;C240;R250;R250;C250;R260;R260;C260;R270;R270;C270;R280;R280;C280;R290;R290;C290;R300;R300;C300;R310;R310;C310;R320;R320;C320;R330;R330;C330;R340;R340;C340;R350;R350;C350;R360;R360;C360;R370;R370;C370;R380;R380;C380;R390;R390;C390;R400-600;R400;R400;C400;');
        Observer.Expect('block tables', 'rows 60 changed []');
        Observer.Expect('before', '10');
        Observer.Expect('before log', 'n=2 R10;R10;C10;');
        Observer.Expect('before tables', 'rows 60 changed []');
        Observer.Expect('action', '10');
        Observer.Expect('action log', 'n=48 R10;R10;R10-200;R10;R5;R10;R200-400;R10;R10;C10;');
        Observer.Expect('action tables', 'rows 61 changed []');
        Observer.Expect('gotokey5', 'true|5');
        Observer.Expect('gotokey5 log', 'n=2 R5;R5;C5;');
        Observer.Expect('gotokey5 tables', 'rows 61 changed []');
        Observer.Expect('first', 'true|5');
        Observer.Expect('first log', 'n=0 ');
        Observer.Expect('first tables', 'rows 61 changed []');
        Observer.Expect('last', 'true|600');
        Observer.Expect('last log', 'n=22 R400-600;R600;C600;');
        Observer.Expect('last tables', 'rows 61 changed []');
        Observer.Verify();
    end;

    [Test]
    procedure Act60_last_ins()
    var
        P: TestPage "TP RT Actions";
    begin
        Initialize(60);
        TriggerLog.SetPendingLineNo(5);
        P.OpenEdit();
        Observe('open', P.LineCtl.Value());
        P.Last();
        Observe('lastfirst', P.LineCtl.Value());
        P.First();
        Observe('before', P.LineCtl.Value());
        P.InsertRow.Invoke();
        Observe('action', P.LineCtl.Value());
        Observe('gotokey5', Format(P.GoToKey(5), 0, 9) + '|' + P.LineCtl.Value());
        Observe('first', Format(P.First(), 0, 9) + '|' + P.LineCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value());
        P.Close();
        Observer.Expect('open', '10');
        Observer.Expect('open log', 'n=44 R10-200;R10;R200-400;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 60 changed []');
        Observer.Expect('lastfirst', '600');
        Observer.Expect('lastfirst log', 'n=22 R400-600;R600;C600;');
        Observer.Expect('lastfirst tables', 'rows 60 changed []');
        Observer.Expect('before', '10');
        Observer.Expect('before log', 'n=2 R10;R10;C10;');
        Observer.Expect('before tables', 'rows 60 changed []');
        Observer.Expect('action', '10');
        Observer.Expect('action log', 'n=48 R10;R10;R10-200;R10;R5;R10;R200-400;R10;R10;C10;');
        Observer.Expect('action tables', 'rows 61 changed []');
        Observer.Expect('gotokey5', 'true|5');
        Observer.Expect('gotokey5 log', 'n=2 R5;R5;C5;');
        Observer.Expect('gotokey5 tables', 'rows 61 changed []');
        Observer.Expect('first', 'true|5');
        Observer.Expect('first log', 'n=0 ');
        Observer.Expect('first tables', 'rows 61 changed []');
        Observer.Expect('last', 'true|600');
        Observer.Expect('last log', 'n=22 R400-600;R600;C600;');
        Observer.Expect('last tables', 'rows 61 changed []');
        Observer.Verify();
    end;

    [Test]
    procedure Act60_last_flip()
    var
        P: TestPage "TP RT Actions";
    begin
        Initialize(60);
        TriggerLog.SetPendingLineNo(5);
        P.OpenEdit();
        Observe('open', P.LineCtl.Value());
        P.Last();
        Observe('lastfirst', P.LineCtl.Value());
        P.First();
        Observe('before', P.LineCtl.Value());
        P.FlipEdit.Invoke();
        Observe('action', P.LineCtl.Value());
        Observe('editable', Format(P.QtyCtl.Editable(), 0, 9));
        Observe('first', Format(P.First(), 0, 9) + '|' + P.LineCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value());
        P.Close();
        Observer.Expect('open', '10');
        Observer.Expect('open log', 'n=44 R10-200;R10;R200-400;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 60 changed []');
        Observer.Expect('lastfirst', '600');
        Observer.Expect('lastfirst log', 'n=22 R400-600;R600;C600;');
        Observer.Expect('lastfirst tables', 'rows 60 changed []');
        Observer.Expect('before', '10');
        Observer.Expect('before log', 'n=2 R10;R10;C10;');
        Observer.Expect('before tables', 'rows 60 changed []');
        Observer.Expect('action', '10');
        Observer.Expect('action log', 'n=46 R10;R10;R10-200;R10;R200-400;R10;R10;C10;');
        Observer.Expect('action tables', 'rows 60 changed []');
        Observer.Expect('editable', 'false');
        Observer.Expect('editable log', 'n=0 ');
        Observer.Expect('editable tables', 'rows 60 changed []');
        Observer.Expect('first', 'true|10');
        Observer.Expect('first log', 'n=0 ');
        Observer.Expect('first tables', 'rows 60 changed []');
        Observer.Expect('last', 'true|600');
        Observer.Expect('last log', 'n=22 R400-600;R600;C600;');
        Observer.Expect('last tables', 'rows 60 changed []');
        Observer.Verify();
    end;

    [Test]
    procedure Act60_last_insupd()
    var
        P: TestPage "TP RT Actions";
    begin
        Initialize(60);
        TriggerLog.SetPendingLineNo(5);
        P.OpenEdit();
        Observe('open', P.LineCtl.Value());
        P.Last();
        Observe('lastfirst', P.LineCtl.Value());
        P.First();
        Observe('before', P.LineCtl.Value());
        P.InsertRowUpdate.Invoke();
        Observe('action', P.LineCtl.Value());
        Observe('gotokey5', Format(P.GoToKey(5), 0, 9) + '|' + P.LineCtl.Value());
        Observe('first', Format(P.First(), 0, 9) + '|' + P.LineCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value());
        P.Close();
        Observer.Expect('open', '10');
        Observer.Expect('open log', 'n=44 R10-200;R10;R200-400;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 60 changed []');
        Observer.Expect('lastfirst', '600');
        Observer.Expect('lastfirst log', 'n=22 R400-600;R600;C600;');
        Observer.Expect('lastfirst tables', 'rows 60 changed []');
        Observer.Expect('before', '10');
        Observer.Expect('before log', 'n=2 R10;R10;C10;');
        Observer.Expect('before tables', 'rows 60 changed []');
        Observer.Expect('action', '10');
        Observer.Expect('action log', 'n=48 R10;R10;R10-200;R10;R5;R10;R200-400;R10;R10;C10;');
        Observer.Expect('action tables', 'rows 61 changed []');
        Observer.Expect('gotokey5', 'true|5');
        Observer.Expect('gotokey5 log', 'n=2 R5;R5;C5;');
        Observer.Expect('gotokey5 tables', 'rows 61 changed []');
        Observer.Expect('first', 'true|5');
        Observer.Expect('first log', 'n=0 ');
        Observer.Expect('first tables', 'rows 61 changed []');
        Observer.Expect('last', 'true|600');
        Observer.Expect('last log', 'n=22 R400-600;R600;C600;');
        Observer.Expect('last tables', 'rows 61 changed []');
        Observer.Verify();
    end;

    [Test]
    procedure Act99_block_ins()
    var
        P: TestPage "TP RT Actions";
    begin
        Initialize(99);
        TriggerLog.SetPendingLineNo(5);
        P.OpenEdit();
        Observe('open', P.LineCtl.Value());
        P.GoToKey(390);
        P.Next();
        Observe('block', P.LineCtl.Value());
        P.First();
        Observe('before', P.LineCtl.Value());
        P.InsertRow.Invoke();
        Observe('action', P.LineCtl.Value());
        Observe('gotokey5', Format(P.GoToKey(5), 0, 9) + '|' + P.LineCtl.Value());
        Observe('first', Format(P.First(), 0, 9) + '|' + P.LineCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value());
        P.Close();
        Observer.Expect('open', '10');
        Observer.Expect('open log', 'n=44 R10-200;R10;R200-400;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 99 changed []');
        Observer.Expect('block', '400');
        Observer.Expect('block log', 'n=99 R20;R20;C20;R30;R30;C30;R40;R40;C40;R50;R50;C50;R60;R60;C60;R70;R70;C70;R80;R80;C80;R90;R90;C90;R100;R100;C100;R110;R110;C110;R120;R120;C120;R130;R130;C130;R140;R140;C140;R150;R150;C150;R160;R160;C160;R170;R170;C170;R180;R180;C180;R190;R190;C190;R200;R200;C200;R210;R210;C210;R220;R220;C220;R230;R230;C230;R240;R240;C240;R250;R250;C250;R260;R260;C260;R270;R270;C270;R280;R280;C280;R290;R290;C290;R300;R300;C300;R310;R310;C310;R320;R320;C320;R330;R330;C330;R340;R340;C340;R350;R350;C350;R360;R360;C360;R370;R370;C370;R380;R380;C380;R390;R390;C390;R400-600;R400;R400;C400;');
        Observer.Expect('block tables', 'rows 99 changed []');
        Observer.Expect('before', '10');
        Observer.Expect('before log', 'n=2 R10;R10;C10;');
        Observer.Expect('before tables', 'rows 99 changed []');
        Observer.Expect('action', '10');
        Observer.Expect('action log', 'n=48 R10;R10;R10-200;R10;R5;R10;R200-400;R10;R10;C10;');
        Observer.Expect('action tables', 'rows 100 changed []');
        Observer.Expect('gotokey5', 'true|5');
        Observer.Expect('gotokey5 log', 'n=2 R5;R5;C5;');
        Observer.Expect('gotokey5 tables', 'rows 100 changed []');
        Observer.Expect('first', 'true|5');
        Observer.Expect('first log', 'n=0 ');
        Observer.Expect('first tables', 'rows 100 changed []');
        Observer.Expect('last', 'true|990');
        Observer.Expect('last log', 'n=61 R400-990;R990;C990;');
        Observer.Expect('last tables', 'rows 100 changed []');
        Observer.Verify();
    end;

    [Test]
    procedure Act99_block_flip()
    var
        P: TestPage "TP RT Actions";
    begin
        Initialize(99);
        TriggerLog.SetPendingLineNo(5);
        P.OpenEdit();
        Observe('open', P.LineCtl.Value());
        P.GoToKey(390);
        P.Next();
        Observe('block', P.LineCtl.Value());
        P.First();
        Observe('before', P.LineCtl.Value());
        P.FlipEdit.Invoke();
        Observe('action', P.LineCtl.Value());
        Observe('editable', Format(P.QtyCtl.Editable(), 0, 9));
        Observe('first', Format(P.First(), 0, 9) + '|' + P.LineCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value());
        P.Close();
        Observer.Expect('open', '10');
        Observer.Expect('open log', 'n=44 R10-200;R10;R200-400;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 99 changed []');
        Observer.Expect('block', '400');
        Observer.Expect('block log', 'n=99 R20;R20;C20;R30;R30;C30;R40;R40;C40;R50;R50;C50;R60;R60;C60;R70;R70;C70;R80;R80;C80;R90;R90;C90;R100;R100;C100;R110;R110;C110;R120;R120;C120;R130;R130;C130;R140;R140;C140;R150;R150;C150;R160;R160;C160;R170;R170;C170;R180;R180;C180;R190;R190;C190;R200;R200;C200;R210;R210;C210;R220;R220;C220;R230;R230;C230;R240;R240;C240;R250;R250;C250;R260;R260;C260;R270;R270;C270;R280;R280;C280;R290;R290;C290;R300;R300;C300;R310;R310;C310;R320;R320;C320;R330;R330;C330;R340;R340;C340;R350;R350;C350;R360;R360;C360;R370;R370;C370;R380;R380;C380;R390;R390;C390;R400-600;R400;R400;C400;');
        Observer.Expect('block tables', 'rows 99 changed []');
        Observer.Expect('before', '10');
        Observer.Expect('before log', 'n=2 R10;R10;C10;');
        Observer.Expect('before tables', 'rows 99 changed []');
        Observer.Expect('action', '10');
        Observer.Expect('action log', 'n=46 R10;R10;R10-200;R10;R200-400;R10;R10;C10;');
        Observer.Expect('action tables', 'rows 99 changed []');
        Observer.Expect('editable', 'false');
        Observer.Expect('editable log', 'n=0 ');
        Observer.Expect('editable tables', 'rows 99 changed []');
        Observer.Expect('first', 'true|10');
        Observer.Expect('first log', 'n=0 ');
        Observer.Expect('first tables', 'rows 99 changed []');
        Observer.Expect('last', 'true|990');
        Observer.Expect('last log', 'n=61 R400-990;R990;C990;');
        Observer.Expect('last tables', 'rows 99 changed []');
        Observer.Verify();
    end;

    [Test]
    procedure Act99_block_insupd()
    var
        P: TestPage "TP RT Actions";
    begin
        Initialize(99);
        TriggerLog.SetPendingLineNo(5);
        P.OpenEdit();
        Observe('open', P.LineCtl.Value());
        P.GoToKey(390);
        P.Next();
        Observe('block', P.LineCtl.Value());
        P.First();
        Observe('before', P.LineCtl.Value());
        P.InsertRowUpdate.Invoke();
        Observe('action', P.LineCtl.Value());
        Observe('gotokey5', Format(P.GoToKey(5), 0, 9) + '|' + P.LineCtl.Value());
        Observe('first', Format(P.First(), 0, 9) + '|' + P.LineCtl.Value());
        Observe('last', Format(P.Last(), 0, 9) + '|' + P.LineCtl.Value());
        P.Close();
        Observer.Expect('open', '10');
        Observer.Expect('open log', 'n=44 R10-200;R10;R200-400;R10;R10;C10;');
        Observer.Expect('open tables', 'rows 99 changed []');
        Observer.Expect('block', '400');
        Observer.Expect('block log', 'n=99 R20;R20;C20;R30;R30;C30;R40;R40;C40;R50;R50;C50;R60;R60;C60;R70;R70;C70;R80;R80;C80;R90;R90;C90;R100;R100;C100;R110;R110;C110;R120;R120;C120;R130;R130;C130;R140;R140;C140;R150;R150;C150;R160;R160;C160;R170;R170;C170;R180;R180;C180;R190;R190;C190;R200;R200;C200;R210;R210;C210;R220;R220;C220;R230;R230;C230;R240;R240;C240;R250;R250;C250;R260;R260;C260;R270;R270;C270;R280;R280;C280;R290;R290;C290;R300;R300;C300;R310;R310;C310;R320;R320;C320;R330;R330;C330;R340;R340;C340;R350;R350;C350;R360;R360;C360;R370;R370;C370;R380;R380;C380;R390;R390;C390;R400-600;R400;R400;C400;');
        Observer.Expect('block tables', 'rows 99 changed []');
        Observer.Expect('before', '10');
        Observer.Expect('before log', 'n=2 R10;R10;C10;');
        Observer.Expect('before tables', 'rows 99 changed []');
        Observer.Expect('action', '10');
        Observer.Expect('action log', 'n=48 R10;R10;R10-200;R10;R5;R10;R200-400;R10;R10;C10;');
        Observer.Expect('action tables', 'rows 100 changed []');
        Observer.Expect('gotokey5', 'true|5');
        Observer.Expect('gotokey5 log', 'n=2 R5;R5;C5;');
        Observer.Expect('gotokey5 tables', 'rows 100 changed []');
        Observer.Expect('first', 'true|5');
        Observer.Expect('first log', 'n=0 ');
        Observer.Expect('first tables', 'rows 100 changed []');
        Observer.Expect('last', 'true|990');
        Observer.Expect('last log', 'n=61 R400-990;R990;C990;');
        Observer.Expect('last tables', 'rows 100 changed []');
        Observer.Verify();
    end;
}
