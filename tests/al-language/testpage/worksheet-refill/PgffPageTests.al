// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Assert; own objects in this file
// local object: the page's triggers and properties are what the tests check
// BC versions: 27.5, 28.5, 29.0
// Probe: measured on BC 28.5; every literal is what the service tier produced.
// Facts: five Worksheets over a stored table (Insert/Modify/DeleteAllowed false) open without a row. A header field's
//   OnValidate inserts two rows, calls FindFirst and CurrPage.Update(false). A = no filter; B = OnOpenPage and the refill
//   filter "User ID"; C = B with SetCurrentKey in the refill; D = B with ShowAsTree; E = B with a FlowFilter set after the
//   fill and an OnAfterGetRecord that fills a page variable.
table 64305 "PGFF Repro Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "User ID"; Code[50]) { }
        field(2; "Line No."; Integer) { }
        field(3; Sort; Integer) { }
        field(4; Indent; Integer) { }
        field(5; "Zone Filter"; Code[10]) { FieldClass = FlowFilter; }
        field(6; "Lines In Zone"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("PGFF Repro Line" where("User ID" = field("Zone Filter")));
        }
    }

    keys
    {
        key(PK; "User ID", "Line No.") { Clustered = true; }
        key(BySort; Sort) { }
    }
}

codeunit 64306 "PGFF Repro Fill"
{
    procedure Fill()
    var
        ReproLine: Record "PGFF Repro Line";
    begin
        ReproLine.SetRange("User ID", 'U');
        ReproLine.DeleteAll(false);
        ReproLine."User ID" := 'U';
        ReproLine."Line No." := 1;
        ReproLine.Sort := 2;
        ReproLine.Insert(false);
        ReproLine."Line No." := 2;
        ReproLine.Sort := 1;
        ReproLine.Indent := 1;
        ReproLine.Insert(false);
    end;
}

page 64303 "PGFF Repro A"
{
    PageType = Worksheet;
    SourceTable = "PGFF Repro Line";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Preset; Preset)
            {
                trigger OnValidate()
                var
                    ReproFill: Codeunit "PGFF Repro Fill";
                begin
                    ReproFill.Fill();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
            repeater(Lines)
            {
                Editable = false;
                field("Line No."; Rec."Line No.") { }
            }
        }
    }

    var
        Preset: Text[80];
}

