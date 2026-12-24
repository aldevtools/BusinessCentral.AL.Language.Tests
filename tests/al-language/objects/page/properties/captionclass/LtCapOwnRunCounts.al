// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own objects of this file
// Four CaptionClass expressions: how often they run at a page open, as empty-record runs / row runs.
// Each assert names its cell. A cell is one shape with its own table, page or CaptionClass text, so that the
// session's caption cache of one cell does not answer another.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// BC versions: 27.0+

codeunit 97846 "LT OE Log"
{
    SingleInstance = true;
    var EmptyRuns: Integer; RowRuns: Integer;
    procedure Hit(RowId: Integer) begin if RowId = 0 then EmptyRuns += 1 else RowRuns += 1; end;
    procedure Take() Result: Text
    begin
        Result := Format(EmptyRuns) + '/' + Format(RowRuns);
        EmptyRuns := 0;
        RowRuns := 0;
    end;
}

table 97854 "LT OE Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Integer) { }
        field(10; A; Decimal) { CaptionClass = ACc(); }
        field(11; B; Decimal) { CaptionClass = BCc(); }
        field(12; C; Code[20]) { CaptionClass = CCc(); }
        field(13; D; Text[50]) { CaptionClass = DCc(); }
    }
    keys { key(PK; Id) { } }
    var Log: Codeunit "LT OE Log";
    local procedure ACc(): Text begin Log.Hit(Id); exit('3,A'); end;
    local procedure BCc(): Text
    begin
        Log.Hit(Id);
        if Id = 777 then Message('row message');
        if Id = 778 then if Confirm('row confirm?') then;
        if Id = 779 then Error('row error');
        exit('3,B');
    end;
    local procedure CCc(): Text begin Log.Hit(Id); exit('3,C'); end;
    local procedure DCc(): Text begin Log.Hit(Id); exit('3,D'); end;
}

page 97857 "LT OE Card" { PageType = Card; SourceTable = "LT OE Row"; UsageCategory = None; layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } field(A; Rec.A) { ApplicationArea = All; } field(B; Rec.B) { ApplicationArea = All; } field(C; Rec.C) { ApplicationArea = All; } field(D; Rec.D) { ApplicationArea = All; } } } }

page 97858 "LT OE Group Card" { PageType = Card; SourceTable = "LT OE Row"; UsageCategory = None; layout { area(Content) { group(G) { field(Id; Rec.Id) { ApplicationArea = All; } field(A; Rec.A) { ApplicationArea = All; } field(B; Rec.B) { ApplicationArea = All; } field(C; Rec.C) { ApplicationArea = All; } field(D; Rec.D) { ApplicationArea = All; } } } } }

page 97859 "LT OE Trigger Card"
{
    PageType = Card; SourceTable = "LT OE Row"; UsageCategory = None;
    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } field(A; Rec.A) { ApplicationArea = All; } field(B; Rec.B) { ApplicationArea = All; } field(C; Rec.C) { ApplicationArea = All; } field(D; Rec.D) { ApplicationArea = All; } } }
    trigger OnOpenPage() begin Rec.SetFilter(Id, '<>0'); end;
}

page 97860 "LT OE RdOnly Card" { PageType = Card; SourceTable = "LT OE Row"; UsageCategory = None; Editable = false; layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } field(A; Rec.A) { ApplicationArea = All; } field(B; Rec.B) { ApplicationArea = All; } field(C; Rec.C) { ApplicationArea = All; } field(D; Rec.D) { ApplicationArea = All; } } } }

page 97861 "LT OE Cues" { PageType = CardPart; SourceTable = "LT OE Row"; layout { area(Content) { cuegroup(Cues) { field(A; Rec.A) { ApplicationArea = All; } } } } }

page 97862 "LT OE Plain Part" { PageType = CardPart; SourceTable = "LT OE Row"; layout { area(Content) { field(A; Rec.A) { ApplicationArea = All; } } } }

