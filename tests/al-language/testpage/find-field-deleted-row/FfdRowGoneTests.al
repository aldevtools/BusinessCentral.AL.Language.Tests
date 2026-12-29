// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
// Scope: in-scope
// Fixtures used: the table and pages of FfdObjects.al, FfdStateObjects.al and FfdRowGoneObjects.al
// Probe: written against a local BC 28.5 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Claim: where a page stands after a FindFirstField, FindNextField, FindPreviousField, GoToKey or GoToRecord that misses when the
// row it stood on was deleted or renamed, on seven kinds of cards and five kinds of lists.

codeunit 68017 "LT FFD Row Gone LV"
{
    // The page: a list opened to view.
    Subtype = Test;
    TestPermissions = Disabled;

    /// Stands on row At, deletes it (NewKey empty), renames it to NewKey or leaves it (NewKey = At), makes the call, and reads the answer or the error, the row the page shows
    /// and, on a page with row triggers, the triggers that ran.
    local procedure Cell(Codes: Text; At: Text; NewKey: Text; Method: Text; Target: Text; Used: Boolean; Expected: Text)
    var
        Row: Record "LT FFD Row";
        Data: Codeunit "LT FFD Row Gone Data";
        P: TestPage "LT FFD List";
        Ret: Text;
        Got: Text;
    begin
        Data.Rows(Codes);
        P.OpenView();
        P.GoToKey(At);
        Data.Remove(Row, At, NewKey);
        if Method = 'Rec' then
            Row."Code" := CopyStr(Target, 1, 10);
        if Used then
            case Method of
                'First':
                    Ret := Format(P.FindFirstField(P.Descr, Target));
                'Next':
                    Ret := Format(P.FindNextField(P.Descr, Target));
                'Prev':
                    Ret := Format(P.FindPreviousField(P.Descr, Target));
                'Key':
                    Ret := Format(P.GoToKey(Target));
                'Rec':
                    Ret := Format(P.GoToRecord(Row));
                'Int':
                    Ret := Format(P.GoToKey(5));
            end
        else begin
            asserterror
            begin
                case Method of
                    'First':
                        P.FindFirstField(P.Descr, Target);
                    'Next':
                        P.FindNextField(P.Descr, Target);
                    'Prev':
                        P.FindPreviousField(P.Descr, Target);
                    'Key':
                        P.GoToKey(Target);
                    'Rec':
                        P.GoToRecord(Row);
                    'Int':
                        P.GoToKey(5);
                end;
                Error('noerr');
            end;
            Ret := GetLastErrorText() + '/' + GetLastErrorCode();
        end;
        // The row is read inside asserterror: on BC 29 some of these calls leave the page closed.
        asserterror Error('%1|%2', P."Code".Value(), P.Descr.Value());
        Got := StrSubstNo('%1|%2', Ret, GetLastErrorText());
        if Got <> Expected then
            Error('%1', Got);
    end;

    [Test]
    procedure FindFirst_Deleted_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'First', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindFirst_Deleted_First_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'A', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|A|a');
    end;

    [Test]
    procedure FindFirst_Deleted_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'z', true, 'No|B|b');
    end;

    [Test]
    procedure FindFirst_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure FindFirst_Deleted_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'First', 'z', true, 'No|D|d');
    end;

    [Test]
    procedure FindFirst_Deleted_Last_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'D', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure FindFirst_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'First', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindFirst_Deleted_Only_NoSuchRow_Stmt()
    begin
        Cell('A', 'A', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|A|a');
    end;

    [Test]
    procedure FindFirst_Own_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'b', true, 'Yes|B|b');
    end;

    [Test]
    procedure FindFirst_Own_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'b', false, 'noerr/Dialog|B|b');
    end;

    [Test]
    procedure FindFirst_Renamed_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'First', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindFirst_Renamed_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', 'X', 'First', 'z', true, 'No|B|b');
    end;

    [Test]
    procedure FindFirst_Renamed_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'First', 'z', true, 'No|D|d');
    end;

    [Test]
    procedure FindFirst_Renamed_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', 'X', 'First', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindNext_Deleted_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'Next', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindNext_Deleted_First_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'A', '', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|A|a');
    end;

    [Test]
    procedure FindNext_Deleted_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Next', 'z', true, 'No|B|b');
    end;

    [Test]
    procedure FindNext_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure FindNext_Deleted_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'Next', 'z', true, 'No|D|d');
    end;

    [Test]
    procedure FindNext_Deleted_Last_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'D', '', 'Next', 'z', false, 'noerr/Dialog|D|d');
    end;

    [Test]
    procedure FindNext_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Next', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindNext_Deleted_Only_NoSuchRow_Stmt()
    begin
        Cell('A', 'A', '', 'Next', 'z', false, 'noerr/Dialog|A|a');
    end;

    [Test]
    procedure FindNext_Renamed_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'Next', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindNext_Renamed_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Next', 'z', true, 'No|B|b');
    end;

    [Test]
    procedure FindNext_Renamed_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'Next', 'z', true, 'No|D|d');
    end;

    [Test]
    procedure FindNext_Renamed_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', 'X', 'Next', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindPrev_Deleted_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'Prev', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindPrev_Deleted_First_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'A', '', 'Prev', 'z', false, 'noerr/Dialog|A|a');
    end;

    [Test]
    procedure FindPrev_Deleted_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Prev', 'z', true, 'No|B|b');
    end;

    [Test]
    procedure FindPrev_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure FindPrev_Deleted_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'Prev', 'z', true, 'No|D|d');
    end;

    [Test]
    procedure FindPrev_Deleted_Last_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'D', '', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure FindPrev_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Prev', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindPrev_Deleted_Only_NoSuchRow_Stmt()
    begin
        Cell('A', 'A', '', 'Prev', 'z', false, 'noerr/Dialog|A|a');
    end;

    [Test]
    procedure FindPrev_Renamed_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'Prev', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindPrev_Renamed_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Prev', 'z', true, 'No|B|b');
    end;

    [Test]
    procedure FindPrev_Renamed_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'Prev', 'z', true, 'No|D|d');
    end;

    [Test]
    procedure FindPrev_Renamed_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', 'X', 'Prev', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure GoToKey_Deleted_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'Key', 'ZZ', true, 'No|A|a');
    end;

    [Test]
    procedure GoToKey_Deleted_First_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'A', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|A|a');
    end;

    [Test]
    procedure GoToKey_Deleted_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'ZZ', true, 'No|B|b');
    end;

    [Test]
    procedure GoToKey_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure GoToKey_Deleted_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'Key', 'ZZ', true, 'No|D|d');
    end;

    [Test]
    procedure GoToKey_Deleted_Last_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'D', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure GoToKey_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Key', 'ZZ', true, 'No|A|a');
    end;

    [Test]
    procedure GoToKey_Deleted_Only_NoSuchRow_Stmt()
    begin
        Cell('A', 'A', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|A|a');
    end;

    [Test]
    procedure GoToKey_Own_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'B', true, 'Yes|B|b');
    end;

    [Test]
    procedure GoToKey_Own_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'B', false, 'noerr/Dialog|B|b');
    end;

    [Test]
    procedure GoToKey_Renamed_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'Key', 'ZZ', true, 'No|A|a');
    end;

    [Test]
    procedure GoToKey_Renamed_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Key', 'ZZ', true, 'No|B|b');
    end;

    [Test]
    procedure GoToKey_Renamed_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'Key', 'ZZ', true, 'No|D|d');
    end;

    [Test]
    procedure GoToKey_Renamed_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', 'X', 'Key', 'ZZ', true, 'No|A|a');
    end;

    [Test]
    procedure GoToRecord_Deleted_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'Rec', 'ZZ', true, 'No|A|a');
    end;

    [Test]
    procedure GoToRecord_Deleted_First_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'A', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|A|a');
    end;

    [Test]
    procedure GoToRecord_Deleted_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Rec', 'ZZ', true, 'No|B|b');
    end;

    [Test]
    procedure GoToRecord_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure GoToRecord_Deleted_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'Rec', 'ZZ', true, 'No|D|d');
    end;

    [Test]
    procedure GoToRecord_Deleted_Last_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'D', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure GoToRecord_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Rec', 'ZZ', true, 'No|A|a');
    end;

    [Test]
    procedure GoToRecord_Deleted_Only_NoSuchRow_Stmt()
    begin
        Cell('A', 'A', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|A|a');
    end;

    [Test]
    procedure GoToRecord_Renamed_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'Rec', 'ZZ', true, 'No|A|a');
    end;

    [Test]
    procedure GoToRecord_Renamed_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Rec', 'ZZ', true, 'No|B|b');
    end;

    [Test]
    procedure GoToRecord_Renamed_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'Rec', 'ZZ', true, 'No|D|d');
    end;

    [Test]
    procedure GoToRecord_Renamed_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', 'X', 'Rec', 'ZZ', true, 'No|A|a');
    end;

    [Test]
    procedure GoToKey_Lowercase_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'zz', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure GoToKey_Lowercase_Deleted_Only_Used()
    begin
        Cell('A', 'A', '', 'Key', 'zz', true, 'No|A|a');
    end;

    [Test]
    procedure GoToKey_OwnLowercase_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'b', true, 'No|B|b');
    end;

    [Test]
    procedure GoToKey_OwnLowercase_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'b', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure GoToKey_Integer_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Int', '', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure GoToKey_Integer_Deleted_Only_Used()
    begin
        Cell('A', 'A', '', 'Int', '', true, 'No|A|a');
    end;

    [Test]
    procedure GoToRecord_Own_Deleted_First_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'Rec', 'A', true, 'Yes|A|a');
    end;

    [Test]
    procedure GoToKey_Own_Deleted_First_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'Key', 'A', true, 'Yes|A|a');
    end;

    [Test]
    procedure FindFirst_Own_Deleted_First_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'First', 'a', true, 'Yes|A|a');
    end;

    [Test]
    procedure GoToRecord_Own_Renamed_First_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'Rec', 'A', true, 'Yes|A|a');
    end;

    [Test]
    procedure GoToKey_Own_Renamed_First_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'Key', 'A', true, 'Yes|A|a');
    end;

    [Test]
    procedure FindFirst_Own_Renamed_First_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'First', 'a', true, 'Yes|A|a');
    end;

    [Test]
    procedure GoToRecord_Own_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Rec', 'B', true, 'Yes|B|b');
    end;

    [Test]
    procedure GoToRecord_Own_Deleted_Last_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'Rec', 'D', true, 'Yes|D|d');
    end;

    [Test]
    procedure GoToKey_Own_Deleted_Last_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'Key', 'D', true, 'Yes|D|d');
    end;

    [Test]
    procedure FindFirst_Own_Deleted_Last_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'First', 'd', true, 'Yes|D|d');
    end;

    [Test]
    procedure GoToRecord_Own_Renamed_Last_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'Rec', 'D', true, 'Yes|D|d');
    end;

    [Test]
    procedure GoToKey_Own_Renamed_Last_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'Key', 'D', true, 'Yes|D|d');
    end;

    [Test]
    procedure FindFirst_Own_Renamed_Last_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'First', 'd', true, 'Yes|D|d');
    end;

    [Test]
    procedure GoToRecord_Own_Deleted_Only_Used()
    begin
        Cell('A', 'A', '', 'Rec', 'A', true, 'Yes|A|a');
    end;

    [Test]
    procedure GoToKey_Own_Deleted_Only_Used()
    begin
        Cell('A', 'A', '', 'Key', 'A', true, 'Yes|A|a');
    end;

    [Test]
    procedure FindFirst_Own_Deleted_Only_Used()
    begin
        Cell('A', 'A', '', 'First', 'a', true, 'Yes|A|a');
    end;
}