page 64304 "PGFF Repro B"
{
    PageType = Worksheet;
    SourceTable = "PGFF Repro Line";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Preset; Preset)
            {
                trigger OnValidate()
                var
                    ReproFill: Codeunit "PGFF Repro Fill";
                begin
                    Rec.Reset();
                    Rec.SetRange("User ID", 'U');
                    ReproFill.Fill();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
            repeater(Lines)
            {
                Editable = false;
                field("Line No."; Rec."Line No.") { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange("User ID", 'U');
    end;

    var
        Preset: Text[80];
}

page 64305 "PGFF Repro C"
{
    PageType = Worksheet;
    SourceTable = "PGFF Repro Line";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Preset; Preset)
            {
                trigger OnValidate()
                var
                    ReproFill: Codeunit "PGFF Repro Fill";
                begin
                    Rec.Reset();
                    Rec.SetRange("User ID", 'U');
                    ReproFill.Fill();
                    Rec.SetCurrentKey(Sort);
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
            repeater(Lines)
            {
                Editable = false;
                field("Line No."; Rec."Line No.") { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange("User ID", 'U');
    end;

    var
        Preset: Text[80];
}

page 64306 "PGFF Repro D"
{
    PageType = Worksheet;
    SourceTable = "PGFF Repro Line";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Preset; Preset)
            {
                trigger OnValidate()
                var
                    ReproFill: Codeunit "PGFF Repro Fill";
                begin
                    Rec.Reset();
                    Rec.SetRange("User ID", 'U');
                    ReproFill.Fill();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
            repeater(Lines)
            {
                Editable = false;
                ShowAsTree = true;
                IndentationColumn = Rec.Indent;
                field("Line No."; Rec."Line No.") { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange("User ID", 'U');
    end;

    var
        Preset: Text[80];
}

page 64307 "PGFF Repro E"
{
    PageType = Worksheet;
    SourceTable = "PGFF Repro Line";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Preset; Preset)
            {
                trigger OnValidate()
                var
                    ReproFill: Codeunit "PGFF Repro Fill";
                begin
                    Rec.Reset();
                    Rec.SetRange("User ID", 'U');
                    ReproFill.Fill();
                    Rec.SetRange("Zone Filter", 'U');
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
            repeater(Lines)
            {
                Editable = false;
                field("Line No."; Rec."Line No.") { }
                field(Shown; Shown) { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange("User ID", 'U');
    end;

    trigger OnAfterGetRecord()
    begin
        Rec.CalcFields("Lines In Zone");
        Shown := Rec."Line No." * 10 + Rec."Lines In Zone";
    end;

    var
        Preset: Text[80];
        Shown: Integer;
}

codeunit 64308 "PGFF Page Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure RemoveLines()
    var
        ReproLine: Record "PGFF Repro Line";
    begin
        ReproLine.DeleteAll(false);
    end;

    [Test]
    procedure A_StoredTable()
    var
        ReproPage: TestPage "PGFF Repro A";
    begin
        RemoveLines();
        ReproPage.OpenView();
        ReproPage.Preset.SetValue('X');
        ReproPage.First();
        Assert.AreEqual('1', ReproPage."Line No.".Value(), 'first row');
        Assert.AreEqual('Yes', Format(ReproPage.Next()), 'Next');
        Assert.AreEqual('2', ReproPage."Line No.".Value(), 'second row');
        Assert.AreEqual('No', Format(ReproPage.Next()), 'Next past the end');
        ReproPage.Close();
    end;

    [Test]
    procedure B_FilterAtOpen()
    var
        ReproPage: TestPage "PGFF Repro B";
    begin
        RemoveLines();
        ReproPage.OpenView();
        ReproPage.Preset.SetValue('X');
        ReproPage.First();
        Assert.AreEqual('1', ReproPage."Line No.".Value(), 'first row');
        Assert.AreEqual('Yes', Format(ReproPage.Next()), 'Next');
        Assert.AreEqual('2', ReproPage."Line No.".Value(), 'second row');
        Assert.AreEqual('No', Format(ReproPage.Next()), 'Next past the end');
        ReproPage.Close();
    end;

    [Test]
    procedure C_SecondKey()
    var
        ReproPage: TestPage "PGFF Repro C";
    begin
        RemoveLines();
        ReproPage.OpenView();
        ReproPage.Preset.SetValue('X');
        ReproPage.First();
        Assert.AreEqual('2', ReproPage."Line No.".Value(), 'first row in key order');
        Assert.AreEqual('Yes', Format(ReproPage.Next()), 'Next');
        Assert.AreEqual('1', ReproPage."Line No.".Value(), 'second row in key order');
        Assert.AreEqual('No', Format(ReproPage.Next()), 'Next past the end');
        ReproPage.Close();
    end;

    [Test]
    procedure D_Tree()
    var
        ReproPage: TestPage "PGFF Repro D";
    begin
        RemoveLines();
        ReproPage.OpenView();
        ReproPage.Preset.SetValue('X');
        ReproPage.First();
        Assert.AreEqual('1', ReproPage."Line No.".Value(), 'first row');
        Assert.AreEqual('No', Format(ReproPage.Next()), 'Next over a collapsed child');
        ReproPage.Close();
    end;

    [Test]
    procedure E_FlowFilterAndTrigger()
    var
        ReproPage: TestPage "PGFF Repro E";
    begin
        RemoveLines();
        ReproPage.OpenView();
        ReproPage.Preset.SetValue('X');
        ReproPage.First();
        Assert.AreEqual('1', ReproPage."Line No.".Value(), 'first row');
        Assert.AreEqual('12', ReproPage.Shown.Value(), 'page variable of the first row');
        Assert.AreEqual('Yes', Format(ReproPage.Next()), 'Next');
        Assert.AreEqual('2', ReproPage."Line No.".Value(), 'second row');
        Assert.AreEqual('22', ReproPage.Shown.Value(), 'page variable of the second row');
        Assert.AreEqual('No', Format(ReproPage.Next()), 'Next past the end');
        ReproPage.Close();
    end;
}
