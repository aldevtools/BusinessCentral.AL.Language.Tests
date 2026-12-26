// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-lookup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects of LookupCloseOnlyObjects.al (prefix LKC): the log codeunit, the setup codeunit, the host and lookup pages and the related tables
// Probe: al-runner issue 10499. The lookup of a TableRelation field from the repeater of a List page opened with OpenEdit, started from a NEW row, where the
//   ModalPageHandler of the lookup page only calls Close() on it (no GoToKey, no read, no OK, no Cancel). The question: which AL code runs between Lookup()
//   and the return of the handler, and what state is left. Every trigger and subscriber of the fixtures writes a short entry to the log codeunit; the log is
//   asserted with the markers 'M:before' (before Lookup()), 'H:start' and 'H:end' (handler) and 'M:after' (after Lookup()). Each test asserts: 'lookup' (the error
//   code of Lookup(), none when it came back), 'log' (up to the return of Lookup()), 'field' (what the field shows after it), 'host' (the stored rows of the host
//   table after it, key=field), 'rel' (rows of the related table), 'close' (the error code of List.Close()), 'log2' (the entries written by List.Close()), 'host2'
//   (the stored host rows after the host page was closed), 'rel2'. Where a test sets values first: 'key set' and 'set' (the error code of SetValue).
// Facts (BC 29), the Pages cells (host: plain List, new blank row, key not typed; related table with one row): Lookup() comes back without an error in every
//   cell, the field stays blank, nothing is stored in the host table (not at the return of Lookup(), not at List.Close()), the related table is unchanged.
//   Does NOT run (the log holds only the markers and the handler): the actions of the lookup page (OnAction, promoted actionrefs, RunObject with RunPageLink), a views block,
//   the page named in CardPageId (its OnOpenPage, OnAfterGetRecord, OnAssistEdit and action), the OnInsert, OnModify, OnDelete and OnRename of the related table, the OnValidate
//   and OnLookup of its fields, its procedures, the triggers of a control with Visible = false, subscribers to the events of the related table, the triggers of a table
//   extension, a FlowField shown on the page, a page extension that only adds a field. Runs, in this order: OnInit, OnOpenPage, OnAfterGetRecord for the row (all before the
//   handler), then OnQueryClosePage (CloseAction LookupOK) and OnClosePage when the handler calls Close(); the same for the triggers of a page extension (OnOpenPage, OnAfterGetRecord,
//   OnQueryClosePage, OnClosePage) and for subscribers to OnOpenPageEvent, OnAfterGetRecordEvent and OnClosePageEvent. OnAfterGetCurrRecord does NOT run in this flow (page, page
//   extension and OnAfterGetCurrRecordEvent subscriber alike). The whole-page cells (b11, b12) log them all, with and without Editable = false, the same.
// Facts (BC 29), the State cells (lookup page "b11" has Editable = false, "b12" has not; both log OnInit, OnOpenPage, OnAfterGetRecord, OnQueryClosePage, OnClosePage; "b0" has no code): the
//   log of the lookup page is the same with and without Editable = false. OnAfterGetRecord runs once for each related row before the handler starts, and once more for the first row after the
//   handler started when the table has 3 rows (and after the 50 rows: C1 again); with one row it runs once, with none not at all. A held value typed into the new row with SetValue is kept and shown
//   when a row has it (C1), and raises TestValidation at SetValue when no row has it (ZZ, or C1 with an empty related table); the lookup page then runs one OnAfterGetRecord more for the row
//   with the held value. Lookup() comes back without an error in every cell and never changes the field. A new row with the key N1 typed is stored only at List.Close() (host2); a new untouched row is
//   not stored, except when SetValue of a non-key field came first: that stores a row with a blank key at once (before the lookup; also when SetValue raises TestValidation), and the field value is
//   in it at List.Close(). A stored row (H1, GoToKey) keeps its values, also when the value has no row.
// Facts (BC 29), the Host cells (lookup page "b0", no code; the log of the host is what these cells show): the host triggers that run before Lookup() on a new row of "LKC HostL List" are
//   OnOpenPage, OnNewRecord, OnAfterGetCurrRecord, OnNewRecord, OnAfterGetCurrRecord; typing the key runs the OnValidate of the key field; Lookup() itself runs none of the host triggers (no OnValidate of the
//   field, no OnInsertRecord, no table OnInsert) and the field shows what it showed before. At List.Close() a new untouched row runs OnQueryClosePage and OnClosePage and is not stored; a row with the key typed
//   runs OnInsertRecord and the table's OnInsert first and is stored. The OnLookup trigger of a table field and the OnLookup trigger of a page control run INSTEAD of the lookup page: the handler is not called and
//   Lookup() comes back without an error (a ModalPageHandler registered for those cells makes the test end with "The following UI handlers were not executed", so these five cells register none). Visible bound to a variable that is false does not stop the lookup. The key field of the host table as the looked-up field, a host table extension with its own
//   relation field and a page extension of the host behave as the plain host; their triggers (X:) run at the same places. A host table with 3 rows and List.New() stores the typed row at the close.
// Facts (BC 29), the Customer cells: the lookup page of the base application ("Customer Lookup", 33) behaves as the bare page "b0" and the logging page "b11" of the state cells: Lookup() comes back
//   without an error, OnOpenPage runs, OnAfterGetRecord runs for each customer (the same counts as there), the page closes; the Customer Card never opens and no event of the Customer table is raised. The host field,
//   the typed values, the stored rows and the log of the host are the same as for the plain lookup pages. The customers of the database are kept and restored by each test (codeunit "LKC Cust Keep").
// local object: none of its own besides the fixtures of LookupCloseOnlyObjects.al (the hosts, the lookup pages and the related tables are what the cells vary)
// BC versions: 27, 28, 29 by CI