codeunit 68018 "LT FFD Row Gone LE"
{
    // The page: a list opened to edit.
    Subtype = Test;
    TestPermissions = Disabled;

    /// Stands on row At, deletes it (NewKey empty), renames it to NewKey or leaves it (NewKey = At), makes the call, and reads the answer or the error, the row the page shows
    /// and, on a page with row triggers, the triggers that ran.
    local procedure Cell(Codes: Text; At: Text; NewKey: Text; Method: Text; Target: Text; Used: Boolean; Expected: Text)
    var
        Row: Record "LT FFD Row";
        Data: Codeunit "LT FFD Row Gone Data";
        P: TestPage "LT FFD List";
        Ret: Text;
        Got: Text;
    begin
        Data.Rows(Codes);
        P.OpenEdit();
        P.GoToKey(At);
        Data.Remove(Row, At, NewKey);
        if Method = 'Rec' then
            Row."Code" := CopyStr(Target, 1, 10);
        if Used then
            case Method of
                'First':
                    Ret := Format(P.FindFirstField(P.Descr, Target));
                'Next':
                    Ret := Format(P.FindNextField(P.Descr, Target));
                'Prev':
                    Ret := Format(P.FindPreviousField(P.Descr, Target));
                'Key':
                    Ret := Format(P.GoToKey(Target));
                'Rec':
                    Ret := Format(P.GoToRecord(Row));
                'Int':
                    Ret := Format(P.GoToKey(5));
            end
        else begin
            asserterror
            begin
                case Method of
                    'First':
                        P.FindFirstField(P.Descr, Target);
                    'Next':
                        P.FindNextField(P.Descr, Target);
                    'Prev':
                        P.FindPreviousField(P.Descr, Target);
                    'Key':
                        P.GoToKey(Target);
                    'Rec':
                        P.GoToRecord(Row);
                    'Int':
                        P.GoToKey(5);
                end;
                Error('noerr');
            end;
            Ret := GetLastErrorText() + '/' + GetLastErrorCode();
        end;
        // The row is read inside asserterror: on BC 29 some of these calls leave the page closed.
        asserterror Error('%1|%2', P."Code".Value(), P.Descr.Value());
        Got := StrSubstNo('%1|%2', Ret, GetLastErrorText());
        if Got <> Expected then
            Error('%1', Got);
    end;

    [Test]
    procedure FindFirst_Deleted_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'First', 'z', true, 'No||');
    end;

    [Test]
    procedure FindFirst_Deleted_First_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'A', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure FindFirst_Deleted_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'z', true, 'No||');
    end;

    [Test]
    procedure FindFirst_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure FindFirst_Deleted_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'First', 'z', true, 'No||');
    end;

    [Test]
    procedure FindFirst_Deleted_Last_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'D', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure FindFirst_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'First', 'z', true, 'No||');
    end;

    [Test]
    procedure FindFirst_Deleted_Only_NoSuchRow_Stmt()
    begin
        Cell('A', 'A', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure FindFirst_Own_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'b', true, 'Yes|B|b');
    end;

    [Test]
    procedure FindFirst_Own_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'b', false, 'noerr/Dialog|B|b');
    end;

    [Test]
    procedure FindFirst_Renamed_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'First', 'z', true, 'No||');
    end;

    [Test]
    procedure FindFirst_Renamed_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', 'X', 'First', 'z', true, 'No||');
    end;

    [Test]
    procedure FindFirst_Renamed_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'First', 'z', true, 'No||');
    end;

    [Test]
    procedure FindFirst_Renamed_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', 'X', 'First', 'z', true, 'No||');
    end;

    [Test]
    procedure FindNext_Deleted_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'Next', 'z', true, 'No||');
    end;

    [Test]
    procedure FindNext_Deleted_First_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'A', '', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure FindNext_Deleted_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Next', 'z', true, 'No||');
    end;

    [Test]
    procedure FindNext_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure FindNext_Deleted_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'Next', 'z', true, 'No||');
    end;

    [Test]
    procedure FindNext_Deleted_Last_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'D', '', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure FindNext_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Next', 'z', true, 'No||');
    end;

    [Test]
    procedure FindNext_Deleted_Only_NoSuchRow_Stmt()
    begin
        Cell('A', 'A', '', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure FindNext_Renamed_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'Next', 'z', true, 'No||');
    end;

    [Test]
    procedure FindNext_Renamed_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Next', 'z', true, 'No||');
    end;

    [Test]
    procedure FindNext_Renamed_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'Next', 'z', true, 'No||');
    end;

    [Test]
    procedure FindNext_Renamed_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', 'X', 'Next', 'z', true, 'No||');
    end;

    [Test]
    procedure FindPrev_Deleted_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'Prev', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindPrev_Deleted_First_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'A', '', 'Prev', 'z', false, 'noerr/Dialog|A|a');
    end;

    [Test]
    procedure FindPrev_Deleted_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Prev', 'z', true, 'No|B|b');
    end;

    [Test]
    procedure FindPrev_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure FindPrev_Deleted_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'Prev', 'z', true, 'No|D|d');
    end;

    [Test]
    procedure FindPrev_Deleted_Last_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'D', '', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure FindPrev_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Prev', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindPrev_Deleted_Only_NoSuchRow_Stmt()
    begin
        Cell('A', 'A', '', 'Prev', 'z', false, 'noerr/Dialog|A|a');
    end;

    [Test]
    procedure FindPrev_Renamed_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'Prev', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindPrev_Renamed_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Prev', 'z', true, 'No|B|b');
    end;

    [Test]
    procedure FindPrev_Renamed_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'Prev', 'z', true, 'No|D|d');
    end;

    [Test]
    procedure FindPrev_Renamed_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', 'X', 'Prev', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure GoToKey_Deleted_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'Key', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToKey_Deleted_First_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'A', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure GoToKey_Deleted_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToKey_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure GoToKey_Deleted_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'Key', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToKey_Deleted_Last_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'D', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure GoToKey_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Key', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToKey_Deleted_Only_NoSuchRow_Stmt()
    begin
        Cell('A', 'A', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure GoToKey_Own_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'B', true, 'Yes|B|b');
    end;

    [Test]
    procedure GoToKey_Own_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'B', false, 'noerr/Dialog|B|b');
    end;

    [Test]
    procedure GoToKey_Renamed_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'Key', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToKey_Renamed_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Key', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToKey_Renamed_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'Key', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToKey_Renamed_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', 'X', 'Key', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToRecord_Deleted_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'Rec', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToRecord_Deleted_First_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'A', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure GoToRecord_Deleted_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Rec', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToRecord_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure GoToRecord_Deleted_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'Rec', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToRecord_Deleted_Last_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'D', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure GoToRecord_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Rec', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToRecord_Deleted_Only_NoSuchRow_Stmt()
    begin
        Cell('A', 'A', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure GoToRecord_Renamed_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'Rec', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToRecord_Renamed_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Rec', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToRecord_Renamed_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'Rec', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToRecord_Renamed_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', 'X', 'Rec', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToKey_Lowercase_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'zz', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure GoToKey_Lowercase_Deleted_Only_Used()
    begin
        Cell('A', 'A', '', 'Key', 'zz', true, 'No||');
    end;

    [Test]
    procedure GoToKey_OwnLowercase_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'b', true, 'No||');
    end;

    [Test]
    procedure GoToKey_OwnLowercase_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'b', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure GoToKey_Integer_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Int', '', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure GoToKey_Integer_Deleted_Only_Used()
    begin
        Cell('A', 'A', '', 'Int', '', true, 'No||');
    end;

    [Test]
    procedure GoToRecord_Own_Deleted_First_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'Rec', 'A', true, 'Yes|A|a');
    end;

    [Test]
    procedure GoToKey_Own_Deleted_First_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'Key', 'A', true, 'Yes|A|a');
    end;

    [Test]
    procedure FindFirst_Own_Deleted_First_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'First', 'a', true, 'Yes|A|a');
    end;

    [Test]
    procedure GoToRecord_Own_Renamed_First_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'Rec', 'A', true, 'Yes|A|a');
    end;

    [Test]
    procedure GoToKey_Own_Renamed_First_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'Key', 'A', true, 'Yes|A|a');
    end;

    [Test]
    procedure FindFirst_Own_Renamed_First_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'First', 'a', true, 'Yes|A|a');
    end;

    [Test]
    procedure GoToRecord_Own_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Rec', 'B', true, 'Yes|B|b');
    end;

    [Test]
    procedure GoToRecord_Own_Deleted_Last_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'Rec', 'D', true, 'Yes|D|d');
    end;

    [Test]
    procedure GoToKey_Own_Deleted_Last_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'Key', 'D', true, 'Yes|D|d');
    end;

    [Test]
    procedure FindFirst_Own_Deleted_Last_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'First', 'd', true, 'Yes|D|d');
    end;

    [Test]
    procedure GoToRecord_Own_Renamed_Last_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'Rec', 'D', true, 'Yes|D|d');
    end;

    [Test]
    procedure GoToKey_Own_Renamed_Last_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'Key', 'D', true, 'Yes|D|d');
    end;

    [Test]
    procedure FindFirst_Own_Renamed_Last_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'First', 'd', true, 'Yes|D|d');
    end;

    [Test]
    procedure GoToRecord_Own_Deleted_Only_Used()
    begin
        Cell('A', 'A', '', 'Rec', 'A', true, 'Yes|A|a');
    end;

    [Test]
    procedure GoToKey_Own_Deleted_Only_Used()
    begin
        Cell('A', 'A', '', 'Key', 'A', true, 'Yes|A|a');
    end;

    [Test]
    procedure FindFirst_Own_Deleted_Only_Used()
    begin
        Cell('A', 'A', '', 'First', 'a', true, 'Yes|A|a');
    end;
}

