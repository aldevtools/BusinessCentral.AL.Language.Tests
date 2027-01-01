// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160), SH Trace (codeunit 53001), table "TP PCF Row" and the parts of PartClearFilterFirst.al
// BC versions: 27.5+
//
// Fact: a ListPart after a TestPage filter, by what the part was opened on and how the filter changed.
// Result: each filter change reads the view again from its start, whatever row the part was on, also when the filter is set
// again or widened around the row. The same with one of OnFindRecord and OnNextRecord, with views of two and three filters
// (their excluded rows stay out), with page-code filters in group 2 and with a part OnOpenPage leaves on a later row.
//
// local object: the parts differ in their view, page-code filters and the row OnOpenPage leaves them on

page 66783 "TP PCF Two View Part"
{
    PageType = ListPart;
    SourceTable = "TP PCF Row";
    SourceTableTemporary = true;
    SourceTableView = where("Show Line" = const(true), Selected = const(false));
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
        AddExcluded(-3, 'HIDDEN', false, false);
        AddExcluded(-2, 'PICKED', true, true);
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

    local procedure AddExcluded(LineNo: Integer; ComponentNo: Code[20]; Show: Boolean; Picked: Boolean)
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec."Show Line" := Show;
        Rec.Selected := Picked;
        Rec.Insert();
    end;
}

page 66784 "TP PCF Three View Part"
{
    PageType = ListPart;
    SourceTable = "TP PCF Row";
    SourceTableTemporary = true;
    SourceTableView = where("Show Line" = const(true), Selected = const(false), "Line No." = filter(> -10));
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
        AddExcluded(-3, 'HIDDEN', false, false);
        AddExcluded(-2, 'PICKED', true, true);
        AddExcluded(-20, 'ZERO', true, false);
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

    local procedure AddExcluded(LineNo: Integer; ComponentNo: Code[20]; Show: Boolean; Picked: Boolean)
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec."Show Line" := Show;
        Rec.Selected := Picked;
        Rec.Insert();
    end;
}

page 66785 "TP PCF Group2 Part"
{
    PageType = ListPart;
    SourceTable = "TP PCF Row";
    SourceTableTemporary = true;
    SourceTableView = where("Show Line" = const(true), "Line No." = filter(> -30));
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
        AddExcluded(-3, 'HIDDEN', false, false);
        AddExcluded(-20, 'ZERO', true, false);
        Rec.FilterGroup(2);
        Rec.SetFilter("Line No.", '>-10');
        Rec.FilterGroup(0);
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

    local procedure AddExcluded(LineNo: Integer; ComponentNo: Code[20]; Show: Boolean; Picked: Boolean)
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec."Show Line" := Show;
        Rec.Selected := Picked;
        Rec.Insert();
    end;
}

page 66786 "TP PCF Group2 Other Part"
{
    PageType = ListPart;
    SourceTable = "TP PCF Row";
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
        AddExcluded(-3, 'HIDDEN', false, false);
        AddExcluded(-20, 'ZERO', true, false);
        Rec.FilterGroup(2);
        Rec.SetFilter("Line No.", '>-10');
        Rec.FilterGroup(0);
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

    local procedure AddExcluded(LineNo: Integer; ComponentNo: Code[20]; Show: Boolean; Picked: Boolean)
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec."Show Line" := Show;
        Rec.Selected := Picked;
        Rec.Insert();
    end;
}

page 66787 "TP PCF Last Part"
{
    PageType = ListPart;
    SourceTable = "TP PCF Row";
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
        if Rec.FindLast() then;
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

page 66788 "TP PCF Middle Part"
{
    PageType = ListPart;
    SourceTable = "TP PCF Row";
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
        if Rec.Get(2) then;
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

page 66789 "TP PCF Two View Host"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            part(Lines; "TP PCF Two View Part") { ApplicationArea = All; }
        }
    }
}

page 66790 "TP PCF Three View Host"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            part(Lines; "TP PCF Three View Part") { ApplicationArea = All; }
        }
    }
}

page 66791 "TP PCF Group2 Host"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            part(Lines; "TP PCF Group2 Part") { ApplicationArea = All; }
        }
    }
}

page 66792 "TP PCF Group2 Other Host"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            part(Lines; "TP PCF Group2 Other Part") { ApplicationArea = All; }
        }
    }
}

