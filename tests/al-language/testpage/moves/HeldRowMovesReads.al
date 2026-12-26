// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-next-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
//
// Which triggers a later move of a TestPage runs where the page reads again or leaves a read out (al-runner 11770).
// Each step asserts the answer, the row shown and the log since the step before.
// - HostMoveTo*: the part's host moves to another row, onto none and back; the part has 19, 20 or 40 lines.
// - OneRow*: the part shows one row, from one line or from a filter of one value.
// - EqualBranch, RangeBranch, MarkBranch, InsertBranch: OnFindRecord bodies of different shapes.
// - Filtered: a filter of one value and a filter of a range.

codeunit 68583 "TP HRM Read Moves"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TP HRM Read Log";
        Answer: Text;

    [Test]
    procedure PartOfCard_Find_Edit_HostMoveTo19Rows_a()
    var
        T: TestPage "TP HRM R CPF";
    begin
        Seed(true, 19);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|F=><:19;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|');
        Answer := Format(T.Lines.Previous());
        Step('06 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|18|A18|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindNext_Edit_HostMoveTo19Rows_b()
    var
        T: TestPage "TP HRM R CPFN";
    begin
        Seed(true, 19);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=1:4;N1=1:5;N1=1:6;N1=1:7;N1=1:8;N1=1:9;N1=1:10;N1=1:11;N1=1:12;N1=1:13;N1=1:14;N1=1:15;N1=1:16;N1=1:17;N1=1:18;N1=1:19;N1=0:19;N-1=0:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|F=><:19;N1=0:19;N-1=-1:18;N-1=-1:17;N-1=-1:16;N-1=-1:15;N-1=-1:14;N-1=-1:13;N-1=-1:12;N-1=-1:11;N-1=-1:10;N-1=-1:9;N-1=-1:8;N-1=-1:7;N-1=-1:6;N-1=-1:5;N-1=-1:4;N-1=-1:3;N-1=-1:2;N-1=-1:1;N-1=0:1;');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|18|A18|');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|');
        Answer := Format(T.Lines.Next());
        Step('06 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||');
        Answer := Format(T.Lines.Next());
        Step('07 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Lines.First());
        Step('08 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_HostMoveTo19Rows_c()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 19);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:4;G:5;G:6;G:7;G:8;G:9;G:10;G:11;G:12;G:13;G:14;G:15;G:16;G:17;G:18;G:19;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;C:0;C:0;C:0;');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|F=><:19;G:19;G:18;G:17;G:16;G:15;G:14;G:13;G:12;G:11;G:10;G:9;G:8;G:7;G:6;G:5;G:4;G:3;G:2;G:1;G:19;F=:19;G:19;C:19;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Lines.Previous());
        Step('05 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|G:19;F=:19;G:19;C:19;');
        Answer := Format(T.Lines.Previous());
        Step('06 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|18|A18|G:18;F=:18;G:18;C:18;');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_AllTriggers_Edit_HostMoveTo19Rows_d()
    var
        T: TestPage "TP HRM R CPAll";
    begin
        Seed(true, 19);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=1:4;G:4;N1=1:5;G:5;N1=1:6;G:6;N1=1:7;G:7;N1=1:8;G:8;N1=1:9;G:9;N1=1:10;G:10;N1=1:11;G:11;N1=1:12;G:12;N1=1:13;G:13;N1=1:14;G:14;N1=1:15;G:15;N1=1:16;G:16;N1=1:17;G:17;N1=1:18;G:18;N1=1:19;G:19;N1=0:19;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;C:0;C:0;C:0;');
        Answer := Format(T.Previous());
        Step('02 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|F=><:19;G:19;N1=0:19;N-1=-1:18;G:18;N-1=-1:17;G:17;N-1=-1:16;G:16;N-1=-1:15;G:15;N-1=-1:14;G:14;N-1=-1:13;G:13;N-1=-1:12;G:12;N-1=-1:11;G:11;N-1=-1:10;G:10;N-1=-1:9;G:9;N-1=-1:8;G:8;N-1=-1:7;G:7;N-1=-1:6;G:6;N-1=-1:5;G:5;N-1=-1:4;G:4;N-1=-1:3;G:3;N-1=-1:2;G:2;N-1=-1:1;G:1;N-1=0:1;G:19;F=:19;G:19;C:19;');
        Answer := Format(T.Lines.Previous());
        Step('03 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|18|A18|G:18;F=:18;G:18;C:18;');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|17|A17|G:17;F=:17;G:17;C:17;');
        Answer := Format(T.Lines.Next());
        Step('05 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|18|A18|G:18;F=:18;G:18;C:18;');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|C:0;G:19;F=:19;G:19;C:19;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_Find_Edit_HostMoveTo19Rows_e()
    var
        T: TestPage "TP HRM R CPF";
    begin
        Seed(true, 19);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|C2|');
        Answer := Format(T.Previous());
        Step('04 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;');
        Answer := Format(T.Previous());
        Step('05 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|F=><:19;');
        Answer := Format(T.Lines.First());
        Step('06 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindNext_Edit_HostMoveTo19Rows_f()
    var
        T: TestPage "TP HRM R CPFN";
    begin
        Seed(true, 19);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=1:4;N1=1:5;N1=1:6;N1=1:7;N1=1:8;N1=1:9;N1=1:10;N1=1:11;N1=1:12;N1=1:13;N1=1:14;N1=1:15;N1=1:16;N1=1:17;N1=1:18;N1=1:19;N1=0:19;N-1=0:1;');
        Answer := Format(T.Lines.Last());
        Step('01 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:0;');
        Answer := Format(T.First());
        Step('03 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|F=><:19;N1=0:19;N-1=-1:18;N-1=-1:17;N-1=-1:16;N-1=-1:15;N-1=-1:14;N-1=-1:13;N-1=-1:12;N-1=-1:11;N-1=-1:10;N-1=-1:9;N-1=-1:8;N-1=-1:7;N-1=-1:6;N-1=-1:5;N-1=-1:4;N-1=-1:3;N-1=-1:2;N-1=-1:1;N-1=0:1;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('04 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;N1=1:3;N1=0:3;');
        Answer := Format(T.Lines.Next());
        Step('05 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('06 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;N1=1:2;N1=1:3;N1=1:4;N1=1:5;N1=1:6;N1=1:7;N1=1:8;N1=1:9;N1=1:10;N1=1:11;N1=1:12;N1=1:13;N1=1:14;N1=1:15;N1=1:16;N1=1:17;N1=1:18;N1=1:19;N1=0:19;');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindNext_Edit_HostMoveTo20Rows_a()
    var
        T: TestPage "TP HRM R CPFN";
    begin
        Seed(true, 20);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=1:4;N1=1:5;N1=1:6;N1=1:7;N1=1:8;N1=1:9;N1=1:10;N1=1:11;N1=1:12;N1=1:13;N1=1:14;N1=1:15;N1=1:16;N1=1:17;N1=1:18;N1=1:19;N1=1:20;N-1=0:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|F=><:20;N1=0:20;N-1=-1:19;N-1=-1:18;N-1=-1:17;N-1=-1:16;N-1=-1:15;N-1=-1:14;N-1=-1:13;N-1=-1:12;N-1=-1:11;N-1=-1:10;N-1=-1:9;N-1=-1:8;N-1=-1:7;N-1=-1:6;N-1=-1:5;N-1=-1:4;N-1=-1:3;N-1=-1:2;N-1=-1:1;N-1=0:1;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|');
        Answer := Format(T.Lines.Previous());
        Step('06 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_HostMoveTo20Rows_b()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 20);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:4;G:5;G:6;G:7;G:8;G:9;G:10;G:11;G:12;G:13;G:14;G:15;G:16;G:17;G:18;G:19;G:20;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;C:0;C:0;C:0;');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|F=><:20;G:20;G:19;G:18;G:17;G:16;G:15;G:14;G:13;G:12;G:11;G:10;G:9;G:8;G:7;G:6;G:5;G:4;G:3;G:2;G:1;G:20;F=:20;G:20;C:20;');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|C:0;G:20;F=:20;G:20;C:20;');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|G:19;F=:19;G:19;C:19;');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|C:0;C:0;G:20;F=:20;G:20;C:20;');
        Answer := Format(T.Lines.Next());
        Step('06 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.Next());
        Step('07 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Lines.First());
        Step('08 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_AllTriggers_Edit_HostMoveTo20Rows_c()
    var
        T: TestPage "TP HRM R CPAll";
    begin
        Seed(true, 20);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=1:4;G:4;N1=1:5;G:5;N1=1:6;G:6;N1=1:7;G:7;N1=1:8;G:8;N1=1:9;G:9;N1=1:10;G:10;N1=1:11;G:11;N1=1:12;G:12;N1=1:13;G:13;N1=1:14;G:14;N1=1:15;G:15;N1=1:16;G:16;N1=1:17;G:17;N1=1:18;G:18;N1=1:19;G:19;N1=1:20;G:20;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;C:0;C:0;C:0;');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|F=><:20;G:20;N1=0:20;N-1=-1:19;G:19;N-1=-1:18;G:18;N-1=-1:17;G:17;N-1=-1:16;G:16;N-1=-1:15;G:15;N-1=-1:14;G:14;N-1=-1:13;G:13;N-1=-1:12;G:12;N-1=-1:11;G:11;N-1=-1:10;G:10;N-1=-1:9;G:9;N-1=-1:8;G:8;N-1=-1:7;G:7;N-1=-1:6;G:6;N-1=-1:5;G:5;N-1=-1:4;G:4;N-1=-1:3;G:3;N-1=-1:2;G:2;N-1=-1:1;G:1;N-1=0:1;G:20;F=:20;G:20;C:20;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Lines.Previous());
        Step('05 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|G:20;F=:20;G:20;C:20;');
        Answer := Format(T.Lines.Previous());
        Step('06 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|G:19;F=:19;G:19;C:19;');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_Find_Edit_HostMoveTo20Rows_d()
    var
        T: TestPage "TP HRM R CPF";
    begin
        Seed(true, 20);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;');
        Answer := Format(T.Previous());
        Step('02 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|F=><:20;');
        Answer := Format(T.Lines.Previous());
        Step('03 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|18|A18|');
        Answer := Format(T.Lines.Next());
        Step('05 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindNext_Edit_HostMoveTo20Rows_e()
    var
        T: TestPage "TP HRM R CPFN";
    begin
        Seed(true, 20);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=1:4;N1=1:5;N1=1:6;N1=1:7;N1=1:8;N1=1:9;N1=1:10;N1=1:11;N1=1:12;N1=1:13;N1=1:14;N1=1:15;N1=1:16;N1=1:17;N1=1:18;N1=1:19;N1=1:20;N-1=0:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;N1=1:2;N1=1:3;N1=1:4;N1=1:5;N1=1:6;N1=1:7;N1=1:8;N1=1:9;N1=1:10;N1=1:11;N1=1:12;N1=1:13;N1=1:14;N1=1:15;N1=1:16;N1=1:17;N1=1:18;N1=1:19;N1=1:20;N-1=0:1;N1=0:20;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|C2|');
        Answer := Format(T.Previous());
        Step('04 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;');
        Answer := Format(T.Previous());
        Step('05 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|F=><:20;N1=0:20;N-1=-1:19;N-1=-1:18;N-1=-1:17;N-1=-1:16;N-1=-1:15;N-1=-1:14;N-1=-1:13;N-1=-1:12;N-1=-1:11;N-1=-1:10;N-1=-1:9;N-1=-1:8;N-1=-1:7;N-1=-1:6;N-1=-1:5;N-1=-1:4;N-1=-1:3;N-1=-1:2;N-1=-1:1;N-1=0:1;');
        Answer := Format(T.Lines.First());
        Step('06 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_HostMoveTo20Rows_f()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 20);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:4;G:5;G:6;G:7;G:8;G:9;G:10;G:11;G:12;G:13;G:14;G:15;G:16;G:17;G:18;G:19;G:20;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('01 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|C:0;G:20;F=:20;G:20;C:20;');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:20;C:0;C:0;C:0;');
        Answer := Format(T.First());
        Step('03 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|F=><:20;G:20;G:19;G:18;G:17;G:16;G:15;G:14;G:13;G:12;G:11;G:10;G:9;G:8;G:7;G:6;G:5;G:4;G:3;G:2;G:1;G:20;F=:20;G:20;C:20;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('04 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;G:2;G:3;G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.Next());
        Step('05 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('06 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;G:2;G:3;G:4;G:5;G:6;G:7;G:8;G:9;G:10;G:11;G:12;G:13;G:14;G:15;G:16;G:17;G:18;G:19;G:20;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|C:0;G:20;F=:20;G:20;C:20;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_HostMoveTo40Rows_a()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 40);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:4;G:5;G:6;G:7;G:8;G:9;G:10;G:11;G:12;G:13;G:14;G:15;G:16;G:17;G:18;G:19;G:20;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;C:0;C:0;C:0;');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|F=><:40;G:40;G:39;G:38;G:37;G:36;G:35;G:34;G:33;G:32;G:31;G:30;G:29;G:28;G:27;G:26;G:25;G:24;G:23;G:22;G:21;G:20;G:40;G:20;G:19;G:18;G:17;G:16;G:15;G:14;G:13;G:12;G:11;G:10;G:9;G:8;G:7;G:6;G:5;G:4;G:3;G:2;G:1;G:40;F=:40;G:40;C:40;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|C:0;G:40;F=:40;G:40;C:40;');
        Answer := Format(T.Lines.Previous());
        Step('06 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|39|A39|G:39;F=:39;G:39;C:39;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_AllTriggers_Edit_HostMoveTo40Rows_b()
    var
        T: TestPage "TP HRM R CPAll";
    begin
        Seed(true, 40);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=1:4;G:4;N1=1:5;G:5;N1=1:6;G:6;N1=1:7;G:7;N1=1:8;G:8;N1=1:9;G:9;N1=1:10;G:10;N1=1:11;G:11;N1=1:12;G:12;N1=1:13;G:13;N1=1:14;G:14;N1=1:15;G:15;N1=1:16;G:16;N1=1:17;G:17;N1=1:18;G:18;N1=1:19;G:19;N1=1:20;G:20;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;C:0;C:0;C:0;');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|F=><:40;G:40;N1=0:40;N-1=-1:39;G:39;N-1=-1:38;G:38;N-1=-1:37;G:37;N-1=-1:36;G:36;N-1=-1:35;G:35;N-1=-1:34;G:34;N-1=-1:33;G:33;N-1=-1:32;G:32;N-1=-1:31;G:31;N-1=-1:30;G:30;N-1=-1:29;G:29;N-1=-1:28;G:28;N-1=-1:27;G:27;N-1=-1:26;G:26;N-1=-1:25;G:25;N-1=-1:24;G:24;N-1=-1:23;G:23;N-1=-1:22;G:22;N-1=-1:21;G:21;N-1=-1:20;G:20;G:40;G:20;N-1=-1:19;G:19;N-1=-1:18;G:18;N-1=-1:17;G:17;N-1=-1:16;G:16;N-1=-1:15;G:15;N-1=-1:14;G:14;N-1=-1:13;G:13;N-1=-1:12;G:12;N-1=-1:11;G:11;N-1=-1:10;G:10;N-1=-1:9;G:9;N-1=-1:8;G:8;N-1=-1:7;G:7;N-1=-1:6;G:6;N-1=-1:5;G:5;N-1=-1:4;G:4;N-1=-1:3;G:3;N-1=-1:2;G:2;N-1=-1:1;G:1;N-1=0:1;G:40;F=:40;G:40;C:40;');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|C:0;G:40;F=:40;G:40;C:40;');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|39|A39|G:39;F=:39;G:39;C:39;');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|C:0;C:0;G:40;F=:40;G:40;C:40;');
        Answer := Format(T.Lines.Next());
        Step('06 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.Next());
        Step('07 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Lines.First());
        Step('08 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_Find_Edit_HostMoveTo40Rows_c()
    var
        T: TestPage "TP HRM R CPF";
    begin
        Seed(true, 40);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|F=><:40;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|0||');
        Answer := Format(T.Lines.Previous());
        Step('05 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|');
        Answer := Format(T.Lines.Previous());
        Step('06 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|39|A39|');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindNext_Edit_HostMoveTo40Rows_d()
    var
        T: TestPage "TP HRM R CPFN";
    begin
        Seed(true, 40);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=1:4;N1=1:5;N1=1:6;N1=1:7;N1=1:8;N1=1:9;N1=1:10;N1=1:11;N1=1:12;N1=1:13;N1=1:14;N1=1:15;N1=1:16;N1=1:17;N1=1:18;N1=1:19;N1=1:20;N-1=0:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;');
        Answer := Format(T.Previous());
        Step('02 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|F=><:40;N1=0:40;N-1=-1:39;N-1=-1:38;N-1=-1:37;N-1=-1:36;N-1=-1:35;N-1=-1:34;N-1=-1:33;N-1=-1:32;N-1=-1:31;N-1=-1:30;N-1=-1:29;N-1=-1:28;N-1=-1:27;N-1=-1:26;N-1=-1:25;N-1=-1:24;N-1=-1:23;N-1=-1:22;N-1=-1:21;N-1=-1:20;N-1=-1:19;N-1=-1:18;N-1=-1:17;N-1=-1:16;N-1=-1:15;N-1=-1:14;N-1=-1:13;N-1=-1:12;N-1=-1:11;N-1=-1:10;N-1=-1:9;N-1=-1:8;N-1=-1:7;N-1=-1:6;N-1=-1:5;N-1=-1:4;N-1=-1:3;N-1=-1:2;N-1=-1:1;N-1=0:1;');
        Answer := Format(T.Lines.Previous());
        Step('03 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|39|A39|');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|38|A38|');
        Answer := Format(T.Lines.Next());
        Step('05 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|39|A39|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_HostMoveTo40Rows_e()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 40);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:4;G:5;G:6;G:7;G:8;G:9;G:10;G:11;G:12;G:13;G:14;G:15;G:16;G:17;G:18;G:19;G:20;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;C:0;C:0;C:0;');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;G:2;G:3;G:4;G:5;G:6;G:7;G:8;G:9;G:10;G:11;G:12;G:13;G:14;G:15;G:16;G:17;G:18;G:19;G:20;G:1;G:20;G:21;G:22;G:23;G:24;G:25;G:26;G:27;G:28;G:29;G:30;G:31;G:32;G:33;G:34;G:35;G:36;G:37;G:38;G:39;G:40;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|C2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Previous());
        Step('04 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:2;C:0;C:0;C:0;');
        Answer := Format(T.Previous());
        Step('05 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|F=><:40;G:40;G:39;G:38;G:37;G:36;G:35;G:34;G:33;G:32;G:31;G:30;G:29;G:28;G:27;G:26;G:25;G:24;G:23;G:22;G:21;G:20;G:40;G:20;G:19;G:18;G:17;G:16;G:15;G:14;G:13;G:12;G:11;G:10;G:9;G:8;G:7;G:6;G:5;G:4;G:3;G:2;G:1;G:40;F=:40;G:40;C:40;');
        Answer := Format(T.Lines.First());
        Step('06 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|C:0;G:40;F=:40;G:40;C:40;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_AllTriggers_Edit_HostMoveTo40Rows_f()
    var
        T: TestPage "TP HRM R CPAll";
    begin
        Seed(true, 40);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=1:4;G:4;N1=1:5;G:5;N1=1:6;G:6;N1=1:7;G:7;N1=1:8;G:8;N1=1:9;G:9;N1=1:10;G:10;N1=1:11;G:11;N1=1:12;G:12;N1=1:13;G:13;N1=1:14;G:14;N1=1:15;G:15;N1=1:16;G:16;N1=1:17;G:17;N1=1:18;G:18;N1=1:19;G:19;N1=1:20;G:20;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('01 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|G:20;N1=1:21;G:21;N1=1:22;G:22;N1=1:23;G:23;N1=1:24;G:24;N1=1:25;G:25;N1=1:26;G:26;N1=1:27;G:27;N1=1:28;G:28;N1=1:29;G:29;N1=1:30;G:30;N1=1:31;G:31;N1=1:32;G:32;N1=1:33;G:33;N1=1:34;G:34;N1=1:35;G:35;N1=1:36;G:36;N1=1:37;G:37;N1=1:38;G:38;N1=1:39;G:39;N1=1:40;G:40;N1=0:40;C:0;G:40;F=:40;G:40;C:40;');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:40;C:0;C:0;C:0;');
        Answer := Format(T.First());
        Step('03 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|F=><:40;G:40;N1=0:40;N-1=-1:39;G:39;N-1=-1:38;G:38;N-1=-1:37;G:37;N-1=-1:36;G:36;N-1=-1:35;G:35;N-1=-1:34;G:34;N-1=-1:33;G:33;N-1=-1:32;G:32;N-1=-1:31;G:31;N-1=-1:30;G:30;N-1=-1:29;G:29;N-1=-1:28;G:28;N-1=-1:27;G:27;N-1=-1:26;G:26;N-1=-1:25;G:25;N-1=-1:24;G:24;N-1=-1:23;G:23;N-1=-1:22;G:22;N-1=-1:21;G:21;N-1=-1:20;G:20;G:40;G:20;N-1=-1:19;G:19;N-1=-1:18;G:18;N-1=-1:17;G:17;N-1=-1:16;G:16;N-1=-1:15;G:15;N-1=-1:14;G:14;N-1=-1:13;G:13;N-1=-1:12;G:12;N-1=-1:11;G:11;N-1=-1:10;G:10;N-1=-1:9;G:9;N-1=-1:8;G:8;N-1=-1:7;G:7;N-1=-1:6;G:6;N-1=-1:5;G:5;N-1=-1:4;G:4;N-1=-1:3;G:3;N-1=-1:2;G:2;N-1=-1:1;G:1;N-1=0:1;G:40;F=:40;G:40;C:40;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('04 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;G:2;N1=1:3;G:3;N1=0:3;G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.Next());
        Step('05 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('06 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=1:4;G:4;N1=1:5;G:5;N1=1:6;G:6;N1=1:7;G:7;N1=1:8;G:8;N1=1:9;G:9;N1=1:10;G:10;N1=1:11;G:11;N1=1:12;G:12;N1=1:13;G:13;N1=1:14;G:14;N1=1:15;G:15;N1=1:16;G:16;N1=1:17;G:17;N1=1:18;G:18;N1=1:19;G:19;N1=1:20;G:20;G:1;G:20;N1=1:21;G:21;N1=1:22;G:22;N1=1:23;G:23;N1=1:24;G:24;N1=1:25;G:25;N1=1:26;G:26;N1=1:27;G:27;N1=1:28;G:28;N1=1:29;G:29;N1=1:30;G:30;N1=1:31;G:31;N1=1:32;G:32;N1=1:33;G:33;N1=1:34;G:34;N1=1:35;G:35;N1=1:36;G:36;N1=1:37;G:37;N1=1:38;G:38;N1=1:39;G:39;N1=1:40;G:40;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|G:40;N1=0:40;C:0;G:40;F=:40;G:40;C:40;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindNext_View_HostMoveTo19Rows_a()
    var
        T: TestPage "TP HRM R CPFN";
    begin
        Seed(true, 19);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=1:4;N1=1:5;N1=1:6;N1=1:7;N1=1:8;N1=1:9;N1=1:10;N1=1:11;N1=1:12;N1=1:13;N1=1:14;N1=1:15;N1=1:16;N1=1:17;N1=1:18;N1=1:19;N1=0:19;N-1=0:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|F=><:19;N1=0:19;N-1=-1:18;N-1=-1:17;N-1=-1:16;N-1=-1:15;N-1=-1:14;N-1=-1:13;N-1=-1:12;N-1=-1:11;N-1=-1:10;N-1=-1:9;N-1=-1:8;N-1=-1:7;N-1=-1:6;N-1=-1:5;N-1=-1:4;N-1=-1:3;N-1=-1:2;N-1=-1:1;N-1=0:1;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|');
        Answer := Format(T.Lines.Previous());
        Step('06 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|18|A18|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_HostMoveTo19Rows_b()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 19);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:4;G:5;G:6;G:7;G:8;G:9;G:10;G:11;G:12;G:13;G:14;G:15;G:16;G:17;G:18;G:19;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;C:0;');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|F=><:19;G:19;G:18;G:17;G:16;G:15;G:14;G:13;G:12;G:11;G:10;G:9;G:8;G:7;G:6;G:5;G:4;G:3;G:2;G:1;G:19;F=:19;G:19;C:19;');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|18|A18|G:18;F=:18;G:18;C:18;');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|G:19;F=:19;G:19;C:19;');
        Answer := Format(T.Lines.Next());
        Step('06 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|19|A19|');
        Answer := Format(T.Lines.Next());
        Step('07 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|19|A19|');
        Answer := Format(T.Lines.First());
        Step('08 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_AllTriggers_View_HostMoveTo19Rows_c()
    var
        T: TestPage "TP HRM R CPAll";
    begin
        Seed(true, 19);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=1:4;G:4;N1=1:5;G:5;N1=1:6;G:6;N1=1:7;G:7;N1=1:8;G:8;N1=1:9;G:9;N1=1:10;G:10;N1=1:11;G:11;N1=1:12;G:12;N1=1:13;G:13;N1=1:14;G:14;N1=1:15;G:15;N1=1:16;G:16;N1=1:17;G:17;N1=1:18;G:18;N1=1:19;G:19;N1=0:19;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;C:0;');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|F=><:19;G:19;N1=0:19;N-1=-1:18;G:18;N-1=-1:17;G:17;N-1=-1:16;G:16;N-1=-1:15;G:15;N-1=-1:14;G:14;N-1=-1:13;G:13;N-1=-1:12;G:12;N-1=-1:11;G:11;N-1=-1:10;G:10;N-1=-1:9;G:9;N-1=-1:8;G:8;N-1=-1:7;G:7;N-1=-1:6;G:6;N-1=-1:5;G:5;N-1=-1:4;G:4;N-1=-1:3;G:3;N-1=-1:2;G:2;N-1=-1:1;G:1;N-1=0:1;G:19;F=:19;G:19;C:19;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|19|A19|');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|19|A19|');
        Answer := Format(T.Lines.Previous());
        Step('05 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|18|A18|G:18;F=:18;G:18;C:18;');
        Answer := Format(T.Lines.Previous());
        Step('06 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|17|A17|G:17;F=:17;G:17;C:17;');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_Find_View_HostMoveTo19Rows_d()
    var
        T: TestPage "TP HRM R CPF";
    begin
        Seed(true, 19);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;');
        Answer := Format(T.Previous());
        Step('02 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|F=><:19;');
        Answer := Format(T.Lines.Previous());
        Step('03 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|18|A18|');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|17|A17|');
        Answer := Format(T.Lines.Next());
        Step('05 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|18|A18|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindNext_View_HostMoveTo19Rows_e()
    var
        T: TestPage "TP HRM R CPFN";
    begin
        Seed(true, 19);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=1:4;N1=1:5;N1=1:6;N1=1:7;N1=1:8;N1=1:9;N1=1:10;N1=1:11;N1=1:12;N1=1:13;N1=1:14;N1=1:15;N1=1:16;N1=1:17;N1=1:18;N1=1:19;N1=0:19;N-1=0:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;N1=1:2;N1=1:3;N1=1:4;N1=1:5;N1=1:6;N1=1:7;N1=1:8;N1=1:9;N1=1:10;N1=1:11;N1=1:12;N1=1:13;N1=1:14;N1=1:15;N1=1:16;N1=1:17;N1=1:18;N1=1:19;N1=0:19;N-1=0:1;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|C2|');
        Answer := Format(T.Previous());
        Step('04 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;');
        Answer := Format(T.Previous());
        Step('05 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|F=><:19;N1=0:19;N-1=-1:18;N-1=-1:17;N-1=-1:16;N-1=-1:15;N-1=-1:14;N-1=-1:13;N-1=-1:12;N-1=-1:11;N-1=-1:10;N-1=-1:9;N-1=-1:8;N-1=-1:7;N-1=-1:6;N-1=-1:5;N-1=-1:4;N-1=-1:3;N-1=-1:2;N-1=-1:1;N-1=0:1;');
        Answer := Format(T.Lines.First());
        Step('06 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_HostMoveTo19Rows_f()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 19);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:4;G:5;G:6;G:7;G:8;G:9;G:10;G:11;G:12;G:13;G:14;G:15;G:16;G:17;G:18;G:19;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('01 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|G:19;F=:19;G:19;C:19;');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:19;C:0;');
        Answer := Format(T.First());
        Step('03 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|F=><:19;G:19;G:18;G:17;G:16;G:15;G:14;G:13;G:12;G:11;G:10;G:9;G:8;G:7;G:6;G:5;G:4;G:3;G:2;G:1;G:19;F=:19;G:19;C:19;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('04 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;G:2;G:3;G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.Next());
        Step('05 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('06 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;G:2;G:3;G:4;G:5;G:6;G:7;G:8;G:9;G:10;G:11;G:12;G:13;G:14;G:15;G:16;G:17;G:18;G:19;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|G:19;F=:19;G:19;C:19;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_HostMoveTo20Rows_a()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 20);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:4;G:5;G:6;G:7;G:8;G:9;G:10;G:11;G:12;G:13;G:14;G:15;G:16;G:17;G:18;G:19;G:20;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;C:0;');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|F=><:20;G:20;G:19;G:18;G:17;G:16;G:15;G:14;G:13;G:12;G:11;G:10;G:9;G:8;G:7;G:6;G:5;G:4;G:3;G:2;G:1;G:20;F=:20;G:20;C:20;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|G:20;F=:20;G:20;C:20;');
        Answer := Format(T.Lines.Previous());
        Step('06 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|G:19;F=:19;G:19;C:19;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_AllTriggers_View_HostMoveTo20Rows_b()
    var
        T: TestPage "TP HRM R CPAll";
    begin
        Seed(true, 20);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=1:4;G:4;N1=1:5;G:5;N1=1:6;G:6;N1=1:7;G:7;N1=1:8;G:8;N1=1:9;G:9;N1=1:10;G:10;N1=1:11;G:11;N1=1:12;G:12;N1=1:13;G:13;N1=1:14;G:14;N1=1:15;G:15;N1=1:16;G:16;N1=1:17;G:17;N1=1:18;G:18;N1=1:19;G:19;N1=1:20;G:20;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;C:0;');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|F=><:20;G:20;N1=0:20;N-1=-1:19;G:19;N-1=-1:18;G:18;N-1=-1:17;G:17;N-1=-1:16;G:16;N-1=-1:15;G:15;N-1=-1:14;G:14;N-1=-1:13;G:13;N-1=-1:12;G:12;N-1=-1:11;G:11;N-1=-1:10;G:10;N-1=-1:9;G:9;N-1=-1:8;G:8;N-1=-1:7;G:7;N-1=-1:6;G:6;N-1=-1:5;G:5;N-1=-1:4;G:4;N-1=-1:3;G:3;N-1=-1:2;G:2;N-1=-1:1;G:1;N-1=0:1;G:20;F=:20;G:20;C:20;');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|G:19;F=:19;G:19;C:19;');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|G:20;F=:20;G:20;C:20;');
        Answer := Format(T.Lines.Next());
        Step('06 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|20|A20|');
        Answer := Format(T.Lines.Next());
        Step('07 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|20|A20|');
        Answer := Format(T.Lines.First());
        Step('08 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_Find_View_HostMoveTo20Rows_c()
    var
        T: TestPage "TP HRM R CPF";
    begin
        Seed(true, 20);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|F=><:20;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|20|A20|');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|20|A20|');
        Answer := Format(T.Lines.Previous());
        Step('05 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|');
        Answer := Format(T.Lines.Previous());
        Step('06 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|18|A18|');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindNext_View_HostMoveTo20Rows_d()
    var
        T: TestPage "TP HRM R CPFN";
    begin
        Seed(true, 20);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=1:4;N1=1:5;N1=1:6;N1=1:7;N1=1:8;N1=1:9;N1=1:10;N1=1:11;N1=1:12;N1=1:13;N1=1:14;N1=1:15;N1=1:16;N1=1:17;N1=1:18;N1=1:19;N1=1:20;N-1=0:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;');
        Answer := Format(T.Previous());
        Step('02 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|F=><:20;N1=0:20;N-1=-1:19;N-1=-1:18;N-1=-1:17;N-1=-1:16;N-1=-1:15;N-1=-1:14;N-1=-1:13;N-1=-1:12;N-1=-1:11;N-1=-1:10;N-1=-1:9;N-1=-1:8;N-1=-1:7;N-1=-1:6;N-1=-1:5;N-1=-1:4;N-1=-1:3;N-1=-1:2;N-1=-1:1;N-1=0:1;');
        Answer := Format(T.Lines.Previous());
        Step('03 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|18|A18|');
        Answer := Format(T.Lines.Next());
        Step('05 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|19|A19|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_HostMoveTo20Rows_e()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 20);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:4;G:5;G:6;G:7;G:8;G:9;G:10;G:11;G:12;G:13;G:14;G:15;G:16;G:17;G:18;G:19;G:20;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;C:0;');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;G:2;G:3;G:4;G:5;G:6;G:7;G:8;G:9;G:10;G:11;G:12;G:13;G:14;G:15;G:16;G:17;G:18;G:19;G:20;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|C2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Previous());
        Step('04 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:2;C:0;');
        Answer := Format(T.Previous());
        Step('05 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|F=><:20;G:20;G:19;G:18;G:17;G:16;G:15;G:14;G:13;G:12;G:11;G:10;G:9;G:8;G:7;G:6;G:5;G:4;G:3;G:2;G:1;G:20;F=:20;G:20;C:20;');
        Answer := Format(T.Lines.First());
        Step('06 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|G:20;F=:20;G:20;C:20;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_AllTriggers_View_HostMoveTo20Rows_f()
    var
        T: TestPage "TP HRM R CPAll";
    begin
        Seed(true, 20);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=1:4;G:4;N1=1:5;G:5;N1=1:6;G:6;N1=1:7;G:7;N1=1:8;G:8;N1=1:9;G:9;N1=1:10;G:10;N1=1:11;G:11;N1=1:12;G:12;N1=1:13;G:13;N1=1:14;G:14;N1=1:15;G:15;N1=1:16;G:16;N1=1:17;G:17;N1=1:18;G:18;N1=1:19;G:19;N1=1:20;G:20;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('01 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|G:20;N1=0:20;G:20;F=:20;G:20;C:20;');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:20;C:0;');
        Answer := Format(T.First());
        Step('03 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|F=><:20;G:20;N1=0:20;N-1=-1:19;G:19;N-1=-1:18;G:18;N-1=-1:17;G:17;N-1=-1:16;G:16;N-1=-1:15;G:15;N-1=-1:14;G:14;N-1=-1:13;G:13;N-1=-1:12;G:12;N-1=-1:11;G:11;N-1=-1:10;G:10;N-1=-1:9;G:9;N-1=-1:8;G:8;N-1=-1:7;G:7;N-1=-1:6;G:6;N-1=-1:5;G:5;N-1=-1:4;G:4;N-1=-1:3;G:3;N-1=-1:2;G:2;N-1=-1:1;G:1;N-1=0:1;G:20;F=:20;G:20;C:20;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('04 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;G:2;N1=1:3;G:3;N1=0:3;G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.Next());
        Step('05 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('06 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=1:4;G:4;N1=1:5;G:5;N1=1:6;G:6;N1=1:7;G:7;N1=1:8;G:8;N1=1:9;G:9;N1=1:10;G:10;N1=1:11;G:11;N1=1:12;G:12;N1=1:13;G:13;N1=1:14;G:14;N1=1:15;G:15;N1=1:16;G:16;N1=1:17;G:17;N1=1:18;G:18;N1=1:19;G:19;N1=1:20;G:20;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|20|A20|G:20;N1=0:20;G:20;F=:20;G:20;C:20;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_AllTriggers_View_HostMoveTo40Rows_a()
    var
        T: TestPage "TP HRM R CPAll";
    begin
        Seed(true, 40);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=1:4;G:4;N1=1:5;G:5;N1=1:6;G:6;N1=1:7;G:7;N1=1:8;G:8;N1=1:9;G:9;N1=1:10;G:10;N1=1:11;G:11;N1=1:12;G:12;N1=1:13;G:13;N1=1:14;G:14;N1=1:15;G:15;N1=1:16;G:16;N1=1:17;G:17;N1=1:18;G:18;N1=1:19;G:19;N1=1:20;G:20;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;C:0;');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|F=><:40;G:40;N1=0:40;N-1=-1:39;G:39;N-1=-1:38;G:38;N-1=-1:37;G:37;N-1=-1:36;G:36;N-1=-1:35;G:35;N-1=-1:34;G:34;N-1=-1:33;G:33;N-1=-1:32;G:32;N-1=-1:31;G:31;N-1=-1:30;G:30;N-1=-1:29;G:29;N-1=-1:28;G:28;N-1=-1:27;G:27;N-1=-1:26;G:26;N-1=-1:25;G:25;N-1=-1:24;G:24;N-1=-1:23;G:23;N-1=-1:22;G:22;N-1=-1:21;G:21;N-1=-1:20;G:20;G:40;F=:40;G:40;C:40;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:20;N-1=-1:19;G:19;N-1=-1:18;G:18;N-1=-1:17;G:17;N-1=-1:16;G:16;N-1=-1:15;G:15;N-1=-1:14;G:14;N-1=-1:13;G:13;N-1=-1:12;G:12;N-1=-1:11;G:11;N-1=-1:10;G:10;N-1=-1:9;G:9;N-1=-1:8;G:8;N-1=-1:7;G:7;N-1=-1:6;G:6;N-1=-1:5;G:5;N-1=-1:4;G:4;N-1=-1:3;G:3;N-1=-1:2;G:2;N-1=-1:1;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|G:40;F=:40;G:40;C:40;');
        Answer := Format(T.Lines.Previous());
        Step('06 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|39|A39|G:39;F=:39;G:39;C:39;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_Find_View_HostMoveTo40Rows_b()
    var
        T: TestPage "TP HRM R CPF";
    begin
        Seed(true, 40);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|F=><:40;');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|39|A39|');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|');
        Answer := Format(T.Lines.Next());
        Step('06 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|40|A40|');
        Answer := Format(T.Lines.Next());
        Step('07 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|40|A40|');
        Answer := Format(T.Lines.First());
        Step('08 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindNext_View_HostMoveTo40Rows_c()
    var
        T: TestPage "TP HRM R CPFN";
    begin
        Seed(true, 40);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;N1=1:2;N1=1:3;N1=1:4;N1=1:5;N1=1:6;N1=1:7;N1=1:8;N1=1:9;N1=1:10;N1=1:11;N1=1:12;N1=1:13;N1=1:14;N1=1:15;N1=1:16;N1=1:17;N1=1:18;N1=1:19;N1=1:20;N-1=0:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|F=><:40;N1=0:40;N-1=-1:39;N-1=-1:38;N-1=-1:37;N-1=-1:36;N-1=-1:35;N-1=-1:34;N-1=-1:33;N-1=-1:32;N-1=-1:31;N-1=-1:30;N-1=-1:29;N-1=-1:28;N-1=-1:27;N-1=-1:26;N-1=-1:25;N-1=-1:24;N-1=-1:23;N-1=-1:22;N-1=-1:21;N-1=-1:20;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|40|A40|');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|40|A40|');
        Answer := Format(T.Lines.Previous());
        Step('05 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|39|A39|');
        Answer := Format(T.Lines.Previous());
        Step('06 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|38|A38|');
        Answer := Format(T.Lines.First());
        Step('07 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|N-1=-1:19;N-1=-1:18;N-1=-1:17;N-1=-1:16;N-1=-1:15;N-1=-1:14;N-1=-1:13;N-1=-1:12;N-1=-1:11;N-1=-1:10;N-1=-1:9;N-1=-1:8;N-1=-1:7;N-1=-1:6;N-1=-1:5;N-1=-1:4;N-1=-1:3;N-1=-1:2;N-1=-1:1;N-1=0:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_HostMoveTo40Rows_d()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 40);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:4;G:5;G:6;G:7;G:8;G:9;G:10;G:11;G:12;G:13;G:14;G:15;G:16;G:17;G:18;G:19;G:20;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;C:0;');
        Answer := Format(T.Previous());
        Step('02 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|F=><:40;G:40;G:39;G:38;G:37;G:36;G:35;G:34;G:33;G:32;G:31;G:30;G:29;G:28;G:27;G:26;G:25;G:24;G:23;G:22;G:21;G:20;G:40;F=:40;G:40;C:40;');
        Answer := Format(T.Lines.Previous());
        Step('03 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|39|A39|G:39;F=:39;G:39;C:39;');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|38|A38|G:38;F=:38;G:38;C:38;');
        Answer := Format(T.Lines.Next());
        Step('05 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|39|A39|G:39;F=:39;G:39;C:39;');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|G:40;F=:40;G:40;C:40;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_AllTriggers_View_HostMoveTo40Rows_e()
    var
        T: TestPage "TP HRM R CPAll";
    begin
        Seed(true, 40);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=1:4;G:4;N1=1:5;G:5;N1=1:6;G:6;N1=1:7;G:7;N1=1:8;G:8;N1=1:9;G:9;N1=1:10;G:10;N1=1:11;G:11;N1=1:12;G:12;N1=1:13;G:13;N1=1:14;G:14;N1=1:15;G:15;N1=1:16;G:16;N1=1:17;G:17;N1=1:18;G:18;N1=1:19;G:19;N1=1:20;G:20;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;C:0;');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|C1|F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=1:4;G:4;N1=1:5;G:5;N1=1:6;G:6;N1=1:7;G:7;N1=1:8;G:8;N1=1:9;G:9;N1=1:10;G:10;N1=1:11;G:11;N1=1:12;G:12;N1=1:13;G:13;N1=1:14;G:14;N1=1:15;G:15;N1=1:16;G:16;N1=1:17;G:17;N1=1:18;G:18;N1=1:19;G:19;N1=1:20;G:20;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|2|C2|G:2;F=:2;G:2;C:2;');
        Answer := Format(T.Previous());
        Step('04 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:2;C:0;');
        Answer := Format(T.Previous());
        Step('05 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|F=><:40;G:40;N1=0:40;N-1=-1:39;G:39;N-1=-1:38;G:38;N-1=-1:37;G:37;N-1=-1:36;G:36;N-1=-1:35;G:35;N-1=-1:34;G:34;N-1=-1:33;G:33;N-1=-1:32;G:32;N-1=-1:31;G:31;N-1=-1:30;G:30;N-1=-1:29;G:29;N-1=-1:28;G:28;N-1=-1:27;G:27;N-1=-1:26;G:26;N-1=-1:25;G:25;N-1=-1:24;G:24;N-1=-1:23;G:23;N-1=-1:22;G:22;N-1=-1:21;G:21;N-1=-1:20;G:20;G:40;F=:40;G:40;C:40;');
        Answer := Format(T.Lines.First());
        Step('06 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:20;N-1=-1:19;G:19;N-1=-1:18;G:18;N-1=-1:17;G:17;N-1=-1:16;G:16;N-1=-1:15;G:15;N-1=-1:14;G:14;N-1=-1:13;G:13;N-1=-1:12;G:12;N-1=-1:11;G:11;N-1=-1:10;G:10;N-1=-1:9;G:9;N-1=-1:8;G:8;N-1=-1:7;G:7;N-1=-1:6;G:6;N-1=-1:5;G:5;N-1=-1:4;G:4;N-1=-1:3;G:3;N-1=-1:2;G:2;N-1=-1:1;G:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|G:40;F=:40;G:40;C:40;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_Find_View_HostMoveTo40Rows_f()
    var
        T: TestPage "TP HRM R CPF";
    begin
        Seed(true, 40);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;');
        Answer := Format(T.Lines.Last());
        Step('01 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:40;');
        Answer := Format(T.First());
        Step('03 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|F=><:40;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('04 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|2|A2|F-:2;');
        Answer := Format(T.Lines.Next());
        Step('05 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|3|A3|');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('06 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|1|A1|F-:1;');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|40|A40|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_OneRow_a()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.Previous());
        Step('02 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;C:0;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;C:0;C:0;G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_OneRow_b()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.Previous());
        Step('02 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;C:0;G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_OneRow_c()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('01 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('02 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;C:0;G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_OneRow_d()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.Last());
        Step('02 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;C:0;G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_OneRow_e()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;F=:1;G:1;C:1;');
        T.Lines.New();
        Answer := '-';
        Step('01 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        Answer := Format(T.Lines.Previous());
        Step('02 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;C:0;G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_OneRow_f()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;F=:1;G:1;C:1;');
        T.Lines.New();
        Answer := '-';
        Step('01 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), '-|0||C:0;');
        Answer := Format(T.Lines.Last());
        Step('02 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;C:0;G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_OneRow_g()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.First());
        Step('02 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;C:0;G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_OneRow_h()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.Previous());
        Step('02 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('03 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||F=><:1;C:0;C:0;C:0;');
        Answer := Format(T.First());
        Step('04 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_OneRow_a()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|1|A1|');
        Answer := Format(T.Lines.Previous());
        Step('02 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_OneRow_b()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|1|A1|');
        Answer := Format(T.Lines.Previous());
        Step('02 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|1|A1|');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_OneRow_c()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('01 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('02 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|1|A1|');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_OneRow_d()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('02 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_OneRow_g()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|1|A1|');
        Answer := Format(T.Lines.First());
        Step('02 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_OneRow_h()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|1|A1|');
        Answer := Format(T.Lines.Previous());
        Step('02 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'No|1|A1|');
        Answer := Format(T.Next());
        Step('03 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|||F=><:1;C:0;');
        Answer := Format(T.First());
        Step('04 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_OneRowByFilter_a()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        T.Lines.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('01 Filter 2', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2||C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('03 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|C:2;C:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|C:2;C:2;C:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('06 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|C:2;C:2;C:2;C:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_OneRowByFilter_b()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        T.Lines.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('01 Filter 2', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2||C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('03 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2||C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('05 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|C:2;C:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|C:2;C:2;C:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_OneRowByFilter_c()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        T.Lines.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('01 Filter 2', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('02 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|C:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|C:2;C:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2||C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('05 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|C:2;C:2;C:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_GetCurr_Edit_OneRow_a()
    var
        T: TestPage "TP HRM R CPGC";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'G:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.Previous());
        Step('02 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;G:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;C:0;G:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;C:0;C:0;G:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_GetCurr_Edit_OneRow_b()
    var
        T: TestPage "TP HRM R CPGC";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'G:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.Previous());
        Step('02 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;G:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;C:0;G:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_GetCurr_Edit_OneRow_c()
    var
        T: TestPage "TP HRM R CPGC";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'G:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('01 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;G:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('02 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;G:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;C:0;G:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_GetCurr_Edit_OneRow_d()
    var
        T: TestPage "TP HRM R CPGC";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'G:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.Last());
        Step('02 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;G:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;C:0;G:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_AllTriggers_Edit_OneRow_a()
    var
        T: TestPage "TP HRM R CPAll";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=0:1;N-1=0:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.Previous());
        Step('02 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;C:0;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;C:0;C:0;G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_Find_Edit_OneRow_a()
    var
        T: TestPage "TP HRM R CPF";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||');
        Answer := Format(T.Lines.Previous());
        Step('02 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfDocument_FindGetCurr_Edit_OneRow_a()
    var
        T: TestPage "TP HRM R DPFGC";
    begin
        Seed(true, 1);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Lines.Previous());
        Step('02 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;C:0;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;C:0;C:0;G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure List_FindGetCurr_Edit_EqualBranch_f()
    var
        T: TestPage "TP HRM R LDFGCbE";
    begin
        Seed(false, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:3;G:3;C:3;G:2;F=:3;G:3;C:3;F=:3;G:3;C:3;');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('01 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|3|A3|F-:2;G:2;G:3;G:2;F=:3;G:3;C:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('04 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('05 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        T.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('06 Filter 2', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('07 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|3|A3|F-:1;G:1;G:2;G:3;G:1;F=:3;G:3;C:3;G:2;F=:3;G:3;C:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('08 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('09 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_EqualBranch_f()
    var
        T: TestPage "TP HRM R CPFGCbE";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:3;G:3;C:3;G:2;F=:3;G:3;C:3;F=:3;G:3;C:3;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('01 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|3|A3|F-:2;G:2;G:3;G:2;F=:3;G:3;C:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('02 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        T.Lines.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('06 Filter 2', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('07 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|3|A3|F-:1;G:1;G:2;G:3;G:1;F=:3;G:3;C:3;G:2;F=:3;G:3;C:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('08 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('09 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_EqualBranch_h()
    var
        T: TestPage "TP HRM R CPFGCbE";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:3;G:3;C:3;G:2;F=:3;G:3;C:3;F=:3;G:3;C:3;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||F=><:3;C:0;C:0;C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|F=><:3;G:3;G:2;G:1;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:1;F=:3;G:3;C:3;G:2;F=:3;G:3;C:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_EqualBranch_i()
    var
        T: TestPage "TP HRM R CPFGCbE";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:3;G:3;C:3;G:2;F=:3;G:3;C:3;F=:3;G:3;C:3;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|||F=><:3;C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|C1|F=><:1;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('03 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|D2|F=><:1;G:1;G:2;G:1;F=:2;G:2;C:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|2|D2||1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('05 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|C1|F=><:1;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('06 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|||F=><:1;C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('07 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|F=><:3;G:3;G:2;G:1;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:2;F=:3;G:3;C:3;G:1;F=:3;G:3;C:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure List_FindGetCurr_View_EqualBranch_m()
    var
        T: TestPage "TP HRM R LDFGCbE";
    begin
        Seed(false, 3);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:3;G:3;C:3;G:2;F=:3;G:3;C:3;F=:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('01 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('05 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('07 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('08 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('09 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_EqualBranch_m()
    var
        T: TestPage "TP HRM R CPFGCbE";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:3;G:3;C:3;G:2;F=:3;G:3;C:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|0|||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|0|||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('05 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;C:0;C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('09 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure List_FindGetCurr_Edit_EqualBranch_p()
    var
        T: TestPage "TP HRM R LDFGCbE";
    begin
        Seed(false, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:3;G:3;C:3;G:2;F=:3;G:3;C:3;F=:3;G:3;C:3;');
        Answer := Format(T.Next());
        Step('01 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('02 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('04 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_EqualBranch_p()
    var
        T: TestPage "TP HRM R CPFGCbE";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:3;G:3;C:3;G:2;F=:3;G:3;C:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('02 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure List_FindGetCurr_View_RangeBranch_f()
    var
        T: TestPage "TP HRM R LDFGCbR";
    begin
        Seed(false, 3);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:3;G:3;G:2;G:1;G:3;F=:3;G:3;C:3;');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('01 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;G:3;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2||1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('04 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('05 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        T.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('06 Filter 2', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('07 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('08 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('09 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_RangeBranch_f()
    var
        T: TestPage "TP HRM R CPFGCbR";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:3;G:3;G:2;G:1;G:3;F=:3;G:3;C:3;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('01 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;G:3;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('02 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        T.Lines.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('06 Filter 2', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('07 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('08 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('09 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_RangeBranch_h()
    var
        T: TestPage "TP HRM R CPFGCbR";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:3;G:3;G:2;G:1;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|||F=><:3;C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|F=><:3;G:3;G:2;G:1;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_RangeBranch_i()
    var
        T: TestPage "TP HRM R CPFGCbR";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:3;G:3;G:2;G:1;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||F=><:3;C:0;C:0;C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|C1|F=><:1;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('03 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|D2|F=><:2;G:2;G:1;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('05 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|C1|F=><:1;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('06 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||F=><:1;C:0;C:0;C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('07 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|F=><:3;G:3;G:2;G:1;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure List_FindGetCurr_Edit_RangeBranch_m()
    var
        T: TestPage "TP HRM R LDFGCbR";
    begin
        Seed(false, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:3;G:3;G:2;G:1;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.First());
        Step('01 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('05 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('07 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;C:0;C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('08 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('09 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_RangeBranch_m()
    var
        T: TestPage "TP HRM R CPFGCbR";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:3;G:3;G:2;G:1;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('05 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('09 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure List_FindGetCurr_View_RangeBranch_p()
    var
        T: TestPage "TP HRM R LDFGCbR";
    begin
        Seed(false, 3);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:3;G:3;G:2;G:1;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Next());
        Step('01 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('02 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('04 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_RangeBranch_p()
    var
        T: TestPage "TP HRM R CPFGCbR";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:3;G:3;G:2;G:1;G:3;F=:3;G:3;C:3;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('02 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure List_FindGetCurr_Edit_MarkBranch_f()
    var
        T: TestPage "TP HRM R LDFGCbM";
    begin
        Seed(false, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('01 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|3|A3|F-:3;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('04 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('05 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        T.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('06 Filter 2', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('07 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|3|A3|F-:3;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('08 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('09 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_MarkBranch_f()
    var
        T: TestPage "TP HRM R CPFGCbM";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('01 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|3|A3|F-:3;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('02 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        T.Lines.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('06 Filter 2', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('07 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|3|A3|F-:3;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('08 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('09 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_MarkBranch_h()
    var
        T: TestPage "TP HRM R CPFGCbM";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||F=><:1;C:0;C:0;C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|F=><:3;G:3;G:2;G:1;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_MarkBranch_i()
    var
        T: TestPage "TP HRM R CPFGCbM";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|||F=><:1;C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|C1|F=><:1;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('03 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|D1|F=><:1;G:1;G:2;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|D2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('05 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|C1|F=><:1;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('06 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|||F=><:1;C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('07 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|F=><:3;G:3;G:2;G:1;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure List_FindGetCurr_View_MarkBranch_m()
    var
        T: TestPage "TP HRM R LDFGCbM";
    begin
        Seed(false, 3);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('01 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1||1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('05 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('07 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('08 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('09 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_MarkBranch_m()
    var
        T: TestPage "TP HRM R CPFGCbM";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('05 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;C:0;C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('09 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure List_FindGetCurr_Edit_MarkBranch_p()
    var
        T: TestPage "TP HRM R LDFGCbM";
    begin
        Seed(false, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('02 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('04 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_MarkBranch_p()
    var
        T: TestPage "TP HRM R CPFGCbM";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('02 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure List_FindGetCurr_View_InsertBranch_f()
    var
        T: TestPage "TP HRM R LDFGCbI";
    begin
        Seed(false, 3);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        T.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('01 Filter 2..3', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;G:3;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('02 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2||1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:3;F=:2;G:2;C:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('04 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|2|A2||1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('05 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2||1=A1,2=A2,3=A3,');
        T.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('06 Filter 2', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('07 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('08 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:2;F=:1;G:1;C:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('09 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:3;F=:1;G:1;C:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_InsertBranch_f()
    var
        T: TestPage "TP HRM R CPFGCbI";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('01 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;G:3;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('02 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:3;F=:2;G:2;C:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|2|A2||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|C:0;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        T.Lines.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('06 Filter 2', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('07 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('08 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:2;F=:1;G:1;C:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('09 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|C:0;G:3;F=:1;G:1;C:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_InsertBranch_h()
    var
        T: TestPage "TP HRM R CPFGCbI";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|||F=><:1;C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('02 HFirst', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:2;F=:1;G:1;C:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:3;F=:1;G:1;C:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_InsertBranch_i()
    var
        T: TestPage "TP HRM R CPFGCbI";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||F=><:1;C:0;C:0;C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('02 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|C1|F=><:1;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('03 HNext', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|D1|F=><:1;G:1;G:2;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|D1|G:2;F=:1;G:1;C:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('05 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|C1|F=><:1;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('06 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||F=><:1;C:0;C:0;C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('07 HPrevious', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|1|A1||1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure List_FindGetCurr_Edit_InsertBranch_m()
    var
        T: TestPage "TP HRM R LDFGCbI";
    begin
        Seed(false, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.First());
        Step('01 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1||1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:2;F=:1;G:1;C:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:3;F=:1;G:1;C:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('05 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|C:0;C:0;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('07 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|C:0;C:0;C:0;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('08 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|1|A1||1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('09 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1||1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_View_InsertBranch_m()
    var
        T: TestPage "TP HRM R CPFGCbI";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.First());
        Step('01 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:2;F=:1;G:1;C:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:3;F=:1;G:1;C:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|1|A1||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('05 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|1|A1||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('07 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('08 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|1|A1||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('09 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1||1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure List_FindGetCurr_View_InsertBranch_p()
    var
        T: TestPage "TP HRM R LDFGCbI";
    begin
        Seed(false, 3);
        Log.Take();
        T.OpenView();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:2;F=:1;G:1;C:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('02 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|1|A1||1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:3;F=:1;G:1;C:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('04 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1||1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1||1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_InsertBranch_p()
    var
        T: TestPage "TP HRM R CPFGCbI";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Lines.Next());
        Step('01 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:2;F=:1;G:1;C:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('02 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'No|1|A1||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:3;F=:1;G:1;C:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|C:0;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1||1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_Find_Edit_Filtered_Ra()
    var
        T: TestPage "TP HRM R CPF";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        T.Lines.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('01 Filter 2', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('05 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2||1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_Find_Edit_Filtered_Rc()
    var
        T: TestPage "TP HRM R CPF";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        T.Lines.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('01 Filter 2', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('04 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('05 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('06 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2||1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_Find_Edit_Filtered_Re()
    var
        T: TestPage "TP HRM R CPF";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        T.Lines.Filter.SetFilter("Line No.", '3..9');
        Answer := '-';
        Step('01 Filter 3..9', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|3|A3|F-:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0|||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('03 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('05 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0|||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('06 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_Find_Edit_Filtered_Rg()
    var
        T: TestPage "TP HRM R CPF";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        T.Lines.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('01 Filter 2', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|||1=A1,2=A2,3=A3,');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('03 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|1|A1|F-:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1||1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_Filtered_Rb()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        T.Lines.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('01 Filter 2', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('02 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|C:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('03 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|C:2;C:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2||C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|C:2;C:2;C:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_Filtered_Rd()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        T.Lines.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('01 Filter 2', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        T.Lines.New();
        Answer := '-';
        Step('02 New', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2||C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2||C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('05 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_Filtered_Re()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        T.Lines.Filter.SetFilter("Line No.", '3..9');
        Answer := '-';
        Step('01 Filter 3..9', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|3|A3|F-:3;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('03 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('05 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('06 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_Filtered_Rg()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        T.Lines.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('01 Filter 2', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2||C:2;|1=A1,2=A2,3=A3,');
        T.Lines.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('03 Filter', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('05 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_FindGetCurr_Edit_Filtered_Rh()
    var
        T: TestPage "TP HRM R CPFGC";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        T.Lines.Filter.SetFilter("Line No.", '2..3');
        Answer := '-';
        Step('01 Filter 2..3', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;G:3;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('03 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('04 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('05 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('06 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_AllTriggers_Edit_Filtered_Ra()
    var
        T: TestPage "TP HRM R CPAll";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        T.Lines.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('01 Filter 2', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;N1=0:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2||C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('03 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('04 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2||C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('05 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('06 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|C:2;C:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure PartOfCard_AllTriggers_Edit_Filtered_Re()
    var
        T: TestPage "TP HRM R CPAll";
    begin
        Seed(true, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;N1=1:2;G:2;N1=1:3;G:3;N1=0:3;G:1;N-1=0:1;F=:1;G:1;C:1;');
        T.Lines.Filter.SetFilter("Line No.", '3..9');
        Answer := '-';
        Step('01 Filter 3..9', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|3|A3|F-:3;G:3;N1=0:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('02 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Previous());
        Step('03 Previous', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Last());
        Step('04 Last', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.Next());
        Step('05 Next', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Lines.First());
        Step('06 First', Answer + '|' + T.Lines."Line No.".Value() + '|' + T.Lines.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure List_FindGetCurr_Edit_Filtered_Ra()
    var
        T: TestPage "TP HRM R LDFGC";
    begin
        Seed(false, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        T.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('01 Filter 2', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2||C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('03 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2||C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('05 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|C:2;C:2;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure List_FindGetCurr_Edit_Filtered_Re()
    var
        T: TestPage "TP HRM R LDFGC";
    begin
        Seed(false, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        T.Filter.SetFilter("Line No.", '3..9');
        Answer := '-';
        Step('01 Filter 3..9', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|3|A3|F-:3;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('03 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('04 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('05 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0||C:0;|1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('06 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure List_FindGetCurr_Edit_Filtered_Rg()
    var
        T: TestPage "TP HRM R LDFGC";
    begin
        Seed(false, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;');
        T.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('01 Filter 2', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2||C:2;|1=A1,2=A2,3=A3,');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('03 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|1|A1|F-:1;G:1;G:2;G:3;G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2|G:2;F=:2;G:2;C:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3|C:0;G:3;F=:3;G:3;C:3;|1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure List_FindGetCurr_Edit_Filtered_Sc()
    var
        T: TestPage "TP HRM R LDFGC";
    begin
        Seed(false, 1);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('01 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.Last());
        Step('02 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|C:0;C:0;G:1;F=:1;G:1;C:1;');
        Answer := Format(T.Next());
        Step('03 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|0||C:0;');
        Answer := Format(T.First());
        Step('04 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take(), 'Yes|1|A1|G:1;F=:1;G:1;C:1;');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Find_Edit_Filtered_Re()
    var
        T: TestPage "TP HRM R WDF";
    begin
        Seed(false, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        T.Filter.SetFilter("Line No.", '3..9');
        Answer := '-';
        Step('01 Filter 3..9', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|3|A3|F-:3;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0|||1=A1,2=A2,3=A3,');
        Answer := Format(T.Previous());
        Step('03 Previous', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('04 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('05 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|0|||1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('06 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Find_Edit_Filtered_Rg()
    var
        T: TestPage "TP HRM R WDF";
    begin
        Seed(false, 3);
        Log.Take();
        T.OpenEdit();
        Step('open', Log.Take(), 'F=><:1;');
        T.Filter.SetFilter("Line No.", '2');
        Answer := '-';
        Step('01 Filter 2', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|2|A2|F-:2;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('02 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|||1=A1,2=A2,3=A3,');
        T.Filter.SetFilter("Line No.", '');
        Answer := '-';
        Step('03 Filter', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), '-|1|A1|F-:1;|1=A1,2=A2,3=A3,');
        Answer := Format(T.Next());
        Step('04 Next', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|2|A2||1=A1,2=A2,3=A3,');
        Answer := Format(T.First());
        Step('05 First', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|1|A1||1=A1,2=A2,3=A3,');
        Answer := Format(T.Last());
        Step('06 Last', Answer + '|' + T."Line No.".Value() + '|' + T.Name.Value() + '|' + Log.Take() + '|' + Stored(), 'Yes|3|A3||1=A1,2=A2,3=A3,');
        T.Close();
        Step('close', Log.Take(), '');
        Observer.Verify();
    end;

    local procedure Seed(Parts: Boolean; Rows: Integer)
    var
        Head: Record "TP HRM Head";
        Line: Record "TP HRM Line";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        AddHead('A', Rows);
        if not Parts then
            exit;
        AddHead('B', 0);
        if Rows > 3 then
            AddHead('C', Rows)
        else
            AddHead('C', 1);
        AddHead('D', 2);
    end;

    local procedure AddHead(No: Code[10]; Lines: Integer)
    var
        Head: Record "TP HRM Head";
        Line: Record "TP HRM Line";
        i: Integer;
    begin
        Head."No." := No;
        Head.Insert();
        for i := 1 to Lines do begin
            Line."Head No." := No;
            Line."Line No." := i;
            Line.Name := No + Format(i);
            Line.Insert();
        end;
    end;

    local procedure Stored() R: Text
    var
        Line: Record "TP HRM Line";
    begin
        Line.SetFilter("Head No.", '%1|%2', '', 'A');
        if Line.FindSet() then
            repeat
                R += Format(Line."Line No.") + '=' + Line.Name + ',';
            until Line.Next() = 0;
    end;

    local procedure Step(Name: Text; Got: Text; Want: Text)
    begin
        Observer.Observe(Name, Got);
        Observer.Expect(Name, Want);
    end;
}
