// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-opennew-method
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the NavigatePages under test (source table kind, page properties and part are what each row measures).
// Probe (al-runner issue 10776): OpenNew of a NavigatePage whose OnOpenPage inserted one row into a temporary source.
// Each row is one Assert: pe = TestPage.Editable, ce = Editable of the Label field, v = its value (the OnOpenPage row has
// 'Row'), set = the value after SetValue. Measured on BC 28.5.
// Editable and SetValue/Close per page property are pinned in pages/opennew-findrecord; this file adds the field's
// Editable, a page with a part, and a TableType = Temporary source.

table 75007 "PAG OMn Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Guid) { } field(2; Label; Text[30]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

table 75008 "PAG OMn TT"
{
    TableType = Temporary;
    DataClassification = SystemMetadata;
    fields { field(1; Id; Guid) { } field(2; Label; Text[30]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 75130 "PAG OMn PartCard"
{
    PageType = CardPart;
    SourceTable = "PAG OMn Row";
    layout { area(Content) { field(Label; Rec.Label) { ApplicationArea = All; } } }
}

page 75132 "PAG OMn TT"
{
    PageType = NavigatePage;
    SourceTable = "PAG OMn TT";
    layout { area(Content) { field(Label; Rec.Label) { ApplicationArea = All; } } }
    trigger OnOpenPage() begin Rec.Init(); Rec.Label := 'Row'; Rec.Insert(); end;
}

page 75134 "PAG OMn Part"
{
    PageType = NavigatePage;
    SourceTable = "PAG OMn Row";
    SourceTableTemporary = true;
    layout { area(Content) { field(Label; Rec.Label) { ApplicationArea = All; } part(Sub; "PAG OMn PartCard") { ApplicationArea = All; } } }
    trigger OnOpenPage() begin Rec.Init(); Rec.Label := 'Row'; Rec.Insert(); end;
}

page 75135 "PAG OMn NoIns"
{
    PageType = NavigatePage;
    SourceTable = "PAG OMn Row";
    SourceTableTemporary = true; InsertAllowed = false;
    layout { area(Content) { field(Label; Rec.Label) { ApplicationArea = All; } } }
    trigger OnOpenPage() begin Rec.Init(); Rec.Label := 'Row'; Rec.Insert(); end;
}

page 75136 "PAG OMn NoEdit"
{
    PageType = NavigatePage;
    SourceTable = "PAG OMn Row";
    SourceTableTemporary = true; Editable = false;
    layout { area(Content) { field(Label; Rec.Label) { ApplicationArea = All; } } }
    trigger OnOpenPage() begin Rec.Init(); Rec.Label := 'Row'; Rec.Insert(); end;
}

page 75137 "PAG OMn NoMod"
{
    PageType = NavigatePage;
    SourceTable = "PAG OMn Row";
    SourceTableTemporary = true; ModifyAllowed = false;
    layout { area(Content) { field(Label; Rec.Label) { ApplicationArea = All; } } }
    trigger OnOpenPage() begin Rec.Init(); Rec.Label := 'Row'; Rec.Insert(); end;
}

codeunit 75004 "PAG OMn NavigatePageRow"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        Saw: Text;

    [Test]
    procedure OpenNew_NavigatePage_OneInsertedTemporaryRow()
    begin
        Row_TT();
        Row_Part();
        Row_NoIns();
        Row_NoEdit();
        Row_NoMod();
    end;

    local procedure Row_TT()
    var P: TestPage "PAG OMn TT";
    begin
        Saw := '';
        P.OpenNew();
        S('pe', P.Editable()); S('ce', P.Label.Editable()); S('v', P.Label.Value());
        P.Label.SetValue('Draft'); S('set', P.Label.Value());
        P.Close();
        Assert.AreEqual('pe=Yes;ce=Yes;v=Row;set=Draft;', Saw, 'TT');
    end;

    local procedure Row_Part()
    var P: TestPage "PAG OMn Part";
    begin
        Saw := '';
        P.OpenNew();
        S('pe', P.Editable()); S('ce', P.Label.Editable()); S('v', P.Label.Value());
        P.Label.SetValue('Draft'); S('set', P.Label.Value());
        P.Close();
        Assert.AreEqual('pe=Yes;ce=Yes;v=Row;set=Draft;', Saw, 'Part');
    end;

    local procedure Row_NoIns()
    var P: TestPage "PAG OMn NoIns";
    begin
        Saw := '';
        P.OpenNew();
        S('ce', P.Label.Editable()); S('v', P.Label.Value());
        Assert.AreEqual('ce=Yes;v=Row;', Saw, 'NoIns');
    end;

    local procedure Row_NoEdit()
    var P: TestPage "PAG OMn NoEdit";
    begin
        Saw := '';
        P.OpenNew();
        S('ce', P.Label.Editable()); S('v', P.Label.Value());
        Assert.AreEqual('ce=No;v=Row;', Saw, 'NoEdit');
    end;

    local procedure Row_NoMod()
    var P: TestPage "PAG OMn NoMod";
    begin
        Saw := '';
        P.OpenNew();
        S('ce', P.Label.Editable()); S('v', P.Label.Value());
        Assert.AreEqual('ce=No;v=Row;', Saw, 'NoMod');
    end;

    local procedure S(What: Text; Value: Variant)
    begin
        Saw += What + '=' + Format(Value) + ';';
    end;
}
