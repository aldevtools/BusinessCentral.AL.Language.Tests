// The table, page and report whose extensions declare a [TryFunction] (TryArgExtensionKinds.Codeunit.al).

table 77328 "TAE Ext Row"
{
    fields
    {
        field(1; "No."; Integer) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

tableextension 77328 "TAE Ext Row Ext" extends "TAE Ext Row"
{
    [TryFunction]
    procedure TryTake(Side: Interface "TAE Side"; var Ran: Boolean)
    begin
        Ran := true;
    end;

    procedure Own(Side: Interface "TAE Side"; var Ran: Boolean): Boolean
    begin
        exit(TryTake(Side, Ran));
    end;

    procedure OwnStatement(Side: Interface "TAE Side"; var Ran: Boolean)
    begin
        TryTake(Side, Ran);
    end;
}

page 77328 "TAE Ext Page"
{
    SourceTable = "TAE Ext Row";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
    }
}

pageextension 77328 "TAE Ext Page Ext" extends "TAE Ext Page"
{
    [TryFunction]
    procedure TryTake(Side: Interface "TAE Side"; var Ran: Boolean)
    begin
        Ran := true;
    end;

    procedure Own(Side: Interface "TAE Side"; var Ran: Boolean): Boolean
    begin
        exit(TryTake(Side, Ran));
    end;

    procedure OwnStatement(Side: Interface "TAE Side"; var Ran: Boolean)
    begin
        TryTake(Side, Ran);
    end;
}

report 77328 "TAE Ext Report"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "TAE Ext Row") { }
    }
}

reportextension 77328 "TAE Ext Report Ext" extends "TAE Ext Report"
{
    [TryFunction]
    procedure TryTake(Side: Interface "TAE Side"; var Ran: Boolean)
    begin
        Ran := true;
    end;

    procedure Own(Side: Interface "TAE Side"; var Ran: Boolean): Boolean
    begin
        exit(TryTake(Side, Ran));
    end;

    procedure OwnStatement(Side: Interface "TAE Side"; var Ran: Boolean)
    begin
        TryTake(Side, Ran);
    end;
}
