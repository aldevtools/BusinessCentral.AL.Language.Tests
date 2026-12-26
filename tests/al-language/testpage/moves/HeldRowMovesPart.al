// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-next-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
//
// Which triggers First, Last, Next, Previous and Filter.SetFilter of a TestPage run on a page with a repeater.
// Each step asserts the answer, the row shown and the log since the step before (objects and log format: HeldRowMovesObjects.al).
// Facts of the pages that hold their whole view (3 rows) and have no part with a Provider link:
//   - A move inside the rows the page holds never calls OnFindRecord('-') or ('+') or OnNextRecord. It saves a changed row,
//     then reads the new row: OnAfterGetRecord, OnFindRecord('='), OnAfterGetRecord, OnAfterGetCurrRecord.
//     A page with OnFindRecord and no OnAfterGetRecord and no OnAfterGetCurrRecord is not asked OnFindRecord('=').
//   - First on the first row (also a changed one) runs and saves nothing.
//   - A test filter, also an empty one, saves a changed row and lands from the start of the view with OnFindRecord('-').
//   - The blank line of an editable page is one more line: Last runs OnAfterGetCurrRecord for it before it reads the last row.
//   - The untouched line that New() starts on the first row stays below that row after First: Next goes back onto it.
// Not measured: more rows than one window, a descending or other key, SourceTableView, trees, other trigger sets, page
//   extensions, Trap, RunModal, lookups, New() below another row than the first.
// This file: the only ListPart of a Card or a Document, and a Card with two ListParts, the second linked to the first with Provider.

