// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-opennew-method
// Scope: in-scope (Cloud). TestPage.
// Fixtures used: Probe Observer (69160); own table 81705, pages 81706 to 81729, page extensions to 81733, codeunits
//   81734 (a SingleInstance trigger log) and 81735
// local object: the pages under test (their page types, properties, triggers and extensions are what the cells measure),
//   the table they show and the log their triggers write to.
// Probe (al-runner issue 10768): the neighbourhood of TestPage.OpenNew() of a page over a database table that says
//   Editable = false, InsertAllowed = false or ModifyAllowed = false. pages/opennew-findrecord/OpenNewReadOnlyCard.al
//   measured a Card, a Document and a List that say Editable = false (OpenNew shows the first row by key), a Card that says
//   InsertAllowed = false (OpenNew fails) and a Card that says ModifyAllowed = false (a new record whose field reads
//   Editable() No). This file varies the facts that file keeps fixed, one at a time and in pairs:
//   - the properties together: Editable = false with InsertAllowed = true, with InsertAllowed = false, with
//     ModifyAllowed = false; DeleteAllowed = false alone; Editable = false with CardPageId and with DelayedInsert on a List;
//   - the page type of InsertAllowed = false and ModifyAllowed = false: a Document and a List;
//   - the source: a temporary source table filled by OnOpenPage, a SourceTableView that sorts descending, one that filters;
//   - the page's code: every page trigger writing to a log (OpenNew next to OpenView and OpenEdit of the same page, and on a
//     Card that says InsertAllowed = false); OnOpenPage calling CurrPage.Editable(true) on a page that says Editable = false;
//   - page extensions: one that sets Editable = false, InsertAllowed = false or ModifyAllowed = false on a Card without the
//     property; one that adds a field and an OnOpenPage to a Card that says Editable = false;
//   - the route: an action with RunPageMode = Create, through TestPage.Trap;
//   - the calls after the open: SetValue and New() on the read-only Card, SetValue on the ModifyAllowed = false Card, and New()
//     after OpenEdit of the ModifyAllowed = false Card;
//   - the rows: an empty table under InsertAllowed = false and ModifyAllowed = false.
//   Table 81705 "LT ONX Row" holds R2, then R1 (the first row by key is not the first one inserted). Each test opens the page,
//   reads what its steps name ("No.", Name, Editable() of "No." and of the page, Next() and "No." after it), closes the page and
//   counts the table's rows; every call that may raise goes through a TryFunction, so an error is recorded and the test goes
//   on. The open of the temporary Card runs outside one, since its OnOpenPage inserts into Rec.
// BC versions: 27-29

