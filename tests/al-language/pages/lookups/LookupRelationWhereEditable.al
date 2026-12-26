// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-lookup-method
// Scope: in-scope (Cloud). TestField.Lookup with a ModalPageHandler.
// Fixtures used: Probe Observer (codeunit 69160), SH Trace (codeunit 53001); own tables 51330 to 51331, pages 51330 to 51331, codeunit 51331
// local object: the lookup list's editability and the relation are what the cells vary
// Area: the lookup of a TableRelation with where(field()) onto a list that is editable (al-runner issue 12007), as
//   LookupRelationWhere.al and LookupRelationWhereLists.al measure it onto lists with Editable = false.
// Observe round: every test records its reading and ends with Finish().
// BC versions: 27, 28, 29

table 51330 "ELW Unit"
{
    DataClassification = SystemMetadata;
    LookupPageId = "ELW Units";

    fields
    {
        field(1; "Item No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; "Code"; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Item No.", "Code") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('insert ' + "Code");
    end;

    trigger OnModify()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('modify ' + "Code");
    end;
}

table 51331 "ELW Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; "Item No."; Code[20]) { DataClassification = SystemMetadata; }
        field(3; "Unit Code"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "ELW Unit"."Code" where("Item No." = field("Item No."));

            trigger OnValidate()
            var
                Log: Codeunit "SH Trace";
            begin
                Log.Add('validate ' + "Unit Code");
            end;
        }
        field(4; "Const Code"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "ELW Unit"."Code" where("Item No." = const('BIKE'));
        }
        field(5; "Filter Code"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "ELW Unit"."Code" where("Item No." = filter('CAR' | ''));
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}


page 51330 "ELW Units"
{
    PageType = List;
    SourceTable = "ELW Unit";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "SH Trace";
        Filters: Text;
        i: Integer;
    begin
        for i := 0 to 9 do begin
            Rec.FilterGroup(i);
            if Rec.GetFilters() <> '' then
                Filters += Format(i) + ':' + Rec.GetFilters() + ' ';
        end;
        Rec.FilterGroup(0);
        Log.Add('list open filters=' + Filters + ' lookup=' + Format(CurrPage.LookupMode()) + ' editable=' + Format(CurrPage.Editable()));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('list close ' + Format(CloseAction));
    end;
}

page 51331 "ELW Card"
{
    PageType = Card;
    SourceTable = "ELW Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field("Item No."; Rec."Item No.") { ApplicationArea = All; }
            field("Unit Code"; Rec."Unit Code") { ApplicationArea = All; }
            field("Const Code"; Rec."Const Code") { ApplicationArea = All; }
            field("Filter Code"; Rec."Filter Code") { ApplicationArea = All; }
        }
    }
}