codeunit 68503 "TP HRM Part Moves"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TP HRM Part Log";
        Rows: Codeunit "TP HRM Rows";
        Answer: Text;

    [Test]
    procedure PartOfCard_Find_Edit_HostMoves()
    var
        T: TestPage "TP HRM Card Find";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Next());
        Step('06 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|');
        Answer := Format(T.Next());
        Step('08 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|F=><:1;');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|D2|');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|');
        Answer := Format(T.Previous());
        Step('11 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;');
        Answer := Format(T.Previous());
        Step('12 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;');
        Answer := Format(T.Lines.First());
        Step('13 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.First());
        Step('14 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|F=><:3;');
        Answer := Format(T.Lines.First());
        Step('15 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_Find_View_HostMoves()
    var
        T: TestPage "TP HRM Card Find";
    begin
        Initialize(true);
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Next());
        Step('06 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|');
        Answer := Format(T.Next());
        Step('08 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|F=><:1;');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|D2|');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|');
        Answer := Format(T.Previous());
        Step('11 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;');
        Answer := Format(T.Previous());
        Step('12 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;');
        Answer := Format(T.Lines.First());
        Step('13 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.First());
        Step('14 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|F=><:3;');
        Answer := Format(T.Lines.First());
        Step('15 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_Find_Edit_MovesAndFilters()
    var
        T: TestPage "TP HRM Card Find";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.First());
        Step('04 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Next());
        Step('11 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.First());
        Step('12 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;');
        Answer := Format(T.Lines.First());
        Step('14 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('15 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;');
        Answer := Format(T.Lines.Last());
        Step('17 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_Find_View_MovesAndFilters()
    var
        T: TestPage "TP HRM Card Find";
    begin
        Initialize(true);
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.First());
        Step('04 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Next());
        Step('11 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.First());
        Step('12 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;');
        Answer := Format(T.Lines.First());
        Step('14 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('15 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;');
        Answer := Format(T.Lines.Last());
        Step('17 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_Find_Edit_ChangedRow()
    var
        T: TestPage "TP HRM Card Find";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|A2||A1,A2,A3,');
        T.Lines.Name.SetValue('X');
        Answer := '-';
        Step('02 Set X', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X||A1,A2,A3,');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('03 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X|F-:2;|A1,X,A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|A3||A1,X,A3,');
        T.Lines.Name.SetValue('Y');
        Answer := '-';
        Step('05 Set Y', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|3|Y||A1,X,A3,');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('06 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|A1|F-:1;|A1,X,Y,');
        T.Lines.Name.SetValue('Z');
        Answer := '-';
        Step('07 Set Z', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|Z||A1,X,Y,');
        Answer := Format(T.Lines.First());
        Step('08 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|1|Z||A1,X,Y,');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|X||Z,X,Y,');
        T.Lines.Name.SetValue('V');
        Answer := '-';
        Step('10 Set V', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|V||Z,X,Y,');
        Answer := Format(T.Lines.Next());
        Step('11 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|Y||Z,V,Y,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_Find_Edit_NoRow()
    var
        T: TestPage "TP HRM Card Find";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        T.Lines.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|9||F-:1;');
        Answer := Format(T.Lines.First());
        Step('02 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;');
        Answer := Format(T.Lines.First());
        Step('06 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_Find_Edit_BlankAndNewLine()
    var
        T: TestPage "TP HRM Card Find";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        Answer := Format(T.Lines.Last());
        Step('01 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Lines.New();
        Answer := '-';
        Step('04 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('06 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||');
        T.Lines.New();
        Answer := '-';
        Step('07 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||');
        T.Lines.Filter.SetFilter("Line No.", '1..2');
        Answer := '-';
        Step('08 Filter 1..2', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;');
        T.Lines.New();
        Answer := '-';
        Step('09 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('10 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;');
        T.Lines.New();
        Answer := '-';
        Step('11 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||');
        Answer := Format(T.Lines.Last());
        Step('12 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindNext_Edit_HostMoves()
    var
        T: TestPage "TP HRM Card FindNext";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=0:3;N-1=0:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Next());
        Step('06 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;N1=0:1;N-1=0:1;');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|');
        Answer := Format(T.Next());
        Step('08 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|F=><:1;N1=1:2;N1=0:2;N-1=0:1;');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|D2|');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|');
        Answer := Format(T.Previous());
        Step('11 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;N1=0:1;N-1=0:1;');
        Answer := Format(T.Previous());
        Step('12 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;');
        Answer := Format(T.Lines.First());
        Step('13 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.First());
        Step('14 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|F=><:3;N1=0:3;N-1=-1:2;N-1=-1:1;N-1=0:1;');
        Answer := Format(T.Lines.First());
        Step('15 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindNext_View_HostMoves()
    var
        T: TestPage "TP HRM Card FindNext";
    begin
        Initialize(true);
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=0:3;N-1=0:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Next());
        Step('06 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;N1=0:1;N-1=0:1;');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|');
        Answer := Format(T.Next());
        Step('08 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|F=><:1;N1=1:2;N1=0:2;N-1=0:1;');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|D2|');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|');
        Answer := Format(T.Previous());
        Step('11 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;N1=0:1;N-1=0:1;');
        Answer := Format(T.Previous());
        Step('12 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;');
        Answer := Format(T.Lines.First());
        Step('13 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.First());
        Step('14 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|F=><:3;N1=0:3;N-1=-1:2;N-1=-1:1;N-1=0:1;');
        Answer := Format(T.Lines.First());
        Step('15 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindNext_Edit_MovesAndFilters()
    var
        T: TestPage "TP HRM Card FindNext";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=0:3;N-1=0:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.First());
        Step('04 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;N1=1:3;N1=0:3;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Next());
        Step('11 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.First());
        Step('12 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;');
        Answer := Format(T.Lines.First());
        Step('14 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('15 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;');
        Answer := Format(T.Lines.Last());
        Step('17 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindNext_View_MovesAndFilters()
    var
        T: TestPage "TP HRM Card FindNext";
    begin
        Initialize(true);
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=0:3;N-1=0:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.First());
        Step('04 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;N1=1:3;N1=0:3;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Next());
        Step('11 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.First());
        Step('12 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;');
        Answer := Format(T.Lines.First());
        Step('14 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('15 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;');
        Answer := Format(T.Lines.Last());
        Step('17 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindNext_Edit_ChangedRow()
    var
        T: TestPage "TP HRM Card FindNext";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=0:3;N-1=0:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|A2||A1,A2,A3,');
        T.Lines.Name.SetValue('X');
        Answer := '-';
        Step('02 Set X', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X||A1,A2,A3,');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('03 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X|F-:2;N1=1:3;N1=0:3;|A1,X,A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|A3||A1,X,A3,');
        T.Lines.Name.SetValue('Y');
        Answer := '-';
        Step('05 Set Y', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|3|Y||A1,X,A3,');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('06 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;|A1,X,Y,');
        T.Lines.Name.SetValue('Z');
        Answer := '-';
        Step('07 Set Z', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|Z||A1,X,Y,');
        Answer := Format(T.Lines.First());
        Step('08 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|1|Z||A1,X,Y,');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|X||Z,X,Y,');
        T.Lines.Name.SetValue('V');
        Answer := '-';
        Step('10 Set V', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|V||Z,X,Y,');
        Answer := Format(T.Lines.Next());
        Step('11 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|Y||Z,V,Y,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindNext_Edit_NoRow()
    var
        T: TestPage "TP HRM Card FindNext";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=0:3;N-1=0:1;');
        T.Lines.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|9||F-:1;');
        Answer := Format(T.Lines.First());
        Step('02 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;');
        Answer := Format(T.Lines.First());
        Step('06 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindNext_Edit_BlankAndNewLine()
    var
        T: TestPage "TP HRM Card FindNext";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=0:3;N-1=0:1;');
        Answer := Format(T.Lines.Last());
        Step('01 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Lines.New();
        Answer := '-';
        Step('04 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('06 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||');
        T.Lines.New();
        Answer := '-';
        Step('07 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||');
        T.Lines.Filter.SetFilter("Line No.", '1..2');
        Answer := '-';
        Step('08 Filter 1..2', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=0:2;');
        T.Lines.New();
        Answer := '-';
        Step('09 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('10 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;');
        T.Lines.New();
        Answer := '-';
        Step('11 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||');
        Answer := Format(T.Lines.Last());
        Step('12 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_HostMoves()
    var
        T: TestPage "TP HRM Card FindGetCurr";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;C:0;C:0;C:0;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||C:0;C:0;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Next());
        Step('06 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|');
        Answer := Format(T.Next());
        Step('08 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|F=><:1;G:1;G:2;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|D2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('11 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('12 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;C:0;C:0;C:0;');
        Answer := Format(T.Lines.First());
        Step('13 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.First());
        Step('14 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|F=><:3;G:3;G:2;G:1;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('15 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_HostMoves()
    var
        T: TestPage "TP HRM Card FindGetCurr";
    begin
        Initialize(true);
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;C:0;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Next());
        Step('06 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|');
        Answer := Format(T.Next());
        Step('08 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|F=><:1;G:1;G:2;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|D2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('11 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('12 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;C:0;');
        Answer := Format(T.Lines.First());
        Step('13 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.First());
        Step('14 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|F=><:3;G:3;G:2;G:1;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('15 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_MovesAndFilters()
    var
        T: TestPage "TP HRM Card FindGetCurr";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('04 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;G:2;G:3;G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Next());
        Step('11 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('12 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('14 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('15 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('17 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_MovesAndFilters()
    var
        T: TestPage "TP HRM Card FindGetCurr";
    begin
        Initialize(true);
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('04 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;G:2;G:3;G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Next());
        Step('11 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('12 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('14 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('15 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('17 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_ChangedRow()
    var
        T: TestPage "TP HRM Card FindGetCurr";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|A1,A2,A3,');
        T.Lines.Name.SetValue('X');
        Answer := '-';
        Step('02 Set X', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X||A1,A2,A3,');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('03 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X|F-:2;G:2;G:3;G:2;F=:2;G:2;C:2;|A1,X,A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|A1,X,A3,');
        T.Lines.Name.SetValue('Y');
        Answer := '-';
        Step('05 Set Y', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|3|Y||A1,X,A3,');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('06 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;|A1,X,Y,');
        T.Lines.Name.SetValue('Z');
        Answer := '-';
        Step('07 Set Z', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|Z||A1,X,Y,');
        Answer := Format(T.Lines.First());
        Step('08 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|1|Z||A1,X,Y,');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|X|G:2;F=:2;G:2;C:2;|Z,X,Y,');
        T.Lines.Name.SetValue('V');
        Answer := '-';
        Step('10 Set V', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|V||Z,X,Y,');
        Answer := Format(T.Lines.Next());
        Step('11 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|Y|G:3;F=:3;G:3;C:3;|Z,V,Y,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_NoRow()
    var
        T: TestPage "TP HRM Card FindGetCurr";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        T.Lines.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|9||F-:1;C:9;C:9;C:9;');
        Answer := Format(T.Lines.First());
        Step('02 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|9||C:9;C:9;');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('06 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_BlankAndNewLine()
    var
        T: TestPage "TP HRM Card FindGetCurr";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('01 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.Lines.New();
        Answer := '-';
        Step('04 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('06 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        T.Lines.New();
        Answer := '-';
        Step('07 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        T.Lines.Filter.SetFilter("Line No.", '1..2');
        Answer := '-';
        Step('08 Filter 1..2', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;G:2;G:1;F=:1;G:1;C:1;');
        T.Lines.New();
        Answer := '-';
        Step('09 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('10 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        T.Lines.New();
        Answer := '-';
        Step('11 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        Answer := Format(T.Lines.Last());
        Step('12 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfDocument_FindGetCurr_Edit_HostMoves()
    var
        T: TestPage "TP HRM Doc FindGetCurr";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;C:0;C:0;C:0;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||C:0;C:0;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Next());
        Step('06 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|');
        Answer := Format(T.Next());
        Step('08 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|F=><:1;G:1;G:2;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|D2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('11 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('12 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;C:0;C:0;C:0;');
        Answer := Format(T.Lines.First());
        Step('13 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.First());
        Step('14 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|F=><:3;G:3;G:2;G:1;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('15 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfDocument_FindGetCurr_View_HostMoves()
    var
        T: TestPage "TP HRM Doc FindGetCurr";
    begin
        Initialize(true);
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;C:0;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Next());
        Step('06 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|');
        Answer := Format(T.Next());
        Step('08 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|F=><:1;G:1;G:2;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|D2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('11 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('12 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;C:0;');
        Answer := Format(T.Lines.First());
        Step('13 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.First());
        Step('14 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|F=><:3;G:3;G:2;G:1;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('15 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfDocument_FindGetCurr_Edit_MovesAndFilters()
    var
        T: TestPage "TP HRM Doc FindGetCurr";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('04 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;G:2;G:3;G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Next());
        Step('11 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('12 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('14 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('15 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('17 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_AllTriggers_Edit_HostMoves()
    var
        T: TestPage "TP HRM Card AllTriggers";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;C:0;C:0;C:0;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||C:0;C:0;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Next());
        Step('06 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;N1=0:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|');
        Answer := Format(T.Next());
        Step('08 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|F=><:1;G:1;N1=1:2;G:2;N1=0:2;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|D2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('11 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;N1=0:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('12 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;C:0;C:0;C:0;');
        Answer := Format(T.Lines.First());
        Step('13 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.First());
        Step('14 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|F=><:3;G:3;N1=0:3;N-1=-1:2;G:2;N-1=-1:1;G:1;N-1=0:1;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('15 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_AllTriggers_View_HostMoves()
    var
        T: TestPage "TP HRM Card AllTriggers";
    begin
        Initialize(true);
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;C:0;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Next());
        Step('06 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;N1=0:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|');
        Answer := Format(T.Next());
        Step('08 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|F=><:1;G:1;N1=1:2;G:2;N1=0:2;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|D2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('11 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;N1=0:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('12 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;C:0;');
        Answer := Format(T.Lines.First());
        Step('13 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.First());
        Step('14 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|F=><:3;G:3;N1=0:3;N-1=-1:2;G:2;N-1=-1:1;G:1;N-1=0:1;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('15 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_AllTriggers_Edit_MovesAndFilters()
    var
        T: TestPage "TP HRM Card AllTriggers";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('04 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;G:2;N1=1:3;G:3;N1=0:3;G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Next());
        Step('11 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('12 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('14 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('15 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('17 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_AllTriggers_View_MovesAndFilters()
    var
        T: TestPage "TP HRM Card AllTriggers";
    begin
        Initialize(true);
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('04 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;G:2;N1=1:3;G:3;N1=0:3;G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Next());
        Step('11 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('12 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('14 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('15 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('17 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_AllTriggers_Edit_ChangedRow()
    var
        T: TestPage "TP HRM Card AllTriggers";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|A1,A2,A3,');
        T.Lines.Name.SetValue('X');
        Answer := '-';
        Step('02 Set X', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X||A1,A2,A3,');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('03 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X|M:2;F-:2;G:2;N1=1:3;G:3;N1=0:3;G:2;F=:2;G:2;C:2;|A1,X,A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|A1,X,A3,');
        T.Lines.Name.SetValue('Y');
        Answer := '-';
        Step('05 Set Y', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|3|Y||A1,X,A3,');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('06 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|A1|M:3;F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;|A1,X,Y,');
        T.Lines.Name.SetValue('Z');
        Answer := '-';
        Step('07 Set Z', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|Z||A1,X,Y,');
        Answer := Format(T.Lines.First());
        Step('08 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|1|Z||A1,X,Y,');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|X|M:1;G:2;F=:2;G:2;C:2;|Z,X,Y,');
        T.Lines.Name.SetValue('V');
        Answer := '-';
        Step('10 Set V', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|V||Z,X,Y,');
        Answer := Format(T.Lines.Next());
        Step('11 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|Y|M:2;G:3;F=:3;G:3;C:3;|Z,V,Y,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_AllTriggers_Edit_NoRow()
    var
        T: TestPage "TP HRM Card AllTriggers";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        T.Lines.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|9||F-:1;C:9;C:9;C:9;');
        Answer := Format(T.Lines.First());
        Step('02 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|9||C:9;C:9;');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('06 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_AllTriggers_Edit_BlankAndNewLine()
    var
        T: TestPage "TP HRM Card AllTriggers";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('01 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.Lines.New();
        Answer := '-';
        Step('04 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('06 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        T.Lines.New();
        Answer := '-';
        Step('07 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        T.Lines.Filter.SetFilter("Line No.", '1..2');
        Answer := '-';
        Step('08 Filter 1..2', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=0:2;G:1;F=:1;G:1;C:1;');
        T.Lines.New();
        Answer := '-';
        Step('09 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('10 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        T.Lines.New();
        Answer := '-';
        Step('11 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        Answer := Format(T.Lines.Last());
        Step('12 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfDocument_AllTriggers_Edit_HostMoves()
    var
        T: TestPage "TP HRM Doc AllTriggers";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;C:0;C:0;C:0;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||C:0;C:0;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Next());
        Step('06 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;N1=0:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|');
        Answer := Format(T.Next());
        Step('08 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|F=><:1;G:1;N1=1:2;G:2;N1=0:2;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|D2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('11 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;N1=0:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('12 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;C:0;C:0;C:0;');
        Answer := Format(T.Lines.First());
        Step('13 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.First());
        Step('14 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|F=><:3;G:3;N1=0:3;N-1=-1:2;G:2;N-1=-1:1;G:1;N-1=0:1;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('15 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfDocument_AllTriggers_View_HostMoves()
    var
        T: TestPage "TP HRM Doc AllTriggers";
    begin
        Initialize(true);
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;C:0;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Next());
        Step('06 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;N1=0:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|');
        Answer := Format(T.Next());
        Step('08 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|F=><:1;G:1;N1=1:2;G:2;N1=0:2;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|D2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('11 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;N1=0:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('12 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;C:0;');
        Answer := Format(T.Lines.First());
        Step('13 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.First());
        Step('14 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|F=><:3;G:3;N1=0:3;N-1=-1:2;G:2;N-1=-1:1;G:1;N-1=0:1;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('15 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfDocument_AllTriggers_Edit_MovesAndFilters()
    var
        T: TestPage "TP HRM Doc AllTriggers";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('04 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;G:2;N1=1:3;G:3;N1=0:3;G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Next());
        Step('11 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('12 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('14 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('15 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('17 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_GetCurr_Edit_HostMoves()
    var
        T: TestPage "TP HRM Card GetCurr";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;C:0;C:0;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||C:0;C:0;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Next());
        Step('06 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|G:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|');
        Answer := Format(T.Next());
        Step('08 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|G:1;G:2;G:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|D2|G:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|G:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('11 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|G:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('12 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;C:0;C:0;');
        Answer := Format(T.Lines.First());
        Step('13 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.First());
        Step('14 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;G:2;G:1;G:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('15 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_GetCurr_View_HostMoves()
    var
        T: TestPage "TP HRM Card GetCurr";
    begin
        Initialize(true);
        T.OpenView();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||C:0;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Next());
        Step('06 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|G:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|');
        Answer := Format(T.Next());
        Step('08 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|G:1;G:2;G:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|D2|G:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|G:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('11 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|G:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('12 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||C:0;');
        Answer := Format(T.Lines.First());
        Step('13 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.First());
        Step('14 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;G:2;G:1;G:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('15 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_GetCurr_Edit_MovesAndFilters()
    var
        T: TestPage "TP HRM Card GetCurr";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('04 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;G:3;C:3;');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;C:0;G:3;G:3;C:3;');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|G:2;G:3;G:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Next());
        Step('11 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('12 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('14 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('15 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('17 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_GetCurr_View_MovesAndFilters()
    var
        T: TestPage "TP HRM Card GetCurr";
    begin
        Initialize(true);
        T.OpenView();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('04 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;G:3;C:3;');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|G:2;G:3;G:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Next());
        Step('11 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('12 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('14 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('15 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('17 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_GetCurr_Edit_ChangedRow()
    var
        T: TestPage "TP HRM Card GetCurr";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|A2|G:2;G:2;C:2;|A1,A2,A3,');
        T.Lines.Name.SetValue('X');
        Answer := '-';
        Step('02 Set X', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X||A1,A2,A3,');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('03 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X|G:2;G:3;G:2;G:2;C:2;|A1,X,A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|A3|G:3;G:3;C:3;|A1,X,A3,');
        T.Lines.Name.SetValue('Y');
        Answer := '-';
        Step('05 Set Y', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|3|Y||A1,X,A3,');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('06 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;|A1,X,Y,');
        T.Lines.Name.SetValue('Z');
        Answer := '-';
        Step('07 Set Z', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|Z||A1,X,Y,');
        Answer := Format(T.Lines.First());
        Step('08 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|1|Z||A1,X,Y,');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|X|G:2;G:2;C:2;|Z,X,Y,');
        T.Lines.Name.SetValue('V');
        Answer := '-';
        Step('10 Set V', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|V||Z,X,Y,');
        Answer := Format(T.Lines.Next());
        Step('11 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|Y|G:3;G:3;C:3;|Z,V,Y,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_GetCurr_Edit_NoRow()
    var
        T: TestPage "TP HRM Card GetCurr";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        T.Lines.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|9||C:9;C:9;C:9;');
        Answer := Format(T.Lines.First());
        Step('02 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|9||C:9;C:9;');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('06 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_GetCurr_Edit_BlankAndNewLine()
    var
        T: TestPage "TP HRM Card GetCurr";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('01 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;G:3;C:3;');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        T.Lines.New();
        Answer := '-';
        Step('04 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('06 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        T.Lines.New();
        Answer := '-';
        Step('07 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        T.Lines.Filter.SetFilter("Line No.", '1..2');
        Answer := '-';
        Step('08 Filter 1..2', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:1;G:1;C:1;');
        T.Lines.New();
        Answer := '-';
        Step('09 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('10 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        T.Lines.New();
        Answer := '-';
        Step('11 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        Answer := Format(T.Lines.Last());
        Step('12 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfDocument_GetCurr_Edit_HostMoves()
    var
        T: TestPage "TP HRM Doc GetCurr";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;C:0;C:0;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||C:0;C:0;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Next());
        Step('06 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|G:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|');
        Answer := Format(T.Next());
        Step('08 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|G:1;G:2;G:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|D2|G:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|G:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('11 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|G:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('12 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;C:0;C:0;');
        Answer := Format(T.Lines.First());
        Step('13 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.First());
        Step('14 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;G:2;G:1;G:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('15 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfDocument_GetCurr_View_HostMoves()
    var
        T: TestPage "TP HRM Doc GetCurr";
    begin
        Initialize(true);
        T.OpenView();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||C:0;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Next());
        Step('06 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|G:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|');
        Answer := Format(T.Next());
        Step('08 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|G:1;G:2;G:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|D2|G:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|G:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('11 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|G:1;G:1;C:1;');
        Answer := Format(T.Previous());
        Step('12 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||C:0;');
        Answer := Format(T.Lines.First());
        Step('13 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.First());
        Step('14 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;G:2;G:1;G:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('15 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfDocument_GetCurr_Edit_MovesAndFilters()
    var
        T: TestPage "TP HRM Doc GetCurr";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('04 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;G:3;C:3;');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;C:0;G:3;G:3;C:3;');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|G:2;G:3;G:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Next());
        Step('11 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('12 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('14 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('15 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('17 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure ProviderPart_Lines_Edit_HostMoves()
    var
        T: TestPage "TP HRM Provider Card";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;C:0;C:0;C:0;dF=><:1;dC:0;dC:0;dC:0;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||C:0;C:0;dF=><:0;dC:0;dC:0;dC:0;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Next());
        Step('06 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;N1=0:1;N-1=0:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|');
        Answer := Format(T.Next());
        Step('08 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|F=><:1;G:1;N1=1:2;G:2;N1=0:2;G:1;N-1=0:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Lines.Next());
        Step('09 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|D2|G:2;F=:2;G:2;C:2;dF=><:2;dG:2;dN1=0:2;dN-1=0:2;dF=:2;dG:2;dC:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|G:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Previous());
        Step('11 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;N1=0:1;N-1=0:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Previous());
        Step('12 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;C:0;C:0;C:0;dF=><:1;dC:0;dC:0;dC:0;');
        Answer := Format(T.Lines.First());
        Step('13 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.First());
        Step('14 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|F=><:3;G:3;N1=0:3;N-1=-1:2;G:2;N-1=-1:1;G:1;N-1=0:1;G:3;F=:3;G:3;C:3;dF=><:3;dG:3;dN1=0:3;dN-1=0:3;dF=:3;dG:3;dC:3;');
        Answer := Format(T.Lines.First());
        Step('15 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure ProviderPart_Lines_Edit_MovesAndFilters()
    var
        T: TestPage "TP HRM Provider Card";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;dF=><:2;dG:2;dN1=0:2;dN-1=0:2;dF=:2;dG:2;dC:2;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;dF=><:3;dG:3;dN1=0:3;dN-1=0:3;dF=:3;dG:3;dC:3;');
        Answer := Format(T.Lines.First());
        Step('04 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;dF=><:3;dG:3;dN1=0:3;dN-1=0:3;dF=:3;dG:3;dC:3;');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;dF=><:2;dG:2;dN1=0:2;dN-1=0:2;dF=:2;dG:2;dC:2;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;G:2;N1=1:3;G:3;N1=0:3;G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Next());
        Step('11 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;dF=><:3;dG:3;dN1=0:3;dN-1=0:3;dF=:3;dG:3;dC:3;');
        Answer := Format(T.Lines.First());
        Step('12 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;dF=><:2;dG:2;dN1=0:2;dN-1=0:2;dF=:2;dG:2;dC:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Lines.First());
        Step('14 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('15 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;dF=><:2;dG:2;dN1=0:2;dN-1=0:2;dF=:2;dG:2;dC:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Lines.Last());
        Step('17 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;dF=><:3;dG:3;dN1=0:3;dN-1=0:3;dF=:3;dG:3;dC:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure ProviderPart_Lines_View_MovesAndFilters()
    var
        T: TestPage "TP HRM Provider Card";
    begin
        Initialize(true);
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;dF=><:2;dG:2;dN1=0:2;dN-1=0:2;dF=:2;dG:2;dC:2;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;dF=><:3;dG:3;dN1=0:3;dN-1=0:3;dF=:3;dG:3;dC:3;');
        Answer := Format(T.Lines.First());
        Step('04 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;dF=><:3;dG:3;dN1=0:3;dN-1=0:3;dF=:3;dG:3;dC:3;');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;dF=><:2;dG:2;dN1=0:2;dN-1=0:2;dF=:2;dG:2;dC:2;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;G:2;N1=1:3;G:3;N1=0:3;G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.First());
        Step('10 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Next());
        Step('11 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;dF=><:3;dG:3;dN1=0:3;dN-1=0:3;dF=:3;dG:3;dC:3;');
        Answer := Format(T.Lines.First());
        Step('12 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;dF=><:2;dG:2;dN1=0:2;dN-1=0:2;dF=:2;dG:2;dC:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Lines.First());
        Step('14 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('15 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;dF=><:2;dG:2;dN1=0:2;dN-1=0:2;dF=:2;dG:2;dC:2;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Lines.Last());
        Step('17 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;dF=><:3;dG:3;dN1=0:3;dN-1=0:3;dF=:3;dG:3;dC:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure ProviderPart_Details_Edit_HostMoves()
    var
        T: TestPage "TP HRM Provider Card";
    begin
        Initialize(true);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Details.First());
        Step('01 First', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;C:0;C:0;C:0;dF=><:1;dC:0;dC:0;dC:0;');
        Answer := Format(T.Details.First());
        Step('03 First', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Details.Last());
        Step('04 Last', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'No|0||dC:0;dC:0;');
        Answer := Format(T.Details.First());
        Step('05 First', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Next());
        Step('06 HNext', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;N1=0:1;N-1=0:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Details.First());
        Step('07 First', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|');
        Answer := Format(T.Next());
        Step('08 HNext', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|F=><:1;G:1;N1=1:2;G:2;N1=0:2;G:1;N-1=0:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Details.Next());
        Step('09 Next', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|1||dC:1;');
        Answer := Format(T.Details.First());
        Step('10 First', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|dF=:1;dG:1;dC:1;');
        Answer := Format(T.Previous());
        Step('11 HPrevious', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;N1=0:1;N-1=0:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Previous());
        Step('12 HPrevious', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;C:0;C:0;C:0;dF=><:1;dC:0;dC:0;dC:0;');
        Answer := Format(T.Details.First());
        Step('13 First', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.First());
        Step('14 HFirst', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|F=><:3;G:3;N1=0:3;N-1=-1:2;G:2;N-1=-1:1;G:1;N-1=0:1;G:3;F=:3;G:3;C:3;dF=><:3;dG:3;dN1=0:3;dN-1=0:3;dF=:3;dG:3;dC:3;');
        Answer := Format(T.Details.First());
        Step('15 First', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure ProviderPart_Details_View_HostMoves()
    var
        T: TestPage "TP HRM Provider Card";
    begin
        Initialize(true);
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Details.First());
        Step('01 First', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;C:0;dC:0;');
        Answer := Format(T.Details.First());
        Step('03 First', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Details.Last());
        Step('04 Last', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Details.First());
        Step('05 First', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.Next());
        Step('06 HNext', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;N1=0:1;N-1=0:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Details.First());
        Step('07 First', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|');
        Answer := Format(T.Next());
        Step('08 HNext', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|F=><:1;G:1;N1=1:2;G:2;N1=0:2;G:1;N-1=0:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Details.Next());
        Step('09 Next', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'No|1|D1|');
        Answer := Format(T.Details.First());
        Step('10 First', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|1|D1|');
        Answer := Format(T.Previous());
        Step('11 HPrevious', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;N1=0:1;N-1=0:1;F=:1;G:1;C:1;dF=><:1;dG:1;dN1=0:1;dN-1=0:1;dF=:1;dG:1;dC:1;');
        Answer := Format(T.Previous());
        Step('12 HPrevious', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;C:0;dC:0;');
        Answer := Format(T.Details.First());
        Step('13 First', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'No|||');
        Answer := Format(T.First());
        Step('14 HFirst', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|F=><:3;G:3;N1=0:3;N-1=-1:2;G:2;N-1=-1:1;G:1;N-1=0:1;G:3;F=:3;G:3;C:3;dF=><:3;dG:3;dN1=0:3;dN-1=0:3;dF=:3;dG:3;dC:3;');
        Answer := Format(T.Details.First());
        Step('15 First', Answer + '|' + T.Details."Line No.".Value() + '|' + T.Details.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    local procedure Initialize(Parts: Boolean)
    begin
        Observer.Discard();
        Rows.Seed(Parts);
        Log.Take();
    end;

    local procedure Step(Name: Text; Got: Text; Want: Text)
    begin
        Observer.Observe(Name, Got);
        Observer.Expect(Name, Want);
    end;
}
