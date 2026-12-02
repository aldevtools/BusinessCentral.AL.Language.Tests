// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 96004..96013 (XAV Line, XAV Line Ext, XAV Sales Line Ext, XAV Cfg,
//   XAV Changer, XAV Helper, XAV Subscriber, XAV Sales Sub, XAV Sales Helper, XAV Tests); Base Application's Sales Line "No." and
//   its Sales Header, Customer, Item and posting setup rows, which the Sales Line cells create and delete
// local object: the table and table extension procedures, the field trigger, the event subscribers and the changes made to the
//   record while the Validate runs are what is under test.
// Probe (al-runner issue 9498, follow-up to XRecTableProcRoutes.al): what xRec a table extension procedure and a table procedure
//   read when a subscriber of the platform event OnAfterValidateEvent calls them through a helper codeunit, and the record was
//   changed during the running Validate before they read. Every cell sets one change and the place where it happens ('T' in the
//   field's OnValidate trigger, 'S' in the subscriber, 'H' in the helper codeunit the subscriber calls, with the record by var),
//   then logs what was read ('T' the trigger's xRec at its start; 'A' the subscriber's xRec parameter; 'X' the table extension
//   procedure and 'B' the table procedure, both from the helper; 'P' and 'Q' the triggers of the fields Prio and Qty that a
//   Validate in the change runs). A record is logged as E<Entry No.>:<No.>/<Qty>/<Profile Code>/<Ext Profile Code> (the Ext
//   field belongs to the table extension). Before the Validate the stored row and the record variable hold E1:X/1/OLD/OLD; the
//   Validate assigns "No." := 'Y'. 'rec' is the record variable after the Validate, 'stored' the row read back.
// Cells:
//   - the changes: nothing; an assignment of a base field and of the extension field; Validate of another field; Validate of a
//     field whose trigger validates another field; Init; Modify and Modify(true) after an assignment; Get of the record's own key;
//     TransferFields from another record into Rec; Rec := another record; a Validate of the same field; Rename; a Modify of the
//     stored row by another variable, ModifyAll; Delete then Insert; each in the trigger, in the subscriber and in the helper;
//   - a record never inserted (Init, assignments, then Validate): no change, assignment, Init, Insert, Validate of another field,
//     in the trigger and in the helper;
//   - (Base Application's Sales Line "No.") a real Sales Line of an order, Type Item, "No." Validate to another item, with a
//     subscriber of OnAfterValidateEvent for "No." that calls a table extension procedure through a helper: the trigger runs Init
//     itself, nothing else, and the helper then validates Quantity, assigns Description and the extension field, modifies, or
//     runs Init.
// Facts: what each procedure reads of xRec, and the record after the Validate, per cell (the Expect lines of each test).
// BC versions: 27.5, 28.5, 29.0

table 96004 "XAV Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "No."; Code[20])
        {
            trigger OnValidate()
            var
                Cfg: Codeunit "XAV Cfg";
                Changer: Codeunit "XAV Changer";
            begin
                if not Cfg.Active() then
                    exit;
                Cfg.Add('T ' + Cfg.Fmt(xRec));
                if Cfg.TakeTurn('T') then
                    Changer.Apply(Rec, Cfg.Change());
            end;
        }
        field(3; Qty; Integer)
        {
            trigger OnValidate()
            var
                Cfg: Codeunit "XAV Cfg";
            begin
                if Cfg.Active() then
                    Cfg.Add('Q ' + Cfg.Fmt(xRec));
            end;
        }
        field(4; "Profile Code"; Code[20]) { }
        field(5; Prio; Integer)
        {
            trigger OnValidate()
            var
                Cfg: Codeunit "XAV Cfg";
            begin
                if Cfg.Active() then begin
                    Cfg.Add('P ' + Cfg.Fmt(xRec));
                    Validate(Qty, 9);
                end;
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    procedure BaseProc()
    var
        Cfg: Codeunit "XAV Cfg";
    begin
        Cfg.Add('B ' + Cfg.Fmt(xRec));
    end;
}

tableextension 96004 "XAV Line Ext" extends "XAV Line"
{
    fields
    {
        field(96004; "Ext Profile Code"; Code[20]) { }
    }

    procedure ExtProc()
    var
        Cfg: Codeunit "XAV Cfg";
    begin
        Cfg.Add('X ' + Cfg.Fmt(xRec));
    end;
}

