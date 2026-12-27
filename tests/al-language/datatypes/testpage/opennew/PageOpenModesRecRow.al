// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-opennew-method
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the pages under test (OnOpenPage is what each row measures) and their table.
// Probe (al-runner issue 10776): which row OpenNew of a StandardDialog or NavigatePage shows when OnOpenPage leaves Rec on a
// row of a source with two rows (No. 1 and 2). Each row asserts the key and Label shown after OpenNew, and after SetValue: the
// database rows after Close, or, for a temporary source, the page's values. Measured on BC 28.5.

table 75010 "PAG OMr Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Integer) { } field(2; Label; Text[30]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

page 75140 "PAG OMr DlgDbLast"
{
    PageType = StandardDialog;
    SourceTable = "PAG OMr Row";
    layout { area(Content) { field(KeyCtl; Rec."No.") { ApplicationArea = All; } field(LabelCtl; Rec.Label) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    begin
        Rec.FindLast();
    end;
}

page 75141 "PAG OMr NavDbLast"
{
    PageType = NavigatePage;
    SourceTable = "PAG OMr Row";
    layout { area(Content) { field(KeyCtl; Rec."No.") { ApplicationArea = All; } field(LabelCtl; Rec.Label) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    begin
        Rec.FindLast();
    end;
}

page 75142 "PAG OMr NavTempCoded"
{
    PageType = NavigatePage;
    SourceTable = "PAG OMr Row";
    SourceTableTemporary = true;
    layout { area(Content) { field(KeyCtl; Rec."No.") { ApplicationArea = All; } field(LabelCtl; Rec.Label) { ApplicationArea = All; trigger OnValidate() begin end; } } }
    trigger OnOpenPage()
    begin
        Rec.Init(); Rec."No." := 1; Rec.Label := 'one'; Rec.Insert(); Rec.Init(); Rec."No." := 2; Rec.Label := 'two'; Rec.Insert();
    end;
}

page 75143 "PAG OMr DlgTempCoded"
{
    PageType = StandardDialog;
    SourceTable = "PAG OMr Row";
    SourceTableTemporary = true;
    layout { area(Content) { field(KeyCtl; Rec."No.") { ApplicationArea = All; } field(LabelCtl; Rec.Label) { ApplicationArea = All; trigger OnValidate() begin end; } } }
    trigger OnOpenPage()
    begin
        Rec.Init(); Rec."No." := 1; Rec.Label := 'one'; Rec.Insert(); Rec.Init(); Rec."No." := 2; Rec.Label := 'two'; Rec.Insert();
    end;
}

page 75144 "PAG OMr DlgUnsaved"
{
    PageType = StandardDialog;
    SourceTable = "PAG OMr Row";
    layout { area(Content) { field(KeyCtl; Rec."No.") { ApplicationArea = All; } field(LabelCtl; Rec.Label) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    begin
        Rec.FindLast(); Rec.Label := 'mem';
    end;
}

page 75145 "PAG OMr DlgFiltered"
{
    PageType = StandardDialog;
    SourceTable = "PAG OMr Row";
    layout { area(Content) { field(KeyCtl; Rec."No.") { ApplicationArea = All; } field(LabelCtl; Rec.Label) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    begin
        Rec.SetFilter("No.", '>=1'); Rec.FindLast();
    end;
}

page 75146 "PAG OMr NavFiltered"
{
    PageType = NavigatePage;
    SourceTable = "PAG OMr Row";
    layout { area(Content) { field(KeyCtl; Rec."No.") { ApplicationArea = All; } field(LabelCtl; Rec.Label) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    begin
        Rec.SetFilter("No.", '>=1'); Rec.FindLast();
    end;
}

page 75147 "PAG OMr DlgFilterOnly"
{
    PageType = StandardDialog;
    SourceTable = "PAG OMr Row";
    layout { area(Content) { field(KeyCtl; Rec."No.") { ApplicationArea = All; } field(LabelCtl; Rec.Label) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    begin
        Rec.SetRange("No.", 2);
    end;
}

codeunit 75009 "PAG OMr RecRow"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;

    [Test]
    procedure OpenNew_DialogAndNavigatePage_ShowsTheRowOfRec()
    begin
        Row_DlgDbLast();
        Row_NavDbLast();
        Row_NavTempCoded();
        Row_DlgTempCoded();
        Row_DlgUnsaved();
        Row_DlgFiltered();
        Row_NavFiltered();
        Row_DlgFilterOnly();
    end;

    local procedure Seed()
    var R: Record "PAG OMr Row";
    begin
        R.DeleteAll();
        R."No." := 1; R.Label := 'one'; R.Insert();
        R."No." := 2; R.Label := 'two'; R.Insert();
    end;

    local procedure Rows() T: Text
    var R: Record "PAG OMr Row";
    begin
        if R.FindSet() then
            repeat T += Format(R."No.") + ':' + R.Label + ','; until R.Next() = 0;
    end;

    local procedure Row_DlgDbLast()
    var P: TestPage "PAG OMr DlgDbLast";
    begin
        Seed();
        P.OpenNew();
        Assert.AreEqual('2 two', P.KeyCtl.Value() + ' ' + P.LabelCtl.Value(), 'DlgDbLast shown');
        P.LabelCtl.SetValue('Draft');
        P.Close();
        Assert.AreEqual('1:one,2:Draft,', Rows(), 'DlgDbLast stored');
    end;

    local procedure Row_NavDbLast()
    var P: TestPage "PAG OMr NavDbLast";
    begin
        Seed();
        P.OpenNew();
        Assert.AreEqual('2 two', P.KeyCtl.Value() + ' ' + P.LabelCtl.Value(), 'NavDbLast shown');
        P.LabelCtl.SetValue('Draft');
        P.Close();
        Assert.AreEqual('1:one,2:Draft,', Rows(), 'NavDbLast stored');
    end;

    local procedure Row_NavTempCoded()
    var P: TestPage "PAG OMr NavTempCoded";
    begin
        Seed();
        P.OpenNew();
        Assert.AreEqual('2 two', P.KeyCtl.Value() + ' ' + P.LabelCtl.Value(), 'NavTempCoded shown');
        P.LabelCtl.SetValue('Draft');
        Assert.AreEqual('2 Draft', P.KeyCtl.Value() + ' ' + P.LabelCtl.Value(), 'NavTempCoded set');
        P.Close();
    end;

    local procedure Row_DlgTempCoded()
    var P: TestPage "PAG OMr DlgTempCoded";
    begin
        Seed();
        P.OpenNew();
        Assert.AreEqual('2 two', P.KeyCtl.Value() + ' ' + P.LabelCtl.Value(), 'DlgTempCoded shown');
        P.LabelCtl.SetValue('Draft');
        Assert.AreEqual('2 Draft', P.KeyCtl.Value() + ' ' + P.LabelCtl.Value(), 'DlgTempCoded set');
        P.Close();
    end;

    local procedure Row_DlgUnsaved()
    var P: TestPage "PAG OMr DlgUnsaved";
    begin
        Seed();
        P.OpenNew();
        Assert.AreEqual('2 two', P.KeyCtl.Value() + ' ' + P.LabelCtl.Value(), 'DlgUnsaved shown');
        P.LabelCtl.SetValue('Draft');
        P.Close();
        Assert.AreEqual('1:one,2:Draft,', Rows(), 'DlgUnsaved stored');
    end;

    local procedure Row_DlgFiltered()
    var P: TestPage "PAG OMr DlgFiltered";
    begin
        Seed();
        P.OpenNew();
        Assert.AreEqual('2 two', P.KeyCtl.Value() + ' ' + P.LabelCtl.Value(), 'DlgFiltered shown');
        P.LabelCtl.SetValue('Draft');
        P.Close();
        Assert.AreEqual('1:one,2:Draft,', Rows(), 'DlgFiltered stored');
    end;

    local procedure Row_NavFiltered()
    var P: TestPage "PAG OMr NavFiltered";
    begin
        Seed();
        P.OpenNew();
        Assert.AreEqual('2 two', P.KeyCtl.Value() + ' ' + P.LabelCtl.Value(), 'NavFiltered shown');
        P.LabelCtl.SetValue('Draft');
        P.Close();
        Assert.AreEqual('1:one,2:Draft,', Rows(), 'NavFiltered stored');
    end;

    local procedure Row_DlgFilterOnly()
    var P: TestPage "PAG OMr DlgFilterOnly";
    begin
        Seed();
        P.OpenNew();
        Assert.AreEqual('2 two', P.KeyCtl.Value() + ' ' + P.LabelCtl.Value(), 'DlgFilterOnly shown');
        P.LabelCtl.SetValue('Draft');
        P.Close();
        Assert.AreEqual('1:one,2:Draft,', Rows(), 'DlgFilterOnly stored');
    end;
}