codeunit 51331 "ELW Editable Where"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Act: Text;
        Seen: Text;

    local procedure Initialize()
    var
        Unit: Record "ELW Unit";
        Line: Record "ELW Line";
    begin
        Unit.DeleteAll();
        Line.DeleteAll();
        AddUnit('BIKE', 'BOX');
        AddUnit('BIKE', 'PALLET');
        AddUnit('CAR', 'CRATE');
        AddUnit('', 'EACH');
        Line."No." := 'LINE';
        Line."Item No." := 'BIKE';
        Line.Insert();
        Log.Reset();
        Clear(Observer);
        Seen := '';
        Act := '';
    end;

    local procedure AddUnit(ItemNo: Code[20]; UnitCode: Code[10])
    var
        Unit: Record "ELW Unit";
    begin
        Unit."Item No." := ItemNo;
        Unit."Code" := UnitCode;
        Unit.Insert();
    end;

    local procedure Finish(TestName: Text; var P: TestPage "ELW Card"; Outcome: Text; Value: Text; LineNo: Code[20])
    var
        Line: Record "ELW Line";
        Stored: Text;
    begin
        if not TryClose(P) then
            Outcome += ' close ' + GetLastErrorText();
        if Line.Get(LineNo) then
            Stored := Line."Unit Code" + '/' + Line."Const Code" + '/' + Line."Filter Code";
        Observer.Observe(TestName, 'outcome=' + Outcome + ' value=' + Value + ' stored=' + Stored + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Unit_Ok1()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok1';
        if not TryOpenEdit(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        P.GoToKey('LINE');
        ClearLastError();
        if TryLookupUnit(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P."Unit Code".Value();
        Finish('Unit_Ok1', P, Outcome, Value, 'LINE');
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Unit_Ok2()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not TryOpenEdit(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        P.GoToKey('LINE');
        ClearLastError();
        if TryLookupUnit(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P."Unit Code".Value();
        Finish('Unit_Ok2', P, Outcome, Value, 'LINE');
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Unit_Cancel()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'cancel';
        if not TryOpenEdit(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        P.GoToKey('LINE');
        ClearLastError();
        if TryLookupUnit(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P."Unit Code".Value();
        Finish('Unit_Cancel', P, Outcome, Value, 'LINE');
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Unit_Close()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'close';
        if not TryOpenEdit(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        P.GoToKey('LINE');
        ClearLastError();
        if TryLookupUnit(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P."Unit Code".Value();
        Finish('Unit_Close', P, Outcome, Value, 'LINE');
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Unit_Return()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'return';
        if not TryOpenEdit(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        P.GoToKey('LINE');
        ClearLastError();
        if TryLookupUnit(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P."Unit Code".Value();
        Finish('Unit_Return', P, Outcome, Value, 'LINE');
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Unit_OkTwice()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not TryOpenEdit(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        P.GoToKey('LINE');
        ClearLastError();
        if TryLookupUnit(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupUnit(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P."Unit Code".Value();
        Finish('Unit_OkTwice', P, Outcome, Value, 'LINE');
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Unit_Held()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'okhere';
        if not TryOpenEdit(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        P.GoToKey('LINE');
        P."Unit Code".SetValue('PALLET');
        ClearLastError();
        if TryLookupUnit(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P."Unit Code".Value();
        Finish('Unit_Held', P, Outcome, Value, 'LINE');
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Unit_BlankItem()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'okhere';
        if not TryOpenEdit(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        P.GoToKey('LINE');
        P."Item No.".SetValue('');
        ClearLastError();
        if TryLookupUnit(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P."Unit Code".Value();
        Finish('Unit_BlankItem', P, Outcome, Value, 'LINE');
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Unit_NoRows()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'okhere';
        if not TryOpenEdit(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        P.GoToKey('LINE');
        P."Item No.".SetValue('NONE');
        ClearLastError();
        if TryLookupUnit(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P."Unit Code".Value();
        Finish('Unit_NoRows', P, Outcome, Value, 'LINE');
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Unit_View()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not TryOpenView(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        P.GoToKey('LINE');
        ClearLastError();
        if TryLookupUnit(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P."Unit Code".Value();
        Finish('Unit_View', P, Outcome, Value, 'LINE');
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Unit_New()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not TryOpenNew(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        P."No.".SetValue('NEW');
        P."Item No.".SetValue('BIKE');
        ClearLastError();
        if TryLookupUnit(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P."Unit Code".Value();
        Finish('Unit_New', P, Outcome, Value, 'NEW');
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Const_Ok2()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not TryOpenEdit(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        P.GoToKey('LINE');
        ClearLastError();
        if TryLookupConst(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P."Const Code".Value();
        Finish('Const_Ok2', P, Outcome, Value, 'LINE');
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Filter_Ok2()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not TryOpenEdit(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        P.GoToKey('LINE');
        ClearLastError();
        if TryLookupFilter(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P."Filter Code".Value();
        Finish('Filter_Ok2', P, Outcome, Value, 'LINE');
    end;

    [ModalPageHandler]
    procedure Pick(var L: TestPage "ELW Units")
    var
        At: Text;
        Rows: Text;
        Steps: Integer;
    begin
        if not TryRead(L, At) then
            At := 'error ' + GetLastErrorText();
        if L.First() then
            repeat
                Rows += L."Code".Value() + ',';
                Steps += 1;
            until (not L.Next()) or (Steps > 8);
        Seen += 'at=' + At + ' rows=' + Rows + ' editable=' + Format(L.Editable()) + ' tpfilter=' + L.Filter.GetFilter("Item No.") + ';';
        case Act of
            'ok1':
                begin
                    L.First();
                    L.OK().Invoke();
                end;
            'ok2':
                begin
                    L.First();
                    L.Next();
                    L.OK().Invoke();
                end;
            'okhere':
                if not TryOk(L) then
                    Seen += 'ok error ' + GetLastErrorText() + ';';
            'cancel':
                begin
                    L.First();
                    L.Next();
                    L.Cancel().Invoke();
                end;
            'close':
                begin
                    L.First();
                    L.Next();
                    L.Close();
                end;
            'return':
                begin
                    L.First();
                    L.Next();
                end;
        end;
    end;

    [TryFunction]
    local procedure TryRead(var L: TestPage "ELW Units"; var At: Text)
    begin
        At := L."Code".Value();
    end;

    [TryFunction]
    local procedure TryOk(var L: TestPage "ELW Units")
    begin
        L.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryLookupUnit(var P: TestPage "ELW Card")
    begin
        P."Unit Code".Lookup();
    end;

    [TryFunction]
    local procedure TryLookupConst(var P: TestPage "ELW Card")
    begin
        P."Const Code".Lookup();
    end;

    [TryFunction]
    local procedure TryLookupFilter(var P: TestPage "ELW Card")
    begin
        P."Filter Code".Lookup();
    end;

    [TryFunction]
    local procedure TryOpenEdit(var P: TestPage "ELW Card")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryOpenView(var P: TestPage "ELW Card")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryOpenNew(var P: TestPage "ELW Card")
    begin
        P.OpenNew();
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "ELW Card")
    begin
        P.Close();
    end;
}
