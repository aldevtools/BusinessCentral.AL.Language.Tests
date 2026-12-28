// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-lookup-method
// Scope: in-scope (Cloud). TestField.Lookup with a ModalPageHandler.
// Fixtures used: Probe Observer (codeunit 69160), SH Trace (codeunit 53001); own tables 67710, 67711, 67712, 67713, 67714, 67715; pages 67738, 67739, 67740, 67741, 67742, 67743; codeunit 67253
// local object: the lookup list's editability and the relation are what the cells vary
// Area: the lookup of a TableRelation with where() onto a list that is editable (al-runner issue 12007), as
//   LookupRelationWhere.al and LookupRelationWhereLists.al measure it onto lists with Editable = false.
// The values are those BC 27.5, 28.5 and 29.0 produced alike.
// Not measured: a list with CardPageId or a page extension, a ListPart host.
// BC versions: 27, 28, 29

table 67710 "ELW Unit"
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

table 67711 "ELW Line"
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


page 67738 "ELW Units"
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

page 67739 "ELW Card"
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

table 67712 "ELW Traced Ed"
{
    DataClassification = SystemMetadata;
    LookupPageId = "ELW Traced Ed";

    fields
    {
        field(1; "Item No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; "Code"; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Item No.", "Code") { Clustered = true; }
    }
}

