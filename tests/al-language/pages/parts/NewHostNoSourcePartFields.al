// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); SH Trace (codeunit 53001)
// local object: the host table's OnInsert and OnModify and the host pages' parts are under test (table 83631, log
//   codeunit 83632, pages 83300-83302 and 83309-83326, test codeunit 83345).
// Probe: round 2 of corpus PR 2162 (NewHostNoSourcePart.al measures a CardPart with one Text field), asked by the
//   eighth review of al-runner PR 10508. A part without a link whose page has NO SourceTable, on a new, unsaved host
//   row of a ListPlus, a Card and a Document host, in the content and in the FactBoxes, on the row OpenNew opened and on
//   a row New() started after OpenNew, OpenEdit or OpenView (with a stored host and on an empty table):
//   - Two_*, Ten_*: a CardPart with two and with ten Text fields bound to page variables; the first call is Visible()
//     of the part or Value() of its first field;
//   - Typed_*: a CardPart with an Integer, a Boolean and a Date field bound to page variables; the first call is
//     Value() of one of them.
//   Asserted per cell: the call's answer, the log and the host rows right after it, and again after Close. Measured in
//   round 3 (run 48813189968), the same on 27.5, 28.5 and 29.0: no call inserts the host and Close runs and stores nothing;
//   Visible() answers true, Value() of an empty Text field `<>`, of the Integer `<0>`, of the Boolean `<No>`, of the Date
//   `<>`.
// Result: asserted; the values of run 48813189968, the same on 27.5, 28.5 and 29.0 (no call raised an error).
// Skipped: a part without a SourceTable on a host without one; a field-linked part (PartLineBeforeHostKey.al).
// BC versions: 27-29

table 83631 "LT NNC Field Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.OnInsert:' + "No." + '/' + Name);
    end;

    trigger OnModify()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.OnModify:' + "No." + '/' + Name);
    end;
}

page 83300 "LT NNC Info Two"
{
    PageType = CardPart;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Note1; Value1) { ApplicationArea = All; }
            field(Note2; Value2) { ApplicationArea = All; }
        }
    }

    var
        Value1: Text[30];
        Value2: Text[30];
}

page 83301 "LT NNC Info Ten"
{
    PageType = CardPart;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Note1; Value1) { ApplicationArea = All; }
            field(Note2; Value2) { ApplicationArea = All; }
            field(Note3; Value3) { ApplicationArea = All; }
            field(Note4; Value4) { ApplicationArea = All; }
            field(Note5; Value5) { ApplicationArea = All; }
            field(Note6; Value6) { ApplicationArea = All; }
            field(Note7; Value7) { ApplicationArea = All; }
            field(Note8; Value8) { ApplicationArea = All; }
            field(Note9; Value9) { ApplicationArea = All; }
            field(Note10; Value10) { ApplicationArea = All; }
        }
    }

    var
        Value1: Text[30];
        Value2: Text[30];
        Value3: Text[30];
        Value4: Text[30];
        Value5: Text[30];
        Value6: Text[30];
        Value7: Text[30];
        Value8: Text[30];
        Value9: Text[30];
        Value10: Text[30];
}

page 83302 "LT NNC Info Typed"
{
    PageType = CardPart;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Qty; QtyValue) { ApplicationArea = All; }
            field(Flag; FlagValue) { ApplicationArea = All; }
            field(Day; DayValue) { ApplicationArea = All; }
        }
    }

    var
        QtyValue: Integer;
        FlagValue: Boolean;
        DayValue: Date;
}

page 83309 "LT NNC Two ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Field Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Info; "LT NNC Info Two") { ApplicationArea = All; }
        }
    }
}

page 83310 "LT NNC Two Card"
{
    PageType = Card;
    SourceTable = "LT NNC Field Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Info; "LT NNC Info Two") { ApplicationArea = All; }
        }
    }
}

page 83311 "LT NNC Two Document"
{
    PageType = Document;
    SourceTable = "LT NNC Field Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Info; "LT NNC Info Two") { ApplicationArea = All; }
        }
    }
}

page 83312 "LT NNC Two FactBox ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Field Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NNC Info Two") { ApplicationArea = All; }
        }
    }
}

page 83313 "LT NNC Two FactBox Card"
{
    PageType = Card;
    SourceTable = "LT NNC Field Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NNC Info Two") { ApplicationArea = All; }
        }
    }
}

page 83314 "LT NNC Two FactBox Document"
{
    PageType = Document;
    SourceTable = "LT NNC Field Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NNC Info Two") { ApplicationArea = All; }
        }
    }
}

page 83315 "LT NNC Ten ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Field Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Info; "LT NNC Info Ten") { ApplicationArea = All; }
        }
    }
}

page 83316 "LT NNC Ten Card"
{
    PageType = Card;
    SourceTable = "LT NNC Field Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Info; "LT NNC Info Ten") { ApplicationArea = All; }
        }
    }
}

page 83317 "LT NNC Ten Document"
{
    PageType = Document;
    SourceTable = "LT NNC Field Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Info; "LT NNC Info Ten") { ApplicationArea = All; }
        }
    }
}

page 83318 "LT NNC Ten FactBox ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Field Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NNC Info Ten") { ApplicationArea = All; }
        }
    }
}

page 83319 "LT NNC Ten FactBox Card"
{
    PageType = Card;
    SourceTable = "LT NNC Field Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NNC Info Ten") { ApplicationArea = All; }
        }
    }
}