codeunit 68019 "LT FFD Row Gone LR"
{
    // The page: a list with Editable = false.
    Subtype = Test;
    TestPermissions = Disabled;

    /// Stands on row At, deletes it (NewKey empty), renames it to NewKey or leaves it (NewKey = At), makes the call, and reads the answer or the error, the row the page shows
    /// and, on a page with row triggers, the triggers that ran.
    local procedure Cell(Codes: Text; At: Text; NewKey: Text; Method: Text; Target: Text; Used: Boolean; Expected: Text)
    var
        Row: Record "LT FFD Row";
        Data: Codeunit "LT FFD Row Gone Data";
        P: TestPage "LT FFD RList";
        Ret: Text;
        Got: Text;
    begin
        Data.Rows(Codes);
        P.OpenEdit();
        P.GoToKey(At);
        Data.Remove(Row, At, NewKey);
        if Method = 'Rec' then
            Row."Code" := CopyStr(Target, 1, 10);
        if Used then
            case Method of
                'First':
                    Ret := Format(P.FindFirstField(P.Descr, Target));
                'Next':
                    Ret := Format(P.FindNextField(P.Descr, Target));
                'Prev':
                    Ret := Format(P.FindPreviousField(P.Descr, Target));
                'Key':
                    Ret := Format(P.GoToKey(Target));
                'Rec':
                    Ret := Format(P.GoToRecord(Row));
                'Int':
                    Ret := Format(P.GoToKey(5));
            end
        else begin
            asserterror
            begin
                case Method of
                    'First':
                        P.FindFirstField(P.Descr, Target);
                    'Next':
                        P.FindNextField(P.Descr, Target);
                    'Prev':
                        P.FindPreviousField(P.Descr, Target);
                    'Key':
                        P.GoToKey(Target);
                    'Rec':
                        P.GoToRecord(Row);
                    'Int':
                        P.GoToKey(5);
                end;
                Error('noerr');
            end;
            Ret := GetLastErrorText() + '/' + GetLastErrorCode();
        end;
        // The row is read inside asserterror: on BC 29 some of these calls leave the page closed.
        asserterror Error('%1|%2', P."Code".Value(), P.Descr.Value());
        Got := StrSubstNo('%1|%2', Ret, GetLastErrorText());
        if Got <> Expected then
            Error('%1', Got);
    end;

    [Test]
    procedure FindFirst_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure FindFirst_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'First', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindFirst_Own_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'b', true, 'Yes|B|b');
    end;

    [Test]
    procedure FindFirst_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure FindNext_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure FindNext_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Next', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindNext_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure FindPrev_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure FindPrev_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Prev', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindPrev_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure GoToKey_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure GoToKey_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Key', 'ZZ', true, 'No|A|a');
    end;

    [Test]
    procedure GoToKey_Own_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'B', true, 'Yes|B|b');
    end;

    [Test]
    procedure GoToKey_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure GoToRecord_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure GoToRecord_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Rec', 'ZZ', true, 'No|A|a');
    end;

    [Test]
    procedure GoToRecord_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure GoToKey_Lowercase_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'zz', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure GoToKey_OwnLowercase_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'b', true, 'No|B|b');
    end;

    [Test]
    procedure GoToKey_Integer_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Int', '', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure GoToRecord_Own_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Rec', 'B', true, 'Yes|B|b');
    end;
}

