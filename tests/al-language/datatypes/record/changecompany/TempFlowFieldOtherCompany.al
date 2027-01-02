// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-changecompany-method
// Scope: in-scope
// Fixtures used: Assert; ALT ChangeCompany Lib (codeunit 69972, a second company).
// Which company's rows a FlowField of a temporary record reads after ChangeCompany.
// Session company: row 1 has two lines with the sum 102. Other company: row 1 has three lines with the sum 102000.

// local object: a table with one FlowField per CalcFormula method and a FlowFilter.
table 68613 "TFC Row"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; SumF; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("TFC Line".Amount where("Row Id" = field(Id), Day = field("Date Filter")));
        }
        field(3; CntF; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("TFC Line" where("Row Id" = field(Id)));
        }
        field(4; ExF; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("TFC Line" where("Row Id" = field(Id)));
        }
        field(5; MinF; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = min("TFC Line".Amount where("Row Id" = field(Id)));
        }
        field(6; MaxF; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = max("TFC Line".Amount where("Row Id" = field(Id)));
        }
        field(7; AvgF; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = average("TFC Line".Amount where("Row Id" = field(Id)));
        }
        field(8; LkF; Text[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("TFC Line".Txt where("Row Id" = field(Id)));
        }
        field(9; "Date Filter"; Date)
        {
            FieldClass = FlowFilter;
        }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: the source rows of the FlowFields, different in the two companies.
table 68614 "TFC Line"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; "Row Id"; Integer) { }
        field(2; "Line No."; Integer) { }
        field(3; Amount; Decimal) { }
        field(4; Day; Date) { }
        field(5; Txt; Text[20]) { }
    }
    keys
    {
        key(PK; "Row Id", "Line No.") { Clustered = true; }
    }
}

// local object: a table declared TableType = Temporary.
table 68615 "TFC Temp Kind"
{
    TableType = Temporary;
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; SumF; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("TFC Line".Amount where("Row Id" = field(Id)));
        }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: a page with a temporary source table that calls ChangeCompany in OnOpenPage.
page 68613 "TFC Temp Card"
{
    PageType = Card;
    SourceTable = "TFC Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(SumF; Rec.SumF) { ApplicationArea = All; }
            field(CntF; Rec.CntF) { ApplicationArea = All; }
            field(LkF; Rec.LkF) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.ChangeCompany(OtherName);
        Rec.Id := 1;
        Rec.Insert();
    end;

    var
        OtherName: Text[30];

    procedure SetOther(Name: Text[30])
    begin
        OtherName := Name;
    end;
}

