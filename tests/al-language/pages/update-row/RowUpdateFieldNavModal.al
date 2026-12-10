// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects tables 91001 and 91002, pages 91003 to 91007 (objects file), test codeunit 91011
// local object: the page's own row, filter and key behavior is under test
// Probe: al-runner issues 10563 and 10564; written against BC on the corpus CI matrix (27.5, 28.5, 29.0); every literal asserted below is what that tier produced.
// Facts: a page whose action changes Rec (a filter, the key fields, both or neither) and then calls CurrPage.Update(false) or CurrPage.Update(true).
//   Source: the virtual Field table (filtered to the fields of an own table: rows Id 1, Grp 2, Name 3, then the system fields) or an own table (rows 1, 2, 3
//   in the page filter, row 4 outside it). The page starts on row 1 (S1) or, after one Next, on row 2 (S2). Filter (F): 0 none, 1 the same filter again,
//   2 excludes the current row, 3 excludes the row the key names, 4 excludes every row. Key (K): 0 not assigned, 1 another visible row, 2 no such key
//   (99), 3 the current row's key again, 4 the empty key (0). Update(false) = suffix uF, Update(true) = uT. Reading: shown = the row the test page shows,
//   rec = Rec's key after CurrPage.Update inside the action, next / prev = answer and row of TestPage.Next then Previous, db = the rows of the table after.
//   Names: f<F>k<K>u<F|T>.
// Result (27.5, 28.5, 29.0, identical; virtual and own table, OpenView and RunModal with a ModalPageHandler, NavigatePage and List alike):
//   R1 Update(false): the row the page showed stays when it is still in the filtered view and the key assigned to Rec names a row of that view (also
//     the same key again). Assigning another visible key does not move the page.
//   R2 Update(false): when the key in Rec names no row of the filtered view (no such key, the empty key, a key the filter hides, the key of a row
//     the filter now excludes) the page shows the first row after that key, else the last row of the view. Over the Field table the row after
//     (table, 99) is a system field row; over the own table it is the last row.
//   R3 Update(false): when the shown row left the view and the key names a row of the view, the page shows the row of the key.
//   R4 Update(true): the assigned key is dropped (Rec is the shown row again); the page shows the row it showed, or, when the filter removed it, the first
//     row after it, else the last row.
//   R5 A filter that leaves no row shows a blank row (blank fields, Next and Previous answer false, no OnAfterGetCurrRecord), whatever the key and
//     Update(false) or Update(true). Rows are never changed in the table (Editable page included).
//   R6 After Update(false) Rec in the action keeps the assigned key (not the shown row); after Update(true) it is the shown row.
//   R7 OnAfterGetCurrRecord runs once after the update, with the shown row.
//   R8 Over the Field table Update(true) with an unchanged key (K0, K3) raises 'The Field table is read-only.' when the page has no
//     OnAfterGetCurrRecord trigger; the action stops there and the view does not change. With the trigger the call does not raise (see the
//     Trigger files).
// BC versions: 27, 28, 29

