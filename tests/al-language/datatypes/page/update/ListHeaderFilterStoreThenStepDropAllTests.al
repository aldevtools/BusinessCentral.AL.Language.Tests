// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-first-method
// Scope: in-scope
// A List page without OnNewRecord is opened with OpenEdit and filtered by a header field. An action stores the new-row
// line outside the filtered view with CurrPage.SaveRecord. Then every held row leaves the view and the test calls
// First, Next, Next, Previous. The C_ entry counts how often OnAfterGetCurrRecord ran on the empty line.
// Test names: O<rows>_A_FNNP = the action right after the header filter; O<rows>_NA_FNNP = New() before the action.
// With 45 rows and no New() the current row is K001, not the new line.
// The other tests: rows, moves before the store (W New, L Last, N Next, P Previous), store key (Z = Z9, K = K001A), moves
// after the store, writes of the test in their order: M moves K001..K999 out of the view, 2 moves K001 and K002 out, D deletes
// K001..K999, x y z delete K001, K002, K003, A inserts A0, E inserts L1, Y inserts ZZ, V moves Q5 into the view, S moves Z9
// into it. The page does not read a row that came into the view after the store.
// Fixtures: ListHeaderFilterStoreThenStepFixtures.al.
// Measured on BC 28.5 only.
// BC versions: 27-29

