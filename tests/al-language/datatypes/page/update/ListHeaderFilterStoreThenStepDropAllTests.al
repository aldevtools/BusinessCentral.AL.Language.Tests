// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-first-method
// Scope: in-scope
// A List page without OnNewRecord is opened with OpenEdit and filtered by a header field. An action stores the new-row
// line outside the filtered view with CurrPage.SaveRecord. Then every held row leaves the view and the test calls
// First, Next, Next, Previous. The C_ entry counts how often OnAfterGetCurrRecord ran on the empty line.
// Test names: O<rows>_A_FNNP = the action right after the header filter; O<rows>_NA_FNNP = New() before the action.
// With 45 rows and no New() the current row is K001, not the new line.
// Fixtures: ListHeaderFilterStoreThenStepFixtures.al.
// Measured on BC 28.5.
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