tableextension 96005 "XAV Sales Line Ext" extends "Sales Line"
{
    fields
    {
        field(96005; "XAV Ext Code"; Code[20]) { }
    }

    procedure XavExtProc()
    var
        Cfg: Codeunit "XAV Cfg";
    begin
        Cfg.Add('X ' + Cfg.FmtSales(xRec));
    end;
}

codeunit 96004 "XAV Cfg"
{
    SingleInstance = true;

    var
        WhereV: Text;
        ChangeV: Text;
        Done: Boolean;
        Log: Text;

    procedure Setup(NewWhere: Text; NewChange: Text)
    begin
        WhereV := NewWhere;
        ChangeV := NewChange;
        Done := false;
        Log := '';
    end;

    procedure Active(): Boolean
    begin
        exit(WhereV <> '');
    end;

    procedure Change(): Text
    begin
        exit(ChangeV);
    end;

    procedure TakeTurn(At: Text): Boolean
    begin
        if WhereV <> At then
            exit(false);
        if Done then
            exit(false);
        Done := true;
        exit(true);
    end;

    procedure Add(Value: Text)
    begin
        Log += Value + '; ';
    end;

    procedure Take(): Text
    begin
        exit(Log);
    end;

    procedure FmtSales(R: Record "Sales Line"): Text
    begin
        exit(StrSubstNo('%1/%2/%3/%4', R."No.", R.Description, R.Quantity, R."XAV Ext Code"));
    end;

    procedure Fmt(R: Record "XAV Line"): Text
    begin
        exit(StrSubstNo('E%1:%2/%3/%4/%5', R."Entry No.", R."No.", R.Qty, R."Profile Code", R."Ext Profile Code"));
    end;
}

codeunit 96005 "XAV Changer"
{
    procedure Apply(var Line: Record "XAV Line"; What: Text)
    var
        Other: Record "XAV Line";
    begin
        case What of
            'none':
                ;
            'assign':
                begin
                    Line."Profile Code" := 'NEW';
                    Line."Ext Profile Code" := 'NEW';
                end;
            'validate-other':
                Line.Validate(Qty, 7);
            'validate-chain':
                Line.Validate(Prio, 5);
            'init':
                Line.Init();
            'modify':
                begin
                    Line."Profile Code" := 'MOD';
                    Line."Ext Profile Code" := 'MOD';
                    Line.Modify();
                end;
            'modify-true':
                begin
                    Line."Profile Code" := 'MOD';
                    Line."Ext Profile Code" := 'MOD';
                    Line.Modify(true);
                end;
            'get':
                Line.Get(Line."Entry No.");
            'transferfields':
                begin
                    Other."Entry No." := 99;
                    Other."No." := 'TF';
                    Other.Qty := 55;
                    Other."Profile Code" := 'TF';
                    Other."Ext Profile Code" := 'TF';
                    Line.TransferFields(Other, false);
                end;
            'copy':
                begin
                    Other."Entry No." := Line."Entry No.";
                    Other."No." := 'CP';
                    Other.Qty := 44;
                    Other."Profile Code" := 'CP';
                    Other."Ext Profile Code" := 'CP';
                    Line := Other;
                end;
            'nested-same':
                Line.Validate("No.", 'Z');
            'rename':
                Line.Rename(2);
            'other-modify':
                begin
                    Other.Get(Line."Entry No.");
                    Other."Profile Code" := 'OTH';
                    Other."Ext Profile Code" := 'OTH';
                    Other.Modify();
                end;
            'modifyall':
                begin
                    Other.SetRange("Entry No.", Line."Entry No.");
                    Other.ModifyAll("Profile Code", 'ALL');
                    Other.ModifyAll("Ext Profile Code", 'ALL');
                end;
            'delete-insert':
                begin
                    Line.Delete();
                    Line.Insert();
                end;
            'insert':
                Line.Insert();
        end;
    end;
}

codeunit 96006 "XAV Helper"
{
    procedure Run(var Line: Record "XAV Line"; var xLine: Record "XAV Line")
    var
        Cfg: Codeunit "XAV Cfg";
        Changer: Codeunit "XAV Changer";
    begin
        if Cfg.TakeTurn('H') then
            Changer.Apply(Line, Cfg.Change());
        Line.ExtProc();
        Line.BaseProc();
    end;
}

