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
//   - Previous from the line New() started on the first row shows the first row, and Next goes back onto the line.
//   - New() below the second row, then First: no OnFindRecord('-').
// Not measured: more rows than one window, a descending or other key, SourceTableView, trees, other trigger sets, page
//   extensions, Trap, RunModal, lookups, what follows New() below another row than the first after First, Next.
// This file: a Worksheet of its own.

codeunit 68501 "TP HRM Worksheet Moves"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TP HRM Sheet Log";
        Rows: Codeunit "TP HRM Rows";
        Answer: Text;

    [Test]
    procedure Worksheet_Find_Edit_MovesAndFilters()
    var
        T: TestPage "TP HRM Sheet Find";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        Answer := Format(T.First());
        Step('01 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.First());
        Step('04 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Last());
        Step('07 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Previous());
        Step('08 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;');
        Answer := Format(T.First());
        Step('10 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.First());
        Step('12 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;');
        Answer := Format(T.First());
        Step('14 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('15 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;');
        Answer := Format(T.Last());
        Step('17 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Find_View_MovesAndFilters()
    var
        T: TestPage "TP HRM Sheet Find";
    begin
        Initialize(false);
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;');
        Answer := Format(T.First());
        Step('01 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.First());
        Step('04 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Last());
        Step('07 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Previous());
        Step('08 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;');
        Answer := Format(T.First());
        Step('10 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.First());
        Step('12 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;');
        Answer := Format(T.First());
        Step('14 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('15 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;');
        Answer := Format(T.Last());
        Step('17 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Find_Edit_ChangedRow()
    var
        T: TestPage "TP HRM Sheet Find";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        Answer := Format(T.Next());
        Step('01 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|A2||A1,A2,A3,');
        T.Name.SetValue('X');
        Answer := '-';
        Step('02 Set X', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X||A1,A2,A3,');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('03 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X|F-:2;|A1,X,A3,');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|A3||A1,X,A3,');
        T.Name.SetValue('Y');
        Answer := '-';
        Step('05 Set Y', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|3|Y||A1,X,A3,');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('06 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|A1|F-:1;|A1,X,Y,');
        T.Name.SetValue('Z');
        Answer := '-';
        Step('07 Set Z', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|Z||A1,X,Y,');
        Answer := Format(T.First());
        Step('08 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|1|Z||A1,X,Y,');
        Answer := Format(T.Next());
        Step('09 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|X||Z,X,Y,');
        T.Name.SetValue('V');
        Answer := '-';
        Step('10 Set V', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|V||Z,X,Y,');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|Y||Z,V,Y,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Find_Edit_NoRow()
    var
        T: TestPage "TP HRM Sheet Find";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        T.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|9||F-:1;');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Last());
        Step('03 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;');
        Answer := Format(T.First());
        Step('06 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Find_View_NoRow()
    var
        T: TestPage "TP HRM Sheet Find";
    begin
        Initialize(false);
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;');
        T.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|9||F-:1;');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Last());
        Step('03 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;');
        Answer := Format(T.First());
        Step('06 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Find_Edit_BlankAndNewLine()
    var
        T: TestPage "TP HRM Sheet Find";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        Answer := Format(T.Last());
        Step('01 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|0||');
        Answer := Format(T.First());
        Step('03 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.New();
        Answer := '-';
        Step('04 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('06 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|0||');
        T.New();
        Answer := '-';
        Step('07 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||');
        T.Filter.SetFilter("Line No.", '1..2');
        Answer := '-';
        Step('08 Filter 1..2', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;');
        T.New();
        Answer := '-';
        Step('09 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('10 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;');
        T.New();
        Answer := '-';
        Step('11 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||');
        Answer := Format(T.Last());
        Step('12 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_FindNext_Edit_MovesAndFilters()
    var
        T: TestPage "TP HRM Sheet FindNext";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=0:3;N-1=0:1;');
        Answer := Format(T.First());
        Step('01 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.First());
        Step('04 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Last());
        Step('07 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Previous());
        Step('08 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;N1=1:3;N1=0:3;');
        Answer := Format(T.First());
        Step('10 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.First());
        Step('12 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;');
        Answer := Format(T.First());
        Step('14 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('15 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;');
        Answer := Format(T.Last());
        Step('17 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_FindNext_View_MovesAndFilters()
    var
        T: TestPage "TP HRM Sheet FindNext";
    begin
        Initialize(false);
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=0:3;N-1=0:1;');
        Answer := Format(T.First());
        Step('01 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.First());
        Step('04 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Last());
        Step('07 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Previous());
        Step('08 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;N1=1:3;N1=0:3;');
        Answer := Format(T.First());
        Step('10 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.First());
        Step('12 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;');
        Answer := Format(T.First());
        Step('14 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('15 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;');
        Answer := Format(T.Last());
        Step('17 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_FindNext_Edit_ChangedRow()
    var
        T: TestPage "TP HRM Sheet FindNext";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=0:3;N-1=0:1;');
        Answer := Format(T.Next());
        Step('01 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|A2||A1,A2,A3,');
        T.Name.SetValue('X');
        Answer := '-';
        Step('02 Set X', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X||A1,A2,A3,');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('03 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X|F-:2;N1=1:3;N1=0:3;|A1,X,A3,');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|A3||A1,X,A3,');
        T.Name.SetValue('Y');
        Answer := '-';
        Step('05 Set Y', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|3|Y||A1,X,A3,');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('06 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;|A1,X,Y,');
        T.Name.SetValue('Z');
        Answer := '-';
        Step('07 Set Z', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|Z||A1,X,Y,');
        Answer := Format(T.First());
        Step('08 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|1|Z||A1,X,Y,');
        Answer := Format(T.Next());
        Step('09 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|X||Z,X,Y,');
        T.Name.SetValue('V');
        Answer := '-';
        Step('10 Set V', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|V||Z,X,Y,');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|Y||Z,V,Y,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_FindNext_Edit_NoRow()
    var
        T: TestPage "TP HRM Sheet FindNext";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=0:3;N-1=0:1;');
        T.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|9||F-:1;');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Last());
        Step('03 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;');
        Answer := Format(T.First());
        Step('06 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_FindNext_View_NoRow()
    var
        T: TestPage "TP HRM Sheet FindNext";
    begin
        Initialize(false);
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=0:3;N-1=0:1;');
        T.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|9||F-:1;');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Last());
        Step('03 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;');
        Answer := Format(T.First());
        Step('06 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_FindNext_Edit_BlankAndNewLine()
    var
        T: TestPage "TP HRM Sheet FindNext";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=0:3;N-1=0:1;');
        Answer := Format(T.Last());
        Step('01 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|0||');
        Answer := Format(T.First());
        Step('03 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.New();
        Answer := '-';
        Step('04 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('06 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|0||');
        T.New();
        Answer := '-';
        Step('07 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||');
        T.Filter.SetFilter("Line No.", '1..2');
        Answer := '-';
        Step('08 Filter 1..2', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=0:2;');
        T.New();
        Answer := '-';
        Step('09 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('10 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;');
        T.New();
        Answer := '-';
        Step('11 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||');
        Answer := Format(T.Last());
        Step('12 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure TempWorksheet_FindNext_Edit_MovesAndFilters()
    var
        T: TestPage "TP HRM TSheet FindNext";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=>:1;N1=1:2;N1=1:3;N1=0:3;N-1=0:1;');
        Answer := Format(T.First());
        Step('01 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.First());
        Step('04 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Last());
        Step('07 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Previous());
        Step('08 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;N1=1:3;N1=0:3;');
        Answer := Format(T.First());
        Step('10 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.First());
        Step('12 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;');
        Answer := Format(T.First());
        Step('14 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('15 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;');
        Answer := Format(T.Last());
        Step('17 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure TempWorksheet_FindNext_View_MovesAndFilters()
    var
        T: TestPage "TP HRM TSheet FindNext";
    begin
        Initialize(false);
        T.OpenView();
        Step('open', Log.Take(), 'F=>:1;N1=1:2;N1=1:3;N1=0:3;N-1=0:1;');
        Answer := Format(T.First());
        Step('01 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.First());
        Step('04 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Last());
        Step('07 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Previous());
        Step('08 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;N1=1:3;N1=0:3;');
        Answer := Format(T.First());
        Step('10 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.First());
        Step('12 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;');
        Answer := Format(T.First());
        Step('14 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('15 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;');
        Answer := Format(T.Last());
        Step('17 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure TempWorksheet_FindNext_Edit_ChangedRow()
    var
        T: TestPage "TP HRM TSheet FindNext";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=>:1;N1=1:2;N1=1:3;N1=0:3;N-1=0:1;');
        Answer := Format(T.Next());
        Step('01 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|A2||A1,A2,A3,');
        T.Name.SetValue('X');
        Answer := '-';
        Step('02 Set X', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X||A1,A2,A3,');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('03 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X|F-:2;N1=1:3;N1=0:3;|A1,A2,A3,');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|A3||A1,A2,A3,');
        T.Name.SetValue('Y');
        Answer := '-';
        Step('05 Set Y', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|3|Y||A1,A2,A3,');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('06 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;|A1,A2,A3,');
        T.Name.SetValue('Z');
        Answer := '-';
        Step('07 Set Z', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|Z||A1,A2,A3,');
        Answer := Format(T.First());
        Step('08 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|1|Z||A1,A2,A3,');
        Answer := Format(T.Next());
        Step('09 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|X||A1,A2,A3,');
        T.Name.SetValue('V');
        Answer := '-';
        Step('10 Set V', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|V||A1,A2,A3,');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|Y||A1,A2,A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure TempWorksheet_FindNext_Edit_NoRow()
    var
        T: TestPage "TP HRM TSheet FindNext";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=>:1;N1=1:2;N1=1:3;N1=0:3;N-1=0:1;');
        T.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|9||F-:1;');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Last());
        Step('03 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;');
        Answer := Format(T.First());
        Step('06 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure TempWorksheet_FindNext_View_NoRow()
    var
        T: TestPage "TP HRM TSheet FindNext";
    begin
        Initialize(false);
        T.OpenView();
        Step('open', Log.Take(), 'F=>:1;N1=1:2;N1=1:3;N1=0:3;N-1=0:1;');
        T.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|9||F-:1;');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Last());
        Step('03 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;');
        Answer := Format(T.First());
        Step('06 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure TempWorksheet_FindNext_Edit_BlankAndNewLine()
    var
        T: TestPage "TP HRM TSheet FindNext";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=>:1;N1=1:2;N1=1:3;N1=0:3;N-1=0:1;');
        Answer := Format(T.Last());
        Step('01 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|0||');
        Answer := Format(T.First());
        Step('03 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.New();
        Answer := '-';
        Step('04 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('06 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|0||');
        T.New();
        Answer := '-';
        Step('07 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||');
        T.Filter.SetFilter("Line No.", '1..2');
        Answer := '-';
        Step('08 Filter 1..2', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=0:2;');
        T.New();
        Answer := '-';
        Step('09 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('10 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=0:3;');
        T.New();
        Answer := '-';
        Step('11 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||');
        Answer := Format(T.Last());
        Step('12 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_FindGetCurr_Edit_MovesAndFilters()
    var
        T: TestPage "TP HRM Sheet FindGetCurr";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('01 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('04 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Last());
        Step('07 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Previous());
        Step('08 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;G:2;G:3;G:2;F=:2;G:2;C:2;');
        Answer := Format(T.First());
        Step('10 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('12 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('14 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('15 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Last());
        Step('17 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_FindGetCurr_View_MovesAndFilters()
    var
        T: TestPage "TP HRM Sheet FindGetCurr";
    begin
        Initialize(false);
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('01 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('04 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Last());
        Step('07 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Previous());
        Step('08 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;G:2;G:3;G:2;F=:2;G:2;C:2;');
        Answer := Format(T.First());
        Step('10 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('12 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('14 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('15 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Last());
        Step('17 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_FindGetCurr_Edit_ChangedRow()
    var
        T: TestPage "TP HRM Sheet FindGetCurr";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|A1,A2,A3,');
        T.Name.SetValue('X');
        Answer := '-';
        Step('02 Set X', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X||A1,A2,A3,');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('03 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X|F-:2;G:2;G:3;G:2;F=:2;G:2;C:2;|A1,X,A3,');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|A1,X,A3,');
        T.Name.SetValue('Y');
        Answer := '-';
        Step('05 Set Y', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|3|Y||A1,X,A3,');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('06 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;|A1,X,Y,');
        T.Name.SetValue('Z');
        Answer := '-';
        Step('07 Set Z', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|Z||A1,X,Y,');
        Answer := Format(T.First());
        Step('08 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|1|Z||A1,X,Y,');
        Answer := Format(T.Next());
        Step('09 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|X|G:2;F=:2;G:2;C:2;|Z,X,Y,');
        T.Name.SetValue('V');
        Answer := '-';
        Step('10 Set V', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|V||Z,X,Y,');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|Y|G:3;F=:3;G:3;C:3;|Z,V,Y,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_FindGetCurr_Edit_NoRow()
    var
        T: TestPage "TP HRM Sheet FindGetCurr";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        T.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|9||F-:1;C:9;C:9;');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Last());
        Step('03 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||C:9;C:9;');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('06 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_FindGetCurr_View_NoRow()
    var
        T: TestPage "TP HRM Sheet FindGetCurr";
    begin
        Initialize(false);
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        T.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|9||F-:1;C:9;C:9;');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Last());
        Step('03 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||C:9;C:9;');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('06 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_FindGetCurr_Edit_BlankAndNewLine()
    var
        T: TestPage "TP HRM Sheet FindGetCurr";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Last());
        Step('01 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.First());
        Step('03 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.New();
        Answer := '-';
        Step('04 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('06 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        T.New();
        Answer := '-';
        Step('07 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        T.Filter.SetFilter("Line No.", '1..2');
        Answer := '-';
        Step('08 Filter 1..2', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;G:2;G:1;F=:1;G:1;C:1;');
        T.New();
        Answer := '-';
        Step('09 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('10 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        T.New();
        Answer := '-';
        Step('11 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        Answer := Format(T.Last());
        Step('12 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_AllTriggers_Edit_MovesAndFilters()
    var
        T: TestPage "TP HRM Sheet AllTriggers";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('01 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('04 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Last());
        Step('07 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Previous());
        Step('08 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;G:2;N1=1:3;G:3;N1=0:3;G:2;F=:2;G:2;C:2;');
        Answer := Format(T.First());
        Step('10 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('12 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('14 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('15 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Last());
        Step('17 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_AllTriggers_View_MovesAndFilters()
    var
        T: TestPage "TP HRM Sheet AllTriggers";
    begin
        Initialize(false);
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('01 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('04 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Last());
        Step('07 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Previous());
        Step('08 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;G:2;N1=1:3;G:3;N1=0:3;G:2;F=:2;G:2;C:2;');
        Answer := Format(T.First());
        Step('10 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('12 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('14 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('15 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Last());
        Step('17 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_AllTriggers_Edit_ChangedRow()
    var
        T: TestPage "TP HRM Sheet AllTriggers";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|A1,A2,A3,');
        T.Name.SetValue('X');
        Answer := '-';
        Step('02 Set X', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X||A1,A2,A3,');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('03 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X|M:2;F-:2;G:2;N1=1:3;G:3;N1=0:3;G:2;F=:2;G:2;C:2;|A1,X,A3,');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|A1,X,A3,');
        T.Name.SetValue('Y');
        Answer := '-';
        Step('05 Set Y', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|3|Y||A1,X,A3,');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('06 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|A1|M:3;F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;|A1,X,Y,');
        T.Name.SetValue('Z');
        Answer := '-';
        Step('07 Set Z', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|Z||A1,X,Y,');
        Answer := Format(T.First());
        Step('08 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|1|Z||A1,X,Y,');
        Answer := Format(T.Next());
        Step('09 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|X|M:1;G:2;F=:2;G:2;C:2;|Z,X,Y,');
        T.Name.SetValue('V');
        Answer := '-';
        Step('10 Set V', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|V||Z,X,Y,');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|Y|M:2;G:3;F=:3;G:3;C:3;|Z,V,Y,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_AllTriggers_Edit_NoRow()
    var
        T: TestPage "TP HRM Sheet AllTriggers";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        T.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|9||F-:1;C:9;C:9;');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Last());
        Step('03 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||C:9;C:9;');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('06 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_AllTriggers_View_NoRow()
    var
        T: TestPage "TP HRM Sheet AllTriggers";
    begin
        Initialize(false);
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        T.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|9||F-:1;C:9;C:9;');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Last());
        Step('03 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||C:9;C:9;');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('06 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_AllTriggers_Edit_BlankAndNewLine()
    var
        T: TestPage "TP HRM Sheet AllTriggers";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Last());
        Step('01 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.First());
        Step('03 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.New();
        Answer := '-';
        Step('04 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('06 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        T.New();
        Answer := '-';
        Step('07 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        T.Filter.SetFilter("Line No.", '1..2');
        Answer := '-';
        Step('08 Filter 1..2', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=0:2;G:1;F=:1;G:1;C:1;');
        T.New();
        Answer := '-';
        Step('09 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('10 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        T.New();
        Answer := '-';
        Step('11 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        Answer := Format(T.Last());
        Step('12 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure TempWorksheet_AllTriggers_Edit_MovesAndFilters()
    var
        T: TestPage "TP HRM TSheet AllTriggers";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=>:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('01 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('04 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Last());
        Step('07 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Previous());
        Step('08 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;G:2;N1=1:3;G:3;N1=0:3;G:2;F=:2;G:2;C:2;');
        Answer := Format(T.First());
        Step('10 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('12 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('14 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('15 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Last());
        Step('17 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure TempWorksheet_AllTriggers_View_MovesAndFilters()
    var
        T: TestPage "TP HRM TSheet AllTriggers";
    begin
        Initialize(false);
        T.OpenView();
        Step('open', Log.Take(), 'F=>:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('01 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('04 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Last());
        Step('07 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Previous());
        Step('08 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;G:2;N1=1:3;G:3;N1=0:3;G:2;F=:2;G:2;C:2;');
        Answer := Format(T.First());
        Step('10 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('12 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('14 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('15 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Last());
        Step('17 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure TempWorksheet_AllTriggers_Edit_ChangedRow()
    var
        T: TestPage "TP HRM TSheet AllTriggers";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=>:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|A1,A2,A3,');
        T.Name.SetValue('X');
        Answer := '-';
        Step('02 Set X', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X||A1,A2,A3,');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('03 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X|M:2;F-:2;G:2;N1=1:3;G:3;N1=0:3;G:2;F=:2;G:2;C:2;|A1,A2,A3,');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|A1,A2,A3,');
        T.Name.SetValue('Y');
        Answer := '-';
        Step('05 Set Y', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|3|Y||A1,A2,A3,');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('06 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|A1|M:3;F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;|A1,A2,A3,');
        T.Name.SetValue('Z');
        Answer := '-';
        Step('07 Set Z', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|Z||A1,A2,A3,');
        Answer := Format(T.First());
        Step('08 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|1|Z||A1,A2,A3,');
        Answer := Format(T.Next());
        Step('09 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|X|M:1;G:2;F=:2;G:2;C:2;|A1,A2,A3,');
        T.Name.SetValue('V');
        Answer := '-';
        Step('10 Set V', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|V||A1,A2,A3,');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|Y|M:2;G:3;F=:3;G:3;C:3;|A1,A2,A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure TempWorksheet_AllTriggers_Edit_NoRow()
    var
        T: TestPage "TP HRM TSheet AllTriggers";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=>:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        T.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|9||F-:1;C:9;C:9;');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Last());
        Step('03 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||C:9;C:9;');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('06 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure TempWorksheet_AllTriggers_View_NoRow()
    var
        T: TestPage "TP HRM TSheet AllTriggers";
    begin
        Initialize(false);
        T.OpenView();
        Step('open', Log.Take(), 'F=>:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        T.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|9||F-:1;C:9;C:9;');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Last());
        Step('03 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||C:9;C:9;');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('06 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure TempWorksheet_AllTriggers_Edit_BlankAndNewLine()
    var
        T: TestPage "TP HRM TSheet AllTriggers";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=>:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Last());
        Step('01 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.First());
        Step('03 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.New();
        Answer := '-';
        Step('04 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('06 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        T.New();
        Answer := '-';
        Step('07 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        T.Filter.SetFilter("Line No.", '1..2');
        Answer := '-';
        Step('08 Filter 1..2', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=0:2;G:1;F=:1;G:1;C:1;');
        T.New();
        Answer := '-';
        Step('09 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('10 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;F=:1;G:1;C:1;');
        T.New();
        Answer := '-';
        Step('11 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        Answer := Format(T.Last());
        Step('12 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_GetCurr_Edit_MovesAndFilters()
    var
        T: TestPage "TP HRM Sheet GetCurr";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('01 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('04 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;G:3;C:3;');
        Answer := Format(T.Last());
        Step('07 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;C:0;G:3;G:3;C:3;');
        Answer := Format(T.Previous());
        Step('08 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|2|A2|G:2;G:3;G:2;G:2;C:2;');
        Answer := Format(T.First());
        Step('10 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('12 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('14 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('15 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Last());
        Step('17 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_GetCurr_View_MovesAndFilters()
    var
        T: TestPage "TP HRM Sheet GetCurr";
    begin
        Initialize(false);
        T.OpenView();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('01 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('04 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;G:3;C:3;');
        Answer := Format(T.Last());
        Step('07 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;C:0;G:3;G:3;C:3;');
        Answer := Format(T.Previous());
        Step('08 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|2|A2|G:2;G:3;G:2;G:2;C:2;');
        Answer := Format(T.First());
        Step('10 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('12 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('14 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('15 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Last());
        Step('17 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_GetCurr_Edit_ChangedRow()
    var
        T: TestPage "TP HRM Sheet GetCurr";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|A2|G:2;G:2;C:2;|A1,A2,A3,');
        T.Name.SetValue('X');
        Answer := '-';
        Step('02 Set X', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X||A1,A2,A3,');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('03 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X|G:2;G:3;G:2;G:2;C:2;|A1,X,A3,');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|A3|G:3;G:3;C:3;|A1,X,A3,');
        T.Name.SetValue('Y');
        Answer := '-';
        Step('05 Set Y', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|3|Y||A1,X,A3,');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('06 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;|A1,X,Y,');
        T.Name.SetValue('Z');
        Answer := '-';
        Step('07 Set Z', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|Z||A1,X,Y,');
        Answer := Format(T.First());
        Step('08 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|1|Z||A1,X,Y,');
        Answer := Format(T.Next());
        Step('09 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|X|G:2;G:2;C:2;|Z,X,Y,');
        T.Name.SetValue('V');
        Answer := '-';
        Step('10 Set V', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|V||Z,X,Y,');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|Y|G:3;G:3;C:3;|Z,V,Y,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_GetCurr_Edit_NoRow()
    var
        T: TestPage "TP HRM Sheet GetCurr";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        T.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|9||C:9;C:9;');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Last());
        Step('03 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||C:9;C:9;');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('06 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_GetCurr_View_NoRow()
    var
        T: TestPage "TP HRM Sheet GetCurr";
    begin
        Initialize(false);
        T.OpenView();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        T.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|9||C:9;C:9;');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Last());
        Step('03 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||C:9;C:9;');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('06 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_GetCurr_Edit_BlankAndNewLine()
    var
        T: TestPage "TP HRM Sheet GetCurr";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Last());
        Step('01 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;G:3;C:3;');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.First());
        Step('03 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        T.New();
        Answer := '-';
        Step('04 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('06 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        T.New();
        Answer := '-';
        Step('07 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        T.Filter.SetFilter("Line No.", '1..2');
        Answer := '-';
        Step('08 Filter 1..2', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:1;G:1;C:1;');
        T.New();
        Answer := '-';
        Step('09 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('10 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        T.New();
        Answer := '-';
        Step('11 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        Answer := Format(T.Last());
        Step('12 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure TempWorksheet_GetCurr_Edit_MovesAndFilters()
    var
        T: TestPage "TP HRM TSheet GetCurr";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('01 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('04 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;G:3;C:3;');
        Answer := Format(T.Last());
        Step('07 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;C:0;G:3;G:3;C:3;');
        Answer := Format(T.Previous());
        Step('08 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|2|A2|G:2;G:3;G:2;G:2;C:2;');
        Answer := Format(T.First());
        Step('10 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('12 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('14 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('15 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Last());
        Step('17 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure TempWorksheet_GetCurr_View_MovesAndFilters()
    var
        T: TestPage "TP HRM TSheet GetCurr";
    begin
        Initialize(false);
        T.OpenView();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('01 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('04 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;G:3;C:3;');
        Answer := Format(T.Last());
        Step('07 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;C:0;G:3;G:3;C:3;');
        Answer := Format(T.Previous());
        Step('08 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('09 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|2|A2|G:2;G:3;G:2;G:2;C:2;');
        Answer := Format(T.First());
        Step('10 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('12 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('13 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('14 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('15 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;G:2;C:2;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('16 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Last());
        Step('17 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure TempWorksheet_GetCurr_Edit_ChangedRow()
    var
        T: TestPage "TP HRM TSheet GetCurr";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|A2|G:2;G:2;C:2;|A1,A2,A3,');
        T.Name.SetValue('X');
        Answer := '-';
        Step('02 Set X', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X||A1,A2,A3,');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('03 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|X|G:2;G:3;G:2;G:2;C:2;|A1,A2,A3,');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|A3|G:3;G:3;C:3;|A1,A2,A3,');
        T.Name.SetValue('Y');
        Answer := '-';
        Step('05 Set Y', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|3|Y||A1,A2,A3,');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('06 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;|A1,A2,A3,');
        T.Name.SetValue('Z');
        Answer := '-';
        Step('07 Set Z', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|1|Z||A1,A2,A3,');
        Answer := Format(T.First());
        Step('08 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|1|Z||A1,A2,A3,');
        Answer := Format(T.Next());
        Step('09 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|2|X|G:2;G:2;C:2;|A1,A2,A3,');
        T.Name.SetValue('V');
        Answer := '-';
        Step('10 Set V', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), '-|2|V||A1,A2,A3,');
        Answer := Format(T.Next());
        Step('11 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Rows.Stored(), 'Yes|3|Y|G:3;G:3;C:3;|A1,A2,A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure TempWorksheet_GetCurr_Edit_NoRow()
    var
        T: TestPage "TP HRM TSheet GetCurr";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        T.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|9||C:9;C:9;');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Last());
        Step('03 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||C:9;C:9;');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('06 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure TempWorksheet_GetCurr_View_NoRow()
    var
        T: TestPage "TP HRM TSheet GetCurr";
    begin
        Initialize(false);
        T.OpenView();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        T.Filter.SetFilter("Line No.", '9');
        Answer := '-';
        Step('01 Filter 9', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|9||C:9;C:9;');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        Answer := Format(T.Last());
        Step('03 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||C:9;C:9;');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'No|9||');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('05 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('06 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure TempWorksheet_GetCurr_Edit_BlankAndNewLine()
    var
        T: TestPage "TP HRM TSheet GetCurr";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'G:1;G:2;G:3;G:1;G:1;C:1;');
        Answer := Format(T.Last());
        Step('01 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;G:3;C:3;');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.First());
        Step('03 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        T.New();
        Answer := '-';
        Step('04 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('06 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        T.New();
        Answer := '-';
        Step('07 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        T.Filter.SetFilter("Line No.", '1..2');
        Answer := '-';
        Step('08 Filter 1..2', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:1;G:1;C:1;');
        T.New();
        Answer := '-';
        Step('09 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('10 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|1|A1|G:1;G:2;G:3;G:1;G:1;C:1;');
        T.New();
        Answer := '-';
        Step('11 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        Answer := Format(T.Last());
        Step('12 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|C:0;G:3;G:3;C:3;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Find_Edit_NewPreviousNext()
    var
        T: TestPage "TP HRM Sheet Find";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        T.New();
        Answer := '-';
        Step('01 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||');
        Answer := Format(T.Previous());
        Step('02 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|0||');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Find_Edit_NewBelowSecondRow()
    var
        T: TestPage "TP HRM Sheet Find";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        Answer := Format(T.Next());
        Step('01 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        T.New();
        Answer := '-';
        Step('02 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||');
        Answer := Format(T.First());
        Step('03 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Find_Edit_NewFirstNextPrevious()
    var
        T: TestPage "TP HRM Sheet Find";
    begin
        Initialize(false);
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        T.New();
        Answer := '-';
        Step('01 New', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), '-|0||');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|0||');
        Answer := Format(T.Previous());
        Step('04 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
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
