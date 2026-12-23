// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-opennew-method
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the NavigatePages under test (source table kind, properties, subscriber and part are what each row measures).
// Probe (al-runner issue 10776): OpenNew of a NavigatePage whose OnOpenPage inserted one row into a temporary source.
// Each row is one Assert: pe = TestPage.Editable, ce = Editable of the Label field, v = its value, set = the value after
// SetValue, log = the table subscriber events of each step (open | SetValue | Close). Measured on BC 28.5.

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

table 75009 "PAG OMn Sub"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Guid) { } field(2; Label; Text[30]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 75003 "PAG OMn Subs"
{
    SingleInstance = true;
    var L: Text;

    procedure Take(): Text
    var T: Text;
    begin
        T := L;
        L := '';
        exit(T);
    end;

    [EventSubscriber(ObjectType::Table, Database::"PAG OMn Sub", 'OnAfterInsertEvent', '', false, false)]
    local procedure Ins(var Rec: Record "PAG OMn Sub"; RunTrigger: Boolean) begin L += 'ins;'; end;

    [EventSubscriber(ObjectType::Table, Database::"PAG OMn Sub", 'OnAfterModifyEvent', '', false, false)]
    local procedure Mod(var Rec: Record "PAG OMn Sub"; var xRec: Record "PAG OMn Sub"; RunTrigger: Boolean) begin L += 'mod;'; end;
}

page 75130 "PAG OMn PartCard"
{
    PageType = CardPart;
    SourceTable = "PAG OMn Row";
    layout { area(Content) { field(Label; Rec.Label) { ApplicationArea = All; } } }
}

page 75131 "PAG OMn Sub"
{
    PageType = NavigatePage;
    SourceTable = "PAG OMn Sub";
    SourceTableTemporary = true;
    layout { area(Content) { field(Label; Rec.Label) { ApplicationArea = All; } } }
    trigger OnOpenPage() begin Rec.Init(); Rec.Insert(); end;
}

page 75132 "PAG OMn TT"
{
    PageType = NavigatePage;
    SourceTable = "PAG OMn TT";
    layout { area(Content) { field(Label; Rec.Label) { ApplicationArea = All; } } }
    trigger OnOpenPage() begin Rec.Init(); Rec.Insert(); end;
}

page 75133 "PAG OMn Val"
{
    PageType = NavigatePage;
    SourceTable = "PAG OMn Row";
    SourceTableTemporary = true;
    layout { area(Content) { field(Label; Rec.Label) { ApplicationArea = All; } } }
    trigger OnOpenPage() begin Rec.Init(); Rec.Id := CreateGuid(); Rec.Label := 'X'; Rec.Insert(); end;
}

page 75134 "PAG OMn Part"
{
    PageType = NavigatePage;
    SourceTable = "PAG OMn Row";
    SourceTableTemporary = true;
    layout { area(Content) { field(Label; Rec.Label) { ApplicationArea = All; } part(Sub; "PAG OMn PartCard") { ApplicationArea = All; } } }
    trigger OnOpenPage() begin Rec.Init(); Rec.Insert(); end;
}

page 75135 "PAG OMn NoIns"
{
    PageType = NavigatePage;
    SourceTable = "PAG OMn Row";
    SourceTableTemporary = true; InsertAllowed = false;
    layout { area(Content) { field(Label; Rec.Label) { ApplicationArea = All; } } }
    trigger OnOpenPage() begin Rec.Init(); Rec.Insert(); end;
}

page 75136 "PAG OMn NoEdit"
{
    PageType = NavigatePage;
    SourceTable = "PAG OMn Row";
    SourceTableTemporary = true; Editable = false;
    layout { area(Content) { field(Label; Rec.Label) { ApplicationArea = All; } } }
    trigger OnOpenPage() begin Rec.Init(); Rec.Insert(); end;
}

page 75137 "PAG OMn NoMod"
{
    PageType = NavigatePage;
    SourceTable = "PAG OMn Row";
    SourceTableTemporary = true; ModifyAllowed = false;
    layout { area(Content) { field(Label; Rec.Label) { ApplicationArea = All; } } }
    trigger OnOpenPage() begin Rec.Init(); Rec.Insert(); end;
}

codeunit 75004 "PAG OMn NavigatePageRow"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        Subs: Codeunit "PAG OMn Subs";
        Saw: Text;

    [Test]
    procedure OpenNew_NavigatePage_OneInsertedTemporaryRow()
    begin
        Row_Sub();
        Row_TT();
        Row_Val();
        Row_Part();
        Row_NoIns();
        Row_NoEdit();
        Row_NoMod();
    end;

    local procedure Row_Sub()
    var P: TestPage "PAG OMn Sub";
    begin
        Saw := '';
        Subs.Take();
        P.OpenNew();
        S('pe', P.Editable()); S('ce', P.Label.Editable()); S('v', P.Label.Value()); S('open', Subs.Take());
        P.Label.SetValue('Draft'); S('set', P.Label.Value()); S('onset', Subs.Take());
        P.Close(); S('close', Subs.Take());
        Assert.AreEqual('pe=Yes;ce=Yes;v=;open=ins;;set=Draft;onset=;close=mod;;', Saw, 'Sub');
    end;

    local procedure Row_TT()
    var P: TestPage "PAG OMn TT";
    begin
        Saw := '';
        Subs.Take();
        P.OpenNew();
        S('pe', P.Editable()); S('ce', P.Label.Editable()); S('v', P.Label.Value()); S('open', Subs.Take());
        P.Label.SetValue('Draft'); S('set', P.Label.Value()); S('onset', Subs.Take());
        P.Close(); S('close', Subs.Take());
        Assert.AreEqual('pe=Yes;ce=Yes;v=;open=;set=Draft;onset=;close=;', Saw, 'TT');
    end;

    local procedure Row_Val()
    var P: TestPage "PAG OMn Val";
    begin
        Saw := '';
        Subs.Take();
        P.OpenNew();
        S('pe', P.Editable()); S('ce', P.Label.Editable()); S('v', P.Label.Value()); S('open', Subs.Take());
        P.Label.SetValue('Draft'); S('set', P.Label.Value()); S('onset', Subs.Take());
        P.Close(); S('close', Subs.Take());
        Assert.AreEqual('pe=Yes;ce=Yes;v=X;open=;set=Draft;onset=;close=;', Saw, 'Val');
    end;

    local procedure Row_Part()
    var P: TestPage "PAG OMn Part";
    begin
        Saw := '';
        Subs.Take();
        P.OpenNew();
        S('pe', P.Editable()); S('ce', P.Label.Editable()); S('v', P.Label.Value()); S('open', Subs.Take());
        P.Label.SetValue('Draft'); S('set', P.Label.Value()); S('onset', Subs.Take());
        P.Close(); S('close', Subs.Take());
        Assert.AreEqual('pe=Yes;ce=Yes;v=;open=;set=Draft;onset=;close=;', Saw, 'Part');
    end;

    local procedure Row_NoIns()
    var P: TestPage "PAG OMn NoIns";
    begin
        Saw := '';
        Subs.Take();
        P.OpenNew();
        S('pe', P.Editable()); S('ce', P.Label.Editable()); S('v', P.Label.Value()); S('open', Subs.Take());
        P.Label.SetValue('Draft'); S('set', P.Label.Value()); S('onset', Subs.Take());
        P.Close(); S('close', Subs.Take());
        Assert.AreEqual('pe=Yes;ce=Yes;v=;open=;set=Draft;onset=;close=;', Saw, 'NoIns');
    end;

    local procedure Row_NoEdit()
    var P: TestPage "PAG OMn NoEdit";
    begin
        Saw := '';
        Subs.Take();
        P.OpenNew();
        S('pe', P.Editable()); S('ce', P.Label.Editable()); S('v', P.Label.Value()); S('open', Subs.Take());
        P.Label.SetValue('Draft'); S('set', P.Label.Value()); S('onset', Subs.Take());
        P.Close(); S('close', Subs.Take());
        Assert.AreEqual('pe=No;ce=No;v=;open=;set=Draft;onset=;close=;', Saw, 'NoEdit');
    end;

    local procedure Row_NoMod()
    var P: TestPage "PAG OMn NoMod";
    begin
        Saw := '';
        P.OpenNew();
        S('pe', P.Editable()); S('ce', P.Label.Editable()); S('v', P.Label.Value());
        Assert.AreEqual('pe=Yes;ce=No;v=;', Saw, 'NoMod open');
        // SetValue succeeds on the non-editable control; the Close that follows raises.
        P.Label.SetValue('Draft');
        Assert.AreEqual('Draft', P.Label.Value(), 'NoMod set');
        asserterror P.Close();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    local procedure S(What: Text; Value: Variant)
    begin
        Saw += What + '=' + Format(Value) + ';';
    end;
}
