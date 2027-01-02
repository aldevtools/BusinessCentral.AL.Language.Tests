// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: own objects 87240-87245 (ETA Kind Sp, ETA Kind Empty, ETA Row, ETA Worksheet, ETA List, ETA Tests)
// Probe: from al-runner issues 8230 and 6924 (an outside reporter's suite). FilterFactsTests.al measured the text atoms on Enums whose values
//   all have a non-blank caption; this file adds Enums with a blank member, and "=" before another caption.
// Area: TestPage.Filter.SetFilter on an Enum field, then GetFilter and a walk with First()/Next(), on a Worksheet over a temporary table
//   (filled by an action) and a List over the database table.
// Rows: 8, value (Id - 1) mod 4: ids 1,5 have the blank member, 2,6 Open, 3,7 Released, 4,8 Pending Approval.
// local object: the blank captions (a space, and empty) and the page shapes are what the test checks.

enum 87240 "ETA Kind Sp"
{
    value(0; " ") { Caption = ' '; }
    value(1; Open) { Caption = 'Open'; }
    value(2; Released) { Caption = 'Released'; }
    value(3; Pending) { Caption = 'Pending Approval'; }
}

enum 87241 "ETA Kind Empty"
{
    value(0; " ") { Caption = ''; }
    value(1; Open) { Caption = 'Open'; }
    value(2; Released) { Caption = 'Released'; }
    value(3; Pending) { Caption = 'Pending Approval'; }
}

table 87242 "ETA Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; EB; Enum "ETA Kind Sp") { }
        field(3; EC; Enum "ETA Kind Empty") { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    procedure Fill()
    var
        I: Integer;
    begin
        Rec.Reset();
        Rec.DeleteAll();
        for I := 1 to 8 do begin
            Rec.Init();
            Rec.Id := I;
            Rec.EB := "ETA Kind Sp".FromInteger((I - 1) mod 4);
            Rec.EC := "ETA Kind Empty".FromInteger((I - 1) mod 4);
            Rec.Insert();
        end;
    end;
}

page 87243 "ETA Worksheet"
{
    PageType = Worksheet;
    SourceTable = "ETA Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(EBCtl; Rec.EB) { ApplicationArea = All; }
                field(ECCtl; Rec.EC) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(FillRows)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Fill();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 87244 "ETA List"
{
    PageType = List;
    SourceTable = "ETA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(EBCtl; Rec.EB) { ApplicationArea = All; }
                field(ECCtl; Rec.EC) { ApplicationArea = All; }
            }
        }
    }
}