table 81705 "LT ONX Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 81706 "LT ONX RO InsOn Card"
{
    PageType = Card;
    SourceTable = "LT ONX Row";
    Editable = false;
    InsertAllowed = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81707 "LT ONX RO InsOff Card"
{
    PageType = Card;
    SourceTable = "LT ONX Row";
    Editable = false;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81708 "LT ONX RO ModOff Card"
{
    PageType = Card;
    SourceTable = "LT ONX Row";
    Editable = false;
    ModifyAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81709 "LT ONX InsOff Doc"
{
    PageType = Document;
    SourceTable = "LT ONX Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81710 "LT ONX InsOff List"
{
    PageType = List;
    SourceTable = "LT ONX Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81711 "LT ONX ModOff Doc"
{
    PageType = Document;
    SourceTable = "LT ONX Row";
    ModifyAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81712 "LT ONX ModOff List"
{
    PageType = List;
    SourceTable = "LT ONX Row";
    ModifyAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81713 "LT ONX RO Temp Card"
{
    PageType = Card;
    SourceTable = "LT ONX Row";
    Editable = false;
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec."No." := 'T2';
        Rec.Name := 'TSecond';
        Rec.Insert();
        Rec."No." := 'T1';
        Rec.Name := 'TFirst';
        Rec.Insert();
    end;
}

page 81714 "LT ONX RO View Desc Card"
{
    PageType = Card;
    SourceTable = "LT ONX Row";
    Editable = false;
    SourceTableView = sorting("No.") order(descending);
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81715 "LT ONX RO View Filter Card"
{
    PageType = Card;
    SourceTable = "LT ONX Row";
    Editable = false;
    SourceTableView = where("No." = const('R2'));
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81716 "LT ONX RO Trig Card"
{
    PageType = Card;
    SourceTable = "LT ONX Row";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('new');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr ' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr ' + Rec."No.");
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('insert');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('modify');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('queryclose');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    var
        Log: Codeunit "LT ONX Log";
}

page 81717 "LT ONX RO Code Card"
{
    PageType = Card;
    SourceTable = "LT ONX Row";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Editable(true);
    end;
}

page 81718 "LT ONX InsOff Trig Card"
{
    PageType = Card;
    SourceTable = "LT ONX Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('new');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr ' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr ' + Rec."No.");
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('insert');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('modify');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('queryclose');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    var
        Log: Codeunit "LT ONX Log";
}

page 81719 "LT ONX Ext RO Card"
{
    PageType = Card;
    SourceTable = "LT ONX Row";

    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81720 "LT ONX Ext InsOff Card"
{
    PageType = Card;
    SourceTable = "LT ONX Row";

    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81721 "LT ONX Ext ModOff Card"
{
    PageType = Card;
    SourceTable = "LT ONX Row";

    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81722 "LT ONX RO ExtAdd Card"
{
    PageType = Card;
    SourceTable = "LT ONX Row";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('base open');
    end;

    var
        Log: Codeunit "LT ONX Log";
}

page 81723 "LT ONX RO Card"
{
    PageType = Card;
    SourceTable = "LT ONX Row";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81724 "LT ONX InsOff Card"
{
    PageType = Card;
    SourceTable = "LT ONX Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81725 "LT ONX ModOff Card"
{
    PageType = Card;
    SourceTable = "LT ONX Row";
    ModifyAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81726 "LT ONX RO CardPage List"
{
    PageType = List;
    SourceTable = "LT ONX Row";
    Editable = false;
    CardPageId = "LT ONX RO Card";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81727 "LT ONX DelOff Card"
{
    PageType = Card;
    SourceTable = "LT ONX Row";
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81728 "LT ONX RO Delayed List"
{
    PageType = List;
    SourceTable = "LT ONX Row";
    Editable = false;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81729 "LT ONX Launch Card"
{
    PageType = Card;
    SourceTable = "LT ONX Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CreateRo)
            {
                RunObject = page "LT ONX RO Card";
                RunPageMode = Create;
            }
            action(CreateInsOff)
            {
                RunObject = page "LT ONX InsOff Card";
                RunPageMode = Create;
            }
        }
    }
}

pageextension 81730 "LT ONX Ext RO" extends "LT ONX Ext RO Card"
{
    Editable = false;
}

pageextension 81731 "LT ONX Ext InsOff" extends "LT ONX Ext InsOff Card"
{
    InsertAllowed = false;
}

pageextension 81732 "LT ONX Ext ModOff" extends "LT ONX Ext ModOff Card"
{
    ModifyAllowed = false;
}

pageextension 81733 "LT ONX Ext Add" extends "LT ONX RO ExtAdd Card"
{
    layout
    {
        addlast(General)
        {
            field(ExtName; Rec.Name) { Caption = 'Ext Name'; }
        }
    }
    trigger OnOpenPage()
    begin
        Log.Add('ext open');
    end;

    var
        Log: Codeunit "LT ONX Log";
}

codeunit 81734 "LT ONX Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        if Entries <> '' then
            Entries += ';';
        Entries += Entry;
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

codeunit 81735 "LT ONX Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure OpenNew_RoInsOnCard_TwoRows()
    var
        P: TestPage "LT ONX RO InsOn Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryRoInsOnCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoInsOnCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoInsOnCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoInsOnCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoInsOnCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryRoInsOnCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryRoInsOnCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryRoInsOnCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_RoInsOffCard_TwoRows()
    var
        P: TestPage "LT ONX RO InsOff Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryRoInsOffCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoInsOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoInsOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoInsOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoInsOffCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryRoInsOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryRoInsOffCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryRoInsOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_RoModOffCard_TwoRows()
    var
        P: TestPage "LT ONX RO ModOff Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryRoModOffCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoModOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoModOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoModOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoModOffCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryRoModOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryRoModOffCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryRoModOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_InsOffDoc_TwoRows()
    var
        P: TestPage "LT ONX InsOff Doc";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryInsOffDoc(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffDoc(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffDoc(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryInsOffDoc(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryInsOffDoc(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryInsOffDoc(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffDoc(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryInsOffDoc(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_InsOffList_TwoRows()
    var
        P: TestPage "LT ONX InsOff List";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryInsOffList(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffList(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffList(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryInsOffList(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryInsOffList(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryInsOffList(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffList(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryInsOffList(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_ModOffDoc_TwoRows()
    var
        P: TestPage "LT ONX ModOff Doc";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryModOffDoc(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryModOffDoc(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryModOffDoc(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryModOffDoc(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryModOffDoc(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryModOffDoc(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryModOffDoc(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryModOffDoc(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_ModOffList_TwoRows()
    var
        P: TestPage "LT ONX ModOff List";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryModOffList(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryModOffList(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryModOffList(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryModOffList(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryModOffList(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryModOffList(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryModOffList(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryModOffList(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_RoTempCard_TwoRows()
    var
        P: TestPage "LT ONX RO Temp Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        P.OpenNew();
        Observer.Observe('open', '');
        Read := TryRoTempCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoTempCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoTempCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoTempCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryRoTempCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryRoTempCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryRoTempCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_RoViewDescCard_TwoRows()
    var
        P: TestPage "LT ONX RO View Desc Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryRoViewDescCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoViewDescCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoViewDescCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoViewDescCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoViewDescCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryRoViewDescCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryRoViewDescCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryRoViewDescCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_RoViewFilterCard_TwoRows()
    var
        P: TestPage "LT ONX RO View Filter Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryRoViewFilterCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoViewFilterCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoViewFilterCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoViewFilterCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoViewFilterCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryRoViewFilterCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryRoViewFilterCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryRoViewFilterCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_RoTrigCard_TwoRows()
    var
        P: TestPage "LT ONX RO Trig Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Log: Codeunit "LT ONX Log";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Log.Reset();
        Read := TryRoTrigCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoTrigCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoTrigCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoTrigCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoTrigCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryRoTrigCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryRoTrigCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryRoTrigCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('log', Log.Get());
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_RoTrigCard_TwoRows()
    var
        P: TestPage "LT ONX RO Trig Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Log: Codeunit "LT ONX Log";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Log.Reset();
        Read := TryRoTrigCard(P, 'open:OpenView', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoTrigCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoTrigCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoTrigCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoTrigCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryRoTrigCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryRoTrigCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryRoTrigCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('log', Log.Get());
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_RoTrigCard_TwoRows()
    var
        P: TestPage "LT ONX RO Trig Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Log: Codeunit "LT ONX Log";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Log.Reset();
        Read := TryRoTrigCard(P, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoTrigCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoTrigCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoTrigCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoTrigCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryRoTrigCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryRoTrigCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryRoTrigCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('log', Log.Get());
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_RoCodeCard_TwoRows()
    var
        P: TestPage "LT ONX RO Code Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryRoCodeCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoCodeCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoCodeCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoCodeCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoCodeCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryRoCodeCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryRoCodeCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryRoCodeCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_InsOffTrigCard_TwoRows()
    var
        P: TestPage "LT ONX InsOff Trig Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Log: Codeunit "LT ONX Log";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Log.Reset();
        Read := TryInsOffTrigCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffTrigCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffTrigCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryInsOffTrigCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryInsOffTrigCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryInsOffTrigCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffTrigCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryInsOffTrigCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('log', Log.Get());
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_ExtRoCard_TwoRows()
    var
        P: TestPage "LT ONX Ext RO Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryExtRoCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryExtRoCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryExtRoCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryExtRoCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryExtRoCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryExtRoCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryExtRoCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryExtRoCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_ExtInsOffCard_TwoRows()
    var
        P: TestPage "LT ONX Ext InsOff Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryExtInsOffCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryExtInsOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryExtInsOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryExtInsOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryExtInsOffCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryExtInsOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryExtInsOffCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryExtInsOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_ExtModOffCard_TwoRows()
    var
        P: TestPage "LT ONX Ext ModOff Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryExtModOffCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryExtModOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryExtModOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryExtModOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryExtModOffCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryExtModOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryExtModOffCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryExtModOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_RoExtAddCard_TwoRows()
    var
        P: TestPage "LT ONX RO ExtAdd Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Log: Codeunit "LT ONX Log";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Log.Reset();
        Read := TryRoExtAddCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoExtAddCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoExtAddCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoExtAddCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoExtAddCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryRoExtAddCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryRoExtAddCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryRoExtAddCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('log', Log.Get());
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure RunPageModeCreate_RoCard_TwoRows()
    var
        P: TestPage "LT ONX RO Card";
        Launch: TestPage "LT ONX Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunch(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunch(Launch, 'action:CreateRo', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryRoCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryRoCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryRoCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunch(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure RunPageModeCreate_InsOffCard_TwoRows()
    var
        P: TestPage "LT ONX InsOff Card";
        Launch: TestPage "LT ONX Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunch(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunch(Launch, 'action:CreateInsOff', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryInsOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryInsOffCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryInsOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryInsOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunch(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_RoCard_SetValue()
    var
        P: TestPage "LT ONX RO Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryRoCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoCard(P, 'setName', Result);
        ObserveRead(Observer, 'setName', Read, Result);
        Read := TryRoCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_RoCard_New()
    var
        P: TestPage "LT ONX RO Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryRoCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoCard(P, 'new', Result);
        ObserveRead(Observer, 'new', Read, Result);
        Read := TryRoCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_ModOffCard_SetValue()
    var
        P: TestPage "LT ONX ModOff Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryModOffCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryModOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryModOffCard(P, 'setName', Result);
        ObserveRead(Observer, 'setName', Read, Result);
        Read := TryModOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryModOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_ModOffCard_New()
    var
        P: TestPage "LT ONX ModOff Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryModOffCard(P, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryModOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryModOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryModOffCard(P, 'new', Result);
        ObserveRead(Observer, 'new', Read, Result);
        Read := TryModOffCard(P, 'NoAfterNew', Result);
        ObserveRead(Observer, 'NoAfterNew', Read, Result);
        Read := TryModOffCard(P, 'NoEditableAfterNew', Result);
        ObserveRead(Observer, 'NoEditableAfterNew', Read, Result);
        Read := TryModOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_ModOffCard_Empty()
    var
        P: TestPage "LT ONX ModOff Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(0);
        Read := TryModOffCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryModOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryModOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryModOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryModOffCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryModOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryModOffCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryModOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_InsOffCard_Empty()
    var
        P: TestPage "LT ONX InsOff Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(0);
        Read := TryInsOffCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryInsOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryInsOffCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryInsOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryInsOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_RoCardPageList_TwoRows()
    var
        P: TestPage "LT ONX RO CardPage List";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryRoCardPageList(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoCardPageList(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoCardPageList(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoCardPageList(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoCardPageList(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryRoCardPageList(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryRoCardPageList(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryRoCardPageList(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_DelOffCard_TwoRows()
    var
        P: TestPage "LT ONX DelOff Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryDelOffCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryDelOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryDelOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryDelOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryDelOffCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryDelOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryDelOffCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryDelOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_RoDelayedList_TwoRows()
    var
        P: TestPage "LT ONX RO Delayed List";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONX Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryRoDelayedList(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoDelayedList(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoDelayedList(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoDelayedList(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoDelayedList(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryRoDelayedList(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryRoDelayedList(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryRoDelayedList(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    local procedure Initialize(RowCount: Integer)
    var
        Row: Record "LT ONX Row";
    begin
        Row.DeleteAll();
        // Inserted in reverse, so the first row by key (R1) is not the first one inserted.
        if RowCount >= 2 then begin
            Row."No." := 'R2';
            Row.Name := 'Second';
            Row.Insert();
        end;
        if RowCount >= 1 then begin
            Row."No." := 'R1';
            Row.Name := 'First';
            Row.Insert();
        end;
    end;

    local procedure ObserveRead(var Observer: Codeunit "Probe Observer"; ObservedName: Text; Read: Boolean; Result: Text)
    begin
        if Read then
            Observer.Observe(ObservedName, Result)
        else
            Observer.ObserveError(ObservedName);
    end;

    [TryFunction]
    local procedure TryRoInsOnCard(var P: TestPage "LT ONX RO InsOn Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRoInsOffCard(var P: TestPage "LT ONX RO InsOff Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRoModOffCard(var P: TestPage "LT ONX RO ModOff Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryInsOffDoc(var P: TestPage "LT ONX InsOff Doc"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryInsOffList(var P: TestPage "LT ONX InsOff List"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryModOffDoc(var P: TestPage "LT ONX ModOff Doc"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryModOffList(var P: TestPage "LT ONX ModOff List"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRoTempCard(var P: TestPage "LT ONX RO Temp Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRoViewDescCard(var P: TestPage "LT ONX RO View Desc Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRoViewFilterCard(var P: TestPage "LT ONX RO View Filter Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRoTrigCard(var P: TestPage "LT ONX RO Trig Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRoCodeCard(var P: TestPage "LT ONX RO Code Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryInsOffTrigCard(var P: TestPage "LT ONX InsOff Trig Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryExtRoCard(var P: TestPage "LT ONX Ext RO Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryExtInsOffCard(var P: TestPage "LT ONX Ext InsOff Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryExtModOffCard(var P: TestPage "LT ONX Ext ModOff Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRoExtAddCard(var P: TestPage "LT ONX RO ExtAdd Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRoCard(var P: TestPage "LT ONX RO Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryInsOffCard(var P: TestPage "LT ONX InsOff Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryModOffCard(var P: TestPage "LT ONX ModOff Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRoCardPageList(var P: TestPage "LT ONX RO CardPage List"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryDelOffCard(var P: TestPage "LT ONX DelOff Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRoDelayedList(var P: TestPage "LT ONX RO Delayed List"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryLaunch(var P: TestPage "LT ONX Launch Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'action:CreateRo':
                P.CreateRo.Invoke();
            'action:CreateInsOff':
                P.CreateInsOff.Invoke();
            'close':
                P.Close();
        end;
    end;
}