codeunit 68020 "LT FFD Row Gone LN"
{
    // The page: a list with InsertAllowed = false.
    Subtype = Test;
    TestPermissions = Disabled;

    /// Stands on row At, deletes it (NewKey empty), renames it to NewKey or leaves it (NewKey = At), makes the call, and reads the answer or the error, the row the page shows
    /// and, on a page with row triggers, the triggers that ran.
    local procedure Cell(Codes: Text; At: Text; NewKey: Text; Method: Text; Target: Text; Used: Boolean; Expected: Text)
    var
        Row: Record "LT FFD Row";
        Data: Codeunit "LT FFD Row Gone Data";
        P: TestPage "LT FFD NList";
        Ret: Text;
        Got: Text;
    begin
        Data.Rows(Codes);
        P.OpenEdit();
        P.GoToKey(At);
        Data.Remove(Row, At, NewKey);
        if Method = 'Rec' then
            Row."Code" := CopyStr(Target, 1, 10);
        if Used then
            case Method of
                'First':
                    Ret := Format(P.FindFirstField(P.Descr, Target));
                'Next':
                    Ret := Format(P.FindNextField(P.Descr, Target));
                'Prev':
                    Ret := Format(P.FindPreviousField(P.Descr, Target));
                'Key':
                    Ret := Format(P.GoToKey(Target));
                'Rec':
                    Ret := Format(P.GoToRecord(Row));
                'Int':
                    Ret := Format(P.GoToKey(5));
            end
        else begin
            asserterror
            begin
                case Method of
                    'First':
                        P.FindFirstField(P.Descr, Target);
                    'Next':
                        P.FindNextField(P.Descr, Target);
                    'Prev':
                        P.FindPreviousField(P.Descr, Target);
                    'Key':
                        P.GoToKey(Target);
                    'Rec':
                        P.GoToRecord(Row);
                    'Int':
                        P.GoToKey(5);
                end;
                Error('noerr');
            end;
            Ret := GetLastErrorText() + '/' + GetLastErrorCode();
        end;
        // The row is read inside asserterror: on BC 29 some of these calls leave the page closed.
        asserterror Error('%1|%2', P."Code".Value(), P.Descr.Value());
        Got := StrSubstNo('%1|%2', Ret, GetLastErrorText());
        if Got <> Expected then
            Error('%1', Got);
    end;

    [Test]
    procedure FindFirst_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure FindFirst_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'First', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindFirst_Own_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'b', true, 'Yes|B|b');
    end;

    [Test]
    procedure FindFirst_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure FindNext_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure FindNext_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Next', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindNext_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure FindPrev_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure FindPrev_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Prev', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindPrev_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure GoToKey_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure GoToKey_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Key', 'ZZ', true, 'No|A|a');
    end;

    [Test]
    procedure GoToKey_Own_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'B', true, 'Yes|B|b');
    end;

    [Test]
    procedure GoToKey_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure GoToRecord_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure GoToRecord_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Rec', 'ZZ', true, 'No|A|a');
    end;

    [Test]
    procedure GoToRecord_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure GoToKey_Lowercase_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'zz', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure GoToKey_OwnLowercase_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'b', true, 'No|B|b');
    end;

    [Test]
    procedure GoToKey_Integer_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Int', '', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure GoToRecord_Own_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Rec', 'B', true, 'Yes|B|b');
    end;
}

codeunit 68021 "LT FFD Row Gone LP"
{
    // The page: a list with a part.
    Subtype = Test;
    TestPermissions = Disabled;

    /// Stands on row At, deletes it (NewKey empty), renames it to NewKey or leaves it (NewKey = At), makes the call, and reads the answer or the error, the row the page shows
    /// and, on a page with row triggers, the triggers that ran.
    local procedure Cell(Codes: Text; At: Text; NewKey: Text; Method: Text; Target: Text; Used: Boolean; Expected: Text)
    var
        Row: Record "LT FFD Row";
        Data: Codeunit "LT FFD Row Gone Data";
        P: TestPage "LT FFD PartList";
        Ret: Text;
        Got: Text;
    begin
        Data.Rows(Codes);
        P.OpenEdit();
        P.GoToKey(At);
        Data.Remove(Row, At, NewKey);
        if Method = 'Rec' then
            Row."Code" := CopyStr(Target, 1, 10);
        if Used then
            case Method of
                'First':
                    Ret := Format(P.FindFirstField(P.Descr, Target));
                'Next':
                    Ret := Format(P.FindNextField(P.Descr, Target));
                'Prev':
                    Ret := Format(P.FindPreviousField(P.Descr, Target));
                'Key':
                    Ret := Format(P.GoToKey(Target));
                'Rec':
                    Ret := Format(P.GoToRecord(Row));
                'Int':
                    Ret := Format(P.GoToKey(5));
            end
        else begin
            asserterror
            begin
                case Method of
                    'First':
                        P.FindFirstField(P.Descr, Target);
                    'Next':
                        P.FindNextField(P.Descr, Target);
                    'Prev':
                        P.FindPreviousField(P.Descr, Target);
                    'Key':
                        P.GoToKey(Target);
                    'Rec':
                        P.GoToRecord(Row);
                    'Int':
                        P.GoToKey(5);
                end;
                Error('noerr');
            end;
            Ret := GetLastErrorText() + '/' + GetLastErrorCode();
        end;
        // The row is read inside asserterror: on BC 29 some of these calls leave the page closed.
        asserterror Error('%1|%2', P."Code".Value(), P.Descr.Value());
        Got := StrSubstNo('%1|%2', Ret, GetLastErrorText());
        if Got <> Expected then
            Error('%1', Got);
    end;

    [Test]
    procedure FindFirst_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure FindFirst_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'First', 'z', true, 'No||');
    end;

    [Test]
    procedure FindFirst_Own_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'b', true, 'Yes|B|b');
    end;

    [Test]
    procedure FindFirst_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure FindNext_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure FindNext_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Next', 'z', true, 'No||');
    end;

    [Test]
    procedure FindNext_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure FindPrev_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure FindPrev_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Prev', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindPrev_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b');
    end;

    [Test]
    procedure GoToKey_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure GoToKey_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Key', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToKey_Own_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'B', true, 'Yes|B|b');
    end;

    [Test]
    procedure GoToKey_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure GoToRecord_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure GoToRecord_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Rec', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToRecord_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure GoToKey_Lowercase_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'zz', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure GoToKey_OwnLowercase_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'b', true, 'No||');
    end;

    [Test]
    procedure GoToKey_Integer_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Int', '', false, 'The row does not exist on the TestPage./TestRowNotFound||');
    end;

    [Test]
    procedure GoToRecord_Own_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Rec', 'B', true, 'Yes|B|b');
    end;
}

codeunit 68022 "LT FFD Row Gone CV"
{
    // The page: a card opened to view.
    Subtype = Test;
    TestPermissions = Disabled;

    /// Stands on row At, deletes it (NewKey empty), renames it to NewKey or leaves it (NewKey = At), makes the call, and reads the answer or the error, the row the page shows
    /// and, on a page with row triggers, the triggers that ran.
    local procedure Cell(Codes: Text; At: Text; NewKey: Text; Method: Text; Target: Text; Used: Boolean; Expected: Text)
    var
        Row: Record "LT FFD Row";
        Data: Codeunit "LT FFD Row Gone Data";
        P: TestPage "LT FFD Card";
        Ret: Text;
        Got: Text;
    begin
#if BC29PLUS
        // BC 29 leaves this page closed when a used FindNextField or FindPreviousField misses after the only row was deleted.
        if (Codes = 'A') and (NewKey = '') and (Method in ['Next', 'Prev']) and (Target = 'z') and Used then
            Expected := 'No|The TestPage is not open.';
#endif
        Data.Rows(Codes);
        P.OpenView();
        P.GoToKey(At);
        Data.Remove(Row, At, NewKey);
        if Method = 'Rec' then
            Row."Code" := CopyStr(Target, 1, 10);
        if Used then
            case Method of
                'First':
                    Ret := Format(P.FindFirstField(P.Descr, Target));
                'Next':
                    Ret := Format(P.FindNextField(P.Descr, Target));
                'Prev':
                    Ret := Format(P.FindPreviousField(P.Descr, Target));
                'Key':
                    Ret := Format(P.GoToKey(Target));
                'Rec':
                    Ret := Format(P.GoToRecord(Row));
                'Int':
                    Ret := Format(P.GoToKey(5));
            end
        else begin
            asserterror
            begin
                case Method of
                    'First':
                        P.FindFirstField(P.Descr, Target);
                    'Next':
                        P.FindNextField(P.Descr, Target);
                    'Prev':
                        P.FindPreviousField(P.Descr, Target);
                    'Key':
                        P.GoToKey(Target);
                    'Rec':
                        P.GoToRecord(Row);
                    'Int':
                        P.GoToKey(5);
                end;
                Error('noerr');
            end;
            Ret := GetLastErrorText() + '/' + GetLastErrorCode();
        end;
        // The row is read inside asserterror: on BC 29 some of these calls leave the page closed.
        asserterror Error('%1|%2', P."Code".Value(), P.Descr.Value());
        Got := StrSubstNo('%1|%2', Ret, GetLastErrorText());
        if Got <> Expected then
            Error('%1', Got);
    end;

    [Test]
    procedure FindFirst_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure FindFirst_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'First', 'z', true, 'No||');
    end;

    [Test]
    procedure FindFirst_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure FindNext_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure FindNext_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Next', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindNext_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure FindPrev_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure FindPrev_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Prev', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindPrev_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure GoToKey_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure GoToKey_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Key', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToKey_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure GoToRecord_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure GoToRecord_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Rec', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToRecord_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure GoToKey_Lowercase_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'zz', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure GoToKey_OwnLowercase_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'b', true, 'No|D|d');
    end;

    [Test]
    procedure GoToKey_Integer_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Int', '', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;
}

