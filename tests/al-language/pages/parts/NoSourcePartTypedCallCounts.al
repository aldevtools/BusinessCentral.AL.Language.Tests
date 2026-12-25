// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Universal (60000), SH Trace (53001);
//   NoSourcePartTypedCallPages.al, NoSourcePartTypedCallCountPages.al
// Probe: NoSourcePartTypedCall.al measured one stored row, one host field and one part without a source table. Does any of
//   these counts change whether the first call on such a part saves the host's typed, unsaved edit?
//   Rows<n>: n stored rows, opened on the first. Rows<n>To<k>: moved to row k by GoToRecord before the SetValue.
//   Fields<n>: n host fields; TypeFirst types into the first, TypeSecond and TypeFifth into the field "Other" at that place.
//   Parts<n>: n parts without a source table; First, Second, Fourth, Seventh names the part that is called.
//   The call is a part field's Value(), the part's Visible(), or none (control).
//   Observed: the host's OnModifyRecord log and the stored rows after open (or the move), after the SetValue, after the call
//   and after Close, the typed field before and after, and the answer of the call.
// Result: on BC 27.5, 28.5 and 29.0 (CI), the same values on all three: no measured count makes the first call save the typed
//   edit. In every cell OnModifyRecord does not run at open, at GoToRecord, at SetValue or at the call, and every stored row keeps
//   its value. Value() reads the part's text and Visible() answers Yes, with no error. Close() runs OnModifyRecord once and stores
//   the typed text in the typed field of the row the host is on; every other row and field keeps its value. The controls
//   without a call give the same log and rows.
// Not measured: counts other than 2 and 7, two counts above one at once, FactBox placement for the field counts and for 7 parts,
//   Visible() on a part in FactBoxes with 2 parts or more rows, parts split between the content area and FactBoxes, different
//   page objects as parts, field types other than Text as the typed field, moves other than GoToRecord, OpenNew, other first
//   calls (Editable(), First(), New()) and a failing save.
codeunit 78211 "LT NSC Count Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "SH Trace";

    local procedure Initialize(RowCount: Integer)
    var
        Row: Record "ALT Universal";
        EntryNo: Integer;
    begin
        Row.DeleteAll();
        for EntryNo := 1 to RowCount do begin
            Row.Init();
            Row."Entry No." := EntryNo;
            Row."Text Field" := 'stored' + Format(EntryNo);
            Row."Description Field" := 'other' + Format(EntryNo);
            Row.Insert();
        end;
        Log.Reset();
    end;

    local procedure StoredNote() Result: Text
    var
        Row: Record "ALT Universal";
    begin
        if Row.FindSet() then
            repeat
                Result += Row."Text Field" + ';';
            until Row.Next() = 0;
    end;

    local procedure StoredBoth() Result: Text
    var
        Row: Record "ALT Universal";
    begin
        if Row.FindSet() then
            repeat
                Result += Row."Text Field" + '|' + Row."Description Field" + ';';
            until Row.Next() = 0;
    end;

    [Test]
    procedure CardContent_Rows2_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Content";
        Seen: Text;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Rows2_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Content";
        Seen: Text;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardFactBox_Rows2_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card FactBox";
        Seen: Text;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Rows7_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Content";
        Seen: Text;
    begin
        Initialize(7);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusContent_Rows2_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Content";
        Seen: Text;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusContent_Rows2_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Content";
        Seen: Text;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusFactBox_Rows2_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus FactBox";
        Seen: Text;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusContent_Rows7_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Content";
        Seen: Text;
    begin
        Initialize(7);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentContent_Rows2_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Content";
        Seen: Text;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentContent_Rows2_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Content";
        Seen: Text;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentFactBox_Rows2_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document FactBox";
        Seen: Text;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentContent_Rows7_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Content";
        Seen: Text;
    begin
        Initialize(7);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Rows7_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Content";
        Seen: Text;
    begin
        Initialize(7);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Verify();
    end;

    [Test]
    procedure CardFactBox_Rows7_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card FactBox";
        Seen: Text;
    begin
        Initialize(7);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Rows2_NoCall()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Content";
        Seen: Text;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := 'none';
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;');
        Observer.Expect('call', 'none');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Rows2To2_Value()
    var
        Row: Record "ALT Universal";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Content";
        Seen: Text;
    begin
        Initialize(2);
        Host.OpenEdit();
        Row.Get(2);
        Host.GoToRecord(Row);
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored2');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'stored1;typed;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Rows2To2_Visible()
    var
        Row: Record "ALT Universal";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Content";
        Seen: Text;
    begin
        Initialize(2);
        Host.OpenEdit();
        Row.Get(2);
        Host.GoToRecord(Row);
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored2');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'stored1;typed;');
        Observer.Verify();
    end;

    [Test]
    procedure CardFactBox_Rows2To2_Value()
    var
        Row: Record "ALT Universal";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card FactBox";
        Seen: Text;
    begin
        Initialize(2);
        Host.OpenEdit();
        Row.Get(2);
        Host.GoToRecord(Row);
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored2');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'stored1;typed;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Rows7To5_Value()
    var
        Row: Record "ALT Universal";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Content";
        Seen: Text;
    begin
        Initialize(7);
        Host.OpenEdit();
        Row.Get(5);
        Host.GoToRecord(Row);
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored5');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'stored1;stored2;stored3;stored4;typed;stored6;stored7;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Rows7To1_Value()
    var
        Row: Record "ALT Universal";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Content";
        Seen: Text;
    begin
        Initialize(7);
        Host.OpenEdit();
        Row.Get(1);
        Host.GoToRecord(Row);
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusContent_Rows2To2_Value()
    var
        Row: Record "ALT Universal";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Content";
        Seen: Text;
    begin
        Initialize(2);
        Host.OpenEdit();
        Row.Get(2);
        Host.GoToRecord(Row);
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored2');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'stored1;typed;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusContent_Rows2To2_Visible()
    var
        Row: Record "ALT Universal";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Content";
        Seen: Text;
    begin
        Initialize(2);
        Host.OpenEdit();
        Row.Get(2);
        Host.GoToRecord(Row);
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored2');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'stored1;typed;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusFactBox_Rows2To2_Value()
    var
        Row: Record "ALT Universal";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus FactBox";
        Seen: Text;
    begin
        Initialize(2);
        Host.OpenEdit();
        Row.Get(2);
        Host.GoToRecord(Row);
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored2');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'stored1;typed;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusContent_Rows7To5_Value()
    var
        Row: Record "ALT Universal";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Content";
        Seen: Text;
    begin
        Initialize(7);
        Host.OpenEdit();
        Row.Get(5);
        Host.GoToRecord(Row);
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored5');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'stored1;stored2;stored3;stored4;typed;stored6;stored7;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusContent_Rows7To1_Value()
    var
        Row: Record "ALT Universal";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Content";
        Seen: Text;
    begin
        Initialize(7);
        Host.OpenEdit();
        Row.Get(1);
        Host.GoToRecord(Row);
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentContent_Rows2To2_Value()
    var
        Row: Record "ALT Universal";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Content";
        Seen: Text;
    begin
        Initialize(2);
        Host.OpenEdit();
        Row.Get(2);
        Host.GoToRecord(Row);
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored2');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'stored1;typed;');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentContent_Rows2To2_Visible()
    var
        Row: Record "ALT Universal";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Content";
        Seen: Text;
    begin
        Initialize(2);
        Host.OpenEdit();
        Row.Get(2);
        Host.GoToRecord(Row);
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored2');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'stored1;typed;');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentFactBox_Rows2To2_Value()
    var
        Row: Record "ALT Universal";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document FactBox";
        Seen: Text;
    begin
        Initialize(2);
        Host.OpenEdit();
        Row.Get(2);
        Host.GoToRecord(Row);
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored2');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'stored1;typed;');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentContent_Rows7To5_Value()
    var
        Row: Record "ALT Universal";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Content";
        Seen: Text;
    begin
        Initialize(7);
        Host.OpenEdit();
        Row.Get(5);
        Host.GoToRecord(Row);
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored5');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'stored1;stored2;stored3;stored4;typed;stored6;stored7;');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentContent_Rows7To1_Value()
    var
        Row: Record "ALT Universal";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Content";
        Seen: Text;
    begin
        Initialize(7);
        Host.OpenEdit();
        Row.Get(1);
        Host.GoToRecord(Row);
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Rows7To5_Visible()
    var
        Row: Record "ALT Universal";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Content";
        Seen: Text;
    begin
        Initialize(7);
        Host.OpenEdit();
        Row.Get(5);
        Host.GoToRecord(Row);
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored5');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'stored1;stored2;stored3;stored4;typed;stored6;stored7;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Rows7To1_Visible()
    var
        Row: Record "ALT Universal";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Content";
        Seen: Text;
    begin
        Initialize(7);
        Host.OpenEdit();
        Row.Get(1);
        Host.GoToRecord(Row);
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Rows7To5_NoCall()
    var
        Row: Record "ALT Universal";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Content";
        Seen: Text;
    begin
        Initialize(7);
        Host.OpenEdit();
        Row.Get(5);
        Host.GoToRecord(Row);
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := 'none';
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored5');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('call', 'none');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;stored2;stored3;stored4;stored5;stored6;stored7;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'stored1;stored2;stored3;stored4;typed;stored6;stored7;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Fields2_TypeFirst_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Fields2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed|other1;');
        Observer.Expect('row close', 'typed|other1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Fields2_TypeFirst_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Fields2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed|other1;');
        Observer.Expect('row close', 'typed|other1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Fields2_TypeSecond_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Fields2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Other.Value());
        Host.Other.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Other.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'other1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:stored1|typed;');
        Observer.Expect('row close', 'stored1|typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Fields2_TypeSecond_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Fields2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Other.Value());
        Host.Other.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Other.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'other1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:stored1|typed;');
        Observer.Expect('row close', 'stored1|typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Fields7_TypeFirst_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Fields7";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed|other1;');
        Observer.Expect('row close', 'typed|other1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Fields7_TypeFifth_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Fields7";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Other.Value());
        Host.Other.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Other.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'other1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:stored1|typed;');
        Observer.Expect('row close', 'stored1|typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Fields7_TypeFifth_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Fields7";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Other.Value());
        Host.Other.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Other.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'other1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:stored1|typed;');
        Observer.Expect('row close', 'stored1|typed;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Fields2_TypeFirst_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Fields2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed|other1;');
        Observer.Expect('row close', 'typed|other1;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Fields2_TypeFirst_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Fields2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed|other1;');
        Observer.Expect('row close', 'typed|other1;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Fields2_TypeSecond_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Fields2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Other.Value());
        Host.Other.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Other.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'other1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:stored1|typed;');
        Observer.Expect('row close', 'stored1|typed;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Fields2_TypeSecond_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Fields2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Other.Value());
        Host.Other.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Other.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'other1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:stored1|typed;');
        Observer.Expect('row close', 'stored1|typed;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Fields7_TypeFirst_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Fields7";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed|other1;');
        Observer.Expect('row close', 'typed|other1;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Fields7_TypeFifth_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Fields7";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Other.Value());
        Host.Other.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Other.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'other1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:stored1|typed;');
        Observer.Expect('row close', 'stored1|typed;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Fields7_TypeFifth_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Fields7";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Other.Value());
        Host.Other.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Other.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'other1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:stored1|typed;');
        Observer.Expect('row close', 'stored1|typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Fields2_TypeFirst_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Fields2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed|other1;');
        Observer.Expect('row close', 'typed|other1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Fields2_TypeFirst_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Fields2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed|other1;');
        Observer.Expect('row close', 'typed|other1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Fields2_TypeSecond_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Fields2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Other.Value());
        Host.Other.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Other.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'other1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:stored1|typed;');
        Observer.Expect('row close', 'stored1|typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Fields2_TypeSecond_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Fields2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Other.Value());
        Host.Other.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Other.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'other1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:stored1|typed;');
        Observer.Expect('row close', 'stored1|typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Fields7_TypeFirst_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Fields7";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed|other1;');
        Observer.Expect('row close', 'typed|other1;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Fields7_TypeFifth_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Fields7";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Other.Value());
        Host.Other.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Other.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'other1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:stored1|typed;');
        Observer.Expect('row close', 'stored1|typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Fields7_TypeFifth_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Fields7";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Other.Value());
        Host.Other.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Other.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'other1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:stored1|typed;');
        Observer.Expect('row close', 'stored1|typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Fields7_TypeFirst_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Fields7";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed|other1;');
        Observer.Expect('row close', 'typed|other1;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Fields2_TypeSecond_NoCall()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Fields2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Other.Value());
        Host.Other.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := 'none';
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Other.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'other1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'none');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:stored1|typed;');
        Observer.Expect('row close', 'stored1|typed;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Fields7_TypeFifth_NoCall()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Fields7";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Other.Value());
        Host.Other.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredBoth());
        ClearLastError();
        Seen := 'none';
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredBoth());
        Observer.Observe('typed field', Host.Other.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredBoth());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'other1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1|other1;');
        Observer.Expect('call', 'none');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1|other1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:stored1|typed;');
        Observer.Expect('row close', 'stored1|typed;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Parts2_First_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Parts2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub1.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Parts2_First_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Parts2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub1.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure CardFactBox_Parts2_First_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Parts2 FactBox";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub1.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Parts2_Second_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Parts2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub2.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Parts2_Second_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Parts2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub2.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure CardFactBox_Parts2_Second_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Parts2 FactBox";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub2.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Parts7_First_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Parts7";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub1.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Parts7_Seventh_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Parts7";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub7.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusContent_Parts2_First_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Parts2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub1.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusContent_Parts2_First_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Parts2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub1.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusFactBox_Parts2_First_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Parts2 FactBox";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub1.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusContent_Parts2_Second_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Parts2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub2.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusContent_Parts2_Second_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Parts2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub2.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusFactBox_Parts2_Second_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Parts2 FactBox";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub2.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusContent_Parts7_First_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Parts7";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub1.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusContent_Parts7_Seventh_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Parts7";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub7.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentContent_Parts2_First_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Parts2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub1.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentContent_Parts2_First_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Parts2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub1.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentFactBox_Parts2_First_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Parts2 FactBox";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub1.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentContent_Parts2_Second_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Parts2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub2.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentContent_Parts2_Second_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Parts2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub2.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentFactBox_Parts2_Second_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Parts2 FactBox";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub2.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentContent_Parts7_First_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Parts7";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub1.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentContent_Parts7_Seventh_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Parts7";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub7.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Parts7_Fourth_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Parts7";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub4.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Parts7_Seventh_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Parts7";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub7.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Parts2_NoCall()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Parts2";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := 'none';
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'none');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Parts7_NoCall()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Parts7";
        Seen: Text;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('log open', Log.Take());
        Observer.Observe('before', Host.Note.Value());
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := 'none';
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('typed field', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log open', '');
        Observer.Expect('before', 'stored1');
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored1;');
        Observer.Expect('call', 'none');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored1;');
        Observer.Expect('typed field', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed;');
        Observer.Verify();
    end;
}