codeunit 53107 "NLS Store Then Drop All Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "NLS Log";

    [Test] procedure O1_A_FNNP() begin Cell(1, false, 'store=/:R_..Z9*3;|after=/:|F=false,/:R_K001;C_..*2;|N=false,/:|N=false,/:|P=false,/:|close=|db=2,Z9'); end;
    [Test] procedure O2_A_FNNP() begin Cell(2, false, 'store=/:R_..Z9*3;|after=/:|F=false,/:R_K001..K002*2;C_..*3;|N=false,/:|N=false,/:|P=false,/:|close=|db=3,Z9'); end;
    [Test] procedure O3_A_FNNP() begin Cell(3, false, 'store=/:R_..Z9*3;|after=/:|F=false,/:R_K001..K003*3;C_..*4;|N=false,/:|N=false,/:|P=false,/:|close=|db=4,Z9'); end;
    [Test] procedure O45_A_FNNP() begin Cell(45, false, 'store=K001/x:R_K001..K001*46;C_K001;|after=K001/x:|F=true,K001/x:|N=true,/:R_K002..K040*42;C_..*41;|N=false,/:|P=false,/:|close=|db=45,K045'); end;
    [Test] procedure O1_NA_FNNP() begin Cell(1, true, 'store=/:R_..Z9*3;|after=/:|F=false,/:R_K001;C_..*2;|N=false,/:|N=false,/:|P=false,/:|close=|db=2,Z9'); end;
    [Test] procedure O2_NA_FNNP() begin Cell(2, true, 'store=/:R_..Z9*3;|after=/:|F=false,/:R_K001..K002*2;C_..*3;|N=false,/:|N=false,/:|P=false,/:|close=|db=3,Z9'); end;
    [Test] procedure O3_NA_FNNP() begin Cell(3, true, 'store=/:R_..Z9*3;|after=/:|F=false,/:R_K001..K003*3;C_..*4;|N=false,/:|N=false,/:|P=false,/:|close=|db=4,Z9'); end;
    [Test] procedure O10_NA_FNNP() begin Cell(10, true, 'store=/:R_..Z9*3;|after=/:|F=false,/:R_K001..K010*10;C_..*11;|N=false,/:|N=false,/:|P=false,/:|close=|db=11,Z9'); end;
    [Test] procedure O45_NA_FNNP() begin Cell(45, true, 'store=K045/:R_..K045*45;C_K045;R_Z9;|after=K045/:|F=false,/:R_K045..K045*43;C_..*42;|N=false,/:|N=false,/:|P=false,/:|close=|db=46,Z9'); end;
    // First from the line, every row left the view.
    [Test] procedure A19_0() begin ToLine(19, '', 'Z', 'M', 'R_K001..K019*19;C_..*20;', 21); end;
    [Test] procedure A20_0() begin ToLine(20, '', 'Z', 'M', 'R_K001..K020*20;C_..*21;', 22); end;
    [Test] procedure A21_0() begin ToLine(21, '', 'Z', 'M', 'R_K001..K021*21;C_..*22;', 23); end;
    [Test] procedure A19_W() begin ToLine(19, 'W', 'Z', 'M', 'R_K001..K019*19;C_..*20;', 21); end;
    [Test] procedure A20_W() begin ToLine(20, 'W', 'Z', 'M', 'R_K001..K020*20;C_..*21;', 22); end;
    [Test] procedure A21_W() begin ToLine(21, 'W', 'Z', 'M', 'R_K001..K021*21;C_..*22;', 23); end;
    [Test] procedure A40_W() begin ToLine(40, 'W', 'Z', 'M', 'R_K001;C_..*2;', 42); end;
    [Test] procedure A3_LN() begin ToLine(3, 'LN', 'Z', 'M', 'R_K001..K003*3;C_..*4;', 5); end;
    [Test] procedure A19_LN() begin ToLine(19, 'LN', 'Z', 'M', 'R_K001..K019*19;C_..*20;', 21); end;
    [Test] procedure A20_LN() begin ToLine(20, 'LN', 'Z', 'M', 'R_K001..K020*20;C_..*21;', 22); end;
    [Test] procedure A21_LN() begin ToLine(21, 'LN', 'Z', 'M', 'R_K001..K021*21;C_..*22;', 23); end;
    [Test] procedure A40_LN() begin ToLine(40, 'LN', 'Z', 'M', 'R_K001..K040*40;C_..*41;', 42); end;
    [Test] procedure A45_LN() begin ToLine(45, 'LN', 'Z', 'M', 'R_K001..K045*45;C_..*46;', 47); end;
    // The row at the place of the stored row is held.
    [Test] procedure B3_W() begin ToLine(3, 'W', 'K', 'M', 'R_K001..K003*3;C_..*4;', 5); end;
    [Test] procedure B21_W() begin ToLine(21, 'W', 'K', 'M', 'R_K001..K021*21;C_..*22;', 23); end;
    [Test] procedure B45_W() begin ToLine(45, 'W', 'K', 'M', 'R_K001;C_..*2;', 47); end;
    [Test] procedure B21_WxL() begin Steps(21, 'W', 'K', 'L', 'M', 'at=|store=/:R_..K001A*3;|L=true,K021/:C_..*3;R_K021..K021*2;C_K021;|after=K021/:|F=false,/:R_K001..K021*21;C_..*22;|N=false,/:|N=false,/:|P=false,/:|close=|db=23'); end;
    [Test] procedure B40_WxL() begin Steps(40, 'W', 'K', 'L', 'M', 'at=|store=/:R_..K001A*3;|L=true,K040/:R_K040;C_;R_K040..K040*2;C_K040;|after=K040/:|F=false,/:R_K001;C_..*2;|N=false,/:|N=false,/:|P=false,/:|close=|db=42'); end;
    [Test] procedure B45_WxL() begin Steps(45, 'W', 'K', 'L', 'M', 'at=|store=/:R_..K001A*3;|L=true,K045/:R_K040..K045*6;C_;R_K045..K045*2;C_K045;|after=K045/:|F=false,/:R_K001;C_..*2;|N=false,/:|N=false,/:|P=false,/:|close=|db=47'); end;
    // First from a row.
    [Test] procedure C3_P() begin Steps(3, '', 'Z', 'P', 'M', 'at=|store=/:R_..Z9*3;|P=true,K003/:R_K003..K003*2;C_K003;|after=K003/:|F=false,/:R_K001..K003*3;C_..*4;|N=false,/:|N=false,/:|P=false,/:|close=|db=5'); end;
    [Test] procedure C3_PP() begin Steps(3, '', 'Z', 'PP', 'M', 'at=|store=/:R_..Z9*3;|P=true,K003/:R_K003..K003*2;C_K003;|P=true,K002/:R_K002..K002*2;C_K002;|after=K002/:|F=false,/:R_K001..K003*3;C_..*4;|N=false,/:|N=false,/:|P=false,/:|close=|db=5'); end;
    [Test] procedure C19_P() begin Steps(19, '', 'Z', 'P', 'M', 'at=|store=/:R_..Z9*3;|P=true,K019/:R_K019..K019*2;C_K019;|after=K019/:|F=false,/:R_K001..K019*19;C_..*20;|N=false,/:|N=false,/:|P=false,/:|close=|db=21'); end;
    // The view has a row that came into it after the store.
    [Test] procedure I1_AM() begin ToLine(1, '', 'Z', 'AM', 'R_K001;C_..*2;', 4); end;
    [Test] procedure I1_EM() begin ToLine(1, '', 'Z', 'EM', 'R_K001;C_..*2;', 4); end;
    [Test] procedure I1_YM() begin ToLine(1, '', 'Z', 'YM', 'R_K001;C_..*2;', 4); end;
    [Test] procedure I3_AM() begin ToLine(3, '', 'Z', 'AM', 'R_K001..K003*3;C_..*4;', 6); end;
    [Test] procedure I3_EM() begin ToLine(3, '', 'Z', 'EM', 'R_K001..K003*3;C_..*4;', 6); end;
    [Test] procedure I3_YM() begin ToLine(3, '', 'Z', 'YM', 'R_K001..K003*3;C_..*4;', 6); end;
    [Test] procedure I3_AEM() begin ToLine(3, '', 'Z', 'AEM', 'R_K001..K003*3;C_..*4;', 7); end;
    [Test] procedure I3_VM() begin ToLine(3, '', 'Z', 'VM', 'R_K001..K003*3;C_..*4;', 5); end;
    [Test] procedure I3_SM() begin ToLine(3, '', 'Z', 'SM', 'R_K001..K003*3;C_..*4;', 5); end;
    [Test] procedure I3_MA() begin ToLine(3, '', 'Z', 'MA', 'R_K001..K003*3;C_..*4;', 6); end;
    [Test] procedure I19_EM() begin ToLine(19, '', 'Z', 'EM', 'R_K001..K019*19;C_..*20;', 22); end;
    [Test] procedure I3_A2() begin Steps(3, '', 'Z', '', 'A2', 'at=|store=/:R_..Z9*3;|after=/:|F=true,K003/:R_K001..K003*4;C_K003;|N=true,/:C_;|N=false,/:|P=true,K003/:R_K003..K003*2;C_K003;|close=|db=6'); end;
    [Test] procedure I3_E2() begin Steps(3, '', 'Z', '', 'E2', 'at=|store=/:R_..Z9*3;|after=/:|F=true,K003/:R_K001..K003*4;C_K003;|N=true,/:C_;|N=false,/:|P=true,K003/:R_K003..K003*2;C_K003;|close=|db=6'); end;
    [Test] procedure I3_2() begin Steps(3, '', 'Z', '', '2', 'at=|store=/:R_..Z9*3;|after=/:|F=true,K003/:R_K001..K003*4;C_K003;|N=true,/:C_;|N=false,/:|P=true,K003/:R_K003..K003*2;C_K003;|close=|db=5'); end;
    // Rows that were deleted.
    [Test] procedure D1_D() begin ToLine(1, '', 'Z', 'D', 'C_..*2;', 2); end;
    [Test] procedure D3_D() begin ToLine(3, '', 'Z', 'D', 'C_..*4;', 2); end;
    [Test] procedure D3_xM() begin ToLine(3, '', 'Z', 'xM', 'R_K002..K003*2;C_..*4;', 4); end;
    [Test] procedure D3_yM() begin ToLine(3, '', 'Z', 'yM', 'R_K001..K003*2;C_..*4;', 4); end;
    [Test] procedure D3_zM() begin ToLine(3, '', 'Z', 'zM', 'R_K001..K002*2;C_..*4;', 4); end;
    [Test] procedure D2_xM() begin ToLine(2, '', 'Z', 'xM', 'R_K002;C_..*3;', 3); end;
    [Test] procedure D3_xEM() begin ToLine(3, '', 'Z', 'xEM', 'R_K002..K003*2;C_..*4;', 5); end;

    // First goes to the line with the entries First, and the moves after it run nothing.
    local procedure ToLine(Count: Integer; Before: Text; Store: Text; Writes: Text; First: Text; Rows: Integer)
    var
        Stored: Text;
    begin
        Stored := 'Z9';
        if Store = 'K' then
            Stored := 'K001A';
        Steps(Count, Before, Store, '', Writes, StrSubstNo(
            'at=|store=/:R_..%1*3;|after=/:|F=false,/:%2|N=false,/:|N=false,/:|P=false,/:|close=|db=%3', Stored, First, Rows));
    end;

    local procedure Steps(Count: Integer; Before: Text; Store: Text; After: Text; Writes: Text; Wanted: Text)
    var
        P: TestPage "NLS Plain List";
        Row: Record "NLS Row";
        Seen: Text;
        I: Integer;
    begin
        Log.Start();
        Row.DeleteAll();
        for I := 1 to Count do
            AddRow(CopyStr('K' + CopyStr(Format(1000 + I, 0, 9), 2), 1, 20), 1);
        AddRow('Q5', 9);
        P.OpenEdit();
        P.BatchCtl.SetValue(1);
        Moves(P, Before, Seen);
        Log.Take();
        Seen := 'at=' + P.NoCtl.Value() + '|store=';
        if Store = 'Z' then
            P.StoreOut.Invoke()
        else
            P.StoreNear.Invoke();
        Seen += P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take();
        Moves(P, After, Seen);
        for I := 1 to StrLen(Writes) do
            WriteRows(CopyStr(Writes, I, 1));
        Seen += '|after=' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take();
        Moves(P, 'FNNP', Seen);
        P.Close();
        Seen += '|close=' + Log.Take() + '|db=' + Format(Row.Count());
        Assert.AreEqual(Wanted, Seen, 'what the page showed');
    end;

    local procedure Moves(var P: TestPage "NLS Plain List"; How: Text; var Seen: Text)
    var
        Moved: Boolean;
        I: Integer;
    begin
        for I := 1 to StrLen(How) do begin
            case CopyStr(How, I, 1) of
                'W':
                    P.New();
                'L':
                    Moved := P.Last();
                'N':
                    Moved := P.Next();
                'P':
                    Moved := P.Previous();
                'F':
                    Moved := P.First();
            end;
            Seen += '|' + CopyStr(How, I, 1) + '=' + Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take();
        end;
    end;

    local procedure WriteRows(What: Text)
    var
        Row: Record "NLS Row";
    begin
        case What of
            'M':
                begin
                    Row.SetRange("No.", 'K001', 'K999');
                    Row.ModifyAll(Batch, 9);
                end;
            '2':
                begin
                    Row.SetRange("No.", 'K001', 'K002');
                    Row.ModifyAll(Batch, 9);
                end;
            'D':
                begin
                    Row.SetRange("No.", 'K001', 'K999');
                    Row.DeleteAll();
                end;
            'x':
                RemoveRow('K001');
            'y':
                RemoveRow('K002');
            'z':
                RemoveRow('K003');
            'A':
                AddRow('A0', 1);
            'E':
                AddRow('L1', 1);
            'Y':
                AddRow('ZZ', 1);
            'V':
                MoveIn('Q5');
            'S':
                MoveIn('Z9');
        end;
    end;

    local procedure AddRow(No: Code[20]; Batch: Integer)
    var
        Row: Record "NLS Row";
    begin
        Row.Init();
        Row."No." := No;
        Row.Batch := Batch;
        Row.Insert();
    end;

    local procedure RemoveRow(No: Code[20])
    var
        Row: Record "NLS Row";
    begin
        Row.Get(No);
        Row.Delete();
    end;

    local procedure MoveIn(No: Code[20])
    var
        Row: Record "NLS Row";
    begin
        Row.Get(No);
        Row.Batch := 1;
        Row.Modify();
    end;

    local procedure Cell(Count: Integer; CallNew: Boolean; Wanted: Text)
    var
        P: TestPage "NLS Plain List";
        Row: Record "NLS Row";
        Seen: Text;
        Moved: Boolean;
        I: Integer;
    begin
        Log.Start();
        Row.DeleteAll();
        for I := 1 to Count do begin
            Row.Init();
            Row."No." := CopyStr('K' + CopyStr(Format(1000 + I, 0, 9), 2), 1, 20);
            Row.Batch := 1;
            Row.Insert();
        end;
        P.OpenEdit();
        P.BatchCtl.SetValue(1);
        if CallNew then
            P.New();
        Log.Take();
        P.StoreOut.Invoke();
        Seen := 'store=' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take();
        Row.SetRange("No.", 'K001', 'K999');
        Row.ModifyAll(Batch, 9);
        Row.Reset();
        Seen += '|after=' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take();
        for I := 1 to 4 do begin
            case I of
                1:
                    begin
                        Moved := P.First();
                        Seen += '|F=';
                    end;
                2, 3:
                    begin
                        Moved := P.Next();
                        Seen += '|N=';
                    end;
                4:
                    begin
                        Moved := P.Previous();
                        Seen += '|P=';
                    end;
            end;
            Seen += Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take();
        end;
        P.Close();
        Seen += '|close=' + Log.Take() + '|db=' + Format(Row.Count());
        if Row.FindLast() then
            Seen += ',' + Row."No.";
        Assert.AreEqual(Wanted, Seen, 'what the page showed');
    end;
}
