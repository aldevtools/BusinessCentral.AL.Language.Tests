// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160), SH Trace (codeunit 53001); own table and pages
// BC versions: 27.5+
//
// Fact: a ListPart after the test changes or clears its TestPage filter.
// Result: the change is read with OnFindRecord('-') when declared and no OnNextRecord(-1), and First() is on the first row of
// the new view. After the filter is cleared, a read with no move shows the first row (the Find part).
// Being measured (cells that end in Finish()): that read after a changed filter, and on the other parts and hosts.
// Not measured: a part linked by SubPageLink, OpenView, a ListPlus or other host, a key other than the primary key or
// descending, a filter that leaves no row, a host with its own source table,
// a page extension or event subscriber.
//
// local object: the parts differ in their triggers, view and source table

table 67505 "PCF Row"
{
    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "Component No."; Code[20]) { }
        field(3; Selected; Boolean) { }
        field(4; "Show Line"; Boolean) { }
    }
    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

page 67505 "PCF Find Part"
{
    PageType = ListPart;
    SourceTable = "PCF Row";
    SourceTableTemporary = true;
    SourceTableView = where("Show Line" = const(true));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Component No."; Rec."Component No.") { ApplicationArea = All; Editable = false; }
                field(Selected; Rec.Selected) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnOpenPage()
    begin
        AddRow(1, 'BIKE');
        AddRow(2, 'WHEEL');
        AddRow(3, 'WASHER');
        if Rec.FindFirst() then;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Rec."Component No.");
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Rec."Component No.");
        exit(Moved);
    end;

    local procedure AddRow(LineNo: Integer; ComponentNo: Code[20])
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec."Show Line" := true;
        Rec.Insert();
    end;
}

page 67506 "PCF NoView Part"
{
    PageType = ListPart;
    SourceTable = "PCF Row";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Component No."; Rec."Component No.") { ApplicationArea = All; Editable = false; }
                field(Selected; Rec.Selected) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnOpenPage()
    begin
        AddRow(1, 'BIKE');
        AddRow(2, 'WHEEL');
        AddRow(3, 'WASHER');
        if Rec.FindFirst() then;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Rec."Component No.");
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Rec."Component No.");
        exit(Moved);
    end;

    local procedure AddRow(LineNo: Integer; ComponentNo: Code[20])
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec."Show Line" := true;
        Rec.Insert();
    end;
}

page 67507 "PCF FindView Part"
{
    PageType = ListPart;
    SourceTable = "PCF Row";
    SourceTableTemporary = true;
    SourceTableView = where("Show Line" = const(true));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Component No."; Rec."Component No.") { ApplicationArea = All; Editable = false; }
                field(Selected; Rec.Selected) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnOpenPage()
    begin
        AddRow(1, 'BIKE');
        AddRow(2, 'WHEEL');
        AddRow(3, 'WASHER');
        if Rec.FindFirst() then;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Rec."Component No.");
        exit(Found);
    end;

    local procedure AddRow(LineNo: Integer; ComponentNo: Code[20])
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec."Show Line" := true;
        Rec.Insert();
    end;
}

page 67508 "PCF NextView Part"
{
    PageType = ListPart;
    SourceTable = "PCF Row";
    SourceTableTemporary = true;
    SourceTableView = where("Show Line" = const(true));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Component No."; Rec."Component No.") { ApplicationArea = All; Editable = false; }
                field(Selected; Rec.Selected) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnOpenPage()
    begin
        AddRow(1, 'BIKE');
        AddRow(2, 'WHEEL');
        AddRow(3, 'WASHER');
        if Rec.FindFirst() then;
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Rec."Component No.");
        exit(Moved);
    end;

    local procedure AddRow(LineNo: Integer; ComponentNo: Code[20])
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec."Show Line" := true;
        Rec.Insert();
    end;
}

