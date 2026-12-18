// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table BVH Line (ByValueHandOnView.al); own objects 91017 to 91060 (BVP Log,
//   BVP Tab Row, BVP Tab Reader, BVP Own Row, BVP Own Reader, BVP Page Procedure Tests and 27 pages: 12 Tab pages, 9 Own pages, 6 Act pages, each in the forms D, P1, P2)
// local object: the cells of the page action that validates Rec directly (A_Validate_TabPage_* of ByValueHandOnTableProcedure.al and
//   A_Validate_Proc_PageAction_* of ByValueHandOnView.al), with the same setups, where the action calls a local page procedure that does the validate
//   (al-runner issue 10500, runner pull request 10505).
// Probe: every setup runs on three copies of its page: D (the action does the statements itself, as the direct cell), P1 (the action calls the local
//   procedure Act1 which does them) and P2 (the action calls Act1 which calls Act2 which does them). Own tables, readers and log, so that the cells
//   of the other files stay unchanged and the SingleInstance log has one test codeunit.
//   - Pg_Tab_*: the 22 routes of A_Validate_TabPage_* (Card and List pages, with and without a SourceTableView, OpenEdit, OpenView, OpenNew, GoToKey, Next, Last, Page.Run,
//     Page.RunModal with a handler); the statements are Reader.Record('page rec'), Rec.Validate(Rec.Code, 'X'), Reader.Record('caller after').
//   - Pg_Own_*: the three A_Validate_Proc_PageAction_* cells (a List run with a filtered record, a List that filters itself in OnOpenPage, a Card run with a
//     filtered record); the statements are Rec.Mode := 1, Rec.Validate(Rec.Code, 'X'), Reader.Record('caller after').
//   - Pg_Act_*: a List and a Card whose action itself does Rec.FilterGroup(2), Rec.SetRange(Flag, true), Rec.FilterGroup(0) before the statements of Pg_Own_*.
//   Each test ends in the values of the slots (page rec, copy, trigger rec, caller after, each with its view). The P1 and P2 tests also run the D form of the
//   same setup first and observe 'equals the direct form' (all slot values equal, as text).
// Facts (BC 29.0 measured locally, 27.5 and 28.5 by the corpus CI): in all 27 setups (22 Tab routes, 3 Own cells, 2 Act cells) the form with one page procedure and the form with two page procedures read, slot by slot (page rec, copy, trigger rec, caller after and their views), as the direct form of the same setup; 54 comparisons, all equal, in two identical runs on BC 29. The direct forms read as the cells they copy (copy view-less with the whole table, Rec in the trigger and after the Validate with the page's view). The Act cells: a filter set in the action (FilterGroup(2), SetRange(Flag, true), FilterGroup(0)) shows in group 2 of Rec in the trigger and after, on a List and on a Card, as in the Own cell with the filter in OnOpenPage.
//   Claim: each test has one CLAIM line; its Observer.Expect lines are the values.
// BC versions: 27.5, 28.5, 29.0

// local object: the log of the cells of this file (a SingleInstance codeunit, only the test codeunit of this file uses it).
codeunit 91017 "BVP Log"
{
    SingleInstance = true;

    var
        Entries: Dictionary of [Text, Text];

    procedure Put(Slot: Text; Value: Text)
    var
        Old: Text;
    begin
        if Entries.Get(Slot, Old) then
            Entries.Set(Slot, Old + ' | ' + Value)
        else
            Entries.Add(Slot, Value);
    end;

    procedure Peek(Slot: Text): Text
    var
        Value: Text;
    begin
        if not Entries.Get(Slot, Value) then
            exit('(not raised)');
        exit(Value);
    end;

    procedure Take(Slot: Text): Text
    var
        Value: Text;
    begin
        if not Entries.Get(Slot, Value) then
            exit('(not raised)');
        Entries.Remove(Slot);
        exit(Value);
    end;

    procedure Reset()
    begin
        Clear(Entries);
    end;
}

// local object: BVH Tab Row of ByValueHandOnTableProcedure.al, with this file's reader.
table 91018 "BVP Tab Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
        field(3; Status; Option) { OptionMembers = Open,Posted; }
        field(4; Amount; Decimal) { }
        field(5; Total; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("BVH Line".Amt where(RowId = field(Id)));
        }
        field(6; Code; Code[10])
        {
            trigger OnValidate()
            var
                Reader: Codeunit "BVP Tab Reader";
            begin
                Take(Rec, 'copy');
                Reader.Record('trigger rec', Rec);
            end;
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByName; Name) { }
    }

    procedure Take(R: Record "BVP Tab Row"; Tag: Text)
    var
        Reader: Codeunit "BVP Tab Reader";
    begin
        Reader.Record(Tag, R);
    end;
}

// local object: the reader of BVP Tab Row (as BVH Tab Reader).
codeunit 91019 "BVP Tab Reader"
{
    procedure Describe(var R: Record "BVP Tab Row"): Text
    var
        Result: Text;
        Group: Integer;
        WasMarkedOnly: Boolean;
    begin
        Result := 'ld=' + Format(R.AreFieldsLoaded(Name), 0, 9);
        Group := R.FilterGroup();
        WasMarkedOnly := R.MarkedOnly();
        Result += ' temp=' + Format(R.IsTemporary(), 0, 9);
        Result += ' gs={' + Groups(R) + '}';
        R.FilterGroup(Group);
        Result += ' grp=' + Format(Group) + ' n=' + Format(R.Count()) + ' key=' + R.CurrentKey() + ' asc=' + Format(R.Ascending(), 0, 9);
        Result += ' mo=' + Format(WasMarkedOnly, 0, 9);
        Result += ' id=' + Format(R.Id) + ' name=' + R.Name + ' status=' + Format(R.Status, 0, 9) + ' amt=' + Format(R.Amount, 0, 9);
        Result += ' total=' + Format(R.Total, 0, 9) + ' code=' + R.Code + ' pos=' + R.GetPosition();
        exit(Result);
    end;

    local procedure Groups(var R: Record "BVP Tab Row"): Text
    var
        G: Integer;
        Result: Text;
    begin
        for G := -1 to 7 do begin
            R.FilterGroup(G);
            if R.GetFilters() <> '' then
                Result += Format(G) + ':' + R.GetFilters() + ';';
        end;
        R.FilterGroup(0);
        exit(Result);
    end;

    procedure Record(Slot: Text; var R: Record "BVP Tab Row")
    var
        Log: Codeunit "BVP Log";
    begin
        Log.Put(Slot, Describe(R));
        Log.Put(Slot + ' view', R.GetView());
    end;
}

// local object: BVH Own Row of ByValueHandOnView.al (the fields the Code trigger of the cells reads), with this file's reader.
table 91023 "BVP Own Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
        field(3; Status; Option) { OptionMembers = Open,Posted; }
        field(4; Flag; Boolean) { }
        field(5; Mode; Integer) { }
        field(9; Code; Code[10])
        {
            trigger OnValidate()
            begin
                if Mode = 0 then
                    exit;
                CheckValue(Rec, 'copy');
                Reader.Record('trigger rec', Rec);
            end;
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByName; Name) { }
    }

    var
        Reader: Codeunit "BVP Own Reader";

    local procedure CheckValue(R: Record "BVP Own Row"; Slot: Text)
    begin
        Reader.Record(Slot, R);
    end;
}