page 83320 "LT NNC Ten FactBox Document"
{
    PageType = Document;
    SourceTable = "LT NNC Field Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NNC Info Ten") { ApplicationArea = All; }
        }
    }
}

page 83321 "LT NNC Typed ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Field Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Info; "LT NNC Info Typed") { ApplicationArea = All; }
        }
    }
}

page 83322 "LT NNC Typed Card"
{
    PageType = Card;
    SourceTable = "LT NNC Field Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Info; "LT NNC Info Typed") { ApplicationArea = All; }
        }
    }
}

page 83323 "LT NNC Typed Document"
{
    PageType = Document;
    SourceTable = "LT NNC Field Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Info; "LT NNC Info Typed") { ApplicationArea = All; }
        }
    }
}

page 83324 "LT NNC Typed FactBox ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Field Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NNC Info Typed") { ApplicationArea = All; }
        }
    }
}

page 83325 "LT NNC Typed FactBox Card"
{
    PageType = Card;
    SourceTable = "LT NNC Field Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NNC Info Typed") { ApplicationArea = All; }
        }
    }
}

page 83326 "LT NNC Typed FactBox Document"
{
    PageType = Document;
    SourceTable = "LT NNC Field Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NNC Info Typed") { ApplicationArea = All; }
        }
    }
}

codeunit 83345 "LT NNC Field Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Host: Record "LT NNC Field Host";
        Line: Record "LT NNS Line";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    local procedure AddHost()
    var
        Host: Record "LT NNC Field Host";
    begin
        Host."No." := 'H1';
        Host.Name := 'Stored';
        Host.Insert();
        Log.Take();
    end;

    local procedure Rows(): Text
    var
        Host: Record "LT NNC Field Host";
        Result: Text;
    begin
        Result := Format(Host.Count());
        if Host.FindSet() then
            repeat
                Result += '|' + Host."No." + '/' + Host.Name;
            until Host.Next() = 0;
        exit(Result);
    end;

    local procedure Answer(Value: Boolean): Text
    begin
        if Value then
            exit('true');
        exit('false');
    end;

    // What the call did: its answer, then the log and the host rows right after it.
    local procedure AfterRead(Name: Text; Value: Text)
    begin
        Observer.Observe(Name, Value);
        Observer.Observe(Name + '_log', '[' + Log.Take() + ']');
        Observer.Observe(Name + '_rows', Rows());
    end;

    // What Close did: the log and the host rows after it.
    local procedure AfterClose()
    begin
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
    end;

    // Opens "LT NNC Two ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenTwoCL(var P: TestPage "LT NNC Two ListPlus"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Two ListPlus".
    local procedure ReadTwoCL(var P: TestPage "LT NNC Two ListPlus"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Info.Visible()));
            'Note1Value':
                exit('<' + P.Info.Note1.Value() + '>');
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Two Card" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenTwoCC(var P: TestPage "LT NNC Two Card"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Two Card".
    local procedure ReadTwoCC(var P: TestPage "LT NNC Two Card"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Info.Visible()));
            'Note1Value':
                exit('<' + P.Info.Note1.Value() + '>');
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Two Document" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenTwoCD(var P: TestPage "LT NNC Two Document"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Two Document".
    local procedure ReadTwoCD(var P: TestPage "LT NNC Two Document"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Info.Visible()));
            'Note1Value':
                exit('<' + P.Info.Note1.Value() + '>');
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Two FactBox ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenTwoFL(var P: TestPage "LT NNC Two FactBox ListPlus"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Two FactBox ListPlus".
    local procedure ReadTwoFL(var P: TestPage "LT NNC Two FactBox ListPlus"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Info.Visible()));
            'Note1Value':
                exit('<' + P.Info.Note1.Value() + '>');
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Two FactBox Card" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenTwoFC(var P: TestPage "LT NNC Two FactBox Card"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Two FactBox Card".
    local procedure ReadTwoFC(var P: TestPage "LT NNC Two FactBox Card"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Info.Visible()));
            'Note1Value':
                exit('<' + P.Info.Note1.Value() + '>');
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Two FactBox Document" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenTwoFD(var P: TestPage "LT NNC Two FactBox Document"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Two FactBox Document".
    local procedure ReadTwoFD(var P: TestPage "LT NNC Two FactBox Document"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Info.Visible()));
            'Note1Value':
                exit('<' + P.Info.Note1.Value() + '>');
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Ten ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenTenCL(var P: TestPage "LT NNC Ten ListPlus"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Ten ListPlus".
    local procedure ReadTenCL(var P: TestPage "LT NNC Ten ListPlus"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Info.Visible()));
            'Note1Value':
                exit('<' + P.Info.Note1.Value() + '>');
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Ten Card" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenTenCC(var P: TestPage "LT NNC Ten Card"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Ten Card".
    local procedure ReadTenCC(var P: TestPage "LT NNC Ten Card"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Info.Visible()));
            'Note1Value':
                exit('<' + P.Info.Note1.Value() + '>');
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Ten Document" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenTenCD(var P: TestPage "LT NNC Ten Document"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Ten Document".
    local procedure ReadTenCD(var P: TestPage "LT NNC Ten Document"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Info.Visible()));
            'Note1Value':
                exit('<' + P.Info.Note1.Value() + '>');
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Ten FactBox ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenTenFL(var P: TestPage "LT NNC Ten FactBox ListPlus"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Ten FactBox ListPlus".
    local procedure ReadTenFL(var P: TestPage "LT NNC Ten FactBox ListPlus"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Info.Visible()));
            'Note1Value':
                exit('<' + P.Info.Note1.Value() + '>');
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Ten FactBox Card" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenTenFC(var P: TestPage "LT NNC Ten FactBox Card"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Ten FactBox Card".
    local procedure ReadTenFC(var P: TestPage "LT NNC Ten FactBox Card"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Info.Visible()));
            'Note1Value':
                exit('<' + P.Info.Note1.Value() + '>');
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Ten FactBox Document" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenTenFD(var P: TestPage "LT NNC Ten FactBox Document"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Ten FactBox Document".
    local procedure ReadTenFD(var P: TestPage "LT NNC Ten FactBox Document"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Info.Visible()));
            'Note1Value':
                exit('<' + P.Info.Note1.Value() + '>');
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Typed ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenTypedCL(var P: TestPage "LT NNC Typed ListPlus"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Typed ListPlus".
    local procedure ReadTypedCL(var P: TestPage "LT NNC Typed ListPlus"; Call: Text): Text
    begin
        case Call of
            'QtyValue':
                exit('<' + P.Info.Qty.Value() + '>');
            'FlagValue':
                exit('<' + P.Info.Flag.Value() + '>');
            'DayValue':
                exit('<' + P.Info.Day.Value() + '>');
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Typed Card" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenTypedCC(var P: TestPage "LT NNC Typed Card"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Typed Card".
    local procedure ReadTypedCC(var P: TestPage "LT NNC Typed Card"; Call: Text): Text
    begin
        case Call of
            'QtyValue':
                exit('<' + P.Info.Qty.Value() + '>');
            'FlagValue':
                exit('<' + P.Info.Flag.Value() + '>');
            'DayValue':
                exit('<' + P.Info.Day.Value() + '>');
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Typed Document" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenTypedCD(var P: TestPage "LT NNC Typed Document"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Typed Document".
    local procedure ReadTypedCD(var P: TestPage "LT NNC Typed Document"; Call: Text): Text
    begin
        case Call of
            'QtyValue':
                exit('<' + P.Info.Qty.Value() + '>');
            'FlagValue':
                exit('<' + P.Info.Flag.Value() + '>');
            'DayValue':
                exit('<' + P.Info.Day.Value() + '>');
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Typed FactBox ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenTypedFL(var P: TestPage "LT NNC Typed FactBox ListPlus"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Typed FactBox ListPlus".
    local procedure ReadTypedFL(var P: TestPage "LT NNC Typed FactBox ListPlus"; Call: Text): Text
    begin
        case Call of
            'QtyValue':
                exit('<' + P.Info.Qty.Value() + '>');
            'FlagValue':
                exit('<' + P.Info.Flag.Value() + '>');
            'DayValue':
                exit('<' + P.Info.Day.Value() + '>');
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Typed FactBox Card" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenTypedFC(var P: TestPage "LT NNC Typed FactBox Card"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Typed FactBox Card".
    local procedure ReadTypedFC(var P: TestPage "LT NNC Typed FactBox Card"; Call: Text): Text
    begin
        case Call of
            'QtyValue':
                exit('<' + P.Info.Qty.Value() + '>');
            'FlagValue':
                exit('<' + P.Info.Flag.Value() + '>');
            'DayValue':
                exit('<' + P.Info.Day.Value() + '>');
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Typed FactBox Document" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenTypedFD(var P: TestPage "LT NNC Typed FactBox Document"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Typed FactBox Document".
    local procedure ReadTypedFD(var P: TestPage "LT NNC Typed FactBox Document"; Call: Text): Text
    begin
        case Call of
            'QtyValue':
                exit('<' + P.Info.Qty.Value() + '>');
            'FlagValue':
                exit('<' + P.Info.Flag.Value() + '>');
            'DayValue':
                exit('<' + P.Info.Day.Value() + '>');
        end;
        Error('No call %1', Call);
    end;

    [Test]
    procedure Two_Content_ListPlus_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC Two ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCL(P, 'OpenNew');
        AfterRead('read', ReadTwoCL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_ListPlus_OpenNew_Note1Value()
    var
        P: TestPage "LT NNC Two ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCL(P, 'OpenNew');
        AfterRead('read', ReadTwoCL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_ListPlus_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC Two ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCL(P, 'OpenNew_New');
        AfterRead('read', ReadTwoCL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_ListPlus_OpenNew_New_Note1Value()
    var
        P: TestPage "LT NNC Two ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCL(P, 'OpenNew_New');
        AfterRead('read', ReadTwoCL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_ListPlus_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Two ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTwoCL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_ListPlus_OpenEdit_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Two ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTwoCL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_ListPlus_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Two ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTwoCL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_ListPlus_OpenEdit_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Two ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTwoCL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_ListPlus_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Two ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTwoCL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_ListPlus_OpenView_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Two ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTwoCL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_ListPlus_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Two ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTwoCL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_ListPlus_OpenView_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Two ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTwoCL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Card_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC Two Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCC(P, 'OpenNew');
        AfterRead('read', ReadTwoCC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Card_OpenNew_Note1Value()
    var
        P: TestPage "LT NNC Two Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCC(P, 'OpenNew');
        AfterRead('read', ReadTwoCC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Card_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC Two Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCC(P, 'OpenNew_New');
        AfterRead('read', ReadTwoCC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Card_OpenNew_New_Note1Value()
    var
        P: TestPage "LT NNC Two Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCC(P, 'OpenNew_New');
        AfterRead('read', ReadTwoCC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Card_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Two Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTwoCC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Card_OpenEdit_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Two Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTwoCC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Card_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Two Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTwoCC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Card_OpenEdit_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Two Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTwoCC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Card_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Two Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTwoCC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Card_OpenView_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Two Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTwoCC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Card_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Two Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTwoCC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Card_OpenView_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Two Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTwoCC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Document_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC Two Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCD(P, 'OpenNew');
        AfterRead('read', ReadTwoCD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Document_OpenNew_Note1Value()
    var
        P: TestPage "LT NNC Two Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCD(P, 'OpenNew');
        AfterRead('read', ReadTwoCD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Document_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC Two Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCD(P, 'OpenNew_New');
        AfterRead('read', ReadTwoCD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Document_OpenNew_New_Note1Value()
    var
        P: TestPage "LT NNC Two Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCD(P, 'OpenNew_New');
        AfterRead('read', ReadTwoCD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Document_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Two Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTwoCD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Document_OpenEdit_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Two Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTwoCD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Document_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Two Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTwoCD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Document_OpenEdit_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Two Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTwoCD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Document_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Two Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTwoCD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Document_OpenView_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Two Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTwoCD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Document_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Two Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTwoCD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Content_Document_OpenView_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Two Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoCD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTwoCD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_ListPlus_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC Two FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFL(P, 'OpenNew');
        AfterRead('read', ReadTwoFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_ListPlus_OpenNew_Note1Value()
    var
        P: TestPage "LT NNC Two FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFL(P, 'OpenNew');
        AfterRead('read', ReadTwoFL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_ListPlus_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC Two FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFL(P, 'OpenNew_New');
        AfterRead('read', ReadTwoFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_ListPlus_OpenNew_New_Note1Value()
    var
        P: TestPage "LT NNC Two FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFL(P, 'OpenNew_New');
        AfterRead('read', ReadTwoFL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_ListPlus_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Two FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTwoFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_ListPlus_OpenEdit_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Two FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTwoFL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_ListPlus_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Two FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTwoFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_ListPlus_OpenEdit_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Two FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTwoFL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_ListPlus_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Two FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTwoFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_ListPlus_OpenView_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Two FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTwoFL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_ListPlus_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Two FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTwoFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_ListPlus_OpenView_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Two FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTwoFL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Card_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC Two FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFC(P, 'OpenNew');
        AfterRead('read', ReadTwoFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Card_OpenNew_Note1Value()
    var
        P: TestPage "LT NNC Two FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFC(P, 'OpenNew');
        AfterRead('read', ReadTwoFC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Card_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC Two FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFC(P, 'OpenNew_New');
        AfterRead('read', ReadTwoFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Card_OpenNew_New_Note1Value()
    var
        P: TestPage "LT NNC Two FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFC(P, 'OpenNew_New');
        AfterRead('read', ReadTwoFC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Card_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Two FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTwoFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Card_OpenEdit_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Two FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTwoFC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Card_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Two FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTwoFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Card_OpenEdit_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Two FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTwoFC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Card_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Two FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTwoFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Card_OpenView_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Two FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTwoFC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Card_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Two FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTwoFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Card_OpenView_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Two FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTwoFC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Document_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC Two FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFD(P, 'OpenNew');
        AfterRead('read', ReadTwoFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Document_OpenNew_Note1Value()
    var
        P: TestPage "LT NNC Two FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFD(P, 'OpenNew');
        AfterRead('read', ReadTwoFD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Document_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC Two FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFD(P, 'OpenNew_New');
        AfterRead('read', ReadTwoFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Document_OpenNew_New_Note1Value()
    var
        P: TestPage "LT NNC Two FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFD(P, 'OpenNew_New');
        AfterRead('read', ReadTwoFD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Document_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Two FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTwoFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Document_OpenEdit_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Two FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTwoFD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Document_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Two FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTwoFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Document_OpenEdit_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Two FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTwoFD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Document_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Two FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTwoFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Document_OpenView_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Two FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTwoFD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Document_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Two FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTwoFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Two_FactBox_Document_OpenView_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Two FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTwoFD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTwoFD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_ListPlus_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC Ten ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenCL(P, 'OpenNew');
        AfterRead('read', ReadTenCL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_ListPlus_OpenNew_Note1Value()
    var
        P: TestPage "LT NNC Ten ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenCL(P, 'OpenNew');
        AfterRead('read', ReadTenCL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_ListPlus_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC Ten ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenCL(P, 'OpenNew_New');
        AfterRead('read', ReadTenCL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_ListPlus_OpenNew_New_Note1Value()
    var
        P: TestPage "LT NNC Ten ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenCL(P, 'OpenNew_New');
        AfterRead('read', ReadTenCL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_ListPlus_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Ten ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenCL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTenCL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_ListPlus_OpenEdit_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Ten ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenCL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTenCL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_ListPlus_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Ten ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenCL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTenCL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_ListPlus_OpenEdit_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Ten ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenCL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTenCL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_ListPlus_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Ten ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenCL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTenCL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_ListPlus_OpenView_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Ten ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenCL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTenCL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_ListPlus_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Ten ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenCL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTenCL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_ListPlus_OpenView_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Ten ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenCL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTenCL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Card_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC Ten Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenCC(P, 'OpenNew');
        AfterRead('read', ReadTenCC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Card_OpenNew_Note1Value()
    var
        P: TestPage "LT NNC Ten Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenCC(P, 'OpenNew');
        AfterRead('read', ReadTenCC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Card_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC Ten Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenCC(P, 'OpenNew_New');
        AfterRead('read', ReadTenCC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Card_OpenNew_New_Note1Value()
    var
        P: TestPage "LT NNC Ten Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenCC(P, 'OpenNew_New');
        AfterRead('read', ReadTenCC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Card_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Ten Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenCC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTenCC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Card_OpenEdit_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Ten Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenCC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTenCC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Card_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Ten Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenCC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTenCC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Card_OpenEdit_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Ten Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenCC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTenCC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Card_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Ten Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenCC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTenCC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Card_OpenView_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Ten Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenCC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTenCC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Card_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Ten Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenCC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTenCC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Card_OpenView_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Ten Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenCC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTenCC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Document_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC Ten Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenCD(P, 'OpenNew');
        AfterRead('read', ReadTenCD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Document_OpenNew_Note1Value()
    var
        P: TestPage "LT NNC Ten Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenCD(P, 'OpenNew');
        AfterRead('read', ReadTenCD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Document_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC Ten Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenCD(P, 'OpenNew_New');
        AfterRead('read', ReadTenCD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Document_OpenNew_New_Note1Value()
    var
        P: TestPage "LT NNC Ten Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenCD(P, 'OpenNew_New');
        AfterRead('read', ReadTenCD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Document_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Ten Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenCD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTenCD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Document_OpenEdit_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Ten Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenCD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTenCD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Document_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Ten Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenCD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTenCD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Document_OpenEdit_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Ten Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenCD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTenCD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Document_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Ten Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenCD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTenCD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Document_OpenView_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Ten Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenCD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTenCD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Document_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Ten Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenCD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTenCD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_Content_Document_OpenView_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Ten Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenCD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTenCD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_ListPlus_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC Ten FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenFL(P, 'OpenNew');
        AfterRead('read', ReadTenFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_ListPlus_OpenNew_Note1Value()
    var
        P: TestPage "LT NNC Ten FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenFL(P, 'OpenNew');
        AfterRead('read', ReadTenFL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_ListPlus_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC Ten FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenFL(P, 'OpenNew_New');
        AfterRead('read', ReadTenFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_ListPlus_OpenNew_New_Note1Value()
    var
        P: TestPage "LT NNC Ten FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenFL(P, 'OpenNew_New');
        AfterRead('read', ReadTenFL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_ListPlus_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Ten FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenFL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTenFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_ListPlus_OpenEdit_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Ten FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenFL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTenFL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_ListPlus_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Ten FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenFL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTenFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_ListPlus_OpenEdit_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Ten FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenFL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTenFL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_ListPlus_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Ten FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenFL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTenFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_ListPlus_OpenView_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Ten FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenFL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTenFL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_ListPlus_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Ten FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenFL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTenFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_ListPlus_OpenView_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Ten FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTenFL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTenFL(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Card_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC Ten FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenFC(P, 'OpenNew');
        AfterRead('read', ReadTenFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Card_OpenNew_Note1Value()
    var
        P: TestPage "LT NNC Ten FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenFC(P, 'OpenNew');
        AfterRead('read', ReadTenFC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Card_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC Ten FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenFC(P, 'OpenNew_New');
        AfterRead('read', ReadTenFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Card_OpenNew_New_Note1Value()
    var
        P: TestPage "LT NNC Ten FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenFC(P, 'OpenNew_New');
        AfterRead('read', ReadTenFC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Card_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Ten FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenFC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTenFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Card_OpenEdit_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Ten FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenFC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTenFC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Card_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Ten FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenFC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTenFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Card_OpenEdit_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Ten FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenFC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTenFC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Card_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Ten FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenFC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTenFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Card_OpenView_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Ten FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenFC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTenFC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Card_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Ten FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenFC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTenFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Card_OpenView_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Ten FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTenFC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTenFC(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Document_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC Ten FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenFD(P, 'OpenNew');
        AfterRead('read', ReadTenFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Document_OpenNew_Note1Value()
    var
        P: TestPage "LT NNC Ten FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenFD(P, 'OpenNew');
        AfterRead('read', ReadTenFD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Document_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC Ten FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenFD(P, 'OpenNew_New');
        AfterRead('read', ReadTenFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Document_OpenNew_New_Note1Value()
    var
        P: TestPage "LT NNC Ten FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenFD(P, 'OpenNew_New');
        AfterRead('read', ReadTenFD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Document_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Ten FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenFD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTenFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Document_OpenEdit_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Ten FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenFD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTenFD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Document_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Ten FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenFD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTenFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Document_OpenEdit_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Ten FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenFD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTenFD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Document_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Ten FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenFD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTenFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Document_OpenView_HostRow_New_Note1Value()
    var
        P: TestPage "LT NNC Ten FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenFD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTenFD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Document_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Ten FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenFD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTenFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ten_FactBox_Document_OpenView_Empty_New_Note1Value()
    var
        P: TestPage "LT NNC Ten FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTenFD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTenFD(P, 'Note1Value'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_ListPlus_OpenNew_QtyValue()
    var
        P: TestPage "LT NNC Typed ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCL(P, 'OpenNew');
        AfterRead('read', ReadTypedCL(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_ListPlus_OpenNew_FlagValue()
    var
        P: TestPage "LT NNC Typed ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCL(P, 'OpenNew');
        AfterRead('read', ReadTypedCL(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_ListPlus_OpenNew_DayValue()
    var
        P: TestPage "LT NNC Typed ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCL(P, 'OpenNew');
        AfterRead('read', ReadTypedCL(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_ListPlus_OpenNew_New_QtyValue()
    var
        P: TestPage "LT NNC Typed ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCL(P, 'OpenNew_New');
        AfterRead('read', ReadTypedCL(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_ListPlus_OpenNew_New_FlagValue()
    var
        P: TestPage "LT NNC Typed ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCL(P, 'OpenNew_New');
        AfterRead('read', ReadTypedCL(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_ListPlus_OpenNew_New_DayValue()
    var
        P: TestPage "LT NNC Typed ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCL(P, 'OpenNew_New');
        AfterRead('read', ReadTypedCL(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_ListPlus_OpenEdit_HostRow_New_QtyValue()
    var
        P: TestPage "LT NNC Typed ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTypedCL(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_ListPlus_OpenEdit_HostRow_New_FlagValue()
    var
        P: TestPage "LT NNC Typed ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTypedCL(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_ListPlus_OpenEdit_HostRow_New_DayValue()
    var
        P: TestPage "LT NNC Typed ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTypedCL(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_ListPlus_OpenEdit_Empty_New_QtyValue()
    var
        P: TestPage "LT NNC Typed ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTypedCL(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_ListPlus_OpenEdit_Empty_New_FlagValue()
    var
        P: TestPage "LT NNC Typed ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTypedCL(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_ListPlus_OpenEdit_Empty_New_DayValue()
    var
        P: TestPage "LT NNC Typed ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTypedCL(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_ListPlus_OpenView_HostRow_New_QtyValue()
    var
        P: TestPage "LT NNC Typed ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTypedCL(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_ListPlus_OpenView_HostRow_New_FlagValue()
    var
        P: TestPage "LT NNC Typed ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTypedCL(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_ListPlus_OpenView_HostRow_New_DayValue()
    var
        P: TestPage "LT NNC Typed ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTypedCL(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_ListPlus_OpenView_Empty_New_QtyValue()
    var
        P: TestPage "LT NNC Typed ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTypedCL(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_ListPlus_OpenView_Empty_New_FlagValue()
    var
        P: TestPage "LT NNC Typed ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTypedCL(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_ListPlus_OpenView_Empty_New_DayValue()
    var
        P: TestPage "LT NNC Typed ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTypedCL(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Card_OpenNew_QtyValue()
    var
        P: TestPage "LT NNC Typed Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCC(P, 'OpenNew');
        AfterRead('read', ReadTypedCC(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Card_OpenNew_FlagValue()
    var
        P: TestPage "LT NNC Typed Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCC(P, 'OpenNew');
        AfterRead('read', ReadTypedCC(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Card_OpenNew_DayValue()
    var
        P: TestPage "LT NNC Typed Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCC(P, 'OpenNew');
        AfterRead('read', ReadTypedCC(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Card_OpenNew_New_QtyValue()
    var
        P: TestPage "LT NNC Typed Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCC(P, 'OpenNew_New');
        AfterRead('read', ReadTypedCC(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Card_OpenNew_New_FlagValue()
    var
        P: TestPage "LT NNC Typed Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCC(P, 'OpenNew_New');
        AfterRead('read', ReadTypedCC(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Card_OpenNew_New_DayValue()
    var
        P: TestPage "LT NNC Typed Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCC(P, 'OpenNew_New');
        AfterRead('read', ReadTypedCC(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Card_OpenEdit_HostRow_New_QtyValue()
    var
        P: TestPage "LT NNC Typed Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTypedCC(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Card_OpenEdit_HostRow_New_FlagValue()
    var
        P: TestPage "LT NNC Typed Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTypedCC(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Card_OpenEdit_HostRow_New_DayValue()
    var
        P: TestPage "LT NNC Typed Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTypedCC(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Card_OpenEdit_Empty_New_QtyValue()
    var
        P: TestPage "LT NNC Typed Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTypedCC(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Card_OpenEdit_Empty_New_FlagValue()
    var
        P: TestPage "LT NNC Typed Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTypedCC(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Card_OpenEdit_Empty_New_DayValue()
    var
        P: TestPage "LT NNC Typed Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTypedCC(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Card_OpenView_HostRow_New_QtyValue()
    var
        P: TestPage "LT NNC Typed Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTypedCC(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Card_OpenView_HostRow_New_FlagValue()
    var
        P: TestPage "LT NNC Typed Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTypedCC(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Card_OpenView_HostRow_New_DayValue()
    var
        P: TestPage "LT NNC Typed Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTypedCC(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Card_OpenView_Empty_New_QtyValue()
    var
        P: TestPage "LT NNC Typed Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTypedCC(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Card_OpenView_Empty_New_FlagValue()
    var
        P: TestPage "LT NNC Typed Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTypedCC(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Card_OpenView_Empty_New_DayValue()
    var
        P: TestPage "LT NNC Typed Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTypedCC(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Document_OpenNew_QtyValue()
    var
        P: TestPage "LT NNC Typed Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCD(P, 'OpenNew');
        AfterRead('read', ReadTypedCD(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Document_OpenNew_FlagValue()
    var
        P: TestPage "LT NNC Typed Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCD(P, 'OpenNew');
        AfterRead('read', ReadTypedCD(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Document_OpenNew_DayValue()
    var
        P: TestPage "LT NNC Typed Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCD(P, 'OpenNew');
        AfterRead('read', ReadTypedCD(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Document_OpenNew_New_QtyValue()
    var
        P: TestPage "LT NNC Typed Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCD(P, 'OpenNew_New');
        AfterRead('read', ReadTypedCD(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Document_OpenNew_New_FlagValue()
    var
        P: TestPage "LT NNC Typed Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCD(P, 'OpenNew_New');
        AfterRead('read', ReadTypedCD(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Document_OpenNew_New_DayValue()
    var
        P: TestPage "LT NNC Typed Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCD(P, 'OpenNew_New');
        AfterRead('read', ReadTypedCD(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Document_OpenEdit_HostRow_New_QtyValue()
    var
        P: TestPage "LT NNC Typed Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTypedCD(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Document_OpenEdit_HostRow_New_FlagValue()
    var
        P: TestPage "LT NNC Typed Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTypedCD(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Document_OpenEdit_HostRow_New_DayValue()
    var
        P: TestPage "LT NNC Typed Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTypedCD(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Document_OpenEdit_Empty_New_QtyValue()
    var
        P: TestPage "LT NNC Typed Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTypedCD(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Document_OpenEdit_Empty_New_FlagValue()
    var
        P: TestPage "LT NNC Typed Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTypedCD(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Document_OpenEdit_Empty_New_DayValue()
    var
        P: TestPage "LT NNC Typed Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTypedCD(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Document_OpenView_HostRow_New_QtyValue()
    var
        P: TestPage "LT NNC Typed Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTypedCD(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Document_OpenView_HostRow_New_FlagValue()
    var
        P: TestPage "LT NNC Typed Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTypedCD(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Document_OpenView_HostRow_New_DayValue()
    var
        P: TestPage "LT NNC Typed Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTypedCD(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Document_OpenView_Empty_New_QtyValue()
    var
        P: TestPage "LT NNC Typed Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTypedCD(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Document_OpenView_Empty_New_FlagValue()
    var
        P: TestPage "LT NNC Typed Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTypedCD(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Content_Document_OpenView_Empty_New_DayValue()
    var
        P: TestPage "LT NNC Typed Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedCD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTypedCD(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_ListPlus_OpenNew_QtyValue()
    var
        P: TestPage "LT NNC Typed FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFL(P, 'OpenNew');
        AfterRead('read', ReadTypedFL(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_ListPlus_OpenNew_FlagValue()
    var
        P: TestPage "LT NNC Typed FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFL(P, 'OpenNew');
        AfterRead('read', ReadTypedFL(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_ListPlus_OpenNew_DayValue()
    var
        P: TestPage "LT NNC Typed FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFL(P, 'OpenNew');
        AfterRead('read', ReadTypedFL(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_ListPlus_OpenNew_New_QtyValue()
    var
        P: TestPage "LT NNC Typed FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFL(P, 'OpenNew_New');
        AfterRead('read', ReadTypedFL(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_ListPlus_OpenNew_New_FlagValue()
    var
        P: TestPage "LT NNC Typed FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFL(P, 'OpenNew_New');
        AfterRead('read', ReadTypedFL(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_ListPlus_OpenNew_New_DayValue()
    var
        P: TestPage "LT NNC Typed FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFL(P, 'OpenNew_New');
        AfterRead('read', ReadTypedFL(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_ListPlus_OpenEdit_HostRow_New_QtyValue()
    var
        P: TestPage "LT NNC Typed FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTypedFL(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_ListPlus_OpenEdit_HostRow_New_FlagValue()
    var
        P: TestPage "LT NNC Typed FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTypedFL(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_ListPlus_OpenEdit_HostRow_New_DayValue()
    var
        P: TestPage "LT NNC Typed FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTypedFL(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_ListPlus_OpenEdit_Empty_New_QtyValue()
    var
        P: TestPage "LT NNC Typed FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTypedFL(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_ListPlus_OpenEdit_Empty_New_FlagValue()
    var
        P: TestPage "LT NNC Typed FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTypedFL(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_ListPlus_OpenEdit_Empty_New_DayValue()
    var
        P: TestPage "LT NNC Typed FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTypedFL(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_ListPlus_OpenView_HostRow_New_QtyValue()
    var
        P: TestPage "LT NNC Typed FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTypedFL(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_ListPlus_OpenView_HostRow_New_FlagValue()
    var
        P: TestPage "LT NNC Typed FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTypedFL(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_ListPlus_OpenView_HostRow_New_DayValue()
    var
        P: TestPage "LT NNC Typed FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTypedFL(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_ListPlus_OpenView_Empty_New_QtyValue()
    var
        P: TestPage "LT NNC Typed FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTypedFL(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_ListPlus_OpenView_Empty_New_FlagValue()
    var
        P: TestPage "LT NNC Typed FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTypedFL(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_ListPlus_OpenView_Empty_New_DayValue()
    var
        P: TestPage "LT NNC Typed FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTypedFL(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Card_OpenNew_QtyValue()
    var
        P: TestPage "LT NNC Typed FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFC(P, 'OpenNew');
        AfterRead('read', ReadTypedFC(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Card_OpenNew_FlagValue()
    var
        P: TestPage "LT NNC Typed FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFC(P, 'OpenNew');
        AfterRead('read', ReadTypedFC(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Card_OpenNew_DayValue()
    var
        P: TestPage "LT NNC Typed FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFC(P, 'OpenNew');
        AfterRead('read', ReadTypedFC(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Card_OpenNew_New_QtyValue()
    var
        P: TestPage "LT NNC Typed FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFC(P, 'OpenNew_New');
        AfterRead('read', ReadTypedFC(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Card_OpenNew_New_FlagValue()
    var
        P: TestPage "LT NNC Typed FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFC(P, 'OpenNew_New');
        AfterRead('read', ReadTypedFC(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Card_OpenNew_New_DayValue()
    var
        P: TestPage "LT NNC Typed FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFC(P, 'OpenNew_New');
        AfterRead('read', ReadTypedFC(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Card_OpenEdit_HostRow_New_QtyValue()
    var
        P: TestPage "LT NNC Typed FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTypedFC(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Card_OpenEdit_HostRow_New_FlagValue()
    var
        P: TestPage "LT NNC Typed FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTypedFC(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Card_OpenEdit_HostRow_New_DayValue()
    var
        P: TestPage "LT NNC Typed FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTypedFC(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Card_OpenEdit_Empty_New_QtyValue()
    var
        P: TestPage "LT NNC Typed FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTypedFC(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Card_OpenEdit_Empty_New_FlagValue()
    var
        P: TestPage "LT NNC Typed FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTypedFC(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Card_OpenEdit_Empty_New_DayValue()
    var
        P: TestPage "LT NNC Typed FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTypedFC(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Card_OpenView_HostRow_New_QtyValue()
    var
        P: TestPage "LT NNC Typed FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTypedFC(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Card_OpenView_HostRow_New_FlagValue()
    var
        P: TestPage "LT NNC Typed FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTypedFC(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Card_OpenView_HostRow_New_DayValue()
    var
        P: TestPage "LT NNC Typed FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTypedFC(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Card_OpenView_Empty_New_QtyValue()
    var
        P: TestPage "LT NNC Typed FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTypedFC(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Card_OpenView_Empty_New_FlagValue()
    var
        P: TestPage "LT NNC Typed FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTypedFC(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Card_OpenView_Empty_New_DayValue()
    var
        P: TestPage "LT NNC Typed FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTypedFC(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Document_OpenNew_QtyValue()
    var
        P: TestPage "LT NNC Typed FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFD(P, 'OpenNew');
        AfterRead('read', ReadTypedFD(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Document_OpenNew_FlagValue()
    var
        P: TestPage "LT NNC Typed FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFD(P, 'OpenNew');
        AfterRead('read', ReadTypedFD(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Document_OpenNew_DayValue()
    var
        P: TestPage "LT NNC Typed FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFD(P, 'OpenNew');
        AfterRead('read', ReadTypedFD(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Document_OpenNew_New_QtyValue()
    var
        P: TestPage "LT NNC Typed FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFD(P, 'OpenNew_New');
        AfterRead('read', ReadTypedFD(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Document_OpenNew_New_FlagValue()
    var
        P: TestPage "LT NNC Typed FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFD(P, 'OpenNew_New');
        AfterRead('read', ReadTypedFD(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Document_OpenNew_New_DayValue()
    var
        P: TestPage "LT NNC Typed FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFD(P, 'OpenNew_New');
        AfterRead('read', ReadTypedFD(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Document_OpenEdit_HostRow_New_QtyValue()
    var
        P: TestPage "LT NNC Typed FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTypedFD(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Document_OpenEdit_HostRow_New_FlagValue()
    var
        P: TestPage "LT NNC Typed FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTypedFD(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Document_OpenEdit_HostRow_New_DayValue()
    var
        P: TestPage "LT NNC Typed FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadTypedFD(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Document_OpenEdit_Empty_New_QtyValue()
    var
        P: TestPage "LT NNC Typed FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTypedFD(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Document_OpenEdit_Empty_New_FlagValue()
    var
        P: TestPage "LT NNC Typed FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTypedFD(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Document_OpenEdit_Empty_New_DayValue()
    var
        P: TestPage "LT NNC Typed FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadTypedFD(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Document_OpenView_HostRow_New_QtyValue()
    var
        P: TestPage "LT NNC Typed FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTypedFD(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Document_OpenView_HostRow_New_FlagValue()
    var
        P: TestPage "LT NNC Typed FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTypedFD(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Document_OpenView_HostRow_New_DayValue()
    var
        P: TestPage "LT NNC Typed FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadTypedFD(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Document_OpenView_Empty_New_QtyValue()
    var
        P: TestPage "LT NNC Typed FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTypedFD(P, 'QtyValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Document_OpenView_Empty_New_FlagValue()
    var
        P: TestPage "LT NNC Typed FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTypedFD(P, 'FlagValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<No>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_FactBox_Document_OpenView_Empty_New_DayValue()
    var
        P: TestPage "LT NNC Typed FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenTypedFD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadTypedFD(P, 'DayValue'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;
}