page 66793 "TP PCF Last Host"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            part(Lines; "TP PCF Last Part") { ApplicationArea = All; }
        }
    }
}

page 66794 "TP PCF Middle Host"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            part(Lines; "TP PCF Middle Part") { ApplicationArea = All; }
        }
    }
}

codeunit 66795 "TP PCF Filter History Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "SH Trace";

    [Test]
    procedure FindOnly_ClearedFilter_ReadShowsBike()
    // CLAIM: The filter is cleared on the FindOnly part. A read after the change shows BIKE, read with [F-:BIKE;], and First() stays there.
    var
        Host: TestPage "TP PCF FindOnly Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('open', '[F=>:BIKE;]');
        Observer.Expect('filtered', 'WASHER [F-:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', 'BIKE [F-:BIKE;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure NextOnly_ClearedFilter_ReadShowsBike()
    // CLAIM: The filter is cleared on the NextOnly part. A read after the change shows BIKE, read with [N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;], and First() stays there.
    var
        Host: TestPage "TP PCF NextOnly Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('open', '[N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;N-1=0:BIKE;]');
        Observer.Expect('filtered', 'WASHER [N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', 'BIKE [N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure FindView_ClearedFilter_ReadShowsBike()
    // CLAIM: The filter is cleared on the FindView part. A read after the change shows BIKE, read with [F-:BIKE;], and First() stays there.
    var
        Host: TestPage "TP PCF FindView Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('open', '[F=>:BIKE;]');
        Observer.Expect('filtered', 'WASHER [F-:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', 'BIKE [F-:BIKE;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure NextView_ClearedFilter_ReadShowsBike()
    // CLAIM: The filter is cleared on the NextView part. A read after the change shows BIKE, read with [N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;], and First() stays there.
    var
        Host: TestPage "TP PCF NextView Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('open', '[N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;N-1=0:BIKE;]');
        Observer.Expect('filtered', 'WASHER [N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', 'BIKE [N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure Find_SameFilterAgain_ReadShowsWasher()
    // CLAIM: The same filter set again. A read after the change shows WASHER, read with [F-:WASHER;N1=0:WASHER;], and First() stays there.
    var
        Host: TestPage "TP PCF Find Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('open', '[F=>:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;N-1=0:BIKE;]');
        Observer.Expect('filtered', 'WASHER [F-:WASHER;N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', 'WASHER [F-:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes WASHER []');
        Observer.Verify();
    end;

    [Test]
    procedure Find_FilterWidenedKeepingFirstRow_ReadShowsWasher()
    // CLAIM: A changed filter that keeps the row as the first row of the new view. A read after the change shows WASHER, read with [F-:WASHER;N1=0:WASHER;], and First() stays there.
    var
        Host: TestPage "TP PCF Find Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER|NONE');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('open', '[F=>:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;N-1=0:BIKE;]');
        Observer.Expect('filtered', 'WASHER [F-:WASHER;N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', 'WASHER [F-:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes WASHER []');
        Observer.Verify();
    end;

    [Test]
    procedure TwoView_ClearedFilter_ReadShowsBike()
    // CLAIM: The filter is cleared on the Two View part. A read after the change shows BIKE, read with [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;], and First() stays there.
    var
        Host: TestPage "TP PCF Two View Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('open', '[F=>:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;N-1=0:BIKE;]');
        Observer.Expect('filtered', 'WASHER [F-:WASHER;N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', 'BIKE [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeView_ClearedFilter_ReadShowsBike()
    // CLAIM: The filter is cleared on the Three View part. A read after the change shows BIKE, read with [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;], and First() stays there.
    var
        Host: TestPage "TP PCF Three View Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('open', '[F=>:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;N-1=0:BIKE;]');
        Observer.Expect('filtered', 'WASHER [F-:WASHER;N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', 'BIKE [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure Group2_ClearedFilter_ReadShowsBike()
    // CLAIM: The filter is cleared on the Group2 part. A read after the change shows BIKE, read with [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;], and First() stays there.
    var
        Host: TestPage "TP PCF Group2 Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('open', '[F=>:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;N-1=0:BIKE;]');
        Observer.Expect('filtered', 'WASHER [F-:WASHER;N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', 'BIKE [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure Group2Other_ClearedFilter_ReadShowsBike()
    // CLAIM: The filter is cleared on the Group2 Other part. A read after the change shows BIKE, read with [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;], and First() stays there.
    var
        Host: TestPage "TP PCF Group2 Other Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Host.Lines.Filter.SetFilter("Component No.", 'WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('open', '[F=>:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;N-1=0:BIKE;]');
        Observer.Expect('filtered', 'WASHER [F-:WASHER;N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WASHER []');
        Observer.Expect('changed', 'BIKE [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure Last_DroppingFilter_ReadShowsBike()
    // CLAIM: A filter that drops the row OnOpenPage left the part on (Last), then is cleared. A read after the change shows BIKE, read with [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;], and First() stays there.
    var
        Host: TestPage "TP PCF Last Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Host.Lines.Filter.SetFilter("Component No.", 'BIKE');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('open', '[F=>:WASHER;N1=0:WASHER;N-1=-1:WHEEL;N-1=-1:BIKE;N-1=0:BIKE;]');
        Observer.Expect('filtered', 'BIKE [F-:BIKE;N1=0:BIKE;]');
        Observer.Expect('first', 'Yes BIKE []');
        Observer.Expect('changed', 'BIKE [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure Last_KeepingFilter_ReadShowsBike()
    // CLAIM: A filter that keeps the row OnOpenPage left the part on (Last), then is cleared. A read after the change shows BIKE, read with [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;], and First() stays there.
    var
        Host: TestPage "TP PCF Last Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Host.Lines.Filter.SetFilter("Component No.", 'WHEEL|WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('open', '[F=>:WASHER;N1=0:WASHER;N-1=-1:WHEEL;N-1=-1:BIKE;N-1=0:BIKE;]');
        Observer.Expect('filtered', 'WHEEL [F-:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WHEEL []');
        Observer.Expect('changed', 'BIKE [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure Middle_DroppingFilter_ReadShowsBike()
    // CLAIM: A filter that drops the row OnOpenPage left the part on (Middle), then is cleared. A read after the change shows BIKE, read with [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;], and First() stays there.
    var
        Host: TestPage "TP PCF Middle Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Host.Lines.Filter.SetFilter("Component No.", 'BIKE');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('open', '[F=>:WHEEL;N1=1:WASHER;N1=0:WASHER;N-1=-1:BIKE;N-1=0:BIKE;]');
        Observer.Expect('filtered', 'BIKE [F-:BIKE;N1=0:BIKE;]');
        Observer.Expect('first', 'Yes BIKE []');
        Observer.Expect('changed', 'BIKE [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure Middle_KeepingFilter_ReadShowsBike()
    // CLAIM: A filter that keeps the row OnOpenPage left the part on (Middle), then is cleared. A read after the change shows BIKE, read with [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;], and First() stays there.
    var
        Host: TestPage "TP PCF Middle Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Host.Lines.Filter.SetFilter("Component No.", 'BIKE|WHEEL');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('open', '[F=>:WHEEL;N1=1:WASHER;N1=0:WASHER;N-1=-1:BIKE;N-1=0:BIKE;]');
        Observer.Expect('filtered', 'BIKE [F-:BIKE;N1=1:WHEEL;N1=0:WHEEL;]');
        Observer.Expect('first', 'Yes BIKE []');
        Observer.Expect('changed', 'BIKE [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    [Test]
    procedure Middle_KeepingFilterAsFirst_ReadShowsBike()
    // CLAIM: A filter that keeps the middle row as the first row of the new view, then is cleared. A read after the change shows BIKE, read with [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;], and First() stays there.
    var
        Host: TestPage "TP PCF Middle Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Host.Lines.Filter.SetFilter("Component No.", 'WHEEL|WASHER');
        Say(Observer, 'filtered', Host.Lines."Component No.".Value());
        Say(Observer, 'first', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Expect('open', '[F=>:WHEEL;N1=1:WASHER;N1=0:WASHER;N-1=-1:BIKE;N-1=0:BIKE;]');
        Observer.Expect('filtered', 'WHEEL [F-:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('first', 'Yes WHEEL []');
        Observer.Expect('changed', 'BIKE [F-:BIKE;N1=1:WHEEL;N1=1:WASHER;N1=0:WASHER;]');
        Observer.Expect('move', 'Yes BIKE []');
        Observer.Verify();
    end;

    local procedure Say(var Observer: Codeunit "Probe Observer"; Name: Text; Value: Text)
    begin
        Observer.Observe(Name, Value + ' [' + Log.Take() + ']');
    end;

    local procedure Initialize()
    begin
        Log.Reset();
    end;
}