// local object: the reader of BVP Own Row (as BVH Own Reader).
codeunit 91024 "BVP Own Reader"
{
    procedure Describe(var R: Record "BVP Own Row"): Text
    var
        Result: Text;
        Group: Integer;
        WasMarkedOnly: Boolean;
    begin
        Result := 'ld=' + Format(R.AreFieldsLoaded(Name));
        Group := R.FilterGroup();
        WasMarkedOnly := R.MarkedOnly();
        Result += ' temp=' + Format(R.IsTemporary());
        Result += ' gs={' + Groups(R) + '}';
        R.FilterGroup(Group);
        Result += ' grp=' + Format(Group) + ' n=' + Format(R.Count()) + ' key=' + R.CurrentKey() + ' asc=' + Format(R.Ascending());
        Result += ' iso=' + Format(R.ReadIsolation());
        Result += ' mo=' + Format(WasMarkedOnly);
        exit(Result + ' id=' + Format(R.Id) + ' name=' + R.Name);
    end;

    local procedure Groups(var R: Record "BVP Own Row"): Text
    var
        G: Integer;
        Result: Text;
    begin
        for G := -1 to 7 do begin
            R.FilterGroup(G);
            if R.GetFilters() <> '' then
                Result += Format(G) + ':' + R.GetFilters() + ';';
        end;
        R.FilterGroup(0);
        exit(Result);
    end;

    procedure Record(Slot: Text; var R: Record "BVP Own Row")
    var
        Log: Codeunit "BVP Log";
    begin
        Log.Put(Slot, Describe(R));
        Log.Put(Slot + ' view', R.GetView());
    end;
}
// local object: page of the Tab cells, form D (the action does the statements itself)
page 91026 "BVP Tab Card View D"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Tab Row";
    SourceTableView = sorting(Name) where(Status = const(Open));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Reader.Record('page rec', Rec);
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVP Tab Reader";
}

// local object: page of the Tab cells, form P1 (the action calls a local procedure that does them)
page 91027 "BVP Tab Card View P1"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Tab Row";
    SourceTableView = sorting(Name) where(Status = const(Open));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Act1();
                end;
            }
        }
    }

    local procedure Act1()
    begin
        Reader.Record('page rec', Rec);
        Rec.Validate(Rec.Code, 'X');
        Reader.Record('caller after', Rec);
    end;

    var
        Reader: Codeunit "BVP Tab Reader";
}

// local object: page of the Tab cells, form P2 (the action calls P1 which calls P2 which does them)
page 91028 "BVP Tab Card View P2"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Tab Row";
    SourceTableView = sorting(Name) where(Status = const(Open));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Act1();
                end;
            }
        }
    }

    local procedure Act1()
    begin
        Act2();
    end;

    local procedure Act2()
    begin
        Reader.Record('page rec', Rec);
        Rec.Validate(Rec.Code, 'X');
        Reader.Record('caller after', Rec);
    end;

    var
        Reader: Codeunit "BVP Tab Reader";
}

// local object: page of the Tab cells, form D (the action does the statements itself)
page 91029 "BVP Tab Card D"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Tab Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Reader.Record('page rec', Rec);
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVP Tab Reader";
}

// local object: page of the Tab cells, form P1 (the action calls a local procedure that does them)
page 91032 "BVP Tab Card P1"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Tab Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Act1();
                end;
            }
        }
    }

    local procedure Act1()
    begin
        Reader.Record('page rec', Rec);
        Rec.Validate(Rec.Code, 'X');
        Reader.Record('caller after', Rec);
    end;

    var
        Reader: Codeunit "BVP Tab Reader";
}

// local object: page of the Tab cells, form P2 (the action calls P1 which calls P2 which does them)
page 91033 "BVP Tab Card P2"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Tab Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Act1();
                end;
            }
        }
    }

    local procedure Act1()
    begin
        Act2();
    end;

    local procedure Act2()
    begin
        Reader.Record('page rec', Rec);
        Rec.Validate(Rec.Code, 'X');
        Reader.Record('caller after', Rec);
    end;

    var
        Reader: Codeunit "BVP Tab Reader";
}

// local object: page of the Tab cells, form D (the action does the statements itself)
page 91034 "BVP Tab List View D"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Tab Row";
    SourceTableView = sorting(Name) where(Status = const(Open));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Reader.Record('page rec', Rec);
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVP Tab Reader";
}

// local object: page of the Tab cells, form P1 (the action calls a local procedure that does them)
page 91035 "BVP Tab List View P1"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Tab Row";
    SourceTableView = sorting(Name) where(Status = const(Open));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Act1();
                end;
            }
        }
    }

    local procedure Act1()
    begin
        Reader.Record('page rec', Rec);
        Rec.Validate(Rec.Code, 'X');
        Reader.Record('caller after', Rec);
    end;

    var
        Reader: Codeunit "BVP Tab Reader";
}

// local object: page of the Tab cells, form P2 (the action calls P1 which calls P2 which does them)
page 91036 "BVP Tab List View P2"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Tab Row";
    SourceTableView = sorting(Name) where(Status = const(Open));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Act1();
                end;
            }
        }
    }

    local procedure Act1()
    begin
        Act2();
    end;

    local procedure Act2()
    begin
        Reader.Record('page rec', Rec);
        Rec.Validate(Rec.Code, 'X');
        Reader.Record('caller after', Rec);
    end;

    var
        Reader: Codeunit "BVP Tab Reader";
}

// local object: page of the Tab cells, form D (the action does the statements itself)
page 91037 "BVP Tab List D"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Tab Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Reader.Record('page rec', Rec);
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVP Tab Reader";
}

// local object: page of the Tab cells, form P1 (the action calls a local procedure that does them)
page 91038 "BVP Tab List P1"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Tab Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Act1();
                end;
            }
        }
    }

    local procedure Act1()
    begin
        Reader.Record('page rec', Rec);
        Rec.Validate(Rec.Code, 'X');
        Reader.Record('caller after', Rec);
    end;

    var
        Reader: Codeunit "BVP Tab Reader";
}

// local object: page of the Tab cells, form P2 (the action calls P1 which calls P2 which does them)
page 91039 "BVP Tab List P2"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Tab Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Act1();
                end;
            }
        }
    }

    local procedure Act1()
    begin
        Act2();
    end;

    local procedure Act2()
    begin
        Reader.Record('page rec', Rec);
        Rec.Validate(Rec.Code, 'X');
        Reader.Record('caller after', Rec);
    end;

    var
        Reader: Codeunit "BVP Tab Reader";
}

// local object: page of the Own cells, form D (the action does the statements itself)
page 91042 "BVP Own List D"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Own Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Rec.Mode := 1;
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVP Own Reader";
}

// local object: page of the Own cells, form P1 (the action calls a local procedure that does them)
page 91043 "BVP Own List P1"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Own Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Act1();
                end;
            }
        }
    }

    local procedure Act1()
    begin
        Rec.Mode := 1;
        Rec.Validate(Rec.Code, 'X');
        Reader.Record('caller after', Rec);
    end;

    var
        Reader: Codeunit "BVP Own Reader";
}

// local object: page of the Own cells, form P2 (the action calls P1 which calls P2 which does them)
page 91044 "BVP Own List P2"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Own Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Act1();
                end;
            }
        }
    }

    local procedure Act1()
    begin
        Act2();
    end;

    local procedure Act2()
    begin
        Rec.Mode := 1;
        Rec.Validate(Rec.Code, 'X');
        Reader.Record('caller after', Rec);
    end;

    var
        Reader: Codeunit "BVP Own Reader";
}