codeunit 68025 "LT FFD Row Gone CE"
{
    // The page: a card opened to edit.
    Subtype = Test;
    TestPermissions = Disabled;

    /// Stands on row At, deletes it (NewKey empty), renames it to NewKey or leaves it (NewKey = At), makes the call, and reads the answer or the error, the row the page shows
    /// and, on a page with row triggers, the triggers that ran.
    local procedure Cell(Codes: Text; At: Text; NewKey: Text; Method: Text; Target: Text; Used: Boolean; Expected: Text)
    var
        Row: Record "LT FFD Row";
        Data: Codeunit "LT FFD Row Gone Data";
        P: TestPage "LT FFD Card";
        Ret: Text;
        Got: Text;
    begin
#if BC29PLUS
        // BC 29 leaves this page closed when a used FindNextField or FindPreviousField misses after the only row was deleted.
        if (Codes = 'A') and (NewKey = '') and (Method in ['Next', 'Prev']) and (Target = 'z') and Used then
            Expected := 'No|The TestPage is not open.';
#endif
        Data.Rows(Codes);
        P.OpenEdit();
        P.GoToKey(At);
        Data.Remove(Row, At, NewKey);
        if Method = 'Rec' then
            Row."Code" := CopyStr(Target, 1, 10);
        if Used then
            case Method of
                'First':
                    Ret := Format(P.FindFirstField(P.Descr, Target));
                'Next':
                    Ret := Format(P.FindNextField(P.Descr, Target));
                'Prev':
                    Ret := Format(P.FindPreviousField(P.Descr, Target));
                'Key':
                    Ret := Format(P.GoToKey(Target));
                'Rec':
                    Ret := Format(P.GoToRecord(Row));
                'Int':
                    Ret := Format(P.GoToKey(5));
            end
        else begin
            asserterror
            begin
                case Method of
                    'First':
                        P.FindFirstField(P.Descr, Target);
                    'Next':
                        P.FindNextField(P.Descr, Target);
                    'Prev':
                        P.FindPreviousField(P.Descr, Target);
                    'Key':
                        P.GoToKey(Target);
                    'Rec':
                        P.GoToRecord(Row);
                    'Int':
                        P.GoToKey(5);
                end;
                Error('noerr');
            end;
            Ret := GetLastErrorText() + '/' + GetLastErrorCode();
        end;
        // The row is read inside asserterror: on BC 29 some of these calls leave the page closed.
        asserterror Error('%1|%2', P."Code".Value(), P.Descr.Value());
        Got := StrSubstNo('%1|%2', Ret, GetLastErrorText());
        if Got <> Expected then
            Error('%1', Got);
    end;

    [Test]
    procedure FindFirst_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure FindFirst_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'First', 'z', true, 'No||');
    end;

    [Test]
    procedure FindFirst_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure FindNext_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure FindNext_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Next', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindNext_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure FindPrev_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure FindPrev_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Prev', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindPrev_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure GoToKey_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure GoToKey_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Key', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToKey_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure GoToRecord_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure GoToRecord_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Rec', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToRecord_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure GoToKey_Lowercase_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'zz', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure GoToKey_OwnLowercase_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'b', true, 'No|D|d');
    end;

    [Test]
    procedure GoToKey_Integer_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Int', '', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;
}

codeunit 68026 "LT FFD Row Gone CR"
{
    // The page: a card with Editable = false.
    Subtype = Test;
    TestPermissions = Disabled;

    /// Stands on row At, deletes it (NewKey empty), renames it to NewKey or leaves it (NewKey = At), makes the call, and reads the answer or the error, the row the page shows
    /// and, on a page with row triggers, the triggers that ran.
    local procedure Cell(Codes: Text; At: Text; NewKey: Text; Method: Text; Target: Text; Used: Boolean; Expected: Text)
    var
        Row: Record "LT FFD Row";
        Data: Codeunit "LT FFD Row Gone Data";
        P: TestPage "LT FFD RCard";
        Ret: Text;
        Got: Text;
    begin
#if BC29PLUS
        // BC 29 leaves this page closed when a used FindNextField or FindPreviousField misses after the only row was deleted.
        if (Codes = 'A') and (NewKey = '') and (Method in ['Next', 'Prev']) and (Target = 'z') and Used then
            Expected := 'No|The TestPage is not open.';
#endif
        Data.Rows(Codes);
        P.OpenEdit();
        P.GoToKey(At);
        Data.Remove(Row, At, NewKey);
        if Method = 'Rec' then
            Row."Code" := CopyStr(Target, 1, 10);
        if Used then
            case Method of
                'First':
                    Ret := Format(P.FindFirstField(P.Descr, Target));
                'Next':
                    Ret := Format(P.FindNextField(P.Descr, Target));
                'Prev':
                    Ret := Format(P.FindPreviousField(P.Descr, Target));
                'Key':
                    Ret := Format(P.GoToKey(Target));
                'Rec':
                    Ret := Format(P.GoToRecord(Row));
                'Int':
                    Ret := Format(P.GoToKey(5));
            end
        else begin
            asserterror
            begin
                case Method of
                    'First':
                        P.FindFirstField(P.Descr, Target);
                    'Next':
                        P.FindNextField(P.Descr, Target);
                    'Prev':
                        P.FindPreviousField(P.Descr, Target);
                    'Key':
                        P.GoToKey(Target);
                    'Rec':
                        P.GoToRecord(Row);
                    'Int':
                        P.GoToKey(5);
                end;
                Error('noerr');
            end;
            Ret := GetLastErrorText() + '/' + GetLastErrorCode();
        end;
        // The row is read inside asserterror: on BC 29 some of these calls leave the page closed.
        asserterror Error('%1|%2', P."Code".Value(), P.Descr.Value());
        Got := StrSubstNo('%1|%2', Ret, GetLastErrorText());
        if Got <> Expected then
            Error('%1', Got);
    end;

    [Test]
    procedure FindFirst_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure FindFirst_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'First', 'z', true, 'No||');
    end;

    [Test]
    procedure FindFirst_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure FindNext_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure FindNext_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Next', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindNext_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure FindPrev_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure FindPrev_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Prev', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindPrev_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure GoToKey_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure GoToKey_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Key', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToKey_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure GoToRecord_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure GoToRecord_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Rec', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToRecord_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure GoToKey_Lowercase_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'zz', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure GoToKey_OwnLowercase_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'b', true, 'No|D|d');
    end;

    [Test]
    procedure GoToKey_Integer_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Int', '', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;
}

codeunit 68027 "LT FFD Row Gone CN"
{
    // The page: a card with InsertAllowed = false.
    Subtype = Test;
    TestPermissions = Disabled;

    /// Stands on row At, deletes it (NewKey empty), renames it to NewKey or leaves it (NewKey = At), makes the call, and reads the answer or the error, the row the page shows
    /// and, on a page with row triggers, the triggers that ran.
    local procedure Cell(Codes: Text; At: Text; NewKey: Text; Method: Text; Target: Text; Used: Boolean; Expected: Text)
    var
        Row: Record "LT FFD Row";
        Data: Codeunit "LT FFD Row Gone Data";
        P: TestPage "LT FFD NCard";
        Ret: Text;
        Got: Text;
    begin
#if BC29PLUS
        // BC 29 leaves this page closed when a used FindNextField or FindPreviousField misses after the only row was deleted.
        if (Codes = 'A') and (NewKey = '') and (Method in ['Next', 'Prev']) and (Target = 'z') and Used then
            Expected := 'No|The TestPage is not open.';
#endif
        Data.Rows(Codes);
        P.OpenEdit();
        P.GoToKey(At);
        Data.Remove(Row, At, NewKey);
        if Method = 'Rec' then
            Row."Code" := CopyStr(Target, 1, 10);
        if Used then
            case Method of
                'First':
                    Ret := Format(P.FindFirstField(P.Descr, Target));
                'Next':
                    Ret := Format(P.FindNextField(P.Descr, Target));
                'Prev':
                    Ret := Format(P.FindPreviousField(P.Descr, Target));
                'Key':
                    Ret := Format(P.GoToKey(Target));
                'Rec':
                    Ret := Format(P.GoToRecord(Row));
                'Int':
                    Ret := Format(P.GoToKey(5));
            end
        else begin
            asserterror
            begin
                case Method of
                    'First':
                        P.FindFirstField(P.Descr, Target);
                    'Next':
                        P.FindNextField(P.Descr, Target);
                    'Prev':
                        P.FindPreviousField(P.Descr, Target);
                    'Key':
                        P.GoToKey(Target);
                    'Rec':
                        P.GoToRecord(Row);
                    'Int':
                        P.GoToKey(5);
                end;
                Error('noerr');
            end;
            Ret := GetLastErrorText() + '/' + GetLastErrorCode();
        end;
        // The row is read inside asserterror: on BC 29 some of these calls leave the page closed.
        asserterror Error('%1|%2', P."Code".Value(), P.Descr.Value());
        Got := StrSubstNo('%1|%2', Ret, GetLastErrorText());
        if Got <> Expected then
            Error('%1', Got);
    end;

    [Test]
    procedure FindFirst_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure FindFirst_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'First', 'z', true, 'No||');
    end;

    [Test]
    procedure FindFirst_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure FindNext_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure FindNext_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Next', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindNext_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure FindPrev_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure FindPrev_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Prev', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindPrev_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure GoToKey_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure GoToKey_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Key', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToKey_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure GoToRecord_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure GoToRecord_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Rec', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToRecord_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure GoToKey_Lowercase_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'zz', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure GoToKey_OwnLowercase_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'b', true, 'No|D|d');
    end;

    [Test]
    procedure GoToKey_Integer_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Int', '', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;
}

