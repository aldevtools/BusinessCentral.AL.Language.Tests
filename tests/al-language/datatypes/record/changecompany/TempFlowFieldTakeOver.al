// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-changecompany-method
// Scope: in-scope
// Fixtures used: Assert; ALT ChangeCompany Lib (codeunit 69972, a second company); TFC Row, TFC Line and TFC Temp Kind.
// Which company a temporary record's FlowFields read after its table, its company or its variable moves.
// In the expected texts S is the session company and O the other company: "CurrentCompany value".
// TFC Line for row 1: 102 in S and 102000 in O. TFC Temp Kind is TableType = Temporary.

// local object: FlowFields with a DataPerCompany = false source and with a condition on a FlowField of the source, and triggers that calculate.
table 83164 "TFT Row"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; SumF; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("TFC Line".Amount where("Row Id" = field(Id)));
        }
        field(3; SharedF; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("TFT Shared Line".Amount where("Row Id" = field(Id)));
        }
        field(4; NestedF; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("TFT Nest" where("Row Id" = field(Id), SubF = filter(> 1000)));
        }
        field(5; Note; Text[100]) { }
        field(6; XNote; Text[100]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Rec.CalcFields(SumF);
        Note := Format(Rec.SumF, 0, 9);
    end;

    trigger OnModify()
    begin
        Rec.CalcFields(SumF);
        xRec.CalcFields(SumF);
        Note := Format(Rec.SumF, 0, 9);
        XNote := Format(xRec.SumF, 0, 9);
    end;

    procedure VariantOfRec(): Text
    var
        V: Variant;
        RecRef: RecordRef;
    begin
        V := Rec;
        RecRef.GetTable(V);
        exit(OfRef(RecRef));
    end;

    procedure RefOfRec(): Text
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Rec);
        exit(OfRef(RecRef));
    end;

    procedure OwnCalc(): Text
    begin
        Id := 1;
        CalcFields(SumF);
        exit(Format(SumF, 0, 9));
    end;

    procedure OwnChange(Name: Text)
    begin
        ChangeCompany(Name);
    end;

    local procedure OfRef(var RecRef: RecordRef): Text
    var
        FldRef: FieldRef;
    begin
        RecRef.Field(1).Value := 1;
        FldRef := RecRef.Field(2);
        FldRef.CalcField();
        exit(Format(FldRef.Value, 0, 9));
    end;
}

// local object: a source that is shared by all companies.
table 83165 "TFT Shared Line"
{
    DataPerCompany = false;
    DataClassification = CustomerContent;
    fields
    {
        field(1; "Row Id"; Integer) { }
        field(2; Amount; Decimal) { }
    }
    keys
    {
        key(PK; "Row Id") { Clustered = true; }
    }
}

// local object: a source with a FlowField that a CalcFormula filters on.
table 83166 "TFT Nest"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; "Row Id"; Integer) { }
        field(2; "Line No."; Integer) { }
        field(3; SubF; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("TFT Sub".Amount where("Row Id" = field("Row Id"), "Line No." = field("Line No.")));
        }
    }
    keys
    {
        key(PK; "Row Id", "Line No.") { Clustered = true; }
    }
}

// local object: the rows behind the FlowField of TFT Nest.
table 83167 "TFT Sub"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; "Row Id"; Integer) { }
        field(2; "Line No."; Integer) { }
        field(3; Amount; Decimal) { }
    }
    keys
    {
        key(PK; "Row Id", "Line No.") { Clustered = true; }
    }
}

// local object: a TableType = Temporary table with the nested FlowField.
table 83168 "TFT Temp Nest"
{
    TableType = Temporary;
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; NestedF; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("TFT Nest" where("Row Id" = field(Id), SubF = filter(> 1000)));
        }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: a codeunit that holds a temporary record in a global and clears it.
codeunit 83166 "TFT Globals"
{
    var
        GlobalRow: Record "TFC Row" temporary;

    procedure Change(Company: Text[30])
    begin
        GlobalRow.ChangeCompany(Company);
    end;

    procedure TakeShare(var Source: Record "TFC Row" temporary)
    begin
        GlobalRow.Copy(Source, true);
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;

    procedure Read(): Text
    var
        Lib: Codeunit "TFT Lib";
    begin
        exit(Lib.St(GlobalRow));
    end;
}