codeunit 87245 "ETA Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure WS_EB_Space()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EB, ' ');
        Assert.AreEqual(''' ''', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('1,5', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EB_Empty()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EB, '');
        Assert.AreEqual('', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('1,2,3,4,5,6,7,8', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EB_Bar()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EB, '|');
        Assert.AreEqual('', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('1,2,3,4,5,6,7,8', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EB_SpaceBarCaption()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EB, ' |Released');
        Assert.AreEqual(''' ''|Released', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('1,3,5,7', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EB_CaptionBar()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EB, 'Released|');
        Assert.AreEqual('Released', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('3,7', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EB_QuotedBarCaption()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EB, '''''|Released');
        Assert.AreEqual('Released', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('3,7', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EB_EqCaption()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EB, '=Released');
        Assert.AreEqual('', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('1,2,3,4,5,6,7,8', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EB_NeCaption()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EB, '<>Released');
        Assert.AreEqual('<>2', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('1,2,4,5,6,8', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EB_ThreeAtoms()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EB, 'Released| |Open');
        Assert.AreEqual('Released|'' ''|Open', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('1,2,3,5,6,7', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EB_NeQuoted()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EB, '<>''''');
        Assert.AreEqual('<>0', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('2,3,4,6,7,8', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EC_Empty()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EC, '');
        Assert.AreEqual('', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('1,2,3,4,5,6,7,8', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EC_Space()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EC, ' ');
        Assert.AreEqual('', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('1,2,3,4,5,6,7,8', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EC_Bar()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EC, '|');
        Assert.AreEqual('|', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('1,5', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EC_TwoBars()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EC, '||');
        Assert.AreEqual('||', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('1,5', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EC_CaptionBar()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EC, 'Released|');
        Assert.AreEqual('Released|', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('1,3,5,7', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EC_BarCaption()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EC, '|Released');
        Assert.AreEqual('|Released', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('1,3,5,7', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EC_SpaceBarCaption()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EC, ' |Released');
        Assert.AreEqual('Released', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('3,7', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EC_SpacedBar()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EC, ' | Released');
        Assert.AreEqual('', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('1,2,3,4,5,6,7,8', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EC_EqCaptionBar()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EC, '=Released|');
        Assert.AreEqual('', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('1,5', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EC_QuotedBarCaption()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EC, '''''|Released');
        Assert.AreEqual('Released', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('3,7', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EC_NeCaption()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EC, '<>Released');
        Assert.AreEqual('<>2', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('1,2,4,5,6,8', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EB_EqOtherCaption()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EB, '=Open');
        Assert.AreEqual('', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('1,2,3,4,5,6,7,8', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EB_EqSpacedCaption()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EB, '=Pending Approval');
        Assert.AreEqual('', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('1,2,3,4,5,6,7,8', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure WS_EB_CaptionBarEq()
    var
        P: TestPage "ETA Worksheet";
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
        P.Filter.SetFilter(EB, 'Open|=Released');
        Assert.AreEqual('Open', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('2,6', WalkWS(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EB_Space()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EB, ' ');
        Assert.AreEqual(''' ''', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('1,5', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EB_Empty()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EB, '');
        Assert.AreEqual('', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('1,2,3,4,5,6,7,8', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EB_Bar()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EB, '|');
        Assert.AreEqual('', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('1,2,3,4,5,6,7,8', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EB_SpaceBarCaption()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EB, ' |Released');
        Assert.AreEqual(''' ''|Released', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('1,3,5,7', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EB_CaptionBar()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EB, 'Released|');
        Assert.AreEqual('Released', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('3,7', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EB_QuotedBarCaption()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EB, '''''|Released');
        Assert.AreEqual('Released', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('3,7', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EB_EqCaption()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EB, '=Released');
        Assert.AreEqual('', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('1,2,3,4,5,6,7,8', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EB_NeCaption()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EB, '<>Released');
        Assert.AreEqual('<>2', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('1,2,4,5,6,8', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EB_ThreeAtoms()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EB, 'Released| |Open');
        Assert.AreEqual('Released|'' ''|Open', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('1,2,3,5,6,7', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EB_NeQuoted()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EB, '<>''''');
        Assert.AreEqual('<>0', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('2,3,4,6,7,8', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EC_Empty()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EC, '');
        Assert.AreEqual('', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('1,2,3,4,5,6,7,8', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EC_Space()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EC, ' ');
        Assert.AreEqual('', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('1,2,3,4,5,6,7,8', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EC_Bar()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EC, '|');
        Assert.AreEqual('|', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('1,5', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EC_TwoBars()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EC, '||');
        Assert.AreEqual('||', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('1,5', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EC_CaptionBar()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EC, 'Released|');
        Assert.AreEqual('Released|', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('1,3,5,7', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EC_BarCaption()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EC, '|Released');
        Assert.AreEqual('|Released', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('1,3,5,7', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EC_SpaceBarCaption()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EC, ' |Released');
        Assert.AreEqual('Released', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('3,7', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EC_SpacedBar()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EC, ' | Released');
        Assert.AreEqual('', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('1,2,3,4,5,6,7,8', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EC_EqCaptionBar()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EC, '=Released|');
        Assert.AreEqual('', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('1,5', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EC_QuotedBarCaption()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EC, '''''|Released');
        Assert.AreEqual('Released', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('3,7', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EC_NeCaption()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EC, '<>Released');
        Assert.AreEqual('<>2', P.Filter.GetFilter(EC), 'GetFilter');
        Assert.AreEqual('1,2,4,5,6,8', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EB_EqOtherCaption()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EB, '=Open');
        Assert.AreEqual('', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('1,2,3,4,5,6,7,8', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EB_EqSpacedCaption()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EB, '=Pending Approval');
        Assert.AreEqual('', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('1,2,3,4,5,6,7,8', WalkLD(P), 'rows');
        P.Close();
    end;

    [Test]
    procedure LD_EB_CaptionBarEq()
    var
        P: TestPage "ETA List";
    begin
        Initialize();
        P.OpenEdit();
        P.Filter.SetFilter(EB, 'Open|=Released');
        Assert.AreEqual('Open', P.Filter.GetFilter(EB), 'GetFilter');
        Assert.AreEqual('2,6', WalkLD(P), 'rows');
        P.Close();
    end;

    local procedure Initialize()
    var
        Row: Record "ETA Row";
    begin
        Row.Fill();
        Commit();
    end;

    local procedure WalkWS(var P: TestPage "ETA Worksheet") Ids: Text
    begin
        if P.First() then
            repeat
                if P.IdCtl.AsInteger() <> 0 then begin
                    if Ids <> '' then
                        Ids += ',';
                    Ids += P.IdCtl.Value();
                end;
            until not P.Next();
    end;

    local procedure WalkLD(var P: TestPage "ETA List") Ids: Text
    begin
        if P.First() then
            repeat
                if P.IdCtl.AsInteger() <> 0 then begin
                    if Ids <> '' then
                        Ids += ',';
                    Ids += P.IdCtl.Value();
                end;
            until not P.Next();
    end;
}
