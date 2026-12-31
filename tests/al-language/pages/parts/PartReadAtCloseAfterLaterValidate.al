// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Assert; PartReadAtCloseObjects.al (tables 69560 to 69562, codeunit 69563, pages 69560 to 69565)
// local object: a Card (or Document) host whose page-variable control "Factor" calls, in OnValidate, a ListPart procedure that
//   fills the part again from one row to three; a second page-variable control "Other" then does one step, and the page closes.
//   The part has OnAfterGetRecord only. The host logs OnAfterGetRecord (G) and OnAfterGetCurrRecord (C).
// Fact: at the close BC reads the part only when an AL procedure of the part left its Rec on another row and nothing read the
//   part since: it reads the shown row (row 1) once. A rebuild before it does not matter. In the other control's OnValidate,
//   CurrPage.Update on the host reads host and part; SaveRecord reads the part's rows; CurrPage.Update(false) in the part reads
//   its rows; a Modify of the part's row, changed or not, reads that row; a write to another table, a call into the part and
//   GoFirst on the first row read nothing. After an action BC reads host and part whatever the action did.
// Result: on BC 28.5 (standalone app); 27.5 and 29.0 are for CI.
// Not measured: a CardPart, a part with OnFindRecord, OnNextRecord or OnAfterGetCurrRecord, SubPageLink or SourceTableView,
//   another host page type than Card and Document, a host over a temporary table, a move by SetRange or a failed Find, an action
//   on the Document or the stored part, a step in a host field or page trigger, several steps in one trigger other than the
//   two here, a part standing on a row other than the first, RunModal or Run instead of OpenEdit, the close by an action.
// al-runner issue 12624.
// BC versions: 27-29
codeunit 69564 "PAG CL Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "PAG CL Log";
        Trace: Text;

    local procedure Initialize(Rows: Integer; LaterRows: Integer; Asks: Boolean; Mode: Integer)
    var
        Head: Record "PAG CL Head";
        Row: Record "PAG CL Row";
        Written: Record "PAG CL Written";
    begin
        Trace := '';
        Head.DeleteAll();
        Row.DeleteAll();
        Written.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Commit();
        Log.Start(Rows, LaterRows, Asks, Mode);
    end;

    local procedure Note(Name: Text; Value: Text)
    begin
        Trace += Name + '=' + Value + '|';
    end;

    // The reads of all three rows with the factor F, then the first row again.
    local procedure All(F: Integer): Text
    begin
        exit(StrSubstNo('R1=%101;R2=%102;R3=%103;R1=%101;', F));
    end;

    local procedure ExpectTrace(Rebuild: Boolean; LaterLog: Text; CloseLog: Text)
    var
        Expected: Text;
    begin
        if Rebuild then
            Expected := 'open=B1;b;G;C;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;' + All(2) + '|'
        else
            Expected := 'open=B1;b;G;C;' + All(1) + '|before=101|beforeLog=|';
        Expected += 'later=' + LaterLog + '|close=' + CloseLog + '|';
        Assert.AreEqual(Expected, Trace, 'values and trigger calls');
    end;

    // Rebuild false: the Factor control is not set; the part holds three rows from the open.
    local procedure Card(Mode: Integer; Rebuild: Boolean; Asks: Boolean; ByAction: Boolean)
    var
        Page: TestPage "PAG CL Card";
    begin
        if Rebuild then
            Initialize(1, 3, Asks, Mode)
        else
            Initialize(3, 3, Asks, Mode);
        Page.OpenEdit();
        Note('open', Log.Take());
        Page.Lines.First();
        Note('before', Page.Lines.Figure.Value());
        Note('beforeLog', Log.Take());
        if Rebuild then begin
            Page.Factor.SetValue(2);
            Note('set', Log.Take());
        end;
        if ByAction then
            Page.DoLater.Invoke()
        else
            Page.Other.SetValue(5);
        Note('later', Log.Take());
        Page.Close();
        Note('close', Log.Take());
    end;

    local procedure StoredCard(Mode: Integer)
    var
        Page: TestPage "PAG CL Stored Card";
    begin
        Initialize(1, 3, true, Mode);
        Page.OpenEdit();
        Note('open', Log.Take());
        Page.Lines.First();
        Note('before', Page.Lines.Figure.Value());
        Note('beforeLog', Log.Take());
        Page.Factor.SetValue(2);
        Note('set', Log.Take());
        Page.Other.SetValue(5);
        Note('later', Log.Take());
        Page.Close();
        Note('close', Log.Take());
    end;

    local procedure Document(Mode: Integer)
    var
        Page: TestPage "PAG CL Document";
    begin
        Initialize(1, 3, true, Mode);
        Page.OpenEdit();
        Note('open', Log.Take());
        Page.Lines.First();
        Note('before', Page.Lines.Figure.Value());
        Note('beforeLog', Log.Take());
        Page.Factor.SetValue(2);
        Note('set', Log.Take());
        Page.Other.SetValue(5);
        Note('later', Log.Take());
        Page.Close();
        Note('close', Log.Take());
    end;

    [Test]
    procedure Card_Nothing()
    begin
        Card(0, true, true, false);
        ExpectTrace(true, 'o;/o;', '');
    end;

    [Test]
    procedure Card_UpdateFalse()
    begin
        Card(1, true, true, false);
        ExpectTrace(true, 'o;/o;G;C;' + All(2), '');
    end;

    [Test]
    procedure Card_UpdateTrue()
    begin
        Card(2, true, true, false);
        ExpectTrace(true, 'o;/o;G;C;' + All(2), '');
    end;

    [Test]
    procedure Card_SaveRecord()
    begin
        Card(3, true, true, false);
        ExpectTrace(true, 'o;/o;' + All(2), '');
    end;

    [Test]
    procedure Card_ModifyUnchanged()
    begin
        Card(4, true, true, false);
        ExpectTrace(true, 'o;/o;', '');
    end;

    [Test]
    procedure Card_ModifyChanged()
    begin
        Card(5, true, true, false);
        ExpectTrace(true, 'o;/o;', '');
    end;

    [Test]
    procedure Card_InsertOtherTable()
    begin
        Card(6, true, true, false);
        ExpectTrace(true, 'o;/o;', '');
    end;

    [Test]
    procedure Card_InsertTemporary()
    begin
        Card(7, true, true, false);
        ExpectTrace(true, 'o;/o;', '');
    end;

    [Test]
    procedure Card_PartAsksUpdate()
    begin
        Card(8, true, true, false);
        ExpectTrace(true, 'o;k;/o;' + All(2), '');
    end;

    [Test]
    procedure Card_SidePartAsksUpdate()
    begin
        Card(9, true, true, false);
        ExpectTrace(true, 'o;sk;/o;', '');
    end;

    [Test]
    procedure Card_CallPart()
    begin
        Card(10, true, true, false);
        ExpectTrace(true, 'o;t;/o;', '');
    end;

    [Test]
    procedure Card_CallSidePart()
    begin
        Card(11, true, true, false);
        ExpectTrace(true, 'o;st;/o;', '');
    end;

    [Test]
    procedure Card_PartGoesLast()
    begin
        Card(12, true, true, false);
        ExpectTrace(true, 'o;l;/o;', 'R1=201;');
    end;

    [Test]
    procedure Card_PartGoesFirst()
    begin
        Card(13, true, true, false);
        ExpectTrace(true, 'o;f;/o;', '');
    end;

    [Test]
    procedure Card_PartModifiesRow()
    begin
        Card(14, true, true, false);
        ExpectTrace(true, 'o;w;/o;R1=201;', '');
    end;

    [Test]
    procedure Card_PartGoesLastThenFirst()
    begin
        Card(15, true, true, false);
        ExpectTrace(true, 'o;l;f;/o;', '');
    end;

    [Test]
    procedure Card_PartGoesLastThenUpdate()
    begin
        Card(16, true, true, false);
        ExpectTrace(true, 'o;l;/o;G;C;R1=201;' + All(2), '');
    end;

    [Test]
    procedure Card_PartModifiesUnchanged()
    begin
        Card(17, true, true, false);
        ExpectTrace(true, 'o;s;/o;R1=201;', '');
    end;

    [Test]
    procedure Card_PartGoesNext()
    begin
        Card(18, true, true, false);
        ExpectTrace(true, 'o;n;/o;', 'R1=201;');
    end;

    // The test reads the part between the move and the close: it shows row one, and the close still reads it.
    [Test]
    procedure Card_ReadAfterGoLast()
    var
        Page: TestPage "PAG CL Card";
    begin
        Initialize(1, 3, true, 12);
        Page.OpenEdit();
        Note('open', Log.Take());
        Page.Factor.SetValue(2);
        Note('set', Log.Take());
        Page.Other.SetValue(5);
        Note('later', Log.Take());
        Note('value', Page.Lines.Figure.Value());
        Note('line', Page.Lines."Line No.".Value());
        Note('readLog', Log.Take());
        Page.Close();
        Note('close', Log.Take());
        Assert.AreEqual('open=B1;b;G;C;R1=101;|set=v;B2;b;/v;' + All(2) + '|later=o;l;/o;|value=201|line=1|readLog=|close=R1=201;|', Trace, 'values and trigger calls');
    end;

    [Test]
    procedure Card_NoRebuild_Nothing()
    begin
        Card(0, false, true, false);
        ExpectTrace(false, 'o;/o;', '');
    end;

    [Test]
    procedure Card_NoRebuild_UpdateFalse()
    begin
        Card(1, false, true, false);
        ExpectTrace(false, 'o;/o;G;C;' + All(1), '');
    end;

    [Test]
    procedure Card_NoRebuild_SaveRecord()
    begin
        Card(3, false, true, false);
        ExpectTrace(false, 'o;/o;' + All(1), '');
    end;

    [Test]
    procedure Card_NoRebuild_InsertOtherTable()
    begin
        Card(6, false, true, false);
        ExpectTrace(false, 'o;/o;', '');
    end;

    [Test]
    procedure Card_NoRebuild_PartAsksUpdate()
    begin
        Card(8, false, true, false);
        ExpectTrace(false, 'o;k;/o;' + All(1), '');
    end;

    [Test]
    procedure Card_NoRebuild_CallPart()
    begin
        Card(10, false, true, false);
        ExpectTrace(false, 'o;t;/o;', '');
    end;

    [Test]
    procedure Card_NoRebuild_PartGoesLast()
    begin
        Card(12, false, true, false);
        ExpectTrace(false, 'o;l;/o;', 'R1=101;');
    end;

    [Test]
    procedure Card_NoAsk_Nothing()
    begin
        Card(0, true, false, false);
        ExpectTrace(true, 'o;/o;', '');
    end;

    [Test]
    procedure Card_NoAsk_UpdateFalse()
    begin
        Card(1, true, false, false);
        ExpectTrace(true, 'o;/o;G;C;' + All(2), '');
    end;

    [Test]
    procedure Card_NoAsk_SaveRecord()
    begin
        Card(3, true, false, false);
        ExpectTrace(true, 'o;/o;' + All(2), '');
    end;

    [Test]
    procedure Card_Action_Nothing()
    begin
        Card(0, true, true, true);
        ExpectTrace(true, 'G;A;/A;G;G;C;' + All(2), '');
    end;

    [Test]
    procedure Card_Action_UpdateFalse()
    begin
        Card(1, true, true, true);
        ExpectTrace(true, 'G;A;/A;G;G;C;' + All(2), '');
    end;

    [Test]
    procedure Card_Action_SaveRecord()
    begin
        Card(3, true, true, true);
        ExpectTrace(true, 'G;A;/A;G;' + All(2), '');
    end;

    [Test]
    procedure Card_Action_ModifyUnchanged()
    begin
        Card(4, true, true, true);
        ExpectTrace(true, 'G;A;/A;G;G;C;' + All(2), '');
    end;

    [Test]
    procedure Card_Action_PartAsksUpdate()
    begin
        Card(8, true, true, true);
        ExpectTrace(true, 'G;A;k;/A;G;R1=201;G;C;' + All(2), '');
    end;

    [Test]
    procedure Card_Action_CallPart()
    begin
        Card(10, true, true, true);
        ExpectTrace(true, 'G;A;t;/A;G;G;C;' + All(2), '');
    end;

    [Test]
    procedure Card_Action_PartGoesLast()
    begin
        Card(12, true, true, true);
        ExpectTrace(true, 'G;A;l;/A;G;G;C;R1=201;' + All(2), '');
    end;

    [Test]
    procedure Stored_Nothing()
    begin
        StoredCard(0);
        ExpectTrace(true, 'o;/o;', '');
    end;

    [Test]
    procedure Stored_UpdateFalse()
    begin
        StoredCard(1);
        ExpectTrace(true, 'o;/o;G;C;' + All(2), '');
    end;

    [Test]
    procedure Stored_SaveRecord()
    begin
        StoredCard(3);
        ExpectTrace(true, 'o;/o;' + All(2), '');
    end;

    [Test]
    procedure Stored_ModifyUnchanged()
    begin
        StoredCard(4);
        ExpectTrace(true, 'o;/o;', '');
    end;

    [Test]
    procedure Stored_PartAsksUpdate()
    begin
        StoredCard(8);
        ExpectTrace(true, 'o;k;/o;' + All(2), '');
    end;

    [Test]
    procedure Stored_CallPart()
    begin
        StoredCard(10);
        ExpectTrace(true, 'o;t;/o;', '');
    end;

    [Test]
    procedure Stored_PartGoesLast()
    begin
        StoredCard(12);
        ExpectTrace(true, 'o;l;/o;', 'R1=201;');
    end;

    [Test]
    procedure Document_Nothing()
    begin
        Document(0);
        ExpectTrace(true, 'o;/o;', '');
    end;

    [Test]
    procedure Document_UpdateFalse()
    begin
        Document(1);
        ExpectTrace(true, 'o;/o;G;C;' + All(2), '');
    end;

    [Test]
    procedure Document_SaveRecord()
    begin
        Document(3);
        ExpectTrace(true, 'o;/o;' + All(2), '');
    end;

    [Test]
    procedure Document_ModifyUnchanged()
    begin
        Document(4);
        ExpectTrace(true, 'o;/o;', '');
    end;

    [Test]
    procedure Document_PartAsksUpdate()
    begin
        Document(8);
        ExpectTrace(true, 'o;k;/o;' + All(2), '');
    end;

    [Test]
    procedure Document_CallPart()
    begin
        Document(10);
        ExpectTrace(true, 'o;t;/o;', '');
    end;

    [Test]
    procedure Document_PartGoesLast()
    begin
        Document(12);
        ExpectTrace(true, 'o;l;/o;', 'R1=201;');
    end;
}