codeunit 96007 "XAV Subscriber"
{
    [EventSubscriber(ObjectType::Table, Database::"XAV Line", 'OnAfterValidateEvent', 'No.', false, false)]
    local procedure OnAfterValidateNo(var Rec: Record "XAV Line"; var xRec: Record "XAV Line"; CurrFieldNo: Integer)
    var
        Cfg: Codeunit "XAV Cfg";
        Helper: Codeunit "XAV Helper";
        Changer: Codeunit "XAV Changer";
    begin
        if not Cfg.Active() then
            exit;
        Cfg.Add('A ' + Cfg.Fmt(xRec));
        if Cfg.TakeTurn('S') then
            Changer.Apply(Rec, Cfg.Change());
        Helper.Run(Rec, xRec);
    end;
}

codeunit 96008 "XAV Sales Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"Sales Line", 'OnAfterValidateEvent', 'No.', false, false)]
    local procedure OnAfterValidateNo(var Rec: Record "Sales Line"; var xRec: Record "Sales Line"; CurrFieldNo: Integer)
    var
        Cfg: Codeunit "XAV Cfg";
        Helper: Codeunit "XAV Sales Helper";
    begin
        if not Cfg.Active() then
            exit;
        Cfg.Add('A ' + Cfg.FmtSales(xRec));
        Helper.Run(Rec, xRec);
    end;
}

codeunit 96009 "XAV Sales Helper"
{
    procedure Run(var Line: Record "Sales Line"; var xLine: Record "Sales Line")
    var
        Cfg: Codeunit "XAV Cfg";
    begin
        if Cfg.TakeTurn('H') then
            case Cfg.Change() of
                'validate-other':
                    Line.Validate(Quantity, 3);
                'assign':
                    begin
                        Line.Description := 'HELPER';
                        Line."XAV Ext Code" := 'HELPER';
                    end;
                'modify':
                    begin
                        Line.Description := 'HELPER';
                        Line."XAV Ext Code" := 'HELPER';
                        Line.Modify();
                    end;
                'init':
                    Line.Init();
            end;
        Line.XavExtProc();
    end;
}

