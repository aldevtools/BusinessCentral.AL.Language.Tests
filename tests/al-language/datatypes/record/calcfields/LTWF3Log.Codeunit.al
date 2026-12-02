// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 96232-96238 (LT WF3 *)
// local object: the page's Editable/ModifyAllowed shape and the table's lookup FlowField are what the test checks, and the action's code commits
// Probe: from al-runner issue 7193 (sibling of R7114EditableBlobAction.al, with a FlowField instead of a Blob): an editable List and an editable
//   Card over a table with a lookup FlowField and a FlowFilter. An action runs Rec.CalcFields(FlowField) (or sets a FlowFilter on Rec), then calls
//   a codeunit that Gets the same row into its own record variable, sets Link Code and runs Modify(true), without and with a Commit; contrast: the
//   same action without the CalcFields. Observed: the stored Link Code after the action and after Close, the log of the page's OnModifyRecord
//   (P.MODR) and the table's OnModify (T.MOD), and what the page shows after the action.
// Facts (BC 27.5, 28.5 and 29.0 alike): an action that runs Rec.CalcFields on a lookup FlowField, or sets a FlowFilter on Rec, and then changes the
//   row through its own record variable leaves Rec as no change for the page, on the List and the Card, with and without a Commit: the stored Link
//   Code stays L1, the log holds only the table's OnModify (T.MOD(L1)), the page runs no OnModifyRecord and saves nothing after the action or at
//   Close, and it shows Link Code L1 with Head Status Certified after the action. The same action without CalcFields behaves the same.
// BC versions: 27+ (tested by the corpus CI matrix)

table 96232 "LT WF3 Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Status; Option) { OptionMembers = Open,Certified; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 96233 "LT WF3 Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Head No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; "Link Code"; Code[20]) { }
        field(4; "Head Status"; Option)
        {
            OptionMembers = Open,Certified;
            FieldClass = FlowField;
            CalcFormula = lookup("LT WF3 Head".Status where("No." = field("Head No.")));
        }
        field(5; "Head Filter"; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; "Head No.", "Line No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "LT WF3 Log";
    begin
        Log.Add('T.MOD(' + "Link Code" + ')');
    end;
}

codeunit 96234 "LT WF3 Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        if Entries <> '' then
            Entries += ';';
        Entries += Entry;
    end;

    procedure Reset()
    begin
        Entries := '';
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;
}

codeunit 96235 "LT WF3 Line Mgt"
{
    procedure SetLinkCode(HeadNo: Code[20]; LineNo: Integer; DoCommit: Boolean)
    var
        Line: Record "LT WF3 Line";
    begin
        Line.Get(HeadNo, LineNo);
        Line."Link Code" := 'L1';
        Line.Modify(true);
        if DoCommit then
            Commit();
    end;
}

page 96236 "LT WF3 List"
{
    PageType = List;
    SourceTable = "LT WF3 Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Head No."; Rec."Head No.") { ApplicationArea = All; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field("Link Code"; Rec."Link Code") { ApplicationArea = All; }
                field("Head Status"; Rec."Head Status") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(StampAfterCalcFields)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Mgt: Codeunit "LT WF3 Line Mgt";
                begin
                    Rec.CalcFields("Head Status");
                    Mgt.SetLinkCode(Rec."Head No.", Rec."Line No.", false);
                end;
            }
            action(StampAfterCalcFieldsCommit)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Mgt: Codeunit "LT WF3 Line Mgt";
                begin
                    Rec.CalcFields("Head Status");
                    Mgt.SetLinkCode(Rec."Head No.", Rec."Line No.", true);
                end;
            }
            action(StampAfterFlowFilter)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Mgt: Codeunit "LT WF3 Line Mgt";
                begin
                    Rec.SetRange("Head Filter", 'H1');
                    Mgt.SetLinkCode(Rec."Head No.", Rec."Line No.", false);
                end;
            }
            action(StampOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Mgt: Codeunit "LT WF3 Line Mgt";
                begin
                    
                    Mgt.SetLinkCode(Rec."Head No.", Rec."Line No.", false);
                end;
            }
            action(StampOnlyCommit)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Mgt: Codeunit "LT WF3 Line Mgt";
                begin
                    
                    Mgt.SetLinkCode(Rec."Head No.", Rec."Line No.", true);
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT WF3 Log";
    begin
        Log.Add('P.MODR(' + Rec."Link Code" + ')');
        exit(true);
    end;
}

