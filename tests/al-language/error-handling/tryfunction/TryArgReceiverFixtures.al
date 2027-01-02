// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-handling-errors-using-try-methods
// Scope: fixture. What the [TryFunction] calls of "TAE Receiver Tests" and "TAE Object Kind Tests" are made on, and the
//   objects that hold a [TryFunction].
// BC versions: 27, 28, 29

interface "TAE Side"
{
    procedure Sides(): Integer;
}

interface "TAE Maker"
{
    procedure GetWorker(): Codeunit "TAE Worker";
    procedure Index(): Integer;
    procedure Make(): Interface "TAE Side";
    procedure MakeUnset(): Interface "TAE Side";
}

codeunit 77324 "TAE Worker" implements "TAE Side"
{
    procedure Sides(): Integer
    begin
        exit(4);
    end;

    [TryFunction]
    procedure TryDo(var Ran: Boolean)
    begin
        Ran := true;
    end;

    [TryFunction]
    procedure TryTake(Side: Interface "TAE Side"; var Ran: Boolean)
    begin
        Ran := true;
    end;

    [TryFunction]
    procedure TryCount(N: Integer; var Ran: Boolean)
    begin
        Ran := true;
    end;

    procedure PlainDo(var Ran: Boolean): Boolean
    begin
        Ran := true;
        exit(true);
    end;
}

codeunit 77325 "TAE Worker Maker" implements "TAE Maker"
{
    procedure GetWorker(): Codeunit "TAE Worker"
    var
        Worker: Codeunit "TAE Worker";
    begin
        exit(Worker);
    end;

    procedure Index(): Integer
    begin
        exit(2);
    end;

    procedure Make(): Interface "TAE Side"
    var
        Worker: Codeunit "TAE Worker";
    begin
        exit(Worker);
    end;

    procedure MakeUnset(): Interface "TAE Side"
    begin
    end;
}

table 77316 "TAE Try Table"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }

    keys
    {
        key(PK; "No.") { }
    }

    [TryFunction]
    procedure TryDo(var Ran: Boolean)
    begin
        Ran := true;
    end;

    [TryFunction]
    procedure TryTake(Side: Interface "TAE Side"; var Ran: Boolean)
    begin
        Ran := true;
    end;

    procedure Own(var Side: Interface "TAE Side"; var Ran: Boolean): Boolean
    begin
        exit(TryTake(Side, Ran));
    end;
}

page 77316 "TAE Try Page"
{
    SourceTable = "TAE Try Table";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
        }
    }

    [TryFunction]
    procedure TryTake(Side: Interface "TAE Side"; var Ran: Boolean)
    begin
        Ran := true;
    end;

    procedure Own(var Side: Interface "TAE Side"; var Ran: Boolean): Boolean
    begin
        exit(TryTake(Side, Ran));
    end;
}

report 77316 "TAE Try Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    [TryFunction]
    procedure TryTake(Side: Interface "TAE Side"; var Ran: Boolean)
    begin
        Ran := true;
    end;

    procedure Own(var Side: Interface "TAE Side"; var Ran: Boolean): Boolean
    begin
        exit(TryTake(Side, Ran));
    end;
}

query 77316 "TAE Try Query"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "TAE Try Table")
        {
            column(No; "No.") { }
        }
    }

    [TryFunction]
    procedure TryTake(Side: Interface "TAE Side"; var Ran: Boolean)
    begin
        Ran := true;
    end;

    procedure Own(var Side: Interface "TAE Side"; var Ran: Boolean): Boolean
    begin
        exit(TryTake(Side, Ran));
    end;
}

xmlport 77316 "TAE Try XmlPort"
{
    schema
    {
        textelement(Root)
        {
        }
    }

    [TryFunction]
    procedure TryTake(Side: Interface "TAE Side"; var Ran: Boolean)
    begin
        Ran := true;
    end;

    procedure Own(var Side: Interface "TAE Side"; var Ran: Boolean): Boolean
    begin
        exit(TryTake(Side, Ran));
    end;
}
