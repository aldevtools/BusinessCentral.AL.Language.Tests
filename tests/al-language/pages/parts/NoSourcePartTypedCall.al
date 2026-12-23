// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Universal (60000); NoSourcePartTypedCallPages.al
// Probe: does the first call on a part WITHOUT a source table save the host's typed, unsaved edit (al-runner panics there)?
//   For a part with a source table and no link, corpus PR 2213 measured: a part in the content area saves, a FactBox does not.
//   Cells <Host><Placement>_Typed_<call>: hosts Card, ListPlus, Document; the part in the Content area or in FactBoxes;
//   after OpenEdit and Note.SetValue, the first call is a part field's Value(), the part's Visible(), or none (control).
//   Observed: the answer, the host's OnModifyRecord log and the stored row after the SetValue, after the call and after Close.
// Result: measuring (each cell ends with Observer.Finish).
// Not measured: OpenNew, other first calls (Editable(), First(), New()), a failing save, a typed page variable, host and part
//   triggers beyond the host's OnModifyRecord and the part's OnOpenPage.

codeunit 62580 "LT NSC Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT NSC Log";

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
        Ok: Boolean;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        Ok := TryValueCardContent(Host, Seen);
        if not Ok then
            Seen := 'ERR ' + GetLastErrorCode() + ' ' + GetLastErrorText();
        Observer.Observe('call', Seen);
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Finish();
    end;

    [Test]
    procedure CardContent_Typed_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Content";
        Seen: Text;
        Ok: Boolean;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        Ok := TryVisibleCardContent(Host, Seen);
        if not Ok then
            Seen := 'ERR ' + GetLastErrorCode() + ' ' + GetLastErrorText();
        Observer.Observe('call', Seen);
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Finish();
    end;

    [Test]
    procedure CardContent_Typed_NoCall()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card Content";
        Seen: Text;
        Ok: Boolean;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Finish();
    end;

    [Test]
    procedure CardFactBox_Typed_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card FactBox";
        Seen: Text;
        Ok: Boolean;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        Ok := TryValueCardFactBox(Host, Seen);
        if not Ok then
            Seen := 'ERR ' + GetLastErrorCode() + ' ' + GetLastErrorText();
        Observer.Observe('call', Seen);
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Finish();
    end;

    [Test]
    procedure CardFactBox_Typed_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card FactBox";
        Seen: Text;
        Ok: Boolean;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        Ok := TryVisibleCardFactBox(Host, Seen);
        if not Ok then
            Seen := 'ERR ' + GetLastErrorCode() + ' ' + GetLastErrorText();
        Observer.Observe('call', Seen);
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Finish();
    end;

    [Test]
    procedure CardFactBox_Typed_NoCall()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Card FactBox";
        Seen: Text;
        Ok: Boolean;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Finish();
    end;

    [Test]
    procedure ListPlusContent_Typed_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Content";
        Seen: Text;
        Ok: Boolean;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        Ok := TryValueListPlusContent(Host, Seen);
        if not Ok then
            Seen := 'ERR ' + GetLastErrorCode() + ' ' + GetLastErrorText();
        Observer.Observe('call', Seen);
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Finish();
    end;

    [Test]
    procedure ListPlusContent_Typed_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Content";
        Seen: Text;
        Ok: Boolean;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        Ok := TryVisibleListPlusContent(Host, Seen);
        if not Ok then
            Seen := 'ERR ' + GetLastErrorCode() + ' ' + GetLastErrorText();
        Observer.Observe('call', Seen);
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Finish();
    end;

    [Test]
    procedure ListPlusContent_Typed_NoCall()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus Content";
        Seen: Text;
        Ok: Boolean;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Finish();
    end;

    [Test]
    procedure ListPlusFactBox_Typed_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus FactBox";
        Seen: Text;
        Ok: Boolean;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        Ok := TryValueListPlusFactBox(Host, Seen);
        if not Ok then
            Seen := 'ERR ' + GetLastErrorCode() + ' ' + GetLastErrorText();
        Observer.Observe('call', Seen);
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Finish();
    end;

    [Test]
    procedure ListPlusFactBox_Typed_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus FactBox";
        Seen: Text;
        Ok: Boolean;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        Ok := TryVisibleListPlusFactBox(Host, Seen);
        if not Ok then
            Seen := 'ERR ' + GetLastErrorCode() + ' ' + GetLastErrorText();
        Observer.Observe('call', Seen);
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Finish();
    end;

    [Test]
    procedure ListPlusFactBox_Typed_NoCall()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC ListPlus FactBox";
        Seen: Text;
        Ok: Boolean;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Finish();
    end;

    [Test]
    procedure DocumentContent_Typed_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Content";
        Seen: Text;
        Ok: Boolean;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        Ok := TryValueDocumentContent(Host, Seen);
        if not Ok then
            Seen := 'ERR ' + GetLastErrorCode() + ' ' + GetLastErrorText();
        Observer.Observe('call', Seen);
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Finish();
    end;

    [Test]
    procedure DocumentContent_Typed_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Content";
        Seen: Text;
        Ok: Boolean;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        Ok := TryVisibleDocumentContent(Host, Seen);
        if not Ok then
            Seen := 'ERR ' + GetLastErrorCode() + ' ' + GetLastErrorText();
        Observer.Observe('call', Seen);
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Finish();
    end;

    [Test]
    procedure DocumentContent_Typed_NoCall()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document Content";
        Seen: Text;
        Ok: Boolean;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Finish();
    end;

    [Test]
    procedure DocumentFactBox_Typed_Value()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document FactBox";
        Seen: Text;
        Ok: Boolean;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        Ok := TryValueDocumentFactBox(Host, Seen);
        if not Ok then
            Seen := 'ERR ' + GetLastErrorCode() + ' ' + GetLastErrorText();
        Observer.Observe('call', Seen);
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Finish();
    end;

    [Test]
    procedure DocumentFactBox_Typed_Visible()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document FactBox";
        Seen: Text;
        Ok: Boolean;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        Ok := TryVisibleDocumentFactBox(Host, Seen);
        if not Ok then
            Seen := 'ERR ' + GetLastErrorCode() + ' ' + GetLastErrorText();
        Observer.Observe('call', Seen);
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Finish();
    end;

    [Test]
    procedure DocumentFactBox_Typed_NoCall()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT NSC Document FactBox";
        Seen: Text;
        Ok: Boolean;
    begin
        Initialize();
        Host.OpenEdit();
        Host.Note.SetValue('typed');
        Observer.Observe('log set', Log.Take());
        Observer.Observe('row set', StoredNote());
        Observer.Observe('log call', Log.Take());
        Observer.Observe('row call', StoredNote());
        Observer.Observe('note', Host.Note.Value());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Observe('row close', StoredNote());
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryValueCardContent(var Host: TestPage "LT NSC Card Content"; var Seen: Text)
    begin
        Seen := Host.Sub.PartNote.Value();
    end;

    [TryFunction]
    local procedure TryVisibleCardContent(var Host: TestPage "LT NSC Card Content"; var Seen: Text)
    begin
        Seen := Format(Host.Sub.Visible());
    end;

    [TryFunction]
    local procedure TryValueCardFactBox(var Host: TestPage "LT NSC Card FactBox"; var Seen: Text)
    begin
        Seen := Host.Sub.PartNote.Value();
    end;

    [TryFunction]
    local procedure TryVisibleCardFactBox(var Host: TestPage "LT NSC Card FactBox"; var Seen: Text)
    begin
        Seen := Format(Host.Sub.Visible());
    end;

    [TryFunction]
    local procedure TryValueListPlusContent(var Host: TestPage "LT NSC ListPlus Content"; var Seen: Text)
    begin
        Seen := Host.Sub.PartNote.Value();
    end;

    [TryFunction]
    local procedure TryVisibleListPlusContent(var Host: TestPage "LT NSC ListPlus Content"; var Seen: Text)
    begin
        Seen := Format(Host.Sub.Visible());
    end;

    [TryFunction]
    local procedure TryValueListPlusFactBox(var Host: TestPage "LT NSC ListPlus FactBox"; var Seen: Text)
    begin
        Seen := Host.Sub.PartNote.Value();
    end;

    [TryFunction]
    local procedure TryVisibleListPlusFactBox(var Host: TestPage "LT NSC ListPlus FactBox"; var Seen: Text)
    begin
        Seen := Format(Host.Sub.Visible());
    end;

    [TryFunction]
    local procedure TryValueDocumentContent(var Host: TestPage "LT NSC Document Content"; var Seen: Text)
    begin
        Seen := Host.Sub.PartNote.Value();
    end;

    [TryFunction]
    local procedure TryVisibleDocumentContent(var Host: TestPage "LT NSC Document Content"; var Seen: Text)
    begin
        Seen := Format(Host.Sub.Visible());
    end;

    [TryFunction]
    local procedure TryValueDocumentFactBox(var Host: TestPage "LT NSC Document FactBox"; var Seen: Text)
    begin
        Seen := Host.Sub.PartNote.Value();
    end;

    [TryFunction]
    local procedure TryVisibleDocumentFactBox(var Host: TestPage "LT NSC Document FactBox"; var Seen: Text)
    begin
        Seen := Format(Host.Sub.Visible());
    end;
}
