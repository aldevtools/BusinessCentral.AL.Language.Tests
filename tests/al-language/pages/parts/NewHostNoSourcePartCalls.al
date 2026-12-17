// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); SH Trace (codeunit 53001)
// local object: the host table's OnInsert and OnModify and the host pages' parts are under test (table 83623, log
//   codeunit 83624, pages 83303-83308 and 83625-83630, test codeunit 83344; the parts of NewHostNoSourcePart.al).
// Probe: round 2 of corpus PR 2162 (NewHostNoSourcePart.al measures Visible() of the part and Value() of its field),
//   asked by the eighth review of al-runner PR 10508. A part without a link whose page has NO SourceTable, on a new,
//   unsaved host row of a ListPlus, a Card and a Document host, in the content and in the FactBoxes, on the row OpenNew
//   opened and on a row New() started after OpenNew, OpenEdit or OpenView (with a stored host and on an empty table):
//   - Content_*, FactBox_*: the CardPart "LT NNS Info" (one Text field bound to a page variable); the first call is
//     Editable(), First() or Last() of the part, or Visible(), Editable() or AsInteger() of its field;
//   - Empty_*: a ListPart with no control ("LT NNS Empty") alone on its host; the first call is Visible() of the part.
//   Asserted per cell: each call's answer (for AsInteger(), its error's text and code), the log and the host rows right
//   after it, and again after Close. Measured in round 3 (run 48813189968), the same on 27.5, 28.5 and 29.0:
//   - no call inserts the host (`read_log` `[]`, the host rows as before), and Close runs and stores nothing;
//   - Visible() of the part, of its field and of the control-less ListPart answer true; First() true, Last() false;
//     Editable() of the part true in the content after OpenNew or OpenEdit, false after OpenView and in the FactBoxes;
//     Editable() of the field true, but false in the FactBoxes after OpenEdit (with a stored host or on an empty table);
//   - AsInteger() of the empty Text field raises "Invalid Conversion. Source: String, Destination: NavInteger." (code
//     Argument; its cells run it under asserterror), measured in round 4 (run 48822112109, the same on 27.5, 28.5 and
//     29.0): the log stays `[]` and the host rows as before.
// Result: asserted; the values of runs 48813189968 and 48822112109, the same on 27.5, 28.5 and 29.0.
// Skipped: a part without a SourceTable on a host without one; a field-linked part (PartLineBeforeHostKey.al).
// BC versions: 27-29

table 83623 "LT NNC Call Host"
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

page 83303 "LT NNC Empty ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Call Host";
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
            part(Empty; "LT NNS Empty") { ApplicationArea = All; }
        }
    }
}

page 83304 "LT NNC Empty Card"
{
    PageType = Card;
    SourceTable = "LT NNC Call Host";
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
            part(Empty; "LT NNS Empty") { ApplicationArea = All; }
        }
    }
}

page 83305 "LT NNC Empty Document"
{
    PageType = Document;
    SourceTable = "LT NNC Call Host";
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
            part(Empty; "LT NNS Empty") { ApplicationArea = All; }
        }
    }
}

page 83306 "LT NNC Empty FactBox ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Call Host";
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
            part(Empty; "LT NNS Empty") { ApplicationArea = All; }
        }
    }
}

page 83307 "LT NNC Empty FactBox Card"
{
    PageType = Card;
    SourceTable = "LT NNC Call Host";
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
            part(Empty; "LT NNS Empty") { ApplicationArea = All; }
        }
    }
}

page 83308 "LT NNC Empty FactBox Document"
{
    PageType = Document;
    SourceTable = "LT NNC Call Host";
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
            part(Empty; "LT NNS Empty") { ApplicationArea = All; }
        }
    }
}