page 96237 "LT WF3 Card"
{
    PageType = Card;
    SourceTable = "LT WF3 Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Head No."; Rec."Head No.") { ApplicationArea = All; }
            field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            field("Link Code"; Rec."Link Code") { ApplicationArea = All; }
            field("Head Status"; Rec."Head Status") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(StampAfterCalcFields)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Mgt: Codeunit "LT WF3 Line Mgt";
                begin
                    Rec.CalcFields("Head Status");
                    Mgt.SetLinkCode(Rec."Head No.", Rec."Line No.", false);
                end;
            }
            action(StampAfterCalcFieldsCommit)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Mgt: Codeunit "LT WF3 Line Mgt";
                begin
                    Rec.CalcFields("Head Status");
                    Mgt.SetLinkCode(Rec."Head No.", Rec."Line No.", true);
                end;
            }
            action(StampAfterFlowFilter)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Mgt: Codeunit "LT WF3 Line Mgt";
                begin
                    Rec.SetRange("Head Filter", 'H1');
                    Mgt.SetLinkCode(Rec."Head No.", Rec."Line No.", false);
                end;
            }
            action(StampOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Mgt: Codeunit "LT WF3 Line Mgt";
                begin
                    
                    Mgt.SetLinkCode(Rec."Head No.", Rec."Line No.", false);
                end;
            }
            action(StampOnlyCommit)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Mgt: Codeunit "LT WF3 Line Mgt";
                begin
                    
                    Mgt.SetLinkCode(Rec."Head No.", Rec."Line No.", true);
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT WF3 Log";
    begin
        Log.Add('P.MODR(' + Rec."Link Code" + ')');
        exit(true);
    end;
}

