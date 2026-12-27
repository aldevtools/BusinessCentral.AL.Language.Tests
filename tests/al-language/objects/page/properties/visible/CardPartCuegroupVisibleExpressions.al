// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-visible-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); this file defines the table, pages and test codeunit (objects 57970..57973)
// local object: the Visible expressions of the cue fields are what the tests vary
// Probe (runner pull request 10794, page shapes it left unmeasured; pages/cue-visible/Y65CueVisible.al has the activity pages): the
//   Visible of fields in a cuegroup of a CardPart and of a Card, bound to Rec.Num > 0, not (Rec.Num = 0), a Boolean field of Rec,
//   not that field, that field = true, a page variable set in OnAfterGetRecord, and true; and of two fields in a plain group of the
//   CardPart. Two rows (Num 1 and Flag true; Num 0 and Flag false). Read: Visible() of every field right after OpenEdit or OpenView,
//   after GoToRecord to the second row and after GoToRecord back to the first.
// BC versions: 27, 28, 29
table 57970 "PSP CV Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Num; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys
    {
        key(PK; Id) { }
    }
}

page 57971 "PSP CV Part"
{
    PageType = CardPart;
    SourceTable = "PSP CV Row";

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(Compare; Rec.Num) { ApplicationArea = All; Visible = Rec.Num > 0; }
                field(Negated; Rec.Num) { ApplicationArea = All; Visible = not (Rec.Num = 0); }
                field(FlagOnly; Rec.Num) { ApplicationArea = All; Visible = Rec.Flag; }
                field(NotFlag; Rec.Num) { ApplicationArea = All; Visible = not Rec.Flag; }
                field(FlagEq; Rec.Num) { ApplicationArea = All; Visible = Rec.Flag = true; }
                field(GlobalVar; Rec.Num) { ApplicationArea = All; Visible = Gv; }
                field(Always; Rec.Num) { ApplicationArea = All; Visible = true; }
            }
            group(Plain)
            {
                field(InGroup; Rec.Num) { ApplicationArea = All; Visible = Rec.Num > 0; }
                field(InGroupFlag; Rec.Num) { ApplicationArea = All; Visible = Rec.Flag; }
            }
        }
    }

    var
        Gv: Boolean;

    trigger OnAfterGetRecord()
    begin
        Gv := Rec.Num > 0;
    end;
}

page 57972 "PSP CV Card"
{
    PageType = Card;
    SourceTable = "PSP CV Row";

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(Compare; Rec.Num) { ApplicationArea = All; Visible = Rec.Num > 0; }
                field(Negated; Rec.Num) { ApplicationArea = All; Visible = not (Rec.Num = 0); }
                field(FlagOnly; Rec.Num) { ApplicationArea = All; Visible = Rec.Flag; }
                field(NotFlag; Rec.Num) { ApplicationArea = All; Visible = not Rec.Flag; }
                field(FlagEq; Rec.Num) { ApplicationArea = All; Visible = Rec.Flag = true; }
                field(GlobalVar; Rec.Num) { ApplicationArea = All; Visible = Gv; }
                field(Always; Rec.Num) { ApplicationArea = All; Visible = true; }
            }
        }
    }

    var
        Gv: Boolean;

    trigger OnAfterGetRecord()
    begin
        Gv := Rec.Num > 0;
    end;
}

