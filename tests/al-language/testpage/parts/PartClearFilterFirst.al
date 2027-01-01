// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160); own table, pages and log codeunit
// BC versions: 27.5+
//
// Fact: a move on a ListPart after the test changed its TestPage filter, when the part stood on a row that is not the first.
// local object: the parts differ in their triggers, view and source table

table 67165 "PCF Row"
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

codeunit 67165 "PCF Log"
{
    SingleInstance = true;

    var
        Lines: Text;

    procedure Add(Line: Text)
    begin
        Lines += Line + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Lines;
        Lines := '';
    end;
}

page 67165 "PCF Find Part"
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
        Log: Codeunit "PCF Log";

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

page 67166 "PCF NoView Part"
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
        Log: Codeunit "PCF Log";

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

page 67167 "PCF FindView Part"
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
        Log: Codeunit "PCF Log";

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

page 67168 "PCF NextView Part"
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
        Log: Codeunit "PCF Log";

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

page 67169 "PCF FindOnly Part"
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
        Log: Codeunit "PCF Log";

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

page 67170 "PCF NextOnly Part"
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
        Log: Codeunit "PCF Log";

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

page 67171 "PCF ViewOnly Part"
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

page 67172 "PCF Rows Part"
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
        Log: Codeunit "PCF Log";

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

page 67173 "PCF NoViewRows Part"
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
        Log: Codeunit "PCF Log";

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

page 67174 "PCF Stored Part"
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
        Log: Codeunit "PCF Log";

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

page 67175 "PCF Find Host"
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

page 67176 "PCF NoView Host"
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

page 67177 "PCF FindView Host"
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

page 67178 "PCF NextView Host"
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

page 67179 "PCF FindOnly Host"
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

page 67180 "PCF NextOnly Host"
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

page 67181 "PCF ViewOnly Host"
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

page 67182 "PCF Rows Host"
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

page 67183 "PCF NoViewRows Host"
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

page 67184 "PCF Stored Host"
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

page 67185 "PCF Document Host"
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

codeunit 67166 "PCF Part Clear Filter Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PCF Log";

    [Test]
    procedure Find_ClearThenFirst()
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
        Host.Lines.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_ClearThenLast()
    // CLAIM: the part after its filter changes.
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
        Observer.Finish();
    end;

    [Test]
    procedure Find_ClearThenNext()
    // CLAIM: the part after its filter changes.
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
        Observer.Finish();
    end;

    [Test]
    procedure Find_ClearThenPrevious()
    // CLAIM: the part after its filter changes.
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
        Observer.Finish();
    end;

    [Test]
    procedure Find_NoFirstUnderFilter()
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
        Host.Lines.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_SetValueThenClear()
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
        Host.Lines.Selected.SetValue(true);
        Say(Observer, 'set', Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_FilterOnFirstRow()
    // CLAIM: the part after its filter changes.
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
        Observer.Finish();
    end;

    [Test]
    procedure Find_FilterToTwoRows()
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
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_ClearReadThenFirst()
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
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_ClearThenReadOnly()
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
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_SetValueReadThenClear()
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
        Host.Lines.Selected.SetValue(true);
        Say(Observer, 'set', Host.Lines."Component No.".Value());
        Host.Lines.Filter.SetFilter("Component No.", '');
        Say(Observer, 'changed', Host.Lines."Component No.".Value());
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_FilterToRowsWithoutCurrent()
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
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Finish();
    end;

    [Test]
    procedure NoView_ClearThenFirst()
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
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FindView_ClearThenFirst()
    // CLAIM: the part after its filter changes.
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
        Observer.Finish();
    end;

    [Test]
    procedure NextView_ClearThenFirst()
    // CLAIM: the part after its filter changes.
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
        Observer.Finish();
    end;

    [Test]
    procedure FindOnly_ClearThenFirst()
    // CLAIM: the part after its filter changes.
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
        Observer.Finish();
    end;

    [Test]
    procedure NextOnly_ClearThenFirst()
    // CLAIM: the part after its filter changes.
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
        Observer.Finish();
    end;

    [Test]
    procedure ViewOnly_ClearThenFirst()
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
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Rows_ClearThenFirst()
    // CLAIM: the part after its filter changes.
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
        Observer.Finish();
    end;

    [Test]
    procedure NoViewRows_ClearThenFirst()
    // CLAIM: the part after its filter changes.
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
        Observer.Finish();
    end;

    [Test]
    procedure Stored_ClearThenFirst()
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
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Document_ClearThenFirst()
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
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.Lines.First()) + ' ' + Host.Lines."Component No.".Value());
        Host.Close();
        Observer.Finish();
    end;

    [Test]
    procedure PageItself_ClearThenFirst()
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
        Observer.Observe('changed', '[' + Log.Take() + ']');
        Say(Observer, 'move', Format(Host.First()) + ' ' + Host."Component No.".Value());
        Host.Close();
        Observer.Finish();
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
        Log.Take();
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
