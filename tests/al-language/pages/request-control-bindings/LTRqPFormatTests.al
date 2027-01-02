// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoformattype-property
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert
// BC versions: 27.5+
// Area: AutoFormatType on a Decimal control of a request page: declared on the table field it does not change the
// shown text, declared on the control it does.
// Not measured: array element, type 10 without AutoFormatExpression, AssertEquals by text, cultures other than en-US,
// type 10 on a control over a record field.
// local object: every object here is the request page under test or its table
codeunit 65344 "LT PQ Format Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Shown: Text;

    [Test] [HandlerFunctions('HTableType2')]
    procedure TableFieldType2ShowsTwoPlaces()
    begin
        Report.Run(Report::"LT PQ Table Format");
        Assert.AreEqual('1.23', Shown, 'table field, AutoFormatType 2');
    end;

    [Test] [HandlerFunctions('HTableCustom')]
    procedure TableFieldCustomFormatShowsTwoPlaces()
    begin
        Report.Run(Report::"LT PQ Table Format");
        Assert.AreEqual('1.23', Shown, 'table field, AutoFormatType 10');
    end;

    [Test] [HandlerFunctions('HControlType2Field')]
    procedure ControlType2OnRecordFieldShowsAllPlaces()
    begin
        Report.Run(Report::"LT PQ Control Format");
        Assert.AreEqual('1.23456', Shown, 'control over a record field, AutoFormatType 2');
    end;

    [Test] [HandlerFunctions('HControlType2Variable')]
    procedure ControlType2OnVariableShowsAllPlaces()
    begin
        Report.Run(Report::"LT PQ Control Format");
        Assert.AreEqual('1.23456', Shown, 'control over a variable, AutoFormatType 2');
    end;

    [Test] [HandlerFunctions('HControlCustomVariable')]
    procedure ControlCustomFormatOnVariableActs()
    begin
        Report.Run(Report::"LT PQ Control Format");
        Assert.AreEqual('1.235', Shown, 'control over a variable, AutoFormatType 10');
    end;

    [RequestPageHandler]
    procedure HTableType2(var P: TestRequestPage "LT PQ Table Format")
    begin
        Shown := P.T2.Value();
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HTableCustom(var P: TestRequestPage "LT PQ Table Format")
    begin
        Shown := P.TW.Value();
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HControlType2Field(var P: TestRequestPage "LT PQ Control Format")
    begin
        Shown := P.C2.Value();
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HControlType2Variable(var P: TestRequestPage "LT PQ Control Format")
    begin
        Shown := P.V2.Value();
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HControlCustomVariable(var P: TestRequestPage "LT PQ Control Format")
    begin
        Shown := P.W10.Value();
        P.Cancel().Invoke();
    end;
}

table 65340 "LT PQ Amounts"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Integer) { }
        field(2; T2; Decimal) { AutoFormatType = 2; }
        field(3; TW; Decimal) { AutoFormatType = 10; AutoFormatExpression = '<Precision,3:3><Standard Format,0>'; }
        field(4; C2; Decimal) { }
    }

    keys { key(PK; K) { Clustered = true; } }
}

report 65333 "LT PQ Table Format"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(I; Integer) { DataItemTableView = where(Number = const(1)); }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(T2; R.T2) { ApplicationArea = All; }
                    field(TW; R.TW) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        R: Record "LT PQ Amounts";

    trigger OnInitReport()
    begin
        R.T2 := 1.23456;
        R.TW := 1.23456;
    end;
}

report 65334 "LT PQ Control Format"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(I; Integer) { DataItemTableView = where(Number = const(1)); }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(C2; R.C2) { ApplicationArea = All; AutoFormatType = 2; }
                    field(V2; V2) { ApplicationArea = All; AutoFormatType = 2; }
                    field(W10; W10) { ApplicationArea = All; AutoFormatType = 10; AutoFormatExpression = '<Precision,3:3><Standard Format,0>'; }
                }
            }
        }
    }

    var
        R: Record "LT PQ Amounts";
        V2: Decimal;
        W10: Decimal;

    trigger OnInitReport()
    begin
        R.C2 := 1.23456;
        V2 := 1.23456;
        W10 := 1.23456;
    end;
}
