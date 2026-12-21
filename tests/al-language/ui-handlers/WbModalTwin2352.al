// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-onqueryclosepage-trigger
// Scope: in-scope
// local object: twins of the table, trace codeunit, part and Worksheet page of corpus PR 2352 (file ModalCloseOutsideLookupWorksheet.al, pages
//   "LT MC Wksht Part Trig" and "LT MC Wksht Src PartTrig"), same code under own ids, so codeunit 90605 measures that exact shape on the same
//   BC build as its own cells (cells Twin2352_*). Table 90620, part 90621 and Worksheet 90622 are the same code with the part on another
//   table, for the 2 x 2 split of that shape; Worksheet 90623 is LT WB Twin Wksht without a SourceTable, for the next split.
//   This copy stays after corpus PR 2352 merges: the six 2 x 2 cells reuse table 90616 and trace
//   codeunit 90617 and must run on the same build as the grid of codeunit 90605; this PR does not touch the copy of corpus PR 2352.

table 90616 "LT WB Twin Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 90617 "LT WB Twin Trace"
{
    SingleInstance = true;

    procedure Reset(PageOk: Boolean; PartOk: Boolean)
    begin
        Trace := '';
        AllowPage := PageOk;
        AllowPart := PartOk;
    end;

    procedure Add(Source: Text; CloseAction: Action)
    begin
        if Trace <> '' then
            Trace += '|';
        Trace += Source + ':' + Format(CloseAction, 0, 9);
    end;

    procedure GetTrace(): Text
    begin
        exit(Trace);
    end;

    procedure IsCloseAllowed(Source: Text): Boolean
    begin
        if Source = 'Page' then
            exit(AllowPage);
        exit(AllowPart);
    end;

    var
        Trace: Text;
        AllowPage: Boolean;
        AllowPart: Boolean;
}

page 90618 "LT WB Twin Part"
{
    PageType = ListPart;
    SourceTable = "LT WB Twin Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT WB Twin Trace";
    begin
        T.Add('Part', CloseAction);
        exit(T.IsCloseAllowed('Part'));
    end;
}

page 90619 "LT WB Twin Wksht"
{
    PageType = Worksheet;
    SourceTable = "LT WB Twin Row";
    layout { area(Content) { part(Lines0; "LT WB Twin Part") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT WB Twin Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

table 90620 "LT WB Twin Other Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

page 90621 "LT WB Twin Other Part"
{
    PageType = ListPart;
    SourceTable = "LT WB Twin Other Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT WB Twin Trace";
    begin
        T.Add('Part', CloseAction);
        exit(T.IsCloseAllowed('Part'));
    end;
}

page 90622 "LT WB Twin Wksht OtherPart"
{
    PageType = Worksheet;
    SourceTable = "LT WB Twin Row";
    layout { area(Content) { part(Lines0; "LT WB Twin Other Part") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT WB Twin Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 90623 "LT WB Twin Wksht NoSrc"
{
    PageType = Worksheet;
    layout { area(Content) { part(Lines0; "LT WB Twin Part") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT WB Twin Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}
