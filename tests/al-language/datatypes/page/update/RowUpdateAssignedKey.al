// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), PGU Row (91001, RowUpdateObjects.al); own table 95265, codeunits 95299 and 95306, pages 95267 to 95274
// local object: the pages' own triggers, table triggers and row behavior are under test
// Probe: measured on BC 28.5; the corpus CI matrix (27.5, 28.5, 29.0) runs the same literals.
// Facts: a page action assigns a key to Rec (sometimes also Name) and then calls CurrPage.Update(true) or CurrPage.SaveRecord(). The sister files
//   RowUpdate*.al cover the key alone with Update on List and NavigatePage without any trigger; this file covers the neighbors of that shape.
//   Rows 1, 2, 3 (Grp 1, in the page filter) and row 4 (Grp 2) are committed first; the page shows row 1.
//   Reading: err = what the action raised, shown = the row the test page shows after the action, rec = Rec after the call inside the action,
//   next / prev = answer and row of TestPage.Next then Previous, rows = every row of the table (Id=Name), trg = the page and table triggers that ran
//   during the action and the two moves (gc = OnAfterGetCurrRecord, pm = OnModifyRecord, pi = OnInsertRecord, tm = table OnModify, tr = table
//   OnRename), close = triggers that ran at Close, end = every row after Close. A variant name ending in "p" is the page over PGU Row (no table
//   trigger, no OnModifyRecord), "t" the page over PGU Key Row (OnModify, OnRename and OnModifyRecord); k1 = key of row 3, k2 = no such key (99).

table 95265 "PGU Key Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Grp; Integer) { }
        field(3; Name; Text[20]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "PGU Key Log";
    begin
        Log.Add('tm(' + Format(xRec.Id) + '>' + Format(Rec.Id) + '/' + Rec.Name + ')');
    end;

    trigger OnRename()
    var
        Log: Codeunit "PGU Key Log";
    begin
        Log.Add('tr(' + Format(xRec.Id) + '>' + Format(Rec.Id) + '/' + Rec.Name + ')');
    end;
}

codeunit 95299 "PGU Key Log"
{
    SingleInstance = true;

    var
        Events: Text;
        RecAfter: Text;
        NewKey: Integer;
        SetName: Boolean;
        Save: Boolean;

    procedure Reset(KeyValue: Integer; AlsoName: Boolean; UseSaveRecord: Boolean)
    begin
        Events := '';
        RecAfter := '';
        NewKey := KeyValue;
        SetName := AlsoName;
        Save := UseSaveRecord;
    end;

    procedure Add(Entry: Text)
    begin
        Events += Entry + ' ';
    end;

    procedure Take() Taken: Text
    begin
        Taken := DelChr(Events, '>', ' ');
        Events := '';
    end;

    procedure Assign(var Row: Record "PGU Row")
    begin
        Row.Id := NewKey;
        if SetName then
            Row.Name := 'X';
    end;

    procedure AssignTrg(var Row: Record "PGU Key Row")
    begin
        Row.Id := NewKey;
        if SetName then
            Row.Name := 'X';
    end;

    procedure UseSave(): Boolean
    begin
        exit(Save);
    end;

    procedure After(Id: Integer; Name: Text)
    begin
        RecAfter := Format(Id) + '/' + Name;
    end;

    procedure RecText(): Text
    begin
        exit(RecAfter);
    end;
}

page 95267 "PGU Key List"
{
    PageType = List;
    SourceTable = "PGU Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PGU Key Log";
                begin
                    Log.Assign(Rec);
                    if Log.UseSave() then
                        CurrPage.SaveRecord()
                    else
                        CurrPage.Update(true);
                    Log.After(Rec.Id, Rec.Name);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange(Grp, 1);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGU Key Log";
    begin
        Log.Add('gc(' + Format(Rec.Id) + ')');
    end;
}

page 95268 "PGU Key Card"
{
    PageType = Card;
    SourceTable = "PGU Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PGU Key Log";
                begin
                    Log.Assign(Rec);
                    if Log.UseSave() then
                        CurrPage.SaveRecord()
                    else
                        CurrPage.Update(true);
                    Log.After(Rec.Id, Rec.Name);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange(Grp, 1);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGU Key Log";
    begin
        Log.Add('gc(' + Format(Rec.Id) + ')');
    end;
}

