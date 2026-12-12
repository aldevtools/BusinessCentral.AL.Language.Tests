codeunit 91050 "PGU Whole Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' ';
    end;

    procedure Reset()
    begin
        Entries := '';
    end;

    procedure Text(): Text
    begin
        exit(Entries);
    end;
}

// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects tables 91001 and 91003, pages 91010 and 91011 (RowUpdateWholeObjects.al), test codeunit 91053
// local object: the page's own row, filter and key behavior is under test
// Probe: al-runner issues 10563 and 10564; written against BC on the corpus CI matrix (27.5, 28.5, 29.0); every literal asserted below is what that tier produced.
// Facts: an editable List over an own table with rows 1, 2, 3 (names N1, N2, N3), no filter, opened on row 1. The action "Go" changes Rec and then calls
//   CurrPage.Update or not. Isolating cells for the pinned QL_RecAssign cells (testpage/PnGRefresh.al), which move the page after `Rec := Other` +
//   CurrPage.Update(false) on a page opened with OpenEdit and with OnAfterGetRecord and OnAfterGetCurrRecord, while RowUpdateRowNavOpen.al keeps the shown row
//   after `Rec.Id := other row` + CurrPage.Update(false). Each cell differs from its neighbor in one fact.
//   Page: plain = no row trigger (91010), trig = OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord (91011). Open: View = TestPage.OpenView, Edit = TestPage.OpenEdit.
//   Mode (M): 1 Rec.Id := 2 (key only); 2 Rec := Other (Other = row 2, unchanged, whole row); 3 Other.Name := 'changed' then Rec := Other; 4 Rec.Id := 2 and
//   Rec.Name := 'edited'; 5 Rec.Name := 'edited' (key not assigned); 6 Rec.Id, Rec.Grp and Rec.Name := the fields of Other (no system fields); 7 Rec.TransferFields(Other, true). Update (U): n no CurrPage.Update, F Update(false), T Update(true). Names: m<M>u<n|F|T>.
//   Reading: shown = the row the test page shows after the action, rec = Rec after the action (Id/Name), log = the page triggers of the action (g = OnAfterGetRecord,
//   c = OnAfterGetCurrRecord with the row and xRec, m = OnModifyRecord with the row), next / prev = answer and row of TestPage.Next then Previous, db = the rows of the table after.
// Result (27.5, 28.5, 29.0, identical; plain and trig pages alike, OpenView and OpenEdit alike):
//   R9 Rec := Other and Rec.TransferFields(Other, true) (modes 2, 3, 7; they copy the system fields too) move the page to the row of Other with
//     Update(false) AND with no CurrPage.Update at all. Assigning the key fields, or every field except the system fields (modes 1, 4, 6), keeps the
//     shown row with Update(false) and with no Update (R1). What decides moves or stays is whether the system fields of Rec were copied from another
//     row; not the page's row triggers, not OpenView against OpenEdit, not a changed non-key field of Other (mode 3 shows Other's row, db unchanged).
//   R10 Update(true) drops every assignment of R9: the page shows the row it showed, whole-row assignment included (R4).
//   R11 Rec after the action: Update(false) keeps the assigned row (R6); Update(true) gives back the shown row's key and, for a whole-row assignment, keeps Other's name.
//   R12 A name edit of Rec without a key change (mode 5): Update(true) saves it in both open modes (OnModifyRecord runs once, db changes); with no Update it saves
//     only after OpenEdit; Update(false) saves nothing. No other mode saves anything (db unchanged in modes 1 to 4, 6, 7).
//   R13 The pinned rows of RowUpdateRowNavOpen.al for the own table List (R1 to R5) read the same after OpenEdit (RowUpdateRowEditOpenEdit.al).
// BC versions: 27, 28, 29