page 67509 "PCF FindOnly Part"
{
    PageType = ListPart;
    SourceTable = "PCF Row";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Component No."; Rec."Component No.") { ApplicationArea = All; Editable = false; }
                field(Selected; Rec.Selected) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnOpenPage()
    begin
        AddRow(1, 'BIKE');
        AddRow(2, 'WHEEL');
        AddRow(3, 'WASHER');
        if Rec.FindFirst() then;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Rec."Component No.");
        exit(Found);
    end;

    local procedure AddRow(LineNo: Integer; ComponentNo: Code[20])
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec."Show Line" := true;
        Rec.Insert();
    end;
}

page 67510 "PCF NextOnly Part"
{
    PageType = ListPart;
    SourceTable = "PCF Row";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Component No."; Rec."Component No.") { ApplicationArea = All; Editable = false; }
                field(Selected; Rec.Selected) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnOpenPage()
    begin
        AddRow(1, 'BIKE');
        AddRow(2, 'WHEEL');
        AddRow(3, 'WASHER');
        if Rec.FindFirst() then;
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Rec."Component No.");
        exit(Moved);
    end;

    local procedure AddRow(LineNo: Integer; ComponentNo: Code[20])
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec."Show Line" := true;
        Rec.Insert();
    end;
}

page 67511 "PCF ViewOnly Part"
{
    PageType = ListPart;
    SourceTable = "PCF Row";
    SourceTableTemporary = true;
    SourceTableView = where("Show Line" = const(true));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Component No."; Rec."Component No.") { ApplicationArea = All; Editable = false; }
                field(Selected; Rec.Selected) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        AddRow(1, 'BIKE');
        AddRow(2, 'WHEEL');
        AddRow(3, 'WASHER');
        if Rec.FindFirst() then;
    end;

    local procedure AddRow(LineNo: Integer; ComponentNo: Code[20])
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec."Show Line" := true;
        Rec.Insert();
    end;
}

page 67512 "PCF Rows Part"
{
    PageType = ListPart;
    SourceTable = "PCF Row";
    SourceTableTemporary = true;
    SourceTableView = where("Show Line" = const(true));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Component No."; Rec."Component No.") { ApplicationArea = All; Editable = false; }
                field(Selected; Rec.Selected) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnOpenPage()
    begin
        AddRow(1, 'BIKE');
        AddRow(2, 'WHEEL');
        AddRow(3, 'WASHER');
        if Rec.FindFirst() then;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Rec."Component No.");
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Rec."Component No.");
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('G:' + Rec."Component No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."Component No.");
    end;

    local procedure AddRow(LineNo: Integer; ComponentNo: Code[20])
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec."Show Line" := true;
        Rec.Insert();
    end;
}

page 67513 "PCF NoViewRows Part"
{
    PageType = ListPart;
    SourceTable = "PCF Row";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Component No."; Rec."Component No.") { ApplicationArea = All; Editable = false; }
                field(Selected; Rec.Selected) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnOpenPage()
    begin
        AddRow(1, 'BIKE');
        AddRow(2, 'WHEEL');
        AddRow(3, 'WASHER');
        if Rec.FindFirst() then;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Rec."Component No.");
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Rec."Component No.");
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('G:' + Rec."Component No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."Component No.");
    end;

    local procedure AddRow(LineNo: Integer; ComponentNo: Code[20])
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec."Show Line" := true;
        Rec.Insert();
    end;
}

page 67514 "PCF Stored Part"
{
    PageType = ListPart;
    SourceTable = "PCF Row";
    SourceTableView = where("Show Line" = const(true));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Component No."; Rec."Component No.") { ApplicationArea = All; Editable = false; }
                field(Selected; Rec.Selected) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Rec."Component No.");
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Rec."Component No.");
        exit(Moved);
    end;
}

page 67515 "PCF Find Host"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            part(Lines; "PCF Find Part") { ApplicationArea = All; }
        }
    }
}

page 67516 "PCF NoView Host"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            part(Lines; "PCF NoView Part") { ApplicationArea = All; }
        }
    }
}

