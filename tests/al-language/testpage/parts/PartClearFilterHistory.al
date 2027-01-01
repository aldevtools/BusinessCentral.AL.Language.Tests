// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160), SH Trace (codeunit 53001), table "TP PCF Row" and the parts of PartClearFilterFirst.al
// BC versions: 27.5+
//
// Fact: a ListPart after a TestPage filter, by what the part was opened on and how the filter changed.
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

page 66784 "TP PCF Three View Part"
{
    PageType = ListPart;
    SourceTable = "TP PCF Row";
    SourceTableTemporary = true;
    SourceTableView = where("Show Line" = const(true), Selected = const(false), "Line No." = filter(> 0));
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

page 66785 "TP PCF Group2 Part"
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
        Rec.FilterGroup(2);
        Rec.SetRange("Show Line", true);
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
        Rec.FilterGroup(2);
        Rec.SetFilter("Line No.", '>0');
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
    procedure FindOnly_ClearedFilter_ReadShowsRow()
    // CLAIM: A read right after the filter is cleared on the FindOnly part.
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
        Observer.Finish();
    end;

    [Test]
    procedure NextOnly_ClearedFilter_ReadShowsRow()
    // CLAIM: A read right after the filter is cleared on the NextOnly part.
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
        Observer.Finish();
    end;

    [Test]
    procedure FindView_ClearedFilter_ReadShowsRow()
    // CLAIM: A read right after the filter is cleared on the FindView part.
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
        Observer.Finish();
    end;

    [Test]
    procedure NextView_ClearedFilter_ReadShowsRow()
    // CLAIM: A read right after the filter is cleared on the NextView part.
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
        Observer.Finish();
    end;

    [Test]
    procedure Find_SameFilterAgain_ReadShowsRow()
    // CLAIM: The same filter set again.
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
        Observer.Finish();
    end;

    [Test]
    procedure Find_FilterWidenedKeepingFirstRow_ReadShowsRow()
    // CLAIM: A changed filter that keeps the row as the first row of the new view.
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
        Observer.Finish();
    end;

    [Test]
    procedure TwoView_ClearedFilter_ReadShowsRow()
    // CLAIM: The filter is cleared on the Two View part.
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
        Observer.Finish();
    end;

    [Test]
    procedure ThreeView_ClearedFilter_ReadShowsRow()
    // CLAIM: The filter is cleared on the Three View part.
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
        Observer.Finish();
    end;

    [Test]
    procedure Group2_ClearedFilter_ReadShowsRow()
    // CLAIM: The filter is cleared on the Group2 part.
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
        Observer.Finish();
    end;

    [Test]
    procedure Group2Other_ClearedFilter_ReadShowsRow()
    // CLAIM: The filter is cleared on the Group2 Other part.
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
        Observer.Finish();
    end;

    [Test]
    procedure Last_DroppingFilter_ReadShowsRow()
    // CLAIM: A filter that drops the row OnOpenPage left the part on (Last).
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
        Observer.Finish();
    end;

    [Test]
    procedure Last_KeepingFilter_ReadShowsRow()
    // CLAIM: A filter that keeps the row OnOpenPage left the part on (Last).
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
        Observer.Finish();
    end;

    [Test]
    procedure Middle_DroppingFilter_ReadShowsRow()
    // CLAIM: A filter that drops the row OnOpenPage left the part on (Middle).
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
        Observer.Finish();
    end;

    [Test]
    procedure Middle_KeepingFilter_ReadShowsRow()
    // CLAIM: A filter that keeps the row OnOpenPage left the part on (Middle).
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
        Observer.Finish();
    end;

    [Test]
    procedure Middle_KeepingFilterAsFirst_ReadShowsRow()
    // CLAIM: A filter that keeps the middle row as the first row of the new view.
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
        Observer.Finish();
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