codeunit 91011 "PGU FieldNav Modal"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Reading: Text;

    local procedure Setup(Start: Integer; FilterOp: Integer; KeyOp: Integer; Upd: Boolean)
    var
        Row: Record "PGU Row";
        Cfg: Record "PGU Cfg";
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
        Row.Id := 4;
        Row.Grp := 2;
        Row.Name := 'N4';
        Row.Insert();
        Cfg.Id := 1;
        Cfg.FilterOp := FilterOp;
        Cfg.KeyOp := KeyOp;
        Cfg.Upd := Upd;
        Cfg.Cur := Start;
        if Start = 1 then
            Cfg.Other := 3
        else
            Cfg.Other := 1;
        Cfg.Insert();
    end;

    [TryFunction]
    local procedure TryGo(var TP: TestPage "PGU Field Nav")
    begin
        TP.Go.Invoke();
    end;

    local procedure Drive(var TP: TestPage "PGU Field Nav"; Start: Integer): Text
    var
        Cfg: Record "PGU Cfg";
        Row: Record "PGU Row";
        Result: Text;
        Ok: Boolean;
        Moved: Boolean;
    begin
        if Start = 2 then
            if not TP.Next() then
                exit('start failed');
        Ok := TryGo(TP);
        if not Ok then
            Result := 'err=' + GetLastErrorText() + ' ';
        Cfg.Get(1);
        Result += 'shown=' + TP.FieldName.Value() + '/' + TP.No.Value() + ' rec=' + Cfg.RecAfter;
        Moved := TP.Next();
        Result += ' next=' + Format(Moved) + ':' + TP.FieldName.Value() + '/' + TP.No.Value();
        Moved := TP.Previous();
        Result += ' prev=' + Format(Moved) + ':' + TP.FieldName.Value() + '/' + TP.No.Value();
        exit(Result);
    end;

    local procedure Read(Start: Integer; FilterOp: Integer; KeyOp: Integer; Upd: Boolean): Text
    begin
        Setup(Start, FilterOp, KeyOp, Upd);
        Reading := '';
        Page.RunModal(Page::"PGU Field Nav");
        exit(Reading);
    end;

    [ModalPageHandler]
    procedure Hnd(var TP: TestPage "PGU Field Nav")
    var
        Cfg: Record "PGU Cfg";
    begin
        Cfg.Get(1);
        Reading := Drive(TP, Cfg.Cur);
    end;

    [Test]
    [HandlerFunctions('Hnd')]
    procedure FieldNav_Modal_S1_F0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('f0k0uF', Read(1, 0, 0, false));
        Observer.Observe('f0k0uT', Read(1, 0, 0, true));
        Observer.Observe('f0k1uF', Read(1, 0, 1, false));
        Observer.Observe('f0k1uT', Read(1, 0, 1, true));
        Observer.Observe('f0k2uF', Read(1, 0, 2, false));
        Observer.Observe('f0k2uT', Read(1, 0, 2, true));
        Observer.Observe('f0k3uF', Read(1, 0, 3, false));
        Observer.Observe('f0k3uT', Read(1, 0, 3, true));
        Observer.Observe('f0k4uF', Read(1, 0, 4, false));
        Observer.Observe('f0k4uT', Read(1, 0, 4, true));
        Observer.Expect('f0k0uF', 'shown=Id/1 rec=Yes/1 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f0k0uT', 'err=The Field table is read-only. shown=Id/1 rec= next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f0k1uF', 'shown=Id/1 rec=Yes/3 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f0k1uT', 'shown=Id/1 rec=Yes/1 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f0k2uF', 'shown=$systemId/2000000000 rec=Yes/99 next=Yes:SystemCreatedAt/2000000001 prev=Yes:$systemId/2000000000');
        Observer.Expect('f0k2uT', 'shown=Id/1 rec=Yes/1 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f0k3uF', 'shown=Id/1 rec=Yes/1 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f0k3uT', 'err=The Field table is read-only. shown=Id/1 rec= next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f0k4uF', 'shown=Id/1 rec=No/0 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f0k4uT', 'shown=Id/1 rec=Yes/1 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('  Call stack:   "Probe Observer State"(CodeUnit 69163).Raise line 8 - PGU Page Row After Update by Probe version 1.0.0.0   "Probe Observer"(CodeUnit 69160).Finish line 6 - PGU Page Row After Update by Probe version 1.0.0.0   "PGU FieldNav Modal"(CodeUnit 91011).FieldNav_Modal_S1_F0 line 14 - PGU Page Row After Update by Probe version 1.0.0.0   "Test Runner - Mgt"(CodeUnit 130454).RunTests line 26 - Test Runner by Microsoft version 29.0.54011.59609   "Test Runner - Isol. Codeunit"(CodeUnit 130450).OnRun(Trigger) line 4 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunTests line 2 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunSelectedTests line 35 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunNextTest line 20 - Test Runner by Microsoft version 29.0.54011.59609   "Command Line Test Tool"(Page 130455)."RunNextTest - OnAction"(Trigger) line 7 - Test Runner by Microsoft version 29.0.54011.59609 ', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Hnd')]
    procedure FieldNav_Modal_S1_F1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('f1k0uF', Read(1, 1, 0, false));
        Observer.Observe('f1k0uT', Read(1, 1, 0, true));
        Observer.Observe('f1k1uF', Read(1, 1, 1, false));
        Observer.Observe('f1k1uT', Read(1, 1, 1, true));
        Observer.Observe('f1k2uF', Read(1, 1, 2, false));
        Observer.Observe('f1k2uT', Read(1, 1, 2, true));
        Observer.Observe('f1k3uF', Read(1, 1, 3, false));
        Observer.Observe('f1k3uT', Read(1, 1, 3, true));
        Observer.Observe('f1k4uF', Read(1, 1, 4, false));
        Observer.Observe('f1k4uT', Read(1, 1, 4, true));
        Observer.Expect('f1k0uF', 'shown=Id/1 rec=Yes/1 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f1k0uT', 'err=The Field table is read-only. shown=Id/1 rec= next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f1k1uF', 'shown=Id/1 rec=Yes/3 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f1k1uT', 'shown=Id/1 rec=Yes/1 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f1k2uF', 'shown=$systemId/2000000000 rec=Yes/99 next=Yes:SystemCreatedAt/2000000001 prev=Yes:$systemId/2000000000');
        Observer.Expect('f1k2uT', 'shown=Id/1 rec=Yes/1 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f1k3uF', 'shown=Id/1 rec=Yes/1 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f1k3uT', 'err=The Field table is read-only. shown=Id/1 rec= next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f1k4uF', 'shown=Id/1 rec=No/0 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f1k4uT', 'shown=Id/1 rec=Yes/1 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('  Call stack:   "Probe Observer State"(CodeUnit 69163).Raise line 8 - PGU Page Row After Update by Probe version 1.0.0.0   "Probe Observer"(CodeUnit 69160).Finish line 6 - PGU Page Row After Update by Probe version 1.0.0.0   "PGU FieldNav Modal"(CodeUnit 91011).FieldNav_Modal_S1_F1 line 14 - PGU Page Row After Update by Probe version 1.0.0.0   "Test Runner - Mgt"(CodeUnit 130454).RunTests line 26 - Test Runner by Microsoft version 29.0.54011.59609   "Test Runner - Isol. Codeunit"(CodeUnit 130450).OnRun(Trigger) line 4 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunTests line 2 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunSelectedTests line 35 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunNextTest line 20 - Test Runner by Microsoft version 29.0.54011.59609   "Command Line Test Tool"(Page 130455)."RunNextTest - OnAction"(Trigger) line 7 - Test Runner by Microsoft version 29.0.54011.59609 ', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Hnd')]
    procedure FieldNav_Modal_S1_F2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('f2k0uF', Read(1, 2, 0, false));
        Observer.Observe('f2k0uT', Read(1, 2, 0, true));
        Observer.Observe('f2k1uF', Read(1, 2, 1, false));
        Observer.Observe('f2k1uT', Read(1, 2, 1, true));
        Observer.Observe('f2k2uF', Read(1, 2, 2, false));
        Observer.Observe('f2k2uT', Read(1, 2, 2, true));
        Observer.Observe('f2k3uF', Read(1, 2, 3, false));
        Observer.Observe('f2k3uT', Read(1, 2, 3, true));
        Observer.Observe('f2k4uF', Read(1, 2, 4, false));
        Observer.Observe('f2k4uT', Read(1, 2, 4, true));
        Observer.Expect('f2k0uF', 'shown=Grp/2 rec=Yes/1 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f2k0uT', 'err=The Field table is read-only. shown=Id/1 rec= next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f2k1uF', 'shown=Name/3 rec=Yes/3 next=Yes:$systemId/2000000000 prev=Yes:Name/3');
        Observer.Expect('f2k1uT', 'shown=Grp/2 rec=Yes/1 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f2k2uF', 'shown=$systemId/2000000000 rec=Yes/99 next=Yes:SystemCreatedAt/2000000001 prev=Yes:$systemId/2000000000');
        Observer.Expect('f2k2uT', 'shown=Grp/2 rec=Yes/1 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f2k3uF', 'shown=Grp/2 rec=Yes/1 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f2k3uT', 'err=The Field table is read-only. shown=Id/1 rec= next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f2k4uF', 'shown=Grp/2 rec=No/0 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f2k4uT', 'shown=Grp/2 rec=Yes/1 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('  Call stack:   "Probe Observer State"(CodeUnit 69163).Raise line 8 - PGU Page Row After Update by Probe version 1.0.0.0   "Probe Observer"(CodeUnit 69160).Finish line 6 - PGU Page Row After Update by Probe version 1.0.0.0   "PGU FieldNav Modal"(CodeUnit 91011).FieldNav_Modal_S1_F2 line 14 - PGU Page Row After Update by Probe version 1.0.0.0   "Test Runner - Mgt"(CodeUnit 130454).RunTests line 26 - Test Runner by Microsoft version 29.0.54011.59609   "Test Runner - Isol. Codeunit"(CodeUnit 130450).OnRun(Trigger) line 4 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunTests line 2 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunSelectedTests line 35 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunNextTest line 20 - Test Runner by Microsoft version 29.0.54011.59609   "Command Line Test Tool"(Page 130455)."RunNextTest - OnAction"(Trigger) line 7 - Test Runner by Microsoft version 29.0.54011.59609 ', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Hnd')]
    procedure FieldNav_Modal_S1_F3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('f3k0uF', Read(1, 3, 0, false));
        Observer.Observe('f3k0uT', Read(1, 3, 0, true));
        Observer.Observe('f3k1uF', Read(1, 3, 1, false));
        Observer.Observe('f3k1uT', Read(1, 3, 1, true));
        Observer.Observe('f3k2uF', Read(1, 3, 2, false));
        Observer.Observe('f3k2uT', Read(1, 3, 2, true));
        Observer.Observe('f3k3uF', Read(1, 3, 3, false));
        Observer.Observe('f3k3uT', Read(1, 3, 3, true));
        Observer.Observe('f3k4uF', Read(1, 3, 4, false));
        Observer.Observe('f3k4uT', Read(1, 3, 4, true));
        Observer.Expect('f3k0uF', 'shown=Id/1 rec=Yes/1 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f3k0uT', 'err=The Field table is read-only. shown=Id/1 rec= next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f3k1uF', 'shown=$systemId/2000000000 rec=Yes/3 next=Yes:SystemCreatedAt/2000000001 prev=Yes:$systemId/2000000000');
        Observer.Expect('f3k1uT', 'shown=Id/1 rec=Yes/1 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f3k2uF', 'shown=$systemId/2000000000 rec=Yes/99 next=Yes:SystemCreatedAt/2000000001 prev=Yes:$systemId/2000000000');
        Observer.Expect('f3k2uT', 'shown=Id/1 rec=Yes/1 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f3k3uF', 'shown=Id/1 rec=Yes/1 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f3k3uT', 'err=The Field table is read-only. shown=Id/1 rec= next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f3k4uF', 'shown=Id/1 rec=No/0 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f3k4uT', 'shown=Id/1 rec=Yes/1 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('  Call stack:   "Probe Observer State"(CodeUnit 69163).Raise line 8 - PGU Page Row After Update by Probe version 1.0.0.0   "Probe Observer"(CodeUnit 69160).Finish line 6 - PGU Page Row After Update by Probe version 1.0.0.0   "PGU FieldNav Modal"(CodeUnit 91011).FieldNav_Modal_S1_F3 line 14 - PGU Page Row After Update by Probe version 1.0.0.0   "Test Runner - Mgt"(CodeUnit 130454).RunTests line 26 - Test Runner by Microsoft version 29.0.54011.59609   "Test Runner - Isol. Codeunit"(CodeUnit 130450).OnRun(Trigger) line 4 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunTests line 2 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunSelectedTests line 35 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunNextTest line 20 - Test Runner by Microsoft version 29.0.54011.59609   "Command Line Test Tool"(Page 130455)."RunNextTest - OnAction"(Trigger) line 7 - Test Runner by Microsoft version 29.0.54011.59609 ', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Hnd')]
    procedure FieldNav_Modal_S1_F4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('f4k0uF', Read(1, 4, 0, false));
        Observer.Observe('f4k0uT', Read(1, 4, 0, true));
        Observer.Observe('f4k1uF', Read(1, 4, 1, false));
        Observer.Observe('f4k1uT', Read(1, 4, 1, true));
        Observer.Observe('f4k2uF', Read(1, 4, 2, false));
        Observer.Observe('f4k2uT', Read(1, 4, 2, true));
        Observer.Observe('f4k3uF', Read(1, 4, 3, false));
        Observer.Observe('f4k3uT', Read(1, 4, 3, true));
        Observer.Observe('f4k4uF', Read(1, 4, 4, false));
        Observer.Observe('f4k4uT', Read(1, 4, 4, true));
        Observer.Expect('f4k0uF', 'shown=/ rec=Yes/1 next=No:/ prev=No:/');
        Observer.Expect('f4k0uT', 'err=The Field table is read-only. shown=Id/1 rec= next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f4k1uF', 'shown=/ rec=Yes/3 next=No:/ prev=No:/');
        Observer.Expect('f4k1uT', 'shown=/ rec=Yes/1 next=No:/ prev=No:/');
        Observer.Expect('f4k2uF', 'shown=/ rec=Yes/99 next=No:/ prev=No:/');
        Observer.Expect('f4k2uT', 'shown=/ rec=Yes/1 next=No:/ prev=No:/');
        Observer.Expect('f4k3uF', 'shown=/ rec=Yes/1 next=No:/ prev=No:/');
        Observer.Expect('f4k3uT', 'err=The Field table is read-only. shown=Id/1 rec= next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f4k4uF', 'shown=/ rec=No/0 next=No:/ prev=No:/');
        Observer.Expect('f4k4uT', 'shown=/ rec=Yes/1 next=No:/ prev=No:/');
        Observer.Expect('  Call stack:   "Probe Observer State"(CodeUnit 69163).Raise line 8 - PGU Page Row After Update by Probe version 1.0.0.0   "Probe Observer"(CodeUnit 69160).Finish line 6 - PGU Page Row After Update by Probe version 1.0.0.0   "PGU FieldNav Modal"(CodeUnit 91011).FieldNav_Modal_S1_F4 line 14 - PGU Page Row After Update by Probe version 1.0.0.0   "Test Runner - Mgt"(CodeUnit 130454).RunTests line 26 - Test Runner by Microsoft version 29.0.54011.59609   "Test Runner - Isol. Codeunit"(CodeUnit 130450).OnRun(Trigger) line 4 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunTests line 2 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunSelectedTests line 35 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunNextTest line 20 - Test Runner by Microsoft version 29.0.54011.59609   "Command Line Test Tool"(Page 130455)."RunNextTest - OnAction"(Trigger) line 7 - Test Runner by Microsoft version 29.0.54011.59609 ', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Hnd')]
    procedure FieldNav_Modal_S2_F0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('f0k0uF', Read(2, 0, 0, false));
        Observer.Observe('f0k0uT', Read(2, 0, 0, true));
        Observer.Observe('f0k1uF', Read(2, 0, 1, false));
        Observer.Observe('f0k1uT', Read(2, 0, 1, true));
        Observer.Observe('f0k2uF', Read(2, 0, 2, false));
        Observer.Observe('f0k2uT', Read(2, 0, 2, true));
        Observer.Observe('f0k3uF', Read(2, 0, 3, false));
        Observer.Observe('f0k3uT', Read(2, 0, 3, true));
        Observer.Observe('f0k4uF', Read(2, 0, 4, false));
        Observer.Observe('f0k4uT', Read(2, 0, 4, true));
        Observer.Expect('f0k0uF', 'shown=Grp/2 rec=Yes/2 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f0k0uT', 'err=The Field table is read-only. shown=Grp/2 rec= next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f0k1uF', 'shown=Grp/2 rec=Yes/1 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f0k1uT', 'shown=Grp/2 rec=Yes/2 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f0k2uF', 'shown=$systemId/2000000000 rec=Yes/99 next=Yes:SystemCreatedAt/2000000001 prev=Yes:$systemId/2000000000');
        Observer.Expect('f0k2uT', 'shown=Grp/2 rec=Yes/2 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f0k3uF', 'shown=Grp/2 rec=Yes/2 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f0k3uT', 'err=The Field table is read-only. shown=Grp/2 rec= next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f0k4uF', 'shown=Id/1 rec=No/0 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f0k4uT', 'shown=Grp/2 rec=Yes/2 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('  Call stack:   "Probe Observer State"(CodeUnit 69163).Raise line 8 - PGU Page Row After Update by Probe version 1.0.0.0   "Probe Observer"(CodeUnit 69160).Finish line 6 - PGU Page Row After Update by Probe version 1.0.0.0   "PGU FieldNav Modal"(CodeUnit 91011).FieldNav_Modal_S2_F0 line 14 - PGU Page Row After Update by Probe version 1.0.0.0   "Test Runner - Mgt"(CodeUnit 130454).RunTests line 26 - Test Runner by Microsoft version 29.0.54011.59609   "Test Runner - Isol. Codeunit"(CodeUnit 130450).OnRun(Trigger) line 4 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunTests line 2 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunSelectedTests line 35 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunNextTest line 20 - Test Runner by Microsoft version 29.0.54011.59609   "Command Line Test Tool"(Page 130455)."RunNextTest - OnAction"(Trigger) line 7 - Test Runner by Microsoft version 29.0.54011.59609 ', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Hnd')]
    procedure FieldNav_Modal_S2_F1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('f1k0uF', Read(2, 1, 0, false));
        Observer.Observe('f1k0uT', Read(2, 1, 0, true));
        Observer.Observe('f1k1uF', Read(2, 1, 1, false));
        Observer.Observe('f1k1uT', Read(2, 1, 1, true));
        Observer.Observe('f1k2uF', Read(2, 1, 2, false));
        Observer.Observe('f1k2uT', Read(2, 1, 2, true));
        Observer.Observe('f1k3uF', Read(2, 1, 3, false));
        Observer.Observe('f1k3uT', Read(2, 1, 3, true));
        Observer.Observe('f1k4uF', Read(2, 1, 4, false));
        Observer.Observe('f1k4uT', Read(2, 1, 4, true));
        Observer.Expect('f1k0uF', 'shown=Grp/2 rec=Yes/2 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f1k0uT', 'err=The Field table is read-only. shown=Grp/2 rec= next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f1k1uF', 'shown=Grp/2 rec=Yes/1 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f1k1uT', 'shown=Grp/2 rec=Yes/2 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f1k2uF', 'shown=$systemId/2000000000 rec=Yes/99 next=Yes:SystemCreatedAt/2000000001 prev=Yes:$systemId/2000000000');
        Observer.Expect('f1k2uT', 'shown=Grp/2 rec=Yes/2 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f1k3uF', 'shown=Grp/2 rec=Yes/2 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f1k3uT', 'err=The Field table is read-only. shown=Grp/2 rec= next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f1k4uF', 'shown=Id/1 rec=No/0 next=Yes:Grp/2 prev=Yes:Id/1');
        Observer.Expect('f1k4uT', 'shown=Grp/2 rec=Yes/2 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('  Call stack:   "Probe Observer State"(CodeUnit 69163).Raise line 8 - PGU Page Row After Update by Probe version 1.0.0.0   "Probe Observer"(CodeUnit 69160).Finish line 6 - PGU Page Row After Update by Probe version 1.0.0.0   "PGU FieldNav Modal"(CodeUnit 91011).FieldNav_Modal_S2_F1 line 14 - PGU Page Row After Update by Probe version 1.0.0.0   "Test Runner - Mgt"(CodeUnit 130454).RunTests line 26 - Test Runner by Microsoft version 29.0.54011.59609   "Test Runner - Isol. Codeunit"(CodeUnit 130450).OnRun(Trigger) line 4 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunTests line 2 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunSelectedTests line 35 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunNextTest line 20 - Test Runner by Microsoft version 29.0.54011.59609   "Command Line Test Tool"(Page 130455)."RunNextTest - OnAction"(Trigger) line 7 - Test Runner by Microsoft version 29.0.54011.59609 ', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Hnd')]
    procedure FieldNav_Modal_S2_F2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('f2k0uF', Read(2, 2, 0, false));
        Observer.Observe('f2k0uT', Read(2, 2, 0, true));
        Observer.Observe('f2k1uF', Read(2, 2, 1, false));
        Observer.Observe('f2k1uT', Read(2, 2, 1, true));
        Observer.Observe('f2k2uF', Read(2, 2, 2, false));
        Observer.Observe('f2k2uT', Read(2, 2, 2, true));
        Observer.Observe('f2k3uF', Read(2, 2, 3, false));
        Observer.Observe('f2k3uT', Read(2, 2, 3, true));
        Observer.Observe('f2k4uF', Read(2, 2, 4, false));
        Observer.Observe('f2k4uT', Read(2, 2, 4, true));
        Observer.Expect('f2k0uF', 'shown=Name/3 rec=Yes/2 next=Yes:$systemId/2000000000 prev=Yes:Name/3');
        Observer.Expect('f2k0uT', 'err=The Field table is read-only. shown=Grp/2 rec= next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f2k1uF', 'shown=Id/1 rec=Yes/1 next=Yes:Name/3 prev=Yes:Id/1');
        Observer.Expect('f2k1uT', 'shown=Name/3 rec=Yes/2 next=Yes:$systemId/2000000000 prev=Yes:Name/3');
        Observer.Expect('f2k2uF', 'shown=$systemId/2000000000 rec=Yes/99 next=Yes:SystemCreatedAt/2000000001 prev=Yes:$systemId/2000000000');
        Observer.Expect('f2k2uT', 'shown=Name/3 rec=Yes/2 next=Yes:$systemId/2000000000 prev=Yes:Name/3');
        Observer.Expect('f2k3uF', 'shown=Name/3 rec=Yes/2 next=Yes:$systemId/2000000000 prev=Yes:Name/3');
        Observer.Expect('f2k3uT', 'err=The Field table is read-only. shown=Grp/2 rec= next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f2k4uF', 'shown=Id/1 rec=No/0 next=Yes:Name/3 prev=Yes:Id/1');
        Observer.Expect('f2k4uT', 'shown=Name/3 rec=Yes/2 next=Yes:$systemId/2000000000 prev=Yes:Name/3');
        Observer.Expect('  Call stack:   "Probe Observer State"(CodeUnit 69163).Raise line 8 - PGU Page Row After Update by Probe version 1.0.0.0   "Probe Observer"(CodeUnit 69160).Finish line 6 - PGU Page Row After Update by Probe version 1.0.0.0   "PGU FieldNav Modal"(CodeUnit 91011).FieldNav_Modal_S2_F2 line 14 - PGU Page Row After Update by Probe version 1.0.0.0   "Test Runner - Mgt"(CodeUnit 130454).RunTests line 26 - Test Runner by Microsoft version 29.0.54011.59609   "Test Runner - Isol. Codeunit"(CodeUnit 130450).OnRun(Trigger) line 4 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunTests line 2 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunSelectedTests line 35 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunNextTest line 20 - Test Runner by Microsoft version 29.0.54011.59609   "Command Line Test Tool"(Page 130455)."RunNextTest - OnAction"(Trigger) line 7 - Test Runner by Microsoft version 29.0.54011.59609 ', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Hnd')]
    procedure FieldNav_Modal_S2_F3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('f3k0uF', Read(2, 3, 0, false));
        Observer.Observe('f3k0uT', Read(2, 3, 0, true));
        Observer.Observe('f3k1uF', Read(2, 3, 1, false));
        Observer.Observe('f3k1uT', Read(2, 3, 1, true));
        Observer.Observe('f3k2uF', Read(2, 3, 2, false));
        Observer.Observe('f3k2uT', Read(2, 3, 2, true));
        Observer.Observe('f3k3uF', Read(2, 3, 3, false));
        Observer.Observe('f3k3uT', Read(2, 3, 3, true));
        Observer.Observe('f3k4uF', Read(2, 3, 4, false));
        Observer.Observe('f3k4uT', Read(2, 3, 4, true));
        Observer.Expect('f3k0uF', 'shown=Grp/2 rec=Yes/2 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f3k0uT', 'err=The Field table is read-only. shown=Grp/2 rec= next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f3k1uF', 'shown=Grp/2 rec=Yes/1 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f3k1uT', 'shown=Grp/2 rec=Yes/2 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f3k2uF', 'shown=$systemId/2000000000 rec=Yes/99 next=Yes:SystemCreatedAt/2000000001 prev=Yes:$systemId/2000000000');
        Observer.Expect('f3k2uT', 'shown=Grp/2 rec=Yes/2 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f3k3uF', 'shown=Grp/2 rec=Yes/2 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f3k3uT', 'err=The Field table is read-only. shown=Grp/2 rec= next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f3k4uF', 'shown=Grp/2 rec=No/0 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f3k4uT', 'shown=Grp/2 rec=Yes/2 next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('  Call stack:   "Probe Observer State"(CodeUnit 69163).Raise line 8 - PGU Page Row After Update by Probe version 1.0.0.0   "Probe Observer"(CodeUnit 69160).Finish line 6 - PGU Page Row After Update by Probe version 1.0.0.0   "PGU FieldNav Modal"(CodeUnit 91011).FieldNav_Modal_S2_F3 line 14 - PGU Page Row After Update by Probe version 1.0.0.0   "Test Runner - Mgt"(CodeUnit 130454).RunTests line 26 - Test Runner by Microsoft version 29.0.54011.59609   "Test Runner - Isol. Codeunit"(CodeUnit 130450).OnRun(Trigger) line 4 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunTests line 2 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunSelectedTests line 35 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunNextTest line 20 - Test Runner by Microsoft version 29.0.54011.59609   "Command Line Test Tool"(Page 130455)."RunNextTest - OnAction"(Trigger) line 7 - Test Runner by Microsoft version 29.0.54011.59609 ', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Hnd')]
    procedure FieldNav_Modal_S2_F4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('f4k0uF', Read(2, 4, 0, false));
        Observer.Observe('f4k0uT', Read(2, 4, 0, true));
        Observer.Observe('f4k1uF', Read(2, 4, 1, false));
        Observer.Observe('f4k1uT', Read(2, 4, 1, true));
        Observer.Observe('f4k2uF', Read(2, 4, 2, false));
        Observer.Observe('f4k2uT', Read(2, 4, 2, true));
        Observer.Observe('f4k3uF', Read(2, 4, 3, false));
        Observer.Observe('f4k3uT', Read(2, 4, 3, true));
        Observer.Observe('f4k4uF', Read(2, 4, 4, false));
        Observer.Observe('f4k4uT', Read(2, 4, 4, true));
        Observer.Expect('f4k0uF', 'shown=/ rec=Yes/2 next=No:/ prev=No:/');
        Observer.Expect('f4k0uT', 'err=The Field table is read-only. shown=Grp/2 rec= next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f4k1uF', 'shown=/ rec=Yes/1 next=No:/ prev=No:/');
        Observer.Expect('f4k1uT', 'shown=/ rec=Yes/2 next=No:/ prev=No:/');
        Observer.Expect('f4k2uF', 'shown=/ rec=Yes/99 next=No:/ prev=No:/');
        Observer.Expect('f4k2uT', 'shown=/ rec=Yes/2 next=No:/ prev=No:/');
        Observer.Expect('f4k3uF', 'shown=/ rec=Yes/2 next=No:/ prev=No:/');
        Observer.Expect('f4k3uT', 'err=The Field table is read-only. shown=Grp/2 rec= next=Yes:Name/3 prev=Yes:Grp/2');
        Observer.Expect('f4k4uF', 'shown=/ rec=No/0 next=No:/ prev=No:/');
        Observer.Expect('f4k4uT', 'shown=/ rec=Yes/2 next=No:/ prev=No:/');
        Observer.Expect('  Call stack:   "Probe Observer State"(CodeUnit 69163).Raise line 8 - PGU Page Row After Update by Probe version 1.0.0.0   "Probe Observer"(CodeUnit 69160).Finish line 6 - PGU Page Row After Update by Probe version 1.0.0.0   "PGU FieldNav Modal"(CodeUnit 91011).FieldNav_Modal_S2_F4 line 14 - PGU Page Row After Update by Probe version 1.0.0.0   "Test Runner - Mgt"(CodeUnit 130454).RunTests line 26 - Test Runner by Microsoft version 29.0.54011.59609   "Test Runner - Isol. Codeunit"(CodeUnit 130450).OnRun(Trigger) line 4 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunTests line 2 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunSelectedTests line 35 - Test Runner by Microsoft version 29.0.54011.59609   "Test Suite Mgt."(CodeUnit 130456).RunNextTest line 20 - Test Runner by Microsoft version 29.0.54011.59609   "Command Line Test Tool"(Page 130455)."RunNextTest - OnAction"(Trigger) line 7 - Test Runner by Microsoft version 29.0.54011.59609 ', '');
        Observer.Verify();
    end;

}
