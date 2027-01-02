// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-savevalues-property
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none
// BC versions: 27.5+
// Area: SaveValues of a request page record field and array element control: under TestIsolation = Codeunit the next
// test of the same codeunit reads the values an earlier test entered. The two tests run in declaration order.
// Not measured: TestIsolation Function and Disabled (they need their own test runners), a failed test, a request
// page not closed by OK.
// local object: every object here is the request page under test or its table
codeunit 65345 "LT PQ Kept Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Field1: Text;
        Field2: Text;
        Element1: Text;
        Element2: Text;

    [Test] [HandlerFunctions('HStoreField,HStoreElement')]
    procedure SaveValuesEnteredByOneTest()
    begin
        Report.Run(Report::"LT PQ Kept Field");
        Report.Run(Report::"LT PQ Kept Element");
    end;

    [Test] [HandlerFunctions('HReadField,HReadElement')]
    procedure SaveValuesReadByTheNextTest()
    begin
        Report.Run(Report::"LT PQ Kept Field");
        Report.Run(Report::"LT PQ Kept Element");
        Assert.AreEqual('abc', Field1, 'record field, Text');
        Assert.AreEqual('7', Field2, 'record field, Integer');
        Assert.AreEqual('abc', Element1, 'array element, Text');
        Assert.AreEqual('7', Element2, 'array element, Integer');
    end;

    [RequestPageHandler]
    procedure HStoreField(var P: TestRequestPage "LT PQ Kept Field")
    begin
        P.c1.SetValue('abc');
        P.c2.SetValue(7);
        P.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HStoreElement(var P: TestRequestPage "LT PQ Kept Element")
    begin
        P.c1.SetValue('abc');
        P.c2.SetValue(7);
        P.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HReadField(var P: TestRequestPage "LT PQ Kept Field")
    begin
        Field1 := P.c1.Value();
        Field2 := P.c2.Value();
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HReadElement(var P: TestRequestPage "LT PQ Kept Element")
    begin
        Element1 := P.c1.Value();
        Element2 := P.c2.Value();
        P.Cancel().Invoke();
    end;
}

table 65341 "LT PQ Kept"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Integer) { }
        field(2; "Tx"; Text[50]) { }
        field(3; "Nu"; Integer) { }
    }

    keys { key(PK; K) { Clustered = true; } }
}

report 65335 "LT PQ Kept Field"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(I; Integer) { DataItemTableView = where(Number = const(1)); }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(c1; R."Tx") { ApplicationArea = All; }
                    field(c2; R."Nu") { ApplicationArea = All; }
                }
            }
        }
    }

    var
        R: Record "LT PQ Kept";
}

report 65336 "LT PQ Kept Element"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(I; Integer) { DataItemTableView = where(Number = const(1)); }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(c1; aTx[2]) { ApplicationArea = All; }
                    field(c2; aNu[2]) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        aTx: array[2] of Text[50];
        aNu: array[2] of Integer;
}