page 95269 "PGU Key Document"
{
    PageType = Document;
    SourceTable = "PGU Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PGU Key Log";
                begin
                    Log.Assign(Rec);
                    CurrPage.Update(true);
                    Log.After(Rec.Id, Rec.Name);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange(Grp, 1);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGU Key Log";
    begin
        Log.Add('gc(' + Format(Rec.Id) + ')');
    end;
}

page 95270 "PGU Key Worksheet"
{
    PageType = Worksheet;
    SourceTable = "PGU Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PGU Key Log";
                begin
                    Log.Assign(Rec);
                    CurrPage.Update(true);
                    Log.After(Rec.Id, Rec.Name);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange(Grp, 1);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGU Key Log";
    begin
        Log.Add('gc(' + Format(Rec.Id) + ')');
    end;
}

page 95271 "PGU Key Part"
{
    PageType = ListPart;
    SourceTable = "PGU Row";
    ApplicationArea = All;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PGU Key Log";
                begin
                    Log.Assign(Rec);
                    CurrPage.Update(true);
                    Log.After(Rec.Id, Rec.Name);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange(Grp, 1);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGU Key Log";
    begin
        Log.Add('gc(' + Format(Rec.Id) + ')');
    end;
}

page 95272 "PGU Key Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "PGU Key Part") { ApplicationArea = All; }
        }
    }
}

page 95273 "PGU Key Trg List"
{
    PageType = List;
    SourceTable = "PGU Key Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PGU Key Log";
                begin
                    Log.AssignTrg(Rec);
                    if Log.UseSave() then
                        CurrPage.SaveRecord()
                    else
                        CurrPage.Update(true);
                    Log.After(Rec.Id, Rec.Name);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange(Grp, 1);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGU Key Log";
    begin
        Log.Add('gc(' + Format(Rec.Id) + ')');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "PGU Key Log";
    begin
        Log.Add('pi(' + Format(Rec.Id) + '/' + Rec.Name + ')');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "PGU Key Log";
    begin
        Log.Add('pm(' + Format(xRec.Id) + '>' + Format(Rec.Id) + '/' + Rec.Name + ')');
        exit(true);
    end;
}

page 95274 "PGU Key Trg Card"
{
    PageType = Card;
    SourceTable = "PGU Key Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PGU Key Log";
                begin
                    Log.AssignTrg(Rec);
                    CurrPage.Update(true);
                    Log.After(Rec.Id, Rec.Name);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange(Grp, 1);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGU Key Log";
    begin
        Log.Add('gc(' + Format(Rec.Id) + ')');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "PGU Key Log";
    begin
        Log.Add('pi(' + Format(Rec.Id) + '/' + Rec.Name + ')');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "PGU Key Log";
    begin
        Log.Add('pm(' + Format(xRec.Id) + '>' + Format(Rec.Id) + '/' + Rec.Name + ')');
        exit(true);
    end;
}