codeunit 68028 "LT FFD Row Gone CG"
{
    // The page: a card with its own OnAfterGetRecord and OnAfterGetCurrRecord.
    Subtype = Test;
    TestPermissions = Disabled;

    /// Stands on row At, deletes it (NewKey empty), renames it to NewKey or leaves it (NewKey = At), makes the call, and reads the answer or the error, the row the page shows
    /// and, on a page with row triggers, the triggers that ran.
    local procedure Cell(Codes: Text; At: Text; NewKey: Text; Method: Text; Target: Text; Used: Boolean; Expected: Text)
    var
        Row: Record "LT FFD Row";
        Data: Codeunit "LT FFD Row Gone Data";
        Log: Codeunit "LT FFD GCard Log";
        P: TestPage "LT FFD GCard";
        Ret: Text;
        Got: Text;
    begin
#if BC29PLUS
        // BC 29 leaves this page closed when FindNextField or FindPreviousField misses after the row was deleted and no row is left
        // on the side the call looks at, result used or not.
        if (NewKey = '') and (((Method = 'Next') and Codes.EndsWith(At)) or ((Method = 'Prev') and Codes.StartsWith(At))) and (Target = 'z') then
            if Used then
                Expected := 'No|The TestPage is not open.|'
            else
                Expected := 'noerr/Dialog|The TestPage is not open.|';
#endif
        Data.Rows(Codes);
        P.OpenEdit();
        P.GoToKey(At);
        Data.Remove(Row, At, NewKey);
        Log.Reset();
        if Method = 'Rec' then
            Row."Code" := CopyStr(Target, 1, 10);
        if Used then
            case Method of
                'First':
                    Ret := Format(P.FindFirstField(P.Descr, Target));
                'Next':
                    Ret := Format(P.FindNextField(P.Descr, Target));
                'Prev':
                    Ret := Format(P.FindPreviousField(P.Descr, Target));
                'Key':
                    Ret := Format(P.GoToKey(Target));
                'Rec':
                    Ret := Format(P.GoToRecord(Row));
                'Int':
                    Ret := Format(P.GoToKey(5));
            end
        else begin
            asserterror
            begin
                case Method of
                    'First':
                        P.FindFirstField(P.Descr, Target);
                    'Next':
                        P.FindNextField(P.Descr, Target);
                    'Prev':
                        P.FindPreviousField(P.Descr, Target);
                    'Key':
                        P.GoToKey(Target);
                    'Rec':
                        P.GoToRecord(Row);
                    'Int':
                        P.GoToKey(5);
                end;
                Error('noerr');
            end;
            Ret := GetLastErrorText() + '/' + GetLastErrorCode();
        end;
        // The row is read inside asserterror: on BC 29 some of these calls leave the page closed.
        asserterror Error('%1|%2', P."Code".Value(), P.Descr.Value());
        Got := StrSubstNo('%1|%2|%3', Ret, GetLastErrorText(), Log.Get());
        if Got <> Expected then
            Error('%1', Got);
    end;

    [Test]
    procedure FindFirst_Deleted_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'First', 'z', true, 'No|D|d|G:B;C:B;G:C;C:C;G:D;C:D;G:B;C:B;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure FindFirst_Deleted_First_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'A', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d|G:B;C:B;G:C;C:C;G:D;C:D;G:B;C:B;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure FindFirst_Deleted_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'z', true, 'No|D|d|G:A;C:A;G:C;C:C;G:D;C:D;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure FindFirst_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d|G:A;C:A;G:C;C:C;G:D;C:D;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure FindFirst_Deleted_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'First', 'z', true, 'No|C|c|G:A;C:A;G:B;C:B;G:C;C:C;G:A;C:A;G:B;C:B;G:C;C:C;');
    end;

    [Test]
    procedure FindFirst_Deleted_Last_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'D', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|C|c|G:A;C:A;G:B;C:B;G:C;C:C;G:A;C:A;G:B;C:B;G:C;C:C;');
    end;

    [Test]
    procedure FindFirst_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'First', 'z', true, 'No|||C:;C:;');
    end;

    [Test]
    procedure FindFirst_Deleted_Only_NoSuchRow_Stmt()
    begin
        Cell('A', 'A', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|||C:;C:;');
    end;

    [Test]
    procedure FindFirst_Renamed_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'First', 'z', true, 'No|X|a|G:B;C:B;G:C;C:C;G:D;C:D;G:X;C:X;G:B;C:B;G:C;C:C;G:D;C:D;G:X;C:X;');
    end;

    [Test]
    procedure FindFirst_Renamed_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', 'X', 'First', 'z', true, 'No|X|b|G:A;C:A;G:C;C:C;G:D;C:D;G:X;C:X;G:A;C:A;G:C;C:C;G:D;C:D;G:X;C:X;');
    end;

    [Test]
    procedure FindFirst_Renamed_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'First', 'z', true, 'No|X|d|G:A;C:A;G:B;C:B;G:C;C:C;G:X;C:X;G:A;C:A;G:B;C:B;G:C;C:C;G:X;C:X;');
    end;

    [Test]
    procedure FindFirst_Renamed_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', 'X', 'First', 'z', true, 'No|X|a|G:X;C:X;G:X;C:X;');
    end;

    [Test]
    procedure FindNext_Deleted_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'Next', 'z', true, 'No|D|d|G:B;C:B;G:C;C:C;G:D;C:D;G:B;C:B;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure FindNext_Deleted_First_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'A', '', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d|G:B;C:B;G:C;C:C;G:D;C:D;G:B;C:B;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure FindNext_Deleted_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Next', 'z', true, 'No|D|d|G:C;C:C;G:D;C:D;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure FindNext_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d|G:C;C:C;G:D;C:D;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure FindNext_Deleted_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'Next', 'z', true, 'No|D|d|');
    end;

    [Test]
    procedure FindNext_Deleted_Last_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'D', '', 'Next', 'z', false, 'noerr/Dialog|D|d|');
    end;

    [Test]
    procedure FindNext_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Next', 'z', true, 'No|A|a|');
    end;

    [Test]
    procedure FindNext_Deleted_Only_NoSuchRow_Stmt()
    begin
        Cell('A', 'A', '', 'Next', 'z', false, 'noerr/Dialog|A|a|');
    end;

    [Test]
    procedure FindNext_Renamed_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'Next', 'z', true, 'No|X|a|G:B;C:B;G:C;C:C;G:D;C:D;G:X;C:X;G:B;C:B;G:C;C:C;G:D;C:D;G:X;C:X;');
    end;

    [Test]
    procedure FindNext_Renamed_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Next', 'z', true, 'No|X|b|G:C;C:C;G:D;C:D;G:X;C:X;G:A;C:A;G:C;C:C;G:D;C:D;G:X;C:X;');
    end;

    [Test]
    procedure FindNext_Renamed_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'Next', 'z', true, 'No|X|d|G:X;C:X;G:A;C:A;G:B;C:B;G:C;C:C;G:X;C:X;');
    end;

    [Test]
    procedure FindNext_Renamed_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', 'X', 'Next', 'z', true, 'No|X|a|G:X;C:X;G:X;C:X;');
    end;

    [Test]
    procedure FindPrev_Deleted_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'Prev', 'z', true, 'No|A|a|');
    end;

    [Test]
    procedure FindPrev_Deleted_First_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'A', '', 'Prev', 'z', false, 'noerr/Dialog|A|a|');
    end;

    [Test]
    procedure FindPrev_Deleted_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Prev', 'z', true, 'No|D|d|G:A;C:A;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure FindPrev_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d|G:A;C:A;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure FindPrev_Deleted_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'Prev', 'z', true, 'No|C|c|G:C;C:C;G:B;C:B;G:A;C:A;G:A;C:A;G:B;C:B;G:C;C:C;');
    end;

    [Test]
    procedure FindPrev_Deleted_Last_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'D', '', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|C|c|G:C;C:C;G:B;C:B;G:A;C:A;G:A;C:A;G:B;C:B;G:C;C:C;');
    end;

    [Test]
    procedure FindPrev_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Prev', 'z', true, 'No|A|a|');
    end;

    [Test]
    procedure FindPrev_Deleted_Only_NoSuchRow_Stmt()
    begin
        Cell('A', 'A', '', 'Prev', 'z', false, 'noerr/Dialog|A|a|');
    end;

    [Test]
    procedure FindPrev_Renamed_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'Prev', 'z', true, 'No|A|a|');
    end;

    [Test]
    procedure FindPrev_Renamed_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Prev', 'z', true, 'No|X|b|G:A;C:A;G:A;C:A;G:C;C:C;G:D;C:D;G:X;C:X;');
    end;

    [Test]
    procedure FindPrev_Renamed_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'Prev', 'z', true, 'No|X|d|G:C;C:C;G:B;C:B;G:A;C:A;G:A;C:A;G:B;C:B;G:C;C:C;G:X;C:X;');
    end;

    [Test]
    procedure FindPrev_Renamed_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', 'X', 'Prev', 'z', true, 'No|A|a|');
    end;

    [Test]
    procedure GoToKey_Deleted_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'Key', 'ZZ', true, 'No|D|d|G:B;C:B;G:C;C:C;G:D;C:D;G:B;C:B;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure GoToKey_Deleted_First_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'A', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d|G:B;C:B;G:C;C:C;G:D;C:D;G:B;C:B;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure GoToKey_Deleted_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'ZZ', true, 'No|D|d|G:A;C:A;G:C;C:C;G:D;C:D;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure GoToKey_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d|G:A;C:A;G:C;C:C;G:D;C:D;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure GoToKey_Deleted_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'Key', 'ZZ', true, 'No|C|c|G:A;C:A;G:B;C:B;G:C;C:C;G:A;C:A;G:B;C:B;G:C;C:C;');
    end;

    [Test]
    procedure GoToKey_Deleted_Last_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'D', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|C|c|G:A;C:A;G:B;C:B;G:C;C:C;G:A;C:A;G:B;C:B;G:C;C:C;');
    end;

    [Test]
    procedure GoToKey_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Key', 'ZZ', true, 'No|||C:;C:;');
    end;

    [Test]
    procedure GoToKey_Deleted_Only_NoSuchRow_Stmt()
    begin
        Cell('A', 'A', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|||C:;C:;');
    end;

    [Test]
    procedure GoToKey_Renamed_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'Key', 'ZZ', true, 'No|X|a|G:B;C:B;G:C;C:C;G:D;C:D;G:X;C:X;G:B;C:B;G:C;C:C;G:D;C:D;G:X;C:X;');
    end;

    [Test]
    procedure GoToKey_Renamed_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Key', 'ZZ', true, 'No|X|b|G:A;C:A;G:C;C:C;G:D;C:D;G:X;C:X;G:A;C:A;G:C;C:C;G:D;C:D;G:X;C:X;');
    end;

    [Test]
    procedure GoToKey_Renamed_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'Key', 'ZZ', true, 'No|X|d|G:A;C:A;G:B;C:B;G:C;C:C;G:X;C:X;G:A;C:A;G:B;C:B;G:C;C:C;G:X;C:X;');
    end;

    [Test]
    procedure GoToKey_Renamed_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', 'X', 'Key', 'ZZ', true, 'No|X|a|G:X;C:X;G:X;C:X;');
    end;

    [Test]
    procedure GoToRecord_Deleted_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', '', 'Rec', 'ZZ', true, 'No|D|d|G:B;C:B;G:C;C:C;G:D;C:D;G:B;C:B;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure GoToRecord_Deleted_First_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'A', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d|G:B;C:B;G:C;C:C;G:D;C:D;G:B;C:B;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure GoToRecord_Deleted_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Rec', 'ZZ', true, 'No|D|d|G:A;C:A;G:C;C:C;G:D;C:D;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure GoToRecord_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d|G:A;C:A;G:C;C:C;G:D;C:D;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure GoToRecord_Deleted_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', '', 'Rec', 'ZZ', true, 'No|C|c|G:A;C:A;G:B;C:B;G:C;C:C;G:A;C:A;G:B;C:B;G:C;C:C;');
    end;

    [Test]
    procedure GoToRecord_Deleted_Last_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'D', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|C|c|G:A;C:A;G:B;C:B;G:C;C:C;G:A;C:A;G:B;C:B;G:C;C:C;');
    end;

    [Test]
    procedure GoToRecord_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Rec', 'ZZ', true, 'No|||C:;C:;');
    end;

    [Test]
    procedure GoToRecord_Deleted_Only_NoSuchRow_Stmt()
    begin
        Cell('A', 'A', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|||C:;C:;');
    end;

    [Test]
    procedure GoToRecord_Renamed_First_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'A', 'X', 'Rec', 'ZZ', true, 'No|X|a|G:B;C:B;G:C;C:C;G:D;C:D;G:X;C:X;G:B;C:B;G:C;C:C;G:D;C:D;G:X;C:X;');
    end;

    [Test]
    procedure GoToRecord_Renamed_Mid_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Rec', 'ZZ', true, 'No|X|b|G:A;C:A;G:C;C:C;G:D;C:D;G:X;C:X;G:A;C:A;G:C;C:C;G:D;C:D;G:X;C:X;');
    end;

    [Test]
    procedure GoToRecord_Renamed_Last_NoSuchRow_Used()
    begin
        Cell('A,B,C,D', 'D', 'X', 'Rec', 'ZZ', true, 'No|X|d|G:A;C:A;G:B;C:B;G:C;C:C;G:X;C:X;G:A;C:A;G:B;C:B;G:C;C:C;G:X;C:X;');
    end;

    [Test]
    procedure GoToRecord_Renamed_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', 'X', 'Rec', 'ZZ', true, 'No|X|a|G:X;C:X;G:X;C:X;');
    end;

    [Test]
    procedure GoToKey_Lowercase_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'zz', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d|G:A;C:A;G:C;C:C;G:D;C:D;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure GoToKey_Lowercase_Deleted_Only_Used()
    begin
        Cell('A', 'A', '', 'Key', 'zz', true, 'No|||C:;C:;');
    end;

    [Test]
    procedure GoToKey_OwnLowercase_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'b', true, 'No|D|d|G:A;C:A;G:C;C:C;G:D;C:D;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure GoToKey_OwnLowercase_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'b', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d|G:A;C:A;G:C;C:C;G:D;C:D;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure GoToKey_Integer_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Int', '', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d|G:A;C:A;G:C;C:C;G:D;C:D;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure GoToKey_Integer_Deleted_Only_Used()
    begin
        Cell('A', 'A', '', 'Int', '', true, 'No|||C:;C:;');
    end;

    [Test]
    procedure GoToKey_Lowercase_Kept_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', 'B', 'Key', 'zz', true, 'No|B|b|G:A;C:A;G:B;C:B;G:C;C:C;G:D;C:D;G:A;C:A;G:B;C:B;');
    end;

    [Test]
    procedure GoToKey_Lowercase_Kept_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'B', 'Key', 'zz', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b|G:A;C:A;G:B;C:B;G:C;C:C;G:D;C:D;G:A;C:A;G:B;C:B;');
    end;

    [Test]
    procedure GoToKey_Integer_Kept_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', 'B', 'Int', '', true, 'No|B|b|G:A;C:A;G:B;C:B;G:C;C:C;G:D;C:D;G:A;C:A;G:B;C:B;');
    end;

    [Test]
    procedure GoToKey_Integer_Kept_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'B', 'Int', '', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b|G:A;C:A;G:B;C:B;G:C;C:C;G:D;C:D;G:A;C:A;G:B;C:B;');
    end;
}