codeunit 96010 "XAV Tests"
{
    Subtype = Test;

    [Test]
    procedure Trigger_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('T', 'none', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Trigger_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('T', 'assign', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Trigger_ValidateOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('T', 'validate-other', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Trigger_ValidateChain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('T', 'validate-chain', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Trigger_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('T', 'init', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Trigger_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('T', 'modify', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Trigger_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('T', 'modify-true', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Trigger_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('T', 'get', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Trigger_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('T', 'transferfields', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Trigger_CopyRecord()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('T', 'copy', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Trigger_NestedSameField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('T', 'nested-same', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Trigger_Rename()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('T', 'rename', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Trigger_OtherVariableModify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('T', 'other-modify', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Trigger_ModifyAll()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('T', 'modifyall', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Trigger_DeleteInsert()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('T', 'delete-insert', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Subscriber_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S', 'none', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Subscriber_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S', 'assign', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Subscriber_ValidateOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S', 'validate-other', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Subscriber_ValidateChain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S', 'validate-chain', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Subscriber_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S', 'init', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Subscriber_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S', 'modify', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Subscriber_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S', 'modify-true', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Subscriber_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S', 'get', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Subscriber_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S', 'transferfields', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Subscriber_CopyRecord()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S', 'copy', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Subscriber_NestedSameField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S', 'nested-same', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Subscriber_Rename()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S', 'rename', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Subscriber_OtherVariableModify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S', 'other-modify', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Subscriber_ModifyAll()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S', 'modifyall', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Subscriber_DeleteInsert()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S', 'delete-insert', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Helper_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('H', 'none', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Helper_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('H', 'assign', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Helper_ValidateOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('H', 'validate-other', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Helper_ValidateChain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('H', 'validate-chain', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Helper_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('H', 'init', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Helper_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('H', 'modify', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Helper_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('H', 'modify-true', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Helper_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('H', 'get', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Helper_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('H', 'transferfields', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Helper_CopyRecord()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('H', 'copy', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Helper_NestedSameField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('H', 'nested-same', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Helper_Rename()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('H', 'rename', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Helper_OtherVariableModify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('H', 'other-modify', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Helper_ModifyAll()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('H', 'modifyall', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Helper_DeleteInsert()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('H', 'delete-insert', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Fresh_Trigger_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFresh('T', 'none', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Fresh_Trigger_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFresh('T', 'assign', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Fresh_Trigger_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFresh('T', 'init', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Fresh_Trigger_Insert()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFresh('T', 'insert', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Fresh_Trigger_ValidateOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFresh('T', 'validate-other', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Fresh_Helper_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFresh('H', 'none', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Fresh_Helper_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFresh('H', 'assign', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Fresh_Helper_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFresh('H', 'init', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Fresh_Helper_Insert()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFresh('H', 'insert', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Fresh_Helper_ValidateOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFresh('H', 'validate-other', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure SalesLineNo_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunSales('none', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure SalesLineNo_HelperAssign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunSales('assign', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure SalesLineNo_HelperValidateQuantity()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunSales('validate-other', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure SalesLineNo_HelperInit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunSales('init', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure SalesLineNo_HelperModify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunSales('modify', Observer);
        Observer.Finish();
    end;

    local procedure Run(WhereV: Text; ChangeV: Text; var Observer: Codeunit "Probe Observer")
    var
        Line: Record "XAV Line";
        Stored: Record "XAV Line";
        Cfg: Codeunit "XAV Cfg";
    begin
        Line.DeleteAll();
        Cfg.Setup('', '');
        Line.Init();
        Line."Entry No." := 1;
        Line."No." := 'X';
        Line.Qty := 1;
        Line."Profile Code" := 'OLD';
        Line."Ext Profile Code" := 'OLD';
        Line.Insert();
        Cfg.Setup(WhereV, ChangeV);
        Line.Validate("No.", 'Y');
        Observer.Observe('reads', Cfg.Take());
        Observer.Observe('rec', Cfg.Fmt(Line));
        Stored.SetRange("Entry No.", 1, 2);
        if Stored.FindFirst() then
            Observer.Observe('stored', Cfg.Fmt(Stored))
        else
            Observer.Observe('stored', 'none');
        Cfg.Setup('', '');
        Observer.Finish();
    end;

    local procedure RunFresh(WhereV: Text; ChangeV: Text; var Observer: Codeunit "Probe Observer")
    var
        Line: Record "XAV Line";
        Stored: Record "XAV Line";
        Cfg: Codeunit "XAV Cfg";
    begin
        Line.DeleteAll();
        Cfg.Setup('', '');
        Line.Init();
        Line."Entry No." := 1;
        Line."No." := 'X';
        Line.Qty := 1;
        Line."Profile Code" := 'OLD';
        Line."Ext Profile Code" := 'OLD';
        Cfg.Setup(WhereV, ChangeV);
        Line.Validate("No.", 'Y');
        Observer.Observe('reads', Cfg.Take());
        Observer.Observe('rec', Cfg.Fmt(Line));
        Stored.SetRange("Entry No.", 1, 2);
        if Stored.FindFirst() then
            Observer.Observe('stored', Cfg.Fmt(Stored))
        else
            Observer.Observe('stored', 'none');
        Cfg.Setup('', '');
        Line.DeleteAll();
        Observer.Finish();
    end;

    local procedure RunSales(ChangeV: Text; var Observer: Codeunit "Probe Observer")
    var
        Line: Record "Sales Line";
        Cfg: Codeunit "XAV Cfg";
        InsertedSetup: Boolean;
    begin
        InsertedSetup := SetupSales();
        Line.Init();
        Line."Document Type" := Line."Document Type"::Order;
        Line."Document No." := 'XAVORD1';
        Line."Line No." := 10000;
        Line.Type := Line.Type::Item;
        Line."No." := 'XAVOLD';
        Line.Description := 'OLD DESC';
        Line.Quantity := 5;
        Line."XAV Ext Code" := 'OLD';
        Line.Insert(false);
        Cfg.Setup('H', ChangeV);
        Line.Validate("No.", 'XAVITEM');
        Observer.Observe('reads', Cfg.Take());
        Observer.Observe('rec', Cfg.FmtSales(Line));
        Cfg.Setup('', '');
        TeardownSales(InsertedSetup);
        Observer.Finish();
    end;

    local procedure SetupSales() InsertedSetup: Boolean
    var
        Hdr: Record "Sales Header";
        Line: Record "Sales Line";
        Item: Record Item;
        Cust: Record Customer;
        GenBus: Record "Gen. Business Posting Group";
        GenProd: Record "Gen. Product Posting Group";
        GenSetup: Record "General Posting Setup";
        VatBus: Record "VAT Business Posting Group";
        VatProd: Record "VAT Product Posting Group";
        VatSetup: Record "VAT Posting Setup";
        SalesSetup: Record "Sales & Receivables Setup";
        UoM: Record "Unit of Measure";
        ItemUoM: Record "Item Unit of Measure";
    begin
        TeardownSales(false);
        if not SalesSetup.Get() then begin
            SalesSetup.Init();
            SalesSetup.Insert(false);
            InsertedSetup := true;
        end;
        GenBus.Code := 'XAVGB';
        GenBus.Insert(false);
        GenProd.Code := 'XAVGP';
        GenProd.Insert(false);
        GenSetup."Gen. Bus. Posting Group" := 'XAVGB';
        GenSetup."Gen. Prod. Posting Group" := 'XAVGP';
        GenSetup.Insert(false);
        VatBus.Code := 'XAVVB';
        VatBus.Insert(false);
        VatProd.Code := 'XAVVP';
        VatProd.Insert(false);
        VatSetup."VAT Bus. Posting Group" := 'XAVVB';
        VatSetup."VAT Prod. Posting Group" := 'XAVVP';
        VatSetup.Insert(false);
        UoM.Code := 'XAVPCS';
        UoM.Insert(false);
        Cust."No." := 'XAVCUST';
        Cust."Gen. Bus. Posting Group" := 'XAVGB';
        Cust."VAT Bus. Posting Group" := 'XAVVB';
        Cust.Insert(false);
        Item."No." := 'XAVITEM';
        Item.Type := Item.Type::Service;
        Item."Gen. Prod. Posting Group" := 'XAVGP';
        Item."VAT Prod. Posting Group" := 'XAVVP';
        Item."Base Unit of Measure" := 'XAVPCS';
        Item.Insert(false);
        ItemUoM."Item No." := 'XAVITEM';
        ItemUoM.Code := 'XAVPCS';
        ItemUoM."Qty. per Unit of Measure" := 1;
        ItemUoM.Insert(false);
        Hdr."Document Type" := Hdr."Document Type"::Order;
        Hdr."No." := 'XAVORD1';
        Hdr."Sell-to Customer No." := 'XAVCUST';
        Hdr."Bill-to Customer No." := 'XAVCUST';
        Hdr."Gen. Bus. Posting Group" := 'XAVGB';
        Hdr."VAT Bus. Posting Group" := 'XAVVB';
        Hdr.Insert(false);
    end;

    local procedure TeardownSales(DeleteSetup: Boolean)
    var
        Hdr: Record "Sales Header";
        Line: Record "Sales Line";
        Item: Record Item;
        Cust: Record Customer;
        GenBus: Record "Gen. Business Posting Group";
        GenProd: Record "Gen. Product Posting Group";
        GenSetup: Record "General Posting Setup";
        VatBus: Record "VAT Business Posting Group";
        VatProd: Record "VAT Product Posting Group";
        VatSetup: Record "VAT Posting Setup";
        SalesSetup: Record "Sales & Receivables Setup";
        UoM: Record "Unit of Measure";
        ItemUoM: Record "Item Unit of Measure";
    begin
        Line.SetRange("Document No.", 'XAVORD1');
        Line.DeleteAll();
        if Hdr.Get(Hdr."Document Type"::Order, 'XAVORD1') then
            Hdr.Delete();
        if ItemUoM.Get('XAVITEM', 'XAVPCS') then
            ItemUoM.Delete();
        if Item.Get('XAVITEM') then
            Item.Delete();
        if Cust.Get('XAVCUST') then
            Cust.Delete();
        if UoM.Get('XAVPCS') then
            UoM.Delete();
        if VatSetup.Get('XAVVB', 'XAVVP') then
            VatSetup.Delete();
        if VatProd.Get('XAVVP') then
            VatProd.Delete();
        if VatBus.Get('XAVVB') then
            VatBus.Delete();
        if GenSetup.Get('XAVGB', 'XAVGP') then
            GenSetup.Delete();
        if GenProd.Get('XAVGP') then
            GenProd.Delete();
        if GenBus.Get('XAVGB') then
            GenBus.Delete();
        if DeleteSetup then
            if SalesSetup.Get() then
                SalesSetup.Delete();
    end;
}