codeunit 68613 "TFC Temp FlowField Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Lib: Codeunit "ALT ChangeCompany Lib";

    local procedure Initialize()
    var
        Row: Record "TFC Row";
        Line: Record "TFC Line";
    begin
        Row.DeleteAll();
        Line.DeleteAll();
        Lib.DeleteCompany();
        Lib.InsertCompany();
        Line.ChangeCompany(Lib.CompanyNameUnderTest());
        Line.DeleteAll();
        AddLine('', 1, 50, DMY2Date(1, 1, 2026), 'SESSION');
        AddLine('', 2, 52, DMY2Date(2, 1, 2026), 'SESSION2');
        AddLine(Lib.CompanyNameUnderTest(), 1, 20000, DMY2Date(1, 1, 2026), 'OTHER');
        AddLine(Lib.CompanyNameUnderTest(), 2, 30000, DMY2Date(2, 1, 2026), 'OTHER2');
        AddLine(Lib.CompanyNameUnderTest(), 3, 52000, DMY2Date(3, 1, 2026), 'OTHER3');
    end;

    local procedure AddLine(Company: Text[30]; LineNo: Integer; Amount: Decimal; Day: Date; Txt: Text[20])
    var
        Line: Record "TFC Line";
    begin
        if Company <> '' then
            Line.ChangeCompany(Company);
        Line."Row Id" := 1;
        Line."Line No." := LineNo;
        Line.Amount := Amount;
        Line.Day := Day;
        Line.Txt := Txt;
        Line.Insert();
    end;

    local procedure NewTemp(var Row: Record "TFC Row" temporary)
    begin
        Row.Init();
        Row.Id := 1;
        Row.Insert();
    end;

    local procedure Where(Company: Text): Text
    begin
        if Company = CompanyName() then
            exit('session');
        if Company = Lib.CompanyNameUnderTest() then
            exit('other');
        exit(Company);
    end;

    local procedure Calc(var Row: Record "TFC Row"): Text
    begin
        Row.CalcFields(SumF, CntF, ExF, MinF, MaxF, AvgF, LkF);
        exit(StrSubstNo('%1 %2 %3 %4 %5 %6 %7 %8', Where(Row.CurrentCompany()), Format(Row.SumF, 0, 9), Row.CntF,
            Format(Row.ExF, 0, 9), Format(Row.MinF, 0, 9), Format(Row.MaxF, 0, 9), Format(Row.AvgF, 0, 9), Row.LkF));
    end;

    local procedure SessionValues(): Text
    begin
        exit('session 102 2 true 50 52 51 SESSION');
    end;

    local procedure OtherValues(): Text
    begin
        exit('other 102000 3 true 20000 52000 34000 OTHER');
    end;

    [Test]
    procedure Record_CalcFields_TemporaryAfterChangeCompany_ReadsThatCompany()
    // CLAIM: sum, count, exist, min, max, average and lookup FlowFields of a temporary record read the company that ChangeCompany named; before ChangeCompany they read the session company.
    var
        TempRow: Record "TFC Row" temporary;
        TempBefore: Record "TFC Row" temporary;
    begin
        Initialize();
        NewTemp(TempRow);
        Assert.AreEqual(SessionValues(), Calc(TempRow), 'before ChangeCompany');
        TempRow.ChangeCompany(Lib.CompanyNameUnderTest());
        Assert.AreEqual(OtherValues(), Calc(TempRow), 'after ChangeCompany');
        TempBefore.ChangeCompany(Lib.CompanyNameUnderTest());
        NewTemp(TempBefore);
        Assert.AreEqual(OtherValues(), Calc(TempBefore), 'ChangeCompany before Insert');
        Lib.DeleteCompany();
    end;

    [Test]
    procedure Record_CalcFields_TemporaryChangedBack_ReadsSessionCompany()
    // CLAIM: ChangeCompany() and ChangeCompany(CompanyName()) make the FlowFields of a temporary record read the session company again.
    var
        TempRow: Record "TFC Row" temporary;
    begin
        Initialize();
        NewTemp(TempRow);
        TempRow.ChangeCompany(Lib.CompanyNameUnderTest());
        Assert.AreEqual(OtherValues(), Calc(TempRow), 'control: other company');
        TempRow.ChangeCompany();
        Assert.AreEqual(SessionValues(), Calc(TempRow), 'ChangeCompany()');
        TempRow.ChangeCompany(Lib.CompanyNameUnderTest());
        TempRow.ChangeCompany(CompanyName());
        Assert.AreEqual(SessionValues(), Calc(TempRow), 'ChangeCompany(CompanyName())');
        Lib.DeleteCompany();
    end;

    [Test]
    procedure Record_SetAutoCalcFields_TemporaryAfterChangeCompany_ReadsThatCompany()
    // CLAIM: SetAutoCalcFields with FindFirst and with Get, and a FlowFilter, on a temporary record after ChangeCompany read the named company.
    var
        TempRow: Record "TFC Row" temporary;
    begin
        Initialize();
        NewTemp(TempRow);
        TempRow.ChangeCompany(Lib.CompanyNameUnderTest());
        TempRow.SetAutoCalcFields(SumF, CntF);
        TempRow.FindFirst();
        Assert.AreEqual(102000, TempRow.SumF, 'FindFirst');
        Assert.AreEqual(3, TempRow.CntF, 'FindFirst count');
        Clear(TempRow.SumF);
        TempRow.Get(1);
        Assert.AreEqual(102000, TempRow.SumF, 'Get');
        TempRow.SetAutoCalcFields();
        TempRow.SetRange("Date Filter", DMY2Date(1, 1, 2026));
        TempRow.CalcFields(SumF);
        Assert.AreEqual(20000, TempRow.SumF, 'FlowFilter');
        Lib.DeleteCompany();
    end;

    [Test]
    procedure Record_SetRange_FlowFieldOfTemporaryAfterChangeCompany_FiltersOnThatCompany()
    // CLAIM: a filter on a FlowField of a temporary record after ChangeCompany compares with the sum of the named company.
    var
        TempRow: Record "TFC Row" temporary;
    begin
        Initialize();
        NewTemp(TempRow);
        TempRow.ChangeCompany(Lib.CompanyNameUnderTest());
        TempRow.SetRange(SumF, 102000);
        Assert.AreEqual(1, TempRow.Count(), 'other company sum');
        TempRow.SetRange(SumF, 102);
        Assert.AreEqual(0, TempRow.Count(), 'session company sum');
        Lib.DeleteCompany();
    end;

    [Test]
    procedure FieldRef_CalcField_TemporaryRecordRefAfterChangeCompany_ReadsThatCompany()
    // CLAIM: FieldRef.CalcField reads the named company on a temporary RecordRef after RecordRef.ChangeCompany, and also after GetTable of a temporary record that did ChangeCompany, although that RecordRef reports the session company.
    var
        TempRow: Record "TFC Row" temporary;
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        Initialize();
        RecRef.Open(Database::"TFC Row", true);
        RecRef.ChangeCompany(Lib.CompanyNameUnderTest());
        RecRef.Field(1).Value := 1;
        RecRef.Insert();
        FldRef := RecRef.Field(2);
        FldRef.CalcField();
        Assert.AreEqual('other 102000', Where(RecRef.CurrentCompany()) + ' ' + Format(FldRef.Value, 0, 9), 'RecordRef.ChangeCompany');
        RecRef.Close();
        NewTemp(TempRow);
        TempRow.ChangeCompany(Lib.CompanyNameUnderTest());
        RecRef.GetTable(TempRow);
        FldRef := RecRef.Field(2);
        FldRef.CalcField();
        Assert.AreEqual('session 102000', Where(RecRef.CurrentCompany()) + ' ' + Format(FldRef.Value, 0, 9), 'GetTable');
        Lib.DeleteCompany();
    end;

    [Test]
    procedure Page_TemporarySourceTable_ChangeCompanyInOnOpenPage_ShowsThatCompany()
    // CLAIM: a page with a temporary source table that calls ChangeCompany in OnOpenPage shows the FlowFields of the named company.
    var
        Card: Page "TFC Temp Card";
        TestCard: TestPage "TFC Temp Card";
    begin
        Initialize();
        Card.SetOther(Lib.CompanyNameUnderTest());
        TestCard.Trap();
        Card.Run();
        Assert.AreEqual(102000, TestCard.SumF.AsDecimal(), 'sum');
        Assert.AreEqual(3, TestCard.CntF.AsInteger(), 'count');
        Assert.AreEqual('OTHER', TestCard.LkF.Value(), 'lookup');
        TestCard.Close();
        Lib.DeleteCompany();
    end;

    [Test]
    procedure Record_Copy_ShareTableOfTemporaryAfterChangeCompany_CalculatesThatCompany()
    // CLAIM: Copy(Source, true) of a temporary record that did ChangeCompany calculates the named company while CurrentCompany() of the copy is the session company; := and Copy without ShareTable calculate the session company. ChangeCompany on a ShareTable copy leaves its source in the session company.
    var
        TempRow: Record "TFC Row" temporary;
        Assigned: Record "TFC Row" temporary;
        Copied: Record "TFC Row" temporary;
        Shared: Record "TFC Row" temporary;
        Source: Record "TFC Row" temporary;
        SharedChanged: Record "TFC Row" temporary;
    begin
        Initialize();
        NewTemp(TempRow);
        TempRow.ChangeCompany(Lib.CompanyNameUnderTest());
        Assigned := TempRow;
        Assert.AreEqual(SessionValues(), Calc(Assigned), ':=');
        Copied.Copy(TempRow);
        Assert.AreEqual(SessionValues(), Calc(Copied), 'Copy');
        Shared.Copy(TempRow, true);
        Shared.Get(1);
        Assert.AreEqual('session 102000 3 true 20000 52000 34000 OTHER', Calc(Shared), 'Copy ShareTable');
        NewTemp(Source);
        SharedChanged.Copy(Source, true);
        SharedChanged.ChangeCompany(Lib.CompanyNameUnderTest());
        SharedChanged.Get(1);
        Assert.AreEqual(OtherValues(), Calc(SharedChanged), 'ChangeCompany on the ShareTable copy');
        Source.Get(1);
        Assert.AreEqual(SessionValues(), Calc(Source), 'its source');
        Lib.DeleteCompany();
    end;

    [Test]
    procedure Record_Assign_IntoTemporaryRecord_KeepsTheCompanyOfTheTarget()
    // CLAIM: := keeps the company of the temporary target: a target that did ChangeCompany calculates that company, and a target without it calculates the session company although the stored source did ChangeCompany.
    var
        Source: Record "TFC Row" temporary;
        Target: Record "TFC Row" temporary;
        FromStored: Record "TFC Row" temporary;
        Stored: Record "TFC Row";
    begin
        Initialize();
        NewTemp(Source);
        Target.ChangeCompany(Lib.CompanyNameUnderTest());
        Target := Source;
        Assert.AreEqual(OtherValues(), Calc(Target), 'target changed');
        Stored.ChangeCompany(Lib.CompanyNameUnderTest());
        Stored.Id := 1;
        Assert.AreEqual(OtherValues(), Calc(Stored), 'control: stored source');
        FromStored := Stored;
        Assert.AreEqual(SessionValues(), Calc(FromStored), 'stored source, plain target');
        Lib.DeleteCompany();
    end;

    [Test]
    procedure Record_CalcFields_TableTypeTemporaryAfterChangeCompany_ReadsSessionCompany()
    // CLAIM: on a table with TableType = Temporary, CalcFields after ChangeCompany reads the session company although CurrentCompany() is the named company.
    var
        TempKind: Record "TFC Temp Kind";
    begin
        Initialize();
        TempKind.ChangeCompany(Lib.CompanyNameUnderTest());
        TempKind.Id := 1;
        TempKind.Insert();
        TempKind.CalcFields(SumF);
        Assert.AreEqual('other 102', Where(TempKind.CurrentCompany()) + ' ' + Format(TempKind.SumF, 0, 9), 'TableType Temporary');
        Lib.DeleteCompany();
    end;
}