codeunit 91053 "PGU Whole Trig Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Setup(Mode: Integer; Upd: Integer)
    var
        Row: Record "PGU Row";
        Cfg: Record "PGU Cfg2";
    begin
        Row.DeleteAll();
        Cfg.DeleteAll();
        Row.Id := 1;
        Row.Grp := 1;
        Row.Name := 'N1';
        Row.Insert();
        Row.Id := 2;
        Row.Grp := 1;
        Row.Name := 'N2';
        Row.Insert();
        Row.Id := 3;
        Row.Grp := 1;
        Row.Name := 'N3';
        Row.Insert();
        Cfg.Id := 1;
        Cfg.Mode := Mode;
        Cfg.Upd := Upd;
        Cfg.Other := 2;
        Cfg.Insert();
    end;

    [TryFunction]
    local procedure TryGo(var TP: TestPage "PGU Whole Trig")
    begin
        TP.Go.Invoke();
    end;

    local procedure Drive(var TP: TestPage "PGU Whole Trig"): Text
    var
        Cfg: Record "PGU Cfg2";
        Row: Record "PGU Row";
        Log: Codeunit "PGU Whole Log";
        Result: Text;
        Ok: Boolean;
        Moved: Boolean;
    begin
        Log.Reset();
        Ok := TryGo(TP);
        if not Ok then
            Result := 'err=' + GetLastErrorText() + ' ';
        Cfg.Get(1);
        Result += 'log=' + Log.Text() + ' ';
        Result += 'shown=' + TP.Id.Value() + '/' + TP.Name.Value() + ' rec=' + Cfg.RecAfter;
        Moved := TP.Next();
        Result += ' next=' + Format(Moved) + ':' + TP.Id.Value() + '/' + TP.Name.Value();
        Moved := TP.Previous();
        Result += ' prev=' + Format(Moved) + ':' + TP.Id.Value() + '/' + TP.Name.Value();
        Result += ' db=';
        Row.FindSet();
        repeat
            Result += Format(Row.Id) + '/' + Row.Name + ',';
        until Row.Next() = 0;
        exit(Result);
    end;

    local procedure ReadView(Mode: Integer; Upd: Integer): Text
    var
        TP: TestPage "PGU Whole Trig";
        Log: Codeunit "PGU Whole Log";
    begin
        Setup(Mode, Upd);
        TP.OpenView();
        Log.Reset();
        exit(Drive(TP));
    end;

    local procedure ReadEdit(Mode: Integer; Upd: Integer): Text
    var
        TP: TestPage "PGU Whole Trig";
        Log: Codeunit "PGU Whole Log";
    begin
        Setup(Mode, Upd);
        TP.OpenEdit();
        Log.Reset();
        exit(Drive(TP));
    end;

    [Test]
    procedure Whole_View_A()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('m1un', ReadView(1, 0));
        Observer.Observe('m1uF', ReadView(1, 1));
        Observer.Observe('m1uT', ReadView(1, 2));
        Observer.Observe('m2un', ReadView(2, 0));
        Observer.Observe('m2uF', ReadView(2, 1));
        Observer.Observe('m2uT', ReadView(2, 2));
        Observer.Expect('m1un', 'log=g1 g2 g1 g1 g2 g3 g1 g1 c1/x2  shown=1/N1 rec=2/N1 next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m1uF', 'log=g1 g2 g1 g1 g2 g3 g1 g1 c1/x2  shown=1/N1 rec=2/N1 next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m1uT', 'log=g1 g1 g1 g2 g3 g1 g1 c1/x1  shown=1/N1 rec=1/N1 next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m2un', 'log=g1 g2 g2 g3 g2 g1 g2 g2 c2/x1  shown=2/N2 rec=2/N2 next=Yes:3/N3 prev=Yes:2/N2 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m2uF', 'log=g1 g2 g2 g3 g2 g1 g2 g2 c2/x1  shown=2/N2 rec=2/N2 next=Yes:3/N3 prev=Yes:2/N2 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m2uT', 'log=g1 g1 g1 g2 g3 g1 g1 c1/x1  shown=1/N1 rec=1/N2 next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Verify();
    end;

    [Test]
    procedure Whole_View_B()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('m3un', ReadView(3, 0));
        Observer.Observe('m3uF', ReadView(3, 1));
        Observer.Observe('m3uT', ReadView(3, 2));
        Observer.Observe('m4un', ReadView(4, 0));
        Observer.Observe('m4uF', ReadView(4, 1));
        Observer.Observe('m4uT', ReadView(4, 2));
        Observer.Observe('m5un', ReadView(5, 0));
        Observer.Observe('m5uF', ReadView(5, 1));
        Observer.Observe('m5uT', ReadView(5, 2));
        Observer.Expect('m3un', 'log=g1 g2 g2 g3 g2 g1 g2 g2 c2/x1  shown=2/N2 rec=2/changed next=Yes:3/N3 prev=Yes:2/N2 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m3uF', 'log=g1 g2 g2 g3 g2 g1 g2 g2 c2/x1  shown=2/N2 rec=2/changed next=Yes:3/N3 prev=Yes:2/N2 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m3uT', 'log=g1 g1 g1 g2 g3 g1 g1 c1/x1  shown=1/N1 rec=1/changed next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m4un', 'log=g1 g2 g1 g1 g2 g3 g1 g1 c1/x2  shown=1/N1 rec=2/edited next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m4uF', 'log=g1 g2 g1 g1 g2 g3 g1 g1 c1/x2  shown=1/N1 rec=2/edited next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m4uT', 'log=g1 g1 g1 g2 g3 g1 g1 c1/x1  shown=1/N1 rec=1/edited next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m5un', 'log=g1 g1 g1 g2 g3 g1 g1 c1/x1  shown=1/N1 rec=1/edited next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m5uF', 'log=g1 g1 g1 g2 g3 g1 g1 c1/x1  shown=1/N1 rec=1/edited next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m5uT', 'log=g1 m1/edited g1 g1 g2 g3 g1 g1 c1/x1  shown=1/edited rec=1/edited next=Yes:2/N2 prev=Yes:1/edited db=1/edited,2/N2,3/N3,');
        Observer.Verify();
    end;

    [Test]
    procedure Whole_View_C()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('m6un', ReadView(6, 0));
        Observer.Observe('m6uF', ReadView(6, 1));
        Observer.Observe('m6uT', ReadView(6, 2));
        Observer.Observe('m7un', ReadView(7, 0));
        Observer.Observe('m7uF', ReadView(7, 1));
        Observer.Observe('m7uT', ReadView(7, 2));
        Observer.Expect('m6un', 'log=g1 g2 g1 g1 g2 g3 g1 g1 c1/x2  shown=1/N1 rec=2/N2 next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m6uF', 'log=g1 g2 g1 g1 g2 g3 g1 g1 c1/x2  shown=1/N1 rec=2/N2 next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m6uT', 'log=g1 g1 g1 g2 g3 g1 g1 c1/x1  shown=1/N1 rec=1/N2 next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m7un', 'log=g1 g2 g2 g3 g2 g1 g2 g2 c2/x1  shown=2/N2 rec=2/N2 next=Yes:3/N3 prev=Yes:2/N2 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m7uF', 'log=g1 g2 g2 g3 g2 g1 g2 g2 c2/x1  shown=2/N2 rec=2/N2 next=Yes:3/N3 prev=Yes:2/N2 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m7uT', 'log=g1 g1 g1 g2 g3 g1 g1 c1/x1  shown=1/N1 rec=1/N2 next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Verify();
    end;

    [Test]
    procedure Whole_Edit_A()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('m1un', ReadEdit(1, 0));
        Observer.Observe('m1uF', ReadEdit(1, 1));
        Observer.Observe('m1uT', ReadEdit(1, 2));
        Observer.Observe('m2un', ReadEdit(2, 0));
        Observer.Observe('m2uF', ReadEdit(2, 1));
        Observer.Observe('m2uT', ReadEdit(2, 2));
        Observer.Expect('m1un', 'log=g1 g2 g1 g1 g2 g3 g1 g1 c1/x2  shown=1/N1 rec=2/N1 next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m1uF', 'log=g1 g2 g1 g1 g2 g3 g1 g1 c1/x2  shown=1/N1 rec=2/N1 next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m1uT', 'log=g1 g1 g1 g2 g3 g1 g1 c1/x1  shown=1/N1 rec=1/N1 next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m2un', 'log=g1 g2 g2 g3 g2 g1 g2 g2 c2/x1  shown=2/N2 rec=2/N2 next=Yes:3/N3 prev=Yes:2/N2 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m2uF', 'log=g1 g2 g2 g3 g2 g1 g2 g2 c2/x1  shown=2/N2 rec=2/N2 next=Yes:3/N3 prev=Yes:2/N2 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m2uT', 'log=g1 g1 g1 g2 g3 g1 g1 c1/x1  shown=1/N1 rec=1/N2 next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Verify();
    end;

    [Test]
    procedure Whole_Edit_B()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('m3un', ReadEdit(3, 0));
        Observer.Observe('m3uF', ReadEdit(3, 1));
        Observer.Observe('m3uT', ReadEdit(3, 2));
        Observer.Observe('m4un', ReadEdit(4, 0));
        Observer.Observe('m4uF', ReadEdit(4, 1));
        Observer.Observe('m4uT', ReadEdit(4, 2));
        Observer.Observe('m5un', ReadEdit(5, 0));
        Observer.Observe('m5uF', ReadEdit(5, 1));
        Observer.Observe('m5uT', ReadEdit(5, 2));
        Observer.Expect('m3un', 'log=g1 g2 g2 g3 g2 g1 g2 g2 c2/x1  shown=2/N2 rec=2/changed next=Yes:3/N3 prev=Yes:2/N2 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m3uF', 'log=g1 g2 g2 g3 g2 g1 g2 g2 c2/x1  shown=2/N2 rec=2/changed next=Yes:3/N3 prev=Yes:2/N2 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m3uT', 'log=g1 g1 g1 g2 g3 g1 g1 c1/x1  shown=1/N1 rec=1/changed next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m4un', 'log=g1 g2 g1 g1 g2 g3 g1 g1 c1/x2  shown=1/N1 rec=2/edited next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m4uF', 'log=g1 g2 g1 g1 g2 g3 g1 g1 c1/x2  shown=1/N1 rec=2/edited next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m4uT', 'log=g1 g1 g1 g2 g3 g1 g1 c1/x1  shown=1/N1 rec=1/edited next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m5un', 'log=g1 g1 m1/edited g1 g2 g3 g1 g1 c1/x1  shown=1/edited rec=1/edited next=Yes:2/N2 prev=Yes:1/edited db=1/edited,2/N2,3/N3,');
        Observer.Expect('m5uF', 'log=g1 g1 g1 g2 g3 g1 g1 c1/x1  shown=1/N1 rec=1/edited next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m5uT', 'log=g1 m1/edited g1 g1 g2 g3 g1 g1 c1/x1  shown=1/edited rec=1/edited next=Yes:2/N2 prev=Yes:1/edited db=1/edited,2/N2,3/N3,');
        Observer.Verify();
    end;

    [Test]
    procedure Whole_Edit_C()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('m6un', ReadEdit(6, 0));
        Observer.Observe('m6uF', ReadEdit(6, 1));
        Observer.Observe('m6uT', ReadEdit(6, 2));
        Observer.Observe('m7un', ReadEdit(7, 0));
        Observer.Observe('m7uF', ReadEdit(7, 1));
        Observer.Observe('m7uT', ReadEdit(7, 2));
        Observer.Expect('m6un', 'log=g1 g2 g1 g1 g2 g3 g1 g1 c1/x2  shown=1/N1 rec=2/N2 next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m6uF', 'log=g1 g2 g1 g1 g2 g3 g1 g1 c1/x2  shown=1/N1 rec=2/N2 next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m6uT', 'log=g1 g1 g1 g2 g3 g1 g1 c1/x1  shown=1/N1 rec=1/N2 next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m7un', 'log=g1 g2 g2 g3 g2 g1 g2 g2 c2/x1  shown=2/N2 rec=2/N2 next=Yes:3/N3 prev=Yes:2/N2 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m7uF', 'log=g1 g2 g2 g3 g2 g1 g2 g2 c2/x1  shown=2/N2 rec=2/N2 next=Yes:3/N3 prev=Yes:2/N2 db=1/N1,2/N2,3/N3,');
        Observer.Expect('m7uT', 'log=g1 g1 g1 g2 g3 g1 g1 c1/x1  shown=1/N1 rec=1/N2 next=Yes:2/N2 prev=Yes:1/N1 db=1/N1,2/N2,3/N3,');
        Observer.Verify();
    end;
}