codeunit 96238 "LT WF3 Flowfield Action"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize()
    var
        Head: Record "LT WF3 Head";
        Line: Record "LT WF3 Line";
        Log: Codeunit "LT WF3 Log";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Status := Head.Status::Certified;
        Head.Insert();
        Line."Head No." := 'H1';
        Line."Line No." := 10000;
        Line.Insert();
        Log.Reset();
    end;

    local procedure Stored(): Text
    var
        Line: Record "LT WF3 Line";
    begin
        Line.Get('H1', 10000);
        exit(Line."Link Code");
    end;

    local procedure RunList(var Observer: Codeunit "Probe Observer"; Act: Integer)
    var
        P: TestPage "LT WF3 List";
        Log: Codeunit "LT WF3 Log";
    begin
        P.OpenEdit();
        P.GoToKey('H1', 10000);
        Log.Reset();
        case Act of
            1:
                P.StampAfterCalcFields.Invoke();
            2:
                P.StampAfterCalcFieldsCommit.Invoke();
            3:
                P.StampAfterFlowFilter.Invoke();
            4:
                P.StampOnly.Invoke();
            5:
                P.StampOnlyCommit.Invoke();
        end;
        Observer.Observe('stored after action', Stored());
        Observer.Observe('log action', Log.Get());
        Observer.Observe('shown after action', P."Link Code".Value() + '/' + P."Head Status".Value());
        Log.Reset();
        P.Close();
        Observer.Observe('stored after close', Stored());
        Observer.Observe('log close', Log.Get());
    end;

    local procedure RunCard(var Observer: Codeunit "Probe Observer"; Act: Integer)
    var
        P: TestPage "LT WF3 Card";
        Log: Codeunit "LT WF3 Log";
    begin
        P.OpenEdit();
        P.GoToKey('H1', 10000);
        Log.Reset();
        case Act of
            1:
                P.StampAfterCalcFields.Invoke();
            2:
                P.StampAfterCalcFieldsCommit.Invoke();
            3:
                P.StampAfterFlowFilter.Invoke();
            4:
                P.StampOnly.Invoke();
            5:
                P.StampOnlyCommit.Invoke();
        end;
        Observer.Observe('stored after action', Stored());
        Observer.Observe('log action', Log.Get());
        Observer.Observe('shown after action', P."Link Code".Value() + '/' + P."Head Status".Value());
        Log.Reset();
        P.Close();
        Observer.Observe('stored after close', Stored());
        Observer.Observe('log close', Log.Get());
    end;

    [Test]
    procedure WF3_EditableList_StampAfterCalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunList(Observer, 1);
        Observer.Expect('stored after action', 'L1');
        Observer.Expect('log action', 'T.MOD(L1)');
        Observer.Expect('shown after action', 'L1/Certified');
        Observer.Expect('stored after close', 'L1');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WF3_EditableList_StampAfterCalcFieldsCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunList(Observer, 2);
        Observer.Expect('stored after action', 'L1');
        Observer.Expect('log action', 'T.MOD(L1)');
        Observer.Expect('shown after action', 'L1/Certified');
        Observer.Expect('stored after close', 'L1');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WF3_EditableList_StampAfterFlowFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunList(Observer, 3);
        Observer.Expect('stored after action', 'L1');
        Observer.Expect('log action', 'T.MOD(L1)');
        Observer.Expect('shown after action', 'L1/Certified');
        Observer.Expect('stored after close', 'L1');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WF3_EditableList_StampOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunList(Observer, 4);
        Observer.Expect('stored after action', 'L1');
        Observer.Expect('log action', 'T.MOD(L1)');
        Observer.Expect('shown after action', 'L1/Certified');
        Observer.Expect('stored after close', 'L1');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WF3_EditableList_StampOnlyCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunList(Observer, 5);
        Observer.Expect('stored after action', 'L1');
        Observer.Expect('log action', 'T.MOD(L1)');
        Observer.Expect('shown after action', 'L1/Certified');
        Observer.Expect('stored after close', 'L1');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WF3_EditableCard_StampAfterCalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunCard(Observer, 1);
        Observer.Expect('stored after action', 'L1');
        Observer.Expect('log action', 'T.MOD(L1)');
        Observer.Expect('shown after action', 'L1/Certified');
        Observer.Expect('stored after close', 'L1');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WF3_EditableCard_StampAfterCalcFieldsCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunCard(Observer, 2);
        Observer.Expect('stored after action', 'L1');
        Observer.Expect('log action', 'T.MOD(L1)');
        Observer.Expect('shown after action', 'L1/Certified');
        Observer.Expect('stored after close', 'L1');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WF3_EditableCard_StampAfterFlowFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunCard(Observer, 3);
        Observer.Expect('stored after action', 'L1');
        Observer.Expect('log action', 'T.MOD(L1)');
        Observer.Expect('shown after action', 'L1/Certified');
        Observer.Expect('stored after close', 'L1');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WF3_EditableCard_StampOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunCard(Observer, 4);
        Observer.Expect('stored after action', 'L1');
        Observer.Expect('log action', 'T.MOD(L1)');
        Observer.Expect('shown after action', 'L1/Certified');
        Observer.Expect('stored after close', 'L1');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WF3_EditableCard_StampOnlyCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunCard(Observer, 5);
        Observer.Expect('stored after action', 'L1');
        Observer.Expect('log action', 'T.MOD(L1)');
        Observer.Expect('shown after action', 'L1/Certified');
        Observer.Expect('stored after close', 'L1');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    local procedure Relations(var Observer: Codeunit "Probe Observer"; Name: Text; LastBefore: BigInteger; MinBefore: BigInteger; WithMinUnchanged: Boolean)
    var
        Min: BigInteger;
        Last: BigInteger;
    begin
        Min := MinimumActiveRowVersion();
        Last := LastUsedRowVersion();
        Observer.Observe(Name + '_last_grew', Format(Last > LastBefore));
        if WithMinUnchanged then
            Observer.Observe(Name + '_min_unchanged', Format(Min = MinBefore));
        Observer.Observe(Name + '_min_not_above_last_plus_one', Format(Min <= Last + 1));
        Observer.Observe(Name + '_in_write_transaction', Format(IsInWriteTransaction()));
    end;

    local procedure InsertRow(Id: Integer): Guid
    var
        Row: Record "LT RV Row";
    begin
        Row.Id := Id;
        Row.Insert();
        exit(Row.SystemId);
    end;

    local procedure NP3_RowVersions_InsertThenCalcFields_OpenTransaction_Body(var Observer: Codeunit "Probe Observer")
    var
        Flow: Record "LT NP3 RV Flow";
        Row: Record "LT RV Row";
        LastBefore: BigInteger;
        MinBefore: BigInteger;
    begin
        Row.DeleteAll();
        Flow.DeleteAll();
        Commit();
        LastBefore := LastUsedRowVersion();
        MinBefore := MinimumActiveRowVersion();
        InsertRow(1);
        Flow.Id := 1;
        Flow.Insert();
        Relations(Observer, 'after_insert_flow_table', LastBefore, MinBefore, true);
        Flow.CalcFields(Total);
        Relations(Observer, 'after_calcfields', LastBefore, MinBefore, true);
        Observer.Observe('total', Format(Flow.Total));
        Observer.Expect('after_insert_flow_table_last_grew', 'No');
        Observer.Expect('after_insert_flow_table_min_unchanged', 'Yes');
        Observer.Expect('after_insert_flow_table_min_not_above_last_plus_one', 'Yes');
        Observer.Expect('after_insert_flow_table_in_write_transaction', 'Yes');
        Observer.Expect('after_calcfields_last_grew', 'Yes');
        Observer.Expect('after_calcfields_min_unchanged', 'Yes');
        Observer.Expect('after_calcfields_min_not_above_last_plus_one', 'Yes');
        Observer.Expect('after_calcfields_in_write_transaction', 'Yes');
        Observer.Expect('total', '1');
    end;

    [Test]
    procedure NP3_RowVersions_InsertThenCalcFields_OpenTransaction()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            NP3_RowVersions_InsertThenCalcFields_OpenTransaction_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        NP3_RowVersions_InsertThenCalcFields_OpenTransaction_Body(Observer);
        Observer.Verify();
    end;




    // Blob.Length and HasValue of a stored Blob of 24 bytes, read by Get without CalcFields, then after CalcFields.
    [Test]
    procedure StoredBlob_LengthBeforeCalcFields()
    var
        Row: Record "REC RPU Blob";
        Out: OutStream;
    begin
        Clear(Observer);
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.B.CreateOutStream(Out);
        Out.WriteText('abcdefghijklmnopqrstuvwx');
        Row.Insert();
        Observer.Observe('buffer after insert', Format(Row.B.Length) + ' ' + Format(Row.B.HasValue()));
        Clear(Row);
        Row.Get(1);
        Observer.Observe('get', Format(Row.B.Length) + ' ' + Format(Row.B.HasValue()));
        Row.CalcFields(B);
        Observer.Observe('calcfields', Format(Row.B.Length) + ' ' + Format(Row.B.HasValue()));
        Clear(Row);
        Row.FindFirst();
        Observer.Observe('findfirst', Format(Row.B.Length) + ' ' + Format(Row.B.HasValue()));
        Commit();
        Clear(Row);
        Row.Get(1);
        Observer.Observe('get after commit', Format(Row.B.Length) + ' ' + Format(Row.B.HasValue()));
        Observer.Expect('buffer after insert', '24 Yes');
        Observer.Expect('get', '30 Yes');
        Observer.Expect('calcfields', '24 Yes');
        Observer.Expect('findfirst', '30 Yes');
        Observer.Expect('get after commit', '30 Yes');
        Observer.Verify();
    end;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        Parent: Record "LT DI FW Parent";
        Child: Record "LT DI FW Child";
        LogRow: Record "LT DI FW Log";
        CopyRow: Record "LT DI FW Copy";
    begin
        Parent.DeleteAll(false);
        Child.DeleteAll(false);
        LogRow.DeleteAll(false);
        CopyRow.DeleteAll(false);
        AddParent(1, 'P1');
        AddParent(2, 'P2');
        AddParent(3, 'P3');
        AddChild(1, 1, 'A', 10, 20260110D);
        AddChild(2, 1, 'B', 20, 20260210D);
        AddChild(3, 1, 'C', 30, 20260310D);
        AddChild(4, 3, 'D', 5, 20260115D);
        LogRow.DeleteAll(false);
    end;

    local procedure AddParent(No: Integer; NewName: Text[30])
    var
        Parent: Record "LT DI FW Parent";
    begin
        Parent.Init();
        Parent."No." := No;
        Parent.Name := NewName;
        Parent.Insert(false);
    end;

    local procedure AddChild(EntryNo: Integer; ParentNo: Integer; NewCode: Text[30]; NewAmount: Decimal; PostingDate: Date)
    var
        Child: Record "LT DI FW Child";
    begin
        Child.Init();
        Child."Entry No." := EntryNo;
        Child."Parent No." := ParentNo;
        Child.Code := NewCode;
        Child.Amount := NewAmount;
        Child."Posting Date" := PostingDate;
        Child.Insert(false);
    end;

    // The CalcFormula source table: row count, then every row as entry|parent|code|amount|date.
    local procedure Src(): Text
    var
        Child: Record "LT DI FW Child";
        Result: Text;
    begin
        Result := 'n=' + Format(Child.Count());
        if Child.FindSet() then
            repeat
                Result += ';' + Format(Child."Entry No.") + '|' + Format(Child."Parent No.") + '|' + Child.Code + '|' + Format(Child.Amount, 0, 9) + '|' + Format(Child."Posting Date", 0, 9);
            until Child.Next() = 0;
        exit(Result);
    end;

    // The trigger log since the last call (then emptied).
    local procedure TakeLog(): Text
    var
        LogRow: Record "LT DI FW Log";
        Result: Text;
    begin
        Result := 'n=' + Format(LogRow.Count());
        if LogRow.FindSet() then
            repeat
                Result += ';' + LogRow.Msg;
            until LogRow.Next() = 0;
        LogRow.DeleteAll(false);
        exit(Result);
    end;

    local procedure StoredCount(No: Integer): Text
    var
        Parent: Record "LT DI FW Parent";
    begin
        Parent.Get(No);
        exit(Format(Parent."Child Count"));
    end;

    local procedure CalcCount(No: Integer): Text
    var
        Parent: Record "LT DI FW Parent";
    begin
        Parent.Get(No);
        Parent.CalcFields("Child Count");
        exit(Format(Parent."Child Count"));
    end;

    // item 4 (ModifyAll on a FlowField) does not compile: AL0779, must-not-compile cases 1370 and 1888.

    local procedure Snap(var Versions: Dictionary of [Integer, BigInteger]; var Stamps: Dictionary of [Integer, DateTime])
    var
        Parent: Record "LT DI FW Parent";
    begin
        Clear(Versions);
        Clear(Stamps);
        if Parent.FindSet() then
            repeat
                Versions.Add(Parent."No.", Parent.SystemRowVersion);
                Stamps.Add(Parent."No.", Parent.SystemModifiedAt);
            until Parent.Next() = 0;
    end;

    // For every parent row: no:rowversion changed (yes/no), SystemModifiedAt changed (yes/no).
    local procedure ChangedRows(Versions: Dictionary of [Integer, BigInteger]; Stamps: Dictionary of [Integer, DateTime]): Text
    var
        Parent: Record "LT DI FW Parent";
        Result: Text;
    begin
        if Parent.FindSet() then
            repeat
                Result += Format(Parent."No.") + ':rv ' + Format(Parent.SystemRowVersion <> Versions.Get(Parent."No.")) + ' at ' + Format(Parent.SystemModifiedAt <> Stamps.Get(Parent."No.")) + ';';
            until Parent.Next() = 0;
        exit(Result);
    end;

    // ---- item 13: CalcFields on a record whose FlowField was assigned, then Modify ----
    [Test]
    procedure DI_CalcFieldsAfterAssign()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "LT DI FW Parent";
        Versions: Dictionary of [Integer, BigInteger];
        Stamps: Dictionary of [Integer, DateTime];
    begin
        Seed();
        Parent.Get(1);
        Parent."Child Count" := 7;
        Parent."Child Amount" := 99;
        Parent.CalcFields("Child Count");
        Observer.Observe('CalcFields one', Format(Parent."Child Count") + '/' + Format(Parent."Child Amount"));
        Parent.CalcFields("Child Amount");
        Observer.Observe('CalcFields both', Format(Parent."Child Count") + '/' + Format(Parent."Child Amount"));
        Snap(Versions, Stamps);
        Sleep(30);
        Parent.Modify(true);
        Observer.Observe('changed', ChangedRows(Versions, Stamps));
        Observer.Observe('log', TakeLog());
        Observer.Observe('after Modify', Format(Parent."Child Count") + '/' + Format(Parent."Child Amount"));
        Observer.Observe('stored', StoredCount(1) + ' calc ' + CalcCount(1));
        Observer.Observe('src after', Src());
        Observer.Expect('CalcFields one', '3/99');
        Observer.Expect('CalcFields both', '3/60');
        Observer.Expect('changed', '1:rv No at No;2:rv No at No;3:rv No at No;');
        Observer.Expect('log', 'n=1;OnModify Rec.Child Count=3 xRec.Child Count=3 Rec.Name=P1 xRec.Name=P1');
        Observer.Expect('after Modify', '3/60');
        Observer.Expect('stored', '0 calc 3');
        Observer.Expect('src after', 'n=4;1|1|A|10|2026-01-10;2|1|B|20|2026-02-10;3|1|C|30|2026-03-10;4|3|D|5|2026-01-15');
        Observer.Verify();
    end;

    local procedure Put(var Row: Record "LT TB Row"; Value: Text)
    var
        OutS: OutStream;
    begin
        Row.Data.CreateOutStream(OutS);
        OutS.WriteText(Value);
    end;

    // al-runner issue 6434 (writer Y12): Target.Data := Source.Data where Source is a temporary row that was inserted and read back.
    // What the copy holds: HasValue, Length and the text read from it.
    local procedure Copied(var Target: Record "LT TB Row" temporary): Text
    var
        InS: InStream;
        T: Text;
        Head: Text;
    begin
        // HasValue and Length first: creating the stream must not decide what they report.
        Head := 'has=' + Format(Target.Data.HasValue()) + '|len=' + Format(Target.Data.Length());
        Target.Data.CreateInStream(InS);
        InS.ReadText(T);
        exit(Head + '|text=' + T);
    end;

    local procedure InsertY12(var Row: Record "LT TB Row" temporary)
    begin
        Row.Init();
        Row.Id := 1;
        Put(Row, 'mdi test image');
        Row.Insert(false);
    end;

    [Test]
    procedure Y12_BlobCopy_AfterInsertFindFirstCalcFields()
    var
        Row: Record "LT TB Row" temporary;
        Target: Record "LT TB Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        InsertY12(Row);
        Row.FindFirst();
        Row.CalcFields(Data);
        Target.Data := Row.Data;
        Observer.Observe('copy', Copied(Target));
        Observer.Expect('copy', 'has=Yes|len=14|text=mdi test image');
        Observer.Verify();
    end;
}