page 97863 "LT OE Card 2" { PageType = Card; SourceTable = "LT OE Row"; UsageCategory = None; InsertAllowed = false; layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } field(A; Rec.A) { ApplicationArea = All; } field(B; Rec.B) { ApplicationArea = All; } field(C; Rec.C) { ApplicationArea = All; } field(D; Rec.D) { ApplicationArea = All; } } } }

page 97864 "LT OE Card 3" { PageType = Card; SourceTable = "LT OE Row"; UsageCategory = None; SourceTableView = where(Id = const(5)); layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } field(A; Rec.A) { ApplicationArea = All; } field(B; Rec.B) { ApplicationArea = All; } field(C; Rec.C) { ApplicationArea = All; } field(D; Rec.D) { ApplicationArea = All; } } } }

page 97865 "LT OE Card 4" { PageType = Card; SourceTable = "LT OE Row"; UsageCategory = None; DelayedInsert = true; layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } field(A; Rec.A) { ApplicationArea = All; } field(B; Rec.B) { ApplicationArea = All; } field(C; Rec.C) { ApplicationArea = All; } field(D; Rec.D) { ApplicationArea = All; } } } }

codeunit 97849 "LT CapOwn Run Counts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure SixExpressions_Open_RunsWithARow()
    begin
        Assert.AreEqual('44/4', DelChr(Six_PinnedCard(), '>', ' '), 'Six_PinnedCard');
        Assert.AreEqual('48/4', DelChr(Six_TrappedPageRun(), '>', ' '), 'Six_TrappedPageRun');
        Assert.AreEqual('52/0', DelChr(Six_EmptyTable(), '>', ' '), 'Six_EmptyTable');
        Assert.AreEqual('44/4', DelChr(Six_OpenView(), '>', ' '), 'Six_OpenView');
        Assert.AreEqual('44/4', DelChr(Six_GroupCard(), '>', ' '), 'Six_GroupCard');
        Assert.AreEqual('44/4', DelChr(Six_TriggerCard(), '>', ' '), 'Six_TriggerCard');
        Assert.AreEqual('44/4', DelChr(Six_ReadOnlyCard(), '>', ' '), 'Six_ReadOnlyCard');
        Assert.AreEqual('24/1', DelChr(Six_PinnedCues(), '>', ' '), 'Six_PinnedCues');
        Assert.AreEqual('24/1', DelChr(Six_PlainPart(), '>', ' '), 'Six_PlainPart');
        GlobalLanguage(1033);
    end;

    [Test]
    procedure SixExpressions_Open_RunsOverAnEmptyTable()
    begin
        Assert.AreEqual('52/0', DelChr(SixE_PinnedCard(), '>', ' '), 'SixE_PinnedCard');
        Assert.AreEqual('56/0', DelChr(SixE_TrappedPageRun(), '>', ' '), 'SixE_TrappedPageRun');
        Assert.AreEqual('48/0', DelChr(SixE_OpenView(), '>', ' '), 'SixE_OpenView');
        Assert.AreEqual('52/0', DelChr(SixE_GroupCard(), '>', ' '), 'SixE_GroupCard');
        Assert.AreEqual('52/0', DelChr(SixE_TriggerCard(), '>', ' '), 'SixE_TriggerCard');
        Assert.AreEqual('48/0', DelChr(SixE_ReadOnlyCard(), '>', ' '), 'SixE_ReadOnlyCard');
        Assert.AreEqual('25/0', DelChr(SixE_PinnedCues(), '>', ' '), 'SixE_PinnedCues');
        Assert.AreEqual('25/0', DelChr(SixE_PlainPart(), '>', ' '), 'SixE_PlainPart');
        Assert.AreEqual('52/0', DelChr(SixE_InsertNo_E(), '>', ' '), 'SixE_InsertNo_E');
        Assert.AreEqual('48/4', DelChr(SixE_FilterNone_E(), '>', ' '), 'SixE_FilterNone_E');
        Assert.AreEqual('52/0', DelChr(SixE_Delayed_E(), '>', ' '), 'SixE_Delayed_E');
        Assert.AreEqual('48/0', DelChr(SixE_InsertNo_V(), '>', ' '), 'SixE_InsertNo_V');
        Assert.AreEqual('48/0', DelChr(SixE_FilterNone_V(), '>', ' '), 'SixE_FilterNone_V');
        Assert.AreEqual('48/0', DelChr(SixE_Delayed_V(), '>', ' '), 'SixE_Delayed_V');
        GlobalLanguage(1033);
    end;

    local procedure Seed_Six_PinnedCard(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure Six_PinnedCard(): Text
    var
        P: TestPage "LT OE Card";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_Six_PinnedCard(1); Log.Take();
        P.OpenEdit();
        Got := Log.Take();
        P.Close();
        exit(Got);
    end;

    local procedure Seed_Six_TrappedPageRun(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure Six_TrappedPageRun(): Text
    var
        P: TestPage "LT OE Card";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_Six_TrappedPageRun(1); Log.Take();
        P.Trap();
        Page.Run(Page::"LT OE Card");
        Got := Log.Take();
        P.Close();
        exit(Got);
    end;

    local procedure Seed_Six_EmptyTable(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure Six_EmptyTable(): Text
    var
        P: TestPage "LT OE Card";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_Six_EmptyTable(0); Log.Take();
        P.OpenEdit();
        Got := Log.Take();
        P.Close();
        exit(Got);
    end;

    local procedure Seed_Six_OpenView(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure Six_OpenView(): Text
    var
        P: TestPage "LT OE Card";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_Six_OpenView(1); Log.Take();
        P.OpenView();
        Got := Log.Take();
        P.Close();
        exit(Got);
    end;

    local procedure Seed_Six_GroupCard(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure Six_GroupCard(): Text
    var
        P: TestPage "LT OE Group Card";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_Six_GroupCard(1); Log.Take();
        P.OpenEdit();
        Got := Log.Take();
        P.Close();
        exit(Got);
    end;

    local procedure Seed_Six_TriggerCard(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure Six_TriggerCard(): Text
    var
        P: TestPage "LT OE Trigger Card";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_Six_TriggerCard(1); Log.Take();
        P.OpenEdit();
        Got := Log.Take();
        P.Close();
        exit(Got);
    end;

    local procedure Seed_Six_ReadOnlyCard(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure Six_ReadOnlyCard(): Text
    var
        P: TestPage "LT OE RdOnly Card";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_Six_ReadOnlyCard(1); Log.Take();
        P.OpenEdit();
        Got := Log.Take();
        P.Close();
        exit(Got);
    end;

    local procedure Seed_Six_PinnedCues(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure Six_PinnedCues(): Text
    var
        P: TestPage "LT OE Cues";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_Six_PinnedCues(1); Log.Take();
        P.OpenView();
        Got := Log.Take();
        P.Close();
        exit(Got);
    end;

    local procedure Seed_Six_PlainPart(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure Six_PlainPart(): Text
    var
        P: TestPage "LT OE Plain Part";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_Six_PlainPart(1); Log.Take();
        P.OpenView();
        Got := Log.Take();
        P.Close();
        exit(Got);
    end;

    local procedure Seed_SixE_PinnedCard(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure SixE_PinnedCard(): Text
    var
        P: TestPage "LT OE Card";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_SixE_PinnedCard(0); Log.Take();
        P.OpenEdit();
        Got := StrSubstNo('%1', Log.Take());
        P.Close();
        exit(Got);
    end;

    local procedure Seed_SixE_TrappedPageRun(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure SixE_TrappedPageRun(): Text
    var
        P: TestPage "LT OE Card";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_SixE_TrappedPageRun(0); Log.Take();
        P.Trap();
        Page.Run(Page::"LT OE Card");
        Got := StrSubstNo('%1', Log.Take());
        P.Close();
        exit(Got);
    end;

    local procedure Seed_SixE_OpenView(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure SixE_OpenView(): Text
    var
        P: TestPage "LT OE Card";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_SixE_OpenView(0); Log.Take();
        P.OpenView();
        Got := StrSubstNo('%1', Log.Take());
        P.Close();
        exit(Got);
    end;

    local procedure Seed_SixE_GroupCard(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure SixE_GroupCard(): Text
    var
        P: TestPage "LT OE Group Card";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_SixE_GroupCard(0); Log.Take();
        P.OpenEdit();
        Got := StrSubstNo('%1', Log.Take());
        P.Close();
        exit(Got);
    end;

    local procedure Seed_SixE_TriggerCard(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure SixE_TriggerCard(): Text
    var
        P: TestPage "LT OE Trigger Card";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_SixE_TriggerCard(0); Log.Take();
        P.OpenEdit();
        Got := StrSubstNo('%1', Log.Take());
        P.Close();
        exit(Got);
    end;

    local procedure Seed_SixE_ReadOnlyCard(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure SixE_ReadOnlyCard(): Text
    var
        P: TestPage "LT OE RdOnly Card";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_SixE_ReadOnlyCard(0); Log.Take();
        P.OpenEdit();
        Got := StrSubstNo('%1', Log.Take());
        P.Close();
        exit(Got);
    end;

    local procedure Seed_SixE_PinnedCues(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure SixE_PinnedCues(): Text
    var
        P: TestPage "LT OE Cues";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_SixE_PinnedCues(0); Log.Take();
        P.OpenView();
        Got := StrSubstNo('%1', Log.Take());
        P.Close();
        exit(Got);
    end;

    local procedure Seed_SixE_PlainPart(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure SixE_PlainPart(): Text
    var
        P: TestPage "LT OE Plain Part";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_SixE_PlainPart(0); Log.Take();
        P.OpenView();
        Got := StrSubstNo('%1', Log.Take());
        P.Close();
        exit(Got);
    end;

    local procedure Seed_SixE_InsertNo_E(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure SixE_InsertNo_E(): Text
    var
        P: TestPage "LT OE Card 2";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_SixE_InsertNo_E(0); Log.Take();
        P.OpenEdit();
        Got := StrSubstNo('%1', Log.Take());
        P.Close();
        exit(Got);
    end;

    local procedure Seed_SixE_FilterNone_E(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure SixE_FilterNone_E(): Text
    var
        P: TestPage "LT OE Card 3";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_SixE_FilterNone_E(1); Log.Take();
        P.OpenEdit();
        Got := StrSubstNo('%1', Log.Take());
        P.Close();
        exit(Got);
    end;

    local procedure Seed_SixE_Delayed_E(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure SixE_Delayed_E(): Text
    var
        P: TestPage "LT OE Card 4";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_SixE_Delayed_E(0); Log.Take();
        P.OpenEdit();
        Got := StrSubstNo('%1', Log.Take());
        P.Close();
        exit(Got);
    end;

    local procedure Seed_SixE_InsertNo_V(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure SixE_InsertNo_V(): Text
    var
        P: TestPage "LT OE Card 2";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_SixE_InsertNo_V(0); Log.Take();
        P.OpenView();
        Got := StrSubstNo('%1', Log.Take());
        P.Close();
        exit(Got);
    end;

    local procedure Seed_SixE_FilterNone_V(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure SixE_FilterNone_V(): Text
    var
        P: TestPage "LT OE Card 3";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_SixE_FilterNone_V(1); Log.Take();
        P.OpenView();
        Got := StrSubstNo('%1', Log.Take());
        P.Close();
        exit(Got);
    end;

    local procedure Seed_SixE_Delayed_V(RowId: Integer)
    var R: Record "LT OE Row";
    begin
        R.DeleteAll();
        if RowId = 0 then exit;
        R.Id := RowId;
        R.Insert();
    end;

    local procedure SixE_Delayed_V(): Text
    var
        P: TestPage "LT OE Card 4";
        Got: Text;
        Log: Codeunit "LT OE Log";
    begin
        GlobalLanguage(1033);
        Seed_SixE_Delayed_V(0); Log.Take();
        P.OpenView();
        Got := StrSubstNo('%1', Log.Take());
        P.Close();
        exit(Got);
    end;
}