page 67740 "ELW Traced Ed"
{
    PageType = List;
    SourceTable = "ELW Traced Ed";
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

    trigger OnInit()
    var
        Log: Codeunit "SH Trace";
    begin
        Inits += 1;
        Log.Add('init ' + Format(Inits));
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "SH Trace";
    begin
        Opens += 1;
        Log.Add('open ' + CurrPage.ObjectId(false) + ' ' + Format(Opens) + ' ed=' + Format(CurrPage.Editable()));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('get ' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('curr ' + Rec."Code");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('query ' + Format(CloseAction));
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('closed ' + Format(Opens));
    end;

    var
        Inits: Integer;
        Opens: Integer;
}

table 67713 "ELW Traced RO"
{
    DataClassification = SystemMetadata;
    LookupPageId = "ELW Traced RO";

    fields
    {
        field(1; "Item No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; "Code"; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Item No.", "Code") { Clustered = true; }
    }
}

page 67741 "ELW Traced RO"
{
    PageType = List;
    SourceTable = "ELW Traced RO";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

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

    trigger OnInit()
    var
        Log: Codeunit "SH Trace";
    begin
        Inits += 1;
        Log.Add('init ' + Format(Inits));
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "SH Trace";
    begin
        Opens += 1;
        Log.Add('open ' + CurrPage.ObjectId(false) + ' ' + Format(Opens) + ' ed=' + Format(CurrPage.Editable()));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('get ' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('curr ' + Rec."Code");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('query ' + Format(CloseAction));
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('closed ' + Format(Opens));
    end;

    var
        Inits: Integer;
        Opens: Integer;
}

table 67714 "ELW Traced Fix"
{
    DataClassification = SystemMetadata;
    LookupPageId = "ELW Traced Fix";

    fields
    {
        field(1; "Item No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; "Code"; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Item No.", "Code") { Clustered = true; }
    }
}

page 67742 "ELW Traced Fix"
{
    PageType = List;
    SourceTable = "ELW Traced Fix";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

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

    trigger OnInit()
    var
        Log: Codeunit "SH Trace";
    begin
        Inits += 1;
        Log.Add('init ' + Format(Inits));
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "SH Trace";
    begin
        Opens += 1;
        Log.Add('open ' + CurrPage.ObjectId(false) + ' ' + Format(Opens) + ' ed=' + Format(CurrPage.Editable()));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('get ' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('curr ' + Rec."Code");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('query ' + Format(CloseAction));
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('closed ' + Format(Opens));
    end;

    var
        Inits: Integer;
        Opens: Integer;
}

table 67715 "ELW Traced Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; "Item No."; Code[20]) { DataClassification = SystemMetadata; }
        field(3; WhereEd; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "ELW Traced Ed"."Code" where("Item No." = field("Item No."));
        }
        field(4; PlainEd; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "ELW Traced Ed"."Code";
        }
        field(5; WhereRO; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "ELW Traced RO"."Code" where("Item No." = field("Item No."));
        }
        field(6; WhereFix; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "ELW Traced Fix"."Code" where("Item No." = field("Item No."));
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 67743 "ELW Traced Card"
{
    PageType = Card;
    SourceTable = "ELW Traced Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field("Item No."; Rec."Item No.") { ApplicationArea = All; }
            field(WhereEd; Rec.WhereEd) { ApplicationArea = All; }
            field(PlainEd; Rec.PlainEd) { ApplicationArea = All; }
            field(WhereRO; Rec.WhereRO) { ApplicationArea = All; }
            field(WhereFix; Rec.WhereFix) { ApplicationArea = All; }
        }
    }
}

codeunit 67253 "ELW Editable Where"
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

    local procedure CloseAndObserve(TestName: Text; var P: TestPage "ELW Card"; Outcome: Text; Value: Text; LineNo: Code[20])
    var
        Line: Record "ELW Line";
        Stored: Text;
    begin
        // Lookup, Close and the opens are called directly: the card writes its record, which a TryFunction would refuse.
        P.Close();
        if Line.Get(LineNo) then
            Stored := Line."Unit Code" + '/' + Line."Const Code" + '/' + Line."Filter Code";
        Observer.Observe(TestName, 'outcome=' + Outcome + ' value=' + Value + ' stored=' + Stored + ' list=' + Seen + ' log=' + Log.Joined());
    end;

    // CLAIM: A where() lookup onto an editable list shows the filtered rows, and OK writes the row the handler stands on.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_EditableListOkFirstRow_WritesIt()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok1';
        P.OpenEdit();
        P.GoToKey('LINE');
        ClearLastError();
        P."Unit Code".Lookup();
        Outcome += 'ok,';
        Value := P."Unit Code".Value();
        CloseAndObserve('TestField_Lookup_EditableListOkFirstRow_WritesIt', P, Outcome, Value, 'LINE');
        Observer.Expect('TestField_Lookup_EditableListOkFirstRow_WritesIt', 'outcome=ok, value=BOX stored=BOX// list=at=BOX rows=BOX,PALLET, editable=No tpfilter=BIKE; log=list open filters=0:Item No.: BIKE  lookup=No editable=Yes;list open filters=0:Item No.: BIKE  lookup=No editable=No;list close LookupOK;validate BOX;');
        Observer.Verify();
    end;

    // CLAIM: OK after moving to the second filtered row writes that row to the field.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_EditableListOkSecondRow_WritesIt()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        P.OpenEdit();
        P.GoToKey('LINE');
        ClearLastError();
        P."Unit Code".Lookup();
        Outcome += 'ok,';
        Value := P."Unit Code".Value();
        CloseAndObserve('TestField_Lookup_EditableListOkSecondRow_WritesIt', P, Outcome, Value, 'LINE');
        Observer.Expect('TestField_Lookup_EditableListOkSecondRow_WritesIt', 'outcome=ok, value=PALLET stored=PALLET// list=at=BOX rows=BOX,PALLET, editable=No tpfilter=BIKE; log=list open filters=0:Item No.: BIKE  lookup=No editable=Yes;list open filters=0:Item No.: BIKE  lookup=No editable=No;list close LookupOK;validate PALLET;');
        Observer.Verify();
    end;

    // CLAIM: Cancel on a where() lookup leaves the field unchanged.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_EditableListCancel_WritesNothing()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'cancel';
        P.OpenEdit();
        P.GoToKey('LINE');
        ClearLastError();
        P."Unit Code".Lookup();
        Outcome += 'ok,';
        Value := P."Unit Code".Value();
        CloseAndObserve('TestField_Lookup_EditableListCancel_WritesNothing', P, Outcome, Value, 'LINE');
        Observer.Expect('TestField_Lookup_EditableListCancel_WritesNothing', 'outcome=ok, value= stored=// list=at=BOX rows=BOX,PALLET, editable=No tpfilter=BIKE; log=list open filters=0:Item No.: BIKE  lookup=No editable=Yes;list open filters=0:Item No.: BIKE  lookup=No editable=No;list close LookupCancel;');
        Observer.Verify();
    end;

    // CLAIM: Close() on a where() lookup writes the row the handler stands on.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_EditableListClose_WritesTheRow()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'close';
        P.OpenEdit();
        P.GoToKey('LINE');
        ClearLastError();
        P."Unit Code".Lookup();
        Outcome += 'ok,';
        Value := P."Unit Code".Value();
        CloseAndObserve('TestField_Lookup_EditableListClose_WritesTheRow', P, Outcome, Value, 'LINE');
        Observer.Expect('TestField_Lookup_EditableListClose_WritesTheRow', 'outcome=ok, value=PALLET stored=PALLET// list=at=BOX rows=BOX,PALLET, editable=No tpfilter=BIKE; log=list open filters=0:Item No.: BIKE  lookup=No editable=Yes;list open filters=0:Item No.: BIKE  lookup=No editable=No;list close LookupCancel;validate PALLET;');
        Observer.Verify();
    end;

    // CLAIM: A handler that returns without closing writes the row it stands on.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_EditableListHandlerReturns_WritesTheRow()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'return';
        P.OpenEdit();
        P.GoToKey('LINE');
        ClearLastError();
        P."Unit Code".Lookup();
        Outcome += 'ok,';
        Value := P."Unit Code".Value();
        CloseAndObserve('TestField_Lookup_EditableListHandlerReturns_WritesTheRow', P, Outcome, Value, 'LINE');
        Observer.Expect('TestField_Lookup_EditableListHandlerReturns_WritesTheRow', 'outcome=ok, value=PALLET stored=PALLET// list=at=BOX rows=BOX,PALLET, editable=No tpfilter=BIKE; log=list open filters=0:Item No.: BIKE  lookup=No editable=Yes;list open filters=0:Item No.: BIKE  lookup=No editable=No;list close LookupCancel;validate PALLET;');
        Observer.Verify();
    end;

    // CLAIM: A second where() lookup opens on the row that holds the field value.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_EditableListTwice_OpensOnHeldRow()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        P.OpenEdit();
        P.GoToKey('LINE');
        ClearLastError();
        P."Unit Code".Lookup();
        Outcome += 'ok,';
        ClearLastError();
        P."Unit Code".Lookup();
        Outcome += 'ok,';
        Value := P."Unit Code".Value();
        CloseAndObserve('TestField_Lookup_EditableListTwice_OpensOnHeldRow', P, Outcome, Value, 'LINE');
        Observer.Expect('TestField_Lookup_EditableListTwice_OpensOnHeldRow', 'outcome=ok,ok, value=PALLET stored=PALLET// list=at=BOX rows=BOX,PALLET, editable=No tpfilter=BIKE;at=PALLET rows=BOX,PALLET, editable=No tpfilter=BIKE; log=list open filters=0:Item No.: BIKE  lookup=No editable=Yes;list open filters=0:Item No.: BIKE  lookup=No editable=No;list close LookupOK;validate PALLET;list open filters=0:Item No.: BIKE  lookup=No editable=Yes;list open filters=0:Item No.: BIKE  lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    // CLAIM: Picking another row over a held value writes it and runs OnValidate.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_HeldRowPickAnother_WritesIt()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'okhere';
        P.OpenEdit();
        P.GoToKey('LINE');
        P."Unit Code".SetValue('BOX');
        ClearLastError();
        P."Unit Code".Lookup();
        Outcome += 'ok,';
        Value := P."Unit Code".Value();
        CloseAndObserve('TestField_Lookup_HeldRowPickAnother_WritesIt', P, Outcome, Value, 'LINE');
        Observer.Expect('TestField_Lookup_HeldRowPickAnother_WritesIt', 'outcome=ok, value=PALLET stored=PALLET// list=at=BOX rows=BOX,PALLET, editable=No tpfilter=BIKE; log=validate BOX;list open filters=0:Item No.: BIKE  lookup=No editable=Yes;list open filters=0:Item No.: BIKE  lookup=No editable=No;list close LookupOK;validate PALLET;');
        Observer.Verify();
    end;

    // CLAIM: A blank field in where(field()) filters the list on blank.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_BlankFilterField_FiltersOnBlank()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'okhere';
        P.OpenEdit();
        P.GoToKey('LINE');
        P."Item No.".SetValue('');
        ClearLastError();
        P."Unit Code".Lookup();
        Outcome += 'ok,';
        Value := P."Unit Code".Value();
        CloseAndObserve('TestField_Lookup_BlankFilterField_FiltersOnBlank', P, Outcome, Value, 'LINE');
        Observer.Expect('TestField_Lookup_BlankFilterField_FiltersOnBlank', 'outcome=ok, value=EACH stored=EACH// list=at=EACH rows=EACH, editable=No tpfilter=''''; log=list open filters=0:Item No.: ''''  lookup=No editable=Yes;list open filters=0:Item No.: ''''  lookup=No editable=No;list close LookupOK;validate EACH;');
        Observer.Verify();
    end;

    // CLAIM: A where() lookup with no matching row has no OK action.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_NoMatchingRow_OffersNoOk()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'okhere';
        P.OpenEdit();
        P.GoToKey('LINE');
        P."Item No.".SetValue('NONE');
        ClearLastError();
        P."Unit Code".Lookup();
        Outcome += 'ok,';
        Value := P."Unit Code".Value();
        CloseAndObserve('TestField_Lookup_NoMatchingRow_OffersNoOk', P, Outcome, Value, 'LINE');
        Observer.Expect('TestField_Lookup_NoMatchingRow_OffersNoOk', 'outcome=ok, value= stored=// list=at= rows= editable=No tpfilter=NONE;ok error The built-in action = OK is not found on the page.; log=list open filters=0:Item No.: NONE  lookup=No editable=Yes;list open filters=0:Item No.: NONE  lookup=No editable=No;list close LookupCancel;');
        Observer.Verify();
    end;

    // CLAIM: A card opened with OpenView writes the picked row to the field.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_CardOpenView_WritesTheRow()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        P.OpenView();
        P.GoToKey('LINE');
        ClearLastError();
        P."Unit Code".Lookup();
        Outcome += 'ok,';
        Value := P."Unit Code".Value();
        CloseAndObserve('TestField_Lookup_CardOpenView_WritesTheRow', P, Outcome, Value, 'LINE');
        Observer.Expect('TestField_Lookup_CardOpenView_WritesTheRow', 'outcome=ok, value=PALLET stored=PALLET// list=at=BOX rows=BOX,PALLET, editable=No tpfilter=BIKE; log=list open filters=0:Item No.: BIKE  lookup=No editable=Yes;list open filters=0:Item No.: BIKE  lookup=No editable=No;list close LookupOK;validate PALLET;');
        Observer.Verify();
    end;

    // CLAIM: A card opened with OpenNew writes the picked row to the field.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_CardOpenNew_WritesTheRow()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        P.OpenNew();
        P."No.".SetValue('NEW');
        P."Item No.".SetValue('BIKE');
        ClearLastError();
        P."Unit Code".Lookup();
        Outcome += 'ok,';
        Value := P."Unit Code".Value();
        CloseAndObserve('TestField_Lookup_CardOpenNew_WritesTheRow', P, Outcome, Value, 'NEW');
        Observer.Expect('TestField_Lookup_CardOpenNew_WritesTheRow', 'outcome=ok, value=PALLET stored=PALLET// list=at=BOX rows=BOX,PALLET, editable=No tpfilter=BIKE; log=list open filters=0:Item No.: BIKE  lookup=No editable=Yes;list open filters=0:Item No.: BIKE  lookup=No editable=No;list close LookupOK;validate PALLET;');
        Observer.Verify();
    end;

    // CLAIM: where(const()) filters the list on the constant, not on the line value.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_ConstCondition_WritesTheRow()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        P.OpenEdit();
        P.GoToKey('LINE');
        P."Item No.".SetValue('CAR');
        ClearLastError();
        P."Const Code".Lookup();
        Outcome += 'ok,';
        Value := P."Const Code".Value();
        CloseAndObserve('TestField_Lookup_ConstCondition_WritesTheRow', P, Outcome, Value, 'LINE');
        Observer.Expect('TestField_Lookup_ConstCondition_WritesTheRow', 'outcome=ok, value=PALLET stored=/PALLET/ list=at=BOX rows=BOX,PALLET, editable=No tpfilter=BIKE; log=list open filters=0:Item No.: BIKE  lookup=No editable=Yes;list open filters=0:Item No.: BIKE  lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    // CLAIM: where(filter()) filters the list on the filter expression.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_FilterCondition_WritesTheRow()
    var
        P: TestPage "ELW Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        P.OpenEdit();
        P.GoToKey('LINE');
        ClearLastError();
        P."Filter Code".Lookup();
        Outcome += 'ok,';
        Value := P."Filter Code".Value();
        CloseAndObserve('TestField_Lookup_FilterCondition_WritesTheRow', P, Outcome, Value, 'LINE');
        Observer.Expect('TestField_Lookup_FilterCondition_WritesTheRow', 'outcome=ok, value=CRATE stored=//CRATE list=at=EACH rows=EACH,CRATE, editable=No tpfilter=CAR|''''; log=list open filters=0:Item No.: CAR|''''  lookup=No editable=Yes;list open filters=0:Item No.: CAR|''''  lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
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
                // OK on the row where the walk above ended (the last row), not on the row the lookup opened on.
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

    // CLAIM: A where() lookup onto an editable list runs OnInit and OnOpenPage on two page instances.
    [Test]
    [HandlerFunctions('TracedEd')]
    procedure TestField_Lookup_WhereEditableList_OpensTwoInstances()
    var
        P: TestPage "ELW Traced Card";
        Value: Text;
    begin
        InitializeTraced();
        P.OpenEdit();
        P.GoToKey('LINE');
        Log.Reset();
        P.WhereEd.Lookup();
        Value := P.WhereEd.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_WhereEditableList_OpensTwoInstances', 'value=' + Value + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_WhereEditableList_OpensTwoInstances', 'value=A log=init 1;open Page 67740 1 ed=Yes;init 1;open Page 67740 1 ed=No;get A;get B;get A;get A;curr A;handler;query LookupOK;closed 1;');
        Observer.Verify();
    end;

    // CLAIM: A lookup without where() onto an editable list runs OnInit and OnOpenPage on two page instances.
    [Test]
    [HandlerFunctions('TracedEd')]
    procedure TestField_Lookup_PlainEditableList_OpensTwoInstances()
    var
        P: TestPage "ELW Traced Card";
        Value: Text;
    begin
        InitializeTraced();
        P.OpenEdit();
        P.GoToKey('LINE');
        Log.Reset();
        P.PlainEd.Lookup();
        Value := P.PlainEd.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_PlainEditableList_OpensTwoInstances', 'value=' + Value + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_PlainEditableList_OpensTwoInstances', 'value=A log=init 1;open Page 67740 1 ed=Yes;init 1;open Page 67740 1 ed=No;get A;get B;get A;get A;curr A;handler;query LookupOK;closed 1;');
        Observer.Verify();
    end;

    // CLAIM: A where() lookup onto a read-only list runs OnInit and OnOpenPage on two page instances.
    [Test]
    [HandlerFunctions('TracedRO')]
    procedure TestField_Lookup_WhereReadOnlyList_OpensTwoInstances()
    var
        P: TestPage "ELW Traced Card";
        Value: Text;
    begin
        InitializeTraced();
        P.OpenEdit();
        P.GoToKey('LINE');
        Log.Reset();
        P.WhereRO.Lookup();
        Value := P.WhereRO.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_WhereReadOnlyList_OpensTwoInstances', 'value=' + Value + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_WhereReadOnlyList_OpensTwoInstances', 'value=A log=init 1;open Page 67741 1 ed=No;init 1;open Page 67741 1 ed=No;get A;get B;get A;get A;curr A;handler;query LookupOK;closed 1;');
        Observer.Verify();
    end;

    // CLAIM: A where() lookup onto a list that allows no changes runs OnInit and OnOpenPage on two page instances.
    [Test]
    [HandlerFunctions('TracedFix')]
    procedure TestField_Lookup_WhereFixedList_OpensTwoInstances()
    var
        P: TestPage "ELW Traced Card";
        Value: Text;
    begin
        InitializeTraced();
        P.OpenEdit();
        P.GoToKey('LINE');
        Log.Reset();
        P.WhereFix.Lookup();
        Value := P.WhereFix.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_WhereFixedList_OpensTwoInstances', 'value=' + Value + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_WhereFixedList_OpensTwoInstances', 'value=A log=init 1;open Page 67742 1 ed=No;init 1;open Page 67742 1 ed=No;get A;get B;get A;get A;curr A;handler;query LookupOK;closed 1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure TracedEd(var L: TestPage "ELW Traced Ed")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('handler');
        L.First();
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure TracedRO(var L: TestPage "ELW Traced RO")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('handler');
        L.First();
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure TracedFix(var L: TestPage "ELW Traced Fix")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('handler');
        L.First();
        L.OK().Invoke();
    end;

    local procedure InitializeTraced()
    var
        Ed: Record "ELW Traced Ed";
        RO: Record "ELW Traced RO";
        Fix: Record "ELW Traced Fix";
        Line: Record "ELW Traced Line";
    begin
        Ed.DeleteAll();
        RO.DeleteAll();
        Fix.DeleteAll();
        Line.DeleteAll();
        Ed."Item No." := 'BIKE';
        Ed."Code" := 'A';
        Ed.Insert();
        Ed."Code" := 'B';
        Ed.Insert();
        RO."Item No." := 'BIKE';
        RO."Code" := 'A';
        RO.Insert();
        RO."Code" := 'B';
        RO.Insert();
        Fix."Item No." := 'BIKE';
        Fix."Code" := 'A';
        Fix.Insert();
        Fix."Code" := 'B';
        Fix.Insert();
        Line."No." := 'LINE';
        Line."Item No." := 'BIKE';
        Line.Insert();
        Clear(Observer);
    end;
}