codeunit 57973 "PSP CV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Rows()
    var
        R: Record "PSP CV Row";
    begin
        R.DeleteAll();
        R.Id := 1;
        R.Num := 1;
        R.Flag := true;
        R.Insert();
        R.Id := 2;
        R.Num := 0;
        R.Flag := false;
        R.Insert();
    end;

    local procedure Seen(V: Boolean): Text
    begin
        if V then
            exit('T');
        exit('F');
    end;

    [Test]
    procedure Part_OpenEdit_VisibleByRow()
    var
        O: Codeunit "Probe Observer";
        R: Record "PSP CV Row";
        P: TestPage "PSP CV Part";
    begin
        Rows();
        P.OpenEdit();
        O.Observe('open_Compare', Seen(P.Compare.Visible()));
        O.Observe('open_Negated', Seen(P.Negated.Visible()));
        O.Observe('open_FlagOnly', Seen(P.FlagOnly.Visible()));
        O.Observe('open_NotFlag', Seen(P.NotFlag.Visible()));
        O.Observe('open_FlagEq', Seen(P.FlagEq.Visible()));
        O.Observe('open_GlobalVar', Seen(P.GlobalVar.Visible()));
        O.Observe('open_Always', Seen(P.Always.Visible()));
        O.Observe('open_InGroup', Seen(P.InGroup.Visible()));
        O.Observe('open_InGroupFlag', Seen(P.InGroupFlag.Visible()));
        R.Get(2);
        P.GoToRecord(R);
        O.Observe('row2_Compare', Seen(P.Compare.Visible()));
        O.Observe('row2_Negated', Seen(P.Negated.Visible()));
        O.Observe('row2_FlagOnly', Seen(P.FlagOnly.Visible()));
        O.Observe('row2_NotFlag', Seen(P.NotFlag.Visible()));
        O.Observe('row2_FlagEq', Seen(P.FlagEq.Visible()));
        O.Observe('row2_GlobalVar', Seen(P.GlobalVar.Visible()));
        O.Observe('row2_Always', Seen(P.Always.Visible()));
        O.Observe('row2_InGroup', Seen(P.InGroup.Visible()));
        O.Observe('row2_InGroupFlag', Seen(P.InGroupFlag.Visible()));
        R.Get(1);
        P.GoToRecord(R);
        O.Observe('row1_Compare', Seen(P.Compare.Visible()));
        O.Observe('row1_Negated', Seen(P.Negated.Visible()));
        O.Observe('row1_FlagOnly', Seen(P.FlagOnly.Visible()));
        O.Observe('row1_NotFlag', Seen(P.NotFlag.Visible()));
        O.Observe('row1_FlagEq', Seen(P.FlagEq.Visible()));
        O.Observe('row1_GlobalVar', Seen(P.GlobalVar.Visible()));
        O.Observe('row1_Always', Seen(P.Always.Visible()));
        O.Observe('row1_InGroup', Seen(P.InGroup.Visible()));
        O.Observe('row1_InGroupFlag', Seen(P.InGroupFlag.Visible()));
        P.Close();
        O.Expect('open_Compare', 'T');
        O.Expect('open_Negated', 'T');
        O.Expect('open_FlagOnly', 'T');
        O.Expect('open_NotFlag', 'F');
        O.Expect('open_FlagEq', 'T');
        O.Expect('open_GlobalVar', 'T');
        O.Expect('open_Always', 'T');
        O.Expect('open_InGroup', 'F');
        O.Expect('open_InGroupFlag', 'F');
        O.Expect('row2_Compare', 'F');
        O.Expect('row2_Negated', 'F');
        O.Expect('row2_FlagOnly', 'F');
        O.Expect('row2_NotFlag', 'T');
        O.Expect('row2_FlagEq', 'F');
        O.Expect('row2_GlobalVar', 'F');
        O.Expect('row2_Always', 'T');
        O.Expect('row2_InGroup', 'F');
        O.Expect('row2_InGroupFlag', 'F');
        O.Expect('row1_Compare', 'T');
        O.Expect('row1_Negated', 'T');
        O.Expect('row1_FlagOnly', 'T');
        O.Expect('row1_NotFlag', 'F');
        O.Expect('row1_FlagEq', 'T');
        O.Expect('row1_GlobalVar', 'T');
        O.Expect('row1_Always', 'T');
        O.Expect('row1_InGroup', 'F');
        O.Expect('row1_InGroupFlag', 'F');
        O.Verify();
    end;

    [Test]
    procedure Part_OpenView_VisibleByRow()
    var
        O: Codeunit "Probe Observer";
        R: Record "PSP CV Row";
        P: TestPage "PSP CV Part";
    begin
        Rows();
        P.OpenView();
        O.Observe('open_Compare', Seen(P.Compare.Visible()));
        O.Observe('open_Negated', Seen(P.Negated.Visible()));
        O.Observe('open_FlagOnly', Seen(P.FlagOnly.Visible()));
        O.Observe('open_NotFlag', Seen(P.NotFlag.Visible()));
        O.Observe('open_FlagEq', Seen(P.FlagEq.Visible()));
        O.Observe('open_GlobalVar', Seen(P.GlobalVar.Visible()));
        O.Observe('open_Always', Seen(P.Always.Visible()));
        O.Observe('open_InGroup', Seen(P.InGroup.Visible()));
        O.Observe('open_InGroupFlag', Seen(P.InGroupFlag.Visible()));
        R.Get(2);
        P.GoToRecord(R);
        O.Observe('row2_Compare', Seen(P.Compare.Visible()));
        O.Observe('row2_Negated', Seen(P.Negated.Visible()));
        O.Observe('row2_FlagOnly', Seen(P.FlagOnly.Visible()));
        O.Observe('row2_NotFlag', Seen(P.NotFlag.Visible()));
        O.Observe('row2_FlagEq', Seen(P.FlagEq.Visible()));
        O.Observe('row2_GlobalVar', Seen(P.GlobalVar.Visible()));
        O.Observe('row2_Always', Seen(P.Always.Visible()));
        O.Observe('row2_InGroup', Seen(P.InGroup.Visible()));
        O.Observe('row2_InGroupFlag', Seen(P.InGroupFlag.Visible()));
        R.Get(1);
        P.GoToRecord(R);
        O.Observe('row1_Compare', Seen(P.Compare.Visible()));
        O.Observe('row1_Negated', Seen(P.Negated.Visible()));
        O.Observe('row1_FlagOnly', Seen(P.FlagOnly.Visible()));
        O.Observe('row1_NotFlag', Seen(P.NotFlag.Visible()));
        O.Observe('row1_FlagEq', Seen(P.FlagEq.Visible()));
        O.Observe('row1_GlobalVar', Seen(P.GlobalVar.Visible()));
        O.Observe('row1_Always', Seen(P.Always.Visible()));
        O.Observe('row1_InGroup', Seen(P.InGroup.Visible()));
        O.Observe('row1_InGroupFlag', Seen(P.InGroupFlag.Visible()));
        P.Close();
        O.Expect('open_Compare', 'T');
        O.Expect('open_Negated', 'T');
        O.Expect('open_FlagOnly', 'T');
        O.Expect('open_NotFlag', 'F');
        O.Expect('open_FlagEq', 'T');
        O.Expect('open_GlobalVar', 'T');
        O.Expect('open_Always', 'T');
        O.Expect('open_InGroup', 'F');
        O.Expect('open_InGroupFlag', 'F');
        O.Expect('row2_Compare', 'F');
        O.Expect('row2_Negated', 'F');
        O.Expect('row2_FlagOnly', 'F');
        O.Expect('row2_NotFlag', 'T');
        O.Expect('row2_FlagEq', 'F');
        O.Expect('row2_GlobalVar', 'F');
        O.Expect('row2_Always', 'T');
        O.Expect('row2_InGroup', 'F');
        O.Expect('row2_InGroupFlag', 'F');
        O.Expect('row1_Compare', 'T');
        O.Expect('row1_Negated', 'T');
        O.Expect('row1_FlagOnly', 'T');
        O.Expect('row1_NotFlag', 'F');
        O.Expect('row1_FlagEq', 'T');
        O.Expect('row1_GlobalVar', 'T');
        O.Expect('row1_Always', 'T');
        O.Expect('row1_InGroup', 'F');
        O.Expect('row1_InGroupFlag', 'F');
        O.Verify();
    end;

    [Test]
    procedure Card_OpenEdit_VisibleByRow()
    var
        O: Codeunit "Probe Observer";
        R: Record "PSP CV Row";
        P: TestPage "PSP CV Card";
    begin
        Rows();
        P.OpenEdit();
        O.Observe('open_Compare', Seen(P.Compare.Visible()));
        O.Observe('open_Negated', Seen(P.Negated.Visible()));
        O.Observe('open_FlagOnly', Seen(P.FlagOnly.Visible()));
        O.Observe('open_NotFlag', Seen(P.NotFlag.Visible()));
        O.Observe('open_FlagEq', Seen(P.FlagEq.Visible()));
        O.Observe('open_GlobalVar', Seen(P.GlobalVar.Visible()));
        O.Observe('open_Always', Seen(P.Always.Visible()));
        R.Get(2);
        P.GoToRecord(R);
        O.Observe('row2_Compare', Seen(P.Compare.Visible()));
        O.Observe('row2_Negated', Seen(P.Negated.Visible()));
        O.Observe('row2_FlagOnly', Seen(P.FlagOnly.Visible()));
        O.Observe('row2_NotFlag', Seen(P.NotFlag.Visible()));
        O.Observe('row2_FlagEq', Seen(P.FlagEq.Visible()));
        O.Observe('row2_GlobalVar', Seen(P.GlobalVar.Visible()));
        O.Observe('row2_Always', Seen(P.Always.Visible()));
        R.Get(1);
        P.GoToRecord(R);
        O.Observe('row1_Compare', Seen(P.Compare.Visible()));
        O.Observe('row1_Negated', Seen(P.Negated.Visible()));
        O.Observe('row1_FlagOnly', Seen(P.FlagOnly.Visible()));
        O.Observe('row1_NotFlag', Seen(P.NotFlag.Visible()));
        O.Observe('row1_FlagEq', Seen(P.FlagEq.Visible()));
        O.Observe('row1_GlobalVar', Seen(P.GlobalVar.Visible()));
        O.Observe('row1_Always', Seen(P.Always.Visible()));
        P.Close();
        O.Expect('open_Compare', 'T');
        O.Expect('open_Negated', 'T');
        O.Expect('open_FlagOnly', 'T');
        O.Expect('open_NotFlag', 'F');
        O.Expect('open_FlagEq', 'T');
        O.Expect('open_GlobalVar', 'T');
        O.Expect('open_Always', 'T');
        O.Expect('row2_Compare', 'F');
        O.Expect('row2_Negated', 'F');
        O.Expect('row2_FlagOnly', 'F');
        O.Expect('row2_NotFlag', 'T');
        O.Expect('row2_FlagEq', 'F');
        O.Expect('row2_GlobalVar', 'F');
        O.Expect('row2_Always', 'T');
        O.Expect('row1_Compare', 'T');
        O.Expect('row1_Negated', 'T');
        O.Expect('row1_FlagOnly', 'T');
        O.Expect('row1_NotFlag', 'F');
        O.Expect('row1_FlagEq', 'T');
        O.Expect('row1_GlobalVar', 'T');
        O.Expect('row1_Always', 'T');
        O.Verify();
    end;

    [Test]
    procedure Card_OpenView_VisibleByRow()
    var
        O: Codeunit "Probe Observer";
        R: Record "PSP CV Row";
        P: TestPage "PSP CV Card";
    begin
        Rows();
        P.OpenView();
        O.Observe('open_Compare', Seen(P.Compare.Visible()));
        O.Observe('open_Negated', Seen(P.Negated.Visible()));
        O.Observe('open_FlagOnly', Seen(P.FlagOnly.Visible()));
        O.Observe('open_NotFlag', Seen(P.NotFlag.Visible()));
        O.Observe('open_FlagEq', Seen(P.FlagEq.Visible()));
        O.Observe('open_GlobalVar', Seen(P.GlobalVar.Visible()));
        O.Observe('open_Always', Seen(P.Always.Visible()));
        R.Get(2);
        P.GoToRecord(R);
        O.Observe('row2_Compare', Seen(P.Compare.Visible()));
        O.Observe('row2_Negated', Seen(P.Negated.Visible()));
        O.Observe('row2_FlagOnly', Seen(P.FlagOnly.Visible()));
        O.Observe('row2_NotFlag', Seen(P.NotFlag.Visible()));
        O.Observe('row2_FlagEq', Seen(P.FlagEq.Visible()));
        O.Observe('row2_GlobalVar', Seen(P.GlobalVar.Visible()));
        O.Observe('row2_Always', Seen(P.Always.Visible()));
        R.Get(1);
        P.GoToRecord(R);
        O.Observe('row1_Compare', Seen(P.Compare.Visible()));
        O.Observe('row1_Negated', Seen(P.Negated.Visible()));
        O.Observe('row1_FlagOnly', Seen(P.FlagOnly.Visible()));
        O.Observe('row1_NotFlag', Seen(P.NotFlag.Visible()));
        O.Observe('row1_FlagEq', Seen(P.FlagEq.Visible()));
        O.Observe('row1_GlobalVar', Seen(P.GlobalVar.Visible()));
        O.Observe('row1_Always', Seen(P.Always.Visible()));
        P.Close();
        O.Expect('open_Compare', 'T');
        O.Expect('open_Negated', 'T');
        O.Expect('open_FlagOnly', 'T');
        O.Expect('open_NotFlag', 'F');
        O.Expect('open_FlagEq', 'T');
        O.Expect('open_GlobalVar', 'T');
        O.Expect('open_Always', 'T');
        O.Expect('row2_Compare', 'F');
        O.Expect('row2_Negated', 'F');
        O.Expect('row2_FlagOnly', 'F');
        O.Expect('row2_NotFlag', 'T');
        O.Expect('row2_FlagEq', 'F');
        O.Expect('row2_GlobalVar', 'F');
        O.Expect('row2_Always', 'T');
        O.Expect('row1_Compare', 'T');
        O.Expect('row1_Negated', 'T');
        O.Expect('row1_FlagOnly', 'T');
        O.Expect('row1_NotFlag', 'F');
        O.Expect('row1_FlagEq', 'T');
        O.Expect('row1_GlobalVar', 'T');
        O.Expect('row1_Always', 'T');
        O.Verify();
    end;
}