codeunit 63398 "LKC Lookup Close Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LKC Log";
        Setup: Codeunit "LKC Setup";

    local procedure Outcome(Ok: Boolean): Text
    var
        Code: Text;
    begin
        if Ok then
            exit('none');
        Code := GetLastErrorCode();
        ClearLastError();
        exit(Code);
    end;

    local procedure Shown(Ok: Boolean; Value: Text): Text
    begin
        if Ok then
            exit(Value);
        ClearLastError();
        exit('read failed');
    end;

    local procedure SeedCustomers(Rows: Integer)
    var
        Customer: Record Customer;
        i: Integer;
    begin
        for i := 1 to Rows do begin
            Customer.Init();
            Customer."No." := 'C' + Format(i);
            Customer.Name := 'Customer ' + Format(i);
            Customer.Insert(false);
        end;
    end;

    [TryFunction]
    local procedure TryLookup_P_R_a1(var List: TestPage "LKC Host List")
    begin
        List.R_a1.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_a1(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_a1.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_a1(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_a1.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_a2(var List: TestPage "LKC Host List")
    begin
        List.R_a2.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_a2(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_a2.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_a2(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_a2.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_a3(var List: TestPage "LKC Host List")
    begin
        List.R_a3.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_a3(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_a3.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_a3(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_a3.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_a4(var List: TestPage "LKC Host List")
    begin
        List.R_a4.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_a4(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_a4.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_a4(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_a4.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_a5(var List: TestPage "LKC Host List")
    begin
        List.R_a5.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_a5(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_a5.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_a5(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_a5.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_a6(var List: TestPage "LKC Host List")
    begin
        List.R_a6.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_a6(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_a6.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_a6(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_a6.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_a7(var List: TestPage "LKC Host List")
    begin
        List.R_a7.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_a7(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_a7.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_a7(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_a7.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_a8(var List: TestPage "LKC Host List")
    begin
        List.R_a8.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_a8(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_a8.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_a8(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_a8.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_a9(var List: TestPage "LKC Host List")
    begin
        List.R_a9.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_a9(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_a9.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_a9(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_a9.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_a10(var List: TestPage "LKC Host List")
    begin
        List.R_a10.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_a10(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_a10.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_a10(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_a10.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_a11(var List: TestPage "LKC Host List")
    begin
        List.R_a11.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_a11(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_a11.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_a11(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_a11.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_a12(var List: TestPage "LKC Host List")
    begin
        List.R_a12.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_a12(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_a12.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_a12(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_a12.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_b0(var List: TestPage "LKC Host List")
    begin
        List.R_b0.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_b0(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_b0.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_b0(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_b0.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_b1(var List: TestPage "LKC Host List")
    begin
        List.R_b1.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_b1(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_b1.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_b1(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_b1.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_b2(var List: TestPage "LKC Host List")
    begin
        List.R_b2.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_b2(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_b2.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_b2(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_b2.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_b3(var List: TestPage "LKC Host List")
    begin
        List.R_b3.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_b3(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_b3.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_b3(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_b3.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_b4(var List: TestPage "LKC Host List")
    begin
        List.R_b4.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_b4(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_b4.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_b4(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_b4.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_b5(var List: TestPage "LKC Host List")
    begin
        List.R_b5.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_b5(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_b5.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_b5(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_b5.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_b6(var List: TestPage "LKC Host List")
    begin
        List.R_b6.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_b6(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_b6.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_b6(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_b6.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_b7(var List: TestPage "LKC Host List")
    begin
        List.R_b7.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_b7(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_b7.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_b7(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_b7.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_b8(var List: TestPage "LKC Host List")
    begin
        List.R_b8.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_b8(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_b8.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_b8(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_b8.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_b9(var List: TestPage "LKC Host List")
    begin
        List.R_b9.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_b9(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_b9.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_b9(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_b9.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_b10(var List: TestPage "LKC Host List")
    begin
        List.R_b10.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_b10(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_b10.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_b10(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_b10.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_b11(var List: TestPage "LKC Host List")
    begin
        List.R_b11.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_b11(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_b11.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_b11(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_b11.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_R_b12(var List: TestPage "LKC Host List")
    begin
        List.R_b12.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_R_b12(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List.R_b12.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_R_b12(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List.R_b12.Value();
    end;

    [TryFunction]
    local procedure TryLookup_P_No(var List: TestPage "LKC Host List")
    begin
        List."No.".Lookup();
    end;

    [TryFunction]
    local procedure TrySet_P_No(var List: TestPage "LKC Host List"; NewValue: Text)
    begin
        List."No.".SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_P_No(var List: TestPage "LKC Host List"; var Shown: Text)
    begin
        Shown := List."No.".Value();
    end;

    [TryFunction]
    local procedure TryClose_P(var List: TestPage "LKC Host List")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryLookup_L_Ref(var List: TestPage "LKC HostL List")
    begin
        List.Ref.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_L_Ref(var List: TestPage "LKC HostL List"; NewValue: Text)
    begin
        List.Ref.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_L_Ref(var List: TestPage "LKC HostL List"; var Shown: Text)
    begin
        Shown := List.Ref.Value();
    end;

    [TryFunction]
    local procedure TryLookup_L_Ref2(var List: TestPage "LKC HostL List")
    begin
        List.Ref2.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_L_Ref2(var List: TestPage "LKC HostL List"; NewValue: Text)
    begin
        List.Ref2.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_L_Ref2(var List: TestPage "LKC HostL List"; var Shown: Text)
    begin
        Shown := List.Ref2.Value();
    end;

    [TryFunction]
    local procedure TryLookup_L_No(var List: TestPage "LKC HostL List")
    begin
        List."No.".Lookup();
    end;

    [TryFunction]
    local procedure TrySet_L_No(var List: TestPage "LKC HostL List"; NewValue: Text)
    begin
        List."No.".SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_L_No(var List: TestPage "LKC HostL List"; var Shown: Text)
    begin
        Shown := List."No.".Value();
    end;

    [TryFunction]
    local procedure TryClose_L(var List: TestPage "LKC HostL List")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryLookup_LK_Ref(var List: TestPage "LKC HostL Lk")
    begin
        List.Ref.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_LK_Ref(var List: TestPage "LKC HostL Lk"; NewValue: Text)
    begin
        List.Ref.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_LK_Ref(var List: TestPage "LKC HostL Lk"; var Shown: Text)
    begin
        Shown := List.Ref.Value();
    end;

    [TryFunction]
    local procedure TryLookup_LK_No(var List: TestPage "LKC HostL Lk")
    begin
        List."No.".Lookup();
    end;

    [TryFunction]
    local procedure TrySet_LK_No(var List: TestPage "LKC HostL Lk"; NewValue: Text)
    begin
        List."No.".SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_LK_No(var List: TestPage "LKC HostL Lk"; var Shown: Text)
    begin
        Shown := List."No.".Value();
    end;

    [TryFunction]
    local procedure TryClose_LK(var List: TestPage "LKC HostL Lk")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryLookup_VF_Ref(var List: TestPage "LKC HostL VisF")
    begin
        List.Ref.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_VF_Ref(var List: TestPage "LKC HostL VisF"; NewValue: Text)
    begin
        List.Ref.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_VF_Ref(var List: TestPage "LKC HostL VisF"; var Shown: Text)
    begin
        Shown := List.Ref.Value();
    end;

    [TryFunction]
    local procedure TryLookup_VF_No(var List: TestPage "LKC HostL VisF")
    begin
        List."No.".Lookup();
    end;

    [TryFunction]
    local procedure TrySet_VF_No(var List: TestPage "LKC HostL VisF"; NewValue: Text)
    begin
        List."No.".SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_VF_No(var List: TestPage "LKC HostL VisF"; var Shown: Text)
    begin
        Shown := List."No.".Value();
    end;

    [TryFunction]
    local procedure TryClose_VF(var List: TestPage "LKC HostL VisF")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryLookup_VT_Ref(var List: TestPage "LKC HostL VisT")
    begin
        List.Ref.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_VT_Ref(var List: TestPage "LKC HostL VisT"; NewValue: Text)
    begin
        List.Ref.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_VT_Ref(var List: TestPage "LKC HostL VisT"; var Shown: Text)
    begin
        Shown := List.Ref.Value();
    end;

    [TryFunction]
    local procedure TryLookup_VT_No(var List: TestPage "LKC HostL VisT")
    begin
        List."No.".Lookup();
    end;

    [TryFunction]
    local procedure TrySet_VT_No(var List: TestPage "LKC HostL VisT"; NewValue: Text)
    begin
        List."No.".SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_VT_No(var List: TestPage "LKC HostL VisT"; var Shown: Text)
    begin
        Shown := List."No.".Value();
    end;

    [TryFunction]
    local procedure TryClose_VT(var List: TestPage "LKC HostL VisT")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryLookup_K_Code(var List: TestPage "LKC HostK List")
    begin
        List.Code.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_K_Code(var List: TestPage "LKC HostK List"; NewValue: Text)
    begin
        List.Code.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_K_Code(var List: TestPage "LKC HostK List"; var Shown: Text)
    begin
        Shown := List.Code.Value();
    end;

    [TryFunction]
    local procedure TryClose_K(var List: TestPage "LKC HostK List")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryLookup_X_Ref(var List: TestPage "LKC HostX List")
    begin
        List.Ref.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_X_Ref(var List: TestPage "LKC HostX List"; NewValue: Text)
    begin
        List.Ref.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_X_Ref(var List: TestPage "LKC HostX List"; var Shown: Text)
    begin
        Shown := List.Ref.Value();
    end;

    [TryFunction]
    local procedure TryLookup_X_ExtRef(var List: TestPage "LKC HostX List")
    begin
        List.ExtRef.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_X_ExtRef(var List: TestPage "LKC HostX List"; NewValue: Text)
    begin
        List.ExtRef.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_X_ExtRef(var List: TestPage "LKC HostX List"; var Shown: Text)
    begin
        Shown := List.ExtRef.Value();
    end;

    [TryFunction]
    local procedure TryLookup_X_No(var List: TestPage "LKC HostX List")
    begin
        List."No.".Lookup();
    end;

    [TryFunction]
    local procedure TrySet_X_No(var List: TestPage "LKC HostX List"; NewValue: Text)
    begin
        List."No.".SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_X_No(var List: TestPage "LKC HostX List"; var Shown: Text)
    begin
        Shown := List."No.".Value();
    end;

    [TryFunction]
    local procedure TryClose_X(var List: TestPage "LKC HostX List")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryLookup_W_Ref(var List: TestPage "LKC HostW List")
    begin
        List.Ref.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_W_Ref(var List: TestPage "LKC HostW List"; NewValue: Text)
    begin
        List.Ref.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_W_Ref(var List: TestPage "LKC HostW List"; var Shown: Text)
    begin
        Shown := List.Ref.Value();
    end;

    [TryFunction]
    local procedure TryLookup_W_No(var List: TestPage "LKC HostW List")
    begin
        List."No.".Lookup();
    end;

    [TryFunction]
    local procedure TrySet_W_No(var List: TestPage "LKC HostW List"; NewValue: Text)
    begin
        List."No.".SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_W_No(var List: TestPage "LKC HostW List"; var Shown: Text)
    begin
        Shown := List."No.".Value();
    end;

    [TryFunction]
    local procedure TryClose_W(var List: TestPage "LKC HostW List")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryLookup_C_Ref(var List: TestPage "LKC HostC List")
    begin
        List.Ref.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_C_Ref(var List: TestPage "LKC HostC List"; NewValue: Text)
    begin
        List.Ref.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_C_Ref(var List: TestPage "LKC HostC List"; var Shown: Text)
    begin
        Shown := List.Ref.Value();
    end;

    [TryFunction]
    local procedure TryLookup_C_No(var List: TestPage "LKC HostC List")
    begin
        List."No.".Lookup();
    end;

    [TryFunction]
    local procedure TrySet_C_No(var List: TestPage "LKC HostC List"; NewValue: Text)
    begin
        List."No.".SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_C_No(var List: TestPage "LKC HostC List"; var Shown: Text)
    begin
        Shown := List."No.".Value();
    end;

    [TryFunction]
    local procedure TryClose_C(var List: TestPage "LKC HostC List")
    begin
        List.Close();
    end;

    [ModalPageHandler]
    procedure H_a1(var P: TestPage "LKC Look a1")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_a2(var P: TestPage "LKC Look a2")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_a3(var P: TestPage "LKC Look a3")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_a4(var P: TestPage "LKC Look a4")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_a5(var P: TestPage "LKC Look a5")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_a6(var P: TestPage "LKC Look a6")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_a7(var P: TestPage "LKC Look a7")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_a8(var P: TestPage "LKC Look a8")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_a9(var P: TestPage "LKC Look a9")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_a10(var P: TestPage "LKC Look a10")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_a11(var P: TestPage "LKC Look a11")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_a12(var P: TestPage "LKC Look a12")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_b0(var P: TestPage "LKC Look b0")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_b1(var P: TestPage "LKC Look b1")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_b2(var P: TestPage "LKC Look b2")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_b3(var P: TestPage "LKC Look b3")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_b4(var P: TestPage "LKC Look b4")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_b5(var P: TestPage "LKC Look b5")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_b6(var P: TestPage "LKC Look b6")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_b7(var P: TestPage "LKC Look b7")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_b8(var P: TestPage "LKC Look b8")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_b9(var P: TestPage "LKC Look b9")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_b10(var P: TestPage "LKC Look b10")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_b11(var P: TestPage "LKC Look b11")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_b12(var P: TestPage "LKC Look b12")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    [ModalPageHandler]
    procedure H_cust(var P: TestPage "Customer Lookup")
    begin
        Log.Add('H:start');
        P.Close();
        Log.Add('H:end');
    end;

    // ---- TestsPages (one cell for each part of the lookup page and its related table that the log could show (a)

    [Test]
    [HandlerFunctions('H_a1')]
    procedure A1_Action_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a1", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_a1(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_a1(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 10));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a1")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 10));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a1")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_a2')]
    procedure A2_PromotedAction_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a2", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_a2(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_a2(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 11));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a2")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 11));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a2")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_a3')]
    procedure A3_RunObjectWithLink_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a3", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_a3(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_a3(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 12));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a3")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 12));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a3")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_a4')]
    procedure A4_Views_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a4", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_a4(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_a4(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 13));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a4")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 13));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a4")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_a5')]
    procedure A5_CardPageWithCode_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a5", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_a5(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_a5(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 14));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a5")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 14));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a5")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_a6')]
    procedure A6_TableTriggers_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a6", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_a6(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_a6(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 15));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a6")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 15));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a6")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_a7')]
    procedure A7_FieldTriggers_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a7", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_a7(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_a7(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 16));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a7")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 16));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a7")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_a8')]
    procedure A8_TableProcedures_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a8", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_a8(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_a8(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 17));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a8")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 17));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a8")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_a9')]
    procedure A9_HiddenControls_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a9", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_a9(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_a9(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 18));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a9")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 18));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a9")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_a10')]
    procedure A10_TableEventSubscribers_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a10", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_a10(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_a10(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 19));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a10")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 19));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a10")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_a11')]
    procedure A11_TableExtension_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a11", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_a11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_a11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 20));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 20));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a11")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_a12')]
    procedure A12_AllTogether_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a12", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_a12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_a12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 21));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 21));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure B0_BareBaseline_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b0(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b0(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b1')]
    procedure B1_OnInit_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b1", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b1(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b1(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 23));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b1")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 23));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b1")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b2')]
    procedure B2_OnOpenPage_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b2", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b2(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b2(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 24));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b2")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 24));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b2")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:open;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b3')]
    procedure B3_OnAfterGetRecord_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b3", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b3(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b3(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 25));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b3")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 25));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b3")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:getrec C1;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b4')]
    procedure B4_OnAfterGetCurrRecord_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b4", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b4(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b4(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 26));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b4")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 26));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b4")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b5')]
    procedure B5_OnQueryClosePage_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b5", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b5(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b5(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 27));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b5")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 27));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b5")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;L:query LookupOK;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b6')]
    procedure B6_OnClosePage_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b6", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b6(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b6(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 28));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b6")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 28));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b6")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b7')]
    procedure B7_PageExtensionTriggers_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b7", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b7(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b7(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 29));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b7")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 29));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b7")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;X:open;X:getrec;H:start;X:query LookupOK;X:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b8')]
    procedure B8_PageEventSubscribers_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b8", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b8(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b8(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 30));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b8")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 30));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b8")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:open;S:getrec;H:start;S:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b9')]
    procedure B9_FlowField_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b9", 1);
        Setup.SeedChild(1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b9(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b9(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 31));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b9")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 31));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b9")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b10')]
    procedure B10_ExtensionAddsField_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b10", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b10(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b10(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 32));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b10")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 32));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b10")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure B11_AllPageTriggers_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure B12_AllPageTriggersEditable_NewRow_Rows1()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    // ---- TestsState (the state of the lookup: the related table with 0, 1 and 3 rows (and 50), the host field b)

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows0_Blank_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 0);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows0_Blank_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 0);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows0_Blank_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 0);
        Setup.SeedHost(Database::"LKC Host", 'H1', 0, '');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'H1=,');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=,');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows0_Valid_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 0);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('set', Outcome(TrySet_P_R_b11(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('set', 'TestValidation');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', '=,');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', '=,');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows0_Valid_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 0);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Observer.Observe('set', Outcome(TrySet_P_R_b11(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('key set', 'none');
        Observer.Expect('set', 'TestValidation');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows0_Valid_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 0);
        Setup.SeedHost(Database::"LKC Host", 'H1', 33, 'C1');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', 'C1');
        Observer.Expect('host', 'H1=C1,');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=C1,');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows0_Dangling_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 0);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('set', Outcome(TrySet_P_R_b11(List, 'ZZ')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('set', 'TestValidation');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', '=,');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', '=,');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows0_Dangling_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 0);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Observer.Observe('set', Outcome(TrySet_P_R_b11(List, 'ZZ')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('key set', 'none');
        Observer.Expect('set', 'TestValidation');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows0_Dangling_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 0);
        Setup.SeedHost(Database::"LKC Host", 'H1', 33, 'ZZ');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', 'ZZ');
        Observer.Expect('host', 'H1=ZZ,');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=ZZ,');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows1_Blank_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows1_Blank_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows1_Blank_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Setup.SeedHost(Database::"LKC Host", 'H1', 0, '');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'H1=,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows1_Valid_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('set', Outcome(TrySet_P_R_b11(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', 'C1');
        Observer.Expect('host', '=,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', '=C1,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows1_Valid_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Observer.Observe('set', Outcome(TrySet_P_R_b11(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('key set', 'none');
        Observer.Expect('set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', 'C1');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=C1,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows1_Valid_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Setup.SeedHost(Database::"LKC Host", 'H1', 33, 'C1');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', 'C1');
        Observer.Expect('host', 'H1=C1,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=C1,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows1_Dangling_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('set', Outcome(TrySet_P_R_b11(List, 'ZZ')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('set', 'TestValidation');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', '=,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', '=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows1_Dangling_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Observer.Observe('set', Outcome(TrySet_P_R_b11(List, 'ZZ')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('key set', 'none');
        Observer.Expect('set', 'TestValidation');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows1_Dangling_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Setup.SeedHost(Database::"LKC Host", 'H1', 33, 'ZZ');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', 'ZZ');
        Observer.Expect('host', 'H1=ZZ,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=ZZ,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows3_Blank_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 3);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C2;L:getrec C3;H:start;L:getrec C1;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows3_Blank_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 3);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C2;L:getrec C3;H:start;L:getrec C1;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows3_Blank_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 3);
        Setup.SeedHost(Database::"LKC Host", 'H1', 0, '');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C2;L:getrec C3;H:start;L:getrec C1;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'H1=,');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows3_Valid_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 3);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('set', Outcome(TrySet_P_R_b11(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C1;L:getrec C2;L:getrec C3;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', 'C1');
        Observer.Expect('host', '=,');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', '=C1,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows3_Valid_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 3);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Observer.Observe('set', Outcome(TrySet_P_R_b11(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('key set', 'none');
        Observer.Expect('set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C1;L:getrec C2;L:getrec C3;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', 'C1');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=C1,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows3_Valid_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 3);
        Setup.SeedHost(Database::"LKC Host", 'H1', 33, 'C1');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C1;L:getrec C2;L:getrec C3;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', 'C1');
        Observer.Expect('host', 'H1=C1,');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=C1,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows3_Dangling_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 3);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('set', Outcome(TrySet_P_R_b11(List, 'ZZ')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('set', 'TestValidation');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C2;L:getrec C3;H:start;L:getrec C1;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', '=,');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', '=,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows3_Dangling_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 3);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Observer.Observe('set', Outcome(TrySet_P_R_b11(List, 'ZZ')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('key set', 'none');
        Observer.Expect('set', 'TestValidation');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C2;L:getrec C3;H:start;L:getrec C1;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows3_Dangling_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 3);
        Setup.SeedHost(Database::"LKC Host", 'H1', 33, 'ZZ');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C2;L:getrec C3;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', 'ZZ');
        Observer.Expect('host', 'H1=ZZ,');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=ZZ,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows0_Blank_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 0);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows0_Blank_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 0);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows0_Blank_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 0);
        Setup.SeedHost(Database::"LKC Host", 'H1', 0, '');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'H1=,');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=,');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows0_Valid_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 0);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('set', Outcome(TrySet_P_R_b12(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('set', 'TestValidation');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', '=,');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', '=,');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows0_Valid_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 0);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Observer.Observe('set', Outcome(TrySet_P_R_b12(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('key set', 'none');
        Observer.Expect('set', 'TestValidation');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows0_Valid_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 0);
        Setup.SeedHost(Database::"LKC Host", 'H1', 34, 'C1');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', 'C1');
        Observer.Expect('host', 'H1=C1,');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=C1,');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows0_Dangling_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 0);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('set', Outcome(TrySet_P_R_b12(List, 'ZZ')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('set', 'TestValidation');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', '=,');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', '=,');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows0_Dangling_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 0);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Observer.Observe('set', Outcome(TrySet_P_R_b12(List, 'ZZ')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('key set', 'none');
        Observer.Expect('set', 'TestValidation');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows0_Dangling_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 0);
        Setup.SeedHost(Database::"LKC Host", 'H1', 34, 'ZZ');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', 'ZZ');
        Observer.Expect('host', 'H1=ZZ,');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=ZZ,');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows1_Blank_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows1_Blank_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows1_Blank_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 1);
        Setup.SeedHost(Database::"LKC Host", 'H1', 0, '');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'H1=,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows1_Valid_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('set', Outcome(TrySet_P_R_b12(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', 'C1');
        Observer.Expect('host', '=,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', '=C1,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows1_Valid_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Observer.Observe('set', Outcome(TrySet_P_R_b12(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('key set', 'none');
        Observer.Expect('set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', 'C1');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=C1,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows1_Valid_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 1);
        Setup.SeedHost(Database::"LKC Host", 'H1', 34, 'C1');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', 'C1');
        Observer.Expect('host', 'H1=C1,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=C1,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows1_Dangling_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('set', Outcome(TrySet_P_R_b12(List, 'ZZ')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('set', 'TestValidation');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', '=,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', '=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows1_Dangling_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Observer.Observe('set', Outcome(TrySet_P_R_b12(List, 'ZZ')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('key set', 'none');
        Observer.Expect('set', 'TestValidation');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows1_Dangling_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 1);
        Setup.SeedHost(Database::"LKC Host", 'H1', 34, 'ZZ');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', 'ZZ');
        Observer.Expect('host', 'H1=ZZ,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=ZZ,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows3_Blank_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 3);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C2;L:getrec C3;H:start;L:getrec C1;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows3_Blank_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 3);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C2;L:getrec C3;H:start;L:getrec C1;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows3_Blank_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 3);
        Setup.SeedHost(Database::"LKC Host", 'H1', 0, '');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C2;L:getrec C3;H:start;L:getrec C1;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'H1=,');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows3_Valid_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 3);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('set', Outcome(TrySet_P_R_b12(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C1;L:getrec C2;L:getrec C3;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', 'C1');
        Observer.Expect('host', '=,');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', '=C1,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows3_Valid_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 3);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Observer.Observe('set', Outcome(TrySet_P_R_b12(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('key set', 'none');
        Observer.Expect('set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C1;L:getrec C2;L:getrec C3;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', 'C1');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=C1,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows3_Valid_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 3);
        Setup.SeedHost(Database::"LKC Host", 'H1', 34, 'C1');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C1;L:getrec C2;L:getrec C3;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', 'C1');
        Observer.Expect('host', 'H1=C1,');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=C1,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows3_Dangling_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 3);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('set', Outcome(TrySet_P_R_b12(List, 'ZZ')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('set', 'TestValidation');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C2;L:getrec C3;H:start;L:getrec C1;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', '=,');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', '=,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows3_Dangling_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 3);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Observer.Observe('set', Outcome(TrySet_P_R_b12(List, 'ZZ')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('key set', 'none');
        Observer.Expect('set', 'TestValidation');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C2;L:getrec C3;H:start;L:getrec C1;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b12')]
    procedure S_B12_Rows3_Dangling_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b12", 3);
        Setup.SeedHost(Database::"LKC Host", 'H1', 34, 'ZZ');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b12(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b12(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 34));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b12")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C2;L:getrec C3;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', 'ZZ');
        Observer.Expect('host', 'H1=ZZ,');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=ZZ,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure S_B0_Rows0_Blank_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 0);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b0(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b0(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure S_B0_Rows0_Blank_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 0);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b0(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b0(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure S_B0_Rows0_Blank_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 0);
        Setup.SeedHost(Database::"LKC Host", 'H1', 0, '');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b0(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b0(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'H1=,');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=,');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure S_B0_Rows1_Blank_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b0(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b0(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure S_B0_Rows1_Blank_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b0(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b0(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure S_B0_Rows1_Blank_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Setup.SeedHost(Database::"LKC Host", 'H1', 0, '');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b0(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b0(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'H1=,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure S_B0_Rows3_Blank_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 3);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b0(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b0(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure S_B0_Rows3_Blank_NewTypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 3);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b0(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b0(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure S_B0_Rows3_Blank_Existing()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 3);
        Setup.SeedHost(Database::"LKC Host", 'H1', 0, '');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b0(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b0(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'H1=,');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure S_B11_Rows50_Blank_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b11", 50);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b11(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b11(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 33));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b11")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;L:getrec C10;L:getrec C11;L:getrec C12;L:getrec C13;L:getrec C14;L:getrec C15;L:getrec C16;L:getrec C17;L:getrec C18;L:getrec C19;L:getrec C2;L:getrec C20;L:getrec C21;L:getrec C22;L:getrec C23;L:getrec C24;L:getrec C25;L:getrec C26;L:getrec C27;H:start;L:getrec C1;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '50');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '50');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure S_B0_Rows50_Blank_NewUntouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 50);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b0(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b0(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '50');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '50');
        Observer.Verify();
    end;

    // ---- TestsHost (the host: the triggers of a host List (OnOpenPage, OnNewRecord, OnInsertRecord, OnModifyRe)

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HL_NewUntouched_Ref()
    var
        List: TestPage "LKC HostL List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_L_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_L_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_L(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'H:p open;H:p new;H:p getcurr;H:p new;H:p getcurr;M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', 'H:p query OK;H:p close;');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HL_NewTypedKey_Ref()
    var
        List: TestPage "LKC HostL List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_L_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_L_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_L_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_L(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'H:p open;H:p new;H:p getcurr;H:p new;H:p getcurr;H:no validate;M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', 'H:p insert;H:t insert;H:p query OK;H:p close;');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HL_Existing_Ref()
    var
        List: TestPage "LKC HostL List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Setup.SeedHost(Database::"LKC HostL", 'H1', 0, '');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_L_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_L_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_L(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'H:p open;H:p getrec;H:p getrec;H:p getcurr;M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'H1=,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', 'H:p query OK;H:p close;');
        Observer.Expect('host2', 'H1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HL_NewTypedKey_Ref_Rows0()
    var
        List: TestPage "LKC HostL List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 0);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_L_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_L_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_L_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_L(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'H:p open;H:p new;H:p getcurr;H:p new;H:p getcurr;H:no validate;M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', 'H:p insert;H:t insert;H:p query OK;H:p close;');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HL_NewTypedKey_Ref_Rows3()
    var
        List: TestPage "LKC HostL List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 3);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_L_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_L_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_L_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_L(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'H:p open;H:p new;H:p getcurr;H:p new;H:p getcurr;H:no validate;M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', 'H:p insert;H:t insert;H:p query OK;H:p close;');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HL_NewTypedKey_RefHoldsValid()
    var
        List: TestPage "LKC HostL List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_L_No(List, 'N1')));
        Observer.Observe('set', Outcome(TrySet_L_Ref(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_L_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_L_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_L(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('key set', 'none');
        Observer.Expect('set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'H:p open;H:p new;H:p getcurr;H:p new;H:p getcurr;H:no validate;H:p insert;H:t insert;H:ref validate;H:pc ref validate;M:before;H:start;H:end;M:after;');
        Observer.Expect('field', 'C1');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', 'H:p modify;H:t modify;H:p query OK;H:p close;');
        Observer.Expect('host2', 'N1=C1,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    procedure HL_NewUntouched_Ref2_TableFieldOnLookup()
    var
        List: TestPage "LKC HostL List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_L_Ref2(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_L_Ref2(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostL", 3));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_L(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostL", 3));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'H:p open;H:p new;H:p getcurr;H:p new;H:p getcurr;M:before;H:ref2 lookup;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', 'H:p query OK;H:p close;');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    procedure HL_NewTypedKey_Ref2_TableFieldOnLookup()
    var
        List: TestPage "LKC HostL List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_L_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_L_Ref2(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_L_Ref2(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostL", 3));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_L(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostL", 3));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'H:p open;H:p new;H:p getcurr;H:p new;H:p getcurr;H:no validate;M:before;H:ref2 lookup;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', 'H:p insert;H:t insert;H:p query OK;H:p close;');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    procedure HL_Existing_Ref2_TableFieldOnLookup()
    var
        List: TestPage "LKC HostL List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Setup.SeedHost(Database::"LKC HostL", 'H1', 0, '');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_L_Ref2(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_L_Ref2(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostL", 3));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_L(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostL", 3));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'H:p open;H:p getrec;H:p getrec;H:p getcurr;M:before;H:ref2 lookup;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'H1=,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', 'H:p query OK;H:p close;');
        Observer.Expect('host2', 'H1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    procedure HLK_NewTypedKey_PageFieldOnLookup()
    var
        List: TestPage "LKC HostL Lk";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_LK_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_LK_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_LK_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_LK(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'H:no validate;M:before;H:pc ref lookup;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', 'H:t insert;');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    procedure HLK_NewUntouched_PageFieldOnLookup()
    var
        List: TestPage "LKC HostL Lk";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_LK_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_LK_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_LK(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:pc ref lookup;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HVF_NewTypedKey_VisibleVariableFalse()
    var
        List: TestPage "LKC HostL VisF";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_VF_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_VF_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_VF_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_VF(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'H:no validate;M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', 'H:t insert;');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HVT_NewTypedKey_VisibleVariableTrue()
    var
        List: TestPage "LKC HostL VisT";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_VT_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_VT_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_VT_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_VT(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'H:no validate;M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', 'H:t insert;');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HVT_NewUntouched_VisibleVariableTrue()
    var
        List: TestPage "LKC HostL VisT";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_VT_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_VT_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_VT(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostL", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HK_NewUntouched_KeyField()
    var
        List: TestPage "LKC HostK List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_K_Code(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_K_Code(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostK", 0));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_K(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostK", 0));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HK_NewUntouched_KeyField_Rows0()
    var
        List: TestPage "LKC HostK List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 0);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_K_Code(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_K_Code(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostK", 0));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_K(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostK", 0));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HK_NewUntouched_KeyField_Rows3()
    var
        List: TestPage "LKC HostK List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 3);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_K_Code(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_K_Code(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostK", 0));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_K(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostK", 0));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HK_Existing_KeyField()
    var
        List: TestPage "LKC HostK List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Setup.SeedHost(Database::"LKC HostK", 'H1', 0, '');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_K_Code(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_K_Code(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostK", 0));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_K(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostK", 0));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', 'H1');
        Observer.Expect('host', 'H1,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HX_NewTypedKey_BaseRef()
    var
        List: TestPage "LKC HostX List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_X_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_X_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_X_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostX", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_X(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostX", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'X:p open;X:p new;X:p new;M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', 'X:t insert;');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HX_NewTypedKey_ExtRef()
    var
        List: TestPage "LKC HostX List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_X_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_X_ExtRef(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_X_ExtRef(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostX", 63389));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_X(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostX", 63389));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'X:p open;X:p new;X:p new;M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', 'X:t insert;');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HX_NewUntouched_ExtRef()
    var
        List: TestPage "LKC HostX List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_X_ExtRef(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_X_ExtRef(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostX", 63389));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_X(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostX", 63389));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'X:p open;X:p new;X:p new;M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HX_Existing_ExtRef()
    var
        List: TestPage "LKC HostX List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Setup.SeedHost(Database::"LKC HostX", 'H1', 0, '');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_X_ExtRef(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_X_ExtRef(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostX", 63389));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_X(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostX", 63389));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'X:p open;X:p getrec;M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'H1=,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_a12')]
    procedure HW_NewUntouched_WholeShape()
    var
        List: TestPage "LKC HostW List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a12", 3);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_W_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_W_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostW", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Observer.Observe('close', Outcome(TryClose_W(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostW", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'W:p open;M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_a12')]
    procedure HW_NewTypedKey_WholeShape()
    var
        List: TestPage "LKC HostW List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a12", 3);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_W_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_W_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_W_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostW", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Observer.Observe('close', Outcome(TryClose_W(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostW", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'W:p open;M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', 'W:t insert;');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_a12')]
    procedure HW_Existing_WholeShape()
    var
        List: TestPage "LKC HostW List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a12", 3);
        Setup.SeedHost(Database::"LKC HostW", 'H1', 0, '');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_W_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_W_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostW", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Observer.Observe('close', Outcome(TryClose_W(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostW", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'W:p open;M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'H1=,');
        Observer.Expect('rel', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=,');
        Observer.Expect('rel2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HP_RowsInTable_NewButton_Untouched()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Setup.SeedHost(Database::"LKC Host", 'H1', 0, '');
        Setup.SeedHost(Database::"LKC Host", 'H2', 0, '');
        Setup.SeedHost(Database::"LKC Host", 'H3', 0, '');
        Log.Clear();
        List.OpenEdit();
        List.New();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b0(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b0(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'H1=,H2=,H3=,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=,H2=,H3=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HP_RowsInTable_NewButton_TypedKey()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Setup.SeedHost(Database::"LKC Host", 'H1', 0, '');
        Setup.SeedHost(Database::"LKC Host", 'H2', 0, '');
        Setup.SeedHost(Database::"LKC Host", 'H3', 0, '');
        Log.Clear();
        List.OpenEdit();
        List.New();
        Observer.Observe('key set', Outcome(TrySet_P_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b0(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b0(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'H1=,H2=,H3=,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=,H2=,H3=,N1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HP_RowsInTable_NoNewButton_FirstRow()
    var
        List: TestPage "LKC Host List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        Setup.SeedHost(Database::"LKC Host", 'H1', 0, '');
        Setup.SeedHost(Database::"LKC Host", 'H2', 0, '');
        Setup.SeedHost(Database::"LKC Host", 'H3', 0, '');
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_P_R_b0(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_P_R_b0(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_P(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC Host", 22));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'H1=,H2=,H3=,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=,H2=,H3=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    // ---- TestsCustomer (the same lookup from a field related to Customer with the lookup page of the base applicat)

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CU_Rows0_Blank_NewTypedKey()
    var
        List: TestPage "LKC HostC List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Keep.Take();
        SeedCustomers(0);
        BindSubscription(Subs);
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_C_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_C_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_C_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust', Format(Customer.Count()));
        Observer.Observe('close', Outcome(TryClose_C(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust2', Format(Customer.Count()));
        Keep.Give();
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;H:start;S:lk close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('cust', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('cust2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CU_Rows0_Valid_NewTypedKey()
    var
        List: TestPage "LKC HostC List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Keep.Take();
        SeedCustomers(0);
        BindSubscription(Subs);
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_C_No(List, 'N1')));
        Observer.Observe('set', Outcome(TrySet_C_Ref(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_C_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_C_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust', Format(Customer.Count()));
        Observer.Observe('close', Outcome(TryClose_C(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust2', Format(Customer.Count()));
        Keep.Give();
        Observer.Expect('key set', 'none');
        Observer.Expect('set', 'TestValidation');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;H:start;S:lk close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('cust', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('cust2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CU_Rows0_Dangling_NewTypedKey()
    var
        List: TestPage "LKC HostC List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Keep.Take();
        SeedCustomers(0);
        BindSubscription(Subs);
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_C_No(List, 'N1')));
        Observer.Observe('set', Outcome(TrySet_C_Ref(List, 'ZZ')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_C_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_C_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust', Format(Customer.Count()));
        Observer.Observe('close', Outcome(TryClose_C(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust2', Format(Customer.Count()));
        Keep.Give();
        Observer.Expect('key set', 'none');
        Observer.Expect('set', 'TestValidation');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;H:start;S:lk close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('cust', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('cust2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CU_Rows1_Blank_NewTypedKey()
    var
        List: TestPage "LKC HostC List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Keep.Take();
        SeedCustomers(1);
        BindSubscription(Subs);
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_C_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_C_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_C_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust', Format(Customer.Count()));
        Observer.Observe('close', Outcome(TryClose_C(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust2', Format(Customer.Count()));
        Keep.Give();
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;S:lk getrec;H:start;S:lk close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('cust', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('cust2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CU_Rows1_Valid_NewTypedKey()
    var
        List: TestPage "LKC HostC List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Keep.Take();
        SeedCustomers(1);
        BindSubscription(Subs);
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_C_No(List, 'N1')));
        Observer.Observe('set', Outcome(TrySet_C_Ref(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_C_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_C_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust', Format(Customer.Count()));
        Observer.Observe('close', Outcome(TryClose_C(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust2', Format(Customer.Count()));
        Keep.Give();
        Observer.Expect('key set', 'none');
        Observer.Expect('set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;S:lk getrec;S:lk getrec;H:start;S:lk close;H:end;M:after;');
        Observer.Expect('field', 'C1');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('cust', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=C1,');
        Observer.Expect('cust2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CU_Rows1_Dangling_NewTypedKey()
    var
        List: TestPage "LKC HostC List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Keep.Take();
        SeedCustomers(1);
        BindSubscription(Subs);
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_C_No(List, 'N1')));
        Observer.Observe('set', Outcome(TrySet_C_Ref(List, 'ZZ')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_C_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_C_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust', Format(Customer.Count()));
        Observer.Observe('close', Outcome(TryClose_C(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust2', Format(Customer.Count()));
        Keep.Give();
        Observer.Expect('key set', 'none');
        Observer.Expect('set', 'TestValidation');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;S:lk getrec;H:start;S:lk close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('cust', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('cust2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CU_Rows3_Blank_NewTypedKey()
    var
        List: TestPage "LKC HostC List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Keep.Take();
        SeedCustomers(3);
        BindSubscription(Subs);
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_C_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_C_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_C_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust', Format(Customer.Count()));
        Observer.Observe('close', Outcome(TryClose_C(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust2', Format(Customer.Count()));
        Keep.Give();
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;S:lk getrec;S:lk getrec;S:lk getrec;H:start;S:lk getrec;S:lk close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('cust', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('cust2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CU_Rows3_Valid_NewTypedKey()
    var
        List: TestPage "LKC HostC List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Keep.Take();
        SeedCustomers(3);
        BindSubscription(Subs);
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_C_No(List, 'N1')));
        Observer.Observe('set', Outcome(TrySet_C_Ref(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_C_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_C_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust', Format(Customer.Count()));
        Observer.Observe('close', Outcome(TryClose_C(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust2', Format(Customer.Count()));
        Keep.Give();
        Observer.Expect('key set', 'none');
        Observer.Expect('set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;S:lk getrec;S:lk getrec;S:lk getrec;S:lk getrec;S:lk getrec;H:start;S:lk close;H:end;M:after;');
        Observer.Expect('field', 'C1');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('cust', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=C1,');
        Observer.Expect('cust2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CU_Rows3_Dangling_NewTypedKey()
    var
        List: TestPage "LKC HostC List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Keep.Take();
        SeedCustomers(3);
        BindSubscription(Subs);
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_C_No(List, 'N1')));
        Observer.Observe('set', Outcome(TrySet_C_Ref(List, 'ZZ')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_C_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_C_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust', Format(Customer.Count()));
        Observer.Observe('close', Outcome(TryClose_C(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust2', Format(Customer.Count()));
        Keep.Give();
        Observer.Expect('key set', 'none');
        Observer.Expect('set', 'TestValidation');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;S:lk getrec;S:lk getrec;S:lk getrec;H:start;S:lk getrec;S:lk close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('cust', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('cust2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CU_Rows0_Blank_NewUntouched()
    var
        List: TestPage "LKC HostC List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Keep.Take();
        SeedCustomers(0);
        BindSubscription(Subs);
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_C_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_C_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust', Format(Customer.Count()));
        Observer.Observe('close', Outcome(TryClose_C(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust2', Format(Customer.Count()));
        Keep.Give();
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;H:start;S:lk close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('cust', '0');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('cust2', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CU_Rows1_Blank_NewUntouched()
    var
        List: TestPage "LKC HostC List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Keep.Take();
        SeedCustomers(1);
        BindSubscription(Subs);
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_C_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_C_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust', Format(Customer.Count()));
        Observer.Observe('close', Outcome(TryClose_C(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust2', Format(Customer.Count()));
        Keep.Give();
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;S:lk getrec;H:start;S:lk close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('cust', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('cust2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CU_Rows3_Blank_NewUntouched()
    var
        List: TestPage "LKC HostC List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Keep.Take();
        SeedCustomers(3);
        BindSubscription(Subs);
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_C_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_C_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust', Format(Customer.Count()));
        Observer.Observe('close', Outcome(TryClose_C(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust2', Format(Customer.Count()));
        Keep.Give();
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;S:lk getrec;S:lk getrec;S:lk getrec;H:start;S:lk getrec;S:lk close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('cust', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('cust2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CU_Rows1_Blank_Existing()
    var
        List: TestPage "LKC HostC List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Keep.Take();
        SeedCustomers(1);
        BindSubscription(Subs);
        Log.Clear();
        Setup.SeedHost(Database::"LKC HostC", 'H1', 0, '');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_C_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_C_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust', Format(Customer.Count()));
        Observer.Observe('close', Outcome(TryClose_C(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust2', Format(Customer.Count()));
        Keep.Give();
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;S:lk getrec;H:start;S:lk close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'H1=,');
        Observer.Expect('cust', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=,');
        Observer.Expect('cust2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CU_Rows3_Valid_Existing()
    var
        List: TestPage "LKC HostC List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Keep.Take();
        SeedCustomers(3);
        BindSubscription(Subs);
        Log.Clear();
        Setup.SeedHost(Database::"LKC HostC", 'H1', 2, 'C1');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_C_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_C_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust', Format(Customer.Count()));
        Observer.Observe('close', Outcome(TryClose_C(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust2', Format(Customer.Count()));
        Keep.Give();
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;S:lk getrec;S:lk getrec;S:lk getrec;S:lk getrec;S:lk getrec;H:start;S:lk close;H:end;M:after;');
        Observer.Expect('field', 'C1');
        Observer.Expect('host', 'H1=C1,');
        Observer.Expect('cust', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=C1,');
        Observer.Expect('cust2', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CU_Rows3_Dangling_Existing()
    var
        List: TestPage "LKC HostC List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Keep.Take();
        SeedCustomers(3);
        BindSubscription(Subs);
        Log.Clear();
        Setup.SeedHost(Database::"LKC HostC", 'H1', 2, 'ZZ');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_C_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_C_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust', Format(Customer.Count()));
        Observer.Observe('close', Outcome(TryClose_C(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust2', Format(Customer.Count()));
        Keep.Give();
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;S:lk getrec;S:lk getrec;S:lk getrec;S:lk getrec;H:start;S:lk close;H:end;M:after;');
        Observer.Expect('field', 'ZZ');
        Observer.Expect('host', 'H1=ZZ,');
        Observer.Expect('cust', '3');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=ZZ,');
        Observer.Expect('cust2', '3');
        Observer.Verify();
    end;

    // ---- Round 2: the cells added after the first ones (so that no line of an earlier test moves)
// Facts (BC 29), the Round 2 cells (a new row, Lookup(), a handler that only calls Close(), then List.Close(); the same log and the same stored rows as above). Asked for after the lookup of real pages was compared with the cells above.
//   Two-field primary key on the host table (K1 related to "b0", K2 related to "b11"; the K2_ cells): Lookup() on K1 or on K2 comes back without an error, changes neither field and stores nothing, in every cell; the lookup page runs as in the cells above (the log of "b11" for K2, none for "b0" on K1). At
//   List.Close() a new row is stored only when one of the two key fields was typed (the row text of a stored row is K1=K2: C1= when K1 was typed, =C1 when K2 was typed); an untouched new row, with the other key blank, is not stored. A host table with 2 rows behaves the same and keeps its rows.
//   FlowFields on the host page (two FlowFields through the key field, Editable = false on the table fields, both shown in the repeater; the HF_ cells): they change nothing at Lookup() or at List.Close(); on a stored row both show the value of the related row, on a new row they show nothing until the row is stored.
//   OnValidate of a non-key field of the host table that is not the looked-up one, calling a local procedure of the table (the HV_ cells): it does not run at Lookup() and not at List.Close(); it runs only when that field is typed (SetValue), before or after the lookup.
//   Customer Lookup (33) with a page extension of another app that adds one field and has no trigger, and with two table extensions of Customer from two more apps, each with a field and an OnValidate (the CX_ cells; the page extension is in the app xapp-c, the table extensions in xapp-b and xapp-d, their log is the codeunit "XA LCO Log" of xapp-a): nothing of the extensions runs at Lookup() or at List.Close() (the log of the extensions stays empty, xlog), and every cell of the Customer cells above gives the same value with the extensions present, alone and together, as without (measured on BC 29 on the local container; the committed tests assert only the state with all three extension apps installed, the other states are not in CI). The control of the page extension is a control of page 33 (CX_Control...) and the OnValidate of the extension fields runs when the field is validated, so the extensions are active.
//   All of the above on one host (K1 related to "a12", K2 related to Customer; FlowFields through K1 and K2; OnValidate of Note; the CXA_ cells): the same as the parts: Lookup() on K1 into "a12" and on K2 into Customer Lookup comes back without an error, changes nothing and stores nothing, no OnValidate runs; a new row is stored at List.Close() only when a key field was typed.

    [TryFunction]
    local procedure TryLookup_K2_K1(var List: TestPage "LKC HostK2 List")
    begin
        List.K1.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_K2_K1(var List: TestPage "LKC HostK2 List"; NewValue: Text)
    begin
        List.K1.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_K2_K1(var List: TestPage "LKC HostK2 List"; var Shown: Text)
    begin
        Shown := List.K1.Value();
    end;

    [TryFunction]
    local procedure TryLookup_K2_K2(var List: TestPage "LKC HostK2 List")
    begin
        List.K2.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_K2_K2(var List: TestPage "LKC HostK2 List"; NewValue: Text)
    begin
        List.K2.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_K2_K2(var List: TestPage "LKC HostK2 List"; var Shown: Text)
    begin
        Shown := List.K2.Value();
    end;

    [TryFunction]
    local procedure TryClose_K2(var List: TestPage "LKC HostK2 List")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryLookup_F_Ref(var List: TestPage "LKC HostF List")
    begin
        List.Ref.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_F_Ref(var List: TestPage "LKC HostF List"; NewValue: Text)
    begin
        List.Ref.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_F_Ref(var List: TestPage "LKC HostF List"; var Shown: Text)
    begin
        Shown := List.Ref.Value();
    end;

    [TryFunction]
    local procedure TryLookup_F_No(var List: TestPage "LKC HostF List")
    begin
        List."No.".Lookup();
    end;

    [TryFunction]
    local procedure TrySet_F_No(var List: TestPage "LKC HostF List"; NewValue: Text)
    begin
        List."No.".SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_F_No(var List: TestPage "LKC HostF List"; var Shown: Text)
    begin
        Shown := List."No.".Value();
    end;

    [TryFunction]
    local procedure TryLookup_F_FlowA(var List: TestPage "LKC HostF List")
    begin
        List.FlowA.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_F_FlowA(var List: TestPage "LKC HostF List"; NewValue: Text)
    begin
        List.FlowA.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_F_FlowA(var List: TestPage "LKC HostF List"; var Shown: Text)
    begin
        Shown := List.FlowA.Value();
    end;

    [TryFunction]
    local procedure TryLookup_F_FlowB(var List: TestPage "LKC HostF List")
    begin
        List.FlowB.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_F_FlowB(var List: TestPage "LKC HostF List"; NewValue: Text)
    begin
        List.FlowB.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_F_FlowB(var List: TestPage "LKC HostF List"; var Shown: Text)
    begin
        Shown := List.FlowB.Value();
    end;

    [TryFunction]
    local procedure TryClose_F(var List: TestPage "LKC HostF List")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryLookup_V_Ref(var List: TestPage "LKC HostV List")
    begin
        List.Ref.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_V_Ref(var List: TestPage "LKC HostV List"; NewValue: Text)
    begin
        List.Ref.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_V_Ref(var List: TestPage "LKC HostV List"; var Shown: Text)
    begin
        Shown := List.Ref.Value();
    end;

    [TryFunction]
    local procedure TryLookup_V_No(var List: TestPage "LKC HostV List")
    begin
        List."No.".Lookup();
    end;

    [TryFunction]
    local procedure TrySet_V_No(var List: TestPage "LKC HostV List"; NewValue: Text)
    begin
        List."No.".SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_V_No(var List: TestPage "LKC HostV List"; var Shown: Text)
    begin
        Shown := List."No.".Value();
    end;

    [TryFunction]
    local procedure TryLookup_V_Note(var List: TestPage "LKC HostV List")
    begin
        List.Note.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_V_Note(var List: TestPage "LKC HostV List"; NewValue: Text)
    begin
        List.Note.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_V_Note(var List: TestPage "LKC HostV List"; var Shown: Text)
    begin
        Shown := List.Note.Value();
    end;

    [TryFunction]
    local procedure TryClose_V(var List: TestPage "LKC HostV List")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryLookup_AL_K1(var List: TestPage "LKC HostAll List")
    begin
        List.K1.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_AL_K1(var List: TestPage "LKC HostAll List"; NewValue: Text)
    begin
        List.K1.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_AL_K1(var List: TestPage "LKC HostAll List"; var Shown: Text)
    begin
        Shown := List.K1.Value();
    end;

    [TryFunction]
    local procedure TryLookup_AL_K2(var List: TestPage "LKC HostAll List")
    begin
        List.K2.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_AL_K2(var List: TestPage "LKC HostAll List"; NewValue: Text)
    begin
        List.K2.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_AL_K2(var List: TestPage "LKC HostAll List"; var Shown: Text)
    begin
        Shown := List.K2.Value();
    end;

    [TryFunction]
    local procedure TryLookup_AL_Note(var List: TestPage "LKC HostAll List")
    begin
        List.Note.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_AL_Note(var List: TestPage "LKC HostAll List"; NewValue: Text)
    begin
        List.Note.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_AL_Note(var List: TestPage "LKC HostAll List"; var Shown: Text)
    begin
        Shown := List.Note.Value();
    end;

    [TryFunction]
    local procedure TryLookup_AL_FlowA(var List: TestPage "LKC HostAll List")
    begin
        List.FlowA.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_AL_FlowA(var List: TestPage "LKC HostAll List"; NewValue: Text)
    begin
        List.FlowA.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_AL_FlowA(var List: TestPage "LKC HostAll List"; var Shown: Text)
    begin
        Shown := List.FlowA.Value();
    end;

    [TryFunction]
    local procedure TryLookup_AL_FlowB(var List: TestPage "LKC HostAll List")
    begin
        List.FlowB.Lookup();
    end;

    [TryFunction]
    local procedure TrySet_AL_FlowB(var List: TestPage "LKC HostAll List"; NewValue: Text)
    begin
        List.FlowB.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryVal_AL_FlowB(var List: TestPage "LKC HostAll List"; var Shown: Text)
    begin
        Shown := List.FlowB.Value();
    end;

    [TryFunction]
    local procedure TryClose_AL(var List: TestPage "LKC HostAll List")
    begin
        List.Close();
    end;

    local procedure ResetR2()
    var
        K2Host: Record "LKC HostK2";
        FlowHost: Record "LKC HostF";
        NoteHost: Record "LKC HostV";
        AllHost: Record "LKC HostAll";
    begin
        K2Host.DeleteAll();
        FlowHost.DeleteAll();
        NoteHost.DeleteAll();
        AllHost.DeleteAll();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure K2_LookupK1_OtherBlank_HostEmpty()
    var
        List: TestPage "LKC HostK2 List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        ResetR2();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_K2_K1(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_K2_K1(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostK2", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_K2(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostK2", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure K2_LookupK1_OtherBlank_HostRows2()
    var
        List: TestPage "LKC HostK2 List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        ResetR2();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Setup.SeedHost(Database::"LKC HostK2", 'X1', 2, 'Y1');
        Setup.SeedHost(Database::"LKC HostK2", 'X2', 2, 'Y2');
        Log.Clear();
        List.OpenEdit();
        List.New();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_K2_K1(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_K2_K1(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostK2", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_K2(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostK2", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'X1=Y1,X2=Y2,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'X1=Y1,X2=Y2,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure K2_LookupK1_OtherTyped_HostEmpty()
    var
        List: TestPage "LKC HostK2 List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        ResetR2();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('other set', Outcome(TrySet_K2_K2(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_K2_K1(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_K2_K1(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostK2", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_K2(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostK2", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('other set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', '=C1,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure K2_LookupK1_OtherTyped_HostRows2()
    var
        List: TestPage "LKC HostK2 List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        ResetR2();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Setup.SeedHost(Database::"LKC HostK2", 'X1', 2, 'Y1');
        Setup.SeedHost(Database::"LKC HostK2", 'X2', 2, 'Y2');
        Log.Clear();
        List.OpenEdit();
        List.New();
        Observer.Observe('other set', Outcome(TrySet_K2_K2(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_K2_K1(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_K2_K1(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostK2", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_K2(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostK2", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('other set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'X1=Y1,X2=Y2,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', '=C1,X1=Y1,X2=Y2,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure K2_LookupK2_OtherBlank_HostEmpty()
    var
        List: TestPage "LKC HostK2 List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        ResetR2();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_K2_K2(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_K2_K2(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostK2", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_K2(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostK2", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure K2_LookupK2_OtherBlank_HostRows2()
    var
        List: TestPage "LKC HostK2 List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        ResetR2();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Setup.SeedHost(Database::"LKC HostK2", 'X1', 2, 'Y1');
        Setup.SeedHost(Database::"LKC HostK2", 'X2', 2, 'Y2');
        Log.Clear();
        List.OpenEdit();
        List.New();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_K2_K2(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_K2_K2(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostK2", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_K2(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostK2", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'X1=Y1,X2=Y2,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'X1=Y1,X2=Y2,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure K2_LookupK2_OtherTyped_HostEmpty()
    var
        List: TestPage "LKC HostK2 List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        ResetR2();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('other set', Outcome(TrySet_K2_K1(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_K2_K2(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_K2_K2(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostK2", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_K2(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostK2", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('other set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'C1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b11')]
    procedure K2_LookupK2_OtherTyped_HostRows2()
    var
        List: TestPage "LKC HostK2 List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        ResetR2();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Setup.SeedHost(Database::"LKC HostK2", 'X1', 2, 'Y1');
        Setup.SeedHost(Database::"LKC HostK2", 'X2', 2, 'Y2');
        Log.Clear();
        List.OpenEdit();
        List.New();
        Observer.Observe('other set', Outcome(TrySet_K2_K1(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_K2_K2(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_K2_K2(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostK2", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_K2(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostK2", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('other set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;L:init;L:open;L:getrec C1;H:start;L:query LookupOK;L:close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'X1=Y1,X2=Y2,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'C1=,X1=Y1,X2=Y2,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HF_FlowFields_NewUntouched()
    var
        List: TestPage "LKC HostF List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        ResetR2();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_F_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_F_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostF", 2));
        Observer.Observe('flowA', Shown(TryVal_F_FlowA(List, Value), Value));
        Observer.Observe('flowB', Shown(TryVal_F_FlowB(List, Value), Value));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_F(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostF", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('flowA', '');
        Observer.Expect('flowB', '');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HF_FlowFields_NewTypedKeyWithRows()
    var
        List: TestPage "LKC HostF List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        ResetR2();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_F_No(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_F_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_F_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostF", 2));
        Observer.Observe('flowA', Shown(TryVal_F_FlowA(List, Value), Value));
        Observer.Observe('flowB', Shown(TryVal_F_FlowB(List, Value), Value));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_F(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostF", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('flowA', '');
        Observer.Expect('flowB', '');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'C1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HF_FlowFields_Existing()
    var
        List: TestPage "LKC HostF List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        ResetR2();
        Setup.SeedRel(Database::"LKC Rel b11", 1);
        Setup.SeedHost(Database::"LKC HostF", 'C1', 0, '');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('C1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_F_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_F_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostF", 2));
        Observer.Observe('flowA', Shown(TryVal_F_FlowA(List, Value), Value));
        Observer.Observe('flowB', Shown(TryVal_F_FlowB(List, Value), Value));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_F(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostF", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'C1=,');
        Observer.Expect('flowA', 'Name 1');
        Observer.Expect('flowB', 'Name 1');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'C1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HV_NoteValidate_NewUntouched()
    var
        List: TestPage "LKC HostV List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        ResetR2();
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_V_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_V_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostV", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_V(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostV", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HV_NoteValidate_NewTypedKey()
    var
        List: TestPage "LKC HostV List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        ResetR2();
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_V_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_V_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_V_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostV", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_V(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostV", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HV_NoteValidate_Existing()
    var
        List: TestPage "LKC HostV List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        ResetR2();
        Setup.SeedHost(Database::"LKC HostV", 'H1', 0, '');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_V_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_V_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostV", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_V(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostV", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'H1=,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HV_NoteValidate_NoteTypedBeforeLookup()
    var
        List: TestPage "LKC HostV List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        ResetR2();
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_V_No(List, 'N1')));
        Observer.Observe('note set', Outcome(TrySet_V_Note(List, 'x')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_V_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_V_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostV", 2));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_V(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostV", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('key set', 'none');
        Observer.Expect('note set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'V:note validate;M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_b0')]
    procedure HV_NoteValidate_NoteTypedAfterLookup()
    var
        List: TestPage "LKC HostV List";
        Value: Text;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel b0", 1);
        ResetR2();
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_V_No(List, 'N1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_V_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_V_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostV", 2));
        Observer.Observe('note set', Outcome(TrySet_V_Note(List, 'y')));
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Observe('close', Outcome(TryClose_V(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostV", 2));
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel b0")));
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('note set', 'none');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', 'V:note validate;');
        Observer.Expect('host2', 'N1=,');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CX_Rows0_Blank_NewUntouched()
    var
        List: TestPage "LKC HostC List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        XaLog: Codeunit "XA LCO Log";
        Customer: Record Customer;
    begin
        Setup.Reset();
        ResetR2();
        Keep.Take();
        SeedCustomers(0);
        BindSubscription(Subs);
        XaLog.Clear();
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_C_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_C_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust', Format(Customer.Count()));
        Observer.Observe('xlog', XaLog.Take());
        Observer.Observe('close', Outcome(TryClose_C(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust2', Format(Customer.Count()));
        Observer.Observe('xlog2', XaLog.Take());
        Keep.Give();
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;H:start;S:lk close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('cust', '0');
        Observer.Expect('xlog', '');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('cust2', '0');
        Observer.Expect('xlog2', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CX_Rows1_Blank_NewUntouched()
    var
        List: TestPage "LKC HostC List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        XaLog: Codeunit "XA LCO Log";
        Customer: Record Customer;
    begin
        Setup.Reset();
        ResetR2();
        Keep.Take();
        SeedCustomers(1);
        BindSubscription(Subs);
        XaLog.Clear();
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_C_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_C_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust', Format(Customer.Count()));
        Observer.Observe('xlog', XaLog.Take());
        Observer.Observe('close', Outcome(TryClose_C(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust2', Format(Customer.Count()));
        Observer.Observe('xlog2', XaLog.Take());
        Keep.Give();
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;S:lk getrec;H:start;S:lk close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('cust', '1');
        Observer.Expect('xlog', '');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('cust2', '1');
        Observer.Expect('xlog2', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CX_Rows3_Blank_NewUntouched()
    var
        List: TestPage "LKC HostC List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        XaLog: Codeunit "XA LCO Log";
        Customer: Record Customer;
    begin
        Setup.Reset();
        ResetR2();
        Keep.Take();
        SeedCustomers(3);
        BindSubscription(Subs);
        XaLog.Clear();
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_C_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_C_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust', Format(Customer.Count()));
        Observer.Observe('xlog', XaLog.Take());
        Observer.Observe('close', Outcome(TryClose_C(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust2', Format(Customer.Count()));
        Observer.Observe('xlog2', XaLog.Take());
        Keep.Give();
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;S:lk getrec;S:lk getrec;S:lk getrec;H:start;S:lk getrec;S:lk close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('cust', '3');
        Observer.Expect('xlog', '');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('cust2', '3');
        Observer.Expect('xlog2', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CX_Rows1_Valid_NewTypedKey()
    var
        List: TestPage "LKC HostC List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        XaLog: Codeunit "XA LCO Log";
        Customer: Record Customer;
    begin
        Setup.Reset();
        ResetR2();
        Keep.Take();
        SeedCustomers(1);
        BindSubscription(Subs);
        XaLog.Clear();
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_C_No(List, 'N1')));
        Observer.Observe('set', Outcome(TrySet_C_Ref(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_C_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_C_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust', Format(Customer.Count()));
        Observer.Observe('xlog', XaLog.Take());
        Observer.Observe('close', Outcome(TryClose_C(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust2', Format(Customer.Count()));
        Observer.Observe('xlog2', XaLog.Take());
        Keep.Give();
        Observer.Expect('key set', 'none');
        Observer.Expect('set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;S:lk getrec;S:lk getrec;H:start;S:lk close;H:end;M:after;');
        Observer.Expect('field', 'C1');
        Observer.Expect('host', 'N1=,');
        Observer.Expect('cust', '1');
        Observer.Expect('xlog', '');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'N1=C1,');
        Observer.Expect('cust2', '1');
        Observer.Expect('xlog2', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CX_Rows1_Blank_Existing()
    var
        List: TestPage "LKC HostC List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        XaLog: Codeunit "XA LCO Log";
        Customer: Record Customer;
    begin
        Setup.Reset();
        ResetR2();
        Keep.Take();
        SeedCustomers(1);
        BindSubscription(Subs);
        XaLog.Clear();
        Log.Clear();
        Setup.SeedHost(Database::"LKC HostC", 'H1', 0, '');
        Log.Clear();
        List.OpenEdit();
        List.GoToKey('H1');
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_C_Ref(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_C_Ref(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust', Format(Customer.Count()));
        Observer.Observe('xlog', XaLog.Take());
        Observer.Observe('close', Outcome(TryClose_C(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostC", 2));
        Observer.Observe('cust2', Format(Customer.Count()));
        Observer.Observe('xlog2', XaLog.Take());
        Keep.Give();
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;S:lk getrec;H:start;S:lk close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'H1=,');
        Observer.Expect('cust', '1');
        Observer.Expect('xlog', '');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'H1=,');
        Observer.Expect('cust2', '1');
        Observer.Expect('xlog2', '');
        Observer.Verify();
    end;

    [Test]
    procedure CX_Control_ValidateExtensionFields()
    var
        Ref: RecordRef;
        Controls: Record "All Control Fields";
        XaLog: Codeunit "XA LCO Log";
    begin
        Setup.Reset();
        Controls.SetRange("Object Type", Controls."Object Type"::Page);
        Controls.SetRange("Object ID", Page::"Customer Lookup");
        Controls.SetRange("Control Name", 'XC LCO E-Mail');
        Observer.Observe('page extension control', Format(Controls.Count()));
        XaLog.Clear();
        Ref.Open(Database::Customer);
        Observer.Observe('field B', Format(Ref.FieldExist(61389)));
        Observer.Observe('field D', Format(Ref.FieldExist(61399)));
        Ref.Init();
        if Ref.FieldExist(61389) then
            Ref.Field(61389).Validate('x');
        if Ref.FieldExist(61399) then
            Ref.Field(61399).Validate('x');
        Observer.Observe('xlog', XaLog.Take());
        Observer.Expect('page extension control', '1');
        Observer.Expect('field B', 'Yes');
        Observer.Expect('field D', 'Yes');
        Observer.Expect('xlog', 'B:mark validate;D:mark validate;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_a12')]
    procedure CXA_LookupK1_OtherBlank_HostEmpty()
    var
        List: TestPage "LKC HostAll List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        XaLog: Codeunit "XA LCO Log";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a12", 1);
        ResetR2();
        Keep.Take();
        SeedCustomers(1);
        BindSubscription(Subs);
        XaLog.Clear();
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_AL_K1(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_AL_K1(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostAll", 2));
        Observer.Observe('flowA', Shown(TryVal_AL_FlowA(List, Value), Value));
        Observer.Observe('flowB', Shown(TryVal_AL_FlowB(List, Value), Value));
        Observer.Observe('xlog', XaLog.Take());
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Observer.Observe('close', Outcome(TryClose_AL(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostAll", 2));
        Observer.Observe('xlog2', XaLog.Take());
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Keep.Give();
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('flowA', '');
        Observer.Expect('flowB', '');
        Observer.Expect('xlog', '');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('xlog2', '');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_a12')]
    procedure CXA_LookupK1_OtherBlank_HostRows2()
    var
        List: TestPage "LKC HostAll List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        XaLog: Codeunit "XA LCO Log";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a12", 1);
        ResetR2();
        Keep.Take();
        SeedCustomers(1);
        BindSubscription(Subs);
        XaLog.Clear();
        Setup.SeedHost(Database::"LKC HostAll", 'X1', 2, 'Y1');
        Setup.SeedHost(Database::"LKC HostAll", 'X2', 2, 'Y2');
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        List.New();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_AL_K1(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_AL_K1(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostAll", 2));
        Observer.Observe('flowA', Shown(TryVal_AL_FlowA(List, Value), Value));
        Observer.Observe('flowB', Shown(TryVal_AL_FlowB(List, Value), Value));
        Observer.Observe('xlog', XaLog.Take());
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Observer.Observe('close', Outcome(TryClose_AL(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostAll", 2));
        Observer.Observe('xlog2', XaLog.Take());
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Keep.Give();
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'X1=Y1,X2=Y2,');
        Observer.Expect('flowA', '');
        Observer.Expect('flowB', '');
        Observer.Expect('xlog', '');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'X1=Y1,X2=Y2,');
        Observer.Expect('xlog2', '');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_a12')]
    procedure CXA_LookupK1_OtherTyped_HostEmpty()
    var
        List: TestPage "LKC HostAll List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        XaLog: Codeunit "XA LCO Log";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a12", 1);
        ResetR2();
        Keep.Take();
        SeedCustomers(1);
        BindSubscription(Subs);
        XaLog.Clear();
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('other set', Outcome(TrySet_AL_K2(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_AL_K1(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_AL_K1(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostAll", 2));
        Observer.Observe('flowA', Shown(TryVal_AL_FlowA(List, Value), Value));
        Observer.Observe('flowB', Shown(TryVal_AL_FlowB(List, Value), Value));
        Observer.Observe('xlog', XaLog.Take());
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Observer.Observe('close', Outcome(TryClose_AL(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostAll", 2));
        Observer.Observe('xlog2', XaLog.Take());
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Keep.Give();
        Observer.Expect('other set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('flowA', '');
        Observer.Expect('flowB', '');
        Observer.Expect('xlog', '');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', '=C1,');
        Observer.Expect('xlog2', '');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_a12')]
    procedure CXA_LookupK1_OtherTyped_HostRows2()
    var
        List: TestPage "LKC HostAll List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        XaLog: Codeunit "XA LCO Log";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a12", 1);
        ResetR2();
        Keep.Take();
        SeedCustomers(1);
        BindSubscription(Subs);
        XaLog.Clear();
        Setup.SeedHost(Database::"LKC HostAll", 'X1', 2, 'Y1');
        Setup.SeedHost(Database::"LKC HostAll", 'X2', 2, 'Y2');
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        List.New();
        Observer.Observe('other set', Outcome(TrySet_AL_K2(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_AL_K1(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_AL_K1(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostAll", 2));
        Observer.Observe('flowA', Shown(TryVal_AL_FlowA(List, Value), Value));
        Observer.Observe('flowB', Shown(TryVal_AL_FlowB(List, Value), Value));
        Observer.Observe('xlog', XaLog.Take());
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Observer.Observe('close', Outcome(TryClose_AL(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostAll", 2));
        Observer.Observe('xlog2', XaLog.Take());
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Keep.Give();
        Observer.Expect('other set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;H:start;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'X1=Y1,X2=Y2,');
        Observer.Expect('flowA', '');
        Observer.Expect('flowB', '');
        Observer.Expect('xlog', '');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', '=C1,X1=Y1,X2=Y2,');
        Observer.Expect('xlog2', '');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CXA_LookupK2_OtherBlank_HostEmpty()
    var
        List: TestPage "LKC HostAll List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        XaLog: Codeunit "XA LCO Log";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a12", 1);
        ResetR2();
        Keep.Take();
        SeedCustomers(1);
        BindSubscription(Subs);
        XaLog.Clear();
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_AL_K2(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_AL_K2(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostAll", 2));
        Observer.Observe('flowA', Shown(TryVal_AL_FlowA(List, Value), Value));
        Observer.Observe('flowB', Shown(TryVal_AL_FlowB(List, Value), Value));
        Observer.Observe('xlog', XaLog.Take());
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Observer.Observe('close', Outcome(TryClose_AL(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostAll", 2));
        Observer.Observe('xlog2', XaLog.Take());
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Keep.Give();
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;S:lk getrec;H:start;S:lk close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('flowA', '');
        Observer.Expect('flowB', '');
        Observer.Expect('xlog', '');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'none');
        Observer.Expect('xlog2', '');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CXA_LookupK2_OtherBlank_HostRows2()
    var
        List: TestPage "LKC HostAll List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        XaLog: Codeunit "XA LCO Log";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a12", 1);
        ResetR2();
        Keep.Take();
        SeedCustomers(1);
        BindSubscription(Subs);
        XaLog.Clear();
        Setup.SeedHost(Database::"LKC HostAll", 'X1', 2, 'Y1');
        Setup.SeedHost(Database::"LKC HostAll", 'X2', 2, 'Y2');
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        List.New();
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_AL_K2(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_AL_K2(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostAll", 2));
        Observer.Observe('flowA', Shown(TryVal_AL_FlowA(List, Value), Value));
        Observer.Observe('flowB', Shown(TryVal_AL_FlowB(List, Value), Value));
        Observer.Observe('xlog', XaLog.Take());
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Observer.Observe('close', Outcome(TryClose_AL(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostAll", 2));
        Observer.Observe('xlog2', XaLog.Take());
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Keep.Give();
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;S:lk getrec;H:start;S:lk close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'X1=Y1,X2=Y2,');
        Observer.Expect('flowA', '');
        Observer.Expect('flowB', '');
        Observer.Expect('xlog', '');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'X1=Y1,X2=Y2,');
        Observer.Expect('xlog2', '');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CXA_LookupK2_OtherTyped_HostEmpty()
    var
        List: TestPage "LKC HostAll List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        XaLog: Codeunit "XA LCO Log";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a12", 1);
        ResetR2();
        Keep.Take();
        SeedCustomers(1);
        BindSubscription(Subs);
        XaLog.Clear();
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        Observer.Observe('other set', Outcome(TrySet_AL_K1(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_AL_K2(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_AL_K2(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostAll", 2));
        Observer.Observe('flowA', Shown(TryVal_AL_FlowA(List, Value), Value));
        Observer.Observe('flowB', Shown(TryVal_AL_FlowB(List, Value), Value));
        Observer.Observe('xlog', XaLog.Take());
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Observer.Observe('close', Outcome(TryClose_AL(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostAll", 2));
        Observer.Observe('xlog2', XaLog.Take());
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Keep.Give();
        Observer.Expect('other set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;S:lk getrec;H:start;S:lk close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'none');
        Observer.Expect('flowA', '');
        Observer.Expect('flowB', '');
        Observer.Expect('xlog', '');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'C1=,');
        Observer.Expect('xlog2', '');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_cust')]
    procedure CXA_LookupK2_OtherTyped_HostRows2()
    var
        List: TestPage "LKC HostAll List";
        Value: Text;
        Subs: Codeunit "LKC Cust Subs";
        Keep: Codeunit "LKC Cust Keep";
        XaLog: Codeunit "XA LCO Log";
        Customer: Record Customer;
    begin
        Setup.Reset();
        Setup.SeedRel(Database::"LKC Rel a12", 1);
        ResetR2();
        Keep.Take();
        SeedCustomers(1);
        BindSubscription(Subs);
        XaLog.Clear();
        Setup.SeedHost(Database::"LKC HostAll", 'X1', 2, 'Y1');
        Setup.SeedHost(Database::"LKC HostAll", 'X2', 2, 'Y2');
        Log.Clear();
        Log.Clear();
        List.OpenEdit();
        List.New();
        Observer.Observe('other set', Outcome(TrySet_AL_K1(List, 'C1')));
        Log.Add('M:before');
        Observer.Observe('lookup', Outcome(TryLookup_AL_K2(List)));
        Log.Add('M:after');
        Observer.Observe('log', Log.Take());
        Observer.Observe('field', Shown(TryVal_AL_K2(List, Value), Value));
        Observer.Observe('host', Setup.RowsText(Database::"LKC HostAll", 2));
        Observer.Observe('flowA', Shown(TryVal_AL_FlowA(List, Value), Value));
        Observer.Observe('flowB', Shown(TryVal_AL_FlowB(List, Value), Value));
        Observer.Observe('xlog', XaLog.Take());
        Observer.Observe('rel', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Observer.Observe('close', Outcome(TryClose_AL(List)));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('host2', Setup.RowsText(Database::"LKC HostAll", 2));
        Observer.Observe('xlog2', XaLog.Take());
        Observer.Observe('rel2', Format(Setup.RelCount(Database::"LKC Rel a12")));
        Keep.Give();
        Observer.Expect('other set', 'none');
        Observer.Expect('lookup', 'none');
        Observer.Expect('log', 'M:before;S:lk open;S:lk getrec;H:start;S:lk close;H:end;M:after;');
        Observer.Expect('field', '');
        Observer.Expect('host', 'X1=Y1,X2=Y2,');
        Observer.Expect('flowA', '');
        Observer.Expect('flowB', '');
        Observer.Expect('xlog', '');
        Observer.Expect('rel', '1');
        Observer.Expect('close', 'none');
        Observer.Expect('log2', '');
        Observer.Expect('host2', 'C1=,X1=Y1,X2=Y2,');
        Observer.Expect('xlog2', '');
        Observer.Expect('rel2', '1');
        Observer.Verify();
    end;
}