// local object: the data and the cell readers of the TFT test codeunits.
codeunit 83171 "TFT Lib"
{
    // TFT Nest rows of row 1: 3 in S and 7 in O. Rows of TFT Sub over 1000: lines 4 to 6 in S, lines 2, 3, 5, 6, 7 in O.
    // The count of NestedF is 0 with both levels in S and 5 with both levels in O.
    var
        Company: Codeunit "ALT ChangeCompany Lib";

    procedure Other(): Text[30]
    begin
        exit(Company.CompanyNameUnderTest());
    end;

    procedure Initialize()
    var
        Line: Record "TFC Line";
        SharedLine: Record "TFT Shared Line";
        Nest: Record "TFT Nest";
        Sub: Record "TFT Sub";
        i: Integer;
    begin
        Company.DeleteCompany();
        Company.InsertCompany();
        Line.DeleteAll();
        Line."Row Id" := 1;
        Line."Line No." := 1;
        Line.Amount := 102;
        Line.Insert();
        Line.ChangeCompany(Other());
        Line.DeleteAll();
        Line."Row Id" := 1;
        Line."Line No." := 1;
        Line.Amount := 102000;
        Line.Insert();
        SharedLine.DeleteAll();
        SharedLine."Row Id" := 1;
        SharedLine.Amount := 7;
        SharedLine.Insert();
        Nest.DeleteAll();
        Sub.DeleteAll();
        for i := 1 to 3 do
            AddNest('', i);
        for i := 4 to 6 do
            AddSub('', i);
        Nest.ChangeCompany(Other());
        Nest.DeleteAll();
        Sub.ChangeCompany(Other());
        Sub.DeleteAll();
        for i := 1 to 7 do
            AddNest(Other(), i);
        for i := 2 to 7 do
            if i <> 4 then
                AddSub(Other(), i);
    end;

    procedure Done()
    begin
        Company.DeleteCompany();
    end;

    local procedure AddNest(CompanyToUse: Text; LineNo: Integer)
    var
        Nest: Record "TFT Nest";
    begin
        if CompanyToUse <> '' then
            Nest.ChangeCompany(CompanyToUse);
        Nest."Row Id" := 1;
        Nest."Line No." := LineNo;
        Nest.Insert();
    end;

    local procedure AddSub(CompanyToUse: Text; LineNo: Integer)
    var
        Sub: Record "TFT Sub";
    begin
        if CompanyToUse <> '' then
            Sub.ChangeCompany(CompanyToUse);
        Sub."Row Id" := 1;
        Sub."Line No." := LineNo;
        Sub.Amount := 5000;
        Sub.Insert();
    end;

    procedure NewTemp(var Row: Record "TFC Row" temporary)
    begin
        Row.Init();
        Row.Id := 1;
        Row.Insert();
    end;

    procedure Where(CompanyToName: Text): Text
    begin
        if CompanyToName = CompanyName() then
            exit('S');
        if CompanyToName = Other() then
            exit('O');
        exit('?' + CompanyToName);
    end;

    procedure St(var Row: Record "TFC Row"): Text
    begin
        Row.Id := 1;
        Row.CalcFields(SumF);
        exit(Where(Row.CurrentCompany()) + ' ' + Format(Row.SumF, 0, 9));
    end;

    procedure StKind(var Row: Record "TFC Temp Kind"): Text
    begin
        Row.Id := 1;
        Row.CalcFields(SumF);
        exit(Where(Row.CurrentCompany()) + ' ' + Format(Row.SumF, 0, 9));
    end;

    procedure StRef(var RecRef: RecordRef): Text
    var
        FldRef: FieldRef;
    begin
        RecRef.Field(1).Value := 1;
        FldRef := RecRef.Field(2);
        FldRef.CalcField();
        exit(Where(RecRef.CurrentCompany()) + ' ' + Format(FldRef.Value, 0, 9));
    end;
}