codeunit 68029 "LT FFD Row Gone CP"
{
    // The page: a card with a part.
    Subtype = Test;
    TestPermissions = Disabled;

    /// Stands on row At, deletes it (NewKey empty), renames it to NewKey or leaves it (NewKey = At), makes the call, and reads the answer or the error, the row the page shows
    /// and, on a page with row triggers, the triggers that ran.
    local procedure Cell(Codes: Text; At: Text; NewKey: Text; Method: Text; Target: Text; Used: Boolean; Expected: Text)
    var
        Row: Record "LT FFD Row";
        Data: Codeunit "LT FFD Row Gone Data";
        P: TestPage "LT FFD PartCard";
        Ret: Text;
        Got: Text;
    begin
#if BC29PLUS
        // BC 29 leaves this page closed when a used FindNextField or FindPreviousField misses after the only row was deleted.
        if (Codes = 'A') and (NewKey = '') and (Method in ['Next', 'Prev']) and (Target = 'z') and Used then
            Expected := 'No|The TestPage is not open.';
#endif
        Data.Rows(Codes);
        P.OpenEdit();
        P.GoToKey(At);
        Data.Remove(Row, At, NewKey);
        if Method = 'Rec' then
            Row."Code" := CopyStr(Target, 1, 10);
        if Used then
            case Method of
                'First':
                    Ret := Format(P.FindFirstField(P.Descr, Target));
                'Next':
                    Ret := Format(P.FindNextField(P.Descr, Target));
                'Prev':
                    Ret := Format(P.FindPreviousField(P.Descr, Target));
                'Key':
                    Ret := Format(P.GoToKey(Target));
                'Rec':
                    Ret := Format(P.GoToRecord(Row));
                'Int':
                    Ret := Format(P.GoToKey(5));
            end
        else begin
            asserterror
            begin
                case Method of
                    'First':
                        P.FindFirstField(P.Descr, Target);
                    'Next':
                        P.FindNextField(P.Descr, Target);
                    'Prev':
                        P.FindPreviousField(P.Descr, Target);
                    'Key':
                        P.GoToKey(Target);
                    'Rec':
                        P.GoToRecord(Row);
                    'Int':
                        P.GoToKey(5);
                end;
                Error('noerr');
            end;
            Ret := GetLastErrorText() + '/' + GetLastErrorCode();
        end;
        // The row is read inside asserterror: on BC 29 some of these calls leave the page closed.
        asserterror Error('%1|%2', P."Code".Value(), P.Descr.Value());
        Got := StrSubstNo('%1|%2', Ret, GetLastErrorText());
        if Got <> Expected then
            Error('%1', Got);
    end;

    [Test]
    procedure FindFirst_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure FindFirst_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'First', 'z', true, 'No||');
    end;

    [Test]
    procedure FindFirst_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure FindNext_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure FindNext_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Next', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindNext_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure FindPrev_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure FindPrev_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Prev', 'z', true, 'No|A|a');
    end;

    [Test]
    procedure FindPrev_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure GoToKey_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure GoToKey_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Key', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToKey_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure GoToRecord_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure GoToRecord_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Rec', 'ZZ', true, 'No||');
    end;

    [Test]
    procedure GoToRecord_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b');
    end;

    [Test]
    procedure GoToKey_Lowercase_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'zz', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;

    [Test]
    procedure GoToKey_OwnLowercase_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'b', true, 'No|D|d');
    end;

    [Test]
    procedure GoToKey_Integer_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Int', '', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d');
    end;
}