page 83625 "LT NNC Info ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Call Host";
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
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 83626 "LT NNC Info Card"
{
    PageType = Card;
    SourceTable = "LT NNC Call Host";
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
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 83627 "LT NNC Info Document"
{
    PageType = Document;
    SourceTable = "LT NNC Call Host";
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
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 83628 "LT NNC Info FactBox ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Call Host";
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
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 83629 "LT NNC Info FactBox Card"
{
    PageType = Card;
    SourceTable = "LT NNC Call Host";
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
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 83630 "LT NNC Info FactBox Document"
{
    PageType = Document;
    SourceTable = "LT NNC Call Host";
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
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

codeunit 83344 "LT NNC Call Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Host: Record "LT NNC Call Host";
        Line: Record "LT NNS Line";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    local procedure AddHost()
    var
        Host: Record "LT NNC Call Host";
    begin
        Host."No." := 'H1';
        Host.Name := 'Stored';
        Host.Insert();
        Log.Take();
    end;

    local procedure Rows(): Text
    var
        Host: Record "LT NNC Call Host";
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

    // Opens "LT NNC Info ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenCL(var P: TestPage "LT NNC Info ListPlus"; Route: Text)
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

    // The first call on a part of "LT NNC Info ListPlus".
    local procedure ReadCL(var P: TestPage "LT NNC Info ListPlus"; Call: Text): Text
    begin
        case Call of
            'PartEditable':
                exit(Answer(P.Info.Editable()));
            'PartFirst':
                exit(Answer(P.Info.First()));
            'PartLast':
                exit(Answer(P.Info.Last()));
            'ControlVisible':
                exit(Answer(P.Info.Note.Visible()));
            'ControlEditable':
                exit(Answer(P.Info.Note.Editable()));
            'ControlAsInteger':
                exit(Format(P.Info.Note.AsInteger()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Info Card" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenCC(var P: TestPage "LT NNC Info Card"; Route: Text)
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

    // The first call on a part of "LT NNC Info Card".
    local procedure ReadCC(var P: TestPage "LT NNC Info Card"; Call: Text): Text
    begin
        case Call of
            'PartEditable':
                exit(Answer(P.Info.Editable()));
            'PartFirst':
                exit(Answer(P.Info.First()));
            'PartLast':
                exit(Answer(P.Info.Last()));
            'ControlVisible':
                exit(Answer(P.Info.Note.Visible()));
            'ControlEditable':
                exit(Answer(P.Info.Note.Editable()));
            'ControlAsInteger':
                exit(Format(P.Info.Note.AsInteger()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Info Document" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenCD(var P: TestPage "LT NNC Info Document"; Route: Text)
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

    // The first call on a part of "LT NNC Info Document".
    local procedure ReadCD(var P: TestPage "LT NNC Info Document"; Call: Text): Text
    begin
        case Call of
            'PartEditable':
                exit(Answer(P.Info.Editable()));
            'PartFirst':
                exit(Answer(P.Info.First()));
            'PartLast':
                exit(Answer(P.Info.Last()));
            'ControlVisible':
                exit(Answer(P.Info.Note.Visible()));
            'ControlEditable':
                exit(Answer(P.Info.Note.Editable()));
            'ControlAsInteger':
                exit(Format(P.Info.Note.AsInteger()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Info FactBox ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenFL(var P: TestPage "LT NNC Info FactBox ListPlus"; Route: Text)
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

    // The first call on a part of "LT NNC Info FactBox ListPlus".
    local procedure ReadFL(var P: TestPage "LT NNC Info FactBox ListPlus"; Call: Text): Text
    begin
        case Call of
            'PartEditable':
                exit(Answer(P.Info.Editable()));
            'PartFirst':
                exit(Answer(P.Info.First()));
            'PartLast':
                exit(Answer(P.Info.Last()));
            'ControlVisible':
                exit(Answer(P.Info.Note.Visible()));
            'ControlEditable':
                exit(Answer(P.Info.Note.Editable()));
            'ControlAsInteger':
                exit(Format(P.Info.Note.AsInteger()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Info FactBox Card" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenFC(var P: TestPage "LT NNC Info FactBox Card"; Route: Text)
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

    // The first call on a part of "LT NNC Info FactBox Card".
    local procedure ReadFC(var P: TestPage "LT NNC Info FactBox Card"; Call: Text): Text
    begin
        case Call of
            'PartEditable':
                exit(Answer(P.Info.Editable()));
            'PartFirst':
                exit(Answer(P.Info.First()));
            'PartLast':
                exit(Answer(P.Info.Last()));
            'ControlVisible':
                exit(Answer(P.Info.Note.Visible()));
            'ControlEditable':
                exit(Answer(P.Info.Note.Editable()));
            'ControlAsInteger':
                exit(Format(P.Info.Note.AsInteger()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Info FactBox Document" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenFD(var P: TestPage "LT NNC Info FactBox Document"; Route: Text)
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

    // The first call on a part of "LT NNC Info FactBox Document".
    local procedure ReadFD(var P: TestPage "LT NNC Info FactBox Document"; Call: Text): Text
    begin
        case Call of
            'PartEditable':
                exit(Answer(P.Info.Editable()));
            'PartFirst':
                exit(Answer(P.Info.First()));
            'PartLast':
                exit(Answer(P.Info.Last()));
            'ControlVisible':
                exit(Answer(P.Info.Note.Visible()));
            'ControlEditable':
                exit(Answer(P.Info.Note.Editable()));
            'ControlAsInteger':
                exit(Format(P.Info.Note.AsInteger()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Empty ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenECL(var P: TestPage "LT NNC Empty ListPlus"; Route: Text)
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

    // The first call on a part of "LT NNC Empty ListPlus".
    local procedure ReadECL(var P: TestPage "LT NNC Empty ListPlus"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Empty.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Empty Card" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenECC(var P: TestPage "LT NNC Empty Card"; Route: Text)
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

    // The first call on a part of "LT NNC Empty Card".
    local procedure ReadECC(var P: TestPage "LT NNC Empty Card"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Empty.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Empty Document" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenECD(var P: TestPage "LT NNC Empty Document"; Route: Text)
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

    // The first call on a part of "LT NNC Empty Document".
    local procedure ReadECD(var P: TestPage "LT NNC Empty Document"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Empty.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Empty FactBox ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenEFL(var P: TestPage "LT NNC Empty FactBox ListPlus"; Route: Text)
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

    // The first call on a part of "LT NNC Empty FactBox ListPlus".
    local procedure ReadEFL(var P: TestPage "LT NNC Empty FactBox ListPlus"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Empty.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Empty FactBox Card" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenEFC(var P: TestPage "LT NNC Empty FactBox Card"; Route: Text)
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

    // The first call on a part of "LT NNC Empty FactBox Card".
    local procedure ReadEFC(var P: TestPage "LT NNC Empty FactBox Card"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Empty.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Empty FactBox Document" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenEFD(var P: TestPage "LT NNC Empty FactBox Document"; Route: Text)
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

    // The first call on a part of "LT NNC Empty FactBox Document".
    local procedure ReadEFD(var P: TestPage "LT NNC Empty FactBox Document"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Empty.Visible()));
        end;
        Error('No call %1', Call);
    end;

    [Test]
    procedure Content_ListPlus_OpenNew_PartEditable()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenNew');
        AfterRead('read', ReadCL(P, 'PartEditable'));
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
    procedure Content_ListPlus_OpenNew_PartFirst()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenNew');
        AfterRead('read', ReadCL(P, 'PartFirst'));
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
    procedure Content_ListPlus_OpenNew_PartLast()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenNew');
        AfterRead('read', ReadCL(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenNew_ControlVisible()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenNew');
        AfterRead('read', ReadCL(P, 'ControlVisible'));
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
    procedure Content_ListPlus_OpenNew_ControlEditable()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenNew');
        AfterRead('read', ReadCL(P, 'ControlEditable'));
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
    procedure Content_ListPlus_OpenNew_ControlAsInteger()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenNew');
        asserterror ReadCL(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenNew_New_PartEditable()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenNew_New');
        AfterRead('read', ReadCL(P, 'PartEditable'));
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
    procedure Content_ListPlus_OpenNew_New_PartFirst()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenNew_New');
        AfterRead('read', ReadCL(P, 'PartFirst'));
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
    procedure Content_ListPlus_OpenNew_New_PartLast()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenNew_New');
        AfterRead('read', ReadCL(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenNew_New_ControlVisible()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenNew_New');
        AfterRead('read', ReadCL(P, 'ControlVisible'));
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
    procedure Content_ListPlus_OpenNew_New_ControlEditable()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenNew_New');
        AfterRead('read', ReadCL(P, 'ControlEditable'));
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
    procedure Content_ListPlus_OpenNew_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenNew_New');
        asserterror ReadCL(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenEdit_HostRow_New_PartEditable()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadCL(P, 'PartEditable'));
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
    procedure Content_ListPlus_OpenEdit_HostRow_New_PartFirst()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadCL(P, 'PartFirst'));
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
    procedure Content_ListPlus_OpenEdit_HostRow_New_PartLast()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadCL(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenEdit_HostRow_New_ControlVisible()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadCL(P, 'ControlVisible'));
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
    procedure Content_ListPlus_OpenEdit_HostRow_New_ControlEditable()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadCL(P, 'ControlEditable'));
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
    procedure Content_ListPlus_OpenEdit_HostRow_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenEdit_HostRow_New');
        asserterror ReadCL(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenEdit_Empty_New_PartEditable()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadCL(P, 'PartEditable'));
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
    procedure Content_ListPlus_OpenEdit_Empty_New_PartFirst()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadCL(P, 'PartFirst'));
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
    procedure Content_ListPlus_OpenEdit_Empty_New_PartLast()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadCL(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenEdit_Empty_New_ControlVisible()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadCL(P, 'ControlVisible'));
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
    procedure Content_ListPlus_OpenEdit_Empty_New_ControlEditable()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadCL(P, 'ControlEditable'));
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
    procedure Content_ListPlus_OpenEdit_Empty_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenEdit_Empty_New');
        asserterror ReadCL(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenView_HostRow_New_PartEditable()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadCL(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenView_HostRow_New_PartFirst()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadCL(P, 'PartFirst'));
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
    procedure Content_ListPlus_OpenView_HostRow_New_PartLast()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadCL(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenView_HostRow_New_ControlVisible()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadCL(P, 'ControlVisible'));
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
    procedure Content_ListPlus_OpenView_HostRow_New_ControlEditable()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadCL(P, 'ControlEditable'));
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
    procedure Content_ListPlus_OpenView_HostRow_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenView_HostRow_New');
        asserterror ReadCL(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenView_Empty_New_PartEditable()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadCL(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenView_Empty_New_PartFirst()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadCL(P, 'PartFirst'));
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
    procedure Content_ListPlus_OpenView_Empty_New_PartLast()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadCL(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenView_Empty_New_ControlVisible()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadCL(P, 'ControlVisible'));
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
    procedure Content_ListPlus_OpenView_Empty_New_ControlEditable()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadCL(P, 'ControlEditable'));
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
    procedure Content_ListPlus_OpenView_Empty_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenCL(P, 'OpenView_Empty_New');
        asserterror ReadCL(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenNew_PartEditable()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenNew');
        AfterRead('read', ReadCC(P, 'PartEditable'));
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
    procedure Content_Card_OpenNew_PartFirst()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenNew');
        AfterRead('read', ReadCC(P, 'PartFirst'));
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
    procedure Content_Card_OpenNew_PartLast()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenNew');
        AfterRead('read', ReadCC(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenNew_ControlVisible()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenNew');
        AfterRead('read', ReadCC(P, 'ControlVisible'));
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
    procedure Content_Card_OpenNew_ControlEditable()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenNew');
        AfterRead('read', ReadCC(P, 'ControlEditable'));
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
    procedure Content_Card_OpenNew_ControlAsInteger()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenNew');
        asserterror ReadCC(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenNew_New_PartEditable()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenNew_New');
        AfterRead('read', ReadCC(P, 'PartEditable'));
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
    procedure Content_Card_OpenNew_New_PartFirst()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenNew_New');
        AfterRead('read', ReadCC(P, 'PartFirst'));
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
    procedure Content_Card_OpenNew_New_PartLast()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenNew_New');
        AfterRead('read', ReadCC(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenNew_New_ControlVisible()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenNew_New');
        AfterRead('read', ReadCC(P, 'ControlVisible'));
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
    procedure Content_Card_OpenNew_New_ControlEditable()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenNew_New');
        AfterRead('read', ReadCC(P, 'ControlEditable'));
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
    procedure Content_Card_OpenNew_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenNew_New');
        asserterror ReadCC(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenEdit_HostRow_New_PartEditable()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadCC(P, 'PartEditable'));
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
    procedure Content_Card_OpenEdit_HostRow_New_PartFirst()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadCC(P, 'PartFirst'));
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
    procedure Content_Card_OpenEdit_HostRow_New_PartLast()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadCC(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenEdit_HostRow_New_ControlVisible()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadCC(P, 'ControlVisible'));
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
    procedure Content_Card_OpenEdit_HostRow_New_ControlEditable()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadCC(P, 'ControlEditable'));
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
    procedure Content_Card_OpenEdit_HostRow_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenEdit_HostRow_New');
        asserterror ReadCC(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenEdit_Empty_New_PartEditable()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadCC(P, 'PartEditable'));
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
    procedure Content_Card_OpenEdit_Empty_New_PartFirst()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadCC(P, 'PartFirst'));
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
    procedure Content_Card_OpenEdit_Empty_New_PartLast()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadCC(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenEdit_Empty_New_ControlVisible()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadCC(P, 'ControlVisible'));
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
    procedure Content_Card_OpenEdit_Empty_New_ControlEditable()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadCC(P, 'ControlEditable'));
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
    procedure Content_Card_OpenEdit_Empty_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenEdit_Empty_New');
        asserterror ReadCC(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenView_HostRow_New_PartEditable()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadCC(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenView_HostRow_New_PartFirst()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadCC(P, 'PartFirst'));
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
    procedure Content_Card_OpenView_HostRow_New_PartLast()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadCC(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenView_HostRow_New_ControlVisible()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadCC(P, 'ControlVisible'));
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
    procedure Content_Card_OpenView_HostRow_New_ControlEditable()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadCC(P, 'ControlEditable'));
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
    procedure Content_Card_OpenView_HostRow_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenView_HostRow_New');
        asserterror ReadCC(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenView_Empty_New_PartEditable()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadCC(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenView_Empty_New_PartFirst()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadCC(P, 'PartFirst'));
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
    procedure Content_Card_OpenView_Empty_New_PartLast()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadCC(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenView_Empty_New_ControlVisible()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadCC(P, 'ControlVisible'));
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
    procedure Content_Card_OpenView_Empty_New_ControlEditable()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadCC(P, 'ControlEditable'));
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
    procedure Content_Card_OpenView_Empty_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info Card";
    begin
        Log.Reset();
        Initialize();
        OpenCC(P, 'OpenView_Empty_New');
        asserterror ReadCC(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenNew_PartEditable()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenNew');
        AfterRead('read', ReadCD(P, 'PartEditable'));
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
    procedure Content_Document_OpenNew_PartFirst()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenNew');
        AfterRead('read', ReadCD(P, 'PartFirst'));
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
    procedure Content_Document_OpenNew_PartLast()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenNew');
        AfterRead('read', ReadCD(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenNew_ControlVisible()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenNew');
        AfterRead('read', ReadCD(P, 'ControlVisible'));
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
    procedure Content_Document_OpenNew_ControlEditable()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenNew');
        AfterRead('read', ReadCD(P, 'ControlEditable'));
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
    procedure Content_Document_OpenNew_ControlAsInteger()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenNew');
        asserterror ReadCD(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenNew_New_PartEditable()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenNew_New');
        AfterRead('read', ReadCD(P, 'PartEditable'));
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
    procedure Content_Document_OpenNew_New_PartFirst()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenNew_New');
        AfterRead('read', ReadCD(P, 'PartFirst'));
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
    procedure Content_Document_OpenNew_New_PartLast()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenNew_New');
        AfterRead('read', ReadCD(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenNew_New_ControlVisible()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenNew_New');
        AfterRead('read', ReadCD(P, 'ControlVisible'));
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
    procedure Content_Document_OpenNew_New_ControlEditable()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenNew_New');
        AfterRead('read', ReadCD(P, 'ControlEditable'));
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
    procedure Content_Document_OpenNew_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenNew_New');
        asserterror ReadCD(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenEdit_HostRow_New_PartEditable()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadCD(P, 'PartEditable'));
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
    procedure Content_Document_OpenEdit_HostRow_New_PartFirst()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadCD(P, 'PartFirst'));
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
    procedure Content_Document_OpenEdit_HostRow_New_PartLast()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadCD(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenEdit_HostRow_New_ControlVisible()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadCD(P, 'ControlVisible'));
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
    procedure Content_Document_OpenEdit_HostRow_New_ControlEditable()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadCD(P, 'ControlEditable'));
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
    procedure Content_Document_OpenEdit_HostRow_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenEdit_HostRow_New');
        asserterror ReadCD(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenEdit_Empty_New_PartEditable()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadCD(P, 'PartEditable'));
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
    procedure Content_Document_OpenEdit_Empty_New_PartFirst()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadCD(P, 'PartFirst'));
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
    procedure Content_Document_OpenEdit_Empty_New_PartLast()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadCD(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenEdit_Empty_New_ControlVisible()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadCD(P, 'ControlVisible'));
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
    procedure Content_Document_OpenEdit_Empty_New_ControlEditable()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadCD(P, 'ControlEditable'));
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
    procedure Content_Document_OpenEdit_Empty_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenEdit_Empty_New');
        asserterror ReadCD(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenView_HostRow_New_PartEditable()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadCD(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenView_HostRow_New_PartFirst()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadCD(P, 'PartFirst'));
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
    procedure Content_Document_OpenView_HostRow_New_PartLast()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadCD(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenView_HostRow_New_ControlVisible()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadCD(P, 'ControlVisible'));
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
    procedure Content_Document_OpenView_HostRow_New_ControlEditable()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadCD(P, 'ControlEditable'));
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
    procedure Content_Document_OpenView_HostRow_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenView_HostRow_New');
        asserterror ReadCD(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenView_Empty_New_PartEditable()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadCD(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenView_Empty_New_PartFirst()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadCD(P, 'PartFirst'));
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
    procedure Content_Document_OpenView_Empty_New_PartLast()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadCD(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenView_Empty_New_ControlVisible()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadCD(P, 'ControlVisible'));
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
    procedure Content_Document_OpenView_Empty_New_ControlEditable()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadCD(P, 'ControlEditable'));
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
    procedure Content_Document_OpenView_Empty_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info Document";
    begin
        Log.Reset();
        Initialize();
        OpenCD(P, 'OpenView_Empty_New');
        asserterror ReadCD(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenNew_PartEditable()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenNew');
        AfterRead('read', ReadFL(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenNew_PartFirst()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenNew');
        AfterRead('read', ReadFL(P, 'PartFirst'));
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
    procedure FactBox_ListPlus_OpenNew_PartLast()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenNew');
        AfterRead('read', ReadFL(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenNew_ControlVisible()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenNew');
        AfterRead('read', ReadFL(P, 'ControlVisible'));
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
    procedure FactBox_ListPlus_OpenNew_ControlEditable()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenNew');
        AfterRead('read', ReadFL(P, 'ControlEditable'));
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
    procedure FactBox_ListPlus_OpenNew_ControlAsInteger()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenNew');
        asserterror ReadFL(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenNew_New_PartEditable()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenNew_New');
        AfterRead('read', ReadFL(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenNew_New_PartFirst()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenNew_New');
        AfterRead('read', ReadFL(P, 'PartFirst'));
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
    procedure FactBox_ListPlus_OpenNew_New_PartLast()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenNew_New');
        AfterRead('read', ReadFL(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenNew_New_ControlVisible()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenNew_New');
        AfterRead('read', ReadFL(P, 'ControlVisible'));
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
    procedure FactBox_ListPlus_OpenNew_New_ControlEditable()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenNew_New');
        AfterRead('read', ReadFL(P, 'ControlEditable'));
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
    procedure FactBox_ListPlus_OpenNew_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenNew_New');
        asserterror ReadFL(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenEdit_HostRow_New_PartEditable()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadFL(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenEdit_HostRow_New_PartFirst()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadFL(P, 'PartFirst'));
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
    procedure FactBox_ListPlus_OpenEdit_HostRow_New_PartLast()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadFL(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenEdit_HostRow_New_ControlVisible()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadFL(P, 'ControlVisible'));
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
    procedure FactBox_ListPlus_OpenEdit_HostRow_New_ControlEditable()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadFL(P, 'ControlEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenEdit_HostRow_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenEdit_HostRow_New');
        asserterror ReadFL(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenEdit_Empty_New_PartEditable()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadFL(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenEdit_Empty_New_PartFirst()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadFL(P, 'PartFirst'));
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
    procedure FactBox_ListPlus_OpenEdit_Empty_New_PartLast()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadFL(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenEdit_Empty_New_ControlVisible()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadFL(P, 'ControlVisible'));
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
    procedure FactBox_ListPlus_OpenEdit_Empty_New_ControlEditable()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadFL(P, 'ControlEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenEdit_Empty_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenEdit_Empty_New');
        asserterror ReadFL(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenView_HostRow_New_PartEditable()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadFL(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenView_HostRow_New_PartFirst()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadFL(P, 'PartFirst'));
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
    procedure FactBox_ListPlus_OpenView_HostRow_New_PartLast()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadFL(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenView_HostRow_New_ControlVisible()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadFL(P, 'ControlVisible'));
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
    procedure FactBox_ListPlus_OpenView_HostRow_New_ControlEditable()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadFL(P, 'ControlEditable'));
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
    procedure FactBox_ListPlus_OpenView_HostRow_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenView_HostRow_New');
        asserterror ReadFL(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenView_Empty_New_PartEditable()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadFL(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenView_Empty_New_PartFirst()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadFL(P, 'PartFirst'));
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
    procedure FactBox_ListPlus_OpenView_Empty_New_PartLast()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadFL(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenView_Empty_New_ControlVisible()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadFL(P, 'ControlVisible'));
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
    procedure FactBox_ListPlus_OpenView_Empty_New_ControlEditable()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadFL(P, 'ControlEditable'));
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
    procedure FactBox_ListPlus_OpenView_Empty_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenFL(P, 'OpenView_Empty_New');
        asserterror ReadFL(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenNew_PartEditable()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenNew');
        AfterRead('read', ReadFC(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenNew_PartFirst()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenNew');
        AfterRead('read', ReadFC(P, 'PartFirst'));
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
    procedure FactBox_Card_OpenNew_PartLast()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenNew');
        AfterRead('read', ReadFC(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenNew_ControlVisible()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenNew');
        AfterRead('read', ReadFC(P, 'ControlVisible'));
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
    procedure FactBox_Card_OpenNew_ControlEditable()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenNew');
        AfterRead('read', ReadFC(P, 'ControlEditable'));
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
    procedure FactBox_Card_OpenNew_ControlAsInteger()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenNew');
        asserterror ReadFC(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenNew_New_PartEditable()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenNew_New');
        AfterRead('read', ReadFC(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenNew_New_PartFirst()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenNew_New');
        AfterRead('read', ReadFC(P, 'PartFirst'));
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
    procedure FactBox_Card_OpenNew_New_PartLast()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenNew_New');
        AfterRead('read', ReadFC(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenNew_New_ControlVisible()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenNew_New');
        AfterRead('read', ReadFC(P, 'ControlVisible'));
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
    procedure FactBox_Card_OpenNew_New_ControlEditable()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenNew_New');
        AfterRead('read', ReadFC(P, 'ControlEditable'));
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
    procedure FactBox_Card_OpenNew_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenNew_New');
        asserterror ReadFC(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenEdit_HostRow_New_PartEditable()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadFC(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenEdit_HostRow_New_PartFirst()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadFC(P, 'PartFirst'));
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
    procedure FactBox_Card_OpenEdit_HostRow_New_PartLast()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadFC(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenEdit_HostRow_New_ControlVisible()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadFC(P, 'ControlVisible'));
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
    procedure FactBox_Card_OpenEdit_HostRow_New_ControlEditable()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadFC(P, 'ControlEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenEdit_HostRow_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenEdit_HostRow_New');
        asserterror ReadFC(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenEdit_Empty_New_PartEditable()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadFC(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenEdit_Empty_New_PartFirst()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadFC(P, 'PartFirst'));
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
    procedure FactBox_Card_OpenEdit_Empty_New_PartLast()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadFC(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenEdit_Empty_New_ControlVisible()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadFC(P, 'ControlVisible'));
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
    procedure FactBox_Card_OpenEdit_Empty_New_ControlEditable()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadFC(P, 'ControlEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenEdit_Empty_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenEdit_Empty_New');
        asserterror ReadFC(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenView_HostRow_New_PartEditable()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadFC(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenView_HostRow_New_PartFirst()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadFC(P, 'PartFirst'));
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
    procedure FactBox_Card_OpenView_HostRow_New_PartLast()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadFC(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenView_HostRow_New_ControlVisible()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadFC(P, 'ControlVisible'));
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
    procedure FactBox_Card_OpenView_HostRow_New_ControlEditable()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadFC(P, 'ControlEditable'));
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
    procedure FactBox_Card_OpenView_HostRow_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenView_HostRow_New');
        asserterror ReadFC(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenView_Empty_New_PartEditable()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadFC(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenView_Empty_New_PartFirst()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadFC(P, 'PartFirst'));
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
    procedure FactBox_Card_OpenView_Empty_New_PartLast()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadFC(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenView_Empty_New_ControlVisible()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadFC(P, 'ControlVisible'));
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
    procedure FactBox_Card_OpenView_Empty_New_ControlEditable()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadFC(P, 'ControlEditable'));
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
    procedure FactBox_Card_OpenView_Empty_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenFC(P, 'OpenView_Empty_New');
        asserterror ReadFC(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenNew_PartEditable()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenNew');
        AfterRead('read', ReadFD(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenNew_PartFirst()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenNew');
        AfterRead('read', ReadFD(P, 'PartFirst'));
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
    procedure FactBox_Document_OpenNew_PartLast()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenNew');
        AfterRead('read', ReadFD(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenNew_ControlVisible()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenNew');
        AfterRead('read', ReadFD(P, 'ControlVisible'));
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
    procedure FactBox_Document_OpenNew_ControlEditable()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenNew');
        AfterRead('read', ReadFD(P, 'ControlEditable'));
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
    procedure FactBox_Document_OpenNew_ControlAsInteger()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenNew');
        asserterror ReadFD(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenNew_New_PartEditable()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenNew_New');
        AfterRead('read', ReadFD(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenNew_New_PartFirst()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenNew_New');
        AfterRead('read', ReadFD(P, 'PartFirst'));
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
    procedure FactBox_Document_OpenNew_New_PartLast()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenNew_New');
        AfterRead('read', ReadFD(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenNew_New_ControlVisible()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenNew_New');
        AfterRead('read', ReadFD(P, 'ControlVisible'));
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
    procedure FactBox_Document_OpenNew_New_ControlEditable()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenNew_New');
        AfterRead('read', ReadFD(P, 'ControlEditable'));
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
    procedure FactBox_Document_OpenNew_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenNew_New');
        asserterror ReadFD(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenEdit_HostRow_New_PartEditable()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadFD(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenEdit_HostRow_New_PartFirst()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadFD(P, 'PartFirst'));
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
    procedure FactBox_Document_OpenEdit_HostRow_New_PartLast()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadFD(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenEdit_HostRow_New_ControlVisible()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadFD(P, 'ControlVisible'));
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
    procedure FactBox_Document_OpenEdit_HostRow_New_ControlEditable()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadFD(P, 'ControlEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenEdit_HostRow_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenEdit_HostRow_New');
        asserterror ReadFD(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenEdit_Empty_New_PartEditable()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadFD(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenEdit_Empty_New_PartFirst()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadFD(P, 'PartFirst'));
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
    procedure FactBox_Document_OpenEdit_Empty_New_PartLast()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadFD(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenEdit_Empty_New_ControlVisible()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadFD(P, 'ControlVisible'));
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
    procedure FactBox_Document_OpenEdit_Empty_New_ControlEditable()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadFD(P, 'ControlEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenEdit_Empty_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenEdit_Empty_New');
        asserterror ReadFD(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenView_HostRow_New_PartEditable()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadFD(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenView_HostRow_New_PartFirst()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadFD(P, 'PartFirst'));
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
    procedure FactBox_Document_OpenView_HostRow_New_PartLast()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadFD(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenView_HostRow_New_ControlVisible()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadFD(P, 'ControlVisible'));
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
    procedure FactBox_Document_OpenView_HostRow_New_ControlEditable()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadFD(P, 'ControlEditable'));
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
    procedure FactBox_Document_OpenView_HostRow_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenView_HostRow_New');
        asserterror ReadFD(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenView_Empty_New_PartEditable()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadFD(P, 'PartEditable'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenView_Empty_New_PartFirst()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadFD(P, 'PartFirst'));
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
    procedure FactBox_Document_OpenView_Empty_New_PartLast()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadFD(P, 'PartLast'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenView_Empty_New_ControlVisible()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadFD(P, 'ControlVisible'));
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
    procedure FactBox_Document_OpenView_Empty_New_ControlEditable()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadFD(P, 'ControlEditable'));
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
    procedure FactBox_Document_OpenView_Empty_New_ControlAsInteger()
    var
        P: TestPage "LT NNC Info FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenFD(P, 'OpenView_Empty_New');
        asserterror ReadFD(P, 'ControlAsInteger');
        Observer.ObserveError('read');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read|code', 'Argument');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Empty_Content_ListPlus_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC Empty ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenECL(P, 'OpenNew');
        AfterRead('read', ReadECL(P, 'PartVisible'));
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
    procedure Empty_Content_ListPlus_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC Empty ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenECL(P, 'OpenNew_New');
        AfterRead('read', ReadECL(P, 'PartVisible'));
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
    procedure Empty_Content_ListPlus_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Empty ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenECL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadECL(P, 'PartVisible'));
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
    procedure Empty_Content_ListPlus_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Empty ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenECL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadECL(P, 'PartVisible'));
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
    procedure Empty_Content_ListPlus_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Empty ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenECL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadECL(P, 'PartVisible'));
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
    procedure Empty_Content_ListPlus_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Empty ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenECL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadECL(P, 'PartVisible'));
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
    procedure Empty_Content_Card_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC Empty Card";
    begin
        Log.Reset();
        Initialize();
        OpenECC(P, 'OpenNew');
        AfterRead('read', ReadECC(P, 'PartVisible'));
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
    procedure Empty_Content_Card_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC Empty Card";
    begin
        Log.Reset();
        Initialize();
        OpenECC(P, 'OpenNew_New');
        AfterRead('read', ReadECC(P, 'PartVisible'));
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
    procedure Empty_Content_Card_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Empty Card";
    begin
        Log.Reset();
        Initialize();
        OpenECC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadECC(P, 'PartVisible'));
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
    procedure Empty_Content_Card_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Empty Card";
    begin
        Log.Reset();
        Initialize();
        OpenECC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadECC(P, 'PartVisible'));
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
    procedure Empty_Content_Card_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Empty Card";
    begin
        Log.Reset();
        Initialize();
        OpenECC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadECC(P, 'PartVisible'));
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
    procedure Empty_Content_Card_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Empty Card";
    begin
        Log.Reset();
        Initialize();
        OpenECC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadECC(P, 'PartVisible'));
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
    procedure Empty_Content_Document_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC Empty Document";
    begin
        Log.Reset();
        Initialize();
        OpenECD(P, 'OpenNew');
        AfterRead('read', ReadECD(P, 'PartVisible'));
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
    procedure Empty_Content_Document_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC Empty Document";
    begin
        Log.Reset();
        Initialize();
        OpenECD(P, 'OpenNew_New');
        AfterRead('read', ReadECD(P, 'PartVisible'));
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
    procedure Empty_Content_Document_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Empty Document";
    begin
        Log.Reset();
        Initialize();
        OpenECD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadECD(P, 'PartVisible'));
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
    procedure Empty_Content_Document_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Empty Document";
    begin
        Log.Reset();
        Initialize();
        OpenECD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadECD(P, 'PartVisible'));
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
    procedure Empty_Content_Document_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Empty Document";
    begin
        Log.Reset();
        Initialize();
        OpenECD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadECD(P, 'PartVisible'));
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
    procedure Empty_Content_Document_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Empty Document";
    begin
        Log.Reset();
        Initialize();
        OpenECD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadECD(P, 'PartVisible'));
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
    procedure Empty_FactBox_ListPlus_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC Empty FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenEFL(P, 'OpenNew');
        AfterRead('read', ReadEFL(P, 'PartVisible'));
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
    procedure Empty_FactBox_ListPlus_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC Empty FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenEFL(P, 'OpenNew_New');
        AfterRead('read', ReadEFL(P, 'PartVisible'));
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
    procedure Empty_FactBox_ListPlus_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Empty FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenEFL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadEFL(P, 'PartVisible'));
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
    procedure Empty_FactBox_ListPlus_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Empty FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenEFL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadEFL(P, 'PartVisible'));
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
    procedure Empty_FactBox_ListPlus_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Empty FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenEFL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadEFL(P, 'PartVisible'));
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
    procedure Empty_FactBox_ListPlus_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Empty FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenEFL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadEFL(P, 'PartVisible'));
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
    procedure Empty_FactBox_Card_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC Empty FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenEFC(P, 'OpenNew');
        AfterRead('read', ReadEFC(P, 'PartVisible'));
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
    procedure Empty_FactBox_Card_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC Empty FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenEFC(P, 'OpenNew_New');
        AfterRead('read', ReadEFC(P, 'PartVisible'));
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
    procedure Empty_FactBox_Card_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Empty FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenEFC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadEFC(P, 'PartVisible'));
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
    procedure Empty_FactBox_Card_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Empty FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenEFC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadEFC(P, 'PartVisible'));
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
    procedure Empty_FactBox_Card_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Empty FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenEFC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadEFC(P, 'PartVisible'));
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
    procedure Empty_FactBox_Card_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Empty FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenEFC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadEFC(P, 'PartVisible'));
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
    procedure Empty_FactBox_Document_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC Empty FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenEFD(P, 'OpenNew');
        AfterRead('read', ReadEFD(P, 'PartVisible'));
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
    procedure Empty_FactBox_Document_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC Empty FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenEFD(P, 'OpenNew_New');
        AfterRead('read', ReadEFD(P, 'PartVisible'));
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
    procedure Empty_FactBox_Document_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Empty FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenEFD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadEFD(P, 'PartVisible'));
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
    procedure Empty_FactBox_Document_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Empty FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenEFD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadEFD(P, 'PartVisible'));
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
    procedure Empty_FactBox_Document_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC Empty FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenEFD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadEFD(P, 'PartVisible'));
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
    procedure Empty_FactBox_Document_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC Empty FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenEFD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadEFD(P, 'PartVisible'));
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
}