codeunit 83168 "TFT Take Over Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Lib: Codeunit "TFT Lib";

    local procedure ByValue(Row: Record "TFC Row" temporary): Text
    begin
        exit(Lib.St(Row));
    end;

    local procedure RefByValue(RecRef: RecordRef): Text
    begin
        exit(Lib.StRef(RecRef));
    end;

    local procedure VariantParam(V: Variant): Text
    var
        Row: Record "TFC Row" temporary;
        RecRef: RecordRef;
    begin
        Row := V;
        RecRef.GetTable(V);
        exit(Lib.St(Row) + ',' + Lib.StRef(RecRef));
    end;

    [TryFunction]
    local procedure TryGetTable(var Target: RecordRef; V: Variant)
    begin
        Target.GetTable(V);
    end;

    [Test]
    procedure SourceChangesCompanyAfterShare_TakersKeepTheirValue()
    // CLAIM: a ShareTable copy and a RecordRef.GetTable keep the company the source read at the moment of the take.
    var
        A: Record "TFC Row" temporary;
        B: Record "TFC Row" temporary;
        RecRef: RecordRef;
    begin
        Lib.Initialize();
        Lib.NewTemp(A);
        B.Copy(A, true);
        RecRef.GetTable(A);
        A.ChangeCompany(Lib.Other());
        Assert.AreEqual('O 102000', Lib.St(A), 'A');
        Assert.AreEqual('S 102', Lib.St(B), 'B copy');
        Assert.AreEqual('S 102', Lib.StRef(RecRef), 'ref GetTable');
        Lib.Done();
    end;

    [Test]
    procedure SourceChangesBackAfterShare_TakersKeepTheOtherCompany()
    // CLAIM: ChangeCompany() on the source after a take does not change what the ShareTable copy and the GetTable ref read.
    var
        A: Record "TFC Row" temporary;
        B: Record "TFC Row" temporary;
        RecRef: RecordRef;
    begin
        Lib.Initialize();
        Lib.NewTemp(A);
        A.ChangeCompany(Lib.Other());
        B.Copy(A, true);
        RecRef.GetTable(A);
        A.ChangeCompany();
        Assert.AreEqual('S 102', Lib.St(A), 'A');
        Assert.AreEqual('S 102000', Lib.St(B), 'B copy');
        Assert.AreEqual('S 102000', Lib.StRef(RecRef), 'ref GetTable');
        Lib.Done();
    end;

    [Test]
    procedure TakerChangesToSessionCompany_SourceKeepsTheOther()
    // CLAIM: ChangeCompany on a ShareTable copy or a GetTable ref does not change what the source reads.
    var
        A: Record "TFC Row" temporary;
        B: Record "TFC Row" temporary;
        C: Record "TFC Row" temporary;
        RecRef: RecordRef;
    begin
        Lib.Initialize();
        Lib.NewTemp(A);
        A.ChangeCompany(Lib.Other());
        B.Copy(A, true);
        B.ChangeCompany(CompanyName());
        Assert.AreEqual('S 102', Lib.St(B), 'B name');
        Assert.AreEqual('O 102000', Lib.St(A), 'A');
        C.Copy(A, true);
        C.ChangeCompany();
        Assert.AreEqual('S 102', Lib.St(C), 'C empty');
        Assert.AreEqual('O 102000', Lib.St(A), 'A again');
        RecRef.GetTable(A);
        RecRef.ChangeCompany();
        Assert.AreEqual('S 102', Lib.StRef(RecRef), 'ref');
        Assert.AreEqual('O 102000', Lib.St(A), 'A after ref');
        Lib.Done();
    end;

    [Test]
    procedure TargetInOtherCompany_CopyShareTakesTheSource()
    // CLAIM: a ShareTable copy into a record that reads another company takes the source's session company; Copy without ShareTable and := keep the target's.
    var
        A: Record "TFC Row" temporary;
        AOther: Record "TFC Row" temporary;
        B: Record "TFC Row" temporary;
        C: Record "TFC Row" temporary;
        D: Record "TFC Row" temporary;
    begin
        Lib.Initialize();
        Lib.NewTemp(A);
        B.ChangeCompany(Lib.Other());
        B.Copy(A, true);
        Assert.AreEqual('O 102', Lib.St(B), 'B share');
        C.ChangeCompany(Lib.Other());
        C.Copy(A);
        Assert.AreEqual('O 102000', Lib.St(C), 'C copy');
        Lib.NewTemp(AOther);
        AOther.ChangeCompany(Lib.Other());
        D.Copy(AOther, true);
        D.Copy(A, true);
        Assert.AreEqual('S 102', Lib.St(D), 'D share O then share S');
        D.Copy(AOther, true);
        D := A;
        Assert.AreEqual('S 102000', Lib.St(D), 'D share O then assign S');
        Lib.Done();
    end;

    [Test]
    procedure Chains_OfTakesCarryTheCompany()
    // CLAIM: a take of a take carries the company; := , Copy and a by-value parameter do not; ref := and Duplicate do.
    var
        A: Record "TFC Row" temporary;
        B: Record "TFC Row" temporary;
        C: Record "TFC Row" temporary;
        D: Record "TFC Row" temporary;
        E: Record "TFC Row" temporary;
        RecRef: RecordRef;
        RecRef2: RecordRef;
        RecRef3: RecordRef;
    begin
        Lib.Initialize();
        Lib.NewTemp(A);
        A.ChangeCompany(Lib.Other());
        B.Copy(A, true);
        C.Copy(B, true);
        Assert.AreEqual('S 102000', Lib.St(C), 'C from B');
        RecRef.GetTable(B);
        Assert.AreEqual('S 102000', Lib.StRef(RecRef), 'ref from B');
        D := B;
        Assert.AreEqual('S 102', Lib.St(D), 'D := B');
        E.Copy(B);
        Assert.AreEqual('S 102', Lib.St(E), 'E.Copy(B)');
        Assert.AreEqual('S 102', ByValue(B), 'B by value');
        RecRef2 := RecRef;
        Assert.AreEqual('S 102000', Lib.StRef(RecRef2), 'ref2 := ref');
        RecRef3 := RecRef.Duplicate();
        Assert.AreEqual('S 102000', Lib.StRef(RecRef3), 'ref3 Duplicate');
        Lib.Done();
    end;

    [Test]
    procedure RecordRefMoves_SetTableCopyAssignDuplicate()
    // CLAIM: which RecordRef moves carry the company of a temporary ref that did ChangeCompany.
    var
        A: Record "TFC Row" temporary;
        B: Record "TFC Row" temporary;
        C: Record "TFC Row" temporary;
        RecRef: RecordRef;
        RefShare: RecordRef;
        RefPlain: RecordRef;
        RefAssign: RecordRef;
        RefDup: RecordRef;
    begin
        Lib.Initialize();
        RecRef.Open(Database::"TFC Row", true);
        RecRef.ChangeCompany(Lib.Other());
        RecRef.Field(1).Value := 1;
        RecRef.Insert();
        RecRef.SetTable(B);
        Assert.AreEqual('S 102', Lib.St(B), 'SetTable');
        RecRef.SetTable(C, true);
        Assert.AreEqual('S 102000', Lib.St(C), 'SetTable share');
        RefShare.Open(Database::"TFC Row", true);
        RefShare.Copy(RecRef, true);
        Assert.AreEqual('S 102000', Lib.StRef(RefShare), 'ref Copy share');
        RefPlain.Open(Database::"TFC Row", true);
        RefPlain.Copy(RecRef);
        Assert.AreEqual('S 102', Lib.StRef(RefPlain), 'ref Copy');
        RefAssign := RecRef;
        Assert.AreEqual('O 102000', Lib.StRef(RefAssign), 'ref assign');
        RefDup := RecRef.Duplicate();
        Assert.AreEqual('S 102000', Lib.StRef(RefDup), 'ref Duplicate');
        Assert.AreEqual('O 102000', Lib.StRef(RecRef), 'ref');
        A.ChangeCompany(Lib.Other());
        RecRef.Close();
        RecRef.Open(Database::"TFC Row", true);
        RecRef.SetTable(A);
        Assert.AreEqual('O 102000', Lib.St(A), 'SetTable S into O');
        RecRef.SetTable(A, true);
        Assert.AreEqual('O 102', Lib.St(A), 'SetTable share S into O');
        Lib.Done();
    end;

    [Test]
    procedure TableTypeTemporary_Moves()
    // CLAIM: on a TableType = Temporary table CalcFields reads the session company, also through Copy share; GetTable also resets CurrentCompany.
    var
        A: Record "TFC Temp Kind";
        B: Record "TFC Temp Kind";
        RecRef: RecordRef;
        RecRef2: RecordRef;
    begin
        Lib.Initialize();
        A.Id := 1;
        A.Insert();
        A.ChangeCompany(Lib.Other());
        Assert.AreEqual('O 102', Lib.StKind(A), 'A');
        B.Copy(A, true);
        Assert.AreEqual('S 102', Lib.StKind(B), 'B share');
        RecRef.GetTable(A);
        Assert.AreEqual('S 102', Lib.StRef(RecRef), 'GetTable');
        RecRef.ChangeCompany(Lib.Other());
        Assert.AreEqual('O 102', Lib.StRef(RecRef), 'GetTable, ref changed');
        RecRef2.Open(Database::"TFC Temp Kind");
        RecRef2.ChangeCompany(Lib.Other());
        Assert.AreEqual('O 102', Lib.StRef(RecRef2), 'Open');
        RecRef2.Close();
        RecRef2.Open(Database::"TFC Temp Kind", true);
        RecRef2.ChangeCompany(Lib.Other());
        Assert.AreEqual('O 102', Lib.StRef(RecRef2), 'Open temporary');
        Lib.Done();
    end;

    [Test]
    procedure ResetInitDeleteAll_KeepTheCompany_ClearGoesBack()
    // CLAIM: Reset, Init and DeleteAll keep the company a temporary record reads; Clear goes back to the session company, also CurrentCompany.
    var
        A: Record "TFC Row" temporary;
        B: Record "TFC Row" temporary;
    begin
        Lib.Initialize();
        Lib.NewTemp(A);
        A.ChangeCompany(Lib.Other());
        B.Copy(A, true);
        A.Reset();
        Assert.AreEqual('O 102000', Lib.St(A), 'Reset');
        A.Init();
        Assert.AreEqual('O 102000', Lib.St(A), 'Init');
        A.DeleteAll();
        Assert.AreEqual('O 102000', Lib.St(A), 'DeleteAll');
        B.Reset();
        Assert.AreEqual('S 102000', Lib.St(B), 'B Reset');
        Clear(B);
        Assert.AreEqual('S 102', Lib.St(B), 'B Clear');
        Clear(A);
        Assert.AreEqual('S 102', Lib.St(A), 'Clear');
        Lib.Done();
    end;

    [Test]
    procedure VariantMoves_ReadTheSessionCompany()
    // CLAIM: a record assigned to a Variant carries no company to a record or to GetTable.
    var
        A: Record "TFC Row" temporary;
        B: Record "TFC Row" temporary;
        C: Record "TFC Row" temporary;
        RecRef: RecordRef;
        V: Variant;
    begin
        Lib.Initialize();
        Lib.NewTemp(A);
        A.ChangeCompany(Lib.Other());
        V := A;
        B := V;
        Assert.AreEqual('S 102', Lib.St(B), 'from Variant');
        RecRef.GetTable(V);
        Assert.AreEqual('S 102', Lib.StRef(RecRef), 'GetTable Variant');
        C.Copy(A, true);
        V := C;
        RecRef.GetTable(V);
        Assert.AreEqual('S 102', Lib.StRef(RecRef), 'GetTable Variant of share');
        Lib.Done();
    end;

    [Test]
    procedure ReadersOnAShare_ReadTheOtherCompany()
    // CLAIM: auto calc, FlowField filters, a DataPerCompany = false source and a nested FlowField on a share read the company it took.
    var
        A: Record "TFT Row" temporary;
        B: Record "TFT Row" temporary;
    begin
        Lib.Initialize();
        A.Id := 1;
        A.Insert();
        A.ChangeCompany(Lib.Other());
        B.Copy(A, true);
        B.SetAutoCalcFields(SumF);
        B.Get(1);
        Assert.AreEqual(102000, B.SumF, 'auto Get');
        B.FindSet();
        Assert.AreEqual(102000, B.SumF, 'auto FindSet');
        B.SetAutoCalcFields();
        B.SetRange(SumF, 102000);
        Assert.AreEqual(1, B.Count(), 'filter O');
        B.SetRange(SumF, 102);
        Assert.AreEqual(0, B.Count(), 'filter S');
        Assert.IsTrue(B.IsEmpty(), 'IsEmpty S');
        B.SetRange(SumF);
        B.CalcFields(SharedF, NestedF);
        Assert.AreEqual(7, B.SharedF, 'shared');
        Assert.AreEqual(5, B.NestedF, 'nested');
        A.CalcFields(SharedF, NestedF);
        Assert.AreEqual(7, A.SharedF, 'A shared');
        Assert.AreEqual(5, A.NestedF, 'A nested');
        Lib.Done();
    end;

    [Test]
    procedure TableTriggers_ReadTheOtherCompany()
    // CLAIM: Rec and xRec in OnInsert and OnModify of a temporary record, and of a share of it, calculate in the other company.
    var
        A: Record "TFT Row" temporary;
        B: Record "TFT Row" temporary;
    begin
        Lib.Initialize();
        A.ChangeCompany(Lib.Other());
        A.Id := 1;
        A.Insert(true);
        Assert.AreEqual('102000', A.Note, 'OnInsert');
        A.Modify(true);
        Assert.AreEqual('102000', A.Note, 'OnModify Rec');
        Assert.AreEqual('102000', A.XNote, 'OnModify xRec');
        B.Copy(A, true);
        B.Get(1);
        B.Modify(true);
        Assert.AreEqual('102000', B.Note, 'share OnModify Rec');
        Assert.AreEqual('102000', B.XNote, 'share OnModify xRec');
        Lib.Done();
    end;

    [Test]
    procedure InsideTheTable_RecReadsTheOtherCompany()
    // CLAIM: Rec in a table procedure reads the record's company, also as Variant and in a RecordRef; ChangeCompany there changes only that variable.
    var
        A: Record "TFT Row" temporary;
        B: Record "TFT Row" temporary;
        FldValue: Text;
    begin
        Lib.Initialize();
        A.ChangeCompany(Lib.Other());
        Assert.AreEqual('102000', A.OwnCalc(), 'calc');
        Assert.AreEqual('102000', A.VariantOfRec(), 'variant of Rec');
        Assert.AreEqual('102000', A.RefOfRec(), 'ref of Rec');
        B.Copy(A, true);
        Assert.AreEqual('102000', B.VariantOfRec(), 'share variant of Rec');
        Assert.AreEqual('102000', B.RefOfRec(), 'share ref of Rec');
        B.OwnChange(CompanyName());
        B.Id := 1;
        B.CalcFields(SumF);
        FldValue := Lib.Where(B.CurrentCompany()) + ' ' + Format(B.SumF, 0, 9);
        Assert.AreEqual('S 102', FldValue, 'share own change');
        A.Id := 1;
        A.CalcFields(SumF);
        FldValue := Lib.Where(A.CurrentCompany()) + ' ' + Format(A.SumF, 0, 9);
        Assert.AreEqual('O 102000', FldValue, 'A');
        Lib.Done();
    end;

    [Test]
    procedure MissingCompany_ChangeCompanyKeepsWhatItReads()
    // CLAIM: ChangeCompany with a company that does not exist returns false and the record keeps the company it read.
    var
        A: Record "TFC Row" temporary;
        B: Record "TFC Row" temporary;
        Ok: Boolean;
    begin
        Lib.Initialize();
        Lib.NewTemp(A);
        A.ChangeCompany(Lib.Other());
        Ok := A.ChangeCompany('TFT NOPE');
        Assert.IsFalse(Ok, 'missing answers');
        Assert.AreEqual('O 102000', Lib.St(A), 'A');
        B.Copy(A, true);
        Ok := B.ChangeCompany('TFT NOPE');
        Assert.AreEqual('S 102000', Lib.St(B), 'B');
        Lib.Done();
    end;

    [Test]
    procedure ClearAll_OfAGlobal_ReadsTheSessionCompany()
    // CLAIM: ClearAll in the codeunit that holds a temporary record goes back to the session company, also for a record that took a share.
    var
        A: Record "TFC Row" temporary;
        Globals: Codeunit "TFT Globals";
    begin
        Lib.Initialize();
        Globals.Change(Lib.Other());
        Assert.AreEqual('O 102000', Globals.Read(), 'global');
        Globals.DoClearAll();
        Assert.AreEqual('S 102', Globals.Read(), 'after ClearAll');
        Lib.NewTemp(A);
        A.ChangeCompany(Lib.Other());
        Globals.TakeShare(A);
        Assert.AreEqual('S 102000', Globals.Read(), 'global share');
        Globals.DoClearAll();
        Assert.AreEqual('S 102', Globals.Read(), 'share after ClearAll');
        Lib.Done();
    end;

    [Test]
    procedure RefAndVariantParameters_CarryTheCompany()
    // CLAIM: what a RecordRef and a Variant parameter, and a stored Variant, carry of the company of a temporary record.
    var
        A: Record "TFC Row" temporary;
        B: Record "TFC Row" temporary;
        RecRef: RecordRef;
        V: Variant;
    begin
        Lib.Initialize();
        Lib.NewTemp(A);
        A.ChangeCompany(Lib.Other());
        RecRef.GetTable(A);
        Assert.AreEqual('S 102000', RefByValue(RecRef), 'ref by value');
        RecRef.ChangeCompany(Lib.Other());
        Assert.AreEqual('O 102000', RefByValue(RecRef), 'changed ref by value');
        Assert.AreEqual('S 102,S 102000', VariantParam(A), 'record to Variant parameter');
        V := A;
        B.ChangeCompany(Lib.Other());
        B := V;
        Assert.AreEqual('O 102000', Lib.St(B), 'Variant into changed target');
        V := RecRef;
        RecRef.Close();
        RecRef := V;
        Assert.AreEqual('O 102000', Lib.StRef(RecRef), 'ref from Variant');
        RecRef.Close();
        RecRef.Open(Database::"TFC Row", true);
        Assert.AreEqual('S 102', Lib.StRef(RecRef), 'reopened');
        Lib.Done();
    end;

    [Test]
    procedure GetTable_IntoAnOpenRef_TakesTheRecord()
    // CLAIM: GetTable into a ref that did ChangeCompany takes the company of the new record.
    var
        A: Record "TFC Row" temporary;
        B: Record "TFC Row" temporary;
        RecRef: RecordRef;
    begin
        Lib.Initialize();
        Lib.NewTemp(A);
        Lib.NewTemp(B);
        B.ChangeCompany(Lib.Other());
        RecRef.Open(Database::"TFC Row", true);
        RecRef.ChangeCompany(Lib.Other());
        RecRef.GetTable(A);
        Assert.AreEqual('S 102', Lib.StRef(RecRef), 'S into open O ref');
        RecRef.GetTable(B);
        Assert.AreEqual('S 102000', Lib.StRef(RecRef), 'O into open ref');
        Lib.Done();
    end;

    [Test]
    procedure GetTable_AfterChangeCompany_ReportsTheSessionCompany()
    // CLAIM: GetTable of a temporary record that did ChangeCompany reports the session company and reads the other; the record keeps its CurrentCompany.
    var
        A: Record "TFC Row" temporary;
        RecRef: RecordRef;
    begin
        Lib.Initialize();
        A.ChangeCompany(Lib.Other());
        RecRef.GetTable(A);
        Assert.AreEqual('S 102000', Lib.StRef(RecRef), 'ref');
        Assert.AreEqual('O 102000', Lib.St(A), 'rec');
        Lib.Done();
    end;

    [Test]
    procedure OpenWithCompany_SetTable_ReadsTheSessionCompany()
    // CLAIM: SetTable without ShareTable of a ref opened with a company reads the session company, and so does GetTable of that record.
    var
        A: Record "TFC Row" temporary;
        RecRef: RecordRef;
        RecRef2: RecordRef;
    begin
        Lib.Initialize();
        RecRef.Open(Database::"TFC Row", true, Lib.Other());
        Assert.AreEqual('O 102000', Lib.StRef(RecRef), 'open ref');
        RecRef.SetTable(A);
        Assert.AreEqual('S 102', Lib.St(A), 'SetTable rec');
        RecRef2.GetTable(A);
        Assert.AreEqual('S 102', Lib.StRef(RecRef2), 'GetTable of it');
        Assert.AreEqual('S 102', Lib.St(A), 'rec after');
        Lib.Done();
    end;

    [Test]
    procedure OpenWithCompany_SetTableShare_CarriesTheCompany()
    // CLAIM: SetTable with ShareTable of a ref opened with a company reads that company and reports the session company.
    var
        A: Record "TFC Row" temporary;
        RecRef: RecordRef;
        RecRef2: RecordRef;
    begin
        Lib.Initialize();
        RecRef.Open(Database::"TFC Row", true, Lib.Other());
        RecRef.SetTable(A, true);
        Assert.AreEqual('S 102000', Lib.St(A), 'SetTable share rec');
        RecRef2.GetTable(A);
        Assert.AreEqual('S 102000', Lib.StRef(RecRef2), 'GetTable of it');
        Assert.AreEqual('S 102000', Lib.St(A), 'rec after');
        Lib.Done();
    end;

    [Test]
    procedure GetTable_OfARecordRefInAVariant_TakesItsCompany()
    // CLAIM: GetTable accepts a Variant that holds a temporary RecordRef; the new ref reports the session company and reads the other.
    var
        RecRef: RecordRef;
        RecRef2: RecordRef;
        V: Variant;
    begin
        Lib.Initialize();
        RecRef.Open(Database::"TFC Row", true, Lib.Other());
        V := RecRef;
        Assert.IsTrue(TryGetTable(RecRef2, V), 'GetTable of ref');
        Assert.AreEqual('S 102000', Lib.StRef(RecRef2), 'GetTable of ref');
        Assert.AreEqual('O 102000', Lib.StRef(RecRef), 'source ref');
        Lib.Done();
    end;

    [Test]
    procedure RefChangeCompany_SetTableThenGetTable()
    // CLAIM: after RecordRef.ChangeCompany, only SetTable with ShareTable carries the company to the record and to a later GetTable.
    var
        A: Record "TFC Row" temporary;
        RecRef: RecordRef;
        RecRef2: RecordRef;
    begin
        Lib.Initialize();
        RecRef.Open(Database::"TFC Row", true);
        RecRef.ChangeCompany(Lib.Other());
        RecRef.SetTable(A);
        Assert.AreEqual('S 102', Lib.St(A), 'SetTable rec');
        RecRef2.GetTable(A);
        Assert.AreEqual('S 102', Lib.StRef(RecRef2), 'GetTable of it');
        RecRef.SetTable(A, true);
        Assert.AreEqual('S 102000', Lib.St(A), 'SetTable share rec');
        RecRef2.GetTable(A);
        Assert.AreEqual('S 102000', Lib.StRef(RecRef2), 'GetTable of share');
        Lib.Done();
    end;

    [Test]
    procedure TableTypeTemporary_GetTableAfterChangeCompany_ReportsTheSessionCompany()
    // CLAIM: GetTable of a TableType = Temporary record after ChangeCompany reports and reads the session company; the record keeps its CurrentCompany.
    var
        A: Record "TFC Temp Kind";
        RecRef: RecordRef;
    begin
        Lib.Initialize();
        A.ChangeCompany(Lib.Other());
        RecRef.GetTable(A);
        Assert.AreEqual('S 102', Lib.StRef(RecRef), 'ref');
        Assert.AreEqual('O 102', Lib.StKind(A), 'rec');
        Lib.Done();
    end;

    [Test]
    procedure TableTypeTemporary_OpenWithCompany_SetTableAndGetTable()
    // CLAIM: a TableType = Temporary ref opened with a company reports it and reads the session company; SetTable and GetTable then report the session company.
    var
        A: Record "TFC Temp Kind";
        B: Record "TFC Temp Kind";
        RecRef: RecordRef;
        RecRef2: RecordRef;
    begin
        Lib.Initialize();
        RecRef.Open(Database::"TFC Temp Kind", false, Lib.Other());
        Assert.AreEqual('O 102', Lib.StRef(RecRef), 'open ref');
        RecRef.SetTable(A);
        Assert.AreEqual('S 102', Lib.StKind(A), 'SetTable rec');
        RecRef2.GetTable(A);
        Assert.AreEqual('S 102', Lib.StRef(RecRef2), 'GetTable of it');
        Assert.AreEqual('S 102', Lib.StKind(A), 'rec after');
        RecRef.Close();
        RecRef.Open(Database::"TFC Temp Kind", true, Lib.Other());
        Assert.AreEqual('O 102', Lib.StRef(RecRef), 'open temporary ref');
        RecRef.SetTable(B);
        Assert.AreEqual('S 102', Lib.StKind(B), 'SetTable rec of temporary ref');
        RecRef2.GetTable(B);
        Assert.AreEqual('S 102', Lib.StRef(RecRef2), 'GetTable of it');
        RecRef.SetTable(B, true);
        Assert.AreEqual('S 102', Lib.StKind(B), 'SetTable share rec');
        RecRef2.GetTable(B);
        Assert.AreEqual('S 102', Lib.StRef(RecRef2), 'GetTable of share');
        Lib.Done();
    end;

    [Test]
    procedure NestedCondition_OnATemporaryVariable_ReadsItsCompany()
    // CLAIM: a CalcFormula condition on a FlowField of the source, on a temporary record after ChangeCompany, is evaluated in that company.
    var
        A: Record "TFT Row" temporary;
        Own: Record "TFT Row" temporary;
    begin
        Lib.Initialize();
        A.Id := 1;
        A.CalcFields(NestedF);
        Assert.AreEqual(0, A.NestedF, 'before');
        A.ChangeCompany(Lib.Other());
        A.CalcFields(NestedF);
        Assert.AreEqual(5, A.NestedF, 'changed');
        Own.ChangeCompany(Lib.Other());
        Own.Id := 1;
        Own.Insert();
        Own.SetRange(NestedF, 5);
        Assert.AreEqual(1, Own.Count(), 'filter 5');
        Own.SetRange(NestedF, 0);
        Assert.AreEqual(0, Own.Count(), 'filter 0');
        Lib.Done();
    end;

    [Test]
    procedure NestedCondition_OnATableTypeTemporary_ReadsTheSessionCompany()
    // CLAIM: on a TableType = Temporary record after ChangeCompany, CalcFields and a filter evaluate both levels of a nested FlowField in the session company.
    var
        A: Record "TFT Temp Nest";
    begin
        Lib.Initialize();
        A.Id := 1;
        A.CalcFields(NestedF);
        Assert.AreEqual(0, A.NestedF, 'before');
        A.ChangeCompany(Lib.Other());
        A.CalcFields(NestedF);
        Assert.AreEqual(0, A.NestedF, 'changed');
        A.Insert();
        A.SetRange(NestedF, 0);
        Assert.AreEqual(1, A.Count(), 'filter 0');
        A.SetRange(NestedF, 2);
        Assert.AreEqual(0, A.Count(), 'filter 2');
        A.SetRange(NestedF, 3);
        Assert.AreEqual(0, A.Count(), 'filter 3');
        A.SetRange(NestedF, 5);
        Assert.AreEqual(0, A.Count(), 'filter 5');
        Lib.Done();
    end;

    [Test]
    procedure DeletedCompany_TemporaryRecordReadBefore_CalcFieldsFails()
    // CLAIM: CalcFields of a temporary record whose company was deleted after a first read is an error.
    var
        Temp: Record "TFC Row" temporary;
    begin
        MakeCompany();
        Temp.ChangeCompany('TFT DELREAD');
        Temp.Id := 1;
        Temp.Insert();
        Temp.CalcFields(SumF);
        DeleteCompany();
        asserterror Temp.CalcFields(SumF);
    end;

    [Test]
    procedure DeletedCompany_TemporaryRecordFirstRead_CalcFieldsFails()
    // CLAIM: CalcFields of a temporary record whose company was deleted before a first read is an error.
    var
        Temp: Record "TFC Row" temporary;
    begin
        MakeCompany();
        Temp.ChangeCompany('TFT DELREAD');
        Temp.Id := 1;
        Temp.Insert();
        DeleteCompany();
        asserterror Temp.CalcFields(SumF);
    end;

    local procedure MakeCompany()
    var
        Company: Record Company;
    begin
        Company.Init();
        Company.Name := 'TFT DELREAD';
        Company.Insert(true);
    end;

    local procedure DeleteCompany()
    var
        Company: Record Company;
    begin
        Company.Get('TFT DELREAD');
        Company.Delete(true);
    end;
}