codeunit 68032 "LT FFD Row Gone CX"
{
    // The page: a card whose page extension has OnAfterGetRecord and OnAfterGetCurrRecord.
    Subtype = Test;
    TestPermissions = Disabled;

    /// Stands on row At, deletes it (NewKey empty), renames it to NewKey or leaves it (NewKey = At), makes the call, and reads the answer or the error, the row the page shows
    /// and, on a page with row triggers, the triggers that ran.
    local procedure Cell(Codes: Text; At: Text; NewKey: Text; Method: Text; Target: Text; Used: Boolean; Expected: Text)
    var
        Row: Record "LT FFD Row";
        Data: Codeunit "LT FFD Row Gone Data";
        Log: Codeunit "LT FFD YCard Log";
        P: TestPage "LT FFD YCard";
        Ret: Text;
        Got: Text;
    begin
#if BC29PLUS
        // BC 29 leaves this page closed when a used FindNextField or FindPreviousField misses after the only row was deleted.
        if (Codes = 'A') and (NewKey = '') and (Method in ['Next', 'Prev']) and (Target = 'z') and Used then
            Expected := 'No|The TestPage is not open.|';
#endif
        Data.Rows(Codes);
        P.OpenEdit();
        P.GoToKey(At);
        Data.Remove(Row, At, NewKey);
        Log.Reset();
        if Method = 'Rec' then
            Row."Code" := CopyStr(Target, 1, 10);
        if Used then
            case Method of
                'First':
                    Ret := Format(P.FindFirstField(P.Descr, Target));
                'Next':
                    Ret := Format(P.FindNextField(P.Descr, Target));
                'Prev':
                    Ret := Format(P.FindPreviousField(P.Descr, Target));
                'Key':
                    Ret := Format(P.GoToKey(Target));
                'Rec':
                    Ret := Format(P.GoToRecord(Row));
                'Int':
                    Ret := Format(P.GoToKey(5));
            end
        else begin
            asserterror
            begin
                case Method of
                    'First':
                        P.FindFirstField(P.Descr, Target);
                    'Next':
                        P.FindNextField(P.Descr, Target);
                    'Prev':
                        P.FindPreviousField(P.Descr, Target);
                    'Key':
                        P.GoToKey(Target);
                    'Rec':
                        P.GoToRecord(Row);
                    'Int':
                        P.GoToKey(5);
                end;
                Error('noerr');
            end;
            Ret := GetLastErrorText() + '/' + GetLastErrorCode();
        end;
        // The row is read inside asserterror: on BC 29 some of these calls leave the page closed.
        asserterror Error('%1|%2', P."Code".Value(), P.Descr.Value());
        Got := StrSubstNo('%1|%2|%3', Ret, GetLastErrorText(), Log.Get());
        if Got <> Expected then
            Error('%1', Got);
    end;

    [Test]
    procedure FindFirst_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d|G:A;C:A;G:C;C:C;G:D;C:D;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure FindFirst_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'First', 'z', true, 'No|||C:;C:;');
    end;

    [Test]
    procedure FindFirst_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'First', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b|G:A;C:A;G:C;C:C;G:D;C:D;G:X;C:X;G:A;C:A;G:C;C:C;G:D;C:D;G:X;C:X;');
    end;

    [Test]
    procedure FindNext_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d|G:C;C:C;G:D;C:D;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure FindNext_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Next', 'z', true, 'No|A|a|');
    end;

    [Test]
    procedure FindNext_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Next', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b|G:C;C:C;G:D;C:D;G:X;C:X;G:A;C:A;G:C;C:C;G:D;C:D;G:X;C:X;');
    end;

    [Test]
    procedure FindPrev_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d|G:A;C:A;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure FindPrev_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Prev', 'z', true, 'No|A|a|');
    end;

    [Test]
    procedure FindPrev_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Prev', 'z', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b|G:A;C:A;G:A;C:A;G:C;C:C;G:D;C:D;G:X;C:X;');
    end;

    [Test]
    procedure GoToKey_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d|G:A;C:A;G:C;C:C;G:D;C:D;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure GoToKey_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Key', 'ZZ', true, 'No|||C:;C:;');
    end;

    [Test]
    procedure GoToKey_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Key', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b|G:A;C:A;G:C;C:C;G:D;C:D;G:X;C:X;G:A;C:A;G:C;C:C;G:D;C:D;G:X;C:X;');
    end;

    [Test]
    procedure GoToRecord_Deleted_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d|G:A;C:A;G:C;C:C;G:D;C:D;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure GoToRecord_Deleted_Only_NoSuchRow_Used()
    begin
        Cell('A', 'A', '', 'Rec', 'ZZ', true, 'No|||C:;C:;');
    end;

    [Test]
    procedure GoToRecord_Renamed_Mid_NoSuchRow_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'X', 'Rec', 'ZZ', false, 'The row does not exist on the TestPage./TestRowNotFound|X|b|G:A;C:A;G:C;C:C;G:D;C:D;G:X;C:X;G:A;C:A;G:C;C:C;G:D;C:D;G:X;C:X;');
    end;

    [Test]
    procedure GoToKey_Lowercase_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'zz', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d|G:A;C:A;G:C;C:C;G:D;C:D;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure GoToKey_OwnLowercase_Deleted_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', '', 'Key', 'b', true, 'No|D|d|G:A;C:A;G:C;C:C;G:D;C:D;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure GoToKey_Integer_Deleted_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', '', 'Int', '', false, 'The row does not exist on the TestPage./TestRowNotFound|D|d|G:A;C:A;G:C;C:C;G:D;C:D;G:A;C:A;G:C;C:C;G:D;C:D;');
    end;

    [Test]
    procedure GoToKey_Lowercase_Kept_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', 'B', 'Key', 'zz', true, 'No|B|b|G:A;C:A;G:B;C:B;G:C;C:C;G:D;C:D;G:A;C:A;G:B;C:B;');
    end;

    [Test]
    procedure GoToKey_Lowercase_Kept_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'B', 'Key', 'zz', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b|G:A;C:A;G:B;C:B;G:C;C:C;G:D;C:D;G:A;C:A;G:B;C:B;');
    end;

    [Test]
    procedure GoToKey_Integer_Kept_Mid_Used()
    begin
        Cell('A,B,C,D', 'B', 'B', 'Int', '', true, 'No|B|b|G:A;C:A;G:B;C:B;G:C;C:C;G:D;C:D;G:A;C:A;G:B;C:B;');
    end;

    [Test]
    procedure GoToKey_Integer_Kept_Mid_Stmt()
    begin
        Cell('A,B,C,D', 'B', 'B', 'Int', '', false, 'The row does not exist on the TestPage./TestRowNotFound|B|b|G:A;C:A;G:B;C:B;G:C;C:C;G:D;C:D;G:A;C:A;G:B;C:B;');
    end;
}
