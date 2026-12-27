// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// Fixtures used: table 69910 "PAG Doc Action Header" (and its extension FlowFields), table 69912 "PAG Doc Action Detail"
// BC versions: 27.5+
// local object: the page types, their OnModifyRecord triggers and the actions that calculate, assign or write are what the tests check.

codeunit 92681 "APS Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;

    procedure Reset()
    begin
        Entries := '';
    end;
}

// local object: logs every Modify of the header row with its Description, so a test counts the writes of the client and of the action.
codeunit 92682 "APS Modify Watch"
{
    [EventSubscriber(ObjectType::Table, Database::"PAG Doc Action Header", OnBeforeModifyEvent, '', false, false)]
    local procedure LogModify(var Rec: Record "PAG Doc Action Header"; var xRec: Record "PAG Doc Action Header"; RunTrigger: Boolean)
    var
        Log: Codeunit "APS Log";
    begin
        Log.Add('T(' + Rec.Description + ')');
    end;
}

// local object: the action bodies, shared by all the pages.
codeunit 92683 "APS Worker"
{
    procedure CalcOnly(var Host: Record "PAG Doc Action Header")
    begin
        Host.CalcFields("Related Code");
        Host.TestField("Related Code", 'LINKED');
    end;

    procedure ModifyAndCalc(var Host: Record "PAG Doc Action Header")
    begin
        Host.Description := 'Modified by action';
        Host.Modify(true);
        CalcOnly(Host);
    end;

    procedure ChangeAndCalc(var Host: Record "PAG Doc Action Header")
    begin
        Host.Description := 'Changed by action';
        CalcOnly(Host);
    end;

    procedure ChangeOnly(var Host: Record "PAG Doc Action Header")
    begin
        Host.Description := 'Changed by action';
    end;

    procedure WriteNoCommit(var Host: Record "PAG Doc Action Header")
    begin
        CalcOnly(Host);
        WriteOtherRecord(Host.Id);
    end;

    procedure WriteCommit(var Host: Record "PAG Doc Action Header")
    begin
        WriteNoCommit(Host);
        Commit();
    end;

    procedure AssignOnly(var Host: Record "PAG Doc Action Header")
    begin
        Host."Related Code" := 'ASSIGNED';
    end;

    procedure AssignAndWrite(var Host: Record "PAG Doc Action Header")
    begin
        AssignOnly(Host);
        WriteOtherRecord(Host.Id);
        Commit();
    end;

    local procedure WriteOtherRecord(Id: Integer)
    var
        Writer: Record "PAG Doc Action Header";
    begin
        Writer.Get(Id);
        Writer.Description := 'Stored by action';
        Writer.Modify(true);
    end;
}

page 92684 "APS Card"
{
    PageType = Card;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { }
            field(Description; Rec.Description) { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
            action(ModifyAndCalc) { ApplicationArea = All; trigger OnAction() begin Worker.ModifyAndCalc(Rec); end; }
            action(ChangeAndCalc) { ApplicationArea = All; trigger OnAction() begin Worker.ChangeAndCalc(Rec); end; }
            action(ChangeOnly) { ApplicationArea = All; trigger OnAction() begin Worker.ChangeOnly(Rec); end; }
            action(WriteNoCommit) { ApplicationArea = All; trigger OnAction() begin Worker.WriteNoCommit(Rec); end; }
            action(WriteCommit) { ApplicationArea = All; trigger OnAction() begin Worker.WriteCommit(Rec); end; }
            action(AssignOnly) { ApplicationArea = All; trigger OnAction() begin Worker.AssignOnly(Rec); end; }
            action(AssignAndWrite) { ApplicationArea = All; trigger OnAction() begin Worker.AssignAndWrite(Rec); end; }
        }
    }

    var
        Worker: Codeunit "APS Worker";
}

page 92685 "APS List"
{
    PageType = List;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
            action(ModifyAndCalc) { ApplicationArea = All; trigger OnAction() begin Worker.ModifyAndCalc(Rec); end; }
            action(WriteCommit) { ApplicationArea = All; trigger OnAction() begin Worker.WriteCommit(Rec); end; }
        }
    }

    var
        Worker: Codeunit "APS Worker";
}

page 92686 "APS Worksheet"
{
    PageType = Worksheet;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
        }
    }

    var
        Worker: Codeunit "APS Worker";
}

page 92687 "APS ListPlus"
{
    PageType = ListPlus;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
        }
    }

    var
        Worker: Codeunit "APS Worker";
}

page 92688 "APS ListPart"
{
    PageType = ListPart;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
        }
    }

    var
        Worker: Codeunit "APS Worker";
}

page 92689 "APS Document"
{
    PageType = Document;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
            action(ChangeAndCalc) { ApplicationArea = All; trigger OnAction() begin Worker.ChangeAndCalc(Rec); end; }
            action(ChangeOnly) { ApplicationArea = All; trigger OnAction() begin Worker.ChangeOnly(Rec); end; }
            action(WriteNoCommit) { ApplicationArea = All; trigger OnAction() begin Worker.WriteNoCommit(Rec); end; }
            action(WriteCommit) { ApplicationArea = All; trigger OnAction() begin Worker.WriteCommit(Rec); end; }
        }
    }

    var
        Worker: Codeunit "APS Worker";
}

page 92690 "APS Document ModifyTrg"
{
    PageType = Document;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
            action(ChangeAndCalc) { ApplicationArea = All; trigger OnAction() begin Worker.ChangeAndCalc(Rec); end; }
            action(WriteCommit) { ApplicationArea = All; trigger OnAction() begin Worker.WriteCommit(Rec); end; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "APS Log";
    begin
        Log.Add('P.MODR(' + Rec.Description + ')');
        exit(true);
    end;

    var
        Worker: Codeunit "APS Worker";
}

page 92691 "APS Card ModifyTrg"
{
    PageType = Card;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { }
            field(Description; Rec.Description) { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcOnly) { ApplicationArea = All; trigger OnAction() begin Worker.CalcOnly(Rec); end; }
            action(ChangeAndCalc) { ApplicationArea = All; trigger OnAction() begin Worker.ChangeAndCalc(Rec); end; }
            action(WriteCommit) { ApplicationArea = All; trigger OnAction() begin Worker.WriteCommit(Rec); end; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "APS Log";
    begin
        Log.Add('P.MODR(' + Rec.Description + ')');
        exit(true);
    end;

    var
        Worker: Codeunit "APS Worker";
}

page 92692 "APS Part Host"
{
    PageType = Card;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { }
            part(Lines; "APS ListPart")
            {
                SubPageLink = Id = field(Id);
            }
        }
    }
}