// local object: page of the Own cells, form D (the action does the statements itself)
page 91045 "BVP Own Flag List D"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Own Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Rec.Mode := 1;
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Flag, true);
        Rec.FilterGroup(0);
    end;

    var
        Reader: Codeunit "BVP Own Reader";
}

// local object: page of the Own cells, form P1 (the action calls a local procedure that does them)
page 91046 "BVP Own Flag List P1"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Own Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Act1();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Flag, true);
        Rec.FilterGroup(0);
    end;

    local procedure Act1()
    begin
        Rec.Mode := 1;
        Rec.Validate(Rec.Code, 'X');
        Reader.Record('caller after', Rec);
    end;

    var
        Reader: Codeunit "BVP Own Reader";
}

// local object: page of the Own cells, form P2 (the action calls P1 which calls P2 which does them)
page 91047 "BVP Own Flag List P2"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Own Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Act1();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Flag, true);
        Rec.FilterGroup(0);
    end;

    local procedure Act1()
    begin
        Act2();
    end;

    local procedure Act2()
    begin
        Rec.Mode := 1;
        Rec.Validate(Rec.Code, 'X');
        Reader.Record('caller after', Rec);
    end;

    var
        Reader: Codeunit "BVP Own Reader";
}

// local object: page of the Own cells, form D (the action does the statements itself)
page 91048 "BVP Own Card D"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Own Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Rec.Mode := 1;
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVP Own Reader";
}

// local object: page of the Own cells, form P1 (the action calls a local procedure that does them)
page 91049 "BVP Own Card P1"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Own Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Act1();
                end;
            }
        }
    }

    local procedure Act1()
    begin
        Rec.Mode := 1;
        Rec.Validate(Rec.Code, 'X');
        Reader.Record('caller after', Rec);
    end;

    var
        Reader: Codeunit "BVP Own Reader";
}

// local object: page of the Own cells, form P2 (the action calls P1 which calls P2 which does them)
page 91051 "BVP Own Card P2"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Own Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Act1();
                end;
            }
        }
    }

    local procedure Act1()
    begin
        Act2();
    end;

    local procedure Act2()
    begin
        Rec.Mode := 1;
        Rec.Validate(Rec.Code, 'X');
        Reader.Record('caller after', Rec);
    end;

    var
        Reader: Codeunit "BVP Own Reader";
}

// local object: page whose action sets the filter groups itself, form D (the action does the statements itself)
page 91055 "BVP Act List D"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Own Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Rec.FilterGroup(2);
                    Rec.SetRange(Flag, true);
                    Rec.FilterGroup(0);
                    Rec.Mode := 1;
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVP Own Reader";
}

// local object: page whose action sets the filter groups itself, form P1 (the action calls a local procedure that does them)
page 91056 "BVP Act List P1"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Own Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Act1();
                end;
            }
        }
    }

    local procedure Act1()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Flag, true);
        Rec.FilterGroup(0);
        Rec.Mode := 1;
        Rec.Validate(Rec.Code, 'X');
        Reader.Record('caller after', Rec);
    end;

    var
        Reader: Codeunit "BVP Own Reader";
}

// local object: page whose action sets the filter groups itself, form P2 (the action calls P1 which calls P2 which does them)
page 91057 "BVP Act List P2"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Own Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Act1();
                end;
            }
        }
    }

    local procedure Act1()
    begin
        Act2();
    end;

    local procedure Act2()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Flag, true);
        Rec.FilterGroup(0);
        Rec.Mode := 1;
        Rec.Validate(Rec.Code, 'X');
        Reader.Record('caller after', Rec);
    end;

    var
        Reader: Codeunit "BVP Own Reader";
}

// local object: page whose action sets the filter groups itself, form D (the action does the statements itself)
page 91058 "BVP Act Card D"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Own Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Rec.FilterGroup(2);
                    Rec.SetRange(Flag, true);
                    Rec.FilterGroup(0);
                    Rec.Mode := 1;
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVP Own Reader";
}

// local object: page whose action sets the filter groups itself, form P1 (the action calls a local procedure that does them)
page 91059 "BVP Act Card P1"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Own Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Act1();
                end;
            }
        }
    }

    local procedure Act1()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Flag, true);
        Rec.FilterGroup(0);
        Rec.Mode := 1;
        Rec.Validate(Rec.Code, 'X');
        Reader.Record('caller after', Rec);
    end;

    var
        Reader: Codeunit "BVP Own Reader";
}

// local object: page whose action sets the filter groups itself, form P2 (the action calls P1 which calls P2 which does them)
page 91060 "BVP Act Card P2"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVP Own Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Act1();
                end;
            }
        }
    }

    local procedure Act1()
    begin
        Act2();
    end;

    local procedure Act2()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Flag, true);
        Rec.FilterGroup(0);
        Rec.Mode := 1;
        Rec.Validate(Rec.Code, 'X');
        Reader.Record('caller after', Rec);
    end;

    var
        Reader: Codeunit "BVP Own Reader";
}

