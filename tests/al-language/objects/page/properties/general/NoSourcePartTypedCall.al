// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Universal (60000), SH Trace (53001);
//   NoSourcePartTypedCallPages.al
// Probe: does the first call on a part WITHOUT a source table save the host's typed, unsaved edit (al-runner panics there)?
//   For a part with a source table and no link, corpus PR 2213 measured: a part in the content area saves, a FactBox does not.
//   Cells <Host><Placement>_Typed_<call>: hosts Card, ListPlus, Document; the part in the Content area or in FactBoxes;
//   after OpenEdit and Note.SetValue, the first call is a part field's Value(), the part's Visible(), or none (control).
//   Observed: the answer, the host's OnModifyRecord log and the stored row after the SetValue, after the call and after Close.
// Result: on BC 27.5, 28.5 and 29.0 (CI), the same values on all three: neither measured first call saves the typed edit, in the content
//   area or in FactBoxes, on a Card, a ListPlus and a Document host, for a first call of Value() or Visible(). Value() reads the part's text and Visible() answers Yes
//   with no error, OnModifyRecord does not run at the call and the stored row keeps its value; Close() runs OnModifyRecord
//   once and stores the typed text. The control without a call gives the same log and rows.
// Not measured: OpenNew, other first calls (Editable(), First(), New()), a failing save, a typed page variable, host and part
//   triggers beyond the host's OnModifyRecord and the part's OnOpenPage.

codeunit 62580 "LT NSC Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Row: Record "ALT Universal";
    begin
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row."Text Field" := 'stored';
        Row.Insert();
        Log.Reset();
    end;

    local procedure StoredNote(): Text
    var
        Row: Record "ALT Universal";
    begin
        Row.Get(1);
        exit(Row."Text Field");
    end;

    [Test]
    procedure CardContent_Typed_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Content";
        Seen: Text;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored');
        Observer.Expect('note', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Typed_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Content";
        Seen: Text;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored');
        Observer.Expect('note', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed');
        Observer.Verify();
    end;

    [Test]
    procedure CardContent_Typed_NoCall()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Content";
        Seen: Text;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := 'none';
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored');
        Observer.Expect('call', 'none');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored');
        Observer.Expect('note', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed');
        Observer.Verify();
    end;

    [Test]
    procedure CardFactBox_Typed_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card FactBox";
        Seen: Text;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored');
        Observer.Expect('note', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed');
        Observer.Verify();
    end;

    [Test]
    procedure CardFactBox_Typed_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card FactBox";
        Seen: Text;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored');
        Observer.Expect('note', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed');
        Observer.Verify();
    end;

    [Test]
    procedure CardFactBox_Typed_NoCall()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card FactBox";
        Seen: Text;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := 'none';
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored');
        Observer.Expect('call', 'none');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored');
        Observer.Expect('note', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusContent_Typed_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Content";
        Seen: Text;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored');
        Observer.Expect('note', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusContent_Typed_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Content";
        Seen: Text;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored');
        Observer.Expect('note', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusContent_Typed_NoCall()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Content";
        Seen: Text;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := 'none';
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored');
        Observer.Expect('call', 'none');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored');
        Observer.Expect('note', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusFactBox_Typed_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus FactBox";
        Seen: Text;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored');
        Observer.Expect('note', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusFactBox_Typed_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus FactBox";
        Seen: Text;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored');
        Observer.Expect('note', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusFactBox_Typed_NoCall()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus FactBox";
        Seen: Text;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := 'none';
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored');
        Observer.Expect('call', 'none');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored');
        Observer.Expect('note', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentContent_Typed_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Content";
        Seen: Text;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored');
        Observer.Expect('note', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentContent_Typed_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Content";
        Seen: Text;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored');
        Observer.Expect('note', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentContent_Typed_NoCall()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Content";
        Seen: Text;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := 'none';
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored');
        Observer.Expect('call', 'none');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored');
        Observer.Expect('note', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentFactBox_Typed_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document FactBox";
        Seen: Text;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Host.Sub.PartNote.Value();
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored');
        Observer.Expect('call', 'note');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored');
        Observer.Expect('note', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentFactBox_Typed_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document FactBox";
        Seen: Text;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := Format(Host.Sub.Visible());
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored');
        Observer.Expect('note', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentFactBox_Typed_NoCall()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document FactBox";
        Seen: Text;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        ClearLastError();
        Seen := 'none';
        Observer.Observe('call', Seen);
        Observer.ObserveError('call');
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Expect('log set', '');
        Observer.Expect('row set', 'stored');
        Observer.Expect('call', 'none');
        Observer.Expect('call|text', '');
        Observer.Expect('call|code', '');
        Observer.Expect('log call', '');
        Observer.Expect('row call', 'stored');
        Observer.Expect('note', 'typed');
        Observer.Expect('log close', 'OnModify:typed;');
        Observer.Expect('row close', 'typed');
        Observer.Verify();
    end;
}