codeunit 95306 "PGU AssignKey Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PGU Key Log";

    local procedure Setup(KeyValue: Integer; AlsoName: Boolean; UseSaveRecord: Boolean)
    var
        Row: Record "PGU Row";
        TrgRow: Record "PGU Key Row";
        I: Integer;
    begin
        Row.DeleteAll();
        TrgRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.Id := I;
            Row.Grp := 1;
            if I = 4 then
                Row.Grp := 2;
            Row.Name := 'N' + Format(I);
            Row.Insert();
            TrgRow.TransferFields(Row);
            TrgRow.Insert();
        end;
        Commit();
        Log.Reset(KeyValue, AlsoName, UseSaveRecord);
        ClearLastError();
    end;

    local procedure Err(): Text
    begin
        if GetLastErrorText() = 'NOERR' then
            exit('none');
        exit(GetLastErrorCode() + ':' + CopyStr(GetLastErrorText(), 1, 150));
    end;

    local procedure Rows(Trg: Boolean) Result: Text
    var
        Row: Record "PGU Row";
        TrgRow: Record "PGU Key Row";
    begin
        if Trg then begin
            if TrgRow.FindSet() then
                repeat
                    Result += Format(TrgRow.Id) + '=' + TrgRow.Name + ',';
                until TrgRow.Next() = 0;
        end else
            if Row.FindSet() then
                repeat
                    Result += Format(Row.Id) + '=' + Row.Name + ',';
                until Row.Next() = 0;
    end;

    local procedure List(KeyValue: Integer; AlsoName: Boolean; UseSaveRecord: Boolean; Typed: Boolean) Result: Text
    var
        TP: TestPage "PGU Key List";
        Moved: Boolean;
    begin
        Setup(KeyValue, AlsoName, UseSaveRecord);
        TP.OpenEdit();
        if Typed then
            TP.Name.SetValue('typed');
        Log.Take();
        asserterror
        begin
            TP.Go.Invoke();
            Commit();
            Error('NOERR');
        end;
        Result := 'err=' + Err() + ' shown=' + TP.Id.Value() + '/' + TP.Name.Value() + ' rec=' + Log.RecText();
        Moved := TP.Next();
        Result += ' next=' + Format(Moved) + ':' + TP.Id.Value() + '/' + TP.Name.Value();
        Moved := TP.Previous();
        Result += ' prev=' + Format(Moved) + ':' + TP.Id.Value() + '/' + TP.Name.Value();
        Result += ' rows=' + Rows(false) + ' trg=' + Log.Take();
        TP.Close();
        Result += ' close=' + Log.Take() + ' end=' + Rows(false);
    end;

    local procedure TrgList(KeyValue: Integer; AlsoName: Boolean; UseSaveRecord: Boolean; Typed: Boolean) Result: Text
    var
        TP: TestPage "PGU Key Trg List";
        Moved: Boolean;
    begin
        Setup(KeyValue, AlsoName, UseSaveRecord);
        TP.OpenEdit();
        if Typed then
            TP.Name.SetValue('typed');
        Log.Take();
        asserterror
        begin
            TP.Go.Invoke();
            Commit();
            Error('NOERR');
        end;
        Result := 'err=' + Err() + ' shown=' + TP.Id.Value() + '/' + TP.Name.Value() + ' rec=' + Log.RecText();
        Moved := TP.Next();
        Result += ' next=' + Format(Moved) + ':' + TP.Id.Value() + '/' + TP.Name.Value();
        Moved := TP.Previous();
        Result += ' prev=' + Format(Moved) + ':' + TP.Id.Value() + '/' + TP.Name.Value();
        Result += ' rows=' + Rows(true) + ' trg=' + Log.Take();
        TP.Close();
        Result += ' close=' + Log.Take() + ' end=' + Rows(true);
    end;

    local procedure Card(KeyValue: Integer; AlsoName: Boolean; UseSaveRecord: Boolean) Result: Text
    var
        TP: TestPage "PGU Key Card";
        Moved: Boolean;
    begin
        Setup(KeyValue, AlsoName, UseSaveRecord);
        TP.OpenEdit();
        Log.Take();
        asserterror
        begin
            TP.Go.Invoke();
            Commit();
            Error('NOERR');
        end;
        Result := 'err=' + Err() + ' shown=' + TP.Id.Value() + '/' + TP.Name.Value() + ' rec=' + Log.RecText();
        Moved := TP.Next();
        Result += ' next=' + Format(Moved) + ':' + TP.Id.Value() + '/' + TP.Name.Value();
        Moved := TP.Previous();
        Result += ' prev=' + Format(Moved) + ':' + TP.Id.Value() + '/' + TP.Name.Value();
        Result += ' rows=' + Rows(false) + ' trg=' + Log.Take();
        TP.Close();
        Result += ' close=' + Log.Take() + ' end=' + Rows(false);
    end;

    local procedure TrgCard(KeyValue: Integer; AlsoName: Boolean; UseSaveRecord: Boolean) Result: Text
    var
        TP: TestPage "PGU Key Trg Card";
        Moved: Boolean;
    begin
        Setup(KeyValue, AlsoName, UseSaveRecord);
        TP.OpenEdit();
        Log.Take();
        asserterror
        begin
            TP.Go.Invoke();
            Commit();
            Error('NOERR');
        end;
        Result := 'err=' + Err() + ' shown=' + TP.Id.Value() + '/' + TP.Name.Value() + ' rec=' + Log.RecText();
        Moved := TP.Next();
        Result += ' next=' + Format(Moved) + ':' + TP.Id.Value() + '/' + TP.Name.Value();
        Moved := TP.Previous();
        Result += ' prev=' + Format(Moved) + ':' + TP.Id.Value() + '/' + TP.Name.Value();
        Result += ' rows=' + Rows(true) + ' trg=' + Log.Take();
        TP.Close();
        Result += ' close=' + Log.Take() + ' end=' + Rows(true);
    end;

    local procedure Document(KeyValue: Integer) Result: Text
    var
        TP: TestPage "PGU Key Document";
        Moved: Boolean;
    begin
        Setup(KeyValue, false, false);
        TP.OpenEdit();
        Log.Take();
        asserterror
        begin
            TP.Go.Invoke();
            Commit();
            Error('NOERR');
        end;
        Result := 'err=' + Err() + ' shown=' + TP.Id.Value() + '/' + TP.Name.Value() + ' rec=' + Log.RecText();
        Moved := TP.Next();
        Result += ' next=' + Format(Moved) + ':' + TP.Id.Value() + '/' + TP.Name.Value();
        Moved := TP.Previous();
        Result += ' prev=' + Format(Moved) + ':' + TP.Id.Value() + '/' + TP.Name.Value();
        Result += ' rows=' + Rows(false) + ' trg=' + Log.Take();
        TP.Close();
        Result += ' close=' + Log.Take() + ' end=' + Rows(false);
    end;

    local procedure Worksheet(KeyValue: Integer) Result: Text
    var
        TP: TestPage "PGU Key Worksheet";
        Moved: Boolean;
    begin
        Setup(KeyValue, false, false);
        TP.OpenEdit();
        Log.Take();
        asserterror
        begin
            TP.Go.Invoke();
            Commit();
            Error('NOERR');
        end;
        Result := 'err=' + Err() + ' shown=' + TP.Id.Value() + '/' + TP.Name.Value() + ' rec=' + Log.RecText();
        Moved := TP.Next();
        Result += ' next=' + Format(Moved) + ':' + TP.Id.Value() + '/' + TP.Name.Value();
        Moved := TP.Previous();
        Result += ' prev=' + Format(Moved) + ':' + TP.Id.Value() + '/' + TP.Name.Value();
        Result += ' rows=' + Rows(false) + ' trg=' + Log.Take();
        TP.Close();
        Result += ' close=' + Log.Take() + ' end=' + Rows(false);
    end;

    local procedure Part(KeyValue: Integer) Result: Text
    var
        TP: TestPage "PGU Key Host";
        Moved: Boolean;
    begin
        Setup(KeyValue, false, false);
        TP.OpenEdit();
        Log.Take();
        asserterror
        begin
            TP.Lines.Go.Invoke();
            Commit();
            Error('NOERR');
        end;
        Result := 'err=' + Err() + ' shown=' + TP.Lines.Id.Value() + '/' + TP.Lines.Name.Value() + ' rec=' + Log.RecText();
        Moved := TP.Lines.Next();
        Result += ' next=' + Format(Moved) + ':' + TP.Lines.Id.Value() + '/' + TP.Lines.Name.Value();
        Moved := TP.Lines.Previous();
        Result += ' prev=' + Format(Moved) + ':' + TP.Lines.Id.Value() + '/' + TP.Lines.Name.Value();
        Result += ' rows=' + Rows(false) + ' trg=' + Log.Take();
        TP.Close();
        Result += ' close=' + Log.Take() + ' end=' + Rows(false);
    end;

    // The action left row 1 on the page and no row changed; only what Rec holds after the call differs between cells.
    local procedure Unchanged(RecAfter: Text): Text
    begin
        exit('err=none shown=1/N1 rec=' + RecAfter + ' next=Yes:2/N2 prev=Yes:1/N1 rows=1=N1,2=N2,3=N3,4=N4, trg=gc(1) gc(2) gc(1) close= end=1=N1,2=N2,3=N3,4=N4,');
    end;

    // The value typed on row 1 before the action is saved on row 1; SaveTriggers are the save triggers that ran during the action.
    local procedure TypedSaved(SaveTriggers: Text): Text
    begin
        exit('err=none shown=1/typed rec=1/typed next=Yes:2/N2 prev=Yes:1/typed rows=1=typed,2=N2,3=N3,4=N4, trg=' + SaveTriggers + 'gc(1) gc(2) gc(1) close= end=1=typed,2=N2,3=N3,4=N4,');
    end;

    [Test]
    procedure KeyOnly_List_OtherKey_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('k1p', List(3, false, false, false));
        Observer.Expect('k1p', Unchanged('1/N1'));
        Observer.Verify();
    end;

    [Test]
    procedure KeyName_List_OtherKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('k1p', List(3, true, false, false));
        Observer.Observe('k1t', TrgList(3, true, false, false));
        Observer.Expect('k1p', Unchanged('1/X'));
        Observer.Expect('k1t', Unchanged('1/X'));
        Observer.Verify();
    end;

    [Test]
    procedure KeyName_List_NoSuchKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('k2p', List(99, true, false, false));
        Observer.Observe('k2t', TrgList(99, true, false, false));
        Observer.Expect('k2p', Unchanged('1/X'));
        Observer.Expect('k2t', Unchanged('1/X'));
        Observer.Verify();
    end;

    [Test]
    procedure KeyName_Card_OtherKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('k1p', Card(3, true, false));
        Observer.Observe('k1t', TrgCard(3, true, false));
        Observer.Expect('k1p', Unchanged('1/X'));
        Observer.Expect('k1t', Unchanged('1/X'));
        Observer.Verify();
    end;

    [Test]
    procedure KeyName_Card_NoSuchKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('k2p', Card(99, true, false));
        Observer.Observe('k2t', TrgCard(99, true, false));
        Observer.Expect('k2p', Unchanged('1/X'));
        Observer.Expect('k2t', Unchanged('1/X'));
        Observer.Verify();
    end;

    [Test]
    procedure Triggers_List_OtherKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('k1t', TrgList(3, false, false, false));
        Observer.Expect('k1t', Unchanged('1/N1'));
        Observer.Verify();
    end;

    [Test]
    procedure Triggers_List_NoSuchKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('k2t', TrgList(99, false, false, false));
        Observer.Expect('k2t', Unchanged('1/N1'));
        Observer.Verify();
    end;

    [Test]
    procedure Triggers_Card_OtherKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('k1t', TrgCard(3, false, false));
        Observer.Expect('k1t', Unchanged('1/N1'));
        Observer.Verify();
    end;

    [Test]
    procedure Triggers_Card_NoSuchKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('k2t', TrgCard(99, false, false));
        Observer.Expect('k2t', Unchanged('1/N1'));
        Observer.Verify();
    end;

    [Test]
    procedure KeyOnly_Card()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('k1p', Card(3, false, false));
        Observer.Observe('k2p', Card(99, false, false));
        Observer.Expect('k1p', Unchanged('1/N1'));
        Observer.Expect('k2p', Unchanged('1/N1'));
        Observer.Verify();
    end;

    [Test]
    procedure KeyOnly_Document()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('k1p', Document(3));
        Observer.Observe('k2p', Document(99));
        Observer.Expect('k1p', Unchanged('1/N1'));
        Observer.Expect('k2p', Unchanged('1/N1'));
        Observer.Verify();
    end;

    [Test]
    procedure KeyOnly_Worksheet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('k1p', Worksheet(3));
        Observer.Observe('k2p', Worksheet(99));
        Observer.Expect('k1p', Unchanged('1/N1'));
        Observer.Expect('k2p', Unchanged('1/N1'));
        Observer.Verify();
    end;

    [Test]
    procedure KeyOnly_ListPart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('k1p', Part(3));
        Observer.Observe('k2p', Part(99));
        Observer.Expect('k1p', Unchanged('1/N1'));
        Observer.Expect('k2p', Unchanged('1/N1'));
        Observer.Verify();
    end;

    [Test]
    procedure SaveRecord_List_OtherKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('k1p', List(3, false, true, false));
        Observer.Observe('k1t', TrgList(3, false, true, false));
        Observer.Expect('k1p', Unchanged('1/N1'));
        Observer.Expect('k1t', Unchanged('1/N1'));
        Observer.Verify();
    end;

    [Test]
    procedure SaveRecord_List_NoSuchKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('k2p', List(99, false, true, false));
        Observer.Observe('k2t', TrgList(99, false, true, false));
        Observer.Expect('k2p', Unchanged('1/N1'));
        Observer.Expect('k2t', Unchanged('1/N1'));
        Observer.Verify();
    end;

    [Test]
    procedure TypedValue_List_OtherKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('k1p', List(3, false, false, true));
        Observer.Observe('k1t', TrgList(3, false, false, true));
        Observer.Expect('k1p', TypedSaved(''));
        Observer.Expect('k1t', TypedSaved('pm(1>1/typed) tm(1>1/typed) '));
        Observer.Verify();
    end;

    [Test]
    procedure TypedValue_List_NoSuchKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('k2p', List(99, false, false, true));
        Observer.Observe('k2t', TrgList(99, false, false, true));
        Observer.Expect('k2p', TypedSaved(''));
        Observer.Expect('k2t', TypedSaved('pm(1>1/typed) tm(1>1/typed) '));
        Observer.Verify();
    end;
}