page 67517 "PCF FindView Host"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            part(Lines; "PCF FindView Part") { ApplicationArea = All; }
        }
    }
}

page 67518 "PCF NextView Host"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            part(Lines; "PCF NextView Part") { ApplicationArea = All; }
        }
    }
}

page 67519 "PCF FindOnly Host"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            part(Lines; "PCF FindOnly Part") { ApplicationArea = All; }
        }
    }
}

page 67520 "PCF NextOnly Host"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            part(Lines; "PCF NextOnly Part") { ApplicationArea = All; }
        }
    }
}

page 67521 "PCF ViewOnly Host"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            part(Lines; "PCF ViewOnly Part") { ApplicationArea = All; }
        }
    }
}

page 67522 "PCF Rows Host"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            part(Lines; "PCF Rows Part") { ApplicationArea = All; }
        }
    }
}

page 67523 "PCF NoViewRows Host"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            part(Lines; "PCF NoViewRows Part") { ApplicationArea = All; }
        }
    }
}

page 67524 "PCF Stored Host"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            part(Lines; "PCF Stored Part") { ApplicationArea = All; }
        }
    }
}

page 67525 "PCF Document Host"
{
    PageType = Document;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            part(Lines; "PCF Find Part") { ApplicationArea = All; }
        }
    }
}