// local object: the cells. Rows of the Tab cells: 1 (C-NAME, Open), 2 (B-NAME, Posted), 3 (A-NAME, Open), 4 (D-NAME, Posted); rows of the Own cells: 1 (C-NAME, Open, Flag),
// 2 (B-NAME, Posted, Flag), 3 (A-NAME, Open, no Flag).
codeunit 91025 "BVP Page Procedure Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "BVP Log";

    local procedure SeedTab()
    var
        Row: Record "BVP Tab Row";
        Line: Record "BVH Line";
    begin
        Row.DeleteAll();
        Line.DeleteAll();
        AddTabRow(1, 'C-NAME', 0, 30);
        AddTabRow(2, 'B-NAME', 1, 20);
        AddTabRow(3, 'A-NAME', 0, 10);
        AddTabRow(4, 'D-NAME', 1, 40);
        AddTabLine(1, 1, 5);
        AddTabLine(2, 1, 7);
        AddTabLine(3, 3, 3);
        AddTabLine(6, 4, 17);
        Log.Reset();
    end;

    local procedure AddTabRow(Id: Integer; Name: Text[20]; Status: Option; Amount: Decimal)
    var
        Row: Record "BVP Tab Row";
    begin
        Row.Init();
        Row.Id := Id;
        Row.Name := Name;
        Row.Status := Status;
        Row.Amount := Amount;
        Row.Insert();
    end;

    local procedure AddTabLine(Id: Integer; RowId: Integer; Amt: Decimal)
    var
        Line: Record "BVH Line";
    begin
        Line.Init();
        Line.Id := Id;
        Line.RowId := RowId;
        Line.Day := 1;
        Line.Amt := Amt;
        Line.Insert();
    end;

    local procedure SeedOwn()
    var
        Row: Record "BVP Own Row";
    begin
        Row.DeleteAll();
        AddOwnRow(1, 'C-NAME', 0, true);
        AddOwnRow(2, 'B-NAME', 1, true);
        AddOwnRow(3, 'A-NAME', 0, false);
        Log.Reset();
    end;

    local procedure AddOwnRow(Id: Integer; Name: Text[20]; Status: Option; Flag: Boolean)
    var
        Row: Record "BVP Own Row";
    begin
        Row.Init();
        Row.Id := Id;
        Row.Name := Name;
        Row.Status := Status;
        Row.Flag := Flag;
        Row.Insert();
    end;

    local procedure ObserveSlot(var Observer: Codeunit "Probe Observer"; Slot: Text)
    begin
        Observer.Observe(Slot, Log.Take(Slot));
        Observer.Observe(Slot + ' view', Log.Take(Slot + ' view'));
    end;

    local procedure ObserveTab(var Observer: Codeunit "Probe Observer"; WithPage: Boolean)
    begin
        if WithPage then
            ObserveSlot(Observer, 'page rec');
        ObserveSlot(Observer, 'copy');
        ObserveSlot(Observer, 'trigger rec');
        ObserveSlot(Observer, 'caller after');
    end;

    local procedure ObserveOwn(var Observer: Codeunit "Probe Observer"; WithPage: Boolean)
    begin
        ObserveSlot(Observer, 'copy');
        ObserveSlot(Observer, 'trigger rec');
        ObserveSlot(Observer, 'caller after');
    end;

    local procedure TabText(WithPage: Boolean): Text
    begin
        exit(Log.Peek('page rec') + Log.Peek('page rec view') + Log.Peek('copy') + Log.Peek('copy view') + Log.Peek('trigger rec') + Log.Peek('trigger rec view') + Log.Peek('caller after') + Log.Peek('caller after view'));
    end;

    local procedure OwnText(WithPage: Boolean): Text
    begin
        exit(Log.Peek('copy') + Log.Peek('copy view') + Log.Peek('trigger rec') + Log.Peek('trigger rec view') + Log.Peek('caller after') + Log.Peek('caller after view'));
    end;

    [ModalPageHandler]
    procedure CardHD(var P: TestPage "BVP Tab Card D")
    begin
        P.ValidateCode.Invoke();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure CardHP1(var P: TestPage "BVP Tab Card P1")
    begin
        P.ValidateCode.Invoke();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure CardHP2(var P: TestPage "BVP Tab Card P2")
    begin
        P.ValidateCode.Invoke();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ListHD(var P: TestPage "BVP Tab List D")
    begin
        P.GoToKey(3);
        P.ValidateCode.Invoke();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ListHP1(var P: TestPage "BVP Tab List P1")
    begin
        P.GoToKey(3);
        P.ValidateCode.Invoke();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ListHP2(var P: TestPage "BVP Tab List P2")
    begin
        P.GoToKey(3);
        P.ValidateCode.Invoke();
        P.OK().Invoke();
    end;

    local procedure Run_Tab_CardSourceTableView_OpenEdit(Form: Text)
    var
        PD: TestPage "BVP Tab Card View D";
        PP1: TestPage "BVP Tab Card View P1";
        PP2: TestPage "BVP Tab Card View P2";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    PD.OpenEdit();
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    PP1.OpenEdit();
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    PP2.OpenEdit();
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Tab_CardSourceTableView_OpenView(Form: Text)
    var
        PD: TestPage "BVP Tab Card View D";
        PP1: TestPage "BVP Tab Card View P1";
        PP2: TestPage "BVP Tab Card View P2";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    PD.OpenView();
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    PP1.OpenView();
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    PP2.OpenView();
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Tab_CardSourceTableView_OpenNew(Form: Text)
    var
        PD: TestPage "BVP Tab Card View D";
        PP1: TestPage "BVP Tab Card View P1";
        PP2: TestPage "BVP Tab Card View P2";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    PD.OpenNew();
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    PP1.OpenNew();
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    PP2.OpenNew();
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Tab_CardSourceTableView_OpenNewIdTyped(Form: Text)
    var
        PD: TestPage "BVP Tab Card View D";
        PP1: TestPage "BVP Tab Card View P1";
        PP2: TestPage "BVP Tab Card View P2";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    PD.OpenNew();
                    PD.Id.SetValue(7);
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    PP1.OpenNew();
                    PP1.Id.SetValue(7);
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    PP2.OpenNew();
                    PP2.Id.SetValue(7);
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Tab_Card_OpenEdit(Form: Text)
    var
        PD: TestPage "BVP Tab Card D";
        PP1: TestPage "BVP Tab Card P1";
        PP2: TestPage "BVP Tab Card P2";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    PD.OpenEdit();
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    PP1.OpenEdit();
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    PP2.OpenEdit();
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Tab_Card_OpenNew(Form: Text)
    var
        PD: TestPage "BVP Tab Card D";
        PP1: TestPage "BVP Tab Card P1";
        PP2: TestPage "BVP Tab Card P2";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    PD.OpenNew();
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    PP1.OpenNew();
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    PP2.OpenNew();
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Tab_Card_OpenNewIdTyped(Form: Text)
    var
        PD: TestPage "BVP Tab Card D";
        PP1: TestPage "BVP Tab Card P1";
        PP2: TestPage "BVP Tab Card P2";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    PD.OpenNew();
                    PD.Id.SetValue(7);
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    PP1.OpenNew();
                    PP1.Id.SetValue(7);
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    PP2.OpenNew();
                    PP2.Id.SetValue(7);
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Tab_CardSourceTableView_OpenEditGoToKey(Form: Text)
    var
        PD: TestPage "BVP Tab Card View D";
        PP1: TestPage "BVP Tab Card View P1";
        PP2: TestPage "BVP Tab Card View P2";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    PD.OpenEdit();
                    PD.GoToKey(1);
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    PP1.OpenEdit();
                    PP1.GoToKey(1);
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    PP2.OpenEdit();
                    PP2.GoToKey(1);
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Tab_ListSourceTableView_OpenEditGoToKeySecondRow(Form: Text)
    var
        PD: TestPage "BVP Tab List View D";
        PP1: TestPage "BVP Tab List View P1";
        PP2: TestPage "BVP Tab List View P2";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    PD.OpenEdit();
                    PD.GoToKey(1);
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    PP1.OpenEdit();
                    PP1.GoToKey(1);
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    PP2.OpenEdit();
                    PP2.GoToKey(1);
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Tab_ListSourceTableView_OpenEditFirstRow(Form: Text)
    var
        PD: TestPage "BVP Tab List View D";
        PP1: TestPage "BVP Tab List View P1";
        PP2: TestPage "BVP Tab List View P2";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    PD.OpenEdit();
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    PP1.OpenEdit();
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    PP2.OpenEdit();
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Tab_ListSourceTableView_OpenViewGoToKeySecondRow(Form: Text)
    var
        PD: TestPage "BVP Tab List View D";
        PP1: TestPage "BVP Tab List View P1";
        PP2: TestPage "BVP Tab List View P2";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    PD.OpenView();
                    PD.GoToKey(1);
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    PP1.OpenView();
                    PP1.GoToKey(1);
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    PP2.OpenView();
                    PP2.GoToKey(1);
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Tab_List_OpenEditGoToKeySecondRow(Form: Text)
    var
        PD: TestPage "BVP Tab List D";
        PP1: TestPage "BVP Tab List P1";
        PP2: TestPage "BVP Tab List P2";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    PD.OpenEdit();
                    PD.GoToKey(2);
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    PP1.OpenEdit();
                    PP1.GoToKey(2);
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    PP2.OpenEdit();
                    PP2.GoToKey(2);
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Tab_List_OpenEditFirstRow(Form: Text)
    var
        PD: TestPage "BVP Tab List D";
        PP1: TestPage "BVP Tab List P1";
        PP2: TestPage "BVP Tab List P2";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    PD.OpenEdit();
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    PP1.OpenEdit();
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    PP2.OpenEdit();
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Tab_List_OpenEditNext(Form: Text)
    var
        PD: TestPage "BVP Tab List D";
        PP1: TestPage "BVP Tab List P1";
        PP2: TestPage "BVP Tab List P2";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    PD.OpenEdit();
                    PD.Next();
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    PP1.OpenEdit();
                    PP1.Next();
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    PP2.OpenEdit();
                    PP2.Next();
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Tab_List_OpenEditLast(Form: Text)
    var
        PD: TestPage "BVP Tab List D";
        PP1: TestPage "BVP Tab List P1";
        PP2: TestPage "BVP Tab List P2";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    PD.OpenEdit();
                    PD.Last();
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    PP1.OpenEdit();
                    PP1.Last();
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    PP2.OpenEdit();
                    PP2.Last();
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Tab_List_OpenEditGoToKeyThirdRow(Form: Text)
    var
        PD: TestPage "BVP Tab List D";
        PP1: TestPage "BVP Tab List P1";
        PP2: TestPage "BVP Tab List P2";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    PD.OpenEdit();
                    PD.GoToKey(3);
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    PP1.OpenEdit();
                    PP1.GoToKey(3);
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    PP2.OpenEdit();
                    PP2.GoToKey(3);
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Tab_List_RunFilteredGoToKeyThirdRow(Form: Text)
    var
        Row: Record "BVP Tab Row";
        PD: TestPage "BVP Tab List D";
        PP1: TestPage "BVP Tab List P1";
        PP2: TestPage "BVP Tab List P2";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    PD.Trap();
                    Page.Run(Page::"BVP Tab List D", Row);
                    PD.GoToKey(3);
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    PP1.Trap();
                    Page.Run(Page::"BVP Tab List P1", Row);
                    PP1.GoToKey(3);
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    PP2.Trap();
                    Page.Run(Page::"BVP Tab List P2", Row);
                    PP2.GoToKey(3);
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Tab_Card_RunModalFiltered(Form: Text)
    var
        Row: Record "BVP Tab Row";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    Page.RunModal(Page::"BVP Tab Card D", Row);
                end;
            'P1':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    Page.RunModal(Page::"BVP Tab Card P1", Row);
                end;
            'P2':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    Page.RunModal(Page::"BVP Tab Card P2", Row);
                end;
        end;
    end;

    local procedure Run_Tab_Card_RunModalFilteredAfterGet(Form: Text)
    var
        Row: Record "BVP Tab Row";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    Row.Get(3);
                    Page.RunModal(Page::"BVP Tab Card D", Row);
                end;
            'P1':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    Row.Get(3);
                    Page.RunModal(Page::"BVP Tab Card P1", Row);
                end;
            'P2':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    Row.Get(3);
                    Page.RunModal(Page::"BVP Tab Card P2", Row);
                end;
        end;
    end;

    local procedure Run_Tab_Card_RunModalUnfilteredAfterGet(Form: Text)
    var
        Row: Record "BVP Tab Row";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    Row.Get(2);
                    Page.RunModal(Page::"BVP Tab Card D", Row);
                end;
            'P1':
                begin
                    Row.Get(2);
                    Page.RunModal(Page::"BVP Tab Card P1", Row);
                end;
            'P2':
                begin
                    Row.Get(2);
                    Page.RunModal(Page::"BVP Tab Card P2", Row);
                end;
        end;
    end;

    local procedure Run_Tab_List_RunModalFilteredGoToKeyThirdRow(Form: Text)
    var
        Row: Record "BVP Tab Row";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    Page.RunModal(Page::"BVP Tab List D", Row);
                end;
            'P1':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    Page.RunModal(Page::"BVP Tab List P1", Row);
                end;
            'P2':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    Page.RunModal(Page::"BVP Tab List P2", Row);
                end;
        end;
    end;

    local procedure Run_Tab_List_RunModalUnfilteredGoToKeyThirdRow(Form: Text)
    var
        Row: Record "BVP Tab Row";
    begin
        SeedTab();
        case Form of
            'D':
                begin
                    Page.RunModal(Page::"BVP Tab List D", Row);
                end;
            'P1':
                begin
                    Page.RunModal(Page::"BVP Tab List P1", Row);
                end;
            'P2':
                begin
                    Page.RunModal(Page::"BVP Tab List P2", Row);
                end;
        end;
    end;

    local procedure Run_Own_ListRunFiltered(Form: Text)
    var
        Row: Record "BVP Own Row";
        PD: TestPage "BVP Own List D";
        PP1: TestPage "BVP Own List P1";
        PP2: TestPage "BVP Own List P2";
    begin
        SeedOwn();
        case Form of
            'D':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    PD.Trap();
                    Page.Run(Page::"BVP Own List D", Row);
                    PD.GoToKey(1);
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    PP1.Trap();
                    Page.Run(Page::"BVP Own List P1", Row);
                    PP1.GoToKey(1);
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    PP2.Trap();
                    Page.Run(Page::"BVP Own List P2", Row);
                    PP2.GoToKey(1);
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Own_ListFilteredInOnOpenPage(Form: Text)
    var
        PD: TestPage "BVP Own Flag List D";
        PP1: TestPage "BVP Own Flag List P1";
        PP2: TestPage "BVP Own Flag List P2";
    begin
        SeedOwn();
        case Form of
            'D':
                begin
                    PD.OpenView();
                    PD.GoToKey(1);
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    PP1.OpenView();
                    PP1.GoToKey(1);
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    PP2.OpenView();
                    PP2.GoToKey(1);
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Own_CardRunFiltered(Form: Text)
    var
        Row: Record "BVP Own Row";
        PD: TestPage "BVP Own Card D";
        PP1: TestPage "BVP Own Card P1";
        PP2: TestPage "BVP Own Card P2";
    begin
        SeedOwn();
        case Form of
            'D':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    PD.Trap();
                    Page.Run(Page::"BVP Own Card D", Row);
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    PP1.Trap();
                    Page.Run(Page::"BVP Own Card P1", Row);
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    PP2.Trap();
                    Page.Run(Page::"BVP Own Card P2", Row);
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Act_ListFilterInAction(Form: Text)
    var
        PD: TestPage "BVP Act List D";
        PP1: TestPage "BVP Act List P1";
        PP2: TestPage "BVP Act List P2";
    begin
        SeedOwn();
        case Form of
            'D':
                begin
                    PD.OpenView();
                    PD.GoToKey(1);
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    PP1.OpenView();
                    PP1.GoToKey(1);
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    PP2.OpenView();
                    PP2.GoToKey(1);
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    local procedure Run_Act_CardFilterInAction(Form: Text)
    var
        Row: Record "BVP Own Row";
        PD: TestPage "BVP Act Card D";
        PP1: TestPage "BVP Act Card P1";
        PP2: TestPage "BVP Act Card P2";
    begin
        SeedOwn();
        case Form of
            'D':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    PD.Trap();
                    Page.Run(Page::"BVP Act Card D", Row);
                    PD.ValidateCode.Invoke();
                    PD.Close();
                end;
            'P1':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    PP1.Trap();
                    Page.Run(Page::"BVP Act Card P1", Row);
                    PP1.ValidateCode.Invoke();
                    PP1.Close();
                end;
            'P2':
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    PP2.Trap();
                    Page.Run(Page::"BVP Act Card P2", Row);
                    PP2.ValidateCode.Invoke();
                    PP2.Close();
                end;
        end;
    end;

    [Test]
    procedure Pg_Tab_CardSourceTableView_OpenEdit_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_CardSourceTableView_OpenEdit: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_CardSourceTableView_OpenEdit('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_CardSourceTableView_OpenEdit_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_CardSourceTableView_OpenEdit reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_CardSourceTableView_OpenEdit('D');
        DirectText := TabText(true);
        Run_Tab_CardSourceTableView_OpenEdit('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_CardSourceTableView_OpenEdit_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_CardSourceTableView_OpenEdit reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_CardSourceTableView_OpenEdit('D');
        DirectText := TabText(true);
        Run_Tab_CardSourceTableView_OpenEdit('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_CardSourceTableView_OpenView_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_CardSourceTableView_OpenView: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_CardSourceTableView_OpenView('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_CardSourceTableView_OpenView_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_CardSourceTableView_OpenView reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_CardSourceTableView_OpenView('D');
        DirectText := TabText(true);
        Run_Tab_CardSourceTableView_OpenView('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_CardSourceTableView_OpenView_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_CardSourceTableView_OpenView reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_CardSourceTableView_OpenView('D');
        DirectText := TabText(true);
        Run_Tab_CardSourceTableView_OpenView('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_CardSourceTableView_OpenNew_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_CardSourceTableView_OpenNew: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_CardSourceTableView_OpenNew('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=0 name= status=0 amt=0 total=0 code= pos=Id=CONST(0)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_CardSourceTableView_OpenNew_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_CardSourceTableView_OpenNew reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_CardSourceTableView_OpenNew('D');
        DirectText := TabText(true);
        Run_Tab_CardSourceTableView_OpenNew('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=0 name= status=0 amt=0 total=0 code= pos=Id=CONST(0)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_CardSourceTableView_OpenNew_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_CardSourceTableView_OpenNew reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_CardSourceTableView_OpenNew('D');
        DirectText := TabText(true);
        Run_Tab_CardSourceTableView_OpenNew('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=0 name= status=0 amt=0 total=0 code= pos=Id=CONST(0)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_CardSourceTableView_OpenNewIdTyped_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_CardSourceTableView_OpenNewIdTyped: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_CardSourceTableView_OpenNewIdTyped('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=3 key=Name asc=true mo=false id=7 name= status=0 amt=0 total=0 code= pos=Id=CONST(7)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=3 key=Name asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=3 key=Name asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_CardSourceTableView_OpenNewIdTyped_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_CardSourceTableView_OpenNewIdTyped reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_CardSourceTableView_OpenNewIdTyped('D');
        DirectText := TabText(true);
        Run_Tab_CardSourceTableView_OpenNewIdTyped('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=3 key=Name asc=true mo=false id=7 name= status=0 amt=0 total=0 code= pos=Id=CONST(7)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=3 key=Name asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=3 key=Name asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_CardSourceTableView_OpenNewIdTyped_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_CardSourceTableView_OpenNewIdTyped reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_CardSourceTableView_OpenNewIdTyped('D');
        DirectText := TabText(true);
        Run_Tab_CardSourceTableView_OpenNewIdTyped('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=3 key=Name asc=true mo=false id=7 name= status=0 amt=0 total=0 code= pos=Id=CONST(7)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=3 key=Name asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=3 key=Name asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_Card_OpenEdit_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_Card_OpenEdit: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_Card_OpenEdit('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_Card_OpenEdit_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_Card_OpenEdit reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_Card_OpenEdit('D');
        DirectText := TabText(true);
        Run_Tab_Card_OpenEdit('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_Card_OpenEdit_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_Card_OpenEdit reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_Card_OpenEdit('D');
        DirectText := TabText(true);
        Run_Tab_Card_OpenEdit('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_Card_OpenNew_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_Card_OpenNew: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_Card_OpenNew('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code= pos=Id=CONST(0)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_Card_OpenNew_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_Card_OpenNew reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_Card_OpenNew('D');
        DirectText := TabText(true);
        Run_Tab_Card_OpenNew('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code= pos=Id=CONST(0)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_Card_OpenNew_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_Card_OpenNew reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_Card_OpenNew('D');
        DirectText := TabText(true);
        Run_Tab_Card_OpenNew('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code= pos=Id=CONST(0)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_Card_OpenNewIdTyped_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_Card_OpenNewIdTyped: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_Card_OpenNewIdTyped('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code= pos=Id=CONST(7)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_Card_OpenNewIdTyped_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_Card_OpenNewIdTyped reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_Card_OpenNewIdTyped('D');
        DirectText := TabText(true);
        Run_Tab_Card_OpenNewIdTyped('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code= pos=Id=CONST(7)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_Card_OpenNewIdTyped_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_Card_OpenNewIdTyped reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_Card_OpenNewIdTyped('D');
        DirectText := TabText(true);
        Run_Tab_Card_OpenNewIdTyped('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code= pos=Id=CONST(7)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_CardSourceTableView_OpenEditGoToKey_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_CardSourceTableView_OpenEditGoToKey: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_CardSourceTableView_OpenEditGoToKey('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_CardSourceTableView_OpenEditGoToKey_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_CardSourceTableView_OpenEditGoToKey reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_CardSourceTableView_OpenEditGoToKey('D');
        DirectText := TabText(true);
        Run_Tab_CardSourceTableView_OpenEditGoToKey('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_CardSourceTableView_OpenEditGoToKey_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_CardSourceTableView_OpenEditGoToKey reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_CardSourceTableView_OpenEditGoToKey('D');
        DirectText := TabText(true);
        Run_Tab_CardSourceTableView_OpenEditGoToKey('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_ListSourceTableView_OpenEditGoToKeySecondRow_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_ListSourceTableView_OpenEditGoToKeySecondRow: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_ListSourceTableView_OpenEditGoToKeySecondRow('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_ListSourceTableView_OpenEditGoToKeySecondRow_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_ListSourceTableView_OpenEditGoToKeySecondRow reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_ListSourceTableView_OpenEditGoToKeySecondRow('D');
        DirectText := TabText(true);
        Run_Tab_ListSourceTableView_OpenEditGoToKeySecondRow('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_ListSourceTableView_OpenEditGoToKeySecondRow_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_ListSourceTableView_OpenEditGoToKeySecondRow reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_ListSourceTableView_OpenEditGoToKeySecondRow('D');
        DirectText := TabText(true);
        Run_Tab_ListSourceTableView_OpenEditGoToKeySecondRow('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_ListSourceTableView_OpenEditFirstRow_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_ListSourceTableView_OpenEditFirstRow: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_ListSourceTableView_OpenEditFirstRow('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_ListSourceTableView_OpenEditFirstRow_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_ListSourceTableView_OpenEditFirstRow reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_ListSourceTableView_OpenEditFirstRow('D');
        DirectText := TabText(true);
        Run_Tab_ListSourceTableView_OpenEditFirstRow('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_ListSourceTableView_OpenEditFirstRow_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_ListSourceTableView_OpenEditFirstRow reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_ListSourceTableView_OpenEditFirstRow('D');
        DirectText := TabText(true);
        Run_Tab_ListSourceTableView_OpenEditFirstRow('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_ListSourceTableView_OpenViewGoToKeySecondRow_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_ListSourceTableView_OpenViewGoToKeySecondRow: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_ListSourceTableView_OpenViewGoToKeySecondRow('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_ListSourceTableView_OpenViewGoToKeySecondRow_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_ListSourceTableView_OpenViewGoToKeySecondRow reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_ListSourceTableView_OpenViewGoToKeySecondRow('D');
        DirectText := TabText(true);
        Run_Tab_ListSourceTableView_OpenViewGoToKeySecondRow('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_ListSourceTableView_OpenViewGoToKeySecondRow_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_ListSourceTableView_OpenViewGoToKeySecondRow reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_ListSourceTableView_OpenViewGoToKeySecondRow('D');
        DirectText := TabText(true);
        Run_Tab_ListSourceTableView_OpenViewGoToKeySecondRow('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_List_OpenEditGoToKeySecondRow_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_List_OpenEditGoToKeySecondRow: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_List_OpenEditGoToKeySecondRow('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code= pos=Id=CONST(2)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_List_OpenEditGoToKeySecondRow_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_List_OpenEditGoToKeySecondRow reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_List_OpenEditGoToKeySecondRow('D');
        DirectText := TabText(true);
        Run_Tab_List_OpenEditGoToKeySecondRow('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code= pos=Id=CONST(2)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_List_OpenEditGoToKeySecondRow_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_List_OpenEditGoToKeySecondRow reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_List_OpenEditGoToKeySecondRow('D');
        DirectText := TabText(true);
        Run_Tab_List_OpenEditGoToKeySecondRow('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code= pos=Id=CONST(2)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_List_OpenEditFirstRow_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_List_OpenEditFirstRow: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_List_OpenEditFirstRow('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_List_OpenEditFirstRow_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_List_OpenEditFirstRow reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_List_OpenEditFirstRow('D');
        DirectText := TabText(true);
        Run_Tab_List_OpenEditFirstRow('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_List_OpenEditFirstRow_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_List_OpenEditFirstRow reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_List_OpenEditFirstRow('D');
        DirectText := TabText(true);
        Run_Tab_List_OpenEditFirstRow('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_List_OpenEditNext_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_List_OpenEditNext: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_List_OpenEditNext('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code= pos=Id=CONST(2)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_List_OpenEditNext_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_List_OpenEditNext reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_List_OpenEditNext('D');
        DirectText := TabText(true);
        Run_Tab_List_OpenEditNext('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code= pos=Id=CONST(2)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_List_OpenEditNext_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_List_OpenEditNext reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_List_OpenEditNext('D');
        DirectText := TabText(true);
        Run_Tab_List_OpenEditNext('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code= pos=Id=CONST(2)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_List_OpenEditLast_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_List_OpenEditLast: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_List_OpenEditLast('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code= pos=Id=CONST(4)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_List_OpenEditLast_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_List_OpenEditLast reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_List_OpenEditLast('D');
        DirectText := TabText(true);
        Run_Tab_List_OpenEditLast('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code= pos=Id=CONST(4)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_List_OpenEditLast_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_List_OpenEditLast reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_List_OpenEditLast('D');
        DirectText := TabText(true);
        Run_Tab_List_OpenEditLast('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code= pos=Id=CONST(4)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_List_OpenEditGoToKeyThirdRow_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_List_OpenEditGoToKeyThirdRow: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_List_OpenEditGoToKeyThirdRow('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_List_OpenEditGoToKeyThirdRow_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_List_OpenEditGoToKeyThirdRow reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_List_OpenEditGoToKeyThirdRow('D');
        DirectText := TabText(true);
        Run_Tab_List_OpenEditGoToKeyThirdRow('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_List_OpenEditGoToKeyThirdRow_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_List_OpenEditGoToKeyThirdRow reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_List_OpenEditGoToKeyThirdRow('D');
        DirectText := TabText(true);
        Run_Tab_List_OpenEditGoToKeyThirdRow('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_List_RunFilteredGoToKeyThirdRow_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_List_RunFilteredGoToKeyThirdRow: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_List_RunFilteredGoToKeyThirdRow('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_List_RunFilteredGoToKeyThirdRow_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_List_RunFilteredGoToKeyThirdRow reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_List_RunFilteredGoToKeyThirdRow('D');
        DirectText := TabText(true);
        Run_Tab_List_RunFilteredGoToKeyThirdRow('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Tab_List_RunFilteredGoToKeyThirdRow_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_List_RunFilteredGoToKeyThirdRow reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_List_RunFilteredGoToKeyThirdRow('D');
        DirectText := TabText(true);
        Run_Tab_List_RunFilteredGoToKeyThirdRow('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardHD')]
    procedure Pg_Tab_Card_RunModalFiltered_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_Card_RunModalFiltered: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_Card_RunModalFiltered('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardHD,CardHP1')]
    procedure Pg_Tab_Card_RunModalFiltered_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_Card_RunModalFiltered reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_Card_RunModalFiltered('D');
        DirectText := TabText(true);
        Run_Tab_Card_RunModalFiltered('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardHD,CardHP2')]
    procedure Pg_Tab_Card_RunModalFiltered_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_Card_RunModalFiltered reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_Card_RunModalFiltered('D');
        DirectText := TabText(true);
        Run_Tab_Card_RunModalFiltered('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardHD')]
    procedure Pg_Tab_Card_RunModalFilteredAfterGet_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_Card_RunModalFilteredAfterGet: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_Card_RunModalFilteredAfterGet('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardHD,CardHP1')]
    procedure Pg_Tab_Card_RunModalFilteredAfterGet_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_Card_RunModalFilteredAfterGet reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_Card_RunModalFilteredAfterGet('D');
        DirectText := TabText(true);
        Run_Tab_Card_RunModalFilteredAfterGet('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardHD,CardHP2')]
    procedure Pg_Tab_Card_RunModalFilteredAfterGet_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_Card_RunModalFilteredAfterGet reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_Card_RunModalFilteredAfterGet('D');
        DirectText := TabText(true);
        Run_Tab_Card_RunModalFilteredAfterGet('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardHD')]
    procedure Pg_Tab_Card_RunModalUnfilteredAfterGet_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_Card_RunModalUnfilteredAfterGet: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_Card_RunModalUnfilteredAfterGet('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code= pos=Id=CONST(2)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardHD,CardHP1')]
    procedure Pg_Tab_Card_RunModalUnfilteredAfterGet_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_Card_RunModalUnfilteredAfterGet reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_Card_RunModalUnfilteredAfterGet('D');
        DirectText := TabText(true);
        Run_Tab_Card_RunModalUnfilteredAfterGet('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code= pos=Id=CONST(2)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardHD,CardHP2')]
    procedure Pg_Tab_Card_RunModalUnfilteredAfterGet_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_Card_RunModalUnfilteredAfterGet reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_Card_RunModalUnfilteredAfterGet('D');
        DirectText := TabText(true);
        Run_Tab_Card_RunModalUnfilteredAfterGet('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code= pos=Id=CONST(2)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListHD')]
    procedure Pg_Tab_List_RunModalFilteredGoToKeyThirdRow_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_List_RunModalFilteredGoToKeyThirdRow: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_List_RunModalFilteredGoToKeyThirdRow('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListHD,ListHP1')]
    procedure Pg_Tab_List_RunModalFilteredGoToKeyThirdRow_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_List_RunModalFilteredGoToKeyThirdRow reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_List_RunModalFilteredGoToKeyThirdRow('D');
        DirectText := TabText(true);
        Run_Tab_List_RunModalFilteredGoToKeyThirdRow('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListHD,ListHP2')]
    procedure Pg_Tab_List_RunModalFilteredGoToKeyThirdRow_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_List_RunModalFilteredGoToKeyThirdRow reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_List_RunModalFilteredGoToKeyThirdRow('D');
        DirectText := TabText(true);
        Run_Tab_List_RunModalFilteredGoToKeyThirdRow('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListHD')]
    procedure Pg_Tab_List_RunModalUnfilteredGoToKeyThirdRow_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_TabPage_List_RunModalUnfilteredGoToKeyThirdRow: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Tab_List_RunModalUnfilteredGoToKeyThirdRow('D');
        ObserveTab(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListHD,ListHP1')]
    procedure Pg_Tab_List_RunModalUnfilteredGoToKeyThirdRow_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_TabPage_List_RunModalUnfilteredGoToKeyThirdRow reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_List_RunModalUnfilteredGoToKeyThirdRow('D');
        DirectText := TabText(true);
        Run_Tab_List_RunModalUnfilteredGoToKeyThirdRow('P1');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListHD,ListHP2')]
    procedure Pg_Tab_List_RunModalUnfilteredGoToKeyThirdRow_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_TabPage_List_RunModalUnfilteredGoToKeyThirdRow reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Tab_List_RunModalUnfilteredGoToKeyThirdRow('D');
        DirectText := TabText(true);
        Run_Tab_List_RunModalUnfilteredGoToKeyThirdRow('P2');
        Observer.Observe('equals the direct form', Format(TabText(true) = DirectText, 0, 9));
        ObserveTab(Observer, true);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Own_ListRunFiltered_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_Proc_PageAction_ListRunFiltered: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Own_ListRunFiltered('D');
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Own_ListRunFiltered_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_Proc_PageAction_ListRunFiltered reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Own_ListRunFiltered('D');
        DirectText := OwnText(false);
        Run_Own_ListRunFiltered('P1');
        Observer.Observe('equals the direct form', Format(OwnText(false) = DirectText, 0, 9));
        ObserveOwn(Observer, false);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Own_ListRunFiltered_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_Proc_PageAction_ListRunFiltered reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Own_ListRunFiltered('D');
        DirectText := OwnText(false);
        Run_Own_ListRunFiltered('P2');
        Observer.Observe('equals the direct form', Format(OwnText(false) = DirectText, 0, 9));
        ObserveOwn(Observer, false);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Own_ListFilteredInOnOpenPage_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_Proc_PageAction_ListFilteredInOnOpenPage: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Own_ListFilteredInOnOpenPage('D');
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={2:Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={2:Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Own_ListFilteredInOnOpenPage_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_Proc_PageAction_ListFilteredInOnOpenPage reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Own_ListFilteredInOnOpenPage('D');
        DirectText := OwnText(false);
        Run_Own_ListFilteredInOnOpenPage('P1');
        Observer.Observe('equals the direct form', Format(OwnText(false) = DirectText, 0, 9));
        ObserveOwn(Observer, false);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={2:Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={2:Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Own_ListFilteredInOnOpenPage_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_Proc_PageAction_ListFilteredInOnOpenPage reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Own_ListFilteredInOnOpenPage('D');
        DirectText := OwnText(false);
        Run_Own_ListFilteredInOnOpenPage('P2');
        Observer.Observe('equals the direct form', Format(OwnText(false) = DirectText, 0, 9));
        ObserveOwn(Observer, false);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={2:Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={2:Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Own_CardRunFiltered_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the cell A_Validate_Proc_PageAction_CardRunFiltered: the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Own_CardRunFiltered('D');
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Own_CardRunFiltered_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the cell A_Validate_Proc_PageAction_CardRunFiltered reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Own_CardRunFiltered('D');
        DirectText := OwnText(false);
        Run_Own_CardRunFiltered('P1');
        Observer.Observe('equals the direct form', Format(OwnText(false) = DirectText, 0, 9));
        ObserveOwn(Observer, false);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Own_CardRunFiltered_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the cell A_Validate_Proc_PageAction_CardRunFiltered reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Own_CardRunFiltered('D');
        DirectText := OwnText(false);
        Run_Own_CardRunFiltered('P2');
        Observer.Observe('equals the direct form', Format(OwnText(false) = DirectText, 0, 9));
        ObserveOwn(Observer, false);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Act_ListFilterInAction_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the Pg_Own cell with the same page type, the action itself setting the filter groups first (FilterGroup(2), SetRange(Flag, true), FilterGroup(0)): the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Act_ListFilterInAction('D');
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={2:Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={2:Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Act_ListFilterInAction_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the Pg_Own cell with the same page type, the action itself setting the filter groups first (FilterGroup(2), SetRange(Flag, true), FilterGroup(0)) reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Act_ListFilterInAction('D');
        DirectText := OwnText(false);
        Run_Act_ListFilterInAction('P1');
        Observer.Observe('equals the direct form', Format(OwnText(false) = DirectText, 0, 9));
        ObserveOwn(Observer, false);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={2:Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={2:Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Act_ListFilterInAction_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the Pg_Own cell with the same page type, the action itself setting the filter groups first (FilterGroup(2), SetRange(Flag, true), FilterGroup(0)) reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Act_ListFilterInAction('D');
        DirectText := OwnText(false);
        Run_Act_ListFilterInAction('P2');
        Observer.Observe('equals the direct form', Format(OwnText(false) = DirectText, 0, 9));
        ObserveOwn(Observer, false);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={2:Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={2:Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Act_CardFilterInAction_Direct()
    // CLAIM: the action of a page validates Code on Rec itself in the setup of the Pg_Own cell with the same page type, the action itself setting the filter groups first (FilterGroup(2), SetRange(Flag, true), FilterGroup(0)): the slot values below are what the direct form reads (the twin of the procedure forms in this file).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run_Act_CardFilterInAction('D');
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Status: Open;2:Flag: Yes;} grp=0 n=1 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Status: Open;2:Flag: Yes;} grp=0 n=1 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Act_CardFilterInAction_OneProcedure()
    // CLAIM: when the action calls one local page procedure that does the same statements, the setup of the Pg_Own cell with the same page type, the action itself setting the filter groups first (FilterGroup(2), SetRange(Flag, true), FilterGroup(0)) reads in every slot (page rec, copy, trigger rec, caller after, each with its view) as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Act_CardFilterInAction('D');
        DirectText := OwnText(false);
        Run_Act_CardFilterInAction('P1');
        Observer.Observe('equals the direct form', Format(OwnText(false) = DirectText, 0, 9));
        ObserveOwn(Observer, false);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Status: Open;2:Flag: Yes;} grp=0 n=1 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Status: Open;2:Flag: Yes;} grp=0 n=1 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure Pg_Act_CardFilterInAction_TwoProcedures()
    // CLAIM: when the action calls a local page procedure that calls a second one which does the same statements, the setup of the Pg_Own cell with the same page type, the action itself setting the filter groups first (FilterGroup(2), SetRange(Flag, true), FilterGroup(0)) reads in every slot as the direct form of the same setup, run in this test first (equals the direct form: true).
    var
        Observer: Codeunit "Probe Observer";
        DirectText: Text;
    begin
        Run_Act_CardFilterInAction('D');
        DirectText := OwnText(false);
        Run_Act_CardFilterInAction('P2');
        Observer.Observe('equals the direct form', Format(OwnText(false) = DirectText, 0, 9));
        ObserveOwn(Observer, false);
        Observer.Expect('equals the direct form', 'true');
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Status: Open;2:Flag: Yes;} grp=0 n=1 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Status: Open;2:Flag: Yes;} grp=0 n=1 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;
}