codeunit 67506 "PCF Part Clear Filter Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "SH Trace";

    [Test]
    procedure Find_ClearedFilter_FirstIsFirstRow()
    // CLAIM: After the filter on the part is cleared, First() is on the first row, not the row the filter showed.
    var
        Host: TestPage "PCF Find Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WASHER [F-:WASHER;N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', '[F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure Find_ClearedFilter_LastIsLastRow()
    // CLAIM: After the filter is cleared, Last() is on the last row.
    var
        Host: TestPage "PCF Find Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WHEEL');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.Last()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WHEEL [F-:WHEEL;N1=0:WHEEL;]');
        Observer.Expect('first', 'Yes WHEEL []');
        Observer.Expect('changed', '[F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes WASHER []');
        Observer.Verify();
    end;

    [Test]
    procedure Find_ClearedFilter_NextMovesFromFirstRow()
    // CLAIM: After the filter on the middle row is cleared, Next() goes from the first row to the second.
    var
        Host: TestPage "PCF Find Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WHEEL');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.Next()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WHEEL [F-:WHEEL;N1=0:WHEEL;]');
        Observer.Expect('first', 'Yes WHEEL []');
        Observer.Expect('changed', '[F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes WHEEL []');
        Observer.Verify();
    end;

    [Test]
    procedure Find_ClearedFilter_PreviousAnswersNoOnFirstRow()
    // CLAIM: After the filter on the middle row is cleared, Previous() answers No and the part is on the first row.
    var
        Host: TestPage "PCF Find Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WHEEL');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.Previous()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WHEEL [F-:WHEEL;N1=0:WHEEL;]');
        Observer.Expect('first', 'Yes WHEEL []');
        Observer.Expect('changed', '[F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'No BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure Find_NoFirstUnderFilter_ClearedFilter_FirstIsFirstRow()
    // CLAIM: Without a First() under the filter, First() after clearing it is on the first row.
    var
        Host: TestPage "PCF Find Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WASHER [F-:WASHER;N1=0:WASHER;]');
        Observer.Expect('changed', '[F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure Find_SetValueUnderFilter_ClearedFilter_FirstIsFirstRow()
    // CLAIM: After a SetValue under the filter, First() after clearing it is on the first row.
    var
        Host: TestPage "PCF Find Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Selected.SetValue(true);
        Say(Observer, 'set', Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WASHER [F-:WASHER;N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('set', 'WASHER []');
        Observer.Expect('changed', '[F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure Find_FilteredToFirstRow_ClearedFilter_ReadsFromStart()
    // CLAIM: A part filtered to the first row reads from the start of the view again when the filter is cleared.
    var
        Host: TestPage "PCF Find Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'BIKE');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'BIKE [F-:BIKE;N1=0:BIKE;]');
        Observer.Expect('first', 'Yes BIKE []');
        Observer.Expect('changed', '[F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure Find_FilterChangedKeepingRow_LandsOnFirstRow()
    // CLAIM: A new filter that still holds the row the part is on leaves First() on the first row of the new view.
    var
        Host: TestPage "PCF Find Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", 'WHEEL|WASHER');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WASHER [F-:WASHER;N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', '[F-:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes WHEEL []');
        Observer.Verify();
    end;

    [Test]
    procedure Find_ClearedFilter_ReadShowsFirstRow_ThenFirst()
    // CLAIM: A read after the filter is cleared shows the first row, and First() stays there.
    var
        Host: TestPage "PCF Find Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WASHER [F-:WASHER;N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', 'BIKE [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure Find_ClearedFilter_ReadShowsFirstRow()
    // CLAIM: A read after the filter is cleared, with no move, shows the first row.
    var
        Host: TestPage "PCF Find Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WASHER [F-:WASHER;N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', 'BIKE [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Verify();
    end;

    [Test]
    procedure Find_SetValue_ClearedFilter_ReadShowsFirstRow()
    // CLAIM: After a SetValue, a read after the filter is cleared shows the first row.
    var
        Host: TestPage "PCF Find Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Selected.SetValue(true);
        Say(Observer, 'set', Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WASHER [F-:WASHER;N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('set', 'WASHER []');
        Observer.Expect('changed', 'BIKE [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure Find_FilterChangedDroppingRow_LandsOnFirstRow()
    // CLAIM: A new filter that does not hold the row the part is on leaves First() on the first row of the new view.
    var
        Host: TestPage "PCF Find Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", 'BIKE|WHEEL');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WASHER [F-:WASHER;N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', '[F-:BIKE;N1=1:WHEEL;N1=0:WHEEL;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure Find_FilterToTwoRows_Read()
    // CLAIM: the part after its filter changes.
    var
        Host: TestPage "PCF Find Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", 'WHEEL|WASHER');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_FilterToRowsWithoutCurrent_Read()
    // CLAIM: the part after its filter changes.
    var
        Host: TestPage "PCF Find Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", 'BIKE|WHEEL');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Stored_ClearThenRead()
    // CLAIM: the part after its filter changes.
    var
        Host: TestPage "PCF Stored Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Document_ClearThenRead()
    // CLAIM: the part after its filter changes.
    var
        Host: TestPage "PCF Document Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Finish();
    end;

    [Test]
    procedure ViewOnly_ClearThenRead()
    // CLAIM: the part after its filter changes.
    var
        Host: TestPage "PCF ViewOnly Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Finish();
    end;

    [Test]
    procedure NoView_ClearThenRead()
    // CLAIM: the part after its filter changes.
    var
        Host: TestPage "PCF NoView Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Finish();
    end;

    [Test]
    procedure PageItself_ClearThenRead()
    // CLAIM: the part after its filter changes.
    var
        Host: TestPage "PCF Find Part";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host."Component No.".Value());
        Say(Observer, 'first', Format(Host.First()) + ' ' + Host."Component No.".Value());
        Host.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host."Component No.".Value());
        Host.Close();
        Observer.Finish();
    end;

    [Test]
    procedure NoView_ClearedFilter_FirstIsFirstRow()
    // CLAIM: First() on a part without a SourceTableView is on the first row after the filter is cleared.
    var
        Host: TestPage "PCF NoView Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WASHER [F-:WASHER;N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', '[F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure FindView_ClearedFilter_FirstIsFirstRow()
    // CLAIM: First() on a part with OnFindRecord and no OnNextRecord is on the first row after the filter is cleared.
    var
        Host: TestPage "PCF FindView Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WASHER [F-:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', '[F-:BIKE;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure NextView_ClearedFilter_FirstIsFirstRow()
    // CLAIM: First() on a part with OnNextRecord and no OnFindRecord is on the first row after the filter is cleared.
    var
        Host: TestPage "PCF NextView Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WASHER [N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', '[N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure FindOnly_ClearedFilter_FirstIsFirstRow()
    // CLAIM: First() on a part with OnFindRecord only is on the first row after the filter is cleared.
    var
        Host: TestPage "PCF FindOnly Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WASHER [F-:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', '[F-:BIKE;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure NextOnly_ClearedFilter_FirstIsFirstRow()
    // CLAIM: First() on a part with OnNextRecord only is on the first row after the filter is cleared.
    var
        Host: TestPage "PCF NextOnly Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WASHER [N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', '[N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure ViewOnly_ClearedFilter_FirstIsFirstRow()
    // CLAIM: First() on a part with a SourceTableView only is on the first row after the filter is cleared.
    var
        Host: TestPage "PCF ViewOnly Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WASHER []');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', '[]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure Rows_ClearedFilter_FirstIsFirstRow()
    // CLAIM: First() on a part with row triggers is on the first row after the filter is cleared.
    var
        Host: TestPage "PCF Rows Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WASHER [F-:WASHER;G:WASHER;N1=0:WASHER;F=:WASHER;G:WASHER;C:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', '[F-:BIKE;G:BIKE;N1=1:WHEEL;G:WHEEL;N1=1:WASHER;G:WASHER;N1=0:WASHER;G:BIKE;F=:BIKE;G:BIKE;C:BIKE;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure NoViewRows_ClearedFilter_FirstIsFirstRow()
    // CLAIM: First() on a part with row triggers and no SourceTableView is on the first row after the filter is cleared.
    var
        Host: TestPage "PCF NoViewRows Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WASHER [F-:WASHER;G:WASHER;N1=0:WASHER;F=:WASHER;G:WASHER;C:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', '[F-:BIKE;G:BIKE;N1=1:WHEEL;G:WHEEL;N1=1:WASHER;G:WASHER;N1=0:WASHER;G:BIKE;F=:BIKE;G:BIKE;C:BIKE;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure Stored_ClearedFilter_FirstIsFirstRow()
    // CLAIM: First() on a part over a stored table is on the first row after the filter is cleared.
    var
        Host: TestPage "PCF Stored Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WASHER [F-:WASHER;N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', '[F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure Document_ClearedFilter_FirstIsFirstRow()
    // CLAIM: First() on a part of a Document page is on the first row after the filter is cleared.
    var
        Host: TestPage "PCF Document Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WASHER [F-:WASHER;N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', '[F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure PageItself_ClearedFilter_FirstIsFirstRow()
    // CLAIM: First() on the part page opened as the page itself is on the first row after the filter is cleared.
    var
        Host: TestPage "PCF Find Part";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Log.Take();
        Host.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host."Component No.".Value());
        Say(Observer, 'first', Format(Host.First()) + ' ' + Host."Component No.".Value());
        Host.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.First()) + ' ' + Host."Component No.".Value());
        Host.Close();
        Observer.Expect('filtered', 'WASHER [F-:WASHER;N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', '[F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    local procedure Say(var Observer: Codeunit "Probe Observer"; Name: Text; Value: Text)
    begin
        Observer.Observe(Name, Value + ' [' + Log.Take() + ']');
    end;

    local procedure Initialize()
    var
        Row: Record "PCF Row";
    begin
        Row.DeleteAll();
        AddRow(1, 'BIKE');
        AddRow(2, 'WHEEL');
        AddRow(3, 'WASHER');
        Log.Reset();
    end;

    local procedure AddRow(LineNo: Integer; ComponentNo: Code[20])
    var
        Row: Record "PCF Row";
    begin
        Row.Init();
        Row."Line No." := LineNo;
        Row."Component No." := ComponentNo;
        Row."Show Line" := true;
        Row.Insert();
    end;
}
